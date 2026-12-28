/// Contrat réel avec bakko-api, sans simulacre. Ignoré sans `--dart-define` :
///
///   flutter test test/api_contract_test.dart --dart-define-from-file=config/dev.json
///
/// ÉCRIT dans la base visée (achats, profil) : base de développement seulement, avec
/// seed_dev et les numéros de test 90000001 (gérant) et 90000002 (client).
library;

import 'dart:io';

import 'package:bakko_mobile/core/config/env.dart';
import 'package:bakko_mobile/core/network/api_client.dart';
import 'package:bakko_mobile/core/network/app_exception.dart';
import 'package:bakko_mobile/core/network/session_manager.dart';
import 'package:bakko_mobile/core/utils/uuid.dart';
import 'package:bakko_mobile/features/auth/account.dart';
import 'package:bakko_mobile/features/catalog/catalog.dart';
import 'package:bakko_mobile/features/merchant/merchant_scan.dart';
import 'package:bakko_mobile/features/wallet/wallet.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  final skip = const String.fromEnvironment('BAKKO_API_URL').isEmpty ? 'BAKKO_API_URL non fournie' : null;

  Future<(ApiClient, SessionManager)> login(String phone) async {
    final session = SessionManager(store: MemoryStore(), dio: buildDio(Env.apiBase));
    final api = ApiClient(buildDio(Env.apiBase), session);
    await api.postEmpty('auth/otp/request', {'phone': phone}, anonymous: true);
    final (access, refresh) = await api.post('auth/otp/verify', {'phone': phone, 'code': '123456'},
        (j) => (j['access'] as String, j['refresh'] as String), anonymous: true);
    await session.open(access: access, refresh: refresh);
    return (api, session);
  }

  Matcher throwsCode(String code) => throwsA(isA<AppException>().having((e) => e.code, 'code', code));

  test('scan → validation vendeur → gain, avec rejeu et rotation des jetons', () async {
    HttpOverrides.global = null;
    final merchantScans = '${Env.merchantPrefix}/scans';
    final (client, session) = await login('90000002');

    final catalog = await client.get('catalog', Catalog.fromJson, anonymous: true);
    final shop = catalog.byCode('2048')!;
    await client.post('me/profile', {'first_name': 'Afi', 'neighborhood': catalog.neighborhoods.first}, (_) {});
    expect((await client.get('me', Account.fromJson)).hasProfile, isTrue);

    // Rotation réelle, puis réutilisation de l'ancien refresh : refusée.
    final old = session.current!;
    await session.refresh(old.access);
    expect(session.current!.refresh, isNot(old.refresh));
    final thief = SessionManager(store: MemoryStore(), dio: buildDio(Env.apiBase));
    await thief.open(access: old.access, refresh: old.refresh);
    expect(await thief.refresh(old.access), isNull);
    expect(thief.current, isNull);

    // Même client_uuid envoyé deux fois (coupure après l'envoi) : un seul achat.
    final before = await client.get('wallet', Wallet.fromJson);
    final body = {'code': '2048', 'amount': 2500, 'client_uuid': uuidV4(), 'payment': 'cash', 'mode': 'ONLINE'};
    final entry = await client.post('scans', body, LedgerEntry.fromJson);
    final replay = await client.post(
        'scans', {...body, 'mode': 'OFFLINE', 'scanned_at': session.serverNow().toIso8601String()}, LedgerEntry.fromJson);
    expect(replay.id, entry.id);
    expect(entry.value, shop.estimate(2500));
    expect((await client.get('wallet', Wallet.fromJson)).entries.length, before.entries.length + 1);
    await expectLater(client.post('scans', {...body, 'client_uuid': uuidV4(), 'code': '9999'}, (_) {}), throwsCode('unknown_merchant'));

    // Un client n'accède pas à l'espace boutique ; la 404 est neutre.
    await expectLater(client.getList(merchantScans, MerchantScan.fromJson, hidden: true), throwsCode('not_found'));

    final (merchant, _) = await login('90000001');
    expect((await merchant.get('me', Account.fromJson)).merchantId, 'tonton');
    final scan = (await merchant.getList(merchantScans, MerchantScan.fromJson, hidden: true))
        .firstWhere((s) => s.status == MerchantScanStatus.pending);
    expect((scan.amount, scan.customerName), (2500, 'Afi'));
    final decided = await merchant.post('$merchantScans/${scan.id}/decision', {'accept': true}, MerchantScan.fromJson, hidden: true);
    expect(decided.status, isIn([MerchantScanStatus.validated, MerchantScanStatus.awaitingTickets]));

    if (decided.status == MerchantScanStatus.validated) {
      final after = await client.get('wallet', Wallet.fromJson);
      expect(after.entries.firstWhere((e) => e.id == entry.id).status, EntryStatus.validated);
      final payout = await client.post(
          'payouts', {'method': 'data', 'amount': 200, 'phone': '90000002', 'operator': 'yas'}, LedgerEntry.fromJson);
      expect(payout.value, -200);
      expect((await client.get('wallet', Wallet.fromJson)).balance, after.balance - 200);
    }
    await expectLater(
        client.post('payouts', {'method': 'flooz', 'amount': 500000, 'phone': '90000002'}, (_) {}), throwsCode('insufficient_balance'));

    final access = session.current!.access;
    await session.close();
    expect(access, isNotEmpty);
    await expectLater(client.get('wallet', Wallet.fromJson), throwsCode('not_authenticated'));
  }, skip: skip);
}
