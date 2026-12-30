import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/burst.dart';
import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../../wallet/wallet_controller.dart';
import '../payout_kind.dart';

class PayoutReceipt {
  const PayoutReceipt({required this.kind, required this.provider, required this.number, required this.amount});
  final PayoutKind kind;
  final String provider;
  final String number;
  final int amount;

  String get title => kind.isWithdraw ? 'Demande de retrait reçue' : 'Forfait ${kind.label.toLowerCase()} demandé';
  String get text => kind.isWithdraw
      ? '$provider · vers le $number. L\'argent arrive sous 24 h, on te prévient.'
      : '$provider · pour le $number. Tu le reçois très vite, on te prévient.';
}

class PayoutDone extends StatelessWidget {
  const PayoutDone(this.receipt, {super.key});
  final PayoutReceipt receipt;

  @override
  Widget build(BuildContext context) => StageScaffold(
        center: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                const StageDisc(Icons.check_rounded),
                Positioned.fill(child: CoinBurst(count: 22, seed: receipt.amount)),
              ],
            ),
            const SizedBox(height: 32),
            Text(receipt.title, style: ts(15, w: 600, c: BakkoColors.green)),
            const SizedBox(height: 8),
            Text(money(receipt.amount), style: ts(44, w: 700, h: 1, ls: -.035, tabular: true)),
            Container(
              constraints: const BoxConstraints(maxWidth: 300),
              margin: const EdgeInsets.only(top: 12, bottom: 20),
              child: Text(receipt.text, textAlign: TextAlign.center, style: ts(15, c: Colors.white70, h: 1.6)),
            ),
            const RemainingBalance(),
          ],
        ),
        bottom: [BkButton('Super !', onTap: () => goTab(context, ShellTab.wallet))],
      );
}

/// Seulement le solde relu après la demande : jamais l'ancien.
class RemainingBalance extends ConsumerWidget {
  const RemainingBalance({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);
    if (!wallet.hasValue || wallet.isLoading || wallet.hasError) return const SizedBox.shrink();
    return Text('Il te reste ${money(wallet.requireValue.balance)}', style: ts(13, c: Colors.white60));
  }
}
