import 'package:bakko_mobile/app.dart';
import 'package:bakko_mobile/core/providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  const me = {
    'phone': '22890000002',
    'profile': {'first_name': 'Afi', 'neighborhood': 'Tokoin'},
    'merchant_id': null,
  };
  late MemoryStore store;
  late FakeServer server;
  late List<Object?> secureFlags;

  setUp(() {
    store = MemoryStore();
    secureFlags = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('win.bakko.app/screen'), (call) async => secureFlags.add(call.arguments));
    server = FakeServer((r) async => switch (r.path) {
          'auth/otp/request' => (202, ''),
          'auth/otp/verify' => (200, {'access': jwt(iat: DateTime.now()), 'refresh': 'r1', 'has_profile': true}),
          'me' => (200, me),
          'wallet' => (200, {'balance': 12500, 'entries': [ledgerJson(status: 'validated')]}),
          'catalog' => (200, {'merchants': <Object>[], 'neighborhoods': <Object>[]}),
          'auth/logout' => (204, ''),
          _ => (404, {'detail': 'Not found.'}),
        });
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(720, 1280); // petit écran 360 × 640
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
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

  testWidgets('connexion, solde, FLAG_SECURE, déconnexion et purge', (tester) async {
    await launch(tester);
    await tester.enterText(find.byType(EditableText), '90 00 00 02');
    await tester.tap(find.text('Recevoir mon code'));
    await tester.pumpAndSettle();
    expect(secureFlags, [true], reason: 'écran OTP protégé');
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pumpAndSettle();
    expect(find.text('12\u00a0500\u00a0F'), findsOneWidget);
    expect(secureFlags, [true, false]);

    await tester.tap(find.text('Retrait'));
    await tester.pumpAndSettle();
    expect(secureFlags.last, true, reason: 'écran de retrait protégé');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(secureFlags.last, false);

    await tester.tap(find.text('Compte'));
    await tester.pumpAndSettle();
    expect(find.text('Boutique'), findsNothing);
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se déconnecter').last);
    await tester.pumpAndSettle();
    expect(find.text('Recevoir mon code'), findsOneWidget);
    expect(store.data, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('retrait : après une coupure en plein envoi, la demande n\'est jamais rejouée', (tester) async {
    await launch(tester);
    await tester.enterText(find.byType(EditableText), '90000002');
    await tester.tap(find.text('Recevoir mon code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pumpAndSettle();
    final normal = server.handler;
    server.handler = (r) async =>
        r.path == 'payouts' ? throw DioException.receiveTimeout(timeout: Duration.zero, requestOptions: r) : await normal(r);
    await tester.tap(find.text('Retrait'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, '10000');
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();
    expect(find.text('Connexion coupée'), findsOneWidget);
    await tester.tap(find.text('Voir mes gains'));
    await tester.pumpAndSettle();
    expect(server.to('payouts'), hasLength(1));
    expect(find.text('Disponible'), findsOneWidget);
  });
}
