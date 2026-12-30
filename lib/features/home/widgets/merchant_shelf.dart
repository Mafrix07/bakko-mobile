import 'package:flutter/material.dart';

import '../../catalog/catalog.dart';
import '../../catalog/widgets/merchant_cards.dart';

/// Rangée de boutiques qui défile de côté.
class MerchantShelf extends StatelessWidget {
  const MerchantShelf(this.shops, {super.key});
  final List<Merchant> shops;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 14, children: [for (final m in shops) MerchantCard(m, key: ValueKey(m.id))]),
      );
}
