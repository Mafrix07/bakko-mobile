import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../navigation.dart';
import '../../member/member_controller.dart';
import '../../orders/orders_screen.dart';
import '../wallet_screen.dart';

class WalletHeader extends ConsumerWidget {
  const WalletHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
        children: [
          const Expanded(child: TabTitle('Mes gains', pad: EdgeInsets.zero)),
          if (ref.watch(memberProvider.select((m) => m.orders?.isNotEmpty ?? false))) const OrdersChip(),
        ],
      );
}

class OrdersChip extends StatelessWidget {
  const OrdersChip({super.key});

  @override
  Widget build(BuildContext context) => Tap(
        onTap: () => open(context, const OrdersScreen()),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: cardBox(99),
          child: IconText(LucideIcons.receipt, 'Mes commandes', size: 16, gap: 6, style: ts(13, w: 600, c: BakkoColors.ink)),
        ),
      );
}

class HistoryHeader extends StatelessWidget {
  const HistoryHeader({required this.filter, required this.onChanged, super.key});
  final EntryFilter filter;
  final ValueChanged<EntryFilter> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 28, bottom: 12),
        child: Row(
          children: [
            Expanded(child: Text('Historique', style: ts(18, w: 700))),
            Segmented<EntryFilter>(
              expand: false,
              height: 32,
              radius: 99,
              font: 12,
              options: const [(EntryFilter.all, 'Tout', null), (EntryFilter.gained, 'Gagné', null), (EntryFilter.used, 'Utilisé', null)],
              value: filter,
              onChanged: onChanged,
            ),
          ],
        ),
      );
}

class NoEntry extends StatelessWidget {
  const NoEntry({super.key});

  @override
  Widget build(BuildContext context) => EmptyState(
        icon: LucideIcons.coins,
        tone: Tone.gold,
        title: 'Rien pour l\'instant',
        text: 'Ton premier achat chez un partenaire apparaîtra ici.',
        child: BkButton('Trouver une boutique', block: false, size: Bs.md, onTap: () => goTab(context, ShellTab.explore)),
      );
}
