import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

class Settings {
  const Settings({this.sound = true, this.haptics = true});
  final bool sound;
  final bool haptics;
}

final settingsProvider = NotifierProvider<SettingsController, Settings>(SettingsController.new);

/// Préférences du téléphone (rien de personnel) : gardées après une déconnexion.
class SettingsController extends Notifier<Settings> {
  @override
  Settings build() {
    unawaited(_load());
    return Haptic._settings = const Settings();
  }

  Future<File> _file() async => File('${(await getApplicationSupportDirectory()).path}/settings.json');

  Future<void> _load() async {
    try {
      final j = jsonDecode(await (await _file()).readAsString()) as Map<String, dynamic>;
      if (ref.mounted) state = Haptic._settings = Settings(sound: j['sound'] != false, haptics: j['haptics'] != false);
    } catch (_) {
      // Jamais réglé : valeurs par défaut.
    }
  }

  Future<void> set({bool? sound, bool? haptics}) async {
    final next = Settings(sound: sound ?? state.sound, haptics: haptics ?? state.haptics);
    state = Haptic._settings = next;
    try {
      await (await _file()).writeAsString(jsonEncode({'sound': next.sound, 'haptics': next.haptics}));
    } catch (_) {
      // Le réglage vaut au moins jusqu'à la fermeture.
    }
  }
}

typedef _Note = (double freq, double start, double dur, double gain, bool triangle);

/// Retours sensoriels de la PWA (src/lib/feedback.ts) : vibrations et sons synthétisés.
abstract final class Haptic {
  static const _channel = MethodChannel('win.bakko.app/sound');
  static const _rate = 22050;
  static var _settings = const Settings();
  static final _cache = <String, Uint8List>{};

  static void _vibrate(Future<void> Function() f) {
    if (_settings.haptics) unawaited(f().catchError((Object _) {}));
  }

  static void tap() => _vibrate(HapticFeedback.lightImpact);
  static void select() => _vibrate(HapticFeedback.selectionClick);

  static void pop() {
    _vibrate(HapticFeedback.lightImpact);
    _play('pop', const [(880, 0, .09, .05, true)]);
  }

  static void coins() {
    _vibrate(HapticFeedback.heavyImpact);
    _play('coins', const [
      (1046.5, 0, .42, .07, false), (2093, 0, .2, .015, true),
      (1318.5, .07, .42, .07, false), (2637, .07, .2, .015, true),
      (1568, .14, .42, .07, false), (3136, .14, .2, .015, true),
      (2093, .21, .42, .07, false), (4186, .21, .2, .015, true),
    ]);
  }

  static void success() {
    _vibrate(HapticFeedback.mediumImpact);
    _play('success', const [(784, 0, .18, .06, false), (1175, .09, .3, .06, false)]);
  }

  static void error() {
    _vibrate(HapticFeedback.heavyImpact);
    _play('error', const [(196, 0, .18, .06, true)]);
  }

  /// Aucun fichier audio : le son est calculé puis joué par Android (MainActivity.kt).
  static void _play(String name, List<_Note> notes) {
    if (!_settings.sound || defaultTargetPlatform != TargetPlatform.android) return;
    final pcm = _cache[name] ??= _render(notes);
    unawaited(_channel.invokeMethod<void>('play', pcm).catchError((Object _) {}));
  }

  static Uint8List _render(List<_Note> notes) {
    final total = notes.map((n) => n.$2 + n.$3).reduce(max) + .03;
    final mix = Float64List((total * _rate).ceil());
    for (final (freq, start, dur, gain, triangle) in notes) {
      final from = (start * _rate).round();
      for (var i = 0; i < dur * _rate && from + i < mix.length; i++) {
        final t = i / _rate;
        // Montée en 12 ms puis chute exponentielle, comme les rampes de l'AudioContext.
        final env = t < .012 ? pow(gain / .0001, t / .012) * .0001 : gain * pow(.0001 / gain, (t - .012) / (dur - .012));
        final s = sin(2 * pi * freq * t);
        mix[from + i] += env * (triangle ? 2 / pi * asin(s) : s);
      }
    }
    final out = ByteData(mix.length * 2);
    for (var i = 0; i < mix.length; i++) {
      out.setInt16(i * 2, (mix[i] * 3 * 32767).round().clamp(-32768, 32767), Endian.little);
    }
    return out.buffer.asUint8List();
  }
}
