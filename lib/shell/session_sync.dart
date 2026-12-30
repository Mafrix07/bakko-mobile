import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/offline/outbox_controller.dart';
import '../core/ui/burst.dart';
import '../core/utils/format.dart';
import '../features/cart/cart.dart';
import '../features/catalog/catalog_controller.dart';
import '../features/member/member_controller.dart';
import '../features/wallet/wallet.dart';
import '../features/wallet/wallet_controller.dart';

/// Tient les données du membre à jour tant qu'il est connecté, et fête les gains validés.
class SessionSync extends ConsumerStatefulWidget {
  const SessionSync({required this.child, super.key});
  final Widget child;

  @override
  ConsumerState<SessionSync> createState() => _SessionSyncState();
}

class _SessionSyncState extends ConsumerState<SessionSync> with WidgetsBindingObserver {
  /// Plus vieux : on ne fête pas un achat de la veille.
  static const _fresh = Duration(hours: 6);

  bool _celebrating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(outboxProvider.notifier).resume();
      ref.read(catalogProvider.notifier).refreshIfStale();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    unawaited(MemberController.sync(ProviderScope.containerOf(context, listen: false)));
    unawaited(ref.read(catalogProvider.notifier).refreshIfStale());
  }

  Future<void> _celebrate() async {
    if (_celebrating) return;
    _celebrating = true;
    try {
      while (mounted) {
        final controller = ref.read(walletProvider.notifier);
        final (purchase, bonus) = controller.uncelebrated();
        final main = purchase ?? bonus;
        if (main == null) return;
        // Marqué d'abord : fermer l'app pendant la fête ne la rejoue pas.
        unawaited(controller.markCelebrated([?purchase?.id, ?bonus?.id]));
        if (DateTime.now().difference(main.updatedAt ?? main.createdAt) > _fresh) continue;
        final order = main.kind == EntryKind.order;
        await showCelebration(
          context,
          amount: main.value,
          title: purchase == null ? 'Bonus débloqué' : order ? 'Commande remise' : 'Achat validé',
          subtitle: purchase == null ? null : '${main.label} a validé ${order ? 'ta commande' : 'ton achat'} de ${money(main.amount)}.',
          bonus: purchase == null ? null : bonus?.value,
        );
      }
    } finally {
      _celebrating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Écoutés ici, ils vivent autant que la session, quel que soit l'onglet.
    ref
      ..listen(walletProvider, (_, next) {
        if (next.hasValue && !next.isLoading) unawaited(_celebrate());
      })
      ..listen(memberProvider, (_, _) {})
      ..listen(cartProvider, (_, _) {});
    return widget.child;
  }
}
