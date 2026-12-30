import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'app_exception.dart';
import 'auth_interceptor.dart';
import 'certificate_pinning.dart';
import 'session_manager.dart';

typedef Json = Map<String, dynamic>;

/// Client HTTP nu : délais courts, JSON seulement, aucune redirection suivie (le jeton ne
/// peut donc pas partir vers un autre hôte).
Dio buildDio(String baseUrl, {List<String> pins = const []}) {
  final dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 8),
    sendTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 10),
    followRedirects: false,
    headers: {'Accept': 'application/json'},
    contentType: Headers.jsonContentType,
  ));
  applyCertificatePinning(dio, pins);
  if (!kReleaseMode) dio.interceptors.add(_DebugLog());
  return dio;
}

/// Seule porte vers bakko-api. Toute erreur ressort en [AppException].
class ApiClient {
  ApiClient(this._dio, SessionManager session) {
    // Placé avant le journal : le jeton n'est de toute façon jamais journalisé.
    _dio.interceptors.insert(0, AuthInterceptor(session, _dio));
  }

  final Dio _dio;

  Future<T> get<T>(String path, T Function(Json) parse, {bool anonymous = false, bool hidden = false, Json? query}) =>
      _call('GET', path, null, anonymous, hidden, (data) => parse(_asJson(data)), query: query);

  /// Liste de textes (identifiants des favoris).
  Future<List<String>> getStrings(String path) =>
      _call('GET', path, null, false, false, (data) => [for (final item in _asList(data)) item! as String]);

  Future<List<T>> getList<T>(String path, T Function(Json) parse, {bool hidden = false}) =>
      _call('GET', path, null, false, hidden, (data) => [for (final item in _asList(data)) parse(_asJson(item))]);

  Future<T> post<T>(String path, Json body, T Function(Json) parse, {bool anonymous = false, bool hidden = false}) =>
      _call('POST', path, body, anonymous, hidden, (data) => parse(_asJson(data)));

  /// Réponse sans corps attendue (202, 204).
  Future<void> postEmpty(String path, Json body, {bool anonymous = false}) =>
      _call('POST', path, body, anonymous, false, (_) {});

  Future<T> _call<T>(
    String method,
    String path,
    Object? body,
    bool anonymous,
    bool hidden,
    T Function(Object? data) read, {
    Json? query,
  }) async {
    try {
      final res = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          extra: {AuthInterceptor.anonymous: anonymous, AuthInterceptor.hidden: hidden},
        ),
      );
      return read(res.data);
    } on DioException catch (e) {
      throw toAppException(e);
    } on AppException {
      rethrow;
    } catch (_) {
      // Champ absent ou d'un autre type : l'API et l'app ne sont plus d'accord.
      throw const AppException(AppException.server, maybeSent: true);
    }
  }

  // Un 200 qui n'est pas du JSON (portail Wi-Fi, proxy) n'est PAS une réponse de l'API.
  static Json _asJson(Object? data) =>
      data is Json ? data : throw const AppException(AppException.network, maybeSent: true);

  static List<Object?> _asList(Object? data) =>
      data is List ? data : throw const AppException(AppException.network, maybeSent: true);
}

@visibleForTesting
AppException toAppException(DioException e) {
  final cause = e.error;
  if (cause is AppException) return cause;
  final res = e.response;
  if (res == null) {
    final neverSent = e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.badCertificate;
    return AppException(AppException.network, maybeSent: !neverSent);
  }
  final status = res.statusCode ?? 0;
  final data = res.data;
  if (data case {'error': final String code} when RegExp(r'^[a-z][a-z0-9_]{2,40}$').hasMatch(code)) {
    final wait = data['retry_after'];
    return AppException(
      // Compte connecté mais sans profil : refus générique de DRF.
      switch (code) { 'permission_denied' => 'no_profile', 'invalid_token' => AppException.notAuthenticated, _ => code },
      status: status,
      retryAfter: wait is int ? Duration(seconds: wait) : null,
      maybeSent: status >= 500,
    );
  }
  return AppException(
    switch (status) {
      401 => AppException.notAuthenticated,
      404 => AppException.notFound,
      429 => AppException.rateLimited,
      _ => AppException.server,
    },
    status: status,
    maybeSent: status >= 500,
  );
}

/// Journal de développement : méthode, chemin, statut. Jamais d'en-tête ni de corps
/// (numéros, codes, jetons). Absent des builds release.
class _DebugLog extends Interceptor {
  @override
  void onResponse(Response<Object?> response, ResponseInterceptorHandler handler) {
    debugPrint('HTTP ${response.statusCode} ${response.requestOptions.method} ${response.requestOptions.path}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final o = err.requestOptions;
    debugPrint('HTTP ${err.response?.statusCode ?? err.type.name} ${o.method} ${o.path}');
    handler.next(err);
  }
}
