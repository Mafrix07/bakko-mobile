import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/network/app_exception.dart';
import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../catalog/catalog.dart';
import '../catalog/catalog_controller.dart';
import 'amount_screen.dart';
import 'qr_payload.dart';
import 'widgets/code_sheet.dart';
import 'widgets/scan_frame.dart';
import 'widgets/scan_texts.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  // QR seulement, 4 images par seconde au plus, sans copie d'image : ménage les petits téléphones.
  final _camera = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _busy = false;
  Merchant? _found;
  String? _hint;
  Timer? _hintTimer;

  @override
  void dispose() {
    _hintTimer?.cancel();
    unawaited(_camera.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_busy || capture.barcodes.isEmpty) return;
    final qr = capture.barcodes.map((b) => QrPayload.tryParse(b.rawValue)).nonNulls.firstOrNull;
    if (qr == null) return _refuse(const AppException('invalid_qr').message);
    unawaited(_open(qr));
  }

  Future<void> _open(QrPayload qr) async {
    setState(() => _busy = true);
    try {
      final merchant = await ref.read(catalogProvider.notifier).fromQr(qr);
      if (mounted) await _enter(merchant);
    } catch (e) {
      if (mounted) _refuse(AppException.textOf(e));
    }
  }

  /// Explique, et laisse le temps de lire avant de scanner à nouveau.
  void _refuse(String text) {
    Haptic.error();
    setState(() {
      _busy = true;
      _hint = text;
    });
    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(milliseconds: 2500), () => setState(() {
          _busy = false;
          _hint = null;
        }));
  }

  /// Le cadre passe au vert avec le nom de la boutique, puis on demande le montant.
  Future<void> _enter(Merchant merchant) async {
    Haptic.success();
    setState(() {
      _busy = true;
      _found = merchant;
    });
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => AmountScreen(merchant: merchant)));
  }

  Future<void> _typeCode() async {
    _hintTimer?.cancel();
    setState(() {
      _busy = true; // la caméra n'ouvre rien pendant la saisie
      _hint = null;
    });
    final merchant = await showSheet<Merchant>(context, (_) => const CodeSheet());
    if (!mounted) return;
    if (merchant != null) return _enter(merchant);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: BakkoColors.ink,
        body: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(decoration: nightBox(0)),
            MobileScanner(
              controller: _camera,
              onDetect: _onDetect,
              placeholderBuilder: (_) => const SizedBox.shrink(),
              errorBuilder: (_, _) => const SizedBox.shrink(),
            ),
            const ColoredBox(color: Color(0x590F172A)),
            SafeArea(
              child: Column(
                children: [
                  const ScanTopBar(),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        child: Column(
                          spacing: 32,
                          children: [ScanFrame(camera: _camera, found: _found), ScanInstruction(hint: _hint)],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    child: BkButton('Taper le code à 4 chiffres', icon: LucideIcons.keyboard, variant: Bv.glass, onTap: _found == null ? _typeCode : null),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
