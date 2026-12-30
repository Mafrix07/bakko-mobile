import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/config/env.dart';
import '../../core/ui/widgets.dart';
import '../../navigation.dart';
import '../auth/account.dart';
import '../merchant/merchant_space.dart';
import '../notifications/notifications_screen.dart';
import '../orders/orders_screen.dart';
import '../referral/referral_screen.dart';
import 'sign_out.dart';
import 'widgets/app_version.dart';
import 'widgets/help_sheet.dart';
import 'widgets/member_card.dart';
import 'widgets/quarter_picker.dart';
import 'widgets/setting_rows.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({required this.account, required this.padding, super.key});

  final Account account;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final set = ref.read(settingsProvider.notifier).set;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, padding.top + 16, 16, padding.bottom),
      children: [
        const TabTitle('Profil', pad: EdgeInsets.zero),
        const SizedBox(height: 16),
        MemberCard(account),
        SettingGroup('Mon activité', [
          SettingItem(LucideIcons.receipt, 'Mes commandes', onTap: () => open(context, const OrdersScreen())),
          SettingItem(LucideIcons.heart, 'Mes favoris', onTap: () => goTab(context, ShellTab.explore, const ExploreFilter(favorites: true))),
          SettingItem(LucideIcons.userPlus, 'Inviter mes amis', hint: 'Concours', tone: Tone.green, onTap: () => open(context, const ReferralScreen())),
          SettingItem(LucideIcons.bell, 'Notifications', onTap: () => open(context, const NotificationsScreen())),
        ]),
        SettingGroup('Préférences', [
          SettingItem(LucideIcons.mapPin, 'Mon quartier', hint: account.neighborhood, onTap: () => showSheet<void>(context, (_) => QuarterSheet(current: account.neighborhood))),
          SettingToggle(LucideIcons.volume2, 'Sons', on: settings.sound, onChanged: (v) => set(sound: v)),
          SettingToggle(LucideIcons.smartphone, 'Vibrations', on: settings.haptics, onChanged: (v) => set(haptics: v)),
        ]),
        SettingGroup('Aide', [
          SettingItem(LucideIcons.circleQuestionMark, 'Comment ça marche ?', onTap: () => showSheet<void>(context, (_) => const HelpSheet())),
          SettingItem(LucideIcons.messageCircle, 'Écrire à Bakko sur WhatsApp', onTap: () => openExternal(context, whatsApp('Bonjour Bakko !'))),
          SettingItem(LucideIcons.shield, 'Confidentialité et conditions', onTap: () => openExternal(context, 'https://www.bakko.win/')),
        ]),
        // Affichage seulement : le rôle est revérifié par le serveur à chaque appel.
        if (account.merchantId != null && Env.merchantPrefix.isNotEmpty)
          SettingGroup('Commerçant', [SettingItem(LucideIcons.store, 'Ouvrir l\'espace commerçant', onTap: () => open(context, const MerchantSpace()))]),
        SettingGroup('Compte', [SettingItem(LucideIcons.logOut, 'Se déconnecter', tone: Tone.danger, onTap: () => askSignOut(context, ref))]),
        const AppVersion(),
      ],
    );
  }
}
