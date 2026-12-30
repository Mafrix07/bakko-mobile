import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../cart/widgets/cart_bar.dart';
import 'catalog.dart';
import 'catalog_controller.dart';
import 'widgets/merchant_details.dart';
import 'widgets/merchant_top_bar.dart';
import 'widgets/product_cards.dart';

class MerchantScreen extends ConsumerWidget {
  const MerchantScreen({required this.id, super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(shownCatalogProvider).byId(id)) {
        final shop? => _MerchantPage(shop),
        null => const DetailScaffold(
            header: PageHeader('Boutique'),
            children: [EmptyState(icon: LucideIcons.store, title: 'Boutique introuvable', text: 'Elle n\'est peut-être plus sur Bakko.')],
          ),
      };
}

class _MerchantPage extends ConsumerStatefulWidget {
  const _MerchantPage(this.shop);
  final Merchant shop;

  @override
  ConsumerState<_MerchantPage> createState() => _MerchantPageState();
}

class _MerchantPageState extends ConsumerState<_MerchantPage> {
  final _scroll = ScrollController();
  bool _order = true;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.shop;
    final ordering = m.orderable && _order;
    final items = ref.watch(shownCatalogProvider).productsOf(m).toList();
    final safe = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scroll,
            padding: EdgeInsets.only(bottom: 110 + safe.bottom),
            child: Stack(
              children: [
                Photo.merchant(m, width: double.infinity, height: 280, iconSize: 72),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 256),
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  decoration: const BoxDecoration(color: BakkoColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MerchantIdentity(m),
                      MerchantRateCard(m),
                      if (m.orderable)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Segmented<bool>(
                            options: const [(true, 'Commander', LucideIcons.shoppingBag), (false, 'Sur place', LucideIcons.store)],
                            value: ordering,
                            onChanged: (v) => setState(() => _order = v),
                          ),
                        ),
                      if (ordering) OrderInfo(m) else HowToEarn(m),
                      if (items.isNotEmpty) ...[MerchantHeading(MenuTitle.of(m.category)), ProductList(items)],
                      const MerchantHeading('Infos pratiques'),
                      PracticalInfo(m),
                    ],
                  ),
                ),
              ],
            ),
          ),
          MerchantTopBar(m, scroll: _scroll),
          Positioned(left: 0, right: 0, bottom: safe.bottom + 12, child: const CartBar()),
        ],
      ),
    );
  }
}
