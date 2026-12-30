import 'package:flutter/material.dart';

import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import '../catalog/catalog.dart';
import 'onboarding_flow.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({required this.onStart, super.key});
  final ValueChanged<SignUpMode> onStart;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: BakkoColors.ink,
        body: Stack(
          children: [
            const WelcomePhoto(),
            SafeArea(
              child: LayoutBuilder(
                builder: (_, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [const Wordmark(), Padding(padding: const EdgeInsets.only(top: 120), child: WelcomeText(onStart: onStart))],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

class WelcomePhoto extends StatelessWidget {
  const WelcomePhoto({super.key});

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
        heightFactor: .72,
        alignment: Alignment.topCenter,
        child: FadeUp(
          dy: 0,
          ms: 1100,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, .25, 1],
                colors: [for (final a in const [.4, .0, 1.0]) BakkoColors.ink.withValues(alpha: a)],
              ),
            ),
            child: Image.asset('assets/img/accueil.webp', width: double.infinity, height: double.infinity, fit: BoxFit.cover, alignment: const Alignment(0, -.5), cacheWidth: 1080, excludeFromSemantics: true),
          ),
        ),
      );
}

class WelcomeText extends StatelessWidget {
  const WelcomeText({required this.onStart, super.key});
  final ValueChanged<SignUpMode> onStart;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeUp(delay: 200, dy: 18, ms: 500, child: Text('Achète à Lomé.\nRécupère une part.', style: ts(38, w: 700, c: Colors.white, h: 1.02, ls: -.035))),
          const SizedBox(height: 12),
          FadeUp(
            delay: 350,
            ms: 450,
            child: Text(
              'Scanne le QR à la caisse de tes commerces habituels. Une partie de ce que tu payes revient sur ton compte Bakko, en forfaits ou sur Mixx et Flooz.',
              style: ts(16, c: const Color(0xBFFFFFFF), h: 1.6),
            ),
          ),
          const SizedBox(height: 16),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: '${money(founderBonus)} offerts', style: ts(13.5, w: 600, c: Colors.white)),
              const TextSpan(text: ' à l\'inscription, débloqués à ton premier achat.'),
            ]),
            style: ts(13.5, c: Colors.white60),
          ),
          const SizedBox(height: 24),
          FadeUp(delay: 600, dy: 20, child: WelcomeButtons(onStart: onStart)),
          const SizedBox(height: 12),
          MerchantLink(onTap: () => onStart(SignUpMode.login)),
          const SizedBox(height: 8),
          Center(child: Text('Gratuit · Marche aussi quand tu payes en espèces', textAlign: TextAlign.center, style: ts(11, c: const Color(0x99FFFFFF)))),
        ],
      );
}

class WelcomeButtons extends StatelessWidget {
  const WelcomeButtons({required this.onStart, super.key});
  final ValueChanged<SignUpMode> onStart;

  @override
  Widget build(BuildContext context) => Column(
        spacing: 10,
        children: [
          BkButton('Créer mon compte gratuit', onTap: () => onStart(SignUpMode.create)),
          BkButton('J\'ai déjà un compte', variant: Bv.ghostLight, onTap: () => onStart(SignUpMode.login)),
        ],
      );
}

/// Les commerçants se connectent avec le même numéro : l'espace s'ouvre selon leur compte.
class MerchantLink extends StatelessWidget {
  const MerchantLink({required this.onTap, super.key});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Center(
        child: Tap(onTap: onTap, child: Padding(padding: const EdgeInsets.all(8), child: Text('Je suis commerçant', style: ts(12, w: 600, c: const Color(0xBFFFFFFF))))),
      );
}
