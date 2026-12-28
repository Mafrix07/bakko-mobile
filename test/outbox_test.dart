import 'package:bakko_mobile/core/network/app_exception.dart';
import 'package:bakko_mobile/core/offline/outbox_controller.dart';
import 'package:bakko_mobile/core/offline/queued_scan.dart';
import 'package:bakko_mobile/core/providers.dart';
import 'package:bakko_mobile/core/storage/secure_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MemoryStore store;
  late FakeServer server;

  setUp(() {
    store = MemoryStore();
    server = FakeServer((r) async => (201, ledgerJson()));
  });

  Future<ProviderContainer> open({String user = 'u1'}) async {
    final (api, session) = buildApi(server, store);
    await session.open(access: jwt(sub: user, iat: DateTime.now()), refresh: 'r1');
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        secureStoreProvider.overrideWithValue(store),
        sessionProvider.overrideWithValue(session),
        apiProvider.overrideWithValue(api),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<Object?> submit(ProviderContainer c, [String uuid = 'uuid-1']) => c.read(outboxProvider.notifier).submit(
        clientUuid: uuid, code: '2048', merchantName: 'Tonton', amount: 1000, payment: 'cash');

  test('en ligne : écrit avant l\'envoi, retiré après', () async {
    String? duringSend;
    server.handler = (r) async {
      duringSend = store.data[StoreKeys.outbox];
      return (201, ledgerJson());
    };
    final c = await open();
    expect(await submit(c), isNotNull);
    expect(duringSend, contains('uuid-1'));
    expect(c.read(outboxProvider), isEmpty);
    expect(store.data, isNot(contains(StoreKeys.outbox)));
    final sent = server.to('scans').single.data as Map;
    expect(sent['mode'], 'ONLINE');
    expect(sent, isNot(contains('scanned_at')));
  });

  test('hors ligne, app relancée, réseau revenu : même client_uuid, un seul achat', () async {
    server.handler = (r) async => offline(r);
    final first = await open();
    expect(await submit(first), isNull);
    first.dispose();

    server.handler = (r) async => (200, r.path == 'wallet' ? {'balance': 0, 'entries': <Object>[]} : ledgerJson());
    final second = await open();
    await second.read(outboxProvider.notifier).resume();
    await pumpEventQueue();
    expect(second.read(outboxProvider), isEmpty);
    final bodies = server.to('scans').map((r) => r.data as Map).toList();
    expect(bodies.map((b) => b['client_uuid']).toSet(), {'uuid-1'});
    expect(bodies.last['mode'], 'OFFLINE');
    expect(DateTime.parse(bodies.last['scanned_at'] as String).isUtc, isTrue);
  });

  test('refus métier direct : levé, rien n\'est gardé', () async {
    server.handler = (r) async => (400, {'error': 'too_many_pending'});
    final c = await open();
    await expectLater(submit(c), throwsA(isA<AppException>().having((e) => e.code, 'code', 'too_many_pending')));
    expect(c.read(outboxProvider), isEmpty);
    expect(store.data, isNot(contains(StoreKeys.outbox)));
  });

  test('refus à la synchronisation : marqué, pas renvoyé en boucle, les suivants partent', () async {
    server.handler = (r) async => offline(r);
    final c = await open();
    await submit(c, 'vieux');
    await submit(c, 'recent');
    server.handler = (r) async => (r.data as Map?)?['client_uuid'] == 'vieux'
        ? (400, {'error': 'scan_too_old'})
        : (201, ledgerJson());
    await c.read(outboxProvider.notifier).resume();
    await pumpEventQueue();
    final left = c.read(outboxProvider).single;
    expect((left.clientUuid, left.status, left.errorCode), ('vieux', QueuedScanStatus.failed, 'scan_too_old'));
  });

  test('autre compte sur le même téléphone : achats effacés, jamais envoyés', () async {
    server.handler = (r) async => offline(r);
    final first = await open();
    await submit(first);
    first.dispose();
    server.requests.clear();
    final other = await open(user: 'u2');
    await other.read(outboxProvider.notifier).resume();
    await pumpEventQueue();
    expect(server.to('scans'), isEmpty);
    expect(other.read(outboxProvider), isEmpty);
    expect(store.data, isNot(contains(StoreKeys.outbox)));
  });

  test('stockage impossible : rien ne part', () async {
    final c = await open();
    store.failWrites = true;
    await expectLater(submit(c), throwsA(isA<AppException>().having((e) => e.code, 'code', 'storage_error')));
    expect(server.to('scans'), isEmpty);
  });
}
