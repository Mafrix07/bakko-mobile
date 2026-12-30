import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../../catalog/catalog.dart';
import '../../wallet/wallet.dart';
import '../../wallet/wallet_controller.dart';

/// Le solde en haut de l'accueil.
class WalletStrip extends ConsumerWidget {
  const WalletStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);
    final w = wallet.value;
    return Tap(
      scale: .99,
      onTap: () => goTab(context, ShellTab.wallet),
      child: SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ton cashback', style: ts(13, w: 500, c: BakkoColors.muted)),
                      const SizedBox(height: 4),
                      if (w == null)
                        Text('…', style: ts(28, w: 700, h: 1, c: BakkoColors.faint))
                      else
                        AnimatedMoney(w.balance, style: ts(28, w: 700, h: 1, ls: -.03)),
                    ],
                  ),
                ),
                const UseChip(),
              ],
            ),
            const SizedBox(height: 12),
            if (w == null)
              Text(wallet.hasError ? 'Solde indisponible pour le moment. Tu peux quand même scanner.' : 'On charge ton solde…', style: ts(12.5, c: BakkoColors.muted))
            else ...[
              if (w.pending > 0) ...[
                Tag('+${money(w.pending)} en attente de validation', leading: const PulseDot(), bg: BakkoColors.goldSoft, fg: BakkoColors.goldInk),
                const SizedBox(height: 12),
              ],
              if (w.lockedBonus case final bonus?) LockedBonusNote(bonus) else NextGoal(w.balance),
            ],
          ],
        ),
      ),
    );
  }
}

class UseChip extends StatelessWidget {
  const UseChip({super.key});

  @override
  Widget build(BuildContext context) => Container(
        height: 36,
        padding: const EdgeInsets.only(left: 14, right: 10),
        decoration: BoxDecoration(color: BakkoColors.ink, borderRadius: BorderRadius.circular(99)),
        child: Row(
          children: [
            Text('Utiliser', style: ts(13, w: 600, c: Colors.white)),
            const Icon(LucideIcons.chevronRight, size: 16, color: Colors.white),
          ],
        ),
      );
}

class LockedBonusNote extends StatelessWidget {
  const LockedBonusNote(this.bonus, {super.key});
  final LedgerEntry bonus;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: BakkoColors.goldSoft, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            const Icon(LucideIcons.lock, size: 16, color: BakkoColors.goldInk),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: '+${money(bonus.value)} offerts', style: ts(13, w: 600, c: BakkoColors.ink)),
                  const TextSpan(text: ' t\'attendent, débloqués à ton premier achat validé.'),
                ]),
                style: ts(13, c: BakkoColors.ink2, h: 1.375),
              ),
            ),
          ],
        ),
      );
}

/// Barre vers le premier forfait, puis vers le retrait.
class NextGoal extends StatelessWidget {
  const NextGoal(this.balance, {super.key});
  final int balance;

  @override
  Widget build(BuildContext context) {
    final first = balance < redeemMin;
    final target = first ? redeemMin : withdrawMin;
    final goal = first ? 'ton premier forfait' : 'un retrait Mixx / Flooz';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProgressBar(balance, target),
        const SizedBox(height: 8),
        if (balance >= target)
          Text('Tu peux t\'offrir $goal !', style: ts(12.5, w: 600, c: BakkoColors.greenInk))
        else
          Text.rich(
            TextSpan(children: [
              const TextSpan(text: 'Plus que '),
              TextSpan(text: money(target - balance), style: ts(12.5, w: 600, c: BakkoColors.ink)),
              TextSpan(text: ' pour $goal'),
            ]),
            style: ts(12.5, c: BakkoColors.muted),
          ),
      ],
    );
  }
}
