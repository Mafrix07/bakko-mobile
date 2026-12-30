import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import '../widgets.dart';

class PageHeader extends StatelessWidget {
  const PageHeader(this.title, {this.subtitle, this.right, super.key});
  final String title;
  final String? subtitle;
  final Widget? right;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: BakkoColors.surface,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  BkIconButton(LucideIcons.chevronLeft, label: 'Retour', onTap: () => Navigator.maybePop(context)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(19, w: 700, h: 1.25, ls: -.02)),
                        ),
                        if (subtitle != null)
                          Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(13, c: BakkoColors.muted)),
                      ],
                    ),
                  ),
                  ?right,
                ],
              ),
            ),
          ),
        ),
      );
}

/// Écran de détail : en-tête fixe, contenu qui défile, barre d'action facultative en bas.
class DetailScaffold extends StatelessWidget {
  const DetailScaffold({required this.header, required this.children, this.bottom, this.onRefresh, super.key});

  final Widget header;
  final List<Widget> children;
  final Widget? bottom;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 0, 16, 40 + (bottom == null ? MediaQuery.paddingOf(context).bottom : 0)),
      children: children,
    );
    return Scaffold(
      body: Column(
        children: [
          header,
          Expanded(
            child: FadeUp(
              child: onRefresh == null
                  ? list
                  : RefreshIndicator(onRefresh: onRefresh!, color: BakkoColors.greenInk, backgroundColor: Colors.white, child: list),
            ),
          ),
          if (bottom != null)
            DecoratedBox(
              decoration: const BoxDecoration(color: BakkoColors.card, border: Border(top: BorderSide(color: BakkoColors.line))),
              child: SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 14), child: bottom)),
            ),
        ],
      ),
    );
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, this.max, {super.key});
  final num value;
  final num max;

  @override
  Widget build(BuildContext context) {
    final pct = max > 0 ? (value / max).clamp(0.0, 1.0) : 0.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: 8,
        color: BakkoColors.line,
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: pct),
          duration: reduceMotion(context) ? Duration.zero : const Duration(seconds: 1),
          curve: easeOutExpo,
          builder: (_, v, _) => FractionallySizedBox(
            widthFactor: v,
            child: const DecoratedBox(
              decoration: BoxDecoration(color: BakkoColors.green, borderRadius: BorderRadius.all(Radius.circular(99))),
              child: SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {this.onAll, super.key});
  final String title;
  final VoidCallback? onAll;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Text(title, style: ts(18, w: 700, ls: -.02))),
            if (onAll != null)
              Tap(onTap: onAll, child: Text('Tout voir', style: ts(13, w: 600, c: BakkoColors.greenInk))),
          ],
        ),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({required this.icon, required this.title, this.text, this.child, this.tone = Tone.neutral, super.key});

  final IconData icon;
  final String title;
  final String? text;
  final Widget? child;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      Tone.green => (BakkoColors.greenSoft, BakkoColors.greenInk),
      Tone.gold => (BakkoColors.goldSoft, BakkoColors.goldInk),
      _ => (BakkoColors.card, BakkoColors.ink),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        children: [
          PopIn(
            from: .85,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20), boxShadow: tone == Tone.neutral ? cardShadow : null),
              child: Icon(icon, size: 28, color: fg),
            ),
          ),
          const SizedBox(height: 20),
          Text(title, textAlign: TextAlign.center, style: ts(17, w: 700, ls: -.02)),
          if (text != null)
            Container(
              constraints: const BoxConstraints(maxWidth: 280),
              margin: const EdgeInsets.only(top: 6),
              child: Text(text!, textAlign: TextAlign.center, style: ts(14, c: BakkoColors.muted, h: 1.625)),
            ),
          if (child != null) ...[const SizedBox(height: 20), child!],
        ],
      ),
    );
  }
}

/// Carte blanche dont les lignes sont séparées par un filet.
class DividedCard extends StatelessWidget {
  const DividedCard({required this.children, this.pad = EdgeInsets.zero, super.key});
  final List<Widget> children;
  final EdgeInsets pad;

  @override
  Widget build(BuildContext context) => Container(
        decoration: cardBox(),
        padding: pad,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, c) in children.indexed) ...[
              if (i > 0) const Divider(height: 1, thickness: 1, color: BakkoColors.line),
              c,
            ],
          ],
        ),
      );
}

/// Deux cartes côte à côte, de même hauteur.
class TwoColumns extends StatelessWidget {
  const TwoColumns({required this.children, super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (var i = 0; i < children.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: children[i]),
                  const SizedBox(width: 12),
                  Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox()),
                ],
              ),
            ),
          ],
        ],
      );
}

/// Grand titre d'un onglet.
class TabTitle extends StatelessWidget {
  const TabTitle(this.text, {this.pad = const EdgeInsets.symmetric(horizontal: 16), super.key});
  final String text;
  final EdgeInsets pad;

  @override
  Widget build(BuildContext context) => Padding(
        padding: pad,
        child: Align(alignment: Alignment.centerLeft, child: Semantics(header: true, child: Text(text, style: ts(26, w: 700, ls: -.025)))),
      );
}
