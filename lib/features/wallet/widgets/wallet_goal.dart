import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../../catalog/catalog.dart';
import '../../referral/referral_screen.dart';
import '../wallet.dart';

class LockedBonusCard extends StatelessWidget {
  const LockedBonusCard(this.bonus, {super.key});
  final LedgerEntry bonus;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: BakkoColors.goldSoft,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: BakkoColors.gold.withValues(alpha: .3)),
        ),
        child: Row(
          children: [
            const IconChip(LucideIcons.lock, size: 44, iconSize: 20, bg: Colors.white, fg: BakkoColors.goldInk),
            const SizedBox(width: 14),
            Expanded(child: TitleText('+${money(bonus.value)} bonus Fondateur', 'Débloqué à ton premier achat validé chez un partenaire.')),
          ],
        ),
      );
}

class WithdrawGoal extends StatelessWidget {
  const WithdrawGoal(this.balance, {super.key});
  final int balance;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text('Objectif retrait Mixx / Flooz', style: ts(15, w: 600)),
                  Text('${money(balance.clamp(0, withdrawMin))} / ${money(withdrawMin)}', style: ts(13, w: 500, c: BakkoColors.muted, tabular: true)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ProgressBar(balance, withdrawMin),
            const SizedBox(height: 8),
            Text(
              balance >= withdrawMin
                  ? 'Bravo, tu peux retirer ton argent !'
                  : 'Encore ${money(withdrawMin - balance)}. En attendant, tes forfaits sont dispo dès ${money(redeemMin)}.',
              style: ts(13, c: BakkoColors.muted),
            ),
          ],
        ),
      );
}

class EarnedTotalCard extends StatelessWidget {
  const EarnedTotalCard(this.earned, {super.key});
  final int earned;

  @override
  Widget build(BuildContext context) => Tap(
        scale: .99,
        onTap: () => open(context, const ReferralScreen()),
        child: SurfaceCard(
          child: Row(
            children: [
              const IconChip(LucideIcons.gift, size: 44, iconSize: 20, bg: BakkoColors.greenSoft, fg: BakkoColors.greenInk),
              const SizedBox(width: 12),
              Expanded(child: TitleText('Depuis le début : +${money(earned)}', 'Invite tes amis à faire pareil')),
              const Icon(LucideIcons.chevronRight, size: 20, color: BakkoColors.faint),
            ],
          ),
        ),
      );
}
