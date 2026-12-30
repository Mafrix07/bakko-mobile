import 'package:flutter/foundation.dart';

/// Configuration injectée au build par `--dart-define` (ou `--dart-define-from-file`).
///
/// Rien n'a de valeur par défaut : un build mal configuré s'arrête sur un écran
/// explicite. Ces valeurs restent lisibles dans le binaire (l'obfuscation ne chiffre pas
/// les chaînes) : n'y mettre aucun secret. La protection des routes est côté serveur.
abstract final class Env {
  static const _apiUrl = String.fromEnvironment('BAKKO_API_URL');
  static const merchantPrefix = String.fromEnvironment('BAKKO_MERCHANT_PREFIX');
  /// Adresse mise dans les invitations (« /?parrain=CODE ») et le QR du pass.
  static const webUrl = String.fromEnvironment('BAKKO_WEB_URL', defaultValue: 'https://www.bakko.win');
  static const _certPins = String.fromEnvironment('BAKKO_CERT_PINS');

  /// Toujours de la forme « https://hôte/api/v1/ ».
  static String get apiBase => normalizeApiBase(_apiUrl);

  static List<String> get certPins => parsePins(_certPins);

  static String? get problem =>
      validate(apiUrl: _apiUrl, merchantPrefix: merchantPrefix, pins: _certPins, release: kReleaseMode);

  @visibleForTesting
  static String normalizeApiBase(String raw) {
    var url = raw.trim().replaceAll(RegExp(r'/+$'), '');
    if (!url.endsWith('/api/v1')) url = '$url/api/v1';
    return '$url/';
  }

  @visibleForTesting
  static List<String> parsePins(String raw) => raw
      .split(',')
      .map((p) => p.replaceAll(':', '').trim().toLowerCase())
      .where((p) => p.isNotEmpty)
      .toList(growable: false);

  /// `usesCleartextTraffic` ne s'applique pas aux sockets Dart : c'est ce contrôle qui
  /// interdit réellement le HTTP en clair en release.
  @visibleForTesting
  static String? validate({
    required String apiUrl,
    required String merchantPrefix,
    required String pins,
    required bool release,
  }) {
    final uri = Uri.tryParse(apiUrl.trim());
    if (uri == null || uri.host.isEmpty || !const {'http', 'https'}.contains(uri.scheme)) {
      return 'BAKKO_API_URL manquante ou invalide.';
    }
    if (uri.userInfo.isNotEmpty || uri.hasQuery || uri.hasFragment) return 'BAKKO_API_URL invalide.';
    if (release && uri.scheme != 'https') return 'HTTPS obligatoire en release.';
    if (merchantPrefix.isNotEmpty && !RegExp(r'^[a-z0-9][a-z0-9-]{5,40}$').hasMatch(merchantPrefix)) {
      return 'BAKKO_MERCHANT_PREFIX invalide.';
    }
    // Une empreinte mal recopiée couperait toute l'app : autant le voir au premier lancement.
    if (parsePins(pins).any((p) => !RegExp(r'^[0-9a-f]{64}$').hasMatch(p))) return 'BAKKO_CERT_PINS invalide.';
    return null;
  }
}
