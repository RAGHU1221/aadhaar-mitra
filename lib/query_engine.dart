import 'dart:convert';

class DocItem {
  final String id;
  final String name;
  final String? note;
  final String?
  form; // affidavit letter (B, C, D, E, F) when a downloadable form exists
  const DocItem(this.id, this.name, this.note, [this.form]);
}

class DocGroup {
  final String label;
  final List<DocItem> items;
  const DocGroup(this.label, this.items);
}

class Check {
  final String label;
  final bool ok;
  const Check(this.label, this.ok);
}

class QuickAsk {
  final String label;
  final String query;
  const QuickAsk(this.label, this.query);
}

class Answer {
  final String title;
  final String? lead;
  final List<DocGroup> groups;
  final List<Check> checks;
  final List<String> rules;
  final List<QuickAsk> chips;
  final bool found;

  const Answer({
    required this.title,
    this.lead,
    this.groups = const [],
    this.checks = const [],
    this.rules = const [],
    this.chips = const [],
    this.found = true,
  });

  Answer withRules(List<String> extra) => Answer(
    title: title,
    lead: lead,
    groups: groups,
    checks: checks,
    rules: [...extra, ...rules],
    chips: chips,
    found: found,
  );
}

/// Answers Aadhaar document questions from the UIDAI list (offline, no network).
class QueryEngine {
  final Map<String, dynamic> kb;
  QueryEngine(this.kb);

  factory QueryEngine.fromJson(String s) =>
      QueryEngine(jsonDecode(s) as Map<String, dynamic>);

  static final _aadhaarNo = RegExp(r'\b\d{4}[\s-]?\d{4}[\s-]?\d{4}\b');

  Map<String, dynamic> get _ui => kb['ui'] as Map<String, dynamic>;
  Map<String, dynamic> get _docs => kb['docs'] as Map<String, dynamic>;
  Map<String, dynamic> get _services => kb['services'] as Map<String, dynamic>;

  String _t(dynamic m, String lang) =>
      m is Map ? (m[lang] ?? m['en']).toString() : m.toString();

  String _fill(String s, Map<String, String> v) {
    var r = s;
    v.forEach((k, x) => r = r.replaceAll('{$k}', x));
    return r;
  }

  bool _has(String q, String kw) =>
      RegExp('(?<![a-z])${RegExp.escape(kw)}').hasMatch(q);

  List<QuickAsk> starters(String lang) => [
    for (final s in _ui['starters'] as List)
      QuickAsk(_t(s['label'], lang), s['q'] as String),
  ];

  /// Main entry: question in English, Tanglish or Tamil -> structured answer.
  Answer ask(String raw, {String lang = 'en'}) {
    final cleaned = raw.replaceAll(_aadhaarNo, ' ');
    final q = cleaned.toLowerCase();
    final age = _age(q);

    Answer a;
    final unlisted = _findDoc(q, kb['unlisted'] as Map<String, dynamic>);
    final docId = _findDoc(q, _docs);
    final svc = _intent(q);
    if (unlisted != null) {
      final d =
          (kb['unlisted'] as Map<String, dynamic>)[unlisted]
              as Map<String, dynamic>;
      a = Answer(
        title: _t(d, lang),
        lead: _t(_ui['unlistedLead'], lang),
        chips: starters(lang),
      );
    } else if (docId != null) {
      a = _docCheck(docId, svc, lang);
    } else if (svc != null) {
      a = _service(svc, age, lang);
    } else {
      a = Answer(
        title: _t(_ui['fallbackTitle'], lang),
        lead: _t(_ui['fallbackLead'], lang),
        chips: starters(lang),
        found: false,
      );
    }
    if (cleaned != raw) a = a.withRules([_t(_ui['redacted'], lang)]);
    return a;
  }

  /// Documents of the 'update' list that count for one proof column
  /// (0 = identity, 1 = address, 2 = relationship, 3 = date of birth).
  DocItem docItem(String id, String lang) => _item(id, lang);

  /// Documents that only fit special situations (prison, shelter home, child care...).
  bool _isSpecial(String id) =>
      (_docs[id] as Map<String, dynamic>)['sp'] == true;

  String specialLabel(String lang) => _t(_ui['special'], lang);

  /// Common documents first, special-case documents in a separate group.
  List<DocGroup> docGroups(int col, String label, String lang) {
    final list = (kb['lists'] as Map<String, dynamic>)['update'] as List;
    final main = <DocItem>[], special = <DocItem>[];
    for (final e in list) {
      if ((e[1] as String)[col] != '1') continue;
      (_isSpecial(e[0] as String) ? special : main).add(
        _item(e[0] as String, lang),
      );
    }
    return [
      if (main.isNotEmpty) DocGroup(label, main),
      if (special.isNotEmpty) DocGroup(specialLabel(lang), special),
    ];
  }

  /// Documents for one service: name | address | dob | relationship | enrol (age optional).
  Answer forService(String svc, {int? age, String lang = 'en'}) =>
      _service(svc, age, lang);

  String? _findDoc(String q, Map<String, dynamic> docs) {
    for (final e in docs.entries) {
      final a = (e.value as Map<String, dynamic>)['a'];
      if (a is List && a.any((k) => _has(q, k as String))) return e.key;
    }
    return null;
  }

  String? _intent(String q) {
    String? best;
    var bestScore = 0;
    (kb['intents'] as Map<String, dynamic>).forEach((k, v) {
      var s = 0;
      for (final kw in v as List) {
        if (_has(q, kw as String)) s++;
      }
      if (s > bestScore) {
        best = k;
        bestScore = s;
      }
    });
    return best;
  }

  int? _age(String q) {
    final m =
        RegExp(r'(\d{1,2})\s*(?:years?|yrs?|vayasu|vayathu|வயது|வயசு)')
            .firstMatch(q) ??
        RegExp(r'(?:age|வயது)\s*[:\-]?\s*(\d{1,2})').firstMatch(q);
    if (m != null) return int.parse(m.group(1)!);
    if (RegExp(r'(\d{1,2})\s*(?:months?|mths?|மாத)').hasMatch(q) ||
        RegExp(r'(?<![a-z])(baby|infant|newborn)').hasMatch(q) ||
        q.contains('பச்சிளம்')) {
      return 0;
    }
    return null;
  }

  DocItem _item(String id, String lang, [dynamic noteKey]) {
    final doc = _docs[id] as Map<String, dynamic>;
    final n = noteKey != null
        ? (kb['notes'] as Map<String, dynamic>)[noteKey]
        : doc['n'];
    return DocItem(id, _t(doc, lang), n == null ? null : _t(n, lang));
  }

  Answer _service(String svc, int? age, String lang) {
    var key = svc;
    if (svc == 'enrol') {
      if (age == null) {
        return Answer(
          title: _t(_ui['ageTitle'], lang),
          lead: _t(_ui['ageLead'], lang),
          chips: [
            for (final c in _ui['ageChips'] as List)
              QuickAsk(_t(c['label'], lang), c['q'] as String),
          ],
        );
      }
      key = age < 5 ? 'enrol_u5' : (age < 18 ? 'enrol_5_17' : 'enrol_18');
    }
    final s = _services[key] as Map<String, dynamic>;
    final list = (kb['lists'] as Map<String, dynamic>)[s['list']] as List;
    final cols = kb['cols'] as List;
    final onlyCol = s['col'] as int?;
    final groups = <DocGroup>[];
    for (final c in (onlyCol != null ? [onlyCol] : [0, 1, 2, 3])) {
      final items = <DocItem>[], special = <DocItem>[];
      for (final e in list) {
        if ((e[1] as String)[c] == '1') {
          final it = _item(e[0] as String, lang, e.length > 2 ? e[2] : null);
          (_isSpecial(e[0] as String) ? special : items).add(it);
        }
      }
      if (items.isNotEmpty) {
        groups.add(
          DocGroup(
            onlyCol != null ? _t(s['pick'], lang) : _t(cols[c], lang),
            items,
          ),
        );
      }
      if (special.isNotEmpty) groups.add(DocGroup(specialLabel(lang), special));
    }
    final extra = s['extra'];
    if (extra != null) {
      groups.add(
        DocGroup(_t(extra['label'], lang), [
          for (final id in extra['ids'] as List) _item(id as String, lang),
        ]),
      );
    }
    final rules = <String>[];
    final all = [
      ...(kb['rules'] as Map<String, dynamic>)[s['rules']] as List,
      ...(kb['rules'] as Map<String, dynamic>)['general'] as List,
    ];
    for (final r in all) {
      final f = r['for'];
      if (f == 'minor' && age != null && age >= 18) continue;
      if (f == 'adult' && age != null && age < 18) continue;
      rules.add(_t(r, lang));
    }
    return Answer(title: _t(s['title'], lang), groups: groups, rules: rules);
  }

  Answer _docCheck(String id, String? svc, String lang) {
    final doc = _docs[id] as Map<String, dynamic>;
    final name = _t(doc, lang);
    final cols = kb['cols'] as List;
    final lists = kb['lists'] as Map<String, dynamic>;
    final labels = kb['listLabels'] as Map<String, dynamic>;
    final sv = svc == null ? null : _services[svc] as Map<String, dynamic>?;
    final col = sv?['col'] as int?;

    for (final key in ['update', 'enrol_18', 'enrol_5_17', 'enrol_u5']) {
      for (final e in lists[key] as List) {
        if (e[0] != id) continue;
        final flags = e[1] as String;
        var lead = _fill(_t(_ui['docLead'], lang), {
          'doc': name,
          'list': _t(labels[key], lang),
        });
        if (col != null && key == 'update') {
          lead = _fill(_t(flags[col] == '1' ? _ui['yes'] : _ui['no'], lang), {
            'doc': name,
            'col': _t(cols[col], lang),
          });
        }
        final note = _item(id, lang, e.length > 2 ? e[2] : null).note;
        return Answer(
          title: name,
          lead: lead,
          checks: [
            for (var i = 0; i < 4; i++)
              Check(_t(cols[i], lang), flags[i] == '1'),
          ],
          rules: [if (note != null) note],
        );
      }
    }
    return Answer(
      title: name,
      lead: _t(_ui['docNone'], lang),
      chips: starters(lang),
    );
  }
}
