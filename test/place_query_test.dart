import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:aadhaar_mitra/centers.dart';
import 'package:aadhaar_mitra/place_query.dart';

void main() {
  final book = CenterBook.fromJson(
    File('assets/data/centers.json').readAsStringSync(),
  );
  final places = PlaceQuery(book);

  test('pincode, village, district and combinations', () {
    final pin = places.find('603202')!;
    expect(pin.centers, isNotEmpty);
    expect(pin.centers.every((c) => c.pincode == '603202'), isTrue);
    expect(places.find('Guduvanchery')!.centers, isNotEmpty);
    expect(places.find('Chengalpattu, Guduvanchery')!.centers, isNotEmpty);
    final d = places.find('Madurai district aadhaar center list')!;
    expect(d.centers.length, book.search(district: 'Madurai').length);
    expect(places.find('மதுரை')!.centers.length, d.centers.length);
    expect(places.find('trichy')!.centers, isNotEmpty);
  });

  test('document questions are left to the documents list', () {
    for (final q in [
      'documents for name change',
      'address proof',
      'date of birth',
      'aadhaar',
    ]) {
      expect(places.find(q), isNull, reason: q);
    }
  });
}
