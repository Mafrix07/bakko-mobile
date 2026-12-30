import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../navigation.dart';
import '../../catalog/catalog.dart';
import '../explore_sort.dart';

/// Deux rangées de pastilles : catégories, puis filtres et tri.
class ExploreFilters extends ConsumerWidget {
  const ExploreFilters({required this.filter, required this.categories, required this.sort, required this.onSort, super.key});
  final ExploreFilter filter;
  final List<Category> categories;
  final ExploreSort sort;
  final ValueChanged<ExploreSort> onSort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final set = ref.read(shellProvider.notifier).filter;
    return Column(
      spacing: 8,
      children: [
        ChipStrip([
          FilterChipBk('Tout', active: filter.category == null, onTap: () => set(filter.copyWith(category: () => null))),
          for (final c in categories)
            FilterChipBk(
              c.label,
              icon: glyph(c.icon),
              iconColor: c.accent,
              active: filter.category == c.id,
              onTap: () => set(filter.copyWith(category: () => filter.category == c.id ? null : c.id)),
            ),
        ]),
        ChipStrip([
          FilterChipBk('Commande en ligne', icon: LucideIcons.bike, small: true, active: filter.orderable, onTap: () => set(filter.copyWith(orderable: !filter.orderable))),
          FilterChipBk('Mes favoris', icon: LucideIcons.heart, iconColor: BakkoColors.danger, small: true, active: filter.favorites, onTap: () => set(filter.copyWith(favorites: !filter.favorites))),
          Container(width: 1, height: 32, color: BakkoColors.line),
          for (final s in ExploreSort.values) FilterChipBk(s.label, small: true, active: sort == s, onTap: () => onSort(s)),
        ]),
      ],
    );
  }
}

class ChipStrip extends StatelessWidget {
  const ChipStrip(this.children, {super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(spacing: 8, children: children),
      );
}

class FilterChipBk extends StatelessWidget {
  const FilterChipBk(this.label, {required this.active, required this.onTap, this.icon, this.iconColor, this.small = false, super.key});
  final String label;
  final bool active;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? iconColor;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.white : BakkoColors.ink2;
    return Tap(
      scale: .94,
      selected: active,
      onTap: () {
        Haptic.select();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: small ? 32 : 40,
        padding: EdgeInsets.symmetric(horizontal: small ? 12 : 16),
        decoration: BoxDecoration(
          color: active ? BakkoColors.ink : BakkoColors.card,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: active ? BakkoColors.ink : BakkoColors.line),
        ),
        child: Row(
          children: [
            if (icon != null) ...[Icon(icon, size: small ? 14 : 16, color: active ? Colors.white : iconColor ?? color), const SizedBox(width: 6)],
            Text(label, style: ts(small ? 12 : 14, w: 700, c: color)),
          ],
        ),
      ),
    );
  }
}
