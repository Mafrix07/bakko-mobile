import 'dart:async';

import 'package:geolocator/geolocator.dart';

typedef Fix = ({double lat, double lng, int accuracy});

/// Au-delà, le point est approximatif : on prévient le client (sans le bloquer).
const approximateMeters = 150;

class LocationFailure implements Exception {
  const LocationFailure(this.message);
  final String message;
}

/// « ± 30 m », « ± 1,2 km ».
String accuracyLabel(int m) => m < 1000 ? '± $m m' : '± ${(m / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';

/// Position du téléphone, demandée UNIQUEMENT sur un geste du client. Le premier point est
/// souvent grossier : on écoute 12 s au plus et on garde le plus précis (arrêt dès ± 50 m).
Future<Fix> bestPosition({required void Function(Fix) onProgress}) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure('La localisation est coupée sur ton téléphone. Active-la, ou indique un repère.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw const LocationFailure('Position refusée. Pas de souci : indique un repère, le livreur s\'en servira.');
    }
    Fix? best;
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    final timer = Timer(const Duration(seconds: 12), finish);
    final positions = Geolocator.getPositionStream(locationSettings: const LocationSettings(accuracy: LocationAccuracy.best)).listen(
      (p) {
        // 6 décimales ≈ 11 cm : le serveur arrondit pareil.
        double round(double n) => (n * 1e6).roundToDouble() / 1e6;
        final fix = (lat: round(p.latitude), lng: round(p.longitude), accuracy: p.accuracy.round().clamp(0, 50000));
        if (best != null && fix.accuracy >= best!.accuracy) return;
        best = fix;
        onProgress(fix);
        if (fix.accuracy <= 50) finish();
      },
      onError: (Object _) => finish(),
      onDone: finish,
    );
    await done.future;
    timer.cancel();
    await positions.cancel();
    return best ?? (throw const LocationFailure('Position introuvable pour le moment. Réessaie dehors, ou indique un repère.'));
  } on LocationFailure {
    rethrow;
  } catch (_) {
    throw const LocationFailure('Position indisponible sur ce téléphone. Indique un repère à la place.');
  }
}
