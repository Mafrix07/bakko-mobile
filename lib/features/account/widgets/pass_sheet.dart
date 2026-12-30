import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/ui/theme.dart';
import '../../auth/account.dart';
import '../../referral/referral_screen.dart' show referralLink;

class PassSheet extends StatelessWidget {
  const PassSheet(this.account, {super.key});
  final Account account;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          children: [
            Text(account.founder ? 'Pass Membre Fondateur' : 'Pass Membre', style: ts(15, w: 600, c: BakkoColors.green)),
            Text(account.firstName ?? '', style: ts(26, w: 700)),
            const SizedBox(height: 18),
            PassQr(referralLink(account.referralCode)),
            const SizedBox(height: 18),
            Text(account.referralCode, style: ts(18, w: 700, c: BakkoColors.green).copyWith(fontFamily: 'monospace')),
            const SizedBox(height: 4),
            SizedBox(
              width: 260,
              child: Text('Fais scanner ce code à un ami pour l\'inviter sur Bakko.', textAlign: TextAlign.center, style: ts(13, c: Colors.white60)),
            ),
          ],
        ),
      );
}

class PassQr extends StatelessWidget {
  const PassQr(this.data, {super.key});
  final String data;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: QrImageView(
          data: data,
          size: 180,
          padding: EdgeInsets.zero,
          errorCorrectionLevel: QrErrorCorrectLevel.M,
          eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: BakkoColors.ink),
          dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: BakkoColors.ink),
        ),
      );
}
