import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_exception.dart';
import '../../core/providers.dart';
import '../../core/security/screen_guard.dart';
import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import '../auth/auth_controller.dart';
import '../wallet/wallet_controller.dart';

enum PayoutKind { bundle, withdraw }

// Mêmes valeurs que bakko-api (apps/payouts/services/strategies.py), qui reste juge.
const _bundles = {
  'data': ('Internet', [200, 500, 1000, 2000]),
  'call': ('Appels', [200, 500, 1000]),
};
const _operators = {'yas': 'Yas', 'moov': 'Moov Africa'};
const _wallets = {'mixx_by_yas': 'Mixx by Yas', 'flooz': 'Flooz'};
const _withdrawMin = 10000;
const _withdrawMax = 500000;

/// Demande de forfait ou de retrait, payée à la main par l'équipe Bakko.
class PayoutScreen extends ConsumerStatefulWidget {
  const PayoutScreen({required this.kind, super.key});

  final PayoutKind kind;

  @override
  ConsumerState<PayoutScreen> createState() => _PayoutScreenState();
}

class _PayoutScreenState extends ConsumerState<PayoutScreen> {
  late String _method = _isBundle ? 'data' : 'mixx_by_yas';
  String _operator = 'yas';
  int? _bundleAmount;
  final _amount = TextEditingController();
  final _phone = TextEditingController();
  bool _busy = false;

  /// Solde relu auprès du serveur à l'ouverture : pas de demande sur un solde périmé.
  bool _fresh = false;

  bool get _isBundle => widget.kind == PayoutKind.bundle;

  @override
  void initState() {
    super.initState();
    if (ref.read(authProvider) case SignedIn(:final account)) _phone.text = togoPhone(account.phone) ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshBalance());
  }

  @override
  void dispose() {
    _amount.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _refreshBalance() async {
    try {
      await ref.read(walletProvider.notifier).refresh();
      if (mounted) setState(() => _fresh = true);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  (int, String) _checked() {
    final phone = togoPhone(_phone.text);
    if (phone == null) throw const AppException('invalid_phone');
    final amount = _isBundle ? _bundleAmount : int.tryParse(_amount.text);
    if (amount == null) throw const AppException('invalid_amount');
    if (!_isBundle && amount < _withdrawMin) throw const AppException('below_minimum');
    if (!_isBundle && amount > _withdrawMax) throw const AppException('invalid_amount');
    if (amount > (ref.read(walletProvider).value?.balance ?? 0)) throw const AppException('insufficient_balance');
    return (amount, phone);
  }

  Future<void> _submit() async {
    if (_busy) return;
    try {
      final (amount, phone) = _checked();
      if (!await _confirm(amount, phone) || !mounted) return;
      setState(() => _busy = true);
      await ref.read(apiProvider).post('payouts', {
        'method': _method,
        'amount': amount,
        'phone': phone,
        if (_isBundle) 'operator': _operator,
      }, (_) {});
      if (!mounted) return;
      ref.invalidate(walletProvider);
      showMessage(context, 'Demande reçue. L\'équipe Bakko s\'en occupe.');
      Navigator.of(context).pop();
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      if (e.maybeSent) {
        await _explainUncertain();
      } else {
        showError(context, e);
      }
    }
  }

  /// L'API n'a pas de clé d'idempotence pour les retraits : après une coupure en plein envoi,
  /// renvoyer pourrait créer une deuxième demande. On ne rejoue jamais, on fait vérifier.
  Future<void> _explainUncertain() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Connexion coupée'),
        content: const Text(
          'On ne sait pas si ta demande est partie. Regarde la liste de tes gains : '
          'si elle y est, ne la refais pas.',
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Voir mes gains'))],
      ),
    );
    if (!mounted) return;
    ref.invalidate(walletProvider);
    Navigator.of(context).pop();
  }

  Future<bool> _confirm(int amount, String phone) async {
    final what = _isBundle ? 'Forfait ${_bundles[_method]!.$1} ${_operators[_operator]}' : 'Retrait ${_wallets[_method]}';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$what de ${money(amount)}'),
        content: Text('Pour le ${prettyPhone(phone)}. Vérifie bien le numéro : le montant est retiré de ton solde tout de suite.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Corriger')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmer')),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(walletProvider).value?.balance;
    return SecureScreen(
      child: Scaffold(
        appBar: AppBar(title: Text(_isBundle ? 'Demander un forfait' : 'Demander un retrait')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Disponible : ${balance == null ? '…' : money(balance)}', style: const TextStyle(color: BakkoColors.muted)),
              const SizedBox(height: 16),
              if (_isBundle) ...[
                _Choices(
                  title: 'Type',
                  options: {for (final e in _bundles.entries) e.key: e.value.$1},
                  selected: _method,
                  onSelected: (v) => setState(() {
                    _method = v;
                    _bundleAmount = null;
                  }),
                ),
                _Choices(title: 'Opérateur', options: _operators, selected: _operator, onSelected: (v) => setState(() => _operator = v)),
                _Choices(
                  title: 'Montant',
                  options: {for (final a in _bundles[_method]!.$2) a: money(a)},
                  selected: _bundleAmount,
                  onSelected: (v) => setState(() => _bundleAmount = v),
                ),
              ] else ...[
                _Choices(title: 'Vers', options: _wallets, selected: _method, onSelected: (v) => setState(() => _method = v)),
                TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                  decoration: const InputDecoration(labelText: 'Montant', suffixText: 'F', helperText: 'À partir de 10 000 F'),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
                decoration: const InputDecoration(labelText: 'Numéro à créditer', prefixText: '+228 '),
              ),
              const SizedBox(height: 24),
              if (_fresh)
                PrimaryButton(label: 'Continuer', busy: _busy, onPressed: _submit)
              else
                OutlinedButton(onPressed: _refreshBalance, child: const Text('Vérifier mon solde')),
            ],
          ),
        ),
      ),
    );
  }
}

class _Choices<T> extends StatelessWidget {
  const _Choices({required this.title, required this.options, required this.selected, required this.onSelected});

  final String title;
  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final MapEntry(:key, :value) in options.entries)
                  ChoiceChip(label: Text(value), selected: key == selected, onSelected: (_) => onSelected(key)),
              ],
            ),
          ],
        ),
      );
}
