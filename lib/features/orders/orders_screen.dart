import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/ui/widgets.dart';
import '../member/member_controller.dart';
import '../member/pull_to_refresh.dart';
import 'widgets/order_card.dart';

export 'order_screen.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(memberProvider.select((m) => m.orders));
    return DetailScaffold(
      header: const PageHeader('Mes commandes'),
      onRefresh: () => pullToRefresh(context),
      children: [
        if (orders == null)
          EmptyState(
            icon: LucideIcons.cloudOff,
            title: 'Commandes pas encore chargées',
            text: 'Vérifie ta connexion, puis réessaie.',
            child: BkButton('Réessayer', block: false, size: Bs.md, onTap: () => pullToRefresh(context)),
          )
        else if (orders.isEmpty)
          const EmptyState(icon: LucideIcons.receiptText, title: 'Aucune commande', text: 'Commande chez un partenaire et gagne ton cashback à la remise.')
        else
          for (final o in orders) Padding(padding: const EdgeInsets.only(bottom: 10), child: OrderCard(o)),
      ],
    );
  }
}
