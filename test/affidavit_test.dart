import 'package:flutter_test/flutter_test.dart';
import 'package:aadhaar_mitra/affidavit.dart';

void main() {
  test('Annexure B is prefilled with the old and new names', () {
    final a = Affidavit.build('B', oldName: 'RAMSH KUMAR', newName: 'RAMESH KUMAR', minor: false);
    expect(a.annexure, contains('Annexure B'));
    expect(a.items[1], contains('RAMESH KUMAR'));
    expect(a.items[2], contains('recorded in Aadhaar as RAMSH KUMAR'));
    expect(a.nonEnglish, isFalse);
  });

  test('Annexure E splits the urf name and names the one being dropped', () {
    final a = Affidavit.build('E',
        oldName: 'Jagdish Singh urf Jagga', newName: 'Jagdish Singh', minor: false);
    expect(a.items[1], contains('Jagdish Singh urf or alias Jagga'));
    expect(a.items[2], contains('retain the name Jagdish Singh'));
    expect(a.items[2], contains('discontinue the use of Jagga'));
  });

  test('minor forms are made by the parent or guardian', () {
    for (final l in ['C', 'F']) {
      final a = Affidavit.build(l, oldName: 'A urf B', newName: 'A', minor: true);
      expect(a.opening, contains('father/mother/legal guardian'));
    }
  });

  test('names in other scripts are left blank and flagged', () {
    final a = Affidavit.build('B', oldName: 'ரகு', newName: 'RAGHU', minor: false);
    expect(a.nonEnglish, isTrue);
    expect(a.items[2], contains('____'));
  });

  test('all forms use Rs. 10 stamp paper wording and plain ASCII-safe text', () {
    for (final l in ['B', 'C', 'D', 'E', 'F']) {
      final a = Affidavit.build(l, oldName: 'OLD NAME', newName: 'NEW NAME', minor: l == 'C' || l == 'F');
      expect(a.subtitle.join(' '), contains('Rs. 10'));
      final all = [a.opening, ...a.items, a.verification, a.footer].join(' ');
      expect(all.runes.every((r) => r < 256), isTrue, reason: 'Annexure $l');
    }
  });
}
