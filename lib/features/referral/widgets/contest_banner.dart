import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';

class ContestBanner extends StatelessWidget {
  const ContestBanner({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(child: Image.asset('assets/img/amis.webp', fit: BoxFit.cover, alignment: const Alignment(0, -.6), cacheWidth: 1080, excludeFromSemantics: true)),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [for (final a in const [1.0, .7, .1]) BakkoColors.ink.withValues(alpha: a)],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 160, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconText(LucideIcons.trophy, 'Concours Top Parrain', size: 16, gap: 6, style: ts(13, w: 600, c: BakkoColors.green)),
                  const SizedBox(height: 6),
                  Text('${money(50000)} à gagner en invitant tes amis', style: ts(28, w: 700, c: Colors.white, h: 1.05, ls: -.02)),
                  const SizedBox(height: 8),
                  Text('Les 3 membres qui font venir le plus d\'amis actifs se partagent la cagnotte au lancement.', style: ts(14, c: Colors.white70, h: 1.6)),
                ],
              ),
            ),
          ],
        ),
      );
}

class PrizeRow extends StatelessWidget {
  const PrizeRow({super.key});

  @override
  Widget build(BuildContext context) => const Row(
        spacing: 10,
        children: [
          Expanded(child: PrizeCard('1er', 25000, bg: BakkoColors.goldSoft, fg: BakkoColors.goldInk, delay: 100)),
          Expanded(child: PrizeCard('2e', 15000, bg: Color(0xFFEEF2F6), fg: Color(0xFF475569), delay: 180)),
          Expanded(child: PrizeCard('3e', 10000, bg: Color(0xFFFBEDE3), fg: Color(0xFFA0522D), delay: 260)),
        ],
      );
}

class PrizeCard extends StatelessWidget {
  const PrizeCard(this.rank, this.amount, {required this.bg, required this.fg, required this.delay, super.key});
  final String rank;
  final int amount;
  final Color bg;
  final Color fg;
  final int delay;

  @override
  Widget build(BuildContext context) => FadeUp(
        delay: delay,
        child: SurfaceCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              IconChip(LucideIcons.medal, size: 44, radius: 16, iconSize: 22, bg: bg, fg: fg),
              const SizedBox(height: 4),
              FittedBox(child: Text(money(amount), style: ts(16, w: 600, tabular: true))),
              Text('$rank place', style: ts(12, w: 600, c: BakkoColors.muted)),
            ],
          ),
        ),
      );
}
