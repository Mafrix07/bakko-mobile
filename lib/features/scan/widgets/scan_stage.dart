import 'package:flutter/material.dart';

import '../../../core/ui/burst.dart';
import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../scan_screen.dart';

void scanAgain(BuildContext context) => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const ScanScreen()));

/// Écran sombre d'un scan : un visuel, un texte, des boutons.
class ScanStage extends StatelessWidget {
  const ScanStage({required this.icon, required this.text, required this.buttons, super.key});
  final Widget icon;
  final List<Widget> text;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => StageScaffold(
        center: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(dimension: 160, child: Center(child: icon)),
            const SizedBox(height: 24),
            Semantics(liveRegion: true, child: FadeUp(child: Column(children: text))),
          ],
        ),
        bottom: buttons,
      );
}

class StageTitle extends StatelessWidget {
  const StageTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(text, textAlign: TextAlign.center, style: ts(26, w: 700, h: 1.25));
}

class StageText extends StatelessWidget {
  const StageText(this.spans, {super.key});
  StageText.plain(String text, {super.key}) : spans = [TextSpan(text: text)];
  final List<InlineSpan> spans;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(maxWidth: 310),
        padding: const EdgeInsets.only(top: 10),
        child: Text.rich(TextSpan(children: spans), textAlign: TextAlign.center, style: ts(15, c: Colors.white70, h: 1.6)),
      );
}

/// Mot mis en avant dans un [StageText].
class Strong extends TextSpan {
  Strong(String text, Color color) : super(text: text, style: ts(15, w: 700, c: color, h: 1.6));
}

class StageLink extends StatelessWidget {
  const StageLink(this.label, {required this.onTap, super.key});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.only(top: 14, bottom: 6), child: Text(label, textAlign: TextAlign.center, style: ts(14, w: 700, c: Colors.white70))),
      );
}

/// Ondes vertes autour de la boutique, le temps de l'attente.
class Waves extends StatelessWidget {
  const Waves({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Loop(
        ms: 2400,
        still: .3,
        builder: (_, t) => CustomPaint(painter: _WavesPainter(t), size: const Size.square(160), child: Center(child: child)),
      );
}

class _WavesPainter extends CustomPainter {
  const _WavesPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 3; i++) {
      final p = Curves.easeOut.transform((t + i / 3) % 1);
      canvas.drawCircle(
        size.center(Offset.zero),
        size.width / 2 * (.5 + p),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = BakkoColors.green.withValues(alpha: .8 * (1 - p)),
      );
    }
  }

  @override
  bool shouldRepaint(_WavesPainter old) => old.t != t;
}
