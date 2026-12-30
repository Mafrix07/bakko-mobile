import 'package:flutter/material.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/phone_formatter.dart';
import '../../catalog/catalog.dart';
import '../payout_kind.dart';

class PayoutHeading extends StatelessWidget {
  const PayoutHeading(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 24, bottom: 10), child: Text(text, style: ts(14, w: 600, c: BakkoColors.muted)));
}

class PayoutButton extends StatelessWidget {
  const PayoutButton({required this.kind, required this.amount, required this.busy, required this.onTap, super.key});
  final PayoutKind kind;
  final int? amount;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => BkButton(
        busy
            ? 'Envoi en cours…'
            : amount == null
                ? 'Choisis un montant'
                : kind.isWithdraw
                    ? 'Retirer ${money(amount!)}'
                    : 'Activer mon forfait · ${money(amount!)}',
        busy: busy,
        onTap: onTap,
      );
}

class WalletPicker extends StatelessWidget {
  const WalletPicker({required this.value, required this.onChanged, super.key});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PayoutHeading('Vers quel compte ?'),
          TwoColumns(children: [
            for (final MapEntry(:key, value: (label, badge)) in payoutWallets.entries)
              Choice(
                active: value == key,
                onTap: () => onChanged(key),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [WalletBadge(badge, size: 40), const SizedBox(height: 6), Text(label, style: ts(15, w: 600))],
                ),
              ),
          ]),
        ],
      );
}

class OperatorPicker extends StatelessWidget {
  const OperatorPicker({required this.value, required this.onChanged, super.key});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PayoutHeading('Opérateur'),
          TwoColumns(children: [
            for (final MapEntry(:key, value: (label, color)) in payoutOperators.entries)
              Choice(
                active: value == key,
                onTap: () => onChanged(key),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                    const SizedBox(height: 6),
                    Text(label, style: ts(16, w: 600)),
                  ],
                ),
              ),
          ]),
        ],
      );
}

class WithdrawAmounts extends StatelessWidget {
  const WithdrawAmounts({required this.balance, required this.value, required this.onChanged, super.key});
  final int balance;
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final all = balance.clamp(0, withdrawMax);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PayoutHeading('Combien ?'),
        TwoColumns(children: [
          for (final v in {withdrawMin, if (all > withdrawMin) all})
            AmountChoice(
              v,
              v == balance ? 'Tout mon solde' : v == withdrawMin ? 'Minimum' : 'Maximum',
              active: value == v,
              onTap: v <= balance ? () => onChanged(v) : null,
            ),
        ]),
      ],
    );
  }
}

class BundleAmounts extends StatelessWidget {
  const BundleAmounts({required this.kind, required this.balance, required this.value, required this.onChanged, super.key});
  final PayoutKind kind;
  final int balance;
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PayoutHeading('Montant du forfait'),
          TwoColumns(children: [
            for (final v in kind.bundles)
              AmountChoice(
                v,
                v <= balance ? 'Forfait ${kind.label.toLowerCase()}' : 'Encore ${money(v - balance)}',
                coin: true,
                active: value == v,
                onTap: v <= balance ? () => onChanged(v) : null,
              ),
          ]),
        ],
      );
}

class AmountChoice extends StatelessWidget {
  const AmountChoice(this.amount, this.text, {required this.active, required this.onTap, this.coin = false, super.key});
  final int amount;
  final String text;
  final bool active;
  final VoidCallback? onTap;
  final bool coin;

  @override
  Widget build(BuildContext context) => Choice(
        active: active,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  if (coin) ...const [Coin(18), SizedBox(width: 6)],
                  Text(money(amount), style: ts(coin ? 22 : 20, w: 700, tabular: true)),
                ],
              ),
            ),
            Text(text, style: ts(12, w: 600, c: BakkoColors.muted)),
          ],
        ),
      );
}

class PayoutPhoneField extends StatelessWidget {
  const PayoutPhoneField(this.controller, {required this.onChanged, super.key});
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: BakkoColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: BakkoColors.line, width: 2)),
        child: Row(
          children: [
            Text('+228', style: ts(17, w: 700, c: BakkoColors.muted)),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                label: 'Numéro de téléphone',
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.phone,
                  inputFormatters: const [PhoneFormatter()],
                  onChanged: (_) => onChanged(),
                  style: ts(18, w: 700, c: BakkoColors.ink, ls: .025),
                  decoration: const InputDecoration.collapsed(hintText: '90 12 34 56'),
                ),
              ),
            ),
          ],
        ),
      );
}
