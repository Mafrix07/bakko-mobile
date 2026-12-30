import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../navigation.dart';

class SuggestCard extends StatelessWidget {
  const SuggestCard({super.key});

  @override
  Widget build(BuildContext context) => SurfaceCard(
        child: Row(
          children: [
            const IconChip(LucideIcons.store, size: 44, iconSize: 20, bg: BakkoColors.greenSoft, fg: BakkoColors.greenInk),
            const SizedBox(width: 14),
            const Expanded(child: TitleText('Ton commerçant n\'est pas encore là ?', 'Dis-le nous, on va le voir.')),
            const SizedBox(width: 8),
            BkButton('Proposer', size: Bs.sm, block: false, variant: Bv.dark,
                onTap: () => openExternal(context, whatsApp('Salut Bakko ! Je vous propose ce commerçant : '))),
          ],
        ),
      );
}
