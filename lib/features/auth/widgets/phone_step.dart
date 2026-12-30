import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/phone_formatter.dart';
import '../../../navigation.dart';
import 'step_scaffold.dart';

class PhoneStep extends StatelessWidget {
  const PhoneStep({required this.phone, required this.firstName, required this.expired, required this.busy, required this.error, required this.onNext, super.key});
  final TextEditingController phone;

  /// null : connexion.
  final String? firstName;
  final bool expired;
  final bool busy;
  final String? error;
  final VoidCallback onNext;

  bool get _login => firstName == null;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: phone,
        builder: (context, _) {
          final ok = togoPhone(phone.text) != null;
          final full = phone.text.replaceAll(RegExp(r'\D'), '').length == 8;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StepTitle(
                LucideIcons.smartphone,
                _login ? 'Ton numéro de téléphone' : 'Ton numéro, $firstName ?',
                expired
                    ? 'Ta session a expiré. Reconnecte-toi : tes achats en attente sont gardés.'
                    : _login
                        ? 'Celui de ton compte Bakko. On t\'envoie un code par SMS.'
                        : 'Ton compte Bakko est lié à ce numéro. On t\'envoie un code pour le vérifier.',
              ),
              PhoneField(phone, ok: ok, onSubmit: ok && !busy ? onNext : null),
              if (full && !ok) const StepError('Un numéro togolais commence par 7 ou 9.'),
              if (error != null) StepError(error!),
              const SizedBox(height: 16),
              const LegalText(),
              const SizedBox(height: 16),
              BkButton(_login ? 'Recevoir mon code' : 'Continuer', busy: busy, onTap: ok ? onNext : null),
            ],
          );
        },
      );
}

class PhoneField extends StatelessWidget {
  const PhoneField(this.controller, {required this.ok, required this.onSubmit, super.key});
  final TextEditingController controller;
  final bool ok;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) => StepField(
        child: Row(
          children: [
            const TogoFlag(),
            const SizedBox(width: 8),
            Text('+228', style: ts(20, w: 700, c: BakkoColors.muted)),
            Container(width: 1, height: 28, margin: const EdgeInsets.symmetric(horizontal: 12), color: BakkoColors.line),
            Expanded(
              child: Semantics(
                label: 'Numéro de téléphone',
                child: TextField(
                  controller: controller,
                  autofocus: true,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  inputFormatters: const [PhoneFormatter()],
                  onSubmitted: (_) => onSubmit?.call(),
                  style: ts(21, w: 700, c: BakkoColors.ink, ls: .02),
                  decoration: InputDecoration.collapsed(hintText: '90 12 34 56', hintStyle: ts(21, w: 700, c: BakkoColors.faint, ls: .02)),
                ),
              ),
            ),
            if (ok) const PopIn(from: 0, ms: 250, child: CheckDot()),
          ],
        ),
      );
}

class LegalText extends StatelessWidget {
  const LegalText({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.center,
          children: [
            Text('En continuant, tu acceptes les ', style: ts(12, c: BakkoColors.muted, h: 1.6)),
            const LegalLink('Conditions d\'utilisation', 'https://www.bakko.win/#cgu'),
            Text(' et la ', style: ts(12, c: BakkoColors.muted, h: 1.6)),
            const LegalLink('Politique de confidentialité', 'https://www.bakko.win/#confidentialite'),
            Text(' (Loi n°2019-014).', style: ts(12, c: BakkoColors.muted, h: 1.6)),
          ],
        ),
      );
}

class LegalLink extends StatelessWidget {
  const LegalLink(this.text, this.url, {super.key});
  final String text;
  final String url;

  @override
  Widget build(BuildContext context) => Tap(
        scale: 1,
        onTap: () => openExternal(context, url),
        child: Text(text, style: ts(12, w: 600, c: BakkoColors.ink, h: 1.6).copyWith(decoration: TextDecoration.underline)),
      );
}

class TogoFlag extends StatelessWidget {
  const TogoFlag({super.key});

  @override
  Widget build(BuildContext context) =>
      ClipRRect(borderRadius: BorderRadius.circular(3), child: const CustomPaint(size: Size(22, 15), painter: _TogoPainter()));
}

class _TogoPainter extends CustomPainter {
  const _TogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 30, size.height / 20);
    Paint fill(int color) => Paint()..color = Color(color);
    canvas
      ..drawRect(const Rect.fromLTWH(0, 0, 30, 20), fill(0xFF006A4E))
      ..drawRect(const Rect.fromLTWH(0, 4, 30, 4), fill(0xFFFFCE00))
      ..drawRect(const Rect.fromLTWH(0, 12, 30, 4), fill(0xFFFFCE00))
      ..drawRect(const Rect.fromLTWH(0, 0, 12, 12), fill(0xFFD21034))
      ..drawPath(
        Path()
          ..addPolygon(const [
            Offset(6, 2.2), Offset(7.1, 5.5), Offset(10.6, 5.5), Offset(7.8, 7.5), Offset(8.9, 10.8), //
            Offset(6, 8.8), Offset(3.1, 10.8), Offset(4.2, 7.5), Offset(1.4, 5.5), Offset(4.9, 5.5),
          ], true),
        fill(0xFFFFFFFF),
      );
  }

  @override
  bool shouldRepaint(_) => false;
}
