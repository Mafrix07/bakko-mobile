import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';

/// Zone tactile qui se tasse légèrement sous le doigt (whileTap de la PWA).
class Tap extends StatefulWidget {
  const Tap({required this.child, required this.onTap, this.scale = .975, this.label, this.selected, super.key});

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  /// Remplace le contenu pour les lecteurs d'écran (boutons à icône).
  final String? label;
  final bool? selected;

  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: on,
      label: widget.label,
      selected: widget.selected,
      excludeSemantics: widget.label != null,
      onTap: widget.label != null ? widget.onTap : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: on ? (_) => _set(true) : null,
        onTapUp: on ? (_) => _set(false) : null,
        onTapCancel: on ? () => _set(false) : null,
        child: AnimatedScale(scale: _down ? widget.scale : 1, duration: const Duration(milliseconds: 110), child: widget.child),
      ),
    );
  }
}

enum Bv { primary, dark, soft, outline, ghost, danger, glass, ghostLight }

enum Bs { lg, md, sm }

class BkButton extends StatelessWidget {
  const BkButton(this.label, {required this.onTap, this.icon, this.variant = Bv.primary, this.size = Bs.lg, this.block = true, this.busy = false, super.key});

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Bv variant;
  final Bs size;
  final bool block;

  /// Bloque le bouton et montre un rond qui tourne : jamais de double envoi.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null || busy;
    final (bg, fg) = switch (variant) {
      Bv.primary => off ? (BakkoColors.disabled, BakkoColors.onDisabled) : (BakkoColors.green, BakkoColors.ink),
      Bv.dark => off ? (BakkoColors.disabled, BakkoColors.onDisabled) : (BakkoColors.ink, Colors.white),
      Bv.soft => (BakkoColors.greenSoft, BakkoColors.greenInk),
      Bv.outline => (BakkoColors.card, BakkoColors.ink),
      Bv.ghost => (Colors.transparent, BakkoColors.ink),
      Bv.danger => (BakkoColors.dangerSoft, BakkoColors.danger),
      Bv.glass => (const Color(0x1AFFFFFF), Colors.white),
      Bv.ghostLight => (Colors.transparent, Colors.white),
    };
    final (height, pad, font, radius, gap, iconSize) = switch (size) {
      Bs.lg => (54.0, 24.0, 16.0, 16.0, 10.0, 20.0),
      Bs.md => (48.0, 20.0, 15.0, 14.0, 8.0, 18.0),
      Bs.sm => (36.0, 14.0, 13.0, 10.0, 6.0, 16.0),
    };
    final faded = off && variant != Bv.primary && variant != Bv.dark;
    return Opacity(
      opacity: faded ? .4 : 1,
      child: Tap(
        onTap: off
            ? null
            : () {
                Haptic.tap();
                onTap!();
              },
        child: Container(
          constraints: BoxConstraints(minHeight: height),
          width: block ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: pad, vertical: 4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(radius),
            border: switch (variant) {
              Bv.outline => Border.all(color: BakkoColors.line),
              Bv.glass => Border.all(color: const Color(0x26FFFFFF)),
              _ => null,
            },
          ),
          child: Row(
            mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (busy) Spinner(size: iconSize, color: fg) else if (icon != null) Icon(icon, size: iconSize, color: fg),
              if (busy || icon != null) SizedBox(width: gap),
              Flexible(child: Text(label, textAlign: TextAlign.center, style: ts(font, w: 600, c: fg, h: 1.25, ls: -.01))),
            ],
          ),
        ),
      ),
    );
  }
}

class Spinner extends StatelessWidget {
  const Spinner({this.size = 20, this.color = BakkoColors.ink, super.key});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: CircularProgressIndicator(strokeWidth: 2, color: color, value: reduceMotion(context) ? .7 : null),
        ),
      );
}

/// Petit bouton rond (retour, favori, fermer…).
class BkIconButton extends StatelessWidget {
  const BkIconButton(this.icon, {required this.label, required this.onTap, this.bg = BakkoColors.card, this.fg = BakkoColors.ink, this.size = 40, this.iconSize = 20, this.shadow = true, super.key});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color bg;
  final Color fg;
  final double size;
  final double iconSize;
  final bool shadow;

  @override
  Widget build(BuildContext context) => Tap(
        scale: .9,
        label: label,
        onTap: onTap == null
            ? null
            : () {
                Haptic.select();
                onTap!();
              },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle, boxShadow: shadow ? cardShadow : null),
          child: Icon(icon, size: iconSize, color: fg),
        ),
      );
}
