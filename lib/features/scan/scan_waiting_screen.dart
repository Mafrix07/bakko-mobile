import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/lifecycle/foreground_poller.dart';
import '../../core/network/app_exception.dart';
import '../catalog/catalog.dart';
import '../wallet/wallet.dart';
import '../wallet/wallet_controller.dart';
import 'widgets/scan_stages.dart';

/// Achat reçu par le serveur : on attend la réponse du vendeur.
class ScanWaitingScreen extends ConsumerStatefulWidget {
  const ScanWaitingScreen({required this.entry, required this.merchant, super.key});

  final LedgerEntry entry;
  final Merchant merchant;

  @override
  ConsumerState<ScanWaitingScreen> createState() => _ScanWaitingScreenState();
}

class _ScanWaitingScreenState extends ConsumerState<ScanWaitingScreen> {
  late final ForegroundPoller _poller = ForegroundPoller(_check);
  int _checks = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _poller.start();
    });
  }

  @override
  void dispose() {
    _poller.stop();
    super.dispose();
  }

  LedgerEntry _current(Wallet? wallet) => wallet?.entries.where((e) => e.id == widget.entry.id).firstOrNull ?? widget.entry;

  /// Rapproché la première minute (le client est au comptoir), puis espacé, puis arrêté.
  Future<Duration?> _check() async {
    if (!mounted) return null;
    if (_checks++ > 0) {
      try {
        await ref.read(walletProvider.notifier).refresh();
      } on AppException {
        // Prochain passage.
      }
      if (!mounted || _current(ref.read(walletProvider).value).status != EntryStatus.pending) return null;
    }
    return switch (_checks) { < 10 => const Duration(seconds: 6), < 25 => const Duration(seconds: 20), _ => null };
  }

  @override
  Widget build(BuildContext context) {
    final entry = _current(ref.watch(walletProvider).value);
    return switch (entry.status) {
      EntryStatus.validated => ScanValidated(entry: entry, shop: widget.merchant),
      EntryStatus.refused => ScanRefused(entry),
      EntryStatus.pending => ScanPending(entry: entry, shop: widget.merchant),
    };
  }
}
