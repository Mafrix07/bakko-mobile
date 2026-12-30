import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import '../widgets.dart';

/// Sélecteur à pastille blanche (Commander / Sur place, Tout / Gagné / Utilisé…).
class Segmented<T> extends StatelessWidget {
  const Segmented({required this.options, required this.value, required this.onChanged, this.height = 40, this.radius = 14, this.font = 14, this.expand = true, super.key});

  final List<(T, String, IconData?)> options;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;
  final double radius;
  final double font;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: BakkoColors.line.withValues(alpha: .7), borderRadius: BorderRadius.circular(radius)),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (final (option, label, icon) in options)
            Flexible(
              flex: expand ? 1 : 0,
              fit: expand ? FlexFit.tight : FlexFit.loose,
              child: Segment(
                label,
                icon: icon,
                selected: option == value,
                height: height,
                radius: radius - 4,
                font: font,
                pad: expand ? 2 : 12,
                onTap: () => onChanged(option),
              ),
            ),
        ],
      ),
    );
  }
}

/// Carte à choisir, cochée en vert.
class Choice extends StatelessWidget {
  const Choice({required this.active, required this.onTap, required this.child, super.key});
  final bool active;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: onTap == null ? .45 : 1,
        child: Tap(
          scale: .96,
          selected: active,
          onTap: onTap == null
              ? null
              : () {
                  Haptic.select();
                  onTap!();
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 76),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: active ? BakkoColors.greenSoft : BakkoColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: active ? BakkoColors.green : BakkoColors.line, width: 2),
            ),
            child: Row(
              children: [
                Expanded(child: child),
                if (active) const Align(alignment: Alignment.topRight, child: PopIn(from: 0, ms: 250, child: CheckDot())),
              ],
            ),
          ),
        ),
      );
}

/// Clavier numérique dessiné par l'app : le clavier du téléphone ne s'ouvre pas, et n'apprend
/// donc ni montant ni code. Touches : '0'…'9', [extra], 'del'.
class Keypad extends StatelessWidget {
  const Keypad({required this.onKey, this.extra, super.key});

  final ValueChanged<String> onKey;
  final String? extra;

  @override
  Widget build(BuildContext context) {
    // Écrans courts : touches un peu moins hautes, pour que tout tienne.
    final height = MediaQuery.sizeOf(context).height < 700 ? 48.0 : 58.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, row) in [
          const ['1', '2', '3'],
          const ['4', '5', '6'],
          const ['7', '8', '9'],
          [extra ?? '', '0', 'del'],
        ].indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            children: [
              for (final (j, key) in row.indexed) ...[
                if (j > 0) const SizedBox(width: 8),
                Expanded(
                  child: key.isEmpty
                      ? SizedBox(height: height)
                      : KeypadKey(key, height: height, onTap: () => onKey(key)),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class Segment extends StatelessWidget {
  const Segment(this.label, {required this.icon, required this.selected, required this.height, required this.radius, required this.font, required this.pad, required this.onTap, super.key});
  final String label;
  final IconData? icon;
  final bool selected;
  final double height;
  final double radius;
  final double font;
  final double pad;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
        scale: 1,
        selected: selected,
        onTap: () {
          Haptic.select();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: height,
          padding: EdgeInsets.symmetric(horizontal: pad),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? BakkoColors.card : BakkoColors.card.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(radius),
            boxShadow: selected ? cardShadow : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 16), const SizedBox(width: 6)],
              Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(font, w: 600))),
            ],
          ),
        ),
      );
}

class KeypadKey extends StatelessWidget {
  const KeypadKey(this.value, {required this.height, required this.onTap, super.key});
  final String value;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
        scale: .9,
        label: value == 'del' ? 'Effacer' : value,
        onTap: () {
          Haptic.select();
          onTap();
        },
        child: Container(
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: BakkoColors.surface, borderRadius: BorderRadius.circular(16)),
          child: value == 'del' ? const Icon(LucideIcons.delete, size: 24) : Text(value, style: ts(26, w: 700, h: 1.2)),
        ),
      );
}

/// Moins, quantité, plus.
class QtyStepper extends StatelessWidget {
  const QtyStepper(this.qty, {required this.onChanged, this.min = 1, this.max = 20, this.size = 40, this.removable = false, super.key});
  final int qty;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final double size;

  /// Une corbeille remplace le « moins » à la dernière unité.
  final bool removable;

  @override
  Widget build(BuildContext context) {
    final last = removable && qty == 1;
    return DecoratedBox(
      decoration: BoxDecoration(color: BakkoColors.surface, borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StepButton(
            last ? LucideIcons.trash2 : LucideIcons.minus,
            label: last ? 'Retirer' : 'Retirer un',
            size: size,
            color: last ? BakkoColors.danger : BakkoColors.ink,
            onTap: last || qty > min ? () => onChanged(qty - 1) : null,
          ),
          SizedBox(width: 26, child: Text('$qty', textAlign: TextAlign.center, style: ts(16, w: 700, tabular: true))),
          StepButton(LucideIcons.plus, label: 'Ajouter un', size: size, onTap: qty < max ? () => onChanged(qty + 1) : null),
        ],
      ),
    );
  }
}

class StepButton extends StatelessWidget {
  const StepButton(this.icon, {required this.label, required this.onTap, required this.size, this.color = BakkoColors.ink, super.key});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: onTap == null ? .3 : 1,
        child: Tap(
          scale: .9,
          label: label,
          onTap: onTap == null
              ? null
              : () {
                  Haptic.select();
                  onTap!();
                },
          child: SizedBox.square(dimension: size, child: Icon(icon, size: 18, color: color)),
        ),
      );
}

/// Cases d'un code (chevalet, SMS) : vertes quand elles sont remplies.
class CodeBoxes extends StatelessWidget {
  const CodeBoxes({required this.value, required this.length, required this.error, required this.busy, super.key});
  final String value;
  final int length;
  final bool error;
  final bool busy;

  @override
  Widget build(BuildContext context) => Shake(
        error: error,
        child: Row(
          spacing: length > 4 ? 8 : 12,
          children: [
            for (var i = 0; i < length; i++)
              Expanded(
                child: CodeBox(i < value.length ? value[i] : null, error: error, active: i == value.length && !busy, large: length <= 4),
              ),
          ],
        ),
      );
}

class CodeBox extends StatelessWidget {
  const CodeBox(this.digit, {required this.error, required this.active, required this.large, super.key});
  final String? digit;
  final bool error;
  final bool active;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final (bg, border) = error
        ? (BakkoColors.dangerSoft, BakkoColors.danger)
        : digit != null
            ? (BakkoColors.greenSoft, BakkoColors.green)
            : active
                ? (BakkoColors.card, BakkoColors.ink)
                : (BakkoColors.surface, BakkoColors.line);
    return Container(
      height: large ? 64 : 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(width: 2, color: border)),
      child: digit == null ? null : PopIn(from: .8, ms: 200, child: Text(digit!, style: ts(large ? 28 : 26, w: 700, h: 1.2))),
    );
  }
}
