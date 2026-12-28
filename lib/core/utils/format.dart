/// 2500 → « 2 500 F » (espaces insécables).
String money(int amount) {
  final digits = amount.abs().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}\u00a0');
  return '${amount < 0 ? '−' : ''}$digits\u00a0F';
}

final _togo = RegExp(r'^(?:228)?([79]\d{7})$');

/// Numéro local à 8 chiffres, ou null (même règle que bakko-api).
String? togoPhone(String raw) => _togo.firstMatch(raw.replaceAll(RegExp(r'\D'), ''))?.group(1);

/// 90000001 → « 90 00 00 01 ».
String prettyPhone(String raw) {
  final local = togoPhone(raw);
  return local == null ? raw : local.replaceAllMapped(RegExp(r'(\d{2})(?=\d)'), (m) => '${m[1]}\u00a0');
}

String shortDate(DateTime date) {
  final d = date.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)} à ${two(d.hour)}:${two(d.minute)}';
}
