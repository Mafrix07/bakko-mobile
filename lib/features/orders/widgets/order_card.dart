import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../../catalog/catalog.dart';
import '../../catalog/catalog_controller.dart';
import '../../member/member.dart';
import '../order_screen.dart';

/// Boutique d'une commande, même si elle a quitté le catalogue.
final orderShopProvider = Provider.family<Merchant, String>(
  (ref, id) => ref.watch(shownCatalogProvider).byId(id) ?? Merchant(id: id, name: 'Boutique', code: '', rate: null, quarter: ''),
);

class OrderCard extends ConsumerWidget {
  const OrderCard(this.order, {super.key});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(orderShopProvider(order.merchantId));
    return Tap(
      scale: .99,
      onTap: () => open(context, OrderScreen(id: order.id)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: cardBox(22),
        child: Row(
          children: [
            Photo.merchant(shop, width: 56, height: 56, radius: 16, iconSize: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleText(shop.name, 'n°${order.number} · ${timeAgo(order.createdAt)} · ${money(order.total)}', subSize: 12, maxLines: 1),
                  const SizedBox(height: 6),
                  OrderStatusPill(order),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, size: 20, color: BakkoColors.faint),
          ],
        ),
      ),
    );
  }
}

class OrderStatusPill extends StatelessWidget {
  const OrderStatusPill(this.order, {super.key});
  final Order order;

  @override
  Widget build(BuildContext context) => switch (order.status) {
        OrderStatus.sent => const Pill('Envoyée', tone: Tone.gold),
        OrderStatus.accepted => const Pill('En préparation', tone: Tone.gold),
        OrderStatus.ready => Pill(order.delivery ? 'En route' : 'Prête', tone: Tone.gold),
        OrderStatus.done => const Pill('Remise', tone: Tone.green),
        OrderStatus.cancelled => const Pill('Annulée'),
      };
}
