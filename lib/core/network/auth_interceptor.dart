import 'package:dio/dio.dart';

import 'app_exception.dart';
import 'session_manager.dart';

/// Pose le jeton, le renouvelle, et rejoue UNE fois une requête refusée.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._session, this._dio);

  /// Route publique : aucun jeton.
  static const anonymous = 'bakko.anonymous';

  /// Route réservée : bakko-api répond 404 neutre au lieu de 401.
  static const hidden = 'bakko.hidden';
  static const _token = 'bakko.token';
  static const _replayed = 'bakko.replayed';

  /// Un jeton plus jeune que cela n'est pas la cause d'une 404 : inutile de le renouveler
  /// (bakko-api limite les renouvellements par heure).
  static const _youngToken = Duration(minutes: 2);

  final SessionManager _session;
  final Dio _dio;
  (String token, DateTime since)? _seen;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra[anonymous] == true) return handler.next(options);
    try {
      final token = await _session.accessToken();
      if (token == null) return handler.reject(_failure(options, const AppException(AppException.notAuthenticated)));
      if (_seen?.$1 != token) _seen = (token, _session.serverNow());
      options.headers['Authorization'] = 'Bearer $token';
      options.extra[_token] = token;
      handler.next(options);
    } on AppException catch (e) {
      handler.reject(_failure(options, e));
    } catch (_) {
      handler.reject(_failure(options, const AppException('storage_error')));
    }
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final token = options.extra[_token];
    if (token is! String || !_mayBeExpired(err, token)) return handler.next(err);
    if (options.extra[_replayed] == true) {
      // Un jeton tout neuf refusé en 401 : le compte n'existe plus ou la clé a changé.
      if (err.response?.statusCode == 401 && _session.current?.access == token) await _session.expire();
      return handler.next(err);
    }
    try {
      final next = await _session.refresh(token);
      if (next == null) return handler.reject(_failure(options, const AppException(AppException.notAuthenticated)));
      options.extra[_replayed] = true;
      handler.resolve(await _dio.fetch<Object?>(options));
    } on DioException catch (e) {
      handler.reject(e);
    } on AppException catch (e) {
      handler.reject(_failure(options, e));
    } catch (_) {
      handler.reject(_failure(options, const AppException('storage_error')));
    }
  }

  bool _mayBeExpired(DioException err, String token) {
    final status = err.response?.statusCode;
    if (status == 401) return true;
    if (status != 404 || err.requestOptions.extra[hidden] != true) return false;
    final seen = _seen;
    return seen == null || seen.$1 != token || _session.serverNow().difference(seen.$2).abs() > _youngToken;
  }

  DioException _failure(RequestOptions options, AppException e) => DioException(requestOptions: options, error: e);
}
