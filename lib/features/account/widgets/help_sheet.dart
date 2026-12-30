import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';

class HelpSheet extends StatelessWidget {
  const HelpSheet({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Comment ça marche ?', style: ts(22, w: 700, ls: -.02)),
            const SizedBox(height: 4),
            const HelpStep(LucideIcons.shoppingBag, 'Achète chez un partenaire', 'Sur place ou en commandant dans l\'app. Tu paies comme d\'habitude : espèces, Mixx by Yas ou Flooz.'),
            const HelpStep(LucideIcons.scanLine, 'Scanne le QR à la caisse', 'Entre le montant payé. Le vendeur valide en 2 secondes.'),
            const HelpStep(LucideIcons.coins, 'Ton argent revient', 'Ton cashback tombe sur ton compte Bakko.', gold: true),
            const HelpStep(LucideIcons.wifi, 'Utilise-le', 'Forfait internet ou appel dès 200 F, retrait Mixx / Flooz dès 10 000 F.'),
            const SizedBox(height: 16),
            const MoneyOrigin(),
            const SizedBox(height: 20),
            BkButton('Compris', onTap: () => Navigator.pop(context)),
          ],
        ),
      );
}

class HelpStep extends StatelessWidget {
  const HelpStep(this.icon, this.title, this.text, {this.gold = false, super.key});
  final IconData icon;
  final String title;
  final String text;
  final bool gold;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: BakkoColors.surface, borderRadius: BorderRadius.circular(16)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconChip(icon, bg: gold ? BakkoColors.goldSoft : BakkoColors.card, fg: gold ? BakkoColors.goldInk : BakkoColors.ink),
            const SizedBox(width: 12),
            Expanded(child: TitleText(title, text, size: 16, subSize: 14, w: 700)),
          ],
        ),
      );
}

class MoneyOrigin extends StatelessWidget {
  const MoneyOrigin({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: BakkoColors.greenSoft, borderRadius: BorderRadius.circular(16)),
        child: Text.rich(
          TextSpan(children: [
            TextSpan(text: 'D\'où vient l\'argent ? ', style: ts(13, w: 700, c: BakkoColors.ink)),
            const TextSpan(
              text: 'Les commerçants partenaires paient une petite commission à Bakko pour chaque client qu\'on leur amène. '
                  'Bakko t\'en reverse la plus grande partie. Tu ne paies jamais rien.',
            ),
          ]),
          style: ts(13, c: BakkoColors.ink2, h: 1.6),
        ),
      );
}
