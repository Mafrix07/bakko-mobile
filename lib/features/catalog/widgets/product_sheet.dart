import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../../cart/cart.dart';
import '../catalog.dart';
import 'product_cards.dart';

Future<void> showProduct(BuildContext context, Product p, Merchant m) => showSheet<void>(context, (_) => ProductSheet(p, m));

class ProductSheet extends ConsumerStatefulWidget {
  const ProductSheet(this.p, this.m, {super.key});
  final Product p;
  final Merchant m;

  @override
  ConsumerState<ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends ConsumerState<ProductSheet> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final (p, m) = (widget.p, widget.m);
    final total = p.price * _qty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Photo.product(m, src: p.photo, icon: p.icon, width: double.infinity, height: 220, radius: 20, iconSize: 56),
          const SizedBox(height: 16),
          Text(m.name, style: ts(13, w: 600, c: BakkoColors.muted)),
          Text(p.name, style: ts(22, w: 700, h: 1.25)),
          if (p.description case final d?)
            Padding(padding: const EdgeInsets.only(top: 6), child: Text(d, style: ts(15, c: BakkoColors.muted, h: 1.625))),
          ProductEarnings(amount: cashbackOf(total, m.rate!), rate: m.rate!),
          if (m.orderable && p.available)
            Row(
              children: [
                QtyStepper(_qty, size: 54, max: maxQty, onChanged: (v) => setState(() => _qty = v)),
                const SizedBox(width: 12),
                Expanded(
                  child: BkButton('Ajouter · ${money(total)}', onTap: () async {
                    if (await addToCart(context, ref, p, _qty) && context.mounted) Navigator.pop(context);
                  }),
                ),
              ],
            )
          else
            BuyOnSite(available: p.available),
        ],
      ),
    );
  }
}

/// « Tu récupères +250 F ».
class ProductEarnings extends StatelessWidget {
  const ProductEarnings({required this.amount, required this.rate, super.key});
  final int amount;
  final int rate;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 16, bottom: 20),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: BakkoColors.greenSoft, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tu récupères', style: ts(12, w: 600, c: BakkoColors.greenInk)),
                  Row(
                    children: [
                      const Coin(18),
                      const SizedBox(width: 6),
                      Text('+${money(amount)}', style: ts(20, w: 700, c: BakkoColors.greenInk, tabular: true)),
                    ],
                  ),
                ],
              ),
            ),
            Tag('$rate % remboursés', bg: BakkoColors.card, fg: BakkoColors.ink, size: 12.5, pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
          ],
        ),
      );
}

/// Produit vendu seulement en boutique, ou épuisé.
class BuyOnSite extends StatelessWidget {
  const BuyOnSite({required this.available, super.key});
  final bool available;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: BakkoColors.line)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(LucideIcons.store, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    available
                        ? 'À acheter sur place : paie comme d\'habitude, puis scanne le QR Bakko posé à la caisse pour récupérer ton cashback.'
                        : 'Épuisé pour le moment. Repasse plus tard !',
                    style: ts(14, c: BakkoColors.ink2, h: 1.6),
                  ),
                ),
              ],
            ),
          ),
          if (available) ...[
            const SizedBox(height: 12),
            BkButton('Je suis sur place, je scanne', variant: Bv.dark, onTap: () {
              Navigator.pop(context);
              openScanner(context);
            }),
          ],
        ],
      );
}
