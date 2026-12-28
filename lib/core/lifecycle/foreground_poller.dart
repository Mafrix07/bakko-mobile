import 'dart:async';

import 'package:flutter/widgets.dart';

/// Répète [onTick] seulement quand l'app est au premier plan.
///
/// En arrière-plan le minuteur est annulé (pas juste ignoré) : ni réseau, ni réveil du
/// processeur. Au retour, un passage immédiat. Jamais deux passages en même temps.
/// [onTick] renvoie le délai avant le prochain passage, ou null pour s'arrêter.
class ForegroundPoller with WidgetsBindingObserver {
  ForegroundPoller(this._onTick);

  final Future<Duration?> Function() _onTick;

  Timer? _timer;
  bool _started = false;
  bool _foreground = true;
  bool _busy = false;
  bool _again = false;

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    _foreground = state == null || state == AppLifecycleState.resumed || state == AppLifecycleState.inactive;
    kick();
  }

  void stop() {
    if (!_started) return;
    _started = false;
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
  }

  /// Passage immédiat (retour au premier plan, tirer pour rafraîchir…).
  void kick() {
    _timer?.cancel();
    if (!_started || !_foreground) return;
    if (_busy) {
      _again = true;
      return;
    }
    unawaited(_run());
  }

  /// Reporte le prochain passage à [delay].
  void wakeIn(Duration delay) {
    if (!_started || !_foreground) return;
    if (_busy) {
      _again = true;
      return;
    }
    _timer?.cancel();
    _timer = Timer(delay, kick);
  }

  Future<void> _run() async {
    _busy = true;
    Duration? next;
    try {
      next = await _onTick();
    } finally {
      _busy = false;
    }
    if (!_started || !_foreground) return;
    if (_again) {
      _again = false;
      return kick();
    }
    if (next != null) _timer = Timer(next, kick);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (_foreground) return;
        _foreground = true;
        kick();
      case AppLifecycleState.hidden || AppLifecycleState.paused || AppLifecycleState.detached:
        _foreground = false;
        _again = false;
        _timer?.cancel();
      case AppLifecycleState.inactive:
        break; // volet de notifications, dialogue système : toujours visible
    }
  }
}
