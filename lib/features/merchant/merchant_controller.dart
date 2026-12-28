import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/env.dart';
import '../../core/lifecycle/foreground_poller.dart';
import '../../core/network/app_exception.dart';
import '../../core/providers.dart';
import 'merchant_scan.dart';

class MerchantState {
  const MerchantState({this.scans, this.error, this.deciding = const {}});

  /// null : jamais chargé.
  final List<MerchantScan>? scans;
  final AppException? error;
  final Set<String> deciding;

  Iterable<MerchantScan> get pending => scans?.where((s) => s.status == MerchantScanStatus.pending) ?? const [];
  Iterable<MerchantScan> get decided => scans?.where((s) => s.status != MerchantScanStatus.pending) ?? const [];
}

/// Détruit dès que l'onglet « Boutique » est quitté : le rafraîchissement s'arrête avec lui.
final merchantProvider = NotifierProvider.autoDispose<MerchantController, MerchantState>(MerchantController.new);

class MerchantController extends Notifier<MerchantState> {
  static const _active = Duration(seconds: 10);
  static const _idle = Duration(seconds: 20);
  static const _maxBackoff = 120;

  late final ForegroundPoller _poller = ForegroundPoller(_poll);
  int _failures = 0;

  /// Compte les décisions : une liste demandée avant une décision est déjà périmée.
  int _decisions = 0;

  @override
  MerchantState build() {
    ref.onDispose(_poller.stop);
    Future.microtask(() {
      if (ref.mounted) _poller.start();
    });
    return const MerchantState();
  }

  String get _root => Env.merchantPrefix;

  void refresh() => _poller.kick();

  Future<Duration?> _poll() async {
    final decisions = _decisions;
    try {
      final scans = await ref.read(apiProvider).getList('$_root/scans', MerchantScan.fromJson, hidden: true);
      if (!ref.mounted) return null;
      _failures = 0;
      if (decisions != _decisions) return Duration.zero;
      state = MerchantState(scans: scans, deciding: state.deciding);
      return state.pending.isEmpty ? _idle : _active;
    } on AppException catch (e) {
      if (!ref.mounted) return null;
      state = MerchantState(scans: e.code == AppException.notFound ? null : state.scans, error: e, deciding: state.deciding);
      // Rôle retiré ou session finie : inutile d'insister.
      if (e.code == AppException.notFound || e.code == AppException.notAuthenticated) return null;
      final wait = Duration(seconds: (10 << (_failures < 4 ? _failures++ : 4)).clamp(10, _maxBackoff));
      final asked = e.retryAfter ?? Duration.zero;
      return asked > wait ? asked : wait;
    }
  }

  /// Idempotent côté serveur : rejouer une décision déjà prise ne débite rien deux fois.
  Future<MerchantScan> decide(String scanId, {required bool accept}) async {
    state = MerchantState(scans: state.scans, error: state.error, deciding: {...state.deciding, scanId});
    try {
      final updated = await ref.read(apiProvider).post(
            '$_root/scans/$scanId/decision',
            {'accept': accept},
            MerchantScan.fromJson,
            hidden: true,
          );
      if (ref.mounted) {
        _decisions++;
        state = MerchantState(
          scans: [for (final s in state.scans ?? const <MerchantScan>[]) s.id == updated.id ? updated : s],
          error: state.error,
          deciding: state.deciding,
        );
      }
      return updated;
    } finally {
      if (ref.mounted) {
        state = MerchantState(scans: state.scans, error: state.error, deciding: {...state.deciding}..remove(scanId));
      }
    }
  }
}
