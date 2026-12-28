import 'package:flutter/material.dart';

import '../network/app_exception.dart';
import 'theme.dart';

void showError(BuildContext context, Object error) => showMessage(context, AppException.textOf(error));

void showMessage(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));

/// Bouton principal ; [busy] le bloque pendant l'envoi (pas de double demande).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({required this.label, required this.onPressed, this.busy = false, super.key});

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: busy ? null : onPressed,
        child: busy
            ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
            : Text(label, textAlign: TextAlign.center),
      );
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({required this.child, this.padding = const EdgeInsets.all(16), super.key});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(18)),
          border: Border.fromBorderSide(BorderSide(color: BakkoColors.line)),
        ),
        child: Padding(padding: padding, child: child),
      );
}

enum Tone { green, gold, danger, neutral }

class Pill extends StatelessWidget {
  const Pill(this.label, {this.tone = Tone.neutral, super.key});

  final String label;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      Tone.green => (BakkoColors.greenSoft, BakkoColors.greenInk),
      Tone.gold => (BakkoColors.goldSoft, BakkoColors.goldInk),
      Tone.danger => (BakkoColors.dangerSoft, BakkoColors.danger),
      Tone.neutral => (BakkoColors.surface, BakkoColors.muted),
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: background, borderRadius: const BorderRadius.all(Radius.circular(99))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(label, style: TextStyle(color: foreground, fontSize: 12, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class ErrorPanel extends StatelessWidget {
  const ErrorPanel({required this.message, required this.onRetry, this.secondary, super.key});

  final String message;
  final VoidCallback onRetry;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 40, color: BakkoColors.muted),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
              ?secondary,
            ],
          ),
        ),
      );
}

/// Clavier numérique dessiné par l'app : le clavier du téléphone ne s'ouvre pas, et n'apprend
/// donc ni montant ni code. Touches : '0'…'9', [extra], 'del'.
class Keypad extends StatelessWidget {
  const Keypad({required this.onKey, this.extra, super.key});

  final ValueChanged<String> onKey;
  final String? extra;

  @override
  Widget build(BuildContext context) {
    final rows = [
      const ['1', '2', '3'],
      const ['4', '5', '6'],
      const ['7', '8', '9'],
      [extra ?? '', '0', 'del'],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in rows)
          Row(
            children: [
              for (final key in row)
                Expanded(
                  child: key.isEmpty
                      ? const SizedBox(height: 56)
                      : Padding(
                          padding: const EdgeInsets.all(3),
                          child: Material(
                            color: BakkoColors.surface,
                            borderRadius: const BorderRadius.all(Radius.circular(14)),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => onKey(key),
                              child: SizedBox(
                                height: 50,
                                child: Center(
                                  child: key == 'del'
                                      ? const Icon(Icons.backspace_outlined, semanticLabel: 'Effacer')
                                      : Text(key, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w600)),
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
            ],
          ),
      ],
    );
  }
}
