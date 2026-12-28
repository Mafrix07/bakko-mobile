import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/offline/outbox_controller.dart';
import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import '../auth/account.dart';
import '../auth/auth_controller.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({required this.account, super.key});

  final Account account;

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final waiting = ref.read(outboxProvider).length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: Text(
          waiting == 0
              ? 'Tes données seront effacées de ce téléphone. Ton solde reste sur ton compte.'
              : 'Attention : $waiting achat(s) pas encore envoyé(s) seront perdus, avec leur cashback. '
                  'Connecte-toi d\'abord à internet pour les envoyer.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: BakkoColors.danger),
            child: Text(waiting == 0 ? 'Se déconnecter' : 'Tout effacer'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await ref.read(authProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(account.firstName ?? 'Espace boutique', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('+228 ${prettyPhone(account.phone)}', style: const TextStyle(color: BakkoColors.muted)),
                if (account.neighborhood case final n?) Text(n, style: const TextStyle(color: BakkoColors.muted)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: () => _signOut(context, ref), child: const Text('Se déconnecter')),
        ],
      );
}
