import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/env.dart';

/// Rien d'asynchrone avant le premier rendu : la session est relue ensuite (AuthController).
void main() {
  final problem = Env.problem;
  runApp(
    problem == null
        // Pas de nouvel essai automatique : le réseau est compté, chaque écran décide.
        ? ProviderScope(retry: (_, _) => null, child: const BakkoApp())
        : ConfigErrorApp(problem),
  );
}
