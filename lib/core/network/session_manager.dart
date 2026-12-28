import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../storage/secure_store.dart';
import 'app_exception.dart';
import 'jwt.dart';

class Session {
  const Session({required this.access, required this.refresh, required this.clockOffset});

  final String access;
  final String refresh;

  /// Heure serveur - heure du téléphone, mesurée à la réception des jetons.
  final Duration clockOffset;

  String? get userId => JwtClaims.tryParse(access)?.subject;
}

/// Gardien des jetons JWT.
///
///  - rotation : bakko-api met en liste noire chaque refresh utilisé. Un même refresh ne part
///    donc jamais deux fois en parallèle (un seul renouvellement à la fois) ;
///  - renouvellement AVANT expiration : les routes commerçant répondent 404 (pas 401) à un
///    jeton expiré ;
///  - refresh refusé → session effacée ; refresh impossible (réseau, 429, 5xx) → session gardée.
class SessionManager {
  SessionManager({required this._store, required this._dio, this._now = DateTime.now});

  static const _margin = Duration(seconds: 45);

  final SecureStore _store;

  /// Client nu, sans intercepteur JWT (sinon : boucle).
  final Dio _dio;
  final DateTime Function() _now;

  Session? _current;
  Future<Session?>? _refreshing;

  /// Change à chaque connexion ou déconnexion : un renouvellement parti avant ne peut pas
  /// ressusciter une session effacée entre-temps.
  int _epoch = 0;

  /// Appelé quand le serveur a mis fin à la session (pas lors d'une déconnexion volontaire).
  void Function()? onExpired;

  Session? get current => _current;
  String? get userId => _current?.userId;

  /// Heure du serveur, estimée même si l'horloge du téléphone est fausse.
  DateTime serverNow() => _now().toUtc().add(_current?.clockOffset ?? Duration.zero);

  Future<Session?> restore() async {
    final raw = await _store.read(StoreKeys.session);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _current = Session(
        access: json['access'] as String,
        refresh: json['refresh'] as String,
        clockOffset: Duration(milliseconds: json['offset_ms'] as int),
      );
    } catch (_) {
      await _store.delete(StoreKeys.session);
    }
    return _current;
  }

  Future<void> open({required String access, required String refresh}) async {
    _epoch++;
    await _save(access, refresh);
  }

  Future<void> _save(String access, String refresh) async {
    final issuedAt = JwtClaims.tryParse(access)?.issuedAt;
    final session = Session(
      access: access,
      refresh: refresh,
      clockOffset: issuedAt == null ? Duration.zero : issuedAt.difference(_now().toUtc()),
    );
    _current = session;
    await _store.write(
      StoreKeys.session,
      jsonEncode({'access': access, 'refresh': refresh, 'offset_ms': session.clockOffset.inMilliseconds}),
    );
  }

  bool _fresh(Session s, [Duration margin = _margin]) {
    final exp = JwtClaims.tryParse(s.access)?.expiresAt;
    return exp != null && exp.isAfter(_now().toUtc().add(s.clockOffset).add(margin));
  }

  /// Jeton d'accès utilisable, renouvelé si besoin. null : plus de session.
  Future<String?> accessToken() async {
    final session = _current;
    if (session == null) return null;
    if (_fresh(session)) return session.access;
    try {
      return (await refresh(session.access))?.access;
    } on AppException {
      // Renouvellement anticipé impossible, mais le jeton vit encore quelques secondes.
      if (identical(_current, session) && _fresh(session, Duration.zero)) return session.access;
      rethrow;
    }
  }

  /// [stale] : le jeton refusé. S'il a déjà été remplacé par un appel parallèle, rien ne part.
  Future<Session?> refresh(String stale) {
    final session = _current;
    if (session == null) return Future.value();
    if (session.access != stale) return Future.value(session);
    return _refreshing ??= _rotate(session).whenComplete(() => _refreshing = null);
  }

  Future<Session?> _rotate(Session session) async {
    final epoch = _epoch;
    try {
      final (access, refresh) = await _requestRotation(session.refresh);
      if (epoch != _epoch) return null;
      await _save(access, refresh);
      return _current;
    } on AppException catch (e) {
      if (e.isTransient) rethrow;
      if (epoch == _epoch) await expire();
      return null;
    }
  }

  Future<(String, String)> _requestRotation(String refresh) async {
    try {
      final res = await _dio.post<Object?>('auth/refresh', data: {'refresh': refresh});
      if (res.data case {'access': final String a, 'refresh': final String r}) return (a, r);
      throw const AppException(AppException.server, status: 502);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      // Seul un refus explicite met fin à la session (pas une page d'erreur d'un proxy).
      if (status == 401 || status == 400) throw AppException(AppException.notAuthenticated, status: status);
      if (status == null) throw const AppException(AppException.network);
      if (status == 429) throw AppException(AppException.rateLimited, status: status);
      throw const AppException(AppException.server, status: 503);
    }
  }

  /// Fin de session décidée par le serveur.
  Future<void> expire() async {
    if (_current == null) return;
    _epoch++;
    _current = null;
    try {
      await _store.delete(StoreKeys.session);
    } finally {
      onExpired?.call();
    }
  }

  /// Déconnexion volontaire : le téléphone est vidé d'abord, même hors ligne ; la révocation
  /// du refresh côté serveur suit, au mieux.
  Future<void> close() async {
    final session = _current;
    _epoch++;
    _current = null;
    await _store.wipe();
    if (session != null) unawaited(_revoke(session));
  }

  Future<void> _revoke(Session session) async {
    try {
      var (access, refresh) = (session.access, session.refresh);
      if (!_fresh(session)) (access, refresh) = await _requestRotation(refresh);
      await _dio.post<Object?>(
        'auth/logout',
        data: {'refresh': refresh},
        options: Options(headers: {'Authorization': 'Bearer $access'}),
      );
    } catch (_) {
      // Hors ligne : le refresh n'est plus dans le téléphone et expirera seul.
    }
  }
}
