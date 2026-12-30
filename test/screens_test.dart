import 'dart:convert';

import 'package:bakko_mobile/app.dart';
import 'package:bakko_mobile/core/providers.dart';
import 'package:bakko_mobile/features/catalog/widgets/merchant_cards.dart';
import 'package:bakko_mobile/features/catalog/widgets/product_cards.dart';
import 'package:bakko_mobile/features/orders/widgets/order_card.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'fakes.dart';

const _shop = {
  'id': 'tonton', 'name': 'Chez Tonton Shawarma et Grillades', 'code': '2048', 'category_id': 'resto', 'quarter': 'Tokoin',
  'rate': 5, 'boost_rate': 10, 'boost_label': 'Ce week-end', 'rating': 4.8, 'reviews': 120, 'lat': 6.15, 'lng': 1.22,
  'tagline': 'Le vrai shawarma', 'address': 'Rue 12', 'hours': '10h – 23h', 'closes_at': '23h', 'phone': '90000001',
  'orderable': true, 'delivery_fee': 500, 'delivery_eta': '30 min', 'pickup_eta': '15 min', 'is_new': true, //
};
const _product = {'id': 'tonton-xl', 'merchant_id': 'tonton', 'name': 'Shawarma XL', 'price': 2500, 'icon': 'Sandwich', 'popular': true, 'description': 'Poulet, frites, sauce maison'};
const _order = {
  'id': 'o1', 'number': 12, 'merchant_id': 'tonton', 'delivery_fee': 500, 'total': 3000, 'cashback': 250, 'mode': 'delivery',
  'payment': 'mixx', 'address': 'Tokoin, rue des Palmiers', 'status': 'sent', 'created_at': '2026-12-28T10:00:00Z',
  'lines': [{'productId': 'tonton-xl', 'name': 'Shawarma XL', 'icon': 'Sandwich', 'price': 2500, 'qty': 1}], //
};

/// Pas de disque pendant les tests : ni attente, ni fichier écrit sur l'ordinateur.
class _NoDisk extends PathProviderPlatform {
  @override
  Future<String?> getApplicationSupportPath() async => null;
}

void main() {
  setUpAll(() async {
    PathProviderPlatform.instance = _NoDisk();
    // La vraie police : les largeurs, donc les débordements, sont celles du téléphone.
    for (final (family, weights) in const [('PlusJakartaSans', [400, 500, 600, 700]), ('Outfit', [700])]) {
      final font = FontLoader(family);
      for (final w in weights) {
        font.addFont(rootBundle.load('assets/fonts/$family-$w.ttf'));
      }
      await font.load();
    }
  });

  const me = {
    'phone': '22890000002',
    'profile': {'first_name': 'Afi', 'neighborhood': 'Tokoin', 'member_no': 7, 'referral_code': 'AFI-7K2P', 'founder': true},
    'referrals': {'invited': 2, 'active': 1},
    'merchant_id': null,
  };
  late MemoryStore store;
  late FakeServer server;
  late List<Object?> secureFlags;
  late bool hasProfile;

  setUp(() {
    store = MemoryStore();
    secureFlags = [];
    hasProfile = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('win.bakko.app/screen'), (call) async => secureFlags.add(call.arguments));
    server = FakeServer((r) async => switch (r.path) {
          'auth/otp/request' => (202, ''),
          'auth/otp/verify' => (200, {'access': jwt(iat: DateTime.now()), 'refresh': 'r1', 'has_profile': hasProfile}),
          'me' => (200, hasProfile ? me : {...me, 'profile': null}),
          'me/profile' => () {
              hasProfile = true;
              return (200, me['profile']);
            }(),
          'wallet' => (200, {'balance': 12500, 'entries': [ledgerJson(status: 'validated')]}),
          'catalog' => (200, {
              'categories': [{'id': 'resto', 'label': 'Restaurants', 'icon': 'Sandwich', 'tint': '#FFF0E3', 'accent': '#C2410C'}],
              'merchants': [_shop],
              'products': [_product],
              'neighborhoods': [{'name': 'Tokoin', 'lat': 6.153, 'lng': 1.222}],
            }),
          'orders' => r.method == 'POST' ? (201, _order) : (200, [_order]),
          'notices' => r.method == 'POST'
              ? (204, '')
              : (200, [{'id': 'n1', 'kind': 'order', 'title': 'Commande envoyée', 'body': 'Chez Tonton', 'created_at': '2026-12-28T10:00:00Z', 'read': false, 'link': '/commandes/o1'}]),
          'favorites' => (200, ['tonton']),
          'auth/logout' => (204, ''),
          _ => (404, {'detail': 'Not found.'}),
        });
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(720, 1280); // petit écran 360 × 640
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    tester.platformDispatcher.textScaleFactorTestValue = 1.15; // réglage du TECNO de test
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final (api, session) = buildApi(server, store);
    await tester.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [
        secureStoreProvider.overrideWithValue(store),
        sessionProvider.overrideWithValue(session),
        apiProvider.overrideWithValue(api),
      ],
      child: const BakkoApp(),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) => tap(tester, find.text(text).last);

  Future<void> login(WidgetTester tester, [String phone = '90000002']) async {
    await tapText(tester, 'J\'ai déjà un compte');
    await tester.enterText(find.byType(EditableText), phone);
    await tester.pumpAndSettle();
    await tapText(tester, 'Recevoir mon code');
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pumpAndSettle();
  }

  testWidgets('connexion, solde, FLAG_SECURE, déconnexion et purge', (tester) async {
    await launch(tester);
    await tapText(tester, 'J\'ai déjà un compte');
    await tester.enterText(find.byType(EditableText), '90 00 00 02');
    await tester.pumpAndSettle();
    await tapText(tester, 'Recevoir mon code');
    expect(secureFlags, [true], reason: 'écran OTP protégé');
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pumpAndSettle();
    expect(find.text('12\u00a0500\u00a0F'), findsOneWidget);
    expect(secureFlags, [true, false]);
    expect((server.to('auth/otp/request').single.data as Map)['phone'], '90000002');

    await tapText(tester, 'Gains');
    await tapText(tester, 'Retirer');
    expect(secureFlags.last, true, reason: 'écran de retrait protégé');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(secureFlags.last, false);

    await tapText(tester, 'Profil');
    await tester.scrollUntilVisible(find.text('Se déconnecter'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Ouvrir l\'espace commerçant'), findsNothing);
    await tapText(tester, 'Se déconnecter');
    await tapText(tester, 'Oui, me déconnecter');
    expect(find.text('Créer mon compte gratuit'), findsOneWidget);
    expect(store.data, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('inscription complète, avec code de parrainage', (tester) async {
    hasProfile = false;
    await launch(tester);
    await tapText(tester, 'Créer mon compte gratuit');
    await tester.enterText(find.byType(EditableText), 'Afi');
    await tester.pumpAndSettle();
    await tapText(tester, 'J\'ai un code de parrainage');
    await tester.enterText(find.byType(EditableText).last, 'KOFI-1234');
    await tapText(tester, 'Continuer');
    await tester.enterText(find.byType(EditableText), '90000002');
    await tester.pumpAndSettle();
    await tapText(tester, 'Continuer');
    await tapText(tester, 'Tokoin');
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pumpAndSettle();
    expect(find.text('Bienvenue, Afi !'), findsOneWidget);
    expect(server.to('me/profile').single.data, {'first_name': 'Afi', 'neighborhood': 'Tokoin', 'referral': 'KOFI-1234'});
    await tester.pump(const Duration(seconds: 1));
    await tapText(tester, 'Découvrir les boutiques');
    expect(find.text('Ton cashback'), findsOneWidget);
  });

  testWidgets('code SMS refusé : champ vidé, message affiché', (tester) async {
    await launch(tester);
    final normal = server.handler;
    server.handler = (r) async => r.path == 'auth/otp/verify' ? (400, {'code': 'otp_invalid', 'detail': 'x'}) : await normal(r);
    await login(tester);
    expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, isEmpty);
    expect(find.text('Entre le code reçu'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('retrait : après une coupure en plein envoi, la demande n\'est jamais rejouée', (tester) async {
    await launch(tester);
    await login(tester);
    final normal = server.handler;
    server.handler = (r) async =>
        r.path == 'payouts' ? throw DioException.receiveTimeout(timeout: Duration.zero, requestOptions: r) : await normal(r);
    await tapText(tester, 'Gains');
    await tapText(tester, 'Retirer');
    await tapText(tester, '10\u00a0000\u00a0F');
    await tapText(tester, 'Retirer 10\u00a0000\u00a0F');
    await tapText(tester, 'Confirmer');
    expect(find.text('Connexion coupée'), findsOneWidget);
    await tapText(tester, 'Voir mes gains');
    expect(server.to('payouts'), hasLength(1));
    expect((server.to('payouts').single.data as Map)['amount'], 10000);
    expect(find.text('Solde disponible'), findsOneWidget);
  });

  // Tout débordement de mise en page fait échouer le test.
  testWidgets('tour des écrans et commande sur un petit téléphone', (tester) async {
    await launch(tester);
    await login(tester);
    await tester.scrollUntilVisible(find.text('Près de toi'), 200, scrollable: find.byType(Scrollable).first);
    await tapText(tester, 'Explorer');
    expect(find.byType(MerchantRow), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'shawarma');
    await tester.pumpAndSettle();
    expect(find.text('Produits'), findsOneWidget);
    await tap(tester, find.byType(MerchantRow));
    expect(find.text('10 % de ton argent revient'), findsOneWidget);
    await tap(tester, find.byType(AddButton));
    await tapText(tester, 'Voir le panier');
    expect(find.text('Commander · 3\u00a0000\u00a0F'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'Tokoin, rue des Palmiers');
    await tester.pumpAndSettle();
    await tapText(tester, 'Commander · 3\u00a0000\u00a0F');
    final body = server.requests.firstWhere((r) => r.path == 'orders' && r.method == 'POST').data as Map;
    expect((body['merchant_id'], jsonEncode(body['items']), body['mode'], body['delivery_lat']), ('tonton', '{"tonton-xl":1}', 'delivery', null));
    expect(find.text('Commande n°12'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tapText(tester, 'Gains');
    expect(find.text('Historique'), findsOneWidget);
    await tapText(tester, 'Mes commandes');
    expect(find.byType(OrderCard), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tapText(tester, 'Profil');
    for (final (entry, title) in [('Inviter mes amis', 'Ton code'), ('Notifications', 'Commande envoyée'), ('Comment ça marche ?', 'Compris'), ('Mon quartier', 'Tokoin')]) {
      await tester.scrollUntilVisible(find.text(entry), 200, scrollable: find.byType(Scrollable).first);
      await tapText(tester, entry);
      expect(find.text(title), findsWidgets, reason: entry);
      await tester.pump(const Duration(seconds: 2));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    expect(server.requests.where((r) => r.path == 'notices' && r.method == 'POST'), hasLength(1));
  });

  testWidgets('commande coupée en plein envoi : pas de renvoi à l\'aveugle', (tester) async {
    await launch(tester);
    await login(tester);
    final normal = server.handler;
    server.handler = (r) async => r.path == 'orders' && r.method == 'POST'
        ? throw DioException.receiveTimeout(timeout: Duration.zero, requestOptions: r)
        : await normal(r);
    await tapText(tester, 'Explorer');
    await tap(tester, find.byType(MerchantRow));
    await tap(tester, find.byType(AddButton));
    await tapText(tester, 'Voir le panier');
    await tapText(tester, 'À emporter');
    await tapText(tester, 'Commander · 2\u00a0500\u00a0F');
    expect(find.text('Connexion coupée'), findsOneWidget);
    await tapText(tester, 'Voir mes commandes');
    expect(find.byType(OrderCard), findsOneWidget);
    expect(server.requests.where((r) => r.path == 'orders' && r.method == 'POST'), hasLength(1));
  });

  /// Sans caméra (aucune dans les tests) : le code du chevalet mène au montant.
  Future<void> scanByCode(WidgetTester tester) async {
    await tapText(tester, 'Scanner');
    await tapText(tester, 'Taper le code à 4 chiffres');
    for (final digit in '2048'.split('')) {
      await tapText(tester, digit);
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Combien as-tu payé ?'), findsOneWidget);
    await tapText(tester, '2\u00a0500\u00a0F');
    await tapText(tester, 'Envoyer au vendeur · 2\u00a0500\u00a0F');
  }

  testWidgets('scan : montant, attente du vendeur, puis validé', (tester) async {
    await launch(tester);
    await login(tester);
    final normal = server.handler;
    var status = 'pending';
    server.handler = (r) async => switch (r.path) {
          'scans' => (201, {...ledgerJson(status: 'pending'), 'id': 'neuf'}),
          'wallet' => (200, {'balance': 12500, 'entries': [{...ledgerJson(status: status), 'id': 'neuf'}]}),
          _ => await normal(r),
        };
    await scanByCode(tester);
    expect(server.to('scans'), hasLength(1));
    expect((server.to('scans').single.data as Map)['amount'], 2500);
    expect(find.text('Montre ton écran au vendeur'), findsOneWidget);
    status = 'validated';
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('Achat validé'), findsWidgets);
  });

  testWidgets('scan sans réseau : gardé dans le téléphone', (tester) async {
    await launch(tester);
    await login(tester);
    final normal = server.handler;
    server.handler = (r) async => r.path == 'scans' ? throw DioException.connectionError(requestOptions: r, reason: 'coupé') : await normal(r);
    await scanByCode(tester);
    expect(find.text('Ton achat est gardé'), findsOneWidget);
    await tapText(tester, 'Voir mes scans en attente');
    expect(find.text('Solde disponible'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
