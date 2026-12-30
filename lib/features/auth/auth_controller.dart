import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_exception.dart';
import '../../core/network/session_manager.dart';
import '../../core/offline/outbox_controller.dart';
import '../../core/providers.dart';
import '../../core/storage/secure_store.dart';
import 'account.dart';

sealed class AuthState {
  const AuthState();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Connecté, mais le compte n'a pas encore pu être lu (réseau).
class AuthUnreachable extends AuthState {
  const AuthUnreachable(this.error);
  final AppException error;
}

class SignedOut extends AuthState {
  const SignedOut({this.expired = false});
  final bool expired;
}

class NeedsProfile extends AuthState {
  const NeedsProfile();
}

class SignedIn extends AuthState {
  const SignedIn(this.account);
  final Account account;
}

final authProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  SessionManager get _session => ref.read(sessionProvider);
  SecureStore get _store => ref.read(secureStoreProvider);

  @override
  AuthState build() {
    _session.onExpired = _onExpired;
    unawaited(Future.microtask(_restore));
    return const AuthLoading();
  }

  Future<void> _restore() async {
    if (await _session.restore() == null) {
      state = const SignedOut();
      return;
    }
    final cached = await _cachedAccount();
    if (cached == null) return retry();
    // Affichage immédiat, même sans réseau ; le compte est revérifié derrière.
    _show(cached);
    try {
      await _loadAccount();
    } on AppException {
      // Hors ligne : le compte gardé suffit pour scanner.
    }
  }

  Future<Account?> _cachedAccount() async {
    final raw = await _store.read(StoreKeys.account);
    if (raw == null) return null;
    try {
      return Account.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> retry() async {
    state = const AuthLoading();
    try {
      await _loadAccount();
    } on AppException catch (e) {
      if (_session.current != null) state = AuthUnreachable(e);
    }
  }

  Future<void> requestCode(String phone) =>
      ref.read(apiProvider).postEmpty('auth/otp/request', {'phone': phone}, anonymous: true);

  /// Ouvre la session et lit le compte, SANS changer d'écran : l'inscription enchaîne sur le
  /// profil et le bonus, puis appelle [enter]. Compte illisible (réseau) : null, l'écran
  /// « réessayer » prend le relais.
  Future<Account?> verifyCode(String phone, String code) async {
    final (access, refresh) = await ref.read(apiProvider).post(
      'auth/otp/verify',
      {'phone': phone, 'code': code},
      (j) => (j['access'] as String, j['refresh'] as String),
      anonymous: true,
    );
    try {
      await _session.open(access: access, refresh: refresh);
    } catch (_) {
      throw const AppException('storage_error');
    }
    return _readAccount();
  }

  Future<Account?> completeProfile({required String firstName, required String neighborhood, String? referral}) async {
    await _saveProfile(firstName, neighborhood, referral);
    return _readAccount();
  }

  Future<void> _saveProfile(String firstName, String neighborhood, [String? referral]) =>
      ref.read(apiProvider).post('me/profile', {
        'first_name': firstName,
        'neighborhood': neighborhood,
        if (referral != null && referral.isNotEmpty) 'referral': referral,
      }, (_) {});

  Future<Account?> _readAccount() async {
    try {
      return await _fetchAccount();
    } on AppException catch (e) {
      if (_session.current != null) state = AuthUnreachable(e);
      return null;
    }
  }

  void enter(Account account) => _show(account);

  Future<void> setNeighborhood(String name) async {
    if (state case SignedIn(:final account)) {
      await _saveProfile(account.firstName!, name);
      await _loadAccount();
    }
  }

  /// Relit le compte (filleuls, quartier…) ; une coupure ne change rien à l'écran.
  Future<void> refreshAccount() async {
    try {
      await _loadAccount();
    } on AppException {
      // Le compte déjà affiché reste valable.
    }
  }

  Future<void> _loadAccount() async {
    final account = await _fetchAccount();
    if (account != null) _show(account);
  }

  /// null : déconnexion ou changement de compte pendant l'appel, réponse ignorée.
  Future<Account?> _fetchAccount() async {
    final user = _session.userId;
    final account = await ref.read(apiProvider).get('me', Account.fromJson);
    if (user == null || _session.userId != user) return null;
    try {
      await _store.write(StoreKeys.account, jsonEncode(account.toJson()));
    } catch (_) {
      // Simple cache d'affichage.
    }
    return _session.userId == user ? account : null;
  }

  void _show(Account account) =>
      state = account.hasProfile || account.merchantId != null ? SignedIn(account) : const NeedsProfile();

  /// Vide tout le stockage sécurisé : jetons, compte, achats en attente.
  Future<void> signOut() async {
    await ref.read(outboxProvider.notifier).clear();
    try {
      await _session.close();
    } finally {
      state = const SignedOut();
    }
  }

  /// Fin de session décidée par le serveur. Les achats non envoyés restent, chiffrés et liés
  /// à ce compte : ils partiront s'il se reconnecte, et seront effacés si c'est un autre.
  void _onExpired() {
    ref.read(outboxProvider.notifier).suspend();
    unawaited(_store.delete(StoreKeys.account).catchError((Object _) {}));
    state = const SignedOut(expired: true);
  }
}
