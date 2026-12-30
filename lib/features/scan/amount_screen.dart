import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/offline/outbox_controller.dart';
import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import '../catalog/catalog.dart';
import 'queued_scan_screen.dart';
import 'scan_waiting_screen.dart';
import 'widgets/amount_widgets.dart';

class AmountScreen extends ConsumerStatefulWidget {
  const AmountScreen({required this.merchant, super.key});

  final Merchant merchant;

  @override
  ConsumerState<AmountScreen> createState() => _AmountScreenState();
}

class _AmountScreenState extends ConsumerState<AmountScreen> {
  // Mêmes bornes que bakko-api (ScanRules), qui reste juge.
  static const _min = 100;
  static const _max = 500000;

  int _amount = 0;
  String _payment = 'cash';
  bool _busy = false;

  void _press(String key) {
    if (_busy) return;
    final next = switch (key) {
      'del' => _amount ~/ 10,
      '00' => _amount * 100,
      _ => _amount * 10 + int.parse(key),
    };
    if (next <= _max) setState(() => _amount = next);
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _busy = true);
    // Un identifiant par achat envoyé, partagé par tous ses renvois.
    final clientUuid = OutboxController.newClientUuid();
    final merchant = widget.merchant;
    try {
      final entry = await ref.read(outboxProvider.notifier).submit(
            clientUuid: clientUuid,
            code: merchant.code,
            merchantName: merchant.name,
            amount: _amount,
            payment: _payment,
          );
      Haptic.pop();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => entry == null
            ? QueuedScanScreen(clientUuid: clientUuid, merchant: merchant, amount: _amount)
            : ScanWaitingScreen(entry: entry, merchant: merchant),
      ));
    } catch (e) {
      if (!mounted) return;
      showError(context, e);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: BakkoColors.card,
        body: SafeArea(
          child: Column(
            children: [
              AmountTopBar(widget.merchant),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      children: [
                        Text('Combien as-tu payé ?', style: ts(15, w: 600, c: BakkoColors.muted)),
                        const SizedBox(height: 8),
                        BigAmount(_amount),
                        const SizedBox(height: 16),
                        EarnPreview(amount: _amount, earn: widget.merchant.estimate(_amount)),
                        const SizedBox(height: 20),
                        QuickAmounts(onPick: (v) {
                          if (!_busy) setState(() => _amount = v);
                        }),
                        const SizedBox(height: 16),
                        PaymentChips(value: _payment, onPick: (v) {
                          if (!_busy) setState(() => _payment = v);
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  spacing: 12,
                  children: [
                    Keypad(onKey: _press, extra: '00'),
                    BkButton(
                      _busy
                          ? 'Envoi au vendeur…'
                          : _amount < _min
                              ? 'Entre le montant (100 F minimum)'
                              : 'Envoyer au vendeur · ${money(_amount)}',
                      busy: _busy,
                      onTap: _amount < _min ? null : _submit,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
