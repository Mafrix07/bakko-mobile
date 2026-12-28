import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/env.dart';
import 'network/api_client.dart';
import 'network/session_manager.dart';
import 'storage/secure_store.dart';

final secureStoreProvider = Provider<SecureStore>((_) => const DeviceSecureStore());

/// Client sans jeton : renouvellement et révocation des JWT.
final _bareDioProvider = Provider<Dio>((_) => buildDio(Env.apiBase, pins: Env.certPins));

final sessionProvider = Provider<SessionManager>(
  (ref) => SessionManager(store: ref.watch(secureStoreProvider), dio: ref.watch(_bareDioProvider)),
);

final apiProvider = Provider<ApiClient>((ref) {
  // Même adaptateur, donc mêmes connexions : pas de seconde négociation TLS en 3G.
  final dio = buildDio(Env.apiBase)..httpClientAdapter = ref.watch(_bareDioProvider).httpClientAdapter;
  return ApiClient(dio, ref.watch(sessionProvider));
});
