import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../auth/auth_controller.dart';
import '../../catalog/catalog_controller.dart';

class QuarterSheet extends ConsumerStatefulWidget {
  const QuarterSheet({required this.current, super.key});
  final String? current;

  @override
  ConsumerState<QuarterSheet> createState() => _QuarterSheetState();
}

class _QuarterSheetState extends ConsumerState<QuarterSheet> {
  late String? _selected = widget.current;
  bool _busy = false;

  Future<void> _pick(String name) async {
    if (name == widget.current) return Navigator.pop(context);
    setState(() {
      _selected = name;
      _busy = true;
    });
    // Le message d'erreur s'affiche sur l'écran, pas derrière le tiroir.
    final screen = Navigator.of(context).context;
    Object? error;
    try {
      await ref.read(authProvider.notifier).setNeighborhood(name);
    } catch (e) {
      error = e;
    }
    if (mounted) Navigator.pop(context);
    if (error != null && screen.mounted) showError(screen, error);
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mon quartier', style: ts(21, w: 700)),
            const SizedBox(height: 16),
            QuarterChips(selected: _selected, busy: _busy, onPick: _pick),
          ],
        ),
      );
}

/// Quartiers à toucher (inscription et profil).
class QuarterChips extends ConsumerWidget {
  const QuarterChips({required this.selected, required this.busy, required this.onPick, super.key});
  final String? selected;
  final bool busy;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final q in ref.watch(shownCatalogProvider).neighborhoods)
            QuarterChip(q, active: q == selected, busy: busy && q == selected, onTap: busy ? null : () => onPick(q)),
        ],
      );
}

class QuarterChip extends StatelessWidget {
  const QuarterChip(this.name, {required this.active, required this.busy, required this.onTap, super.key});
  final String name;
  final bool active;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tap(
        scale: .94,
        selected: active,
        onTap: onTap == null
            ? null
            : () {
                Haptic.select();
                onTap!();
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: active ? BakkoColors.green : BakkoColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: active ? BakkoColors.green : BakkoColors.line, width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (busy) ...const [Spinner(size: 16), SizedBox(width: 8)],
              Text(name, style: ts(15, w: 700)),
            ],
          ),
        ),
      );
}
