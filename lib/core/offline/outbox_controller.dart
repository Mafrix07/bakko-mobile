import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/wallet/wallet.dart';
import '../../features/wallet/wallet_controller.dart';
import '../lifecycle/foreground_poller.dart';
import '../network/app_exception.dart';
import '../providers.dart';
import '../storage/secure_store.dart';
import '../utils/uuid.dart';
import 'queued_scan.dart';

final outboxProvider = NotifierProvider<OutboxController, List<QueuedScan>>(OutboxController.new);

/// File persistante des scans, chiffrée (stockage sécurisé).
///
/// Chaque achat est écrit sur le téléphone AVANT le premier envoi : une coupure, un délai
/// dépassé ou l'app tuée en plein envoi ne perd rien, et le renvoi porte le même client_uuid
/// (bakko-api rend alors la ligne déjà créée).
class OutboxController extends Notifier<List<QueuedScan>> {
  static const capacity = 20;
  static const _backoff = [5, 15, 30, 60, 120, 300];

  late final ForegroundPoller _poller = ForegroundPoller(_flush);
  late Future<void> _ready;
  Future<void> _writes = Future.value();
  final _sending = <String>{};
  int _failures = 0;

  @override
  List<QueuedScan> build() {
    ref.onDispose(_poller.stop);
    _ready = _load();
    return const [];
  }

  Future<void> _load() async {
    // Laisse build() se terminer avant de toucher à l'état.
    final raw = await _store.read(StoreKeys.outbox);
    if (raw == null) return;
    try {
      state = [for (final j in jsonDecode(raw) as List) QueuedScan.fromJson(j as Map<String, dynamic>)];
    } catch (_) {
      await _store.delete(StoreKeys.outbox);
    }
  }

  SecureStore get _store => ref.read(secureStoreProvider);

  /// Session ouverte : écarte les achats d'un autre compte, puis envoie ce qui attend.
  Future<void> resume() async {
    await _ready;
    final owner = ref.read(sessionProvider).userId;
    if (owner == null) return;
    if (state.any((s) => s.owner != owner)) {
      state = [for (final s in state) if (s.owner == owner) s];
      await _persistQuietly();
    }
    _poller.start();
    _poller.kick();
  }

  /// Envoie l'achat. Renvoie le gain créé, ou null si l'achat attend le réseau.
  /// Un refus du serveur est levé et l'achat n'est pas gardé.
  Future<LedgerEntry?> submit({
    required String clientUuid,
    required String code,
    required String merchantName,
    required int amount,
    required String payment,
  }) async {
    await _ready;
    final session = ref.read(sessionProvider);
    final owner = session.userId;
    if (owner == null) throw const AppException(AppException.notAuthenticated);
    if (state.length >= capacity) throw const AppException('outbox_full');
    final scan = QueuedScan(
      clientUuid: clientUuid,
      owner: owner,
      code: code,
      merchantName: merchantName,
      amount: amount,
      payment: payment,
      scannedAt: session.serverNow(),
    );
    _sending.add(scan.clientUuid);
    try {
      state = [...state, scan];
      try {
        await _persist();
      } catch (_) {
        _drop(scan);
        throw const AppException('storage_error');
      }
      try {
        final entry = await _send(scan, firstTry: true);
        _drop(scan);
        await _persistQuietly();
        return entry;
      } on AppException catch (e) {
        if (_canWait(e)) return null;
        _drop(scan);
        await _persistQuietly();
        rethrow;
      }
    } finally {
      _sending.remove(scan.clientUuid);
      if (state.any((s) => s.isPending)) _poller.wakeIn(_nextDelay());
    }
  }

  static String newClientUuid() => uuidV4();

  Future<void> retry(String clientUuid) async {
    state = [for (final s in state) s.clientUuid == clientUuid ? s.retried() : s];
    await _persistQuietly();
    _poller.kick();
  }

  Future<void> remove(String clientUuid) async {
    state = [for (final s in state) if (s.clientUuid != clientUuid) s];
    await _persistQuietly();
  }

  /// Déconnexion volontaire.
  Future<void> clear() async {
    _poller.stop();
    state = const [];
    await _persistQuietly();
  }

  void suspend() => _poller.stop();

  /// Un passage : dans l'ordre, un par un, arrêt au premier échec passager.
  Future<Duration?> _flush() async {
    await _ready;
    final owner = ref.read(sessionProvider).userId;
    if (owner == null) return null;
    var sent = false;
    try {
      for (final scan in [...state]) {
        if (!scan.isPending || scan.owner != owner || !_sending.add(scan.clientUuid)) continue;
        try {
          await _send(scan, firstTry: false);
          _failures = 0;
          sent = true;
          _drop(scan);
          await _persistQuietly();
        } on AppException catch (e) {
          if (_canWait(e) || e.code == 'too_many_pending') {
            final wait = _nextDelay();
            final asked = e.retryAfter ?? (e.code == 'too_many_pending' ? const Duration(minutes: 2) : Duration.zero);
            return asked > wait ? asked : wait;
          }
          state = [for (final s in state) s.clientUuid == scan.clientUuid ? s.failed(e.code) : s];
          await _persistQuietly();
        } finally {
          _sending.remove(scan.clientUuid);
        }
      }
      return null;
    } finally {
      if (sent && ref.mounted) ref.invalidate(walletProvider);
    }
  }

  Future<LedgerEntry> _send(QueuedScan s, {required bool firstTry}) {
    return ref.read(apiProvider).post('scans', {
      'code': s.code,
      'amount': s.amount,
      'client_uuid': s.clientUuid,
      'payment': s.payment,
      // Envoi immédiat : l'heure du serveur fait foi, celle du téléphone est inutile.
      if (firstTry) 'mode': 'ONLINE' else ...{'mode': 'OFFLINE', 'scanned_at': s.scannedAt.toUtc().toIso8601String()},
    }, LedgerEntry.fromJson);
  }

  static bool _canWait(AppException e) =>
      e.isTransient || e.code == AppException.server || e.code == AppException.notAuthenticated;

  Duration _nextDelay() => Duration(seconds: _backoff[_failures < _backoff.length - 1 ? _failures++ : _failures]);

  void _drop(QueuedScan scan) => state = [for (final s in state) if (s.clientUuid != scan.clientUuid) s];

  /// Écritures l'une après l'autre, toujours avec le dernier état.
  Future<void> _persist() {
    final write = _writes.then((_) async {
      if (state.isEmpty) return _store.delete(StoreKeys.outbox);
      await _store.write(StoreKeys.outbox, jsonEncode([for (final s in state) s.toJson()]));
    });
    _writes = write.catchError((Object _) {});
    return write;
  }

  /// Échec sans gravité : au pire l'achat sera renvoyé, et le serveur le reconnaîtra.
  Future<void> _persistQuietly() => _persist().catchError((Object _) {});
}
