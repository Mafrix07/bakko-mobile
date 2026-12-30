import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../catalog/catalog.dart';

/// Le viseur : coins verts, trait qui balaie, puis la boutique trouvée.
class ScanFrame extends StatelessWidget {
  const ScanFrame({required this.camera, required this.found, super.key});
  final MobileScannerController camera;
  final Merchant? found;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 270),
        child: AspectRatio(
          aspectRatio: 1,
          child: ValueListenableBuilder(
            valueListenable: camera,
            builder: (_, state, _) {
              final on = state.isRunning && state.error == null;
              return Stack(
                fit: StackFit.expand,
                children: [
                  Loop(ms: 2600, builder: (_, t) => CustomPaint(painter: _FramePainter(t, line: on && found == null))),
                  if (found != null) FoundShop(found!) else if (!on) CameraMessage(state.error?.errorCode),
                ],
              );
            },
          ),
        ),
      );
}

class CameraMessage extends StatelessWidget {
  const CameraMessage(this.error, {super.key});
  final MobileScannerErrorCode? error;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.camera, size: 40, color: Color(0x66FFFFFF)),
            const SizedBox(height: 12),
            Text(
              switch (error) {
                null => 'On allume la caméra…',
                MobileScannerErrorCode.permissionDenied => 'Caméra non autorisée. Tape le code du chevalet, ou autorise la caméra dans les réglages.',
                _ => 'Caméra indisponible. Tape le code du chevalet à la place.',
              },
              textAlign: TextAlign.center,
              style: ts(14, c: const Color(0xA6FFFFFF), h: 1.6),
            ),
          ],
        ),
      );
}

class FoundShop extends StatelessWidget {
  const FoundShop(this.shop, {super.key});
  final Merchant shop;

  @override
  Widget build(BuildContext context) => PopIn(
        ms: 350,
        child: Container(
          decoration: BoxDecoration(color: BakkoColors.green.withValues(alpha: .92), borderRadius: BorderRadius.circular(22)),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_rounded, size: 80, color: BakkoColors.ink),
              Text(shop.name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(18, w: 700, c: BakkoColors.ink)),
            ],
          ),
        ),
      );
}

/// Les quatre coins verts, et le trait lumineux qui balaie.
class _FramePainter extends CustomPainter {
  const _FramePainter(this.t, {required this.line});
  final double t;
  final bool line;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = BakkoColors.green;
    const len = 56.0;
    const r = 28.0;
    final corner = Path()
      ..moveTo(2, len)
      ..lineTo(2, r)
      ..arcToPoint(const Offset(r, 2), radius: const Radius.circular(r - 2))
      ..lineTo(len, 2);
    for (final (sx, sy) in const [(1.0, 1.0), (-1.0, 1.0), (1.0, -1.0), (-1.0, -1.0)]) {
      canvas
        ..save()
        ..translate(sx < 0 ? size.width : 0, sy < 0 ? size.height : 0)
        ..scale(sx, sy)
        ..drawPath(corner, pen)
        ..restore();
    }
    if (!line) return;
    final p = Curves.easeInOut.transform(t < .5 ? t * 2 : 2 - t * 2);
    final y = 16 + (size.height - 34) * p;
    final bar = RRect.fromLTRBR(20, y, size.width - 20, y + 2, const Radius.circular(2));
    canvas
      ..drawRRect(
          bar.inflate(3),
          Paint()
            ..color = BakkoColors.green.withValues(alpha: .6)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8))
      ..drawRRect(bar, Paint()..color = BakkoColors.green);
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.t != t || old.line != line;
}
