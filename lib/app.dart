import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/ui/theme.dart';
import 'core/ui/widgets.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/onboarding_flow.dart';
import 'features/merchant/merchant_space.dart';
import 'shell/home_shell.dart';

class BakkoApp extends ConsumerStatefulWidget {
  const BakkoApp({super.key});

  @override
  ConsumerState<BakkoApp> createState() => _BakkoAppState();
}

class _BakkoAppState extends ConsumerState<BakkoApp> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    // Session finie : aucun écran privé ne reste empilé au-dessus de la connexion.
    ref.listen(authProvider, (_, next) {
      if (next is SignedOut) _navigator.currentState?.popUntil((r) => r.isFirst);
    });
    return MaterialApp(
      title: 'Bakko',
      debugShowCheckedModeBanner: false,
      theme: bakkoTheme,
      navigatorKey: _navigator,
      home: const _Gate(),
    );
  }
}

class _Gate extends ConsumerWidget {
  const _Gate();

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(authProvider)) {
        AuthLoading() => const Scaffold(body: Center(child: Logo(72))),
        AuthUnreachable(:final error) => Scaffold(
            body: SafeArea(
              child: ErrorPanel(message: error.message, onRetry: () => ref.read(authProvider.notifier).retry(),
                secondary: TextButton(
                  onPressed: () => ref.read(authProvider.notifier).signOut(),
                  child: const Text('Se déconnecter'),
                ),
              ),
            ),
          ),
        SignedOut(:final expired) => OnboardingFlow(key: ValueKey(expired), expired: expired),
        NeedsProfile() => const OnboardingFlow(key: ValueKey('profil'), verified: true),
        SignedIn(:final account) => account.hasProfile ? HomeShell(account: account) : const MerchantSpace(root: true),
      };
}

/// Build mal configuré : un message clair plutôt qu'une app qui échoue à chaque appel.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp(this.problem, {super.key});

  final String problem;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(problem, textAlign: TextAlign.center))),
        ),
      );
}
