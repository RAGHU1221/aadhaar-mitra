import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:aadhaar_mitra/name_engine.dart';
import 'package:aadhaar_mitra/query_engine.dart';

void main() {
  void expectMinor(String o, String n, String sub) {
    final r = NameClassifier.classify(o, n);
    expect(r.code, 'minor', reason: '$o -> $n');
    expect(r.subs, contains(sub), reason: '$o -> $n');
  }

  void expectCode(String o, String n, String code) =>
      expect(NameClassifier.classify(o, n).code, code, reason: '$o -> $n');

  test('SOP examples: initials and abbreviations (a)', () {
    expectMinor('T R D Prasad', 'Tadi Rama Durga Prasad', 'a');
    expectMinor('Mohd', 'Md', 'a');
    expectMinor('CA Tirkey', 'Cornelius Ajas Tirkey', 'a');
    expectMinor('Ram Mohan Naidu', 'RM Naidu', 'a');
    expectMinor('RM Naidu', 'R M Naidu', 'a');
    expectMinor('K Raghu', 'Kannan Raghu', 'a');
  });

  test('SOP examples: middle or last name added / removed (b)', () {
    expectMinor('Himanshu Gupta', 'Himanshu Chandra Gupta', 'b');
    expectMinor('Himanshu Chandra Gupta', 'Himanshu Gupta', 'b');
    expectMinor('Lakshmi Jyoti Swaroopini', 'Jyoti Swaroopini', 'b');
    expectMinor('Vishu Kumar', 'Vishu', 'b');
  });

  test('SOP examples: order (c) and spelling (d)', () {
    expectMinor('Divakar Anand', 'Anand Divakar', 'c');
    expectMinor('Ram', 'Rama', 'd');
    expectMinor('Sitaram', 'Sita Ram', 'd');
    expectMinor('Somya', 'Saumya', 'd');
    expectMinor('Pooja Singh', 'Puja Singh', 'd');
    expectMinor('Sanjeev Kumar', 'Sanjiv Kumar', 'd');
    expectMinor('Velayutham', 'Velayudham', 'd');
    expectMinor('Chidambaram', 'Sidambaram', 'd');
    expectMinor('Dhanalakshmi', 'Thanalakshmi', 'd');
  });

  test('SOP examples: capitals, dots, urf, prefixes, baby of', () {
    expect(NameClassifier.classify('RaMesh', 'Ramesh').subs, ['l']);
    expect(NameClassifier.classify('R.V.N Srinivas', 'RVN Srinivas').subs, [
      'm',
    ]);
    expect(NameClassifier.classify('R.P. Singh', 'R P Singh').subs, ['m']);
    expectCode('Jagdish Singh urf Jagga', 'Jagdish Singh', 'alias');
    expectCode('Dr Ramesh Kumar', 'Ramesh Kumar', 'prefix');
    expectCode('Lt Col Ajay Singh', 'Ajay Singh', 'prefix');
    expectCode('Baby of Sudha', 'Ritu Kumar', 'baby');
  });

  test('SOP examples: major change and surname change', () {
    expectCode('Ram Gupta', 'Shyam Gupta', 'major');
    expectCode('Amisha Patel', 'Ameesha Kumar Singh', 'major');
    expectCode('Amisha Patel', 'Amisha Singh', 'surname');
    expectCode('RAMESH', 'Ramesh', 'same');
    expectCode('K Raghu', 'S Raghu', 'unsure');
  });

  final e = QueryEngine.fromJson(
    File('assets/data/aadhaar_docs.json').readAsStringSync(),
  );
  final ne = NameEngine(e);
  Iterable<String> ids(Answer a) =>
      a.groups.expand((g) => g.items).map((i) => i.id);

  test('major change needs only the Gazette Notification', () {
    final a = ne.answer('Ram Gupta', 'Shyam Gupta', minor: false);
    expect(ids(a).toList(), ['gazette']);
  });

  test('marriage reason gives Annexure D plus PoI', () {
    final a = ne.answer(
      'Amisha Patel',
      'Amisha Singh',
      minor: false,
      reason: 'h',
    );
    expect(ids(a), containsAll(['affD', 'passport']));
  });

  test('alias removal: adult Annexure E, minor Annexure F plus PoR', () {
    expect(ids(ne.answer('A urf B', 'A', minor: false)), contains('affE'));
    final m = ne.answer('A urf B', 'A', minor: true);
    expect(ids(m), containsAll(['affF', 'birth_cert']));
  });

  test('capital letters fix needs no document', () {
    expect(ne.answer('RaMesh', 'Ramesh', minor: false).groups, isEmpty);
  });

  test('minor change in Tamil works', () {
    final a = ne.answer('K RAGHU', 'KANNAN RAGHU', minor: false, lang: 'ta');
    expect(a.title, 'சிறிய பெயர் மாற்றம்');
    expect(ids(a), contains('passport'));
  });

  test('adding a middle name also shows the marriage route (Annexure D)', () {
    final a = ne.answer('Gita Rai', 'Gita Siddharth Rai', minor: false);
    expect(ids(a), containsAll(['passport', 'affD']));
  });

  test('spelling-only change also shows the Major Name Change route', () {
    final a = ne.answer('Ram', 'Rama', minor: false);
    expect(ids(a), containsAll(['passport', 'gazette']));
  });

  test('initial replaced by another initial shows both routes', () {
    final a = ne.answer('K Raghu', 'S Raghu', minor: false);
    expect(ids(a), containsAll(['passport', 'gazette']));
  });

  test('special-case documents are kept in their own group', () {
    final a = e.forService('name');
    expect(a.groups.first.items.map((i) => i.id), isNot(contains('pid')));
    expect(
      a.groups.last.items.map((i) => i.id),
      containsAll(['pid', 'cert_dcpo']),
    );
  });

  test('every name answer carries the twice-in-a-lifetime limit', () {
    final a = ne.answer('Ram Gupta', 'Shyam Gupta', minor: false);
    expect(a.rules.first, contains('twice'));
  });
}
