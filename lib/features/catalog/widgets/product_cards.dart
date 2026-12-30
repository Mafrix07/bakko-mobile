import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../cart/cart.dart';
import '../catalog.dart';
import '../catalog_controller.dart';
import 'product_sheet.dart';

/// Ajoute au panier ; s'il vient d'une autre boutique, demande avant de le vider.
Future<bool> addToCart(BuildContext context, WidgetRef ref, Product product, [int qty = 1]) async {
  final cart = ref.read(cartProvider.notifier);
  if (cart.add(product, qty)) {
    Haptic.pop();
    return true;
  }
  Haptic.error();
  final catalog = ref.read(shownCatalogProvider);
  final from = catalog.byId(ref.read(cartProvider).merchantId)?.name ?? 'une autre boutique';
  final to = catalog.byId(product.merchantId)?.name ?? 'cette boutique';
  final replace = await confirmSheet(
    context,
    icon: LucideIcons.shoppingBag,
    title: 'Nouveau panier ?',
    text: 'Ton panier contient déjà des articles de $from. Une commande = une boutique. On le vide pour commander chez $to ?',
    yes: 'Vider et ajouter',
    no: 'Garder mon panier',
  );
  if (!replace || !context.mounted) return false;
  cart
    ..clear()
    ..add(product, qty);
  showSuccess(context, 'Nouveau panier créé', bottom: 160);
  return true;
}

/// Lignes de menu séparées par un filet, dans une carte.
class ProductList extends StatelessWidget {
  const ProductList(this.products, {this.showMerchant = false, super.key});
  final Iterable<Product> products;
  final bool showMerchant;

  @override
  Widget build(BuildContext context) => DividedCard(
        pad: const EdgeInsets.symmetric(horizontal: 16),
        children: [for (final p in products) ProductCard(p, showMerchant: showMerchant, key: ValueKey(p.id))],
      );
}

/// Le texte à gauche, la vignette et le bouton « + » à droite.
class ProductCard extends ConsumerStatefulWidget {
  const ProductCard(this.product, {this.showMerchant = false, super.key});
  final Product product;
  final bool showMerchant;

  @override
  ConsumerState<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<ProductCard> {
  int _fly = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final m = ref.watch(shownCatalogProvider).byId(p.merchantId);
    if (m == null) return const SizedBox.shrink();
    final inCart = ref.watch(cartProvider.select((c) => c.items[p.id] ?? 0));
    final earn = cashbackOf(p.price, m.rate!);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Opacity(
            opacity: p.available ? 1 : .5,
            child: Tap(
              scale: .985,
              onTap: () => showProduct(context, p, m),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: ProductInfo(p, shop: m, earn: earn, showMerchant: widget.showMerchant)),
                  const SizedBox(width: 12),
                  Photo.product(m, src: p.photo, icon: p.icon, width: 88, height: 88, radius: 14, iconSize: 32),
                ],
              ),
            ),
          ),
          if (m.orderable && p.available)
            Positioned(
              right: -6,
              bottom: -6,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  AddButton(
                    label: 'Ajouter ${p.name} au panier',
                    inCart: inCart,
                    onTap: () async {
                      if (await addToCart(context, ref, p) && mounted) setState(() => _fly++);
                    },
                  ),
                  if (_fly > 0 && !reduceMotion(context)) Positioned(top: -8, child: FlyingEarn(earn, key: ValueKey(_fly))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// « +150 F » avec la pièce.
class EarnTag extends StatelessWidget {
  const EarnTag(this.value, {super.key});
  final int value;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Coin(13),
          const SizedBox(width: 3),
          Text('+${money(value)}', style: ts(12.5, w: 600, c: BakkoColors.greenInk, tabular: true)),
        ],
      );
}

class ProductInfo extends StatelessWidget {
  const ProductInfo(this.p, {required this.shop, required this.earn, required this.showMerchant, super.key});
  final Product p;
  final Merchant shop;
  final int earn;
  final bool showMerchant;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showMerchant) Text(shop.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(12, w: 500, c: BakkoColors.muted)),
          Text(p.name, style: ts(15, w: 600, h: 1.375)),
          if (p.description case final d?)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(d, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(13, c: BakkoColors.muted, h: 1.375)),
            ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(money(p.price), style: ts(15, w: 700, tabular: true)),
              EarnTag(earn),
              if (!p.available)
                Text('Épuisé', style: ts(11, w: 600, c: BakkoColors.muted))
              else if (p.popular && !showMerchant)
                IconText(LucideIcons.flame, 'Populaire', size: 12, gap: 2, style: ts(11, w: 600, c: const Color(0xFFC2410C))),
            ],
          ),
        ],
      );
}

/// Bouton « + » qui devient la quantité au panier.
class AddButton extends StatelessWidget {
  const AddButton({required this.label, required this.inCart, required this.onTap, super.key});
  final String label;
  final int inCart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
        scale: .85,
        label: label,
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: inCart > 0 ? BakkoColors.ink : BakkoColors.card,
            shape: BoxShape.circle,
            border: Border.all(color: BakkoColors.card, width: 3),
            boxShadow: inCart > 0 ? null : const [BoxShadow(color: Color(0x290F172A), offset: Offset(0, 2), blurRadius: 5, spreadRadius: -2)],
          ),
          alignment: Alignment.center,
          child: PopIn(
            key: ValueKey(inCart),
            ms: 300,
            child: inCart > 0
                ? Text('$inCart', style: ts(14, w: 700, c: Colors.white, h: 1, tabular: true))
                : const Icon(LucideIcons.plus, size: 18, color: BakkoColors.ink),
          ),
        ),
      );
}

/// Le cashback qui s'envole après un ajout.
class FlyingEarn extends StatelessWidget {
  const FlyingEarn(this.value, {super.key});
  final int value;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 750),
          curve: Curves.easeOut,
          builder: (_, t, child) => Opacity(opacity: 1 - t, child: Transform.translate(offset: Offset(0, -34 * t), child: child)),
          child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: cardBox(99), child: EarnTag(value)),
        ),
      );
}
