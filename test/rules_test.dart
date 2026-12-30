import 'package:bakko_mobile/core/config/env.dart';
import 'package:bakko_mobile/core/utils/format.dart';
import 'package:bakko_mobile/core/utils/uuid.dart';
import 'package:bakko_mobile/features/scan/qr_payload.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QR', () {
    const sig = 'AbCdEf0123456789_-';
    test('format exact accepté', () {
      final qr = QrPayload.tryParse('bakko://scan?m=tonton&c=2048&s=$sig')!;
      expect((qr.merchantId, qr.code, qr.signature), ('tonton', '2048', sig));
    });
    // Chevalets imprimés par la PWA : lien ou code seul, sans signature.
    for (final raw in ['https://www.bakko.win/s/2048', 'http://localhost:5180/s/2048', 'BAKKO:2048', '2048']) {
      test('chevalet accepté : $raw', () {
        final qr = QrPayload.tryParse(raw)!;
        expect((qr.merchantId, qr.code, qr.signature), (null, '2048', null));
      });
    }
    for (final raw in <String?>[
      null,
      '',
      '204',
      '20481',
      '٢٠٤٨',
      'https://bakko.win/s/20481',
      'https://bakko.win/s/2048/admin',
      'https://bakko.win/boutique/2048',
      'javascript:https://bakko.win/s/2048',
      'https://evil.tld/?u=bakko://scan?m=tonton&c=2048&s=$sig',
      'BAKKO://scan?m=tonton&c=2048&s=$sig',
      ' bakko://scan?m=tonton&c=2048&s=$sig',
      'bakko://scan?m=tonton&c=2048&s=$sig\n',
      'bakko://scan?m=tonton&c=2048',
      'bakko://scan?m=tonton&c=2048&s=',
      'bakko://scan?m=tonton&c=20481&s=$sig',
      'bakko://scan?m=tonton&c=٢٠٤٨&s=$sig',
      'bakko://scan?m=tonton&c=2048&s=$sig&x=1',
      'bakko://scan?m=tonton&c=2048&c=3001&s=$sig',
      'bakko://scan?m=../admin&c=2048&s=$sig',
      'bakko://scan?m=ton%20ton&c=2048&s=$sig',
      'bakko://user@scan?m=tonton&c=2048&s=$sig',
      'bakko://scan?m=tonton&c=2048&s=${'a' * 5000}',
    ]) {
      final shown = raw == null || raw.length < 80 ? raw : '${raw.substring(0, 80)}…';
      test('refusé : $shown', () => expect(QrPayload.tryParse(raw), isNull));
    }
  });

  test('configuration : HTTPS exigé en release, valeurs vérifiées', () {
    String? check(String url, {bool release = true, String prefix = 'm-3f9a1c2e', String pins = ''}) =>
        Env.validate(apiUrl: url, merchantPrefix: prefix, pins: pins, release: release);
    expect(check('https://api.bakko.win'), isNull);
    expect(check('http://api.bakko.win'), isNotNull);
    expect(check('http://127.0.0.1:8000', release: false), isNull);
    expect(check(''), isNotNull);
    expect(check('https://a:b@api.bakko.win'), isNotNull);
    expect(check('https://api.bakko.win', prefix: '../x'), isNotNull);
    expect(check('https://api.bakko.win', pins: 'abc'), isNotNull);
    expect(check('https://api.bakko.win', pins: List.filled(32, 'AB').join(':')), isNull);
    expect(Env.normalizeApiBase('https://x.tld/'), 'https://x.tld/api/v1/');
    expect(Env.normalizeApiBase('https://x.tld/api/v1'), 'https://x.tld/api/v1/');
  });

  test('uuid v4, montants, numéros', () {
    final v4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
    final ids = {for (var i = 0; i < 1000; i++) uuidV4()};
    expect(ids, hasLength(1000));
    expect(ids.every(v4.hasMatch), isTrue);
    expect(money(1234567), '1\u00a0234\u00a0567\u00a0F');
    expect(money(-200), '−200\u00a0F');
    expect(money(100), '100\u00a0F');
    expect(togoPhone('+228 90 00 00 01'), '90000001');
    expect(togoPhone('20 00 00 01'), isNull);
    expect(prettyPhone('22890000001'), '90\u00a000\u00a000\u00a001');
  });
}
