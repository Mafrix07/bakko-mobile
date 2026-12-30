import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../auth/account.dart';
import '../../member/member_controller.dart';
import '../../wallet/wallet_controller.dart';
import 'pass_sheet.dart';

/// Carte de membre : la toucher ouvre le pass.
class MemberCard extends StatelessWidget {
  const MemberCard(this.account, {super.key});
  final Account account;

  @override
  Widget build(BuildContext context) => Tap(
        scale: .98,
        onTap: () {
          Haptic.tap();
          showSheet<void>(context, (_) => PassSheet(account), dark: true);
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: nightBox(),
          child: Column(
            spacing: 20,
            children: [
              Row(
                children: [
                  InitialAvatar(account.initial, radius: 28, font: 24, bg: BakkoColors.green, fg: BakkoColors.ink),
                  const SizedBox(width: 16),
                  Expanded(child: MemberIdentity(account)),
                  const Icon(LucideIcons.chevronRight, size: 20, color: Color(0x66FFFFFF)),
                ],
              ),
              const MemberStats(),
            ],
          ),
        ),
      );
}

class MemberIdentity extends StatelessWidget {
  const MemberIdentity(this.account, {super.key});
  final Account account;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(account.firstName ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(20, w: 700, c: Colors.white)),
          Text('${account.prettyNumber} · ${account.neighborhood}', style: ts(13, c: Colors.white60)),
          const SizedBox(height: 6),
          Tag(
            '${account.founder ? 'Membre fondateur' : 'Membre'} · n°${account.memberNo}',
            bg: BakkoColors.gold.withValues(alpha: .15),
            fg: BakkoColors.gold,
            size: 11.5,
            pad: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          ),
        ],
      );
}

class MemberStats extends ConsumerWidget {
  const MemberStats({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider).value;
    final favorites = ref.watch(memberProvider.select((m) => m.favorites.length));
    final purchases = wallet?.purchases ?? 0;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: const Color(0x0FFFFFFF), borderRadius: BorderRadius.circular(14)),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(child: MemberStat(wallet == null ? '…' : money(wallet.earnedTotal), 'gagnés')),
            const VerticalDivider(width: 1, color: Color(0x1AFFFFFF)),
            Expanded(child: MemberStat(wallet == null ? '…' : '$purchases', purchases > 1 ? 'achats' : 'achat')),
            const VerticalDivider(width: 1, color: Color(0x1AFFFFFF)),
            Expanded(child: MemberStat('$favorites', favorites > 1 ? 'favoris' : 'favori')),
          ],
        ),
      ),
    );
  }
}

class MemberStat extends StatelessWidget {
  const MemberStat(this.value, this.label, {super.key});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(16, w: 700, c: Colors.white, tabular: true)),
          Text(label, style: ts(11, w: 600, c: const Color(0x8CFFFFFF))),
        ],
      );
}
