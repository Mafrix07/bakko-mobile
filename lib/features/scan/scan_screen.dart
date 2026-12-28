import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/network/app_exception.dart';
import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../catalog/catalog.dart';
import '../catalog/catalog_controller.dart';
import 'amount_screen.dart';
import 'qr_payload.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  // QR seulement, 4 images par seconde au plus, sans copie d'image : ménage les petits téléphones.
  final _camera = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _busy = false;
  String? _hint;
  Timer? _hintTimer;

  @override
  void dispose() {
    _hintTimer?.cancel();
    unawaited(_camera.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_busy) return;
    final qr = capture.barcodes.map((b) => QrPayload.tryParse(b.rawValue)).nonNulls.firstOrNull;
    if (qr == null) {
      if (capture.barcodes.isNotEmpty) _showHint(const AppException('invalid_qr').message);
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    unawaited(_open(() => ref.read(catalogProvider.notifier).fromQr(qr)));
  }

  void _showHint(String text) {
    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(seconds: 3), () => setState(() => _hint = null));
    if (_hint != text) setState(() => _hint = text);
  }

  Future<void> _open(Future<Merchant> Function() find) async {
    setState(() => _busy = true);
    try {
      final merchant = await find();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => AmountScreen(merchant: merchant)));
    } catch (e) {
      if (!mounted) return;
      _showHint(AppException.textOf(e));
      setState(() => _busy = false);
    }
  }

  Future<void> _typeCode() async {
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => const _CodeSheet(),
    );
    if (code != null && mounted) await _open(() => ref.read(catalogProvider.notifier).fromCode(code));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: BakkoColors.ink,
        appBar: AppBar(
          backgroundColor: BakkoColors.ink,
          foregroundColor: Colors.white,
          title: const Text('Scanner le QR Bakko', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.all(Radius.circular(28)),
                        child: MobileScanner(
                          controller: _camera,
                          onDetect: _onDetect,
                          placeholderBuilder: (_) => const _CameraMessage('On allume la caméra…'),
                          errorBuilder: (_, error) => _CameraMessage(
                            error.errorCode == MobileScannerErrorCode.permissionDenied
                                ? 'Caméra non autorisée. Tape le code du chevalet, ou autorise la caméra dans les réglages.'
                                : 'Caméra indisponible. Tape le code du chevalet à la place.',
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _hint ?? 'Vise le chevalet vert posé sur le comptoir, après avoir payé.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _hint == null ? Colors.white70 : BakkoColors.goldSoft, fontSize: 15),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: PrimaryButton(label: 'Taper le code à 4 chiffres', busy: _busy, onPressed: _typeCode),
              ),
            ],
          ),
        ),
      );
}

class _CameraMessage extends StatelessWidget {
  const _CameraMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: const Color(0xFF1E293B),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
          ),
        ),
      );
}

class _CodeSheet extends StatefulWidget {
  const _CodeSheet();

  @override
  State<_CodeSheet> createState() => _CodeSheetState();
}

class _CodeSheetState extends State<_CodeSheet> {
  String _code = '';

  void _press(String key) {
    if (key == 'del') {
      if (_code.isNotEmpty) setState(() => _code = _code.substring(0, _code.length - 1));
      return;
    }
    if (_code.length == 4) return;
    setState(() => _code += key);
    if (_code.length == 4) Navigator.pop(context, _code);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Code du chevalet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('Les 4 chiffres écrits sous le QR Bakko.', style: TextStyle(color: BakkoColors.muted)),
              const SizedBox(height: 20),
              Semantics(
                label: '${_code.length} chiffres sur 4',
                excludeSemantics: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 4; i++)
                      Container(
                        width: 56,
                        height: 60,
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i < _code.length ? BakkoColors.greenSoft : BakkoColors.surface,
                          borderRadius: const BorderRadius.all(Radius.circular(14)),
                          border: Border.all(color: i == _code.length ? BakkoColors.ink : BakkoColors.line, width: 2),
                        ),
                        child: Text(i < _code.length ? _code[i] : '', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Keypad(onKey: _press),
            ],
          ),
        ),
      );
}
