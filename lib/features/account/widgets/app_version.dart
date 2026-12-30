import 'package:flutter/material.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';

class AppVersion extends StatelessWidget {
  const AppVersion({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 32, bottom: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [const Logo(16), Flexible(child: Text('Bakko · version 0.2 · Lomé', style: ts(12, c: BakkoColors.faint)))],
        ),
      );
}
