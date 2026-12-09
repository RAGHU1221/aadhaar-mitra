import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:aadhaar_mitra/centers.dart';
import 'package:aadhaar_mitra/query_engine.dart';

void main() {
  final e = QueryEngine.fromJson(File('assets/data/aadhaar_docs.json').readAsStringSync());
  Iterable<String> ids(Answer a) => a.groups.expand((g) => g.items).map((i) => i.id);

  test('name change lists photo-ID documents only', () {
    final a = e.ask('name change ku enna documents venum');
    expect(a.found, isTrue);
    expect(ids(a), containsAll(['passport', 'marriage_cert', 'gazette']));
    expect(ids(a), isNot(contains('electricity')));
  });

  test('forService matches the typed question', () {
    expect(ids(e.forService('name')), ids(e.ask('name change')));
  });

  test('tamil address query lists address proofs', () {
    final a = e.ask('முகவரி மாற்ற என்ன ஆவணங்கள் வேண்டும்', lang: 'ta');
    expect(ids(a), contains('electricity'));
    expect(ids(a), isNot(contains('dl')));
  });

  test('driving licence is identity proof only', () {
    final a = e.ask('driving licence address proof ku chellumaa');
    expect(a.checks.map((c) => c.ok).toList(), [true, false, false, false]);
  });

  test('PAN card is not in the UIDAI list', () {
    expect(e.ask('pan card address proof aaguma').groups, isEmpty);
  });

  test('child DOB update shows birth certificate rule first', () {
    expect(e.ask('dob change age 8').rules.first, contains('Birth Certificate'));
  });

  test('new aadhaar without age asks for age group', () {
    expect(e.ask('new aadhaar venum').chips.length, 3);
  });

  test('Aadhaar number is stripped', () {
    expect(e.ask('1234 5678 9012 name change').rules.first, contains('removed'));
  });

  test('center open-now respects days and hours', () {
    final b = CenterBook.fromJson(File('assets/data/centers.json').readAsStringSync());
    final c = b.centers.first; // Mon-Sat 10:00-17:00
    expect(c.isOpenAt(DateTime(2026, 12, 1, 11, 0)), isTrue); // Tuesday
    expect(c.isOpenAt(DateTime(2026, 12, 6, 11, 0)), isFalse); // Sunday
    expect(c.isOpenAt(DateTime(2026, 12, 1, 18, 0)), isFalse);
    expect(b.filter(district: 'Kancheepuram').length, 1);
  });
}
