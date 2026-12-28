import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

/// Point unique du certificate pinning.
///
/// Inactif tant que BAKKO_CERT_PINS est vide. Sinon, le certificat présenté par le serveur
/// doit être valide pour le système ET avoir l'une des empreintes SHA-256 (DER) listées.
/// Toujours publier au moins deux empreintes (actuelle + prochaine) : voir README.
void applyCertificatePinning(Dio dio, List<String> pins) {
  if (pins.isEmpty) return;
  dio.httpClientAdapter = IOHttpClientAdapter(
    validateCertificate: (certificate, host, port) => matchesPin(certificate, pins),
  );
}

bool matchesPin(X509Certificate? certificate, List<String> pins) =>
    certificate != null && pins.contains(sha256.convert(certificate.der).toString());
