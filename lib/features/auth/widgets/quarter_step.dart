import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../account/widgets/quarter_picker.dart';
import 'step_scaffold.dart';

class QuarterStep extends StatelessWidget {
  const QuarterStep({required this.selected, required this.busy, required this.error, required this.onPick, super.key});
  final String? selected;
  final bool busy;
  final String? error;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StepTitle(LucideIcons.mapPin, 'Tu es dans quel quartier ?', 'Pour te montrer d\'abord les bons plans près de chez toi.'),
          QuarterChips(selected: selected, busy: busy, onPick: onPick),
          if (error != null) StepError(error!),
        ],
      );
}
