import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../../catalog/catalog_controller.dart';
import '../../orders/order_screen.dart';
import '../wallet.dart';

class EntryDay extends StatelessWidget {
  const EntryDay(this.day, {required this.entries, super.key});
  final String day;
  final List<LedgerEntry> entries;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), child: Text(day, style: ts(13, w: 600, c: BakkoColors.muted))),
            DividedCard(children: [for (final e in entries) EntryRow(e, key: ValueKey(e.id))]),
          ],
        ),
      );
}

class EntryRow extends StatelessWidget {
  const EntryRow(this.e, {super.key});
  final LedgerEntry e;

  String get _details => [
        clock(e.createdAt),
        if (e.isPurchase) 'Achat de ${money(e.amount)}${e.kind == EntryKind.order ? ' (commande)' : ''}',
        if (e.detail != null && (e.status != EntryStatus.validated || e.value < 0)) e.detail!,
      ].join(' · ');

  @override
  Widget build(BuildContext context) => Tap(
        scale: e.orderId == null ? 1 : .99,
        onTap: e.orderId == null ? null : () => open(context, OrderScreen(id: e.orderId!)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              EntryIcon(e),
              const SizedBox(width: 12),
              Expanded(child: TitleText(e.label, _details, subSize: 12, maxLines: 1)),
              const SizedBox(width: 10),
              EntryAmount(e),
            ],
          ),
        ),
      );
}

/// Photo de la boutique, ou icône du type d'opération.
class EntryIcon extends ConsumerWidget {
  const EntryIcon(this.e, {super.key});
  final LedgerEntry e;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shownCatalogProvider).byId(e.merchantId);
    if (shop != null) return Photo.merchant(shop, width: 40, height: 40, radius: 12, iconSize: 18);
    return switch (e.kind) {
      EntryKind.bonus => const IconChip(LucideIcons.gift, bg: BakkoColors.goldSoft, fg: BakkoColors.goldInk),
      EntryKind.redeem => IconChip(e.label.contains('appel') ? LucideIcons.phoneCall : LucideIcons.wifi),
      EntryKind.withdraw => const IconChip(LucideIcons.handCoins),
      _ => const IconChip(LucideIcons.receiptText, bg: BakkoColors.greenSoft, fg: BakkoColors.greenInk),
    };
  }
}

class EntryAmount extends StatelessWidget {
  const EntryAmount(this.e, {super.key});
  final LedgerEntry e;

  @override
  Widget build(BuildContext context) {
    final gain = e.value >= 0;
    final refused = e.status == EntryStatus.refused;
    final pending = e.status == EntryStatus.pending;
    final color = refused ? BakkoColors.faint : pending && gain ? BakkoColors.goldInk : gain ? BakkoColors.greenInk : BakkoColors.ink;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '${gain ? '+' : '−'}${money(e.value.abs())}',
          style: ts(15, w: 700, c: color, tabular: true).copyWith(decoration: refused ? TextDecoration.lineThrough : null),
        ),
        if (refused) Text('Non validé', style: ts(11, w: 600, c: BakkoColors.danger)),
        if (pending)
          Text(e.kind == EntryKind.bonus ? 'Verrouillé' : gain ? 'En attente' : 'En cours d\'envoi', style: ts(11, w: 600, c: BakkoColors.goldInk)),
      ],
    );
  }
}
