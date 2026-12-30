import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';

class ScanTopBar extends StatelessWidget {
  const ScanTopBar({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Row(
          children: [
            BkIconButton(LucideIcons.x, label: 'Fermer', bg: const Color(0x33FFFFFF), fg: Colors.white, shadow: false, onTap: () => Navigator.pop(context)),
            Expanded(child: Text('Scanner le QR Bakko', textAlign: TextAlign.center, style: ts(17, w: 700, c: Colors.white))),
            const SizedBox(width: 40),
          ],
        ),
      );
}

/// La consigne, remplacée quelques secondes par l'erreur s'il y en a une.
class ScanInstruction extends StatelessWidget {
  const ScanInstruction({required this.hint, super.key});
  final String? hint;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Semantics(
          liveRegion: true,
          child: Text.rich(
            hint == null
                ? TextSpan(children: [
                    const TextSpan(text: 'Vise le '),
                    TextSpan(text: 'chevalet vert Bakko', style: ts(15, w: 700, c: BakkoColors.green, h: 1.6)),
                    const TextSpan(text: ' posé sur le comptoir, après avoir payé.'),
                  ])
                : TextSpan(text: hint, style: ts(15, w: 600, c: BakkoColors.gold, h: 1.6)),
            textAlign: TextAlign.center,
            style: ts(15, c: const Color(0xBFFFFFFF), h: 1.6),
          ),
        ),
      );
}
