import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/env.dart';
import '../../core/ui/widgets.dart';
import '../auth/auth_controller.dart';
import 'widgets/contest_banner.dart';
import 'widgets/referral_code_card.dart';
import 'widgets/share_buttons.dart';

String referralLink(String code) => '${Env.webUrl}/?parrain=${Uri.encodeQueryComponent(code)}';

class ReferralScreen extends ConsumerWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (auth is! SignedIn) return const Scaffold();
    final code = auth.account.referralCode;
    return DetailScaffold(
      header: const PageHeader('Inviter mes amis'),
      children: [
        const ContestBanner(),
        const SizedBox(height: 16),
        const PrizeRow(),
        const SizedBox(height: 16),
        ReferralCodeCard(auth.account),
        const SizedBox(height: 16),
        ShareButtons(
          'Yo ! Avec Bakko, une partie de ce que tu dépenses à Lomé te revient (shawarma, barbier, baskets…). '
          'Inscris-toi avec mon code $code : ${referralLink(code)}',
        ),
      ],
    );
  }
}
