import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../auth/account.dart';

class ReferralCodeCard extends StatelessWidget {
  const ReferralCodeCard(this.account, {super.key});
  final Account account;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ton code', style: ts(14, w: 600, c: BakkoColors.muted)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: ReferralCode(account.referralCode)),
                const SizedBox(width: 12),
                CopyCodeButton(account.referralCode),
              ],
            ),
            const SizedBox(height: 16),
            InvitedStats(invited: account.invited, active: account.invitedActive),
            const SizedBox(height: 12),
            Text('Un ami est « actif » quand il a fait au moins un achat validé chez un partenaire.', style: ts(12, c: BakkoColors.muted, h: 1.6)),
          ],
        ),
      );
}

class ReferralCode extends StatelessWidget {
  const ReferralCode(this.code, {super.key});
  final String code;

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(code, style: ts(26, w: 700, ls: .025).copyWith(fontFamily: 'monospace')),
      );
}

class CopyCodeButton extends StatelessWidget {
  const CopyCodeButton(this.code, {super.key});
  final String code;

  @override
  Widget build(BuildContext context) => BkButton('Copier', icon: LucideIcons.copy, variant: Bv.soft, size: Bs.sm, block: false, onTap: () async {
        await Clipboard.setData(ClipboardData(text: code));
        Haptic.pop();
        if (context.mounted) showSuccess(context, 'Code copié !');
      });
}

class InvitedStats extends StatelessWidget {
  const InvitedStats({required this.invited, required this.active, super.key});
  final int invited;
  final int active;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: BakkoColors.surface, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Expanded(child: InvitedStat(invited, 'amis inscrits')),
            Expanded(child: InvitedStat(active, 'amis actifs', coin: true)),
          ],
        ),
      );
}

class InvitedStat extends StatelessWidget {
  const InvitedStat(this.value, this.label, {this.coin = false, super.key});
  final int value;
  final String label;
  final bool coin;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (coin) ...const [Coin(18), SizedBox(width: 6)],
              Text('$value', style: ts(24, w: 700, c: coin ? BakkoColors.greenInk : BakkoColors.ink, tabular: true)),
            ],
          ),
          Text(label, style: ts(12, w: 600, c: BakkoColors.muted)),
        ],
      );
}
