import 'package:flutter/material.dart';

import '../../../core/ui/burst.dart';
import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../../catalog/catalog.dart';
import '../../wallet/wallet.dart';
import 'scan_stage.dart';

class ScanPending extends StatelessWidget {
  const ScanPending({required this.entry, required this.shop, super.key});
  final LedgerEntry entry;
  final Merchant shop;

  @override
  Widget build(BuildContext context) {
    final gain = '+${money(entry.value)}';
    final accepted = entry.detail?.startsWith('Validé par le vendeur') ?? false;
    return ScanStage(
      icon: Waves(child: ShopDisc(shop)),
      text: accepted
          ? [
              const StageTitle('Le vendeur a validé'),
              StageText([const TextSpan(text: 'Tes '), Strong(gain, BakkoColors.green), const TextSpan(text: ' arrivent très vite sur ton compte. Tu seras prévenu.')]),
            ]
          : [
              const StageTitle('Montre ton écran au vendeur'),
              StageText([
                TextSpan(text: '${shop.name} confirme ton achat de '),
                Strong(money(entry.amount), Colors.white),
                const TextSpan(text: '. Tes '),
                Strong(gain, BakkoColors.green),
                const TextSpan(text: ' tombent dès qu\'il valide.'),
              ]),
            ],
      buttons: [
        BkButton('Continuer', variant: Bv.glass, onTap: () => goTab(context, ShellTab.home)),
        const SizedBox(height: 10),
        Text('Tu peux fermer l\'app : ton gain apparaîtra dans « Gains » dès que c\'est validé.',
            textAlign: TextAlign.center, style: ts(12, c: Colors.white60, h: 1.6)),
      ],
    );
  }
}

class ShopDisc extends StatelessWidget {
  const ShopDisc(this.shop, {super.key});
  final Merchant shop;

  @override
  Widget build(BuildContext context) => Container(
        width: 112,
        height: 112,
        alignment: Alignment.center,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x1AFFFFFF)),
        child: Photo.merchant(shop, width: 80, height: 80, radius: 40, iconSize: 36),
      );
}

class ScanValidated extends StatelessWidget {
  const ScanValidated({required this.entry, required this.shop, super.key});
  final LedgerEntry entry;
  final Merchant shop;

  @override
  Widget build(BuildContext context) => ScanStage(
        icon: const StageDisc(Icons.check_rounded),
        text: [
          Text('Achat validé', style: ts(15, w: 600, c: BakkoColors.green)),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(spacing: 8, children: [const Coin(36), Text('+${money(entry.value)}', style: ts(44, w: 700, h: 1, ls: -.035, tabular: true))]),
          ),
          StageText.plain('sur ton achat de ${money(entry.amount)} chez ${shop.name}.'),
        ],
        buttons: [
          BkButton('Retour à l\'accueil', onTap: () => goTab(context, ShellTab.home)),
          StageLink('Voir mes gains', onTap: () => goTab(context, ShellTab.wallet)),
        ],
      );
}

class ScanRefused extends StatelessWidget {
  const ScanRefused(this.entry, {super.key});
  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) => ScanStage(
        icon: const StageDisc(Icons.close_rounded, bg: BakkoColors.danger, fg: Colors.white),
        text: [
          const StageTitle('Achat non validé'),
          StageText.plain(entry.detail ?? 'Le vendeur n\'a pas reconnu ce montant. Vérifie avec lui et refais le scan.'),
        ],
        buttons: [
          BkButton('Refaire le scan', onTap: () => scanAgain(context)),
          StageLink('Retour à l\'accueil', onTap: () => goTab(context, ShellTab.home)),
        ],
      );
}
