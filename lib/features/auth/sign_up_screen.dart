import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/env.dart';
import '../../core/network/app_exception.dart';
import '../../core/security/screen_guard.dart';
import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import 'account.dart';
import 'auth_controller.dart';
import 'onboarding_flow.dart';
import 'widgets/bonus_reveal.dart';
import 'widgets/name_step.dart';
import 'widgets/otp_step.dart';
import 'widgets/phone_step.dart';
import 'widgets/quarter_step.dart';
import 'widgets/step_scaffold.dart';

enum SignUpStep { name, phone, quarter, otp }

/// Inscription (prénom, numéro, quartier, code) ou connexion (numéro, code, puis profil si besoin).
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({required this.mode, required this.expired, required this.verified, required this.onExit, super.key});
  final SignUpMode mode;
  final bool expired;
  final bool verified;
  final VoidCallback onExit;

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  static const _resendDelay = 60;
  static const _create = [SignUpStep.name, SignUpStep.phone, SignUpStep.quarter, SignUpStep.otp];
  static const _login = [SignUpStep.phone, SignUpStep.otp, SignUpStep.name, SignUpStep.quarter];

  late final _order = widget.mode == SignUpMode.login ? _login : _create;
  late SignUpStep _step = widget.verified ? SignUpStep.name : _order.first;

  /// Session ouverte, profil pas encore créé.
  late bool _verified = widget.verified;

  final _name = TextEditingController();
  final _referral = TextEditingController();
  final _phone = TextEditingController();
  final _code = TextEditingController();
  String? _quarter;
  bool _busy = false;
  String? _error;
  Account? _welcome;
  Timer? _countdown;
  int _wait = 0;

  @override
  void dispose() {
    _countdown?.cancel();
    for (final c in [_name, _referral, _phone, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  void _go(SignUpStep step) => setState(() {
        _error = null;
        _step = step;
      });

  Future<void> _back() async {
    if (_busy) return;
    final i = _order.indexOf(_step);
    // Revenir au numéro après vérification : la session ouverte est refermée.
    if (_verified && (i == 0 || _order[i - 1] == SignUpStep.otp || _order[i - 1] == SignUpStep.phone)) {
      await ref.read(authProvider.notifier).signOut();
      if (mounted) widget.onExit();
      return;
    }
    i == 0 ? widget.onExit() : _go(_order[i - 1]);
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
      Haptic.error();
      if (mounted) setState(() => _error = AppException.textOf(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() => _run(() async {
        final phone = togoPhone(_phone.text);
        if (phone == null) throw const AppException('invalid_phone');
        await ref.read(authProvider.notifier).requestCode(phone);
        if (!mounted) return;
        _code.clear();
        _countdown?.cancel();
        setState(() => _wait = _resendDelay);
        _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
          if (_wait <= 1) t.cancel();
          setState(() => _wait--);
        });
        _go(SignUpStep.otp);
      });

  Future<void> _verify() => _run(() async {
        final Account? account;
        try {
          account = await ref.read(authProvider.notifier).verifyCode(togoPhone(_phone.text)!, _code.text);
        } finally {
          if (mounted) _code.clear(); // jamais de code qui traîne dans un champ
        }
        if (account == null || !mounted) return; // l'écran « réessayer » prend le relais
        if (account.hasProfile) {
          Haptic.success();
          showSuccess(context, 'Content de te revoir, ${account.firstName} !');
          return ref.read(authProvider.notifier).enter(account);
        }
        _verified = true;
        if (widget.mode == SignUpMode.create) return _createProfile();
        // Compte de boutique sans profil client : directement son espace.
        if (account.merchantId != null && Env.merchantPrefix.isNotEmpty) return ref.read(authProvider.notifier).enter(account);
        _go(SignUpStep.name);
      });

  Future<void> _createProfile() async {
    try {
      final account = await ref.read(authProvider.notifier).completeProfile(
            firstName: _name.text.trim(),
            neighborhood: _quarter!,
            referral: _referral.text.trim(),
          );
      if (account != null && mounted) setState(() => _welcome = account);
    } catch (_) {
      // Le numéro est vérifié : on corrige le profil, sans redemander de code.
      if (mounted && _step == SignUpStep.otp) _go(SignUpStep.quarter);
      rethrow;
    }
  }

  void _pickQuarter(String name) {
    setState(() => _quarter = name);
    _verified ? _run(_createProfile) : _sendCode();
  }

  @override
  Widget build(BuildContext context) {
    if (_welcome case final account?) {
      return BonusReveal(account, onDone: () => ref.read(authProvider.notifier).enter(account));
    }
    final login = widget.mode == SignUpMode.login;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: Scaffold(
        backgroundColor: BakkoColors.card,
        body: StepScaffold(
          key: ValueKey(_step),
          progress: _order.indexOf(_step) + 1,
          total: _order.length,
          onBack: _back,
          child: switch (_step) {
            SignUpStep.name => NameStep(
                name: _name,
                referral: _referral,
                login: login,
                onNext: () => _go(login ? SignUpStep.quarter : SignUpStep.phone),
              ),
            SignUpStep.phone => PhoneStep(
                phone: _phone,
                firstName: login ? null : _name.text.trim(),
                expired: widget.expired,
                busy: _busy,
                error: _error,
                onNext: login ? _sendCode : () => _go(SignUpStep.quarter),
              ),
            SignUpStep.quarter => QuarterStep(selected: _quarter, busy: _busy, error: _error, onPick: _pickQuarter),
            SignUpStep.otp => SecureScreen(
                child: OtpStep(phone: _phone.text, code: _code, busy: _busy, error: _error, wait: _wait, onComplete: _verify, onResend: _sendCode),
              ),
          },
        ),
      ),
    );
  }
}
