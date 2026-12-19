import 'dart:math' as math;

import 'package:flutter/services.dart';

/// Forces CAPITAL letters while typing (Aadhaar records names in block letters).
class UpperCaseFormatter extends TextInputFormatter {
  const UpperCaseFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final up = newValue.text.toUpperCase();
    if (up == newValue.text) return newValue;
    final o = newValue.selection.extentOffset;
    return TextEditingValue(
      text: up,
      selection: TextSelection.collapsed(
        offset: o < 0 ? up.length : math.min(o, up.length),
      ),
    );
  }
}

/// Capitalises the first letter of every word while typing (places, document names).
class TitleCaseFormatter extends TextInputFormatter {
  const TitleCaseFormatter();

  static String apply(String text) {
    final b = StringBuffer();
    var start = true;
    for (final r in text.runes) {
      final ch = String.fromCharCode(r);
      b.write(start ? ch.toUpperCase() : ch);
      start = ch == ' ' || ch == '/' || ch == '-';
    }
    return b.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final t = apply(newValue.text);
    if (t == newValue.text) return newValue;
    final o = newValue.selection.extentOffset;
    return TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(
        offset: o < 0 ? t.length : math.min(o, t.length),
      ),
    );
  }
}
