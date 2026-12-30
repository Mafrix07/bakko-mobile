import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../catalog/catalog.dart';
import '../payout_kind.dart';

/// Pas encore assez de cashback.
class PayoutLocked extends StatelessWidget {
  const PayoutLocked({required this.kind, required this.balance, required this.onBundle, super.key});
  final PayoutKind kind;
  final int balance;
  final VoidCallback onBundle;

  @override
  Widget build(BuildContext context) {
    final small = ts(12, w: 700, c: BakkoColors.muted, tabular: true);
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(24),
      decoration: cardBox(),
      child: Column(
        children: [
          const IconChip(LucideIcons.lock, size: 56, radius: 16, iconSize: 24, bg: BakkoColors.goldSoft, fg: BakkoColors.goldInk),
          const SizedBox(height: 16),
          Text('${kind.isWithdraw ? 'Retrait' : 'Forfaits'} dès ${money(kind.min)}', textAlign: TextAlign.center, style: ts(20, w: 700)),
          const SizedBox(height: 4),
          Text('Encore ${money(kind.min - balance)} de cashback et c\'est débloqué.', textAlign: TextAlign.center, style: ts(14, c: BakkoColors.muted)),
          const SizedBox(height: 20),
          ProgressBar(balance, kind.min),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(money(balance), style: small), Text(money(kind.min), style: small)]),
          if (kind.isWithdraw && balance >= redeemMin) ...[
            const SizedBox(height: 20),
            BkButton('Prendre un forfait en attendant', variant: Bv.soft, size: Bs.md, onTap: onBundle),
          ],
        ],
      ),
    );
  }
}
