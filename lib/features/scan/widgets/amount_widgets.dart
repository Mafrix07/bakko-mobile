import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../catalog/catalog.dart';
import '../scan_screen.dart';

class AmountTopBar extends StatelessWidget {
  const AmountTopBar(this.shop, {super.key});
  final Merchant shop;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Row(
          children: [
            BkIconButton(LucideIcons.x, label: 'Retour', bg: BakkoColors.surface, shadow: false,
                onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const ScanScreen()))),
            const SizedBox(width: 12),
            Photo.merchant(shop, width: 40, height: 40, radius: 12, iconSize: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(shop.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(15, w: 700)),
                  Text(shop.rate == null ? 'Boutique vérifiée à l\'envoi' : '${shop.rate} % remboursés', style: ts(12, w: 600, c: BakkoColors.greenInk)),
                ],
              ),
            ),
          ],
        ),
      );
}

class BigAmount extends StatelessWidget {
  const BigAmount(this.amount, {super.key});
  final int amount;

  @override
  Widget build(BuildContext context) {
    final color = amount == 0 ? BakkoColors.line : BakkoColors.ink;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text.rich(TextSpan(children: [
        TextSpan(text: number(amount), style: ts(56, w: 700, c: color, h: 1, ls: -.035, tabular: true)),
        TextSpan(text: '\u00a0F', style: ts(28, w: 700, c: color, h: 1)),
      ])),
    );
  }
}

class EarnPreview extends StatelessWidget {
  const EarnPreview({required this.amount, required this.earn, super.key});
  final int amount;

  /// null : boutique jamais vue, taux inconnu.
  final int? earn;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
        opacity: amount == 0 ? .35 : 1,
        duration: const Duration(milliseconds: 200),
        child: Tag(
          earn == null ? 'Cashback calculé à l\'envoi' : 'Tu gagnes +${money(earn!)}',
          leading: const Coin(20),
          size: 17,
          w: 700,
          bg: amount == 0 ? BakkoColors.surface : BakkoColors.greenSoft,
          fg: BakkoColors.greenInk,
          pad: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        ),
      );
}

class QuickAmounts extends StatelessWidget {
  const QuickAmounts({required this.onPick, super.key});
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(spacing: 8, children: [for (final v in const [500, 1000, 2500, 5000]) SmallChip(money(v), onTap: () => onPick(v))]),
      );
}

class PaymentChips extends StatelessWidget {
  const PaymentChips({required this.value, required this.onPick, super.key});
  final String value;
  final ValueChanged<String> onPick;

  static const _payments = {'cash': 'Espèces', 'mixx': 'Mixx', 'flooz': 'Flooz'};

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          spacing: 8,
          children: [
            Text('Payé en', style: ts(13, w: 600, c: BakkoColors.muted)),
            for (final MapEntry(:key, value: label) in _payments.entries) SmallChip(label, selected: value == key, onTap: () => onPick(key)),
          ],
        ),
      );
}

/// [selected] null : simple raccourci, avec un contour.
class SmallChip extends StatelessWidget {
  const SmallChip(this.label, {required this.onTap, this.selected, super.key});
  final String label;
  final VoidCallback onTap;
  final bool? selected;

  @override
  Widget build(BuildContext context) => Tap(
        selected: selected,
        onTap: () {
          Haptic.select();
          onTap();
        },
        child: Container(
          height: 36,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: switch (selected) { null => null, true => BakkoColors.ink, false => BakkoColors.surface },
            borderRadius: BorderRadius.circular(99),
            border: selected == null ? Border.all(color: BakkoColors.line) : null,
          ),
          child: Text(label, style: ts(13, w: 700, c: selected ?? false ? Colors.white : BakkoColors.ink2)),
        ),
      );
}
