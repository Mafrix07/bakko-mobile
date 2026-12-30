import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ui/widgets.dart';
import '../../navigation.dart';
import '../auth/account.dart';
import '../catalog/catalog_controller.dart';
import '../catalog/widgets/merchant_cards.dart';
import '../catalog/widgets/product_cards.dart';
import 'widgets/category_strip.dart';
import 'widgets/home_header.dart';
import 'widgets/merchant_shelf.dart';
import 'widgets/promo_carousel.dart';
import 'widgets/search_shortcut.dart';
import 'widgets/suggest_card.dart';
import 'widgets/wallet_strip.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({required this.account, required this.padding, super.key});

  final Account account;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(shownCatalogProvider);
    final distance = ref.watch(distanceProvider);
    final nearby = [...catalog.merchants]..sort((a, b) => distance(a).compareTo(distance(b)));
    final generous = [...catalog.merchants]..sort((a, b) => b.rate!.compareTo(a.rate!));
    final ordering = catalog.merchants.where((m) => m.orderable).toList();
    final popular = catalog.products.where((p) => p.popular).take(5).toList();
    const side = EdgeInsets.symmetric(horizontal: 16);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding.copyWith(top: padding.top + 16),
      children: [
        Padding(padding: side, child: HomeHeader(account)),
        const SizedBox(height: 16),
        const Padding(padding: side, child: WalletStrip()),
        const SizedBox(height: 16),
        const Padding(padding: side, child: SearchShortcut()),
        if (catalog.categories.isNotEmpty) CategoryStrip(catalog.categories),
        PromoCarousel(catalog),
        if (nearby.isNotEmpty) ...[
          const SizedBox(height: 28),
          SectionTitle('Près de toi', onAll: () => goTab(context, ShellTab.explore)),
          MerchantShelf(nearby.take(6).toList()),
        ],
        if (popular.isNotEmpty) ...[
          const SizedBox(height: 24),
          const SectionTitle('Populaires à Lomé'),
          Padding(padding: side, child: ProductList(popular, showMerchant: true)),
        ],
        if (ordering.isNotEmpty) ...[
          const SizedBox(height: 32),
          SectionTitle('Commande, on te prépare tout', onAll: () => goTab(context, ShellTab.explore, const ExploreFilter(orderable: true))),
          MerchantShelf(ordering),
        ],
        if (generous.isNotEmpty) ...[
          const SizedBox(height: 24),
          const SectionTitle('Les plus généreux'),
          for (final m in generous.take(4)) Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), child: MerchantRow(m)),
        ],
        const SizedBox(height: 22),
        const Padding(padding: side, child: SuggestCard()),
      ],
    );
  }
}
