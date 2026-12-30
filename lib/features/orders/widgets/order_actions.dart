import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../navigation.dart';
import '../../member/member_controller.dart';

class CallShopButton extends StatelessWidget {
  const CallShopButton({required this.name, required this.phone, super.key});
  final String name;
  final String phone;

  @override
  Widget build(BuildContext context) => Tap(
        onTap: () => openExternal(context, 'tel:+228$phone'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: cardBox(16),
          child: Center(child: IconText(LucideIcons.phone, 'Appeler $name', size: 16, gap: 8, style: ts(15, w: 600))),
        ),
      );
}

class CancelOrderButton extends ConsumerStatefulWidget {
  const CancelOrderButton(this.orderId, {super.key});
  final String orderId;

  @override
  ConsumerState<CancelOrderButton> createState() => _CancelOrderButtonState();
}

class _CancelOrderButtonState extends ConsumerState<CancelOrderButton> {
  bool _busy = false;

  Future<void> _cancel() async {
    // Le bouton disparaît avec l'annulation : le message passe par l'écran.
    final screen = Navigator.of(context).context;
    setState(() => _busy = true);
    try {
      await ref.read(memberProvider.notifier).cancelOrder(widget.orderId);
      if (screen.mounted) showMessage(screen, 'Commande annulée');
    } catch (e) {
      if (screen.mounted) showError(screen, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => BkButton('Annuler la commande', variant: Bv.danger, size: Bs.md, busy: _busy, onTap: _cancel);
}
