import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/env.dart';
import 'core/offline/outbox_controller.dart';
import 'features/account/account_screen.dart';
import 'features/auth/account.dart';
import 'features/catalog/catalog_controller.dart';
import 'features/merchant/merchant_scans_screen.dart';
import 'features/scan/scan_screen.dart';
import 'features/wallet/wallet_screen.dart';

enum _Tab { wallet, scan, shop, account }

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({required this.account, super.key});

  final Account account;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  _Tab? _selected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(outboxProvider.notifier).resume();
      ref.read(catalogProvider.notifier).refreshIfStale();
    });
  }

  @override
  Widget build(BuildContext context) {
    final account = widget.account;
    final tabs = [
      if (account.hasProfile) ...[_Tab.wallet, _Tab.scan],
      // Affichage seulement : le rôle est revérifié par le serveur à chaque appel.
      if (account.merchantId != null && Env.merchantPrefix.isNotEmpty) _Tab.shop,
      _Tab.account,
    ];
    final current = tabs.contains(_selected) ? _selected! : tabs.first;
    return Scaffold(
      // Un seul onglet monté à la fois : quitter « Boutique » arrête son rafraîchissement.
      body: SafeArea(
        bottom: false,
        child: switch (current) {
          _Tab.wallet || _Tab.scan => const WalletScreen(),
          _Tab.shop => const MerchantScansScreen(),
          _Tab.account => AccountScreen(account: account),
        },
      ),
      bottomNavigationBar: tabs.length < 2
          ? null
          : NavigationBar(
              selectedIndex: tabs.indexOf(current),
              onDestinationSelected: (i) {
                if (tabs[i] == _Tab.scan) {
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ScanScreen()));
                } else {
                  setState(() => _selected = tabs[i]);
                }
              },
              destinations: [for (final t in tabs) _destination(t)],
            ),
    );
  }

  static Widget _destination(_Tab tab) => switch (tab) {
        _Tab.wallet => const NavigationDestination(icon: Icon(Icons.savings_outlined), selectedIcon: Icon(Icons.savings), label: 'Gains'),
        _Tab.scan => const NavigationDestination(icon: Icon(Icons.qr_code_scanner), label: 'Scanner'),
        _Tab.shop => const NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Boutique'),
        _Tab.account => const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Compte'),
      };
}
