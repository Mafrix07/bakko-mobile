import 'dart:convert';

/// Lecture (sans vérification : c'est le rôle du serveur) des champs utiles d'un JWT.
class JwtClaims {
  const JwtClaims({required this.subject, required this.issuedAt, required this.expiresAt});

  final String subject;
  final DateTime issuedAt;
  final DateTime expiresAt;

  static JwtClaims? tryParse(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final json = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))) as Map<String, dynamic>;
      DateTime at(String key) => DateTime.fromMillisecondsSinceEpoch((json[key] as int) * 1000, isUtc: true);
      return JwtClaims(subject: json['sub'] as String, issuedAt: at('iat'), expiresAt: at('exp'));
    } catch (_) {
      return null;
    }
  }
}
