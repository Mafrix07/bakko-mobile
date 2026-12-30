import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_exception.dart';
import '../../core/providers.dart';
import 'wallet.dart';

/// Vit tant que l'accueil est monté : détruit à la déconnexion, avec les gains en mémoire.
final walletProvider = AsyncNotifierProvider.autoDispose<WalletController, Wallet>(WalletController.new);

class WalletController extends AsyncNotifier<Wallet> {
  static const _maxPages = 50;

  final _celebrated = <String>{};

  @override
  Future<Wallet> build() => _fetch();

  /// Toutes les pages : les totaux affichés additionnent les lignes.
  Future<Wallet> _fetch() async {
    final api = ref.read(apiProvider);
    final first = await api.get('wallet', Wallet.fromJson, query: {'limit': 100});
    final byId = {for (final e in first.entries) e.id: e};
    var cursor = first.nextCursor;
    for (var page = 1; cursor != null && page < _maxPages; page++) {
      final next = await api.get('wallet', Wallet.fromJson, query: {'limit': 100, 'cursor': cursor});
      for (final e in next.entries) {
        byId.putIfAbsent(e.id, () => e);
      }
      cursor = next.nextCursor;
    }
    return Wallet(
      balance: first.balance,
      entries: byId.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    );
  }

  /// Recharge en gardant l'affichage actuel ; l'erreur éventuelle est levée.
  Future<void> refresh() async {
    final wallet = await _fetch();
    if (ref.mounted) state = AsyncData(wallet);
  }

  /// Gains validés dont la fête n'a pas encore été montrée : (achat, bonus).
  (LedgerEntry?, LedgerEntry?) uncelebrated() {
    final fresh = (state.value?.entries ?? const <LedgerEntry>[])
        .where((e) => e.status == EntryStatus.validated && e.value > 0 && !e.celebrated && !_celebrated.contains(e.id));
    return (
      fresh.where((e) => e.isPurchase).firstOrNull,
      fresh.where((e) => e.kind == EntryKind.bonus).firstOrNull,
    );
  }

  Future<void> markCelebrated(List<String> ids) async {
    _celebrated.addAll(ids);
    try {
      await ref.read(apiProvider).postEmpty('wallet/celebrated', {'ids': ids});
    } on AppException {
      // Au pire, la fête sera remontrée une fois au prochain lancement.
    }
  }
}
