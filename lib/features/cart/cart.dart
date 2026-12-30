import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format.dart';
import '../catalog/catalog.dart';
import '../catalog/catalog_controller.dart';

const maxQty = 20;

/// Une commande = une boutique.
class Cart {
  const Cart({this.merchantId, this.items = const {}});

  final String? merchantId;
  final Map<String, int> items;
}

final cartProvider = NotifierProvider.autoDispose<CartController, Cart>(CartController.new);

class CartController extends Notifier<Cart> {
  @override
  Cart build() => const Cart();

  /// false : le panier contient déjà les articles d'une autre boutique.
  bool add(Product product, [int qty = 1]) {
    if (state.items.isNotEmpty && state.merchantId != product.merchantId) return false;
    final total = (state.items[product.id] ?? 0) + qty;
    state = Cart(merchantId: product.merchantId, items: {...state.items, product.id: total.clamp(1, maxQty)});
    return true;
  }

  void setQty(String productId, int qty) {
    final items = {...state.items};
    qty <= 0 ? items.remove(productId) : items[productId] = qty.clamp(1, maxQty);
    state = Cart(merchantId: items.isEmpty ? null : state.merchantId, items: items);
  }

  void clear() => state = const Cart();
}

class CartSummary {
  const CartSummary({this.merchant, this.lines = const []});

  final Merchant? merchant;
  final List<(Product, int)> lines;

  int get count => lines.fold(0, (n, l) => n + l.$2);
  int get subtotal => lines.fold(0, (n, l) => n + l.$1.price * l.$2);
  int get cashback => cashbackOf(subtotal, merchant?.rate ?? 0);
}

final cartSummaryProvider = Provider.autoDispose<CartSummary>((ref) {
  final cart = ref.watch(cartProvider);
  final catalog = ref.watch(shownCatalogProvider);
  return CartSummary(
    merchant: catalog.byId(cart.merchantId),
    lines: [
      for (final MapEntry(:key, :value) in cart.items.entries)
        if (catalog.product(key) case final product?) (product, value),
    ],
  );
});
