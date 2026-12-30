import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/network/app_exception.dart';
import '../../../core/offline/outbox_controller.dart';
import '../../../core/offline/queued_scan.dart';
import '../../../core/ui/burst.dart';
import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../../catalog/catalog.dart';
import 'scan_stage.dart';

/// Le réseau est revenu : l'achat est chez le vendeur.
class QueuedSent extends StatelessWidget {
  const QueuedSent({required this.shop, required this.amount, super.key});
  final Merchant shop;
  final int amount;

  @override
  Widget build(BuildContext context) => ScanStage(
        icon: const StageDisc(Icons.check_rounded),
        text: [const StageTitle('Envoyé au vendeur'), StageText.plain('Ton achat de ${money(amount)} chez ${shop.name} attend sa validation.')],
        buttons: [
          BkButton('D\'accord', onTap: () => goTab(context, ShellTab.home)),
          StageLink('Voir mes gains', onTap: () => goTab(context, ShellTab.wallet)),
        ],
      );
}

class QueuedKept extends StatelessWidget {
  const QueuedKept({required this.shop, required this.amount, super.key});
  final Merchant shop;
  final int amount;

  @override
  Widget build(BuildContext context) {
    final earn = shop.estimate(amount);
    return ScanStage(
      icon: const StageDisc(LucideIcons.cloudOff, bg: Color(0x1AFFFFFF), fg: BakkoColors.gold, size: 48),
      text: [
        Tag('Enregistré hors-ligne', leading: const PulseDot(), bg: BakkoColors.gold.withValues(alpha: .15), fg: BakkoColors.gold, size: 12.5, w: 700),
        const SizedBox(height: 12),
        const StageTitle('Ton achat est gardé'),
        StageText.plain(
          'Pas de réseau : ton achat de ${money(amount)} chez ${shop.name} est dans ton téléphone. '
          'Il part tout seul au vendeur quand l\'app est ouverte avec du réseau (dans les 3 jours)'
          '${earn == null ? '.' : ', et tes +${money(earn)} suivent sa validation.'}',
        ),
      ],
      buttons: [
        BkButton('D\'accord', onTap: () => goTab(context, ShellTab.home)),
        StageLink('Voir mes scans en attente', onTap: () => goTab(context, ShellTab.wallet)),
      ],
    );
  }
}

class QueuedFailed extends ConsumerWidget {
  const QueuedFailed(this.scan, {super.key});
  final QueuedScan scan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outbox = ref.read(outboxProvider.notifier);
    return ScanStage(
      icon: const StageDisc(Icons.close_rounded, bg: BakkoColors.danger, fg: Colors.white),
      text: [
        Tag('Envoi refusé', bg: BakkoColors.danger.withValues(alpha: .2), fg: Colors.white, size: 12.5, w: 700),
        StageText.plain(AppException(scan.errorCode ?? AppException.server).message),
      ],
      buttons: [
        BkButton('Réessayer', icon: LucideIcons.rotateCw, onTap: () => outbox.retry(scan.clientUuid)),
        StageLink('Abandonner et refaire le scan', onTap: () {
          scanAgain(context);
          outbox.remove(scan.clientUuid);
        }),
      ],
    );
  }
}
