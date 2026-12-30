import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';

/// Une étape : retour, progression, contenu.
class StepScaffold extends StatelessWidget {
  const StepScaffold({required this.progress, required this.total, required this.onBack, required this.child, super.key});
  final int progress;
  final int total;
  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                spacing: 12,
                children: [
                  BkIconButton(LucideIcons.chevronLeft, label: 'Retour', bg: BakkoColors.surface, shadow: false, onTap: onBack),
                  Expanded(child: ProgressBar(progress, total)),
                  const Logo(28),
                ],
              ),
            ),
            Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(24, 32, 24, 24), child: FadeUp(child: child))),
          ],
        ),
      );
}

class StepTitle extends StatelessWidget {
  const StepTitle(this.icon, this.title, this.text, {super.key});
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PopIn(delay: 50, turn: -.35, child: IconChip(icon, size: 56, radius: 20, iconSize: 28, bg: BakkoColors.greenSoft, fg: BakkoColors.greenInk)),
          const SizedBox(height: 16),
          Semantics(header: true, child: Text(title, style: ts(30, w: 700, h: 1.05, ls: -.025))),
          const SizedBox(height: 8),
          Text(text, style: ts(16, c: BakkoColors.muted, h: 1.6)),
          const SizedBox(height: 32),
        ],
      );
}

class StepError extends StatelessWidget {
  const StepError(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Semantics(liveRegion: true, child: Text(text, style: ts(13, w: 600, c: BakkoColors.danger))),
      );
}

/// Grand champ gris qui passe au blanc bordé de vert quand on écrit dedans.
class StepField extends StatefulWidget {
  const StepField({required this.child, super.key});
  final Widget child;

  @override
  State<StepField> createState() => _StepFieldState();
}

class _StepFieldState extends State<StepField> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (v) => setState(() => _focus = v),
        child: Container(
          height: 64,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: _focus ? BakkoColors.card : BakkoColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _focus ? BakkoColors.green : BakkoColors.line, width: 2),
          ),
          child: widget.child,
        ),
      );
}
