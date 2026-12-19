import 'dart:math' as math;

import 'query_engine.dart';

/// Result of comparing an old name with a new name.
/// code: same | empty | cosmetic | alias | prefix | baby | minor | surname | major
/// subs: for cosmetic -> l / m; for minor -> a (initials) b (add/remove) c (order) d (spelling)
class NameResult {
  final String code;
  final List<String> subs;
  const NameResult(this.code, [this.subs = const []]);
}

class _A {
  final int cost;
  final List<String> ops;
  const _A(this.cost, this.ops);
}

class _G {
  final List<String> ops;
  final int del, ins;
  final bool crossed;
  const _G(this.ops, this.del, this.ins, this.crossed);
}

/// Classifies a name change into the categories of UIDAI's name-update SOP (Annexure A).
class NameClassifier {
  static const _prefixes = {
    'SHRI',
    'SMT',
    'MR',
    'MRS',
    'MS',
    'DR',
    'PROF',
    'JUSTICE',
    'RETD',
    'LD',
    'LEARNED',
    'LT',
    'GEN',
    'MAJ',
    'BRIG',
    'COL',
    'SUB',
    'NB',
    'HAV',
    'NK',
    'LNK',
    'CAPT',
    'ADV',
    'THIRU',
    'THIRUMATHI',
    'TMT',
    'SELVI',
    'TIRU',
  };
  static const _moh = {
    'MOHD',
    'MD',
    'MOHAMMAD',
    'MOHAMMED',
    'MUHAMMAD',
    'MUHAMMED',
    'MOHAMED',
    'MOHAMAD',
    'MUHAMAD',
  };

  static bool isPrefix(String t) => _prefixes.contains(t);

  static String _collapse(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');

  static List<String> tokens(String s) => s
      .toUpperCase()
      .replaceAll(RegExp(r'''[.,;:()\[\]{}\-_/\\"']'''), ' ')
      .split(RegExp(r'\s+'))
      .where((x) => x.isNotEmpty)
      .toList();

  static int _lev(String a, String b) {
    var prev = List<int>.generate(b.length + 1, (j) => j);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0);
      cur[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final c = a[i - 1] == b[j - 1] ? 0 : 1;
        cur[j] = math.min(
          math.min(prev[j] + 1, cur[j - 1] + 1),
          prev[j - 1] + c,
        );
      }
      prev = cur;
    }
    return prev[b.length];
  }

  static String _phon(String s) {
    var r = s.toUpperCase();
    const pairs = [
      ['SH', 'S'],
      ['CH', 'S'],
      ['TH', 'T'],
      ['DH', 'D'],
      ['KH', 'K'],
      ['GH', 'G'],
      ['BH', 'B'],
      ['PH', 'P'],
      ['CK', 'K'],
      ['W', 'V'],
      ['Z', 'S'],
      ['C', 'K'],
      ['Q', 'K'],
    ];
    for (final p in pairs) {
      r = r.replaceAll(p[0], p[1]);
    }
    r = r.replaceAll('D', 'T');
    return r.replaceAllMapped(RegExp(r'(.)\1+'), (m) => m.group(1)!);
  }

  static String _skel(String p) => p.replaceAll(RegExp('[AEIOUY]'), '');

  /// x exact, a abbreviation, d spelling, null no match.
  static String? _compat(String a, String b) {
    if (a == b) return 'x';
    if (_moh.contains(a) && _moh.contains(b)) {
      return (a == 'MD' || a == 'MOHD' || b == 'MD' || b == 'MOHD') ? 'a' : 'd';
    }
    if (a.length == 1 && b.length > 1 && b.startsWith(a)) return 'a';
    if (b.length == 1 && a.length > 1 && a.startsWith(b)) return 'a';
    if (a.length >= 3 && b.length >= 3) {
      final pa = _phon(a), pb = _phon(b), sa = _skel(pa);
      if (sa.length >= 2 && sa == _skel(pb) && _lev(pa, pb) <= 2) return 'd';
    }
    return null;
  }

  /// Elements of [a] that are not in [b] (multiset difference).
  static List<String> _diff(List<String> a, List<String> b) {
    final rest = [...b];
    final out = <String>[];
    for (final x in a) {
      if (!rest.remove(x)) out.add(x);
    }
    return out;
  }

  static String _initials(List<String> t, int start, int k) =>
      t.sublist(start, start + k).map((e) => e[0]).join();

  static _A _alignInOrder(List<String> o, List<String> n) {
    final memo = <int, _A>{};
    _A go(int i, int j) {
      if (i == o.length && j == n.length) return const _A(0, <String>[]);
      final key = i * 100 + j;
      final hit = memo[key];
      if (hit != null) return hit;
      _A? best;
      void take(int cost, String op, _A rest) {
        final c = cost + rest.cost;
        if (best == null || c < best!.cost) best = _A(c, [op, ...rest.ops]);
      }

      if (i < o.length && j < n.length) {
        final t = _compat(o[i], n[j]);
        if (t != null) take(t == 'x' ? 0 : 1, t, go(i + 1, j + 1));
        for (var k = 2; k <= 5; k++) {
          if (j + k <= n.length &&
              o[i].length == k &&
              _initials(n, j, k) == o[i]) {
            take(1, 'a', go(i + 1, j + k));
          }
          if (i + k <= o.length &&
              n[j].length == k &&
              _initials(o, i, k) == n[j]) {
            take(1, 'a', go(i + k, j + 1));
          }
        }
        if (i + 1 < o.length && o[i] + o[i + 1] == n[j])
          take(1, 'd', go(i + 2, j + 1));
        if (j + 1 < n.length && n[j] + n[j + 1] == o[i])
          take(1, 'd', go(i + 1, j + 2));
      }
      if (i < o.length) take(3, 'del', go(i + 1, j));
      if (j < n.length) take(3, 'ins', go(i, j + 1));
      memo[key] = best!;
      return best!;
    }

    return go(0, 0);
  }

  static _G _greedy(List<String> o, List<String> n) {
    final used = List<bool>.filled(n.length, false);
    final ops = <String>[];
    final idx = <int>[];
    var del = 0;
    for (var i = 0; i < o.length; i++) {
      var pick = -1;
      String? pt;
      for (var pass = 0; pass < 2 && pick < 0; pass++) {
        for (var j = 0; j < n.length; j++) {
          if (used[j]) continue;
          final t = _compat(o[i], n[j]);
          if (t == null) continue;
          if (pass == 0 && t != 'x') continue;
          pick = j;
          pt = t;
          break;
        }
      }
      if (pick >= 0) {
        used[pick] = true;
        ops.add(pt!);
        idx.add(pick);
      } else {
        del++;
      }
    }
    final ins = used.where((u) => !u).length;
    var crossed = false;
    for (var k = 1; k < idx.length; k++) {
      if (idx[k] < idx[k - 1]) crossed = true;
    }
    return _G(ops, del, ins, crossed);
  }

  static NameResult classify(String oldRaw, String newRaw) {
    final ro = _collapse(oldRaw), rn = _collapse(newRaw);
    if (ro.isEmpty || rn.isEmpty) return const NameResult('empty');
    if (ro == rn) return const NameResult('same');

    final nd1 = _collapse(ro.replaceAll('.', ''));
    final nd2 = _collapse(ro.replaceAll('.', ' '));
    final ln = rn.toLowerCase();
    final oldMixed = ro != ro.toUpperCase() && ro != ro.toLowerCase();
    if (ro.contains('.') &&
        (nd1.toLowerCase() == ln || nd2.toLowerCase() == ln)) {
      if (rn == nd1 || rn == nd2) return const NameResult('cosmetic', ['m']);
      return NameResult('cosmetic', oldMixed ? ['l', 'm'] : ['m']);
    }
    if (ro.toLowerCase() == ln) {
      return oldMixed
          ? const NameResult('cosmetic', ['l'])
          : const NameResult('same');
    }

    final o = tokens(ro), n = tokens(rn);
    final ai = o.indexWhere((t) => t == 'URF' || t == 'ALIAS');
    if (ai > 0 && ai < o.length - 1) {
      final nj = n.join(' ');
      if (o.sublist(0, ai).join(' ') == nj ||
          o.sublist(ai + 1).join(' ') == nj) {
        return const NameResult('alias');
      }
    }
    var s = 0;
    while (s < o.length && _prefixes.contains(o[s])) {
      s++;
    }
    if (s > 0 && s < o.length && o.sublist(s).join(' ') == n.join(' ')) {
      return const NameResult('prefix');
    }
    if (o.isNotEmpty && o[0] == 'BABY' && (n.isEmpty || n[0] != 'BABY')) {
      return const NameResult('baby');
    }

    var ops = _alignInOrder(o, n).ops;
    var reordered = false;
    final insDel = ops.where((x) => x == 'ins' || x == 'del').length;
    if (insDel > 0) {
      final g = _greedy(o, n);
      if (g.del + g.ins < insDel) {
        ops = [
          ...g.ops,
          ...List.filled(g.del, 'del'),
          ...List.filled(g.ins, 'ins'),
        ];
        reordered = g.crossed;
      }
    }
    final dels = ops.where((x) => x == 'del').length;
    final inss = ops.where((x) => x == 'ins').length;
    final matched = ops.length - dels - inss;
    if (matched == 0) return const NameResult('major');
    final hasSpell = ops.any((x) => x == 'a' || x == 'd');
    if (dels > 0 && inss > 0) {
      final da = _diff(o, n), db = _diff(n, o);
      // only an initial replaced by another initial: cannot be sure, show both routes
      if (da.isNotEmpty &&
          db.isNotEmpty &&
          [...da, ...db].every((x) => x.length == 1)) {
        return const NameResult('unsure');
      }
      if (o.length >= 2 &&
          n.length >= 2 &&
          _compat(o[0], n[0]) != null &&
          !hasSpell &&
          inss <= 2) {
        return const NameResult('surname');
      }
      return const NameResult('major');
    }
    final subs = <String>{
      for (final x in ops)
        if (x == 'a' || x == 'd') x,
    };
    if (dels + inss > 0) subs.add('b');
    if (reordered) subs.add('c');
    if (subs.isEmpty) return const NameResult('same');
    return NameResult('minor', subs.toList()..sort());
  }
}

/// Turns a classified name change into the documents the person must bring.
class NameEngine {
  final QueryEngine q;
  NameEngine(this.q);

  Map<String, dynamic> get _n => q.kb['names'] as Map<String, dynamic>;
  Map<String, dynamic> get _ui => _n['ui'] as Map<String, dynamic>;
  Map<String, dynamic> get _rules => _n['rules'] as Map<String, dynamic>;

  String _t(dynamic m, String lang) =>
      m is Map ? (m[lang] ?? m['en']).toString() : m.toString();

  DocGroup _affidavit(String letter, String label, String lang) =>
      DocGroup(label, [
        DocItem(
          'aff$letter',
          _t((_n['affidavits'] as Map<String, dynamic>)[letter], lang),
          _t(_n['affNote'], lang),
          letter,
        ),
      ]);

  DocGroup _gazette(String labelKey, String lang) =>
      DocGroup(_t(_ui[labelKey], lang), [
        DocItem(
          'gazette',
          _t(_n['gazetteItem'], lang),
          _t(_n['gazetteNote'], lang),
        ),
      ]);

  /// [reason]: null (auto) or h (marriage/divorce) | i (gender) | f (data entry error) | g (regional language).
  Answer answer(
    String oldName,
    String newName, {
    required bool minor,
    String? reason,
    String lang = 'en',
  }) {
    final res = (reason != null && reason.isNotEmpty)
        ? NameResult(reason)
        : NameClassifier.classify(oldName, newName);
    const alias = {'alias': 'n', 'prefix': 'k', 'baby': 'j', 'major': 'o'};
    final key = res.code == 'cosmetic'
        ? res.subs.join()
        : (alias[res.code] ?? res.code);
    final cat =
        (_n['cats'] as Map<String, dynamic>)[key] as Map<String, dynamic>;
    final auto = reason == null || reason.isEmpty;

    final groups = <DocGroup>[];
    for (final need in cat['needs'] as List) {
      final nd = need as String;
      if (nd == 'poi') {
        groups.addAll(q.docGroups(0, _t(_ui['poi'], lang), lang));
      } else if (nd == 'por') {
        groups.addAll(q.docGroups(2, _t(_ui['por'], lang), lang));
      } else if (nd == 'poi_por') {
        groups.addAll(q.docGroups(0, _t(_ui['poi'], lang), lang));
        groups.addAll(q.docGroups(2, _t(_ui['porOr'], lang), lang));
      } else if (nd == 'poi_minor_por') {
        groups.addAll(q.docGroups(0, _t(_ui['poi'], lang), lang));
        if (minor)
          groups.addAll(q.docGroups(2, _t(_ui['porMinor'], lang), lang));
      } else if (nd == 'gazette') {
        groups.add(_gazette('gazette', lang));
      } else if (nd == 'gazette_other') {
        groups.add(_gazette('gazetteOther', lang));
      } else if (nd == 'gazette_maybe') {
        groups.add(_gazette('maybeMajor', lang));
      } else if (nd.startsWith('aff:')) {
        final l = nd.substring(4);
        final letter = l.length == 2 ? (minor ? l[1] : l[0]) : l;
        groups.add(
          _affidavit(
            letter,
            key == 'surname' ? _t(_ui['marriage'], lang) : _t(_ui['aff'], lang),
            lang,
          ),
        );
      }
    }
    // Alternative routes, so a wrong guess never hides the right documents.
    if (key == 'minor' && auto) {
      if (res.subs.contains('b'))
        groups.add(_affidavit('D', _t(_ui['marriage'], lang), lang));
      if (res.subs.contains('d')) groups.add(_gazette('maybeMajor', lang));
    }

    var lead = _t(cat['lead'], lang);
    if (key == 'minor') {
      final subs = (_n['subs'] as Map<String, dynamic>);
      lead =
          '${_t(_ui['detected'], lang)}: ${res.subs.map((s) => _t(subs[s], lang)).join(', ')}.';
    }
    if ((cat['needs'] as List).contains('none'))
      lead = '$lead ${_t(_ui['none'], lang)}';
    if (key != 'empty')
      lead = '${oldName.trim()}  \u2192  ${newName.trim()}\n$lead';

    final real = key != 'empty' && key != 'same';
    final rules = <String>[];
    if (real) rules.add(_t(_rules['limit'], lang));
    if (real && groups.isNotEmpty) rules.add(_t(_rules['docNew'], lang));
    if (real && auto) rules.add(_t(_rules['estimate'], lang));
    if (key == 'minor' && res.subs.contains('d'))
      rules.add(_t(_rules['phonetic'], lang));
    if (key == 'j' && !minor) rules.add(_t(_rules['babyAdult'], lang));
    if (RegExp(r'[^\p{L}\p{M}\s]', unicode: true).hasMatch(newName))
      rules.add(_t(_rules['dots'], lang));
    if (NameClassifier.tokens(newName).any(NameClassifier.isPrefix))
      rules.add(_t(_rules['prefix'], lang));
    if (key != 'empty') {
      for (final r in _rules['sop'] as List) {
        rules.add(_t(r, lang));
      }
    }
    return Answer(
      title: _t(cat['title'], lang),
      lead: lead,
      groups: groups,
      rules: rules,
    );
  }
}
