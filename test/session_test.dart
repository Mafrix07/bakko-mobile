import 'dart:async';

import 'package:bakko_mobile/core/network/app_exception.dart';
import 'package:bakko_mobile/core/storage/secure_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  final start = DateTime.utc(2026, 12, 25, 10);
  late MemoryStore store;
  late DateTime now;

  setUp(() {
    store = MemoryStore();
    now = start;
  });

  Matcher throwsCode(String code) => throwsA(isA<AppException>().having((e) => e.code, 'code', code));

  test('jeton expiré : un seul refresh pour des appels parallèles, nouveau couple gardé', () async {
    final server = FakeServer((r) async => r.path == 'auth/refresh'
        ? (200, {'access': jwt(iat: now, n: 2), 'refresh': 'r2'})
        : (200, <String, Object?>{}));
    final (api, session) = buildApi(server, store, now: () => now);
    await session.open(access: jwt(iat: now, n: 1), refresh: 'r1');
    now = now.add(const Duration(minutes: 11));

    await Future.wait([for (var i = 0; i < 4; i++) api.get('wallet', (j) => j)]);

    expect(server.to('auth/refresh'), hasLength(1));
    expect(server.to('auth/refresh').single.data, {'refresh': 'r1'});
    expect(session.current!.refresh, 'r2');
    expect(store.data[StoreKeys.session], contains('r2'));
  });

  test('401 : renouvelle, rejoue une fois avec le nouveau jeton', () async {
    final fresh = jwt(iat: now, n: 2);
    final server = FakeServer((r) async => switch (r.path) {
          'auth/refresh' => (200, {'access': fresh, 'refresh': 'r2'}),
          _ => r.headers['Authorization'] == 'Bearer $fresh'
              ? (200, {'ok': true})
              : (401, {'error': 'not_authenticated'}),
        });
    final (api, session) = buildApi(server, store, now: () => now);
    await session.open(access: jwt(iat: now, n: 1), refresh: 'r1');
    expect(await api.get('me', (j) => j['ok']), true);
    expect(server.to('me'), hasLength(2));
  });

  test('refresh refusé : session effacée et signalée', () async {
    final server = FakeServer((r) async => (401, {'error': 'token_not_valid'}));
    final (api, session) = buildApi(server, store, now: () => now);
    var expired = 0;
    session.onExpired = () => expired++;
    await session.open(access: jwt(iat: now), refresh: 'r1');
    await expectLater(api.get('me', (j) => j), throwsCode('not_authenticated'));
    expect(expired, 1);
    expect(store.data, isEmpty);
  });

  for (final (name, reply) in [
    ('réseau', null),
    ('429', (429, {'error': 'rate_limited'})),
    ('502', (502, '<html>')),
  ]) {
    test('refresh impossible ($name) : session gardée', () async {
      final server = FakeServer((r) async => reply ?? offline(r));
      final (api, session) = buildApi(server, store, now: () => now);
      await session.open(access: jwt(iat: now), refresh: 'r1');
      now = now.add(const Duration(minutes: 11));
      await expectLater(api.get('me', (j) => j), throwsA(isA<AppException>().having((e) => e.isTransient, 'passager', true)));
      expect(session.current!.refresh, 'r1');
    });
  }

  test('404 d\'une route réservée : renouvelle si le jeton a vieilli, pas s\'il est récent', () async {
    var n = 1;
    final server = FakeServer((r) async => r.path == 'auth/refresh'
        ? (200, {'access': jwt(iat: now, n: ++n), 'refresh': 'r$n'})
        : (404, {'detail': 'Not found.'}));
    final (api, session) = buildApi(server, store, now: () => now);
    await session.open(access: jwt(iat: now, n: 1), refresh: 'r1');

    await expectLater(api.getList('p/scans', (j) => j, hidden: true), throwsCode('not_found'));
    expect(server.to('auth/refresh'), isEmpty);

    now = now.add(const Duration(minutes: 5));
    await expectLater(api.getList('p/scans', (j) => j, hidden: true), throwsCode('not_found'));
    expect(server.to('auth/refresh'), hasLength(1));
    expect(session.current, isNotNull, reason: 'une 404 ne déconnecte pas');

    await expectLater(api.get('ailleurs', (j) => j), throwsCode('not_found'));
    expect(server.to('ailleurs'), hasLength(1));
  });

  test('horloge du téléphone fausse de 3 h : pas de refresh inutile, heure serveur corrigée', () async {
    final server = FakeServer((r) async => (200, <String, Object?>{}));
    final wrong = now.add(const Duration(hours: 3));
    final (api, session) = buildApi(server, store, now: () => wrong);
    await session.open(access: jwt(iat: now), refresh: 'r1');
    await api.get('wallet', (j) => j);
    expect(server.to('auth/refresh'), isEmpty);
    expect(session.serverNow(), now);
  });

  test('déconnexion pendant un refresh : la session ne ressuscite pas', () async {
    final gate = Completer<Reply>();
    final server = FakeServer((r) => r.path == 'auth/refresh' ? gate.future : Future.value((204, '')));
    final (_, session) = buildApi(server, store, now: () => now);
    final access = jwt(iat: now);
    await session.open(access: access, refresh: 'r1');
    final refreshing = session.refresh(access);
    await session.close();
    gate.complete((200, {'access': jwt(iat: now, n: 2), 'refresh': 'r2'}));
    expect(await refreshing, isNull);
    expect(session.current, isNull);
    expect(store.data, isEmpty);
  });

  test('déconnexion : stockage vidé même hors ligne, refresh révoqué quand c\'est possible', () async {
    final server = FakeServer((r) async => (204, ''));
    final (_, session) = buildApi(server, store, now: () => now);
    store.data['bakko.account'] = '{}';
    await session.open(access: jwt(iat: now), refresh: 'r1');
    await session.close();
    expect(store.data, isEmpty);
    await pumpEventQueue();
    expect(server.to('auth/logout').single.data, {'refresh': 'r1'});
  });

  test('erreurs : portail HTML, corps inattendu, délai dépassé', () async {
    final server = FakeServer((r) async => (200, '<html>portail</html>'));
    final (api, _) = buildApi(server, store);
    await expectLater(api.get('catalog', (j) => j, anonymous: true), throwsCode('network_error'));
    server.handler = (r) async => (200, {'balance': 'douze'});
    await expectLater(api.get('catalog', (j) => j['balance'] as int, anonymous: true), throwsCode('server_error'));
    server.handler = (r) async => throw DioException.receiveTimeout(timeout: Duration.zero, requestOptions: r);
    await expectLater(api.get('catalog', (j) => j, anonymous: true), throwsA(isA<AppException>().having((e) => e.maybeSent, 'maybeSent', true)));
    server.handler = (r) async => offline(r);
    await expectLater(api.get('catalog', (j) => j, anonymous: true), throwsA(isA<AppException>().having((e) => e.maybeSent, 'maybeSent', false)));
    expect(server.requests.every((r) => !r.headers.containsKey('Authorization')), isTrue);
  });
}
