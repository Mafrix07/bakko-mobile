import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

/// La pièce d'or Bakko : le signe de la récompense.
class Coin extends StatelessWidget {
  const Coin(this.size, {super.key});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: const CoinPainter());
}

class CoinPainter extends CustomPainter {
  const CoinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    const c = Offset(12, 12);
    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-.67, -.83),
        end: Alignment(.67, .83),
        colors: [Color(0xFFFFE66D), Color(0xFFFACC15), Color(0xFFD99A06)],
        stops: [0, .55, 1],
      ).createShader(const Rect.fromLTWH(0, 0, 24, 24));
    Paint line(Color color, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w
      ..color = color;
    canvas
      ..drawCircle(c, 11, fill)
      ..drawCircle(c, 11, line(const Color(0x8CB7791F), 1))
      ..drawCircle(c, 7.6, line(const Color(0x59A16207), 1.2));
    const r = Radius.circular(1.9);
    canvas.drawPath(
      Path()
        ..moveTo(10.2, 15.8)
        ..lineTo(10.2, 8.2)
        ..lineTo(12.6, 8.2)
        ..arcToPoint(const Offset(12.6, 12), radius: r)
        ..lineTo(10.2, 12)
        ..lineTo(13, 12)
        ..arcToPoint(const Offset(13, 15.8), radius: r)
        ..lineTo(10.2, 15.8),
      line(const Color(0xBF8A5A00), 1.5),
    );
    canvas
      ..translate(8.4, 6.6)
      ..rotate(-pi / 6)
      ..drawOval(const Rect.fromLTWH(-3, -1.4, 6, 2.8), Paint()..color = const Color(0x73FFFFFF));
  }

  @override
  bool shouldRepaint(_) => false;
}

/// public/logo.svg, redessiné.
class Logo extends StatelessWidget {
  const Logo(this.size, {super.key});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: const _LogoPainter());
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120);
    Paint line(Color color, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w
      ..color = color;
    const gold = BakkoColors.gold;
    canvas
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(4, 4, 112, 112), const Radius.circular(30)), Paint()..color = BakkoColors.green)
      ..drawLine(const Offset(90, 27), const Offset(96, 20), line(gold, 6))
      ..drawLine(const Offset(97, 39), const Offset(105, 36), line(gold, 6))
      ..drawLine(const Offset(95, 51), const Offset(103, 54), line(gold, 6))
      ..drawCircle(const Offset(58, 43), 10, Paint()..color = gold);
    final b = Path()
      ..moveTo(40, 78)
      ..lineTo(40, 36)
      ..cubicTo(40, 25, 48, 18, 59, 18)
      ..cubicTo(71, 18, 80, 26, 80, 38)
      ..cubicTo(80, 47, 74, 54, 65, 56)
      ..cubicTo(77, 58, 86, 67, 86, 80)
      ..cubicTo(86, 95, 73, 104, 57, 104)
      ..cubicTo(45, 104, 35, 98, 30, 89);
    final arrow = Path()
      ..moveTo(23, 79)
      ..lineTo(29, 94)
      ..lineTo(45, 88);
    canvas
      ..drawPath(b, line(BakkoColors.ink, 22))
      ..drawPath(b, line(Colors.white, 11))
      ..drawPath(arrow, line(BakkoColors.ink, 17))
      ..drawPath(arrow, line(Colors.white, 8));
  }

  @override
  bool shouldRepaint(_) => false;
}

class Wordmark extends StatelessWidget {
  const Wordmark({this.logo = 30, this.size = 22, this.color = Colors.white, super.key});
  final double logo;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Logo(logo),
          const SizedBox(width: 8),
          Text('bakko', style: ts(size, w: 700, c: color, ls: -.03).copyWith(fontFamily: 'Outfit')),
        ],
      );
}
