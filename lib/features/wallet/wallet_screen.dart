import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_exception.dart';
import '../../core/offline/outbox_controller.dart';
import '../../core/offline/queued_scan.dart';
import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import '../payout/payout_screen.dart';
import 'wallet.dart';
import 'wallet_controller.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(walletProvider.notifier).refresh();
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);
    final queue = ref.watch(outboxProvider);
    final value = wallet.value;
    final entries = value?.entries ?? const <LedgerEntry>[];
    final header = <Widget>[
      if (value != null) _BalanceCard(value),
      for (final scan in queue) _QueuedTile(scan, key: ValueKey(scan.clientUuid)),
      if (value == null && wallet.hasError)
        ErrorPanel(message: AppException.textOf(wallet.error!), onRetry: () => ref.invalidate(walletProvider))
      else if (value == null)
        const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
      else if (entries.isEmpty)
        const Padding(
          padding: EdgeInsets.all(32),
          child: Text('Ton premier achat apparaîtra ici.', textAlign: TextAlign.center, style: TextStyle(color: BakkoColors.muted)),
        ),
    ];
    return RefreshIndicator(
      onRefresh: () => _refresh(context, ref),
      // Seules les lignes visibles sont construites.
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        itemCount: header.length + entries.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: i < header.length ? header[i] : _EntryTile(entries[i - header.length]),
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard(this.wallet);

  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    void open(PayoutKind kind) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PayoutScreen(kind: kind)));
    const light = ButtonStyle(foregroundColor: WidgetStatePropertyAll(Colors.white));
    return DecoratedBox(
      decoration: const BoxDecoration(color: BakkoColors.ink, borderRadius: BorderRadius.all(Radius.circular(22))),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Disponible', style: TextStyle(color: Colors.white70)),
            Text(money(wallet.balance), style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w800)),
            if (wallet.incoming > 0)
              Text('+${money(wallet.incoming)} en attente', style: const TextStyle(color: BakkoColors.green, fontWeight: FontWeight.w600)),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: OutlinedButton(style: light, onPressed: () => open(PayoutKind.bundle), child: const Text('Forfait'))),
                const SizedBox(width: 10),
                Expanded(child: OutlinedButton(style: light, onPressed: () => open(PayoutKind.withdraw), child: const Text('Retrait'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QueuedTile extends ConsumerWidget {
  const _QueuedTile(this.scan, {super.key});

  final QueuedScan scan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outbox = ref.read(outboxProvider.notifier);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('${scan.merchantName} · ${money(scan.amount)}', style: const TextStyle(fontWeight: FontWeight.w700))),
              Pill(scan.isPending ? 'Enregistré hors-ligne' : 'Refusé', tone: scan.isPending ? Tone.gold : Tone.danger),
            ],
          ),
          if (!scan.isPending) ...[
            const SizedBox(height: 6),
            Text(AppException(scan.errorCode ?? AppException.server).message, style: const TextStyle(color: BakkoColors.muted)),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: () => outbox.retry(scan.clientUuid), child: const Text('Réessayer')),
              if (!scan.isPending) TextButton(onPressed: () => outbox.remove(scan.clientUuid), child: const Text('Retirer')),
            ],
          ),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile(this.entry);

  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final gain = entry.value >= 0;
    final refused = entry.status == EntryStatus.refused;
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(shortDate(entry.createdAt), style: const TextStyle(color: BakkoColors.muted, fontSize: 13)),
                if (entry.detail case final detail?) Text(detail, style: const TextStyle(color: BakkoColors.muted, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${gain ? '+' : ''}${money(entry.value)}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: refused ? BakkoColors.muted : gain ? BakkoColors.greenInk : BakkoColors.ink,
                  decoration: refused ? TextDecoration.lineThrough : null,
                ),
              ),
              if (entry.status == EntryStatus.pending) const Pill('En attente', tone: Tone.gold),
              if (refused) const Pill('Refusé', tone: Tone.danger),
            ],
          ),
        ],
      ),
    );
  }
}
