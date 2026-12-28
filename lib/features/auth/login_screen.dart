import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_exception.dart';
import '../../core/security/screen_guard.dart';
import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import 'auth_controller.dart';

/// Connexion en deux temps : numéro, puis code reçu par SMS (écran protégé des captures).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({this.expired = false, super.key});

  final bool expired;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static const _resendDelay = 60;

  final _phone = TextEditingController();
  final _code = TextEditingController();
  String? _sentTo;
  bool _busy = false;
  String? _error;
  Timer? _countdown;
  int _wait = 0;

  @override
  void dispose() {
    _countdown?.cancel();
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = AppException.textOf(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _requestCode() => _run(() async {
        final phone = togoPhone(_phone.text);
        if (phone == null) throw const AppException('invalid_phone');
        await ref.read(authProvider.notifier).requestCode(phone);
        if (!mounted) return;
        _code.clear();
        setState(() {
          _sentTo = phone;
          _wait = _resendDelay;
        });
        _countdown?.cancel();
        _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
          if (_wait <= 1) t.cancel();
          setState(() => _wait--);
        });
      });

  Future<void> _verify() => _run(() async {
        final code = _code.text;
        if (!RegExp(r'^[0-9]{6}$').hasMatch(code)) throw const AppException('otp_invalid');
        try {
          await ref.read(authProvider.notifier).verifyCode(_sentTo!, code);
        } on AppException {
          _code.clear(); // jamais de code qui traîne dans un champ
          rethrow;
        }
      });

  @override
  Widget build(BuildContext context) {
    final sentTo = _sentTo;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
          children: [
            const Text('bakko', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -1)),
            const SizedBox(height: 28),
            if (sentTo == null) ..._phoneStep() else SecureScreen(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _codeStep(sentTo))),
          ],
        ),
      ),
    );
  }

  List<Widget> _phoneStep() => [
        const _Title('Ton numéro'),
        const SizedBox(height: 6),
        Text(
          widget.expired
              ? 'Ta session a expiré. Reconnecte-toi : tes achats en attente sont gardés.'
              : 'On t\'envoie un code par SMS pour te connecter.',
          style: const TextStyle(color: BakkoColors.muted, fontSize: 15),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]')), LengthLimitingTextInputFormatter(16)],
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          decoration: InputDecoration(labelText: 'Numéro togolais', prefixText: '+228 ', errorText: _error),
          onSubmitted: (_) => _requestCode(),
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Recevoir mon code', busy: _busy, onPressed: _requestCode),
      ];

  List<Widget> _codeStep(String phone) => [
        const _Title('Ton code SMS'),
        const SizedBox(height: 6),
        Text('Envoyé au ${prettyPhone(phone)}. Ne le partage avec personne.', style: const TextStyle(color: BakkoColors.muted, fontSize: 15)),
        const SizedBox(height: 20),
        TextField(
          controller: _code,
          autofocus: true,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          enableSuggestions: false,
          autocorrect: false,
          enableIMEPersonalizedLearning: false,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: 10),
          decoration: InputDecoration(errorText: _error, hintText: '••••••'),
          onChanged: (v) {
            if (v.length == 6) _verify();
          },
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Me connecter', busy: _busy, onPressed: _verify),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _busy || _wait > 0 ? null : _requestCode,
          child: Text(_wait > 0 ? 'Renvoyer le code dans $_wait s' : 'Renvoyer le code'),
        ),
        TextButton(
          onPressed: _busy ? null : () => setState(() {
                    _sentTo = null;
                    _error = null;
                  }),
          child: const Text('Changer de numéro'),
        ),
      ];
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.5));
}
