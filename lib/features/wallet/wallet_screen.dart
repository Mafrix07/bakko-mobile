import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_exception.dart';
import '../../core/offline/outbox_controller.dart';
import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import 'wallet.dart';
import 'wallet_controller.dart';
import 'widgets/balance_card.dart';
import 'widgets/entry_row.dart';
import 'widgets/outbox_card.dart';
import 'widgets/wallet_goal.dart';
import 'widgets/wallet_header.dart';

enum EntryFilter {
  all,
  gained,
  used;

  bool keeps(LedgerEntry e) => switch (this) { all => true, gained => e.value > 0, used => e.value < 0 };
}

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({required this.padding, super.key});
  final EdgeInsets padding;

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  EntryFilter _filter = EntryFilter.all;

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(walletProvider);
    final value = wallet.value;
    final queue = ref.watch(outboxProvider);
    final days = <String, List<LedgerEntry>>{};
    for (final e in value?.entries ?? const <LedgerEntry>[]) {
      if (_filter.keeps(e)) (days[dayLabel(e.createdAt)] ??= []).add(e);
    }
    final head = <Widget>[
      const WalletHeader(),
      const SizedBox(height: 16),
      if (value != null)
        BalanceCard(value, waiting: queue.length)
      else if (wallet.hasError)
        ErrorPanel(message: AppException.textOf(wallet.error!), onRetry: () => ref.invalidate(walletProvider))
      else
        const Padding(padding: EdgeInsets.all(48), child: Center(child: Spinner(size: 32, color: BakkoColors.greenInk))),
      if (queue.isNotEmpty) ...[const SizedBox(height: 16), OutboxCard(queue)],
      if (value != null) ...[
        const SizedBox(height: 16),
        if (value.lockedBonus case final bonus?) LockedBonusCard(bonus) else WithdrawGoal(value.balance),
        if (value.earnedTotal > 0) ...[const SizedBox(height: 12), EarnedTotalCard(value.earnedTotal)],
        HistoryHeader(filter: _filter, onChanged: (f) => setState(() => _filter = f)),
        if (days.isEmpty) const NoEntry(),
      ],
    ];
    final groups = days.entries.toList(growable: false);
    // Les jours sont construits au fil du défilement.
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, widget.padding.top + 16, 16, widget.padding.bottom),
      itemCount: head.length + groups.length,
      itemBuilder: (_, i) => i < head.length ? head[i] : EntryDay(groups[i - head.length].key, entries: groups[i - head.length].value),
    );
  }
}
