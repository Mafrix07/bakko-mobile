import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../cart.dart';

/// Barre flottante « Voir le panier ».
class CartBar extends ConsumerWidget {
  const CartBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartSummaryProvider);
    if (cart.count == 0 || cart.merchant == null) return const SizedBox.shrink();
    return FadeUp(
      dy: 60,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: PopIn(
          key: ValueKey(cart.count),
          from: 1.05,
          ms: 300,
          child: Tap(
            scale: .97,
            onTap: () {
              Haptic.tap();
              openCart(context);
            },
            child: Container(
              height: 60,
              padding: const EdgeInsets.only(left: 12, right: 16),
              decoration: BoxDecoration(color: BakkoColors.ink, borderRadius: BorderRadius.circular(18), boxShadow: floatShadow),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const IconChip(LucideIcons.shoppingBag, iconSize: 20, bg: BakkoColors.green),
                      Positioned(
                        right: -8,
                        top: -8,
                        child: Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: BakkoColors.gold, shape: BoxShape.circle, border: Border.all(color: BakkoColors.ink, width: 2)),
                          child: Text('${cart.count}', style: ts(11, w: 700, c: BakkoColors.ink, h: 1)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Voir le panier', style: ts(15, w: 600, c: Colors.white, h: 1.25)),
                        Row(
                          children: [
                            const Coin(12),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text('+${money(cart.cashback)} de cashback',
                                  maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(12, w: 600, c: BakkoColors.green)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(money(cart.subtotal), style: ts(16, w: 700, c: Colors.white, tabular: true)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
