import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/network/app_exception.dart';
import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../catalog/catalog_controller.dart';

/// Le code à 4 chiffres écrit sous le QR ; renvoie la boutique.
class CodeSheet extends ConsumerStatefulWidget {
  const CodeSheet({super.key});

  @override
  ConsumerState<CodeSheet> createState() => _CodeSheetState();
}

class _CodeSheetState extends ConsumerState<CodeSheet> {
  String _code = '';
  bool _busy = false;
  String? _error;

  Future<void> _press(String key) async {
    if (_busy) return;
    setState(() {
      _error = null;
      _code = key != 'del' ? '$_code$key' : _code.isEmpty ? '' : _code.substring(0, _code.length - 1);
      _busy = _code.length == 4;
    });
    if (!_busy) return;
    try {
      final merchant = await ref.read(catalogProvider.notifier).fromCode(_code);
      if (mounted) Navigator.pop(context, merchant);
    } on AppException catch (e) {
      Haptic.error();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _code = '';
        _error = e.code == 'unknown_merchant' ? 'Code inconnu. Vérifie le chevalet.' : e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Code du chevalet', style: ts(20, w: 700, ls: -.02))),
                BkIconButton(LucideIcons.x, label: 'Fermer', bg: BakkoColors.surface, shadow: false, onTap: () => Navigator.pop(context)),
              ],
            ),
            Text('Les 4 chiffres écrits sous le QR Bakko.', style: ts(14, c: BakkoColors.muted)),
            const SizedBox(height: 20),
            Semantics(
              label: '${_code.length} chiffres sur 4',
              excludeSemantics: true,
              child: CodeBoxes(value: _code, length: 4, error: _error != null, busy: _busy),
            ),
            SizedBox(height: 32, child: Center(child: Text(_error ?? '', style: ts(13, w: 600, c: BakkoColors.danger)))),
            Keypad(onKey: _press),
          ],
        ),
      );
}
