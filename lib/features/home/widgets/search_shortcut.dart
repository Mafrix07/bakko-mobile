import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../navigation.dart';

class SearchShortcut extends StatelessWidget {
  const SearchShortcut({super.key});

  @override
  Widget build(BuildContext context) => Tap(
        onTap: () => goTab(context, ShellTab.explore, const ExploreFilter(focus: true)),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.centerLeft,
          decoration: cardBox(14),
          child: IconText(LucideIcons.search, 'Shawarma, barbier, baskets…', size: 18, gap: 12, iconColor: BakkoColors.ink, style: ts(15, c: BakkoColors.faint)),
        ),
      );
}
