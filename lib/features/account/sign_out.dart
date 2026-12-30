import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/offline/outbox_controller.dart';
import '../../core/ui/widgets.dart';
import '../auth/auth_controller.dart';

/// Déconnexion, après confirmation : le stockage chiffré du téléphone est vidé.
Future<void> askSignOut(BuildContext context, WidgetRef ref) async {
  final waiting = ref.read(outboxProvider).length;
  final auth = ref.read(authProvider.notifier);
  final confirmed = await confirmSheet(
    context,
    icon: LucideIcons.logOut,
    danger: true,
    title: 'Se déconnecter ?',
    text: waiting == 0
        ? 'Tes données seront effacées de ce téléphone. Ton solde reste sur ton compte.'
        : 'Attention : $waiting achat(s) pas encore envoyé(s) seront perdus, avec leur cashback. '
            'Connecte-toi d\'abord à internet pour les envoyer.',
    yes: waiting == 0 ? 'Oui, me déconnecter' : 'Tout effacer',
    no: 'Annuler',
  );
  if (confirmed) await auth.signOut();
}
