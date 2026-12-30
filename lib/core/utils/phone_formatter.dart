import 'package:flutter/services.dart';

import 'format.dart';

/// Numéro togolais espacé pendant la saisie : « 90 12 34 56 ».
class PhoneFormatter extends TextInputFormatter {
  const PhoneFormatter();

  static String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = _digits(newValue.text);
    var before = _digits(newValue.text.substring(0, newValue.selection.end.clamp(0, newValue.text.length))).length;
    if (digits.length > 8 && digits.startsWith('228')) {
      digits = digits.substring(3);
      before -= 3;
    }
    if (digits.length > 8) digits = digits.substring(0, 8);
    final text = prettyPhone(digits);
    // Le curseur reste après le même chiffre.
    var offset = 0;
    for (var seen = 0; offset < text.length && seen < before; offset++) {
      if (text[offset] != '\u00a0') seen++;
    }
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: offset));
  }
}
