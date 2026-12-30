import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../../payout/payout_kind.dart';
import '../../payout/payout_screen.dart';
import '../wallet.dart';

/// La carte sombre du solde, avec les trois façons de l'utiliser.
class BalanceCard extends StatelessWidget {
  const BalanceCard(this.wallet, {required this.waiting, super.key});
  final Wallet wallet;
  final int waiting;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: nightBox(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Solde disponible', style: ts(13, w: 500, c: Colors.white60))),
                const PopIn(from: .5, delay: 100, turn: -1.57, child: Coin(26)),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedMoney(wallet.balance, ms: 1100, style: ts(44, w: 700, c: Colors.white, h: 1, ls: -.03)),
            const SizedBox(height: 12),
            BalanceTags(wallet, waiting: waiting),
            const SizedBox(height: 20),
            UseActions(wallet.balance),
          ],
        ),
      );
}

class BalanceTags extends StatelessWidget {
  const BalanceTags(this.wallet, {required this.waiting, super.key});
  final Wallet wallet;
  final int waiting;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (wallet.pending > 0)
            Tag('+${money(wallet.pending)} en attente', leading: const PulseDot(), bg: BakkoColors.gold.withValues(alpha: .15), fg: BakkoColors.gold),
          if (waiting > 0)
            Tag('$waiting ${waiting > 1 ? 'scans' : 'scan'} en attente d\'envoi', icon: LucideIcons.cloudOff, bg: const Color(0x26FFFFFF), fg: Colors.white),
          Tag('+${money(wallet.earnedMonth(DateTime.now()))} ce mois-ci', bg: const Color(0x1AFFFFFF), fg: const Color(0xCCFFFFFF)),
        ],
      );
}

class UseActions extends StatelessWidget {
  const UseActions(this.balance, {super.key});
  final int balance;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Expanded(child: UseAction(PayoutKind.internet, 'Forfait internet', balance: balance)),
            Expanded(child: UseAction(PayoutKind.call, 'Forfait appel', balance: balance)),
            Expanded(child: UseAction(PayoutKind.withdraw, 'Retirer', balance: balance)),
          ],
        ),
      );
}

class UseAction extends StatelessWidget {
  const UseAction(this.kind, this.label, {required this.balance, super.key});
  final PayoutKind kind;
  final String label;
  final int balance;

  @override
  Widget build(BuildContext context) {
    final ok = balance >= kind.min;
    return Tap(
      scale: .95,
      onTap: () {
        Haptic.tap();
        open(context, PayoutScreen(kind: kind));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        decoration: BoxDecoration(color: const Color(0x12FFFFFF), borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            IconChip(kind.icon, size: 36, radius: 18, bg: ok ? BakkoColors.green : const Color(0x1AFFFFFF), fg: ok ? BakkoColors.ink : Colors.white70),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: ts(12, w: 500, c: const Color(0xD9FFFFFF), h: 1.25)),
          ],
        ),
      ),
    );
  }
}
