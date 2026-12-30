import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_exception.dart';
import '../../core/providers.dart';
import '../../core/security/screen_guard.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import '../../navigation.dart';
import '../auth/auth_controller.dart';
import '../catalog/catalog.dart';
import '../wallet/wallet_controller.dart';
import 'payout_kind.dart';
import 'widgets/payout_done.dart';
import 'widgets/payout_fields.dart';
import 'widgets/payout_locked.dart';
import 'widgets/uncertain_dialog.dart';

/// Forfaits et retraits, payés à la main par l'équipe Bakko.
class PayoutScreen extends ConsumerStatefulWidget {
  const PayoutScreen({this.kind = PayoutKind.internet, super.key});

  final PayoutKind kind;

  @override
  ConsumerState<PayoutScreen> createState() => _PayoutScreenState();
}

class _PayoutScreenState extends ConsumerState<PayoutScreen> {
  late PayoutKind _kind = widget.kind;
  String _operator = 'yas';
  String _wallet = 'mixx_by_yas';
  int? _amount;
  final _phone = TextEditingController();
  bool _busy = false;
  PayoutReceipt? _done;

  /// Solde relu auprès du serveur à l'ouverture : pas de demande sur un solde périmé.
  bool _fresh = false;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    if (ref.read(authProvider) case SignedIn(:final account)) _phone.text = prettyPhone(account.phone);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshBalance());
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _refreshBalance() async {
    if (_checking || !mounted) return;
    setState(() => _checking = true);
    try {
      await ref.read(walletProvider.notifier).refresh();
      if (mounted) setState(() => _fresh = true);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  void _select(PayoutKind kind) => setState(() {
        _kind = kind;
        _amount = null;
      });

  Future<void> _submit(int amount, String phone) async {
    if (_busy) return;
    final kind = _kind;
    final provider = kind.isWithdraw ? payoutWallets[_wallet]!.$1 : payoutOperators[_operator]!.$1;
    final number = '+228 ${prettyPhone(phone)}';
    final confirmed = await confirmSheet(
      context,
      icon: kind.icon,
      title: '${kind.isWithdraw ? 'Retrait' : 'Forfait ${kind.label.toLowerCase()}'} $provider de ${money(amount)}',
      text: 'Pour le $number. Vérifie bien le numéro : le montant est retiré de ton solde tout de suite.',
      yes: 'Confirmer',
      no: 'Corriger',
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(apiProvider).post('payouts', {
        'method': switch (kind) { PayoutKind.internet => 'data', PayoutKind.call => 'call', PayoutKind.withdraw => _wallet },
        'amount': amount,
        'phone': phone,
        if (!kind.isWithdraw) 'operator': _operator,
      }, (_) {});
      if (!mounted) return;
      ref.invalidate(walletProvider);
      Haptic.coins();
      setState(() => _done = PayoutReceipt(kind: kind, provider: provider, number: number, amount: amount));
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      if (!e.maybeSent) return showError(context, e);
      // L'API n'a pas de clé d'idempotence pour les retraits : renvoyer pourrait créer une
      // deuxième demande. On ne rejoue jamais, on fait vérifier.
      await showDialog<void>(context: context, barrierDismissible: false, builder: (_) => const UncertainDialog());
      if (!mounted) return;
      ref.invalidate(walletProvider);
      goTab(context, ShellTab.wallet);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_done case final receipt?) return SecureScreen(child: PayoutDone(receipt));
    final balance = ref.watch(walletProvider).value?.balance;
    final known = balance ?? 0;
    final locked = balance != null && balance < _kind.min;
    // Retrait : tout le solde est proposé d'office, comme dans la PWA.
    final amount = _amount ?? (_kind.isWithdraw && known >= withdrawMin ? known.clamp(0, withdrawMax) : null);
    final phone = togoPhone(_phone.text);
    final ready = amount != null && amount <= known && amount >= _kind.min && phone != null;
    return SecureScreen(
      child: DetailScaffold(
        header: PageHeader('Utiliser mes gains', subtitle: 'Solde : ${balance == null ? '…' : money(balance)}'),
        bottom: locked
            ? null
            : !_fresh
                ? BkButton('Vérifier mon solde', busy: _checking, onTap: _refreshBalance)
                : PayoutButton(kind: _kind, amount: amount, busy: _busy, onTap: ready ? () => _submit(amount, phone) : null),
        children: [
          Segmented<PayoutKind>(
            height: 44,
            radius: 16,
            options: [for (final k in PayoutKind.values) (k, k.label, k.icon)],
            value: _kind,
            onChanged: _select,
          ),
          FadeUp(
            key: ValueKey(_kind),
            child: locked
                ? PayoutLocked(kind: _kind, balance: known, onBundle: () => _select(PayoutKind.internet))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_kind.isWithdraw) ...[
                        WalletPicker(value: _wallet, onChanged: (v) => setState(() => _wallet = v)),
                        WithdrawAmounts(balance: known, value: amount, onChanged: (v) => setState(() => _amount = v)),
                      ] else ...[
                        OperatorPicker(value: _operator, onChanged: (v) => setState(() => _operator = v)),
                        BundleAmounts(kind: _kind, balance: known, value: amount, onChanged: (v) => setState(() => _amount = v)),
                      ],
                      const PayoutHeading('Numéro qui reçoit'),
                      PayoutPhoneField(_phone, onChanged: () => setState(() {})),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
