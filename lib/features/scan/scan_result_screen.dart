import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/lifecycle/foreground_poller.dart';
import '../../core/network/app_exception.dart';
import '../../core/offline/outbox_controller.dart';
import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import '../wallet/wallet.dart';
import '../wallet/wallet_controller.dart';

/// Achat reçu par le serveur : on attend la réponse du vendeur.
class ScanWaitingScreen extends ConsumerStatefulWidget {
  const ScanWaitingScreen({required this.entry, super.key});

  final LedgerEntry entry;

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

  LedgerEntry _current(Wallet? wallet) =>
      wallet?.entries.where((e) => e.id == widget.entry.id).firstOrNull ?? widget.entry;

  /// Rapproché la première minute (le client est au comptoir), puis espacé, puis arrêté.
  Future<Duration?> _check() async {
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
      EntryStatus.validated => ScanStatusView(
          icon: Icons.check_circle,
          color: BakkoColors.green,
          title: '+${money(entry.value)}',
          text: 'Achat de ${money(entry.amount)} validé chez ${entry.label}.',
        ),
      EntryStatus.refused => ScanStatusView(
          icon: Icons.cancel,
          color: BakkoColors.danger,
          title: 'Achat non validé',
          text: entry.detail ?? 'Vérifie le montant avec le vendeur et refais le scan.',
        ),
      EntryStatus.pending => ScanStatusView(
          icon: Icons.hourglass_top,
          color: BakkoColors.goldSoft,
          title: 'Montre ton écran au vendeur',
          text: '${entry.label} confirme ton achat de ${money(entry.amount)}. '
              'Tes +${money(entry.value)} arrivent dès la validation.\n${entry.detail ?? ''}',
        ),
    };
  }
}

/// Achat gardé dans le téléphone, faute de réseau.
class QueuedScanScreen extends ConsumerWidget {
  const QueuedScanScreen({required this.clientUuid, required this.merchantName, required this.amount, super.key});

  final String clientUuid;
  final String merchantName;
  final int amount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scan = ref.watch(outboxProvider.select((q) => q.where((s) => s.clientUuid == clientUuid).firstOrNull));
    if (scan == null) {
      return ScanStatusView(
        icon: Icons.check_circle,
        color: BakkoColors.green,
        title: 'Envoyé au vendeur',
        text: 'Ton achat de ${money(amount)} chez $merchantName attend sa validation.',
      );
    }
    if (!scan.isPending) {
      return ScanStatusView(
        icon: Icons.cancel,
        color: BakkoColors.danger,
        title: 'Envoi refusé',
        text: AppException(scan.errorCode ?? AppException.server).message,
      );
    }
    return ScanStatusView(
      icon: Icons.cloud_off,
      color: BakkoColors.goldSoft,
      title: 'Ton achat est gardé',
      text: 'Pas de réseau : ton achat de ${money(amount)} chez $merchantName est enregistré dans ton téléphone. '
          'Il partira tout seul quand l\'app est ouverte avec du réseau (dans les 3 jours).',
    );
  }
}

class ScanStatusView extends StatelessWidget {
  const ScanStatusView({required this.icon, required this.color, required this.title, required this.text, super.key});

  final IconData icon;
  final Color color;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: BakkoColors.ink,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Semantics(
                        liveRegion: true,
                        child: Column(
                          children: [
                            Icon(icon, size: 84, color: color),
                            const SizedBox(height: 24),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 12),
                            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.5)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                PrimaryButton(label: 'Retour à mes gains', onPressed: () => Navigator.of(context).pop()),
              ],
            ),
          ),
        ),
      );
}
