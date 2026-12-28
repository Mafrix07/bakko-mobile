import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import 'merchant_controller.dart';
import 'merchant_scan.dart';

class MerchantScansScreen extends ConsumerStatefulWidget {
  const MerchantScansScreen({super.key});

  @override
  ConsumerState<MerchantScansScreen> createState() => _MerchantScansScreenState();
}

class _MerchantScansScreenState extends ConsumerState<MerchantScansScreen> {
  bool _history = false;

  Future<void> _decide(MerchantScan scan, bool accept) async {
    if (!accept && !await _confirmRefusal(scan)) return;
    if (!mounted) return;
    try {
      final updated = await ref.read(merchantProvider.notifier).decide(scan.id, accept: accept);
      if (!mounted) return;
      showMessage(context, switch (updated.status) {
        MerchantScanStatus.validated => 'Validé : ${money(updated.amount)} de ${updated.customerName}.',
        MerchantScanStatus.refused => 'Achat refusé.',
        MerchantScanStatus.awaitingTickets => 'Validé, mais il manque des tickets : rechargez pour créditer le client.',
        MerchantScanStatus.pending => 'Décision en cours.',
      });
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<bool> _confirmRefusal(MerchantScan scan) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Refuser cet achat ?'),
          content: Text('${scan.customerName} · ${money(scan.amount)}. Le client sera prévenu et ne recevra pas son cashback.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: BakkoColors.danger),
              child: const Text('Refuser'),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(merchantProvider);
    final controller = ref.read(merchantProvider.notifier);
    if (state.scans == null) {
      final error = state.error;
      return error == null
          ? const Center(child: CircularProgressIndicator())
          : ErrorPanel(message: error.message, onRetry: controller.refresh);
    }
    final pending = state.pending.toList(growable: false);
    final rows = _history ? state.decided.toList(growable: false) : pending;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text('À valider (${pending.length})')),
              const ButtonSegment(value: true, label: Text('Historique')),
            ],
            selected: {_history},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _history = s.first),
          ),
        ),
        if (state.error != null)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Pill('Liste pas à jour : réseau instable', tone: Tone.gold),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => controller.refresh(),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: rows.isEmpty ? 1 : rows.length,
              itemBuilder: (_, i) {
                if (rows.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(40),
                    child: Text(
                      _history ? 'Aucun achat cette semaine.' : 'Aucun achat à valider.\nLes nouveaux arrivent tout seuls.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: BakkoColors.muted),
                    ),
                  );
                }
                final scan = rows[i];
                return Padding(
                  key: ValueKey(scan.id),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ScanCard(
                    scan,
                    busy: state.deciding.contains(scan.id),
                    onDecide: scan.status == MerchantScanStatus.pending ? (accept) => _decide(scan, accept) : null,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ScanCard extends StatelessWidget {
  const _ScanCard(this.scan, {required this.busy, required this.onDecide});

  final MerchantScan scan;
  final bool busy;
  final ValueChanged<bool>? onDecide;

  @override
  Widget build(BuildContext context) {
    final decide = onDecide;
    final payment = switch (scan.payment) { 'cash' => 'Espèces', 'mixx' => 'Mixx', 'flooz' => 'Flooz', _ => null };
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(scan.customerName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
              Text(money(scan.amount), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [
              if (scan.offline) 'Scanné hors connexion le ${shortDate(scan.scannedAt)}' else shortDate(scan.scannedAt),
              ?payment,
              'cashback ${money(scan.cashback)}',
            ].join(' · '),
            style: const TextStyle(color: BakkoColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              if (scan.newCustomer) const Pill('Nouveau client', tone: Tone.green),
              ...switch (scan.status) {
                MerchantScanStatus.pending => const <Widget>[],
                MerchantScanStatus.validated => const [Pill('Validé', tone: Tone.green)],
                MerchantScanStatus.refused => const [Pill('Refusé', tone: Tone.danger)],
                MerchantScanStatus.awaitingTickets => const [Pill('En attente de tickets', tone: Tone.gold)],
              },
            ],
          ),
          if (decide != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: busy ? null : () => decide(false), child: const Text('Refuser'))),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: PrimaryButton(label: 'Valider', busy: busy, onPressed: () => decide(true))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
