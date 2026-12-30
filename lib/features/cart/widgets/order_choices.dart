import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../catalog/catalog.dart';

class CartHeading extends StatelessWidget {
  const CartHeading(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(4, 16, 4, 10), child: Text(text, style: ts(17, w: 700)));
}

/// Livraison ou à emporter.
class ModeChoice extends StatelessWidget {
  const ModeChoice({required this.shop, required this.delivery, required this.onChanged, super.key});
  final Merchant shop;
  final bool delivery;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => TwoColumns(
        children: [
          if (shop.delivery case final d?)
            ModeCard(LucideIcons.bike, 'Livraison', '${money(d.fee)}${d.eta.isEmpty ? '' : ' · ${d.eta}'}', active: delivery, onTap: () => onChanged(true)),
          ModeCard(LucideIcons.store, 'À emporter', shop.pickupEta == null ? 'Gratuit' : 'Gratuit · prêt en ${shop.pickupEta}', active: !delivery, onTap: () => onChanged(false)),
        ],
      );
}

class ModeCard extends StatelessWidget {
  const ModeCard(this.icon, this.title, this.text, {required this.active, required this.onTap, super.key});
  final IconData icon;
  final String title;
  final String text;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
        scale: .96,
        selected: active,
        onTap: () {
          Haptic.select();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: active ? BakkoColors.greenSoft : BakkoColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: active ? BakkoColors.green : BakkoColors.line, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconChip(icon, size: 36, iconSize: 20, bg: active ? BakkoColors.green : BakkoColors.surface),
              const SizedBox(height: 8),
              TitleText(title, text, size: 16, subSize: 12),
            ],
          ),
        ),
      );
}

/// Mixx, Flooz ou espèces : toujours payé à la remise.
class PaymentChoice extends StatelessWidget {
  const PaymentChoice({required this.value, required this.delivery, required this.onChanged, super.key});
  final String value;
  final bool delivery;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final who = delivery ? 'Au livreur, à la livraison' : 'Au commerçant, au retrait';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DividedCard(
          children: [
            PaymentRow('Mixx by Yas', who, icon: const WalletBadge('mixx'), active: value == 'mixx', onTap: () => onChanged('mixx')),
            PaymentRow('Flooz', who, icon: const WalletBadge('flooz'), active: value == 'flooz', onTap: () => onChanged('flooz')),
            PaymentRow(
              'Espèces',
              delivery ? 'À la livraison' : 'Au retrait',
              icon: const IconChip(LucideIcons.banknote, size: 36, iconSize: 20, bg: BakkoColors.greenSoft, fg: BakkoColors.greenInk),
              active: value == 'cash',
              onTap: () => onChanged('cash'),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 16),
          child: Text(
            'Rien à payer maintenant : tu règles ${delivery ? 'à la livraison' : 'en récupérant ta commande'}, comme d\'habitude.',
            style: ts(12, c: BakkoColors.muted, h: 1.6),
          ),
        ),
      ],
    );
  }
}

class PaymentRow extends StatelessWidget {
  const PaymentRow(this.label, this.text, {required this.icon, required this.active, required this.onTap, super.key});
  final String label;
  final String text;
  final Widget icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
        scale: 1,
        selected: active,
        onTap: () {
          Haptic.select();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [icon, const SizedBox(width: 12), Expanded(child: TitleText(label, text, subSize: 12)), CheckDot(on: active)],
          ),
        ),
      );
}
