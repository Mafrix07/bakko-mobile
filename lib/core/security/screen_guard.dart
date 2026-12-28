import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Active FLAG_SECURE (Android) tant qu'au moins un écran sensible est affiché : pas de
/// capture, pas d'aperçu dans les applis récentes. Sans effet sur iOS.
abstract final class ScreenGuard {
  static const _channel = MethodChannel('win.bakko.app/screen');
  static int _holders = 0;

  static void acquire() {
    if (_holders++ == 0) _set(true);
  }

  static void release() {
    if (--_holders == 0) _set(false);
  }

  static void _set(bool secure) {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    unawaited(_channel.invokeMethod<void>('setSecure', secure).catchError((Object _) {}));
  }
}

class SecureScreen extends StatefulWidget {
  const SecureScreen({required this.child, super.key});

  final Widget child;

  @override
  State<SecureScreen> createState() => _SecureScreenState();
}

class _SecureScreenState extends State<SecureScreen> {
  @override
  void initState() {
    super.initState();
    ScreenGuard.acquire();
  }

  @override
  void dispose() {
    ScreenGuard.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
