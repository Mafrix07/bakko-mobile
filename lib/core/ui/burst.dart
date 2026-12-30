import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../utils/format.dart';
import 'theme.dart';
import 'widgets.dart';

/// Joue une animation une seule fois, puis s'arrête.
class _Once extends StatelessWidget {
  const _Once({required this.ms, required this.painter});
  final int ms;
  final CustomPainter Function(double seconds) painter;

  @override
  Widget build(BuildContext context) => reduceMotion(context)
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: ExcludeSemantics(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: ms / 1000),
              duration: Duration(milliseconds: ms),
              builder: (_, t, _) => CustomPaint(painter: painter(t)),
            ),
          ),
        );
}

typedef _Piece = ({double x, double y, double fall, double size, double spin, double delay, double dur, bool flip});

/// Gerbe de pièces : elles jaillissent du centre, tournent et retombent.
class CoinBurst extends StatefulWidget {
  const CoinBurst({this.count = 26, this.spread = 1, this.seed = 0, super.key});
  final int count;
  final double spread;
  final int seed;

  @override
  State<CoinBurst> createState() => _CoinBurstState();
}

class _CoinBurstState extends State<CoinBurst> {
  late final List<_Piece> _coins = () {
    final rnd = Random(9301 + widget.seed);
    return [
      for (var i = 0; i < widget.count; i++)
        () {
          final angle = i / widget.count * pi * 2 + rnd.nextDouble() * .5;
          final power = (130 + rnd.nextDouble() * 150) * widget.spread;
          return (
            x: cos(angle) * power,
            y: sin(angle) * power * .8 - 90 * widget.spread,
            fall: 260 + rnd.nextDouble() * 220,
            size: 16 + rnd.nextDouble() * 18,
            spin: (rnd.nextDouble() - .5) * 4 * pi,
            delay: rnd.nextDouble() * .12,
            dur: 1.3 + rnd.nextDouble() * .6,
            flip: rnd.nextBool(),
          );
        }(),
    ];
  }();

  @override
  Widget build(BuildContext context) => _Once(ms: 2100, painter: (t) => _BurstPainter(_coins, t));
}

class _BurstPainter extends CustomPainter {
  const _BurstPainter(this.coins, this.t);
  final List<_Piece> coins;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const coin = CoinPainter();
    for (final c in coins) {
      final p = (t - c.delay) / c.dur;
      if (p <= 0 || p >= 1) continue;
      final up = p < .38;
      final k = up ? Curves.easeOut.transform(p / .38) : Curves.easeIn.transform((p - .38) / .62);
      final opacity = up ? k : 1 - k;
      final s = c.size * (up ? .2 + .8 * k : 1 - .1 * k);
      canvas
        ..save()
        ..translate(size.width / 2 + (up ? c.x * k : c.x * (1 + .15 * k)), size.height / 2 + (up ? c.y * k : c.y + c.fall * k))
        ..rotate(c.spin * p)
        ..scale(c.flip ? cos(p * 4 * pi).abs().clamp(.08, 1) : 1, 1)
        ..translate(-s / 2, -s / 2)
        ..saveLayer(Rect.fromLTWH(-1, -1, s + 2, s + 2), Paint()..color = Colors.white.withValues(alpha: opacity.clamp(0, 1)));
      coin.paint(canvas, Size.square(s));
      canvas
        ..restore()
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

/// Petites étincelles vertes et dorées autour d'un élément qui vient d'apparaître.
class Sparks extends StatelessWidget {
  const Sparks({this.count = 12, this.radius = 96, super.key});
  final int count;
  final double radius;

  @override
  Widget build(BuildContext context) => _Once(ms: 1200, painter: (t) => _SparksPainter(count, radius, t));
}

class _SparksPainter extends CustomPainter {
  const _SparksPainter(this.count, this.radius, this.t);
  final int count;
  final double radius;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < count; i++) {
      final p = ((t - .15 - (i % 3) * .04) / .9).clamp(0.0, 1.0);
      if (p == 0 || p == 1) continue;
      final r = Curves.easeOut.transform(p) * radius;
      final a = i / count * pi * 2;
      final life = sin(p * pi);
      canvas.drawCircle(
        size.center(Offset(cos(a) * r, sin(a) * r)),
        3.6 * life,
        Paint()..color = (i % 3 == 0 ? BakkoColors.gold : BakkoColors.green).withValues(alpha: life),
      );
    }
  }

  @override
  bool shouldRepaint(_SparksPainter old) => old.t != t;
}

/// Écran sombre plein (attente, validé, bienvenue…).
class StageScaffold extends StatelessWidget {
  const StageScaffold({required this.center, required this.bottom, super.key});
  final Widget center;
  final List<Widget> bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0B1220),
        body: DecoratedBox(
          decoration: stageBox,
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.white),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (_, box) => SingleChildScrollView(
                          clipBehavior: Clip.none,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: box.maxHeight, minWidth: box.maxWidth),
                            child: Center(child: center),
                          ),
                        ),
                      ),
                    ),
                    ...bottom,
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

/// Plein écran « l'argent tombe » : le moment fort de l'app.
Future<void> showCelebration(BuildContext context, {required int amount, required String title, String? subtitle, int? bonus}) {
  Haptic.coins();
  return Navigator.of(context).push(PageRouteBuilder<void>(
    fullscreenDialog: true,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
    pageBuilder: (_, _, _) => _Celebration(amount: amount, title: title, subtitle: subtitle, bonus: bonus),
  ));
}

class _Celebration extends StatefulWidget {
  const _Celebration({required this.amount, required this.title, this.subtitle, this.bonus});
  final int amount;
  final String title;
  final String? subtitle;
  final int? bonus;

  @override
  State<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<_Celebration> {
  Timer? _bonusSound;

  @override
  void initState() {
    super.initState();
    if (widget.bonus != null) _bonusSound = Timer(const Duration(milliseconds: 1200), Haptic.success);
  }

  @override
  void dispose() {
    _bonusSound?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StageScaffold(
        center: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                const Positioned.fill(child: Sparks()),
                const PopIn(from: 0, ms: 700, turn: -.7, child: Coin(112)),
                Positioned.fill(child: CoinBurst(count: 30, spread: 1.2, seed: widget.amount)),
              ],
            ),
            const SizedBox(height: 24),
            FadeUp(delay: 250, child: Text(widget.title, style: ts(15, w: 600, c: BakkoColors.green))),
            const SizedBox(height: 8),
            PopIn(from: .7, delay: 300, child: AnimatedMoney(widget.amount, prefix: '+', ms: 1200, style: ts(56, w: 700, c: Colors.white, h: 1, ls: -.035))),
            if (widget.subtitle != null)
              FadeUp(
                delay: 550,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(widget.subtitle!, textAlign: TextAlign.center, style: ts(15, c: Colors.white70, h: 1.6)),
                ),
              ),
            if (widget.bonus case final bonus?)
              FadeUp(
                delay: 1100,
                child: Container(
                  margin: const EdgeInsets.only(top: 20),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: BakkoColors.gold.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: BakkoColors.gold.withValues(alpha: .3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.lockOpen, size: 24, color: BakkoColors.gold),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text.rich(TextSpan(children: [
                          TextSpan(text: '+${money(bonus)} débloqués !\n', style: ts(14, w: 700, c: BakkoColors.gold)),
                          TextSpan(text: 'Ton bonus Membre Fondateur est sur ton compte.', style: ts(14, c: Colors.white70)),
                        ])),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        bottom: [FadeUp(delay: widget.bonus == null ? 800 : 1400, dy: 20, child: BkButton('Trop bien !', onTap: () => Navigator.pop(context)))],
      );
}

/// Grand rond coloré au centre d'un écran sombre.
class StageDisc extends StatelessWidget {
  const StageDisc(this.icon, {this.bg = BakkoColors.green, this.fg = BakkoColors.ink, this.size = 64, super.key});
  final IconData icon;
  final Color bg;
  final Color fg;
  final double size;

  @override
  Widget build(BuildContext context) => PopIn(from: .4, child: IconChip(icon, size: 112, radius: 56, iconSize: size, bg: bg, fg: fg));
}
