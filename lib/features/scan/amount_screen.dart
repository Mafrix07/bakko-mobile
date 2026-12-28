import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/offline/outbox_controller.dart';
import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import '../catalog/catalog.dart';
import 'scan_result_screen.dart';

const _payments = {'cash': 'Espèces', 'mixx': 'Mixx', 'flooz': 'Flooz'};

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
    setState(() => _busy = true);
    // Un identifiant par achat envoyé, partagé par tous ses renvois.
    final clientUuid = OutboxController.newClientUuid();
    try {
      final entry = await ref.read(outboxProvider.notifier).submit(
            clientUuid: clientUuid,
            code: widget.merchant.code,
            merchantName: widget.merchant.name,
            amount: _amount,
            payment: _payment,
          );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => entry == null
            ? QueuedScanScreen(clientUuid: clientUuid, merchantName: widget.merchant.name, amount: _amount)
            : ScanWaitingScreen(entry: entry),
      ));
    } catch (e) {
      if (!mounted) return;
      showError(context, e);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final merchant = widget.merchant;
    final estimate = merchant.estimate(_amount);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, title: Text(merchant.name)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const Text('Combien as-tu payé ?', style: TextStyle(color: BakkoColors.muted, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(
                        money(_amount),
                        style: TextStyle(
                          fontSize: 46,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                          color: _amount == 0 ? BakkoColors.line : BakkoColors.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Pill(
                        switch (estimate) {
                          null => 'Cashback calculé à l\'envoi',
                          0 => '${merchant.rate} % remboursés',
                          final gain => 'Tu gagnes +${money(gain)}',
                        },
                        tone: Tone.green,
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final MapEntry(:key, :value) in _payments.entries)
                            ChoiceChip(
                              label: Text(value),
                              selected: _payment == key,
                              onSelected: _busy ? null : (_) => setState(() => _payment = key),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  Keypad(onKey: _press, extra: '00'),
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: _amount < _min ? 'Entre le montant (100 F minimum)' : 'Envoyer au vendeur',
                    busy: _busy,
                    onPressed: _amount < _min ? null : _submit,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
