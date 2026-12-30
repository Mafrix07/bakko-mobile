import 'dart:math';

import 'package:flutter/material.dart';

import '../../utils/format.dart';
import '../theme.dart';

const easeOutExpo = Cubic(.16, 1, .3, 1);

bool reduceMotion(BuildContext context) => MediaQuery.disableAnimationsOf(context);

/// Apparition douce : monte de 10 px en se révélant.
class FadeUp extends StatelessWidget {
  const FadeUp({required this.child, this.delay = 0, this.dy = 10, this.ms = 280, super.key});

  final Widget child;

  /// Attente avant de démarrer, en ms.
  final int delay;
  final double dy;
  final int ms;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final total = delay + ms;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: easeOutExpo),
      builder: (_, t, child) => Opacity(opacity: t.clamp(0, 1), child: Transform.translate(offset: Offset(0, dy * (1 - t)), child: child)),
      child: child,
    );
  }
}

/// Rebond à l'apparition (ressorts de la PWA).
class PopIn extends StatelessWidget {
  const PopIn({required this.child, this.from = .4, this.delay = 0, this.ms = 500, this.turn = 0, super.key});

  final Widget child;
  final double from;
  final int delay;
  final int ms;

  /// Rotation de départ, en radians.
  final double turn;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final total = delay + ms;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutBack),
      builder: (_, t, child) => Transform.rotate(
        angle: turn * (1 - t),
        child: Transform.scale(scale: max(0, from + (1 - from) * t), child: child),
      ),
      child: child,
    );
  }
}

/// Animation en boucle, figée si le téléphone réduit les animations.
class Loop extends StatefulWidget {
  const Loop({required this.ms, required this.builder, this.still = 0, super.key});

  final int ms;
  final Widget Function(BuildContext context, double t) builder;

  /// Valeur affichée quand les animations sont réduites.
  final double still;

  @override
  State<Loop> createState() => _LoopState();
}

class _LoopState extends State<Loop> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.ms));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduceMotion(context) ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => reduceMotion(context)
      ? widget.builder(context, widget.still)
      : AnimatedBuilder(animation: _c, builder: (context, _) => widget.builder(context, _c.value));
}

class PulseDot extends StatelessWidget {
  const PulseDot({this.color = BakkoColors.gold, super.key});
  final Color color;

  @override
  Widget build(BuildContext context) => Loop(
        ms: 2000,
        builder: (_, t) => Opacity(
          opacity: .75 + .25 * cos(2 * pi * t),
          child: Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        ),
      );
}

/// Montant qui « roule » jusqu'à sa valeur, comme un compteur de caisse.
class AnimatedMoney extends StatelessWidget {
  const AnimatedMoney(this.value, {required this.style, this.prefix = '', this.ms = 900, super.key});
  final int value;
  final TextStyle style;
  final String prefix;
  final int ms;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.toDouble()),
        duration: reduceMotion(context) ? Duration.zero : Duration(milliseconds: ms),
        curve: easeOutExpo,
        builder: (_, v, _) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text('$prefix${money(v.round())}', style: style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
        ),
      );
}

/// Secousse quand [error] passe à vrai.
class Shake extends StatelessWidget {
  const Shake({required this.error, required this.child, super.key});
  final bool error;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        key: ValueKey(error),
        tween: Tween(begin: error && !reduceMotion(context) ? 0 : 1, end: 1),
        duration: const Duration(milliseconds: 350),
        builder: (_, t, child) => Transform.translate(offset: Offset(sin(t * pi * 5) * 10 * (1 - t), 0), child: child),
        child: child,
      );
}
