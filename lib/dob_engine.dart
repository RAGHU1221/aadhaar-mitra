import 'query_engine.dart';

/// Everything the person tells the date-of-birth checker.
class DobInput {
  final DateTime oldDob, newDob, today;
  final String residency; // resident | nri | foreign
  final String
  status; // declared | bc | other | unsure  (how Aadhaar holds the old date)
  final bool updatedBefore, operatorError;
  final int? enrolYear;
  const DobInput({
    required this.oldDob,
    required this.newDob,
    required this.today,
    this.residency = 'resident',
    this.status = 'unsure',
    this.updatedBefore = false,
    this.operatorError = false,
    this.enrolYear,
  });
}

class DobPlan {
  final String code;
  final int age;
  final bool maybe3, maybe4;
  const DobPlan(
    this.code,
    this.age, {
    this.maybe3 = false,
    this.maybe4 = false,
  });
}

/// Applies UIDAI's DoB SOP (24 Dec 2025) to pick the route.
class DobPlanner {
  static int ageOn(DateTime dob, DateTime day) {
    var a = day.year - dob.year;
    if (day.month < dob.month || (day.month == dob.month && day.day < dob.day))
      a--;
    return a;
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DobPlan plan(DobInput i) {
    final age = ageOn(i.newDob, i.today);
    if (i.newDob.isAfter(i.today)) return DobPlan('invalid', age);
    if (_sameDay(i.oldDob, i.newDob)) return DobPlan('same', age);
    if (i.residency == 'foreign') {
      return DobPlan(i.operatorError ? 'foreign_op' : 'foreign_no', age);
    }

    // Cases 3 and 4: enrolled as a child, but the new date would make the person older
    // than 5 (or 18) on the enrolment date. Only the enrolment YEAR is known, so an age
    // can be off by one; only a certain violation is called fraud, a possible one is a warning.
    var maybe3 = false, maybe4 = false;
    final y = i.enrolYear;
    if (y != null && y >= 2009 && y <= i.today.year) {
      final oMax = y - i.oldDob.year, oMin = oMax - 1;
      final nMax = y - i.newDob.year, nMin = nMax - 1;
      if (oMax >= 0 && oMax < 5) {
        if (nMin > 5) return DobPlan('fraud3', age);
        if (nMax >= 5) maybe3 = true;
      }
      if (oMin >= 5 && oMax < 18) {
        if (nMin > 18) return DobPlan('fraud4', age);
        if (nMax >= 18) maybe4 = true;
      }
    }

    final child = age < 18;
    String code;
    if (i.operatorError) {
      code = 'operator';
    } else if (i.updatedBefore) {
      code = 'subsequent';
    } else if (i.status == 'declared') {
      code = child
          ? (i.residency == 'nri'
                ? 'first_declared_nri_child'
                : 'first_declared_child')
          : 'first_declared_adult';
    } else if (i.status == 'bc') {
      code = 'first_bc';
    } else if (i.status == 'other') {
      code = child ? 'first_other_child' : 'first_other_adult';
    } else {
      code = 'first_unsure';
    }
    return DobPlan(code, age, maybe3: maybe3, maybe4: maybe4);
  }
}

/// Turns the chosen route into documents, affidavits and notes.
class DobEngine {
  final QueryEngine q;
  DobEngine(this.q);

  Map<String, dynamic> get _d => q.kb['dobcheck'] as Map<String, dynamic>;

  String _t(dynamic m, String lang) =>
      m is Map ? (m[lang] ?? m['en']).toString() : m.toString();

  static String fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  DocItem _aff(String letter, String lang) {
    final note = (letter == 'II' || letter == 'IIA')
        ? _t(_d['noStampNote'], lang)
        : _t((q.kb['names'] as Map<String, dynamic>)['affNote'], lang);
    return DocItem(
      'aff$letter',
      _t((_d['affidavits'] as Map<String, dynamic>)[letter], lang),
      note,
      letter,
    );
  }

  Answer answer(DobInput i, {String lang = 'en'}) {
    final plan = DobPlanner.plan(i);
    final code = plan.code;
    final child = plan.age < 18;
    final cat =
        (_d['cats'] as Map<String, dynamic>)[code] as Map<String, dynamic>;
    final labels = _d['labels'] as Map<String, dynamic>;
    final items = _d['items'] as Map<String, dynamic>;
    final r = _d['rules'] as Map<String, dynamic>;
    String lab(String k) => _t(labels[k], lang);
    DocItem item(String k) => DocItem(
      k,
      _t((items[k] as Map<String, dynamic>)['name'], lang),
      _t((items[k] as Map<String, dynamic>)['note'], lang),
    );
    DocItem bc() => q.docItem('birth_cert', lang);
    DocItem aff(String base) => _aff(child ? '${base}A' : base, lang);
    List<DocItem> declared() => child
        ? (i.residency == 'nri' ? [bc(), q.docItem('passport', lang)] : [bc()])
        : q.docGroups(3, '', lang).first.items;

    final groups = <DocGroup>[];
    if (code == 'first_declared_child') {
      groups.add(DocGroup(lab('bcOnly'), declared()));
    } else if (code == 'first_declared_nri_child') {
      groups.add(DocGroup(lab('bcOrPassport'), declared()));
    } else if (code == 'first_declared_adult') {
      groups.addAll(q.docGroups(3, lab('pdb'), lang));
    } else if (code == 'first_bc') {
      groups.add(DocGroup(lab('correctedBC'), [item('correctedBC')]));
      groups.add(DocGroup(lab('aff'), [aff('I')]));
    } else if (code == 'first_other_adult') {
      groups.add(DocGroup(lab('oneOf'), [item('sameDoc'), bc()]));
      groups.add(DocGroup(lab('aff'), [aff('I')]));
    } else if (code == 'first_other_child') {
      groups.add(DocGroup(lab('bcOnly'), [bc()]));
    } else if (code == 'first_unsure') {
      groups.add(DocGroup(lab('routeDeclared'), declared()));
      groups.add(DocGroup(lab('routeBC'), [item('correctedBC'), aff('I')]));
      if (!child)
        groups.add(
          DocGroup(lab('routeOther'), [item('sameDoc'), bc(), aff('I')]),
        );
    } else if (code == 'subsequent') {
      final docs = i.status == 'bc'
          ? [item('correctedBC')]
          : (i.status == 'unsure' ? [item('correctedBC'), bc()] : [bc()]);
      groups.add(DocGroup(lab('subsequentBC'), docs));
      groups.add(DocGroup(lab('aff'), [aff('I')]));
    } else if (code == 'operator') {
      groups.add(DocGroup(lab('sameAgain'), [item('sameDocAgain')]));
      groups.add(DocGroup(lab('selfDeclIf'), [aff('II')]));
    } else if (code == 'foreign_op') {
      groups.add(DocGroup(lab('selfDecl'), [_aff('II', lang)]));
    } else if (code == 'fraud3' || code == 'fraud4') {
      groups.add(DocGroup(lab('reactivation'), [item('onlineBC'), aff('III')]));
    }

    final real = code != 'same' && code != 'invalid';
    final foreign = code.startsWith('foreign');
    final fraud = code.startsWith('fraud');
    final rules = <String>[];
    if (real) rules.add(_t(r['age'], lang).replaceAll('{age}', '${plan.age}'));
    if (real && !foreign) rules.add(_t(r['limit'], lang));
    if (plan.maybe3) rules.add(_t(r['maybe3'], lang));
    if (plan.maybe4) rules.add(_t(r['maybe4'], lang));
    if (real && !foreign && !fraud && i.enrolYear == null)
      rules.add(_t(r['noYear'], lang));
    if (fraud) rules.add(_t(r['reactivate'], lang));
    if (code.startsWith('first_declared') && i.status == 'declared')
      rules.add(_t(r['declaredBC'], lang));
    if (real && i.residency == 'nri') rules.add(_t(r['nri'], lang));
    if (real && !child && !foreign && !fraud) rules.add(_t(r['woman'], lang));
    if (real) {
      rules.add(_t(r['estimate'], lang));
      rules.add(_t(r['source'], lang));
    }

    var lead = _t(cat['lead'], lang);
    if (real) lead = '${fmt(i.oldDob)}  \u2192  ${fmt(i.newDob)}\n$lead';
    return Answer(
      title: _t(cat['title'], lang),
      lead: lead,
      groups: groups,
      rules: rules,
    );
  }
}
