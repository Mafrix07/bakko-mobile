import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';

class SearchField extends StatelessWidget {
  const SearchField(this.controller, {required this.autofocus, required this.onChanged, super.key});
  final TextEditingController controller;
  final bool autofocus;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Container(
        height: 52,
        margin: const EdgeInsets.all(16).copyWith(top: 12, bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: cardBox(16),
        child: Row(
          children: [
            const Icon(LucideIcons.search, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: controller,
                autofocus: autofocus,
                onChanged: (_) => onChanged(),
                textInputAction: TextInputAction.search,
                style: ts(16, w: 500, c: BakkoColors.ink),
                decoration: InputDecoration.collapsed(hintText: 'Boutique, produit, quartier…', hintStyle: ts(16, w: 500, c: BakkoColors.faint)),
              ),
            ),
            if (controller.text.isNotEmpty)
              BkIconButton(LucideIcons.x, label: 'Effacer', size: 28, iconSize: 16, bg: BakkoColors.surface, shadow: false, onTap: () {
                controller.clear();
                onChanged();
              }),
          ],
        ),
      );
}
