/// 2500 → « 2 500 F » (espaces insécables).
String money(int amount) => '${number(amount)}\u00a0F';

String number(int amount) {
  final digits = amount.abs().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}\u00a0');
  return '${amount < 0 ? '−' : ''}$digits';
}

/// Arrondi au franc inférieur : on ne promet jamais plus que ce qu'on reverse.
int cashbackOf(int amount, int rate) => amount * rate ~/ 100;

final _togo = RegExp(r'^(?:228)?([79]\d{7})$');

/// Numéro local à 8 chiffres, ou null (même règle que bakko-api).
String? togoPhone(String raw) => _togo.firstMatch(raw.replaceAll(RegExp(r'\D'), ''))?.group(1);

/// 90000001 → « 90 00 00 01 ». Marche aussi pendant la saisie.
String prettyPhone(String raw) {
  final local = togoPhone(raw) ?? raw.replaceAll(RegExp(r'\D'), '');
  return local.replaceAllMapped(RegExp(r'(\d{2})(?=\d)'), (m) => '${m[1]}\u00a0');
}

String _two(int n) => n.toString().padLeft(2, '0');

String shortDate(DateTime date) {
  final d = date.toLocal();
  return '${_two(d.day)}/${_two(d.month)} à ${_two(d.hour)}:${_two(d.minute)}';
}

String clock(DateTime date) {
  final d = date.toLocal();
  return '${_two(d.hour)}:${_two(d.minute)}';
}

const _days = ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'];
const _months = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];
const _shortMonths = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];

/// « Aujourd'hui », « Hier », « Lundi 28 décembre ».
String dayLabel(DateTime date, {DateTime? now}) {
  final d = date.toLocal();
  final today = (now ?? DateTime.now()).toLocal();
  final gap = DateTime.utc(today.year, today.month, today.day).difference(DateTime.utc(d.year, d.month, d.day)).inDays;
  if (gap == 0) return 'Aujourd\'hui';
  if (gap == 1) return 'Hier';
  final day = _days[d.weekday - 1];
  return '${day[0].toUpperCase()}${day.substring(1)} ${d.day} ${_months[d.month - 1]}';
}

String timeAgo(DateTime date, {DateTime? now}) {
  final s = (now ?? DateTime.now()).difference(date).inSeconds;
  if (s < 45) return 'à l\'instant';
  if (s < 3600) return 'il y a ${(s / 60).round()} min';
  if (s < 86400) return 'il y a ${(s / 3600).round()} h';
  final days = (s / 86400).round();
  if (days == 1) return 'hier';
  if (days == 2) return 'avant-hier';
  if (days <= 7) return 'il y a $days jours';
  final d = date.toLocal();
  return '${d.day} ${_shortMonths[d.month - 1]}';
}

String greeting([DateTime? now]) => switch ((now ?? DateTime.now()).hour) {
      < 5 => 'Bonne nuit',
      < 12 => 'Bonjour',
      < 18 => 'Bon après-midi',
      _ => 'Bonsoir',
    };
