import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';

class SettingGroup extends StatelessWidget {
  const SettingGroup(this.title, this.items, {super.key});
  final String title;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(4, 24, 4, 8), child: Text(title, style: ts(13, w: 600, c: BakkoColors.muted))),
          DividedCard(children: items),
        ],
      );
}

class SettingItem extends StatelessWidget {
  const SettingItem(this.icon, this.label, {required this.onTap, this.hint, this.tone = Tone.neutral, super.key});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? hint;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final danger = tone == Tone.danger;
    final (bg, fg) = switch (tone) {
      Tone.danger => (BakkoColors.dangerSoft, BakkoColors.danger),
      Tone.green => (BakkoColors.greenSoft, BakkoColors.greenInk),
      _ => (BakkoColors.surface, BakkoColors.ink),
    };
    return Tap(
      scale: .99,
      onTap: () {
        Haptic.select();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            IconChip(icon, size: 36, radius: 10, bg: bg, fg: fg),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: ts(15, w: 500, c: danger ? BakkoColors.danger : BakkoColors.ink))),
            if (hint != null) Text(hint!, style: ts(13, w: 500, c: tone == Tone.green ? BakkoColors.greenInk : BakkoColors.muted)),
            if (!danger) const Padding(padding: EdgeInsets.only(left: 12), child: Icon(LucideIcons.chevronRight, size: 16, color: BakkoColors.faint)),
          ],
        ),
      ),
    );
  }
}

class SettingToggle extends StatelessWidget {
  const SettingToggle(this.icon, this.label, {required this.on, required this.onChanged, super.key});
  final IconData icon;
  final String label;
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          toggled: on,
          child: Tap(
            scale: 1,
            onTap: () {
              onChanged(!on);
              Haptic.select();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  IconChip(icon, size: 36, radius: 10),
                  const SizedBox(width: 12),
                  Expanded(child: Text(label, style: ts(15, w: 500))),
                  SwitchPill(on),
                ],
              ),
            ),
          ),
        ),
      );
}

class SwitchPill extends StatelessWidget {
  const SwitchPill(this.on, {super.key});
  final bool on;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 48,
        height: 28,
        padding: const EdgeInsets.all(2),
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(color: on ? BakkoColors.green : BakkoColors.line, borderRadius: BorderRadius.circular(99)),
        child: const DecoratedBox(
          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: cardShadow),
          child: SizedBox.square(dimension: 24),
        ),
      );
}
