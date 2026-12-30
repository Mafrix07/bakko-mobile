import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../navigation.dart';
import '../catalog/catalog.dart';
import '../catalog/catalog_controller.dart';
import '../catalog/widgets/merchant_cards.dart';
import '../catalog/widgets/product_cards.dart';
import '../member/member_controller.dart';
import 'explore_sort.dart';
import 'widgets/explore_filters.dart';
import 'widgets/search_field.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({required this.padding, super.key});
  final EdgeInsets padding;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _query = TextEditingController();
  ExploreSort _sort = ExploreSort.near;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(shellProvider.select((s) => s.filter));
    final catalog = ref.watch(shownCatalogProvider);
    final distance = ref.watch(distanceProvider);
    final favorites = ref.watch(memberProvider.select((m) => m.favorites));
    final q = searchable(_query.text.trim());
    final shops = [
      for (final m in catalog.merchants)
        if ((filter.category == null || m.category.id == filter.category) &&
            (!filter.orderable || m.orderable) &&
            (!filter.favorites || favorites.contains(m.id)) &&
            (q.isEmpty ||
                searchable('${m.name} ${m.category.label} ${m.quarter} ${m.tagline}').contains(q) ||
                catalog.productsOf(m).any((p) => searchable(p.name).contains(q))))
          m,
    ]..sort((a, b) => switch (_sort) {
          ExploreSort.near => distance(a).compareTo(distance(b)),
          ExploreSort.cashback => b.rate!.compareTo(a.rate!),
          ExploreSort.rating => b.rating.compareTo(a.rating),
        });
    final ids = {for (final m in shops) m.id};
    final products = q.isEmpty
        ? const <Product>[]
        : catalog.products.where((p) => ids.contains(p.merchantId) && searchable(p.name).contains(q)).take(6).toList();
    final category = catalog.categories.where((c) => c.id == filter.category).firstOrNull;
    return Column(
      children: [
        SizedBox(height: widget.padding.top + 16),
        const TabTitle('Explorer'),
        SearchField(_query, autofocus: filter.focus, onChanged: () => setState(() {})),
        ExploreFilters(filter: filter, categories: catalog.categories, sort: _sort, onSort: (s) => setState(() => _sort = s)),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(16, 4, 16, widget.padding.bottom),
            children: [
              if (products.isNotEmpty) ...[
                Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text('Produits', style: ts(17, w: 700))),
                ProductList(products, showMerchant: true),
                const SizedBox(height: 12),
              ],
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 12),
                child: Text(
                  '${shops.length} ${shops.length > 1 ? 'boutiques' : 'boutique'}${category == null ? '' : ' · ${category.label}'}',
                  style: ts(13, w: 600, c: BakkoColors.muted),
                ),
              ),
              for (final m in shops) Padding(key: ValueKey(m.id), padding: const EdgeInsets.only(bottom: 10), child: MerchantRow(m)),
              if (shops.isEmpty) NoShop(favorites: filter.favorites),
            ],
          ),
        ),
      ],
    );
  }
}

class NoShop extends StatelessWidget {
  const NoShop({required this.favorites, super.key});
  final bool favorites;

  @override
  Widget build(BuildContext context) => favorites
      ? const EmptyState(icon: LucideIcons.heartHandshake, title: 'Pas encore de favoris', text: 'Touche le cœur sur une boutique pour la retrouver ici.')
      : const EmptyState(
          icon: LucideIcons.searchX,
          title: 'Rien trouvé',
          text: 'Essaie un autre mot ou une autre catégorie. De nouveaux commerçants arrivent chaque semaine.',
        );
}
