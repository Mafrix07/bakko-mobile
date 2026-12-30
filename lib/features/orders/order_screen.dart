import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import '../member/member.dart';
import '../member/member_controller.dart';
import '../member/pull_to_refresh.dart';
import 'widgets/order_actions.dart';
import 'widgets/order_card.dart';
import 'widgets/order_details.dart';
import 'widgets/order_steps.dart';

class OrderScreen extends ConsumerWidget {
  const OrderScreen({required this.id, super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(memberProvider.select((m) => m.order(id)));
    if (order == null) {
      return DetailScaffold(
        header: const PageHeader('Commande'),
        onRefresh: () => pullToRefresh(context),
        children: const [EmptyState(icon: LucideIcons.receiptText, title: 'Commande introuvable', text: 'Tire vers le bas pour recharger.')],
      );
    }
    final shop = ref.watch(orderShopProvider(order.merchantId));
    final phone = togoPhone(shop.phone);
    return DetailScaffold(
      header: PageHeader('Commande n°${order.number}', subtitle: '${shop.name} · ${clock(order.createdAt)}'),
      onRefresh: () => pullToRefresh(context),
      children: [
        if (order.status == OrderStatus.cancelled)
          const OrderCancelled()
        else ...[
          OrderSteps(order: order, shop: shop),
          const SizedBox(height: 16),
          OrderEarnings(order),
        ],
        const SizedBox(height: 16),
        OrderDetails(order: order, shop: shop),
        if (phone != null) ...[const SizedBox(height: 16), CallShopButton(name: shop.name, phone: phone)],
        if (order.status == OrderStatus.sent) ...[const SizedBox(height: 24), CancelOrderButton(order.id)],
      ],
    );
  }
}
