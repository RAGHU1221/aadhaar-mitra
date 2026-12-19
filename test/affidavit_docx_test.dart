import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:aadhaar_mitra/affidavit.dart';
import 'package:aadhaar_mitra/affidavit_docx.dart';

void main() {
  final spec = Affidavit.build(
    'D',
    oldName: 'Amisha Patel',
    newName: 'Amisha Singh',
    minor: false,
    values: {
      'name': 'Amisha Singh',
      'addr': 'Flat 4 & 5, Main Road',
      'place': 'Chengalpattu',
    },
  );

  test('the Word file is a zip with the three required parts', () {
    final b = buildAffidavitDocx(spec);
    expect(b.sublist(0, 4), [0x50, 0x4B, 0x03, 0x04]);
    final text = latin1.decode(b);
    for (final name in [
      '[Content_Types].xml',
      '_rels/.rels',
      'word/document.xml',
    ]) {
      expect(text, contains(name));
    }
    // end-of-central-directory record is the last 22 bytes
    expect(b.sublist(b.length - 22, b.length - 18), [0x50, 0x4B, 0x05, 0x06]);
  });

  test('the first paragraph leaves room for the stamp', () {
    expect(documentXml(spec, 5), contains('w:before="1418"'));
    expect(documentXml(spec, 2.5), contains('w:before="0"'));
    expect(documentXml(spec, 7), contains('w:before="2552"'));
  });

  test('text is XML-escaped and the annexure content is present', () {
    final xml = documentXml(spec, 5);
    expect(xml, contains('FLAT 4 &amp; 5, MAIN ROAD'));
    expect(xml, contains('AFFIDAVIT'));
    expect(xml, contains('Annexure D'));
    expect(xml, contains('Verified at Chengalpattu'));
    expect(xml.contains('stamp paper'), isFalse);
  });

  test(
    'date-of-birth forms get a right-aligned signature row with the date',
    () {
      final i = Affidavit.buildDob(
        'I',
        oldDob: DateTime(1995, 1, 1),
        newDob: DateTime(1992, 8, 14),
        updatedBefore: false,
        values: {'date': '2026-12-10'},
      );
      final xml = documentXml(i, 5);
      expect(xml, contains('Date: 10/12/2026'));
      expect(xml, contains('w:tab w:val="right"'));
      expect(xml, contains('w:ind w:left="1134" w:hanging="567"'));
    },
  );
}
