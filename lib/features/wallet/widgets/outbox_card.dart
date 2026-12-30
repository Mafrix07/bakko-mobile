import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/network/app_exception.dart';
import '../../../core/offline/outbox_controller.dart';
import '../../../core/offline/queued_scan.dart';
import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../catalog/catalog.dart';
import '../../catalog/catalog_controller.dart';

/// Les scans faits sans réseau : ils partent seuls au retour de la connexion.
class OutboxCard extends StatelessWidget {
  const OutboxCard(this.queue, {super.key});
  final List<QueuedScan> queue;

  @override
  Widget build(BuildContext context) => DividedCard(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(LucideIcons.cloudOff, size: 16, color: BakkoColors.goldInk),
                const SizedBox(width: 8),
                Expanded(child: Text('En attente d\'envoi', style: ts(14, w: 600))),
                Flexible(child: Text('Part au retour du réseau', textAlign: TextAlign.end, style: ts(12, w: 500, c: BakkoColors.muted))),
              ],
            ),
          ),
          for (final s in queue) QueuedScanRow(s, key: ValueKey(s.clientUuid)),
        ],
      );
}

class QueuedScanRow extends ConsumerWidget {
  const QueuedScanRow(this.scan, {super.key});
  final QueuedScan scan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outbox = ref.read(outboxProvider.notifier);
    final waiting = scan.isPending;
    final note = waiting ? 'Enregistré hors-ligne' : AppException(scan.errorCode ?? AppException.server).message;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Photo.merchant(ref.watch(shownCatalogProvider).byCode(scan.code) ?? Merchant.unverified(scan.code), width: 40, height: 40, radius: 12, iconSize: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(scan.merchantName, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(15, w: 600)),
                Text('${clock(scan.scannedAt)} · Achat de ${money(scan.amount)} · $note', style: ts(12, c: waiting ? BakkoColors.muted : BakkoColors.danger)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          BkIconButton(LucideIcons.rotateCw, label: 'Réessayer', size: 36, iconSize: 16, bg: BakkoColors.surface, shadow: false, onTap: () => outbox.retry(scan.clientUuid)),
          if (!waiting) ...[
            const SizedBox(width: 4),
            BkIconButton(LucideIcons.x, label: 'Retirer', size: 36, iconSize: 16, bg: BakkoColors.surface, shadow: false, onTap: () => outbox.remove(scan.clientUuid)),
          ],
        ],
      ),
    );
  }
}
