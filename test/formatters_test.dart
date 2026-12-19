import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aadhaar_mitra/formatters.dart';

void main() {
  const empty = TextEditingValue();

  test('UpperCaseFormatter makes typed text CAPITAL and keeps the cursor', () {
    final v = const UpperCaseFormatter().formatEditUpdate(
      empty,
      const TextEditingValue(
        text: 'ramesh kumar',
        selection: TextSelection.collapsed(offset: 12),
      ),
    );
    expect(v.text, 'RAMESH KUMAR');
    expect(v.selection.extentOffset, 12);
  });

  test('UpperCaseFormatter leaves Tamil letters alone', () {
    const t = TextEditingValue(
      text: 'ரகு',
      selection: TextSelection.collapsed(offset: 3),
    );
    expect(const UpperCaseFormatter().formatEditUpdate(empty, t).text, 'ரகு');
  });

  test('TitleCaseFormatter capitalises only the first letter of each word', () {
    expect(
      TitleCaseFormatter.apply('chengalpattu taluk office'),
      'Chengalpattu Taluk Office',
    );
    expect(TitleCaseFormatter.apply('sslc marksheet'), 'Sslc Marksheet');
    expect(TitleCaseFormatter.apply('SSLC mark sheet'), 'SSLC Mark Sheet');
  });
}
