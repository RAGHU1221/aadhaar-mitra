import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:aadhaar_mitra/affidavit.dart';
import 'package:aadhaar_mitra/dob_engine.dart';
import 'package:aadhaar_mitra/query_engine.dart';

void main() {
  final today = DateTime(2026, 12, 10);
  DobInput inp(
    DateTime o,
    DateTime n, {
    String res = 'resident',
    String status = 'unsure',
    bool upd = false,
    bool op = false,
    int? year,
  }) => DobInput(
    oldDob: o,
    newDob: n,
    today: today,
    residency: res,
    status: status,
    updatedBefore: upd,
    operatorError: op,
    enrolYear: year,
  );
  String code(DobInput i) => DobPlanner.plan(i).code;

  final child = [DateTime(2015, 5, 1), DateTime(2014, 3, 1)];
  final adult = [DateTime(1990, 1, 1), DateTime(1991, 1, 1)];

  test('route by age and how Aadhaar holds the date', () {
    expect(
      code(inp(child[0], child[1], status: 'declared')),
      'first_declared_child',
    );
    expect(
      code(inp(child[0], child[1], status: 'declared', res: 'nri')),
      'first_declared_nri_child',
    );
    expect(
      code(inp(adult[0], adult[1], status: 'declared')),
      'first_declared_adult',
    );
    expect(code(inp(adult[0], adult[1], status: 'bc')), 'first_bc');
    expect(code(inp(adult[0], adult[1], status: 'other')), 'first_other_adult');
    expect(code(inp(child[0], child[1], status: 'other')), 'first_other_child');
    expect(code(inp(adult[0], adult[1])), 'first_unsure');
  });

  test('later updates, operator error, foreigners, same and invalid dates', () {
    expect(code(inp(adult[0], adult[1], upd: true)), 'subsequent');
    expect(code(inp(adult[0], adult[1], op: true)), 'operator');
    expect(code(inp(adult[0], adult[1], res: 'foreign')), 'foreign_no');
    expect(
      code(inp(adult[0], adult[1], res: 'foreign', op: true)),
      'foreign_op',
    );
    expect(code(inp(adult[0], adult[0])), 'same');
    expect(code(inp(adult[0], DateTime(2030, 1, 1))), 'invalid');
  });

  test('cases 3 and 4: enrolled as a child but the new date makes the person too old', () {
    expect(
      code(inp(DateTime(2010, 6, 1), DateTime(2000, 1, 1), year: 2012)),
      'fraud3',
    );
    expect(
      code(inp(DateTime(2003, 1, 1), DateTime(1990, 1, 1), year: 2013)),
      'fraud4',
    );
    expect(
      DobPlanner.plan(
        inp(DateTime(2010, 6, 1), DateTime(2006, 12, 31), year: 2012),
      ).maybe3,
      isTrue,
    );
    final ok = DobPlanner.plan(
      inp(DateTime(2008, 1, 1), DateTime(2009, 1, 1), year: 2012),
    );
    expect(ok.maybe3 || ok.maybe4 || ok.code.startsWith('fraud'), isFalse);
  });

  final e = QueryEngine.fromJson(
    File('assets/data/aadhaar_docs.json').readAsStringSync(),
  );
  final de = DobEngine(e);
  Iterable<String> ids(Answer a) =>
      a.groups.expand((g) => g.items).map((i) => i.id);

  test('declared date: documents by age, no affidavit', () {
    final a = de.answer(inp(adult[0], adult[1], status: 'declared'));
    expect(ids(a), containsAll(['passport', 'birth_cert', 'marksheet']));
    expect(ids(a).any((x) => x.startsWith('aff')), isFalse);
    expect(
      ids(de.answer(inp(child[0], child[1], status: 'declared'))).toList(),
      ['birth_cert'],
    );
    expect(
      ids(de.answer(inp(child[0], child[1], status: 'declared', res: 'nri'))),
      containsAll(['birth_cert', 'passport']),
    );
  });

  test('verified from a Birth Certificate: corrected certificate plus Annexure I / IA', () {
    expect(ids(de.answer(inp(adult[0], adult[1], status: 'bc'))).toList(), [
      'correctedBC',
      'affI',
    ]);
    expect(ids(de.answer(inp(child[0], child[1], status: 'bc'))).toList(), [
      'correctedBC',
      'affIA',
    ]);
  });

  test('not sure shows every route; children get no other-document route', () {
    final a = ids(de.answer(inp(adult[0], adult[1])));
    expect(a, containsAll(['passport', 'correctedBC', 'sameDoc', 'affI']));
    final c = ids(de.answer(inp(child[0], child[1])));
    expect(c, containsAll(['birth_cert', 'correctedBC', 'affIA']));
    expect(c, isNot(contains('sameDoc')));
  });

  test('operator error, later update, foreigner and rejected cases', () {
    expect(ids(de.answer(inp(adult[0], adult[1], op: true))).toList(), [
      'sameDocAgain',
      'affII',
    ]);
    expect(
      ids(de.answer(inp(child[0], child[1], op: true))),
      contains('affIIA'),
    );
    expect(
      ids(de.answer(inp(adult[0], adult[1], upd: true, status: 'bc'))).toList(),
      ['correctedBC', 'affI'],
    );
    expect(
      ids(de.answer(inp(adult[0], adult[1], res: 'foreign', op: true)))
          .toList(),
      ['affII'],
    );
    expect(de.answer(inp(adult[0], adult[1], res: 'foreign')).groups, isEmpty);
    final f = de.answer(
      inp(DateTime(2010, 6, 1), DateTime(2000, 1, 1), year: 2012),
    );
    expect(ids(f), containsAll(['onlineBC', 'affIII']));
  });

  test('Tamil answer and the lifetime limit note', () {
    final a = de.answer(
      inp(adult[0], adult[1], status: 'declared'),
      lang: 'ta',
    );
    expect(a.title, "'declared / approximate' தேதி: 18 மற்றும் மேல்");
    expect(
      de.answer(inp(adult[0], adult[1])).rules.join(' '),
      contains('only once in a lifetime'),
    );
  });

  test('DOB affidavits are prefilled with both dates and stay plain text', () {
    final a = Affidavit.buildDob(
      'I',
      oldDob: DateTime(1990, 1, 1),
      newDob: DateTime(1991, 5, 20),
      updatedBefore: false,
    );
    expect(a.romanItems[1], contains('20/05/1991'));
    expect(a.romanItems[2], contains('01/01/1990'));
    expect(a.romanItems[3], contains('never'));
    final ii = Affidavit.buildDob(
      'IIA',
      oldDob: DateTime(2015, 1, 1),
      newDob: DateTime(2014, 3, 1),
      updatedBefore: false,
    );
    expect(ii.footer, isEmpty);
    expect(ii.subtitle, isEmpty);
    expect(
      ii.romanItems.join(' '),
      contains('wrongly mentioned as 01/01/2015'),
    );
    for (final l in ['I', 'IA', 'II', 'IIA', 'III', 'IIIA']) {
      final s = Affidavit.buildDob(
        l,
        oldDob: DateTime(2000, 1, 1),
        newDob: DateTime(2001, 1, 1),
        updatedBefore: true,
      );
      final all = [
        s.opening,
        ...s.romanItems,
        ...s.tail,
        s.signLabel,
        s.title,
      ].join(' ');
      expect(all.runes.every((r) => r < 256), isTrue, reason: 'Annexure $l');
      expect(s.romanItems, isNotEmpty);
    }
    expect(
      Affidavit.buildDob(
        'III',
        oldDob: DateTime(2000, 1, 1),
        newDob: DateTime(2001, 1, 1),
        updatedBefore: false,
      ).title,
      contains('reactivation'),
    );
  });
}
