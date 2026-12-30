import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../../member/member.dart';

class NoticeTile extends StatelessWidget {
  const NoticeTile(this.notice, {super.key});
  final Notice notice;

  @override
  Widget build(BuildContext context) => notice.link == null
      ? NoticeCard(notice)
      : Tap(scale: .99, onTap: () => openLink(context, notice.link!), child: NoticeCard(notice));
}

class NoticeCard extends StatelessWidget {
  const NoticeCard(this.n, {super.key});
  final Notice n;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: n.read ? BakkoColors.card : BakkoColors.greenSoft,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: n.read ? const Color(0x0F0F172A) : BakkoColors.green.withValues(alpha: .3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NoticeIcon(n.kind),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n.title, style: ts(15, w: 600, h: 1.375)),
                  const SizedBox(height: 2),
                  Text(n.body, style: ts(13, c: BakkoColors.ink2, h: 1.6)),
                  const SizedBox(height: 4),
                  Text(timeAgo(n.createdAt), style: ts(12, c: BakkoColors.muted)),
                ],
              ),
            ),
            if (!n.read) const UnreadDot(),
          ],
        ),
      );
}

class NoticeIcon extends StatelessWidget {
  const NoticeIcon(this.kind, {super.key});
  final String kind;

  @override
  Widget build(BuildContext context) {
    final (icon, bg, fg) = switch (kind) {
      'gain' => (LucideIcons.coins, BakkoColors.goldSoft, BakkoColors.goldInk),
      'order' => (LucideIcons.bike, BakkoColors.ink, Colors.white),
      'promo' => (LucideIcons.flame, const Color(0xFFFFF0E3), const Color(0xFFE2620B)),
      _ => (LucideIcons.sparkles, BakkoColors.greenSoft, BakkoColors.greenInk),
    };
    return IconChip(icon, size: 44, radius: 16, bg: bg, fg: fg);
  }
}

class UnreadDot extends StatelessWidget {
  const UnreadDot({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: 8,
        height: 8,
        margin: const EdgeInsets.only(top: 6, left: 8),
        decoration: const BoxDecoration(color: BakkoColors.green, shape: BoxShape.circle),
      );
}
