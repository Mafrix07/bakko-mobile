import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/config/env.dart';
import '../../core/ui/widgets.dart';
import '../account/sign_out.dart';
import 'merchant_scans_screen.dart';

/// Validation des achats par la boutique. Quitter l'écran arrête son rafraîchissement.
class MerchantSpace extends StatelessWidget {
  const MerchantSpace({this.root = false, super.key});

  /// Compte de boutique sans profil client : c'est alors l'écran principal.
  final bool root;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: root ? AppBar(title: const Text('Ma boutique'), actions: const [SignOutIcon()]) : null,
        body: Column(
          children: [
            if (!root) const PageHeader('Espace commerçant'),
            const Expanded(child: Env.merchantPrefix == '' ? NoMerchantSpace() : MerchantScansScreen()),
          ],
        ),
      );
}

class SignOutIcon extends ConsumerWidget {
  const SignOutIcon({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
        padding: const EdgeInsets.only(right: 12),
        child: BkIconButton(LucideIcons.logOut, label: 'Se déconnecter', iconSize: 18, onTap: () => askSignOut(context, ref)),
      );
}

class NoMerchantSpace extends StatelessWidget {
  const NoMerchantSpace({super.key});

  @override
  Widget build(BuildContext context) =>
      const EmptyState(icon: LucideIcons.store, title: 'Espace indisponible', text: 'Cette version de l\'app ne gère pas les boutiques.');
}
