import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/offline/outbox_controller.dart';
import '../core/ui/theme.dart';
import '../core/ui/widgets.dart';
import '../navigation.dart';

class BakkoTabBar extends StatelessWidget {
  const BakkoTabBar({required this.current, super.key});
  final ShellTab current;

  static const height = 68.0;

  /// Le bouton Scanner dépasse d'autant au-dessus de la barre.
  static const _raise = 16.0;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Semantics(
      container: true,
      label: 'Navigation principale',
      // Hauteur fixe : le texte n'y grandit qu'un peu, même en « grande police ».
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.1,
        child: SizedBox(
          height: height + bottom + _raise,
          child: Stack(
            children: [
              const Positioned.fill(
                top: _raise,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: BakkoColors.card,
                    border: Border(top: BorderSide(color: BakkoColors.line)),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(8, 0, 8, bottom),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: TabItem(ShellTab.home, 'Accueil', LucideIcons.house, active: current == ShellTab.home)),
                    Expanded(child: TabItem(ShellTab.explore, 'Explorer', LucideIcons.compass, active: current == ShellTab.explore)),
                    const Expanded(child: ScanTabButton()),
                    Expanded(
                      child: TabItem(ShellTab.wallet, 'Gains', LucideIcons.wallet, active: current == ShellTab.wallet, badge: const OutboxBadge()),
                    ),
                    Expanded(child: TabItem(ShellTab.profile, 'Profil', LucideIcons.userRound, active: current == ShellTab.profile)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TabItem extends ConsumerWidget {
  const TabItem(this.tab, this.label, this.icon, {required this.active, this.badge, super.key});
  final ShellTab tab;
  final String label;
  final IconData icon;
  final bool active;
  final Widget? badge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = active ? BakkoColors.ink : BakkoColors.faint;
    return Tap(
      scale: 1,
      selected: active,
      onTap: () {
        Haptic.select();
        ref.read(shellProvider.notifier).select(tab);
      },
      child: SizedBox(
        height: BakkoTabBar.height,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 56,
                  height: 32,
                  decoration: BoxDecoration(
                    color: BakkoColors.ink.withValues(alpha: active ? .06 : 0),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Icon(icon, size: 22, color: color),
                ),
                if (badge != null) Positioned(top: -4, right: 4, child: badge!),
              ],
            ),
            const SizedBox(height: 4),
            Text(label, maxLines: 1, style: ts(11, w: 600, c: color, h: 1.3)),
          ],
        ),
      ),
    );
  }
}

class ScanTabButton extends StatelessWidget {
  const ScanTabButton({super.key});

  @override
  Widget build(BuildContext context) => Tap(
    scale: .92,
    onTap: () {
      Haptic.tap();
      openScanner(context);
    },
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: BakkoColors.card, borderRadius: BorderRadius.circular(24)),
          child: const IconChip(LucideIcons.scanLine, size: 56, radius: 20, iconSize: 24, bg: BakkoColors.ink, fg: BakkoColors.green),
        ),
        Text('Scanner', maxLines: 1, style: ts(11, w: 600, c: BakkoColors.ink, h: 1.3)),
        const SizedBox(height: 3),
      ],
    ),
  );
}

/// Nombre d'achats pas encore envoyés.
class OutboxBadge extends ConsumerWidget {
  const OutboxBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(outboxProvider.select((q) => q.length));
    if (waiting == 0) return const SizedBox.shrink();
    return Semantics(
      label: '$waiting en attente d\'envoi',
      excludeSemantics: true,
      child: CountBadge(waiting, bg: BakkoColors.gold, fg: BakkoColors.ink, ring: BakkoColors.card),
    );
  }
}
