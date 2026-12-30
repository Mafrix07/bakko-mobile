import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'core/ui/widgets.dart';
import 'features/cart/cart_screen.dart';
import 'features/catalog/merchant_screen.dart';
import 'features/orders/orders_screen.dart';
import 'features/payout/payout_screen.dart';
import 'features/referral/referral_screen.dart';
import 'features/scan/scan_screen.dart';

enum ShellTab { home, explore, wallet, profile }

/// Ce que l'onglet Explorer doit montrer en s'ouvrant.
class ExploreFilter {
  const ExploreFilter({this.category, this.orderable = false, this.favorites = false, this.focus = false});

  final String? category;
  final bool orderable;
  final bool favorites;

  /// Ouvre le clavier sur la recherche.
  final bool focus;

  ExploreFilter copyWith({String? Function()? category, bool? orderable, bool? favorites}) => ExploreFilter(
        category: category == null ? this.category : category(),
        orderable: orderable ?? this.orderable,
        favorites: favorites ?? this.favorites,
      );
}

typedef ShellState = ({ShellTab tab, ExploreFilter filter});

final shellProvider = NotifierProvider.autoDispose<ShellController, ShellState>(ShellController.new);

class ShellController extends Notifier<ShellState> {
  @override
  ShellState build() => (tab: ShellTab.home, filter: const ExploreFilter());

  void select(ShellTab tab, [ExploreFilter filter = const ExploreFilter()]) => state = (tab: tab, filter: filter);
  void filter(ExploreFilter filter) => state = (tab: state.tab, filter: filter);
}

Future<void> open(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

/// Revient à un onglet principal, en fermant les écrans ouverts par-dessus.
void goTab(BuildContext context, ShellTab tab, [ExploreFilter filter = const ExploreFilter()]) {
  ProviderScope.containerOf(context, listen: false).read(shellProvider.notifier).select(tab, filter);
  Navigator.of(context).popUntil((r) => r.isFirst);
}

void openShop(BuildContext context, String id) => open(context, MerchantScreen(id: id));
void openScanner(BuildContext context) => open(context, const ScanScreen());
void openCart(BuildContext context) => open(context, const CartScreen());

/// Lien interne d'une notification (chemins de la PWA). Un chemin inconnu ne fait rien.
void openLink(BuildContext context, String link) {
  final parts = Uri.tryParse(link)?.pathSegments ?? const [];
  switch (parts) {
    case ['gains', 'utiliser']:
      open(context, const PayoutScreen());
    case ['gains']:
      goTab(context, ShellTab.wallet);
    case ['explorer']:
      goTab(context, ShellTab.explore);
    case ['profil']:
      goTab(context, ShellTab.profile);
    case ['commandes']:
      open(context, const OrdersScreen());
    case ['commandes', final id]:
      open(context, OrderScreen(id: id));
    case ['boutique', final id]:
      openShop(context, id);
    case ['parrainage']:
      open(context, const ReferralScreen());
    case ['scanner']:
      openScanner(context);
    case []:
      goTab(context, ShellTab.home);
  }
}

/// Ouvre une adresse, un appel ou WhatsApp hors de l'app.
Future<void> openExternal(BuildContext context, String url) async {
  Haptic.select();
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    // Aucune application pour ce lien.
  }
  if (!ok && context.mounted) showMessage(context, 'Impossible d\'ouvrir ce lien sur ce téléphone.');
}

String whatsApp(String text) => 'https://wa.me/?text=${Uri.encodeComponent(text)}';
