import 'dart:convert';
import 'dart:typed_data';

import 'package:bakko_mobile/core/network/api_client.dart';
import 'package:bakko_mobile/core/network/session_manager.dart';
import 'package:bakko_mobile/core/storage/secure_store.dart';
import 'package:dio/dio.dart';

class MemoryStore implements SecureStore {
  final data = <String, String>{};
  bool failWrites = false;

  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw StateError('disque plein');
    data[key] = value;
  }

  @override
  Future<void> delete(String key) async => data.remove(key);
  @override
  Future<void> wipe() async => data.clear();
}

typedef Reply = (int status, Object? body);

/// Faux serveur : [handler] répond, ou lève pour simuler une coupure.
class FakeServer implements HttpClientAdapter {
  FakeServer(this.handler);

  Future<Reply> Function(RequestOptions request) handler;
  final requests = <RequestOptions>[];

  Iterable<RequestOptions> to(String path) => requests.where((r) => r.path == path);

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? body, Future<void>? cancel) async {
    requests.add(options);
    final (status, data) = await handler(options);
    return ResponseBody.fromString(
      data is String ? data : jsonEncode(data),
      status,
      headers: {Headers.contentTypeHeader: [data is String ? 'text/html' : 'application/json']},
    );
  }

  @override
  void close({bool force = false}) {}
}

Never offline(RequestOptions o) => throw DioException.connectionError(requestOptions: o, reason: 'hors ligne');

/// JWT non signé. [n] le rend unique.
String jwt({String sub = 'u1', required DateTime iat, Duration life = const Duration(minutes: 10), int n = 0}) {
  String part(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  final seconds = iat.millisecondsSinceEpoch ~/ 1000;
  return '${part({'alg': 'HS256'})}.${part({'sub': sub, 'iat': seconds, 'exp': seconds + life.inSeconds, 'n': n})}.sig';
}

(ApiClient, SessionManager) buildApi(FakeServer server, SecureStore store, {DateTime Function()? now}) {
  Dio dio() => buildDio('https://test.local/api/v1/')..httpClientAdapter = server;
  final session = SessionManager(store: store, dio: dio(), now: now ?? DateTime.now);
  return (ApiClient(dio(), session), session);
}

Map<String, Object?> ledgerJson({String status = 'pending'}) => {
      'id': 'e1', 'amount': 1000, 'value': 100, 'status': status, 'label': 'Tonton', 'detail': null,
      'created_at': '2026-12-25T10:00:00Z',
    };
