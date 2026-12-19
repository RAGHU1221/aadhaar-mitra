import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:aadhaar_mitra/centers.dart';

void main() {
  final book = CenterBook.fromJson(
    File('assets/data/centers.json').readAsStringSync(),
  );
  int count(String d) =>
      book.districts.firstWhere((x) => x.nameEn == d).centers.length;

  test('all centers from the district Excel files are loaded', () {
    expect(book.districts.length, 38);
    expect(book.total, 2913);
    expect(book.asOf, '2026-12-17');
    expect(book.source, contains('Bhuvan'));
  });

  test(
    'a center listed under two village names is kept once and found by both',
    () {
      final a = book.search(query: 'koranattu karuppur');
      expect(a.length, 1);
      expect(a.first.name, 'Department of Post - Aadhaar Centre');
      expect(a.first.vtc, 'Kumbakonam / Koranattu Karuppur I');
      expect(
        book
            .search(
              district: 'Thanjavur',
              query: 'head office kumbakonam 612001',
            )
            .length,
        1,
      );
      // Palayamkottai ELCOT center is listed as "Palayamkottai / Palayankottai"; other centers
      // in the area use only one spelling, so narrow by name to pick out the dual-named one.
      for (final spelling in ['palayankottai', 'palayamkottai']) {
        final r = book
            .search(query: '$spelling collector office')
            .where((c) => c.kind == 'elcot')
            .toList();
        expect(r.length, 1, reason: spelling);
        expect(r.first.vtc, 'Palayamkottai / Palayankottai');
      }
    },
  );

  test('spelling variants are one district and no center appears twice', () {
    expect(count('Tirupattur'), 44);
    expect(count('Villupuram'), 70);
    expect(
      book.districts.any(
        (d) => d.nameEn == 'Tirupathur' || d.nameEn == 'Viluppuram',
      ),
      isFalse,
    );
    final keys = book.search().map(
      (c) => '${c.district}|${c.name}|${c.address}|${c.pincode}',
    );
    expect(keys.toSet().length, keys.length);
  });

  test('every district has a list and a Tamil name', () {
    expect(book.notAdded, isEmpty);
    expect(
      book.districts.every((d) => d.nameTa.isNotEmpty && d.nameTa != d.nameEn),
      isTrue,
    );
  });

  test('district and taluk filters', () {
    final r = book.search(district: 'Salem', taluk: 'Attur');
    expect(r, isNotEmpty);
    expect(r.every((c) => c.district == 'Salem' && c.taluk == 'Attur'), isTrue);
    expect(
      book.districts.firstWhere((d) => d.nameEn == 'Salem').taluks,
      contains('Attur'),
    );
  });

  test('search by pincode and by words', () {
    final byPin = book.search(query: '636112');
    expect(byPin, isNotEmpty);
    expect(
      byPin.every(
        (c) =>
            c.pincode == '636112' ||
            c.address.contains('636112') ||
            c.vtc.contains('636112'),
      ),
      isTrue,
    );
    final words = book.search(query: 'department post attur');
    expect(words, isNotEmpty);
    expect(words.every((c) => c.kind == 'post'), isTrue);
  });

  test('center types come from the name and cover every center', () {
    expect(AadhaarCenter.kindOf('Department of Post - Aadhaar Centre'), 'post');
    expect(AadhaarCenter.kindOf('CSC Bank BC -Aadhaar Centre'), 'csc');
    expect(
      AadhaarCenter.kindOf('ELCOT- Aadhar Seva Kendra-Aadhaar Centre'),
      'elcot',
    );
    expect(AadhaarCenter.kindOf('UIDAI - Aadhaar Seva Kendra'), 'uidai');
    expect(
      AadhaarCenter.kindOf('City Union Bank Limited-Aadhaar Centre'),
      'bank',
    );
    expect(AadhaarCenter.kindOf('BSNL- Aadhaar Centre'), 'other');
    final byKind = {
      for (final k in AadhaarCenter.kinds) k: book.search(kind: k).length,
    };
    expect(byKind.values.fold(0, (a, b) => a + b), book.total);
    expect(byKind['post'], 955);
    expect(byKind['uidai'], 28);
  });

  test('map query and copy text carry the full address', () {
    final c = book.search(district: 'Salem', taluk: 'Attur').first;
    expect(c.mapQuery, contains(c.pincode));
    expect(c.mapQuery, contains('Tamil Nadu'));
    expect(c.copyText, endsWith(' - ${c.pincode}'));
  });
}
