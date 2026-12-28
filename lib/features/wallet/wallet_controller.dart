import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'wallet.dart';

final walletProvider = AsyncNotifierProvider.autoDispose<WalletController, Wallet>(WalletController.new);

class WalletController extends AsyncNotifier<Wallet> {
  @override
  Future<Wallet> build() => _fetch();

  Future<Wallet> _fetch() => ref.read(apiProvider).get('wallet', Wallet.fromJson);

  /// Recharge en gardant l'affichage actuel ; l'erreur éventuelle est levée.
  Future<void> refresh() async {
    final wallet = await _fetch();
    if (ref.mounted) state = AsyncData(wallet);
  }
}
