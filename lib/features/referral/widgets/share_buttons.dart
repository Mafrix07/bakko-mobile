import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../navigation.dart';

class ShareButtons extends StatelessWidget {
  const ShareButtons(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Column(
        spacing: 16,
        children: [
          WhatsAppButton(message),
          BkButton('Partager autrement', icon: LucideIcons.share2, variant: Bv.outline, onTap: () => SharePlus.instance.share(ShareParams(title: 'Bakko', text: message))),
        ],
      );
}

class WhatsAppButton extends StatelessWidget {
  const WhatsAppButton(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Tap(
        onTap: () => openExternal(context, whatsApp(message)),
        child: Container(
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF25D366),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Color(0x9925D366), offset: Offset(0, 12), blurRadius: 28, spreadRadius: -10)],
          ),
          child: IconText(LucideIcons.messageCircle, 'Inviter sur WhatsApp', size: 24, gap: 10, style: ts(17, w: 700, c: BakkoColors.ink)),
        ),
      );
}
