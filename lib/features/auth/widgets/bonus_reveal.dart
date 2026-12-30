import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/burst.dart';
import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../catalog/catalog.dart';
import '../account.dart';

/// Fin d'inscription : la carte de membre et le bonus.
class BonusReveal extends StatefulWidget {
  const BonusReveal(this.account, {required this.onDone, super.key});
  final Account account;
  final VoidCallback onDone;

  @override
  State<BonusReveal> createState() => _BonusRevealState();
}

class _BonusRevealState extends State<BonusReveal> {
  late final Timer _sound;

  @override
  void initState() {
    super.initState();
    _sound = Timer(const Duration(milliseconds: 450), Haptic.coins);
  }

  @override
  void dispose() {
    _sound.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StageScaffold(
        center: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                FadeUp(delay: 150, dy: 80, ms: 600, child: FounderCard(widget.account)),
                const Positioned.fill(child: CoinBurst(count: 28, spread: 1.1)),
              ],
            ),
            const SizedBox(height: 40),
            FadeUp(delay: 800, dy: 20, child: BonusText(widget.account)),
          ],
        ),
        bottom: [FadeUp(delay: 1100, dy: 20, child: BkButton('Découvrir les boutiques', onTap: widget.onDone))],
      );
}

class FounderCard extends StatelessWidget {
  const FounderCard(this.account, {super.key});
  final Account account;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(maxWidth: 340),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF111A2E),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0x1AFFFFFF)),
          boxShadow: const [BoxShadow(color: Color(0x99000000), offset: Offset(0, 24), blurRadius: 48, spreadRadius: -20)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Wordmark(logo: 26, size: 18),
                Tag(account.founder ? 'Fondateur' : 'Membre', bg: BakkoColors.gold.withValues(alpha: .15), fg: BakkoColors.gold),
              ],
            ),
            const SizedBox(height: 32),
            Text('Membre n°', style: ts(12, w: 500, c: const Color(0x99FFFFFF))),
            Text('#${account.memberNo.toString().padLeft(4, '0')}', style: ts(28, w: 700, c: Colors.white, ls: -.02, tabular: true)),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(account.firstName ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(17, w: 600, c: Colors.white)),
                      Text('${account.neighborhood} · Lomé', style: ts(13, c: const Color(0x99FFFFFF))),
                    ],
                  ),
                ),
                Text(account.referralCode, style: ts(13, w: 700, c: BakkoColors.green).copyWith(fontFamily: 'monospace')),
              ],
            ),
          ],
        ),
      );
}

class BonusText extends StatelessWidget {
  const BonusText(this.account, {super.key});
  final Account account;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text('Bienvenue, ${account.firstName} !', style: ts(15, w: 600, c: BakkoColors.green)),
          const SizedBox(height: 8),
          if (account.founder)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [const Coin(36), Text('+${money(founderBonus)}', style: ts(44, w: 700, h: 1, ls: -.035))],
            )
          else
            Text('Ton compte est prêt', textAlign: TextAlign.center, style: ts(38, w: 700, h: 1.02, ls: -.025)),
          Container(
            constraints: const BoxConstraints(maxWidth: 300),
            margin: const EdgeInsets.only(top: 12, bottom: 16),
            child: Text(
              account.founder
                  ? 'offerts parce que tu fais partie des premiers. Ils se débloquent dès ton premier achat chez un partenaire.'
                  : 'À chaque achat chez un partenaire, une partie de ton argent revient sur ton compte Bakko.',
              textAlign: TextAlign.center,
              style: ts(15, c: Colors.white70, h: 1.6),
            ),
          ),
          if (account.founder)
            const Tag('Verrouillés jusqu\'au 1er achat', icon: LucideIcons.lock, w: 700, bg: Color(0x1AFFFFFF), fg: BakkoColors.gold, pad: EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
        ],
      );
}
