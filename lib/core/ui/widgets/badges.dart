import 'package:flutter/material.dart';

import '../theme.dart';

class CashbackBadge extends StatelessWidget {
  const CashbackBadge(this.rate, {this.boosted = false, this.small = false, this.onPhoto = true, super.key});

  final int rate;
  final bool boosted;
  final bool small;
  final bool onPhoto;

  @override
  Widget build(BuildContext context) => Container(
        height: small ? 24 : 28,
        padding: EdgeInsets.symmetric(horizontal: small ? 8 : 10),
        decoration: BoxDecoration(
          color: boosted ? BakkoColors.gold : onPhoto ? Colors.white : BakkoColors.greenSoft,
          borderRadius: BorderRadius.circular(99),
          boxShadow: onPhoto && !boosted ? const [BoxShadow(color: Color(0x2E0F172A), offset: Offset(0, 1), blurRadius: 3)] : null,
        ),
        child: Center(
          widthFactor: 1,
          child: Text('$rate %${small ? '' : ' remboursés'}',
              style: ts(small ? 12 : 12.5, w: 600, c: boosted ? BakkoColors.ink : BakkoColors.greenInk, h: 1, tabular: true)),
        ),
      );
}

class Stars extends StatelessWidget {
  const Stars(this.rating, {this.reviews, super.key});
  final double rating;
  final int? reviews;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 16, color: BakkoColors.gold),
          const SizedBox(width: 3),
          Text(rating.toStringAsFixed(1).replaceAll('.', ','), style: ts(13, w: 600, c: BakkoColors.ink)),
          if (reviews != null) Text(' ($reviews)', style: ts(13, w: 500, c: BakkoColors.muted)),
        ],
      );
}

enum Tone { green, gold, danger, neutral }

class IconChip extends StatelessWidget {
  const IconChip(this.icon, {this.size = 40, this.radius = 12, this.iconSize = 18, this.bg = BakkoColors.surface, this.fg = BakkoColors.ink, super.key});

  final IconData icon;
  final double size;
  final double radius;
  final double iconSize;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius)),
        child: Icon(icon, size: iconSize, color: fg),
      );
}

/// Petite étiquette arrondie.
class Tag extends StatelessWidget {
  const Tag(this.label, {required this.bg, required this.fg, this.icon, this.leading, this.size = 12, this.w = 600, this.pad = const EdgeInsets.symmetric(horizontal: 10, vertical: 4), super.key});

  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;
  final Widget? leading;
  final double size;
  final int w;
  final EdgeInsets pad;

  @override
  Widget build(BuildContext context) => Container(
        padding: pad,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 6)],
            if (icon != null) ...[Icon(icon, size: size + 2, color: fg), const SizedBox(width: 5)],
            Flexible(child: Text(label, style: ts(size, w: w, c: fg))),
          ],
        ),
      );
}

class CheckDot extends StatelessWidget {
  const CheckDot({this.on = true, super.key});
  final bool on;

  @override
  Widget build(BuildContext context) => Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? BakkoColors.green : null,
          border: Border.all(color: on ? BakkoColors.green : BakkoColors.line, width: 2),
        ),
        child: on ? const Icon(Icons.check_rounded, size: 16, color: BakkoColors.ink) : null,
      );
}

/// Titre et petite ligne grise dessous.
class TitleText extends StatelessWidget {
  const TitleText(this.title, this.subtitle, {this.size = 15, this.subSize = 13, this.w = 600, this.maxLines, super.key});
  final String title;
  final String subtitle;
  final double size;
  final double subSize;
  final int w;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, maxLines: maxLines, overflow: maxLines == null ? null : TextOverflow.ellipsis, style: ts(size, w: w)),
          Text(subtitle, maxLines: maxLines, overflow: maxLines == null ? null : TextOverflow.ellipsis, style: ts(subSize, c: BakkoColors.muted)),
        ],
      );
}

/// Icône et texte sur une ligne.
class IconText extends StatelessWidget {
  const IconText(this.icon, this.text, {required this.style, this.size = 14, this.gap = 4, this.iconColor, super.key});
  final IconData icon;
  final String text;
  final TextStyle style;
  final double size;
  final double gap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: size, color: iconColor ?? style.color),
          SizedBox(width: gap),
          Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
        ],
      );
}

/// Carré de couleur « M » (Mixx) ou « F » (Flooz).
class WalletBadge extends StatelessWidget {
  const WalletBadge(this.wallet, {this.size = 36, super.key});
  final String wallet;
  final double size;

  @override
  Widget build(BuildContext context) {
    final mixx = wallet == 'mixx';
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: mixx ? const Color(0xFFFFD100) : const Color(0xFF0066B3), borderRadius: BorderRadius.circular(12)),
      child: Text(mixx ? 'M' : 'F', style: ts(14, w: 600, c: mixx ? BakkoColors.ink : Colors.white, h: 1)),
    );
  }
}

/// Pastille de compteur (notifications, scans en attente).
class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {required this.bg, required this.fg, required this.ring, super.key});
  final int count;
  final Color bg;
  final Color fg;
  final Color ring;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99), border: Border.all(color: ring, width: 2)),
        child: Center(widthFactor: 1, heightFactor: 1, child: Text('$count', style: ts(10.5, w: 700, c: fg, h: 1))),
      );
}

/// L'initiale du membre dans un rond.
class InitialAvatar extends StatelessWidget {
  const InitialAvatar(this.initial, {this.radius = 20, this.font = 16, this.bg = BakkoColors.ink, this.fg = BakkoColors.green, super.key});
  final String initial;
  final double radius;
  final double font;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => CircleAvatar(radius: radius, backgroundColor: bg, child: Text(initial, style: ts(font, w: 700, c: fg)));
}
