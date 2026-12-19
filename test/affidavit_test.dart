import 'package:flutter_test/flutter_test.dart';
import 'package:aadhaar_mitra/affidavit.dart';

void main() {
  test('Annexure B is prefilled with the old and new names', () {
    final a = Affidavit.build(
      'B',
      oldName: 'RAMSH KUMAR',
      newName: 'RAMESH KUMAR',
      minor: false,
    );
    expect(a.annexure, contains('Annexure B'));
    expect(a.items[1], contains('RAMESH KUMAR'));
    expect(a.items[2], contains('recorded in Aadhaar as RAMSH KUMAR'));
    expect(a.nonEnglish, isFalse);
  });

  test('Annexure E splits the urf name and names the one being dropped', () {
    final a = Affidavit.build(
      'E',
      oldName: 'Jagdish Singh urf Jagga',
      newName: 'Jagdish Singh',
      minor: false,
    );
    expect(a.items[1], contains('Jagdish Singh urf or alias Jagga'));
    expect(a.items[2], contains('retain the name JAGDISH SINGH'));
    expect(a.items[2], contains('discontinue the use of Jagga'));
  });

  test('minor forms are made by the parent or guardian', () {
    for (final l in ['C', 'F']) {
      final a = Affidavit.build(
        l,
        oldName: 'A urf B',
        newName: 'A',
        minor: true,
      );
      expect(a.opening, contains('father/mother/legal guardian'));
    }
  });

  test('names in other scripts are left blank and flagged', () {
    final a = Affidavit.build(
      'B',
      oldName: 'ரகு',
      newName: 'RAGHU',
      minor: false,
    );
    expect(a.nonEnglish, isTrue);
    expect(a.items[2], contains('____'));
  });

  test('stamp-paper layout: no instruction line printed, Rs. 10 kept as a note, plain ASCII-safe text', () {
    for (final l in ['B', 'C', 'D', 'E', 'F']) {
      final a = Affidavit.build(
        l,
        oldName: 'OLD NAME',
        newName: 'NEW NAME',
        minor: l == 'C' || l == 'F',
      );
      expect(
        a.subtitle.join(' ').toLowerCase().contains('stamp paper'),
        isFalse,
      );
      expect(a.stampNote, contains('Rs. 10'));
      final all = [a.opening, ...a.items, a.verification, a.footer].join(' ');
      expect(all.runes.every((r) => r < 256), isTrue, reason: 'Annexure $l');
    }
  });

  test('typed details fill every blank of Annexure B', () {
    final a = Affidavit.build(
      'B',
      oldName: 'RAMSH KUMAR',
      newName: 'RAMESH KUMAR',
      minor: false,
      values: {
        'name': 'RAMESH KUMAR',
        'rel': 'S/o',
        'relName': 'MOHAN KUMAR',
        'addr': '12 Main Road,\nChengalpattu',
        'aadhaar': '123456789012',
        'place': 'Chengalpattu',
        'date': '2026-12-10',
      },
    );
    expect(
      a.opening,
      contains(
        'I, Shri/Smt./Ms. RAMESH KUMAR, S/o MOHAN KUMAR, resident of 12 MAIN ROAD, CHENGALPATTU',
      ),
    );
    expect(a.items[0], contains('1234 5678 9012'));
    expect(
      a.verification,
      contains('Verified at Chengalpattu on this 10 day of December 2026'),
    );
    expect(a.opening.contains('____'), isFalse);
  });

  test('an incomplete Aadhaar number stays a blank line', () {
    final a = Affidavit.build(
      'B',
      oldName: 'A',
      newName: 'B',
      minor: false,
      values: {'aadhaar': '1234'},
    );
    expect(a.items[0], contains('____'));
  });

  test('Annexure D uses the chosen reason, dates and surnames', () {
    final a = Affidavit.build(
      'D',
      oldName: 'Amisha Patel',
      newName: 'Amisha Singh',
      minor: false,
      values: {
        'name': 'Amisha Singh',
        'dOf': 'Ramesh Patel',
        'wOf': 'Karan Singh',
        'addr': 'Chennai',
        'eventType': 'marriage',
        'eventDate': '2024-02-14',
        'oldSurname': 'Patel',
        'newSurname': 'Singh',
      },
    );
    expect(a.opening, contains('D/o RAMESH PATEL, W/o KARAN SINGH'));
    expect(a.items[1], contains('prior to marriage was Amisha Patel'));
    expect(a.items[2], contains('my marriage solemnized on 14/02/2024'));
    expect(
      a.items[3],
      contains(
        'replacing my earlier surname PATEL with my present surname SINGH',
      ),
    );
    expect(a.items[5], contains('solely on account of marriage'));
  });

  test('minor forms use the chosen role and the minor\'s own details', () {
    final a = Affidavit.build(
      'C',
      oldName: 'RAMSH',
      newName: 'RAMESH',
      minor: true,
      values: {
        'name': 'MOHAN',
        'role': 'mother',
        'minorName': 'RAMESH',
        'minorAadhaar': '999988887777',
      },
    );
    expect(a.opening, contains('being the mother of minor RAMESH'));
    expect(a.items[0], contains('9999 8888 7777'));
  });

  test('date-of-birth forms use the typed document, times and dates', () {
    final a = Affidavit.buildDob(
      'I',
      oldDob: DateTime(1995, 1, 1),
      newDob: DateTime(1992, 8, 14),
      updatedBefore: false,
      values: {
        'name': 'RAMESH',
        'rel': 'S/o',
        'relName': 'MOHAN',
        'addr': 'Chennai',
        'aadhaar': '123456789012',
        'basisDoc': 'Birth Certificate',
        'times': 'never',
        'proofDoc': 'Corrected Birth Certificate',
        'date': '2026-12-10',
      },
    );
    expect(
      a.opening,
      contains(
        'I, RAMESH S/o MOHAN, resident of CHENNAI holding Aadhaar number 1234 5678 9012',
      ),
    );
    expect(a.romanItems[2], contains('based on Birth Certificate document'));
    expect(
      a.romanItems[5],
      contains('submitting Corrected Birth Certificate as proof'),
    );
    expect(a.dateText, '10/12/2026');
    final ii = Affidavit.buildDob(
      'II',
      oldDob: DateTime(1995, 1, 1),
      newDob: DateTime(1992, 8, 14),
      updatedBefore: false,
      values: {
        'docName': 'SSLC Marksheet',
        'docNo': 'A123',
        'docDate': '2010-05-20',
        'eid': '1234',
        'lost': 'lost',
      },
    );
    expect(
      ii.romanItems[1],
      contains('SSLC Marksheet, bearing number A123, dated 20/05/2010'),
    );
    expect(
      ii.romanItems[3],
      'That I do not have possession of earlier submitted proof of date of birth document.',
    );
  });

  test('every annexure has a field list with the key details', () {
    for (final l in [
      'B',
      'C',
      'D',
      'E',
      'F',
      'I',
      'IA',
      'II',
      'IIA',
      'III',
      'IIIA',
    ]) {
      final keys = AffidavitFields.forLetter(l).map((f) => f.key).toList();
      expect(keys, contains('name'), reason: l);
      expect(keys, contains('addr'), reason: l);
      expect(keys, contains('date'), reason: l);
    }
    expect(
      AffidavitFields.forLetter('C').map((f) => f.key),
      contains('minorAadhaar'),
    );
    expect(
      AffidavitFields.forLetter('IIA').map((f) => f.key),
      containsAll(['eid', 'docNo', 'lost']),
    );
    expect(
      AffidavitFields.forLetter('E').map((f) => f.key),
      contains('aadhaar'),
    );
  });

  test('prefill uses the checked names and dates', () {
    expect(AffidavitFields.prefillName('B', 'RAMSH', 'RAMESH'), {
      'name': 'RAMESH',
    });
    expect(AffidavitFields.prefillName('C', 'RAMSH', 'RAMESH'), {
      'minorName': 'RAMESH',
    });
    expect(AffidavitFields.prefillName('D', 'Amisha Patel', 'Amisha Singh'), {
      'name': 'AMISHA SINGH',
      'oldSurname': 'PATEL',
      'newSurname': 'SINGH',
    });
    expect(
      AffidavitFields.prefillDob('I', updatedBefore: false, status: 'bc'),
      {'times': 'never', 'basisDoc': 'Birth Certificate'},
    );
  });

  test('names, address and numbers are written in CAPITAL letters', () {
    final a = Affidavit.build(
      'B',
      oldName: 'RaMesh kumar',
      newName: 'ramesh kumar',
      minor: false,
      values: {
        'name': 'ramesh kumar',
        'relName': 'mohan',
        'addr': 'chengalpattu',
      },
    );
    expect(
      a.opening,
      contains('RAMESH KUMAR, S/o, D/o, W/o MOHAN, resident of CHENGALPATTU'),
    );
    expect(a.items[1], contains('my correct name is RAMESH KUMAR'));
    expect(
      a.items[2],
      contains('recorded in Aadhaar as RaMesh kumar'),
    ); // the old name stays exactly as typed
  });

  test('the stamp note is empty for the self-declaration (Annexure II)', () {
    final a = Affidavit.buildDob(
      'II',
      oldDob: DateTime(2000, 1, 1),
      newDob: DateTime(2001, 1, 1),
      updatedBefore: false,
    );
    expect(a.stampNote, isEmpty);
    final i = Affidavit.buildDob(
      'I',
      oldDob: DateTime(2000, 1, 1),
      newDob: DateTime(2001, 1, 1),
      updatedBefore: false,
    );
    expect(i.stampNote, contains('Rs. 10'));
    expect(i.subtitle.join(' ').toLowerCase().contains('stamp paper'), isFalse);
  });
}
