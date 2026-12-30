import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import 'step_scaffold.dart';

const otpLength = 6;

class OtpStep extends StatelessWidget {
  const OtpStep({required this.phone, required this.code, required this.busy, required this.error, required this.wait, required this.onComplete, required this.onResend, super.key});
  final String phone;
  final TextEditingController code;
  final bool busy;
  final String? error;
  final int wait;
  final VoidCallback onComplete;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StepTitle(LucideIcons.shieldCheck, 'Entre le code reçu', 'Envoyé par SMS au +228 $phone. Ne le partage avec personne.'),
          OtpField(code, busy: busy, error: error != null, onComplete: onComplete),
          const SizedBox(height: 20),
          if (busy)
            const OtpChecking()
          else ...[
            if (error != null) Text(error!, textAlign: TextAlign.center, style: ts(14, w: 600, c: BakkoColors.danger)),
            ResendButton(wait: wait, onTap: onResend),
          ],
        ],
      );
}

/// Un vrai champ invisible (collage, SMS automatique) sous des cases dessinées.
class OtpField extends StatelessWidget {
  const OtpField(this.controller, {required this.busy, required this.error, required this.onComplete, super.key});
  final TextEditingController controller;
  final bool busy;
  final bool error;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          ListenableBuilder(
            listenable: controller,
            builder: (_, _) => ExcludeSemantics(
              child: CodeBoxes(value: controller.text, length: otpLength, error: error && controller.text.isEmpty, busy: busy),
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              alwaysIncludeSemantics: true,
              child: Semantics(
                label: 'Code de vérification à $otpLength chiffres',
                child: TextField(
                  controller: controller,
                  autofocus: true,
                  readOnly: busy,
                  showCursor: false,
                  enableInteractiveSelection: true,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  enableSuggestions: false,
                  autocorrect: false,
                  enableIMEPersonalizedLearning: false,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(otpLength)],
                  onChanged: (v) {
                    Haptic.select();
                    if (v.length == otpLength) onComplete();
                  },
                ),
              ),
            ),
          ),
        ],
      );
}

class OtpChecking extends StatelessWidget {
  const OtpChecking({super.key});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [const Spinner(size: 16, color: BakkoColors.greenInk), Text('Vérification…', style: ts(14, w: 600, c: BakkoColors.greenInk))],
      );
}

class ResendButton extends StatelessWidget {
  const ResendButton({required this.wait, required this.onTap, super.key});
  final int wait;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Center(
        child: Tap(
          onTap: wait > 0 ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(wait > 0 ? 'Renvoyer le code dans $wait s' : 'Renvoyer le code', style: ts(14, w: 600, c: wait > 0 ? BakkoColors.faint : BakkoColors.greenInk)),
          ),
        ),
      );
}
