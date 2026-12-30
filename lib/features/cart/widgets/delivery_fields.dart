import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/location.dart';
import '../../../navigation.dart';

typedef OnPosition = void Function(Fix? fix, {required bool locating});

/// Adresse, position (seulement si le client la donne) et repère.
class DeliveryFields extends StatelessWidget {
  const DeliveryFields({required this.address, required this.landmark, required this.onAddress, required this.onPosition, super.key});
  final TextEditingController address;
  final TextEditingController landmark;
  final VoidCallback onAddress;
  final OnPosition onPosition;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          FieldBox(
            icon: LucideIcons.mapPin,
            controller: address,
            label: 'Adresse de livraison',
            hint: 'Quartier, rue (ex : Tokoin, rue des Palmiers)',
            lines: 2,
            max: 200,
            onChanged: (_) => onAddress(),
          ),
          const SizedBox(height: 12),
          PositionPicker(onChanged: onPosition),
          const SizedBox(height: 12),
          FieldBox(icon: LucideIcons.flag, controller: landmark, label: 'Repère', hint: 'Repère (ex : portail bleu)', max: 120),
          const _Hint('Facultatif. Ta position n\'est envoyée qu\'à cette boutique, pour cette livraison, et elle est effacée 30 jours après.'),
        ],
      );
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.fromLTRB(4, 8, 4, 0), child: Text(text, style: ts(12, c: BakkoColors.muted, h: 1.6)));
}

/// Cherche la position au toucher, jamais tout seul.
class PositionPicker extends StatefulWidget {
  const PositionPicker({required this.onChanged, super.key});
  final OnPosition onChanged;

  @override
  State<PositionPicker> createState() => _PositionPickerState();
}

class _PositionPickerState extends State<PositionPicker> {
  bool _locating = false;
  Fix? _fix;
  String? _error;

  void _set({Fix? fix, required bool locating, String? error}) {
    if (!mounted) return;
    setState(() {
      _fix = fix;
      _locating = locating;
      _error = error;
    });
    widget.onChanged(fix, locating: locating);
  }

  Future<void> _locate() async {
    _set(locating: true);
    try {
      final fix = await bestPosition(onProgress: (f) => _set(fix: f, locating: true));
      if (fix.accuracy <= approximateMeters) Haptic.success();
      _set(fix: fix, locating: false);
    } on LocationFailure catch (e) {
      _set(locating: false, error: e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fix = _fix;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (fix != null && !_locating)
          PositionFound(fix, onClear: () => _set(locating: false), onRetry: _locate)
        else
          LocateButton(locating: _locating, accuracy: fix?.accuracy, onTap: _locate),
        if (_error case final error?) _Hint(error),
      ],
    );
  }
}

class PositionFound extends StatelessWidget {
  const PositionFound(this.fix, {required this.onClear, required this.onRetry, super.key});
  final Fix fix;
  final VoidCallback onClear;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final rough = fix.accuracy > approximateMeters;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: rough ? BakkoColors.goldSoft : BakkoColors.greenSoft, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(rough ? LucideIcons.triangleAlert : LucideIcons.locateFixed, size: 20, color: rough ? BakkoColors.goldInk : BakkoColors.greenInk),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: rough ? 'Position approximative' : 'Position ajoutée', style: ts(14, w: 600)),
                  TextSpan(text: ' · précision ${accuracyLabel(fix.accuracy)}', style: ts(14, c: BakkoColors.muted)),
                ])),
              ),
              BkIconButton(LucideIcons.x, label: 'Retirer ma position', bg: Colors.transparent, fg: BakkoColors.muted, iconSize: 16, shadow: false, onTap: onClear),
            ],
          ),
          if (rough) const _Hint('Sors ou active le GPS, puis réessaie. Tu peux aussi commander comme ça, avec un repère.'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              BkButton('Vérifier sur Maps', icon: LucideIcons.externalLink, size: Bs.sm, block: false, variant: Bv.outline,
                  onTap: () => openExternal(context, 'https://www.google.com/maps?q=${fix.lat},${fix.lng}')),
              if (rough) BkButton('Réessayer', icon: LucideIcons.rotateCw, size: Bs.sm, block: false, variant: Bv.outline, onTap: onRetry),
            ],
          ),
        ],
      ),
    );
  }
}

class LocateButton extends StatelessWidget {
  const LocateButton({required this.locating, required this.accuracy, required this.onTap, super.key});
  final bool locating;
  final int? accuracy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
        onTap: locating ? null : onTap,
        child: CustomPaint(
          painter: const _DashedBorder(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (locating) const Spinner(size: 16, color: BakkoColors.greenInk) else const Icon(LucideIcons.locateFixed, size: 16, color: BakkoColors.greenInk),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    !locating
                        ? 'Utiliser ma position actuelle'
                        : accuracy == null
                            ? 'Recherche de ta position…'
                            : 'Affinage de ta position… ${accuracyLabel(accuracy!)}',
                    style: ts(14, w: 700, c: BakkoColors.greenInk),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder();

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius((Offset.zero & size).deflate(1), const Radius.circular(16));
    canvas.drawRRect(box, Paint()..color = BakkoColors.card);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = BakkoColors.line;
    for (final metric in (Path()..addRRect(box)).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 6), line);
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

/// Champ encadré qui passe au vert quand on écrit dedans.
class FieldBox extends StatefulWidget {
  const FieldBox({required this.icon, required this.controller, required this.label, required this.hint, required this.max, this.lines = 1, this.onChanged, super.key});
  final IconData icon;
  final TextEditingController controller;
  final String label;
  final String hint;
  final int max;
  final int lines;
  final ValueChanged<String>? onChanged;

  @override
  State<FieldBox> createState() => _FieldBoxState();
}

class _FieldBoxState extends State<FieldBox> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (v) => setState(() => _focus = v),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: BakkoColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _focus ? BakkoColors.green : BakkoColors.line, width: 2),
          ),
          child: Row(
            crossAxisAlignment: widget.lines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 20, color: BakkoColors.greenInk),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  label: widget.label,
                  child: TextField(
                    controller: widget.controller,
                    onChanged: widget.onChanged,
                    minLines: widget.lines,
                    maxLines: widget.lines,
                    inputFormatters: [LengthLimitingTextInputFormatter(widget.max)],
                    textCapitalization: TextCapitalization.sentences,
                    style: ts(15, w: 500, c: BakkoColors.ink),
                    decoration: InputDecoration.collapsed(hintText: widget.hint, hintStyle: ts(15, w: 500, c: BakkoColors.faint)),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
