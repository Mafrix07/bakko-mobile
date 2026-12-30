import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../catalog/catalog.dart';

// Mêmes valeurs que bakko-api (apps/payouts/services/strategies.py), qui reste juge.
enum PayoutKind {
  internet('Internet', LucideIcons.wifi, redeemMin, [200, 500, 1000, 2000]),
  call('Appel', LucideIcons.phone, redeemMin, [200, 500, 1000]),
  withdraw('Retrait', LucideIcons.send, withdrawMin, []);

  const PayoutKind(this.label, this.icon, this.min, this.bundles);
  final String label;
  final IconData icon;
  final int min;
  final List<int> bundles;

  bool get isWithdraw => this == withdraw;
}

const payoutOperators = {'yas': ('Yas', Color(0xFFFFD100)), 'moov': ('Moov Africa', Color(0xFF0066B3))};
const payoutWallets = {'mixx_by_yas': ('Mixx by Yas', 'mixx'), 'flooz': ('Flooz', 'flooz')};
