import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_exception.dart';
import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import '../wallet/wallet_controller.dart';
import 'member.dart';

/// Commandes, notifications et favoris. En mémoire seulement : détruit à la déconnexion.
final memberProvider = NotifierProvider.autoDispose<MemberController, Member>(MemberController.new);

class MemberController extends Notifier<Member> {
  /// Compte les écritures : une lecture partie avant une écriture est déjà périmée.
  int _writes = 0;

  @override
  Member build() {
    unawaited(Future.microtask(refresh));
    return const Member();
  }

  /// Chaque liste arrive (ou échoue) seule. Renvoie la première erreur, s'il y en a une.
  Future<AppException?> refresh() async {
    if (!ref.mounted) return null;
    final api = ref.read(apiProvider);
    final writes = _writes;
    AppException? error;
    Future<void> load<T>(Future<T> call, Member Function(T) apply) async {
      try {
        final value = await call;
        if (ref.mounted && writes == _writes) state = apply(value);
      } on AppException catch (e) {
        error ??= e;
      }
    }

    await Future.wait([
      load(api.getList('orders', Order.fromJson), (v) => state.copyWith(orders: v)),
      load(api.getList('notices', Notice.fromJson), (v) => state.copyWith(notices: v)),
      load(api.getStrings('favorites'), (v) => state.copyWith(favorites: v)),
    ]);
    return error;
  }

  Future<void> toggleFavorite(String merchantId) async {
    final on = !state.favorites.contains(merchantId);
    _writes++;
    state = state.copyWith(favorites: on ? [merchantId, ...state.favorites] : [for (final f in state.favorites) if (f != merchantId) f]);
    try {
      await ref.read(apiProvider).postEmpty('favorites/${Uri.encodeComponent(merchantId)}', {'on': on});
    } on AppException {
      // La prochaine synchronisation remettra le vrai état.
    }
  }

  Future<void> readAllNotices() async {
    if (state.unread == 0) return;
    _writes++;
    state = state.copyWith(notices: [for (final n in state.notices!) n.asRead]);
    try {
      await ref.read(apiProvider).postEmpty('notices', {});
    } on AppException {
      // Resteront non lues au prochain chargement.
    }
  }

  Future<Order> placeOrder(Map<String, dynamic> body) async {
    final order = await ref.read(apiProvider).post('orders', body, Order.fromJson);
    if (ref.mounted) {
      _put(order);
      unawaited(sync(ref.container));
    }
    return order;
  }

  Future<void> cancelOrder(String id) async {
    final order = await ref.read(apiProvider).post('orders/${Uri.encodeComponent(id)}/cancel', {}, Order.fromJson);
    if (ref.mounted) {
      _put(order);
      unawaited(sync(ref.container));
    }
  }

  void _put(Order order) {
    _writes++;
    state = state.copyWith(orders: [order, for (final o in state.orders ?? const <Order>[]) if (o.id != order.id) o]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  /// Recharge tout ce que le client voit (retour au premier plan, tirer pour rafraîchir).
  static Future<AppException?> sync(ProviderContainer c) async {
    if (c.read(authProvider) is! SignedIn) return null;
    AppException? error;
    await Future.wait([
      c.read(walletProvider.notifier).refresh().onError<AppException>((e, _) => error = e),
      c.read(memberProvider.notifier).refresh().then((e) => error ??= e),
      c.read(authProvider.notifier).refreshAccount(),
    ]);
    return error;
  }
}
