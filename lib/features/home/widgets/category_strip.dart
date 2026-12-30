import 'package:flutter/material.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../navigation.dart';
import '../../catalog/catalog.dart';

class CategoryStrip extends StatelessWidget {
  const CategoryStrip(this.categories, {super.key});
  final List<Category> categories;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Row(spacing: 8, children: [for (final c in categories) CategoryBubble(c)]),
      );
}

class CategoryBubble extends StatelessWidget {
  const CategoryBubble(this.c, {super.key});
  final Category c;

  @override
  Widget build(BuildContext context) => Tap(
        scale: .92,
        onTap: () {
          Haptic.select();
          goTab(context, ShellTab.explore, ExploreFilter(category: c.id));
        },
        child: SizedBox(
          width: 72,
          child: Column(
            children: [
              Photo(src: c.photo, icon: c.icon, tint: c.tint, accent: c.accent, iconSize: 24, width: 64, height: 64, radius: 32),
              const SizedBox(height: 6),
              Text(c.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(12, w: 500, c: BakkoColors.ink2)),
            ],
          ),
        ),
      );
}
