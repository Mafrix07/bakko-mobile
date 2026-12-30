import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import 'step_scaffold.dart';

class NameStep extends StatelessWidget {
  const NameStep({required this.name, required this.referral, required this.login, required this.onNext, super.key});
  final TextEditingController name;
  final TextEditingController referral;
  final bool login;
  final VoidCallback onNext;

  bool get _ok => name.text.trim().length >= 2;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StepTitle(
            LucideIcons.smile,
            login ? 'Bienvenue ! Ton prénom ?' : 'Comment tu t\'appelles ?',
            login ? 'Ce numéro n\'a pas encore de compte : on le crée en 2 étapes.' : 'Ton prénom, pour qu\'on sache comment te saluer.',
          ),
          StepField(
            child: Semantics(
              label: 'Ton prénom',
              child: TextField(
                controller: name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.givenName],
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r"[\p{L}\s'-]", unicode: true)), LengthLimitingTextInputFormatter(24)],
                onSubmitted: (_) {
                  if (_ok) onNext();
                },
                style: ts(22, w: 700, c: BakkoColors.ink),
                decoration: InputDecoration.collapsed(hintText: 'Koffi, Akossiwa, Mawuli…', hintStyle: ts(17, w: 500, c: BakkoColors.faint)),
              ),
            ),
          ),
          ReferralField(referral),
          const SizedBox(height: 24),
          ListenableBuilder(listenable: name, builder: (_, _) => BkButton('Continuer', onTap: _ok ? onNext : null)),
        ],
      );
}

/// Dans la PWA le code arrive par le lien d'invitation ; ici on le tape.
class ReferralField extends StatefulWidget {
  const ReferralField(this.controller, {super.key});
  final TextEditingController controller;

  @override
  State<ReferralField> createState() => _ReferralFieldState();
}

class _ReferralFieldState extends State<ReferralField> {
  late bool _open = widget.controller.text.isNotEmpty;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: _open
            ? StepField(
                child: Semantics(
                  label: 'Code de parrainage',
                  child: TextField(
                    controller: widget.controller,
                    autocorrect: false,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9-]')), LengthLimitingTextInputFormatter(24)],
                    style: ts(18, w: 700, c: BakkoColors.ink),
                    decoration: InputDecoration.collapsed(hintText: 'Code de parrainage', hintStyle: ts(16, w: 500, c: BakkoColors.faint)),
                  ),
                ),
              )
            : Tap(
                onTap: () => setState(() => _open = true),
                child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('J\'ai un code de parrainage', style: ts(14, w: 600, c: BakkoColors.greenInk))),
              ),
      );
}
