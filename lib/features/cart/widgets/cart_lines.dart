import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../../catalog/catalog.dart';
import '../cart.dart';

class EmptyCart extends StatelessWidget {
  const EmptyCart({super.key});

  @override
  Widget build(BuildContext context) => DetailScaffold(
        header: const PageHeader('Mon panier'),
        children: [
          EmptyState(
            icon: LucideIcons.shoppingBag,
            tone: Tone.green,
            title: 'Ton panier est vide',
            text: 'Ajoute des produits depuis une boutique qui propose la commande.',
            child: BkButton('Voir les boutiques', block: false, size: Bs.md, onTap: () => goTab(context, ShellTab.explore, const ExploreFilter(orderable: true))),
          ),
        ],
      );
}

class CartLines extends StatelessWidget {
  const CartLines({required this.shop, required this.lines, super.key});
  final Merchant shop;
  final List<(Product, int)> lines;

  @override
  Widget build(BuildContext context) => DividedCard(
        children: [
          for (final (product, qty) in lines) CartLine(product, qty: qty, shop: shop, key: ValueKey(product.id)),
          Tap(
            onTap: () => openShop(context, shop.id!),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Center(child: IconText(LucideIcons.plus, 'Ajouter des articles', size: 16, gap: 6, style: ts(14, w: 700, c: BakkoColors.greenInk))),
            ),
          ),
        ],
      );
}

class CartLine extends ConsumerWidget {
  const CartLine(this.p, {required this.qty, required this.shop, super.key});
  final Product p;
  final int qty;
  final Merchant shop;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Photo.product(shop, src: p.photo, icon: p.icon, width: 56, height: 56, radius: 16, iconSize: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(15, w: 600)),
                  if (!p.available) Text('Épuisé : retire-le pour commander', style: ts(12, w: 700, c: BakkoColors.danger)),
                  Text(money(p.price * qty), style: ts(15, w: 600, tabular: true)),
                ],
              ),
            ),
            QtyStepper(qty, max: maxQty, removable: true, onChanged: (n) => ref.read(cartProvider.notifier).setQty(p.id, n)),
          ],
        ),
      );
}
