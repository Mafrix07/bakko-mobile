import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract final class StoreKeys {
  static const session = 'bakko.session';
  static const account = 'bakko.account';
  static const outbox = 'bakko.outbox';
}

/// Seul stockage des données personnelles : jetons, compte, file hors ligne.
abstract interface class SecureStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<void> wipe();
}

/// Android Keystore / iOS Keychain. Rien n'est synchronisé ni restauré sur un autre appareil.
class DeviceSecureStore implements SecureStore {
  const DeviceSecureStore();

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
  );

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      // Le plugin efface déjà ce que le Keystore ne sait plus déchiffrer ; toute autre
      // panne vaut « rien de lisible » : l'app demande une nouvelle connexion.
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<void> wipe() => _storage.deleteAll();
}
