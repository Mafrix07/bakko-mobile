import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../cart/widgets/cart_total.dart' show AmountRow;
import '../../catalog/catalog.dart';
import '../../catalog/catalog_controller.dart';
import '../../member/member.dart';

class OrderEarnings extends StatelessWidget {
  const OrderEarnings(this.order, {super.key});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final done = order.status == OrderStatus.done;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: done ? nightBox(20) : BoxDecoration(color: BakkoColors.greenSoft, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const Coin(36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('+${money(order.cashback)}', style: ts(18, w: 700, c: done ? BakkoColors.green : BakkoColors.greenInk)),
                Text(done ? 'Crédités sur ton compte.' : 'Crédités dès que ta commande t\'est remise.', style: ts(13, c: done ? Colors.white70 : BakkoColors.ink2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OrderDetails extends StatelessWidget {
  const OrderDetails({required this.order, required this.shop, super.key});
  final Order order;
  final Merchant shop;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final l in order.lines) OrderLineRow(l, shop: shop),
            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: BakkoColors.line)),
            if (order.deliveryFee > 0) AmountRow('Livraison', order.deliveryFee),
            AmountRow('Total', order.total, strong: true),
            const SizedBox(height: 12),
            OrderTags(order),
            if (order.address case final address?) ...[const SizedBox(height: 8), OrderAddress(address)],
          ],
        ),
      );
}

class OrderLineRow extends ConsumerWidget {
  const OrderLineRow(this.line, {required this.shop, super.key});
  final OrderLine line;
  final Merchant shop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(shownCatalogProvider).product(line.productId)?.photo ?? Product.bundledPhoto(line.productId);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Photo.product(shop, src: photo, icon: line.icon, width: 40, height: 40, radius: 12, iconSize: 18),
          const SizedBox(width: 12),
          Expanded(child: Text('${line.qty} × ${line.name}', style: ts(14, w: 600))),
          Text(money(line.price * line.qty), style: ts(14, w: 600, tabular: true)),
        ],
      ),
    );
  }
}

class OrderTags extends StatelessWidget {
  const OrderTags(this.order, {super.key});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final payment = switch (order.payment) { 'mixx' => 'Mixx by Yas', 'flooz' => 'Flooz', _ => 'Espèces' };
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Tag(order.delivery ? 'Livraison' : 'À emporter', icon: order.delivery ? LucideIcons.bike : LucideIcons.store, bg: BakkoColors.surface, fg: BakkoColors.ink2),
        Tag('$payment ${order.delivery ? 'à la livraison' : 'au retrait'}', bg: BakkoColors.surface, fg: BakkoColors.ink2),
      ],
    );
  }
}

class OrderAddress extends StatelessWidget {
  const OrderAddress(this.address, {super.key});
  final String address;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.only(top: 3), child: Icon(LucideIcons.mapPin, size: 14, color: BakkoColors.muted)),
          const SizedBox(width: 6),
          Expanded(child: Text(address, style: ts(13, c: BakkoColors.muted))),
        ],
      );
}
