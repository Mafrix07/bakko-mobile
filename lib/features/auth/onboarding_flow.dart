import 'package:flutter/material.dart';

import 'sign_up_screen.dart';
import 'welcome_screen.dart';

enum SignUpMode { create, login }

/// Tout ce qui précède l'app : accueil, puis inscription ou connexion.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({this.expired = false, this.verified = false, super.key});

  /// Session finie : on reprend au numéro.
  final bool expired;

  /// Numéro déjà vérifié, profil à créer.
  final bool verified;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  late SignUpMode? _mode = widget.expired || widget.verified ? SignUpMode.login : null;

  void _show(SignUpMode? mode) => setState(() => _mode = mode);

  @override
  Widget build(BuildContext context) => switch (_mode) {
        null => WelcomeScreen(onStart: _show),
        final mode => SignUpScreen(mode: mode, expired: widget.expired, verified: widget.verified, onExit: () => _show(null)),
      };
}
