import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../network/app_exception.dart';
import 'feedback.dart';
import 'theme.dart';
import 'widgets/badges.dart';
import 'widgets/buttons.dart';
import 'widgets/layout.dart';
import 'widgets/sheets.dart';

export 'feedback.dart';
export 'widgets/badges.dart';
export 'widgets/brand.dart';
export 'widgets/buttons.dart';
export 'widgets/inputs.dart';
export 'widgets/layout.dart';
export 'widgets/motion.dart';
export 'widgets/photo.dart';
export 'widgets/sheets.dart';

void showError(BuildContext context, Object error) {
  Haptic.error();
  _toast(context, AppException.textOf(error), LucideIcons.circleX, BakkoColors.danger);
}

/// [bottom] : 160 pour passer au-dessus du panier flottant.
void showSuccess(BuildContext context, String text, {double bottom = 96}) =>
    _toast(context, text, LucideIcons.circleCheck, BakkoColors.green, bottom: bottom);

void showMessage(BuildContext context, String text) => _toast(context, text, LucideIcons.info, const Color(0x99FFFFFF));

/// Au-dessus de la barre d'onglets et des boutons du bas, qui restent utilisables.
void _toast(BuildContext context, String text, IconData icon, Color color, {double bottom = 96}) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(
    behavior: SnackBarBehavior.floating,
    backgroundColor: BakkoColors.ink,
    elevation: 6,
    margin: EdgeInsets.fromLTRB(16, 0, 16, bottom),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    duration: const Duration(milliseconds: 2600),
    content: ToastContent(text, icon: icon, color: color),
  ));

/// Bouton principal ; [busy] le bloque pendant l'envoi (pas de double demande).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({required this.label, required this.onPressed, this.busy = false, super.key});

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => BkButton(label, onTap: onPressed, busy: busy, size: Bs.md);
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({required this.child, this.padding = const EdgeInsets.all(16), super.key});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(decoration: cardBox(), child: Padding(padding: padding, child: child));
}

class Pill extends StatelessWidget {
  const Pill(this.label, {this.tone = Tone.neutral, super.key});

  final String label;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      Tone.green => (BakkoColors.greenSoft, BakkoColors.greenInk),
      Tone.gold => (BakkoColors.goldSoft, BakkoColors.goldInk),
      Tone.danger => (BakkoColors.dangerSoft, BakkoColors.danger),
      Tone.neutral => (BakkoColors.surface, BakkoColors.muted),
    };
    return Tag(label, bg: bg, fg: fg, w: 700);
  }
}

class ErrorPanel extends StatelessWidget {
  const ErrorPanel({required this.message, required this.onRetry, this.secondary, super.key});

  final String message;
  final VoidCallback onRetry;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          child: EmptyState(
            icon: LucideIcons.cloudOff,
            title: 'Oups, petit souci',
            text: message,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [BkButton('Réessayer', onTap: onRetry, size: Bs.md, block: false), ?secondary],
            ),
          ),
        ),
      );
}

/// Question avant une action qu'on ne peut pas reprendre. true : confirmé.
Future<bool> confirmSheet(BuildContext context, {required IconData icon, required String title, required String text, required String yes, required String no, bool danger = false}) async =>
    await showSheet<bool>(
      context,
      (_) => ConfirmSheet(icon: icon, title: title, text: text, yes: yes, no: no, danger: danger),
    ) ??
    false;

class ConfirmSheet extends StatelessWidget {
  const ConfirmSheet({required this.icon, required this.title, required this.text, required this.yes, required this.no, required this.danger, super.key});
  final IconData icon;
  final String title;
  final String text;
  final String yes;
  final String no;
  final bool danger;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          children: [
            IconChip(icon, size: 64, radius: 24, iconSize: 32, bg: danger ? BakkoColors.dangerSoft : BakkoColors.goldSoft, fg: danger ? BakkoColors.danger : BakkoColors.goldInk),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: ts(21, w: 700, h: 1.25, ls: -.02)),
            Container(
              constraints: const BoxConstraints(maxWidth: 310),
              margin: const EdgeInsets.only(top: 8, bottom: 24),
              child: Text(text, textAlign: TextAlign.center, style: ts(15, c: BakkoColors.muted, h: 1.6)),
            ),
            BkButton(yes, variant: danger ? Bv.danger : Bv.primary, onTap: () => Navigator.pop(context, true)),
            const SizedBox(height: 10),
            BkButton(no, variant: Bv.ghost, onTap: () => Navigator.pop(context, false)),
          ],
        ),
      );
}

class ToastContent extends StatelessWidget {
  const ToastContent(this.text, {required this.icon, required this.color, super.key});
  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: ts(14, w: 600, c: Colors.white, h: 1.4))),
        ],
      );
}
