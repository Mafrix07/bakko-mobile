import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ui/theme.dart';
import '../core/ui/widgets.dart';
import '../features/account/account_screen.dart';
import '../features/auth/account.dart';
import '../features/cart/cart.dart';
import '../features/cart/widgets/cart_bar.dart';
import '../features/explore/explore_screen.dart';
import '../features/home/home_screen.dart';
import '../features/member/pull_to_refresh.dart';
import '../features/wallet/wallet_screen.dart';
import '../navigation.dart';
import 'session_sync.dart';
import 'tab_bar.dart';

/// L'espace client : quatre onglets, le bouton Scanner au milieu, le panier flottant.
class HomeShell extends ConsumerWidget {
  const HomeShell({required this.account, super.key});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:tab, :filter) = ref.watch(shellProvider);
    final shopping = tab == ShellTab.home || tab == ShellTab.explore;
    final cart = shopping && ref.watch(cartSummaryProvider.select((c) => c.count > 0));
    final safe = MediaQuery.paddingOf(context);
    final padding = EdgeInsets.only(top: safe.top, bottom: safe.bottom + BakkoTabBar.height + (cart ? 108 : 32));
    return SessionSync(
      child: PopScope(
        canPop: tab == ShellTab.home,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) ref.read(shellProvider.notifier).select(ShellTab.home);
        },
        child: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: RefreshIndicator(
                  color: BakkoColors.greenInk,
                  backgroundColor: Colors.white,
                  edgeOffset: safe.top,
                  onRefresh: () => pullToRefresh(context),
                  child: FadeUp(
                    key: ValueKey(tab),
                    child: switch (tab) {
                      ShellTab.home => HomeScreen(account: account, padding: padding),
                      ShellTab.explore => ExploreScreen(padding: padding),
                      ShellTab.wallet => WalletScreen(padding: padding),
                      ShellTab.profile => AccountScreen(account: account, padding: padding),
                    },
                  ),
                ),
              ),
              if (cart) Positioned(left: 0, right: 0, bottom: safe.bottom + BakkoTabBar.height + 24, child: const CartBar()),
              Positioned(left: 0, right: 0, bottom: 0, child: BakkoTabBar(current: tab)),
            ],
          ),
        ),
      ),
    );
  }
}
