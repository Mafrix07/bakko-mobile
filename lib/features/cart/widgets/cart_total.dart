import 'package:flutter/material.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../catalog/catalog.dart';
import '../cart.dart';

class CartTotal extends StatelessWidget {
  const CartTotal({required this.cart, required this.shop, required this.fee, super.key});
  final CartSummary cart;
  final Merchant shop;
  final int fee;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        child: Column(
          children: [
            AmountRow('Sous-total', cart.subtotal),
            if (fee > 0) AmountRow('Livraison', fee),
            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: BakkoColors.line)),
            AmountRow('Total', cart.subtotal + fee, strong: true),
            const SizedBox(height: 12),
            CartEarnings(cashback: cart.cashback, rate: shop.rate!),
          ],
        ),
      );
}

class AmountRow extends StatelessWidget {
  const AmountRow(this.label, this.amount, {this.strong = false, super.key});
  final String label;
  final int amount;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(vertical: strong ? 0 : 4),
        child: Row(
          children: [
            Expanded(child: Text(label, style: strong ? ts(17, w: 700) : ts(14, c: BakkoColors.muted))),
            Text(money(amount), style: strong ? ts(20, w: 700, tabular: true) : ts(15, w: 600, tabular: true)),
          ],
        ),
      );
}

class CartEarnings extends StatelessWidget {
  const CartEarnings({required this.cashback, required this.rate, super.key});
  final int cashback;
  final int rate;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: BakkoColors.greenSoft, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            const Coin(32),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  const TextSpan(text: 'Tu récupères '),
                  TextSpan(text: '+${money(cashback)}', style: ts(16, w: 700, c: BakkoColors.greenInk)),
                  TextSpan(text: ' ($rate %) dès que ta commande t\'est remise.'),
                ]),
                style: ts(14, c: BakkoColors.ink2, h: 1.375),
              ),
            ),
          ],
        ),
      );
}
