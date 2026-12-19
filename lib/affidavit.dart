/// UIDAI affidavits (name-update SOP Annexures B-F, date-of-birth SOP Annexures I, IA, II, IIA, III, IIIA),
/// filled in from the details the person types. Pure Dart (no PDF code) so it can be unit tested.
/// Nothing here is stored or sent anywhere: the values live only in memory until the PDF is made.
class AffidavitSpec {
  final String letter,
      annexure,
      title,
      opening,
      verification,
      footer,
      filename,
      signLabel,
      dateText,
      stampNote;
  final List<String> subtitle, items, romanItems, tail;
  final bool nonEnglish, showDate;
  const AffidavitSpec({
    required this.letter,
    required this.annexure,
    required this.title,
    required this.subtitle,
    required this.opening,
    required this.items,
    required this.verification,
    required this.footer,
    required this.filename,
    required this.nonEnglish,
    this.romanItems = const [],
    this.tail = const [],
    this.signLabel = 'Deponent',
    this.showDate = false,
    this.dateText = '',
    this.stampNote = '',
  });
}

/// One input on the "fill the affidavit" screen.
class FieldDef {
  final String key, en, ta;
  final String kind; // text | multi | aadhaar | choice | date
  final List<List<String>> options; // [value, English, Tamil]
  final String? hintEn, hintTa;
  const FieldDef(
    this.key,
    this.en,
    this.ta, {
    this.kind = 'text',
    this.options = const [],
    this.hintEn,
    this.hintTa,
  });

  /// upper = CAPITAL letters, title = First Letter Of Each Word, none = as typed
  String get caps => AffidavitFields.capsFor(key);
}

class AffidavitFields {
  static const _rel = [
    ['S/o', 'Son of (S/o)', 'மகன் (S/o)'],
    ['D/o', 'Daughter of (D/o)', 'மகள் (D/o)'],
    ['W/o', 'Wife of (W/o)', 'மனைவி (W/o)'],
  ];
  static const _role = [
    ['father', 'Father', 'தந்தை'],
    ['mother', 'Mother', 'தாய்'],
    ['legal guardian', 'Legal guardian', 'சட்டப்பூர்வ பாதுகாவலர்'],
  ];
  static const _times = [
    ['never', 'Never', 'இல்லை'],
    ['once', 'Once', 'ஒரு முறை'],
    ['more than once', 'More than once', 'ஒன்றுக்கு மேற்பட்ட முறை'],
  ];
  static const _lost = [
    ['lost', 'I no longer have the document', 'அந்த ஆவணம் என்னிடம் இல்லை'],
    [
      'invalid',
      'The document is no longer a valid proof',
      'அந்த ஆவணம் இனி செல்லுபடியாகாது',
    ],
  ];
  static const _event = [
    ['marriage', 'Marriage', 'திருமணம்'],
    ['divorce', 'Divorce', 'விவாகரத்து'],
  ];

  static const _upperKeys = {
    'name',
    'relName',
    'dOf',
    'wOf',
    'minorName',
    'oldSurname',
    'newSurname',
    'addr',
    'docNo',
    'eid',
  };
  static const _titleKeys = {
    'place',
    'docName',
    'basisDoc',
    'proofDoc',
    'reactDoc',
  };

  static String capsFor(String key) => _upperKeys.contains(key)
      ? 'upper'
      : (_titleKeys.contains(key) ? 'title' : 'none');

  static bool isMinorForm(String l) =>
      const {'C', 'F', 'IA', 'IIA', 'IIIA'}.contains(l);
  static bool isNameForm(String l) =>
      const {'B', 'C', 'D', 'E', 'F'}.contains(l);

  static List<FieldDef> forLetter(String l) {
    final minor = isMinorForm(l);
    final out = <FieldDef>[
      FieldDef(
        'name',
        minor ? 'Your name (parent / guardian)' : 'Your full name',
        minor ? 'உங்கள் பெயர் (பெற்றோர் / பாதுகாவலர்)' : 'உங்கள் முழுப் பெயர்',
      ),
    ];
    if (l == 'D') {
      out.add(
        const FieldDef(
          'dOf',
          "Daughter of (father's name)",
          'மகள் (தந்தை பெயர்)',
        ),
      );
      out.add(
        const FieldDef(
          'wOf',
          "Wife of (husband's name, if applicable)",
          'மனைவி (கணவர் பெயர், பொருந்தினால்)',
        ),
      );
    } else {
      out.add(
        const FieldDef(
          'rel',
          'Relation',
          'உறவு',
          kind: 'choice',
          options: _rel,
        ),
      );
      out.add(
        const FieldDef(
          'relName',
          "Father's / husband's name",
          'தந்தை / கணவர் பெயர்',
        ),
      );
    }
    out.add(
      const FieldDef(
        'addr',
        'Address (where you live)',
        'முகவரி (வசிக்கும் இடம்)',
        kind: 'multi',
      ),
    );
    if (l == 'C' || l == 'F') {
      out.add(
        const FieldDef(
          'role',
          'You are the minor\'s',
          'நீங்கள் சிறுவரின்',
          kind: 'choice',
          options: _role,
        ),
      );
    } else {
      out.add(
        FieldDef(
          'aadhaar',
          minor ? 'Your Aadhaar number (parent / guardian)' : 'Aadhaar number',
          minor ? 'உங்கள் ஆதார் எண் (பெற்றோர் / பாதுகாவலர்)' : 'ஆதார் எண்',
          kind: 'aadhaar',
        ),
      );
    }
    if (minor) {
      out.add(const FieldDef('minorName', "Minor's name", 'சிறுவரின் பெயர்'));
      out.add(
        const FieldDef(
          'minorAadhaar',
          "Minor's Aadhaar number",
          'சிறுவரின் ஆதார் எண்',
          kind: 'aadhaar',
        ),
      );
    }
    if (l == 'D') {
      out.add(
        const FieldDef(
          'eventType',
          'Reason',
          'காரணம்',
          kind: 'choice',
          options: _event,
        ),
      );
      out.add(
        const FieldDef(
          'eventDate',
          'Date of marriage / date divorce took effect',
          'திருமண தேதி / விவாகரத்து அமலான தேதி',
          kind: 'date',
        ),
      );
      out.add(
        const FieldDef(
          'oldSurname',
          'Earlier surname',
          'முந்தைய குடும்பப் பெயர்',
        ),
      );
      out.add(
        const FieldDef(
          'newSurname',
          'Present surname',
          'தற்போதைய குடும்பப் பெயர்',
        ),
      );
    }
    if (l == 'I' || l == 'IA') {
      out.add(
        const FieldDef(
          'basisDoc',
          'Document your recorded date of birth is based on',
          'தற்போதைய பிறந்த தேதி எந்த ஆவணத்தை அடிப்படையாகக் கொண்டது',
          hintEn: 'e.g. Birth Certificate',
          hintTa: 'எ.கா. பிறப்புச் சான்றிதழ்',
        ),
      );
      out.add(
        const FieldDef(
          'times',
          'Times the date of birth was updated before',
          'முன்பு பிறந்த தேதி புதுப்பித்த முறை',
          kind: 'choice',
          options: _times,
        ),
      );
      if (l == 'I') {
        out.add(
          const FieldDef(
            'proofDoc',
            'Document you are submitting now',
            'இப்போது கொடுக்கும் ஆவணம்',
            hintEn: 'e.g. Corrected Birth Certificate, BRN ...',
            hintTa: 'எ.கா. திருத்திய பிறப்புச் சான்றிதழ், BRN ...',
          ),
        );
      }
    }
    if (l == 'II' || l == 'IIA' || l == 'III' || l == 'IIIA') {
      final bad = l.startsWith('III');
      out.add(
        FieldDef(
          'docName',
          bad
              ? 'Invalid document submitted earlier'
              : 'Valid document submitted earlier',
          bad
              ? 'முன்பு கொடுத்த செல்லாத ஆவணம்'
              : 'முன்பு கொடுத்த செல்லுபடியான ஆவணம்',
        ),
      );
      out.add(const FieldDef('docNo', 'Document number', 'ஆவண எண்'));
      out.add(
        const FieldDef('docDate', 'Document date', 'ஆவணத் தேதி', kind: 'date'),
      );
      out.add(
        const FieldDef(
          'eid',
          'Enrolment / update EID number',
          'சேர்க்கை / புதுப்பிப்பு EID எண்',
        ),
      );
      if (bad) {
        out.add(
          const FieldDef(
            'reactDoc',
            'Genuine document you will submit now',
            'இப்போது கொடுக்கும் உண்மையான ஆவணம்',
          ),
        );
      } else {
        out.add(
          const FieldDef(
            'lost',
            'Situation',
            'நிலை',
            kind: 'choice',
            options: _lost,
          ),
        );
      }
    }
    if (isNameForm(l)) {
      out.add(
        const FieldDef(
          'place',
          'Place (for the verification)',
          'இடம் (சரிபார்ப்பு பகுதிக்கு)',
        ),
      );
      out.add(
        const FieldDef(
          'date',
          'Date of signing',
          'கையொப்பமிடும் தேதி',
          kind: 'date',
        ),
      );
    } else {
      out.add(
        const FieldDef(
          'date',
          'Date of signing',
          'கையொப்பமிடும் தேதி',
          kind: 'date',
        ),
      );
    }
    return out;
  }

  /// Values the app already knows from the old/new name check.
  static Map<String, String> prefillName(
    String l,
    String oldName,
    String newName,
  ) {
    final n = newName.trim().replaceAll(RegExp(r'\s+'), ' ').toUpperCase();
    final o = oldName.trim().replaceAll(RegExp(r'\s+'), ' ');
    String last(String s) => s.isEmpty ? '' : s.split(' ').last.toUpperCase();
    return {
      if (isMinorForm(l)) 'minorName': n else 'name': n,
      if (l == 'D') 'oldSurname': last(o),
      if (l == 'D') 'newSurname': last(n),
    };
  }

  /// Values the app already knows from the date-of-birth check.
  static Map<String, String> prefillDob(
    String l, {
    required bool updatedBefore,
    required String status,
  }) => {
    if (l == 'I' || l == 'IA') 'times': updatedBefore ? 'once' : 'never',
    if ((l == 'I' || l == 'IA') && status == 'bc')
      'basisDoc': 'Birth Certificate',
  };
}

class Affidavit {
  static const _line = '____________________';
  static const _stamp =
      '(To be printed on Non-Judicial Stamp Paper of minimum value of Rs. 10)';
  static const _undertake =
      'That I undertake if any declaration made herein or any document submitted by me is found to be '
      'false, fabricated, forged, fraudulent or otherwise not genuine, I shall be solely responsible for '
      'all legal consequences including deactivation of my Aadhaar number and prosecution under the applicable laws.';
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _capKeys = {
    'name',
    'relName',
    'dOf',
    'wOf',
    'minorName',
    'oldSurname',
    'newSurname',
    'addr',
    'docNo',
    'eid',
  };

  static String _clean(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');
  static bool _latin(String s) => s.runes.every((r) => r < 256);
  static String _dmy(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  static String _iso(String? s) {
    final d = DateTime.tryParse(s ?? '');
    return d == null ? '' : _dmy(d);
  }

  static String _aadhaar(String? s) {
    final d = (s ?? '').replaceAll(RegExp(r'\D'), '');
    return d.length == 12
        ? '${d.substring(0, 4)} ${d.substring(4, 8)} ${d.substring(8)}'
        : _line;
  }

  /// Name-update forms (Annexures B, C, D, E, F). [values] are the typed details (see [AffidavitFields]).
  static AffidavitSpec build(
    String letter, {
    required String oldName,
    required String newName,
    required bool minor,
    Map<String, String> values = const {},
  }) {
    var nonEnglish = false;
    String v(String s) {
      final c = _clean(s);
      if (c.isEmpty) return _line;
      if (!_latin(c)) {
        nonEnglish = true;
        return _line;
      }
      return c;
    }

    String g(String k) => v(
      _capKeys.contains(k)
          ? (values[k] ?? '').toUpperCase()
          : (values[k] ?? ''),
    );
    final oldN = _clean(oldName), newN = _clean(newName).toUpperCase();
    final minorN = _clean(values['minorName'] ?? '').isNotEmpty
        ? _clean(values['minorName']!).toUpperCase()
        : newN;
    final deponent = _clean(values['name'] ?? '').isNotEmpty
        ? _clean(values['name']!).toUpperCase()
        : '';

    // Aadhaar name written as "A urf B" / "A alias B"
    final m = RegExp(
      r'\s+(?:urf|alias)\s+',
      caseSensitive: false,
    ).firstMatch(oldN);
    final p1 = m == null ? oldN : oldN.substring(0, m.start);
    final p2 = m == null ? '' : oldN.substring(m.end);
    String dropped = '';
    if (p2.isNotEmpty) {
      if (p1.toUpperCase() == newN.toUpperCase()) {
        dropped = p2;
      } else if (p2.toUpperCase() == newN.toUpperCase()) {
        dropped = p1;
      }
    }

    final rel = const ['S/o', 'D/o', 'W/o'].contains(values['rel'])
        ? values['rel']!
        : 'S/o, D/o, W/o';
    final role =
        const ['father', 'mother', 'legal guardian'].contains(values['role'])
        ? values['role']!
        : 'father/mother/legal guardian';
    final personOpen =
        'I, Shri/Smt./Ms. ${v(deponent)}, $rel ${g('relName')}, resident of ${g('addr')}';
    final guardianOpen = '$personOpen, being the $role of minor ${v(minorN)}';
    const close = ', do hereby solemnly affirm and declare as under:';

    late final String annexure, opening;
    late final List<String> subtitle, items;
    const dataErr =
        "(Applicable where the resident's name had been incorrectly recorded in Aadhaar due to data entry error)";
    const aliasSub =
        '(Applicable where the name is recorded in Aadhaar with "urf" or "alias" and the Aadhaar number holder seeks to retain one of the names)';

    switch (letter) {
      case 'B':
        annexure = 'Annexure B (for adults)';
        subtitle = [dataErr];
        opening = '$personOpen$close';
        items = [
          'That I am the holder of Aadhaar number ${_aadhaar(values['aadhaar'])}.',
          'That my correct name is ${v(newN)}.',
          'That due to an inadvertent data entry error at the time of enrolment/update, my name had been recorded in Aadhaar as ${v(oldN)}, whereas my correct name is ${v(newN)}.',
          'That the update request pertains only to the correction of my name and does not amount to a change of identity or adoption of a different name.',
          'That I am submitting the prescribed supporting document evidencing my correct name.',
          _undertake,
        ];
      case 'C':
        annexure = 'Annexure C (for minors)';
        subtitle = [dataErr];
        opening = '$guardianOpen$close';
        items = [
          'That minor ${v(minorN)} is the holder of Aadhaar Number ${_aadhaar(values['minorAadhaar'])}.',
          'That correct name of the minor is ${v(newN)}.',
          'That due to an inadvertent data entry error at the time of enrolment/update, his/her name had been recorded in Aadhaar as ${v(oldN)}, whereas his/her correct name is ${v(newN)}.',
          'That the update request pertains only to the correction of his/her name and does not amount to a change of identity or adoption of a different name.',
          'That I am submitting the prescribed supporting document evidencing his/her correct name.',
          _undertake,
        ];
      case 'D':
        {
          final ev = values['eventType'] == 'marriage'
              ? 'marriage'
              : (values['eventType'] == 'divorce'
                    ? 'divorce'
                    : 'marriage/divorce');
          final evDate = _iso(values['eventDate']).isEmpty
              ? _line
              : _iso(values['eventDate']);
          final consequent = values['eventType'] == 'marriage'
              ? 'my marriage solemnized on $evDate'
              : (values['eventType'] == 'divorce'
                    ? 'my divorce becoming effective on $evDate'
                    : 'my marriage solemnized on /divorce becoming effective on $evDate');
          annexure = 'Annexure D';
          subtitle = [
            '(Applicable for change of surname in Aadhaar post Marriage/Divorce)',
          ];
          opening =
              'I, Smt./Ms. ${v(deponent)}, D/o ${g('dOf')}, W/o ${g('wOf')} (wherever applicable), resident of ${g('addr')}$close';
          items = [
            'That I am the holder of Aadhaar number ${_aadhaar(values['aadhaar'])}.',
            'That my name prior to $ev was ${v(oldN)}.',
            'That consequent upon $consequent, I have adopted/am entitled to use the surname ${g('newSurname')}, and my full name is now ${v(newN)}.',
            'That I request for name update in my Aadhaar by replacing my earlier surname ${g('oldSurname')} with my present surname ${g('newSurname')}, while my identity as the individual remains same.',
            'That I am submitting the prescribed supporting document(s) in support of the said change of surname.',
            'That the requested name update is solely on account of $ev and does not involve any fraudulent assumption or concealment of identity.',
            _undertake,
          ];
        }
      case 'E':
        annexure = 'Annexure E (for adults)';
        subtitle = [aliasSub];
        opening = '$personOpen$close';
        items = [
          'That I am the holder of Aadhaar Number ${_aadhaar(values['aadhaar'])}.',
          'That my name is presently recorded/used as ${v(p1)} urf or alias ${v(p2)} in my Aadhaar, both names referring to one and the same person, i.e. myself.',
          'That I intend to retain the name ${v(newN)} and discontinue the use of ${v(dropped)} as an alias/urf.',
          'That the requested update is limited to removal of the "urf or alias" and retention of the aforesaid name and does not amount to a change of identity or adoption of a different name.',
          'That I am submitting the prescribed supporting document(s) in support of the name sought to be retained.',
          _undertake,
        ];
      default:
        annexure = 'Annexure F (for minors)';
        subtitle = [aliasSub];
        opening = '$guardianOpen$close';
        items = [
          'That minor ${v(minorN)} is the holder of Aadhaar Number ${_aadhaar(values['minorAadhaar'])}.',
          'That the name of the minor is presently recorded/used as ${v(p1)} urf or alias ${v(p2)}, in his/her Aadhaar, both names referring to one and the same minor.',
          'That I, being the father/mother/legal guardian of the minor, seek to retain the name ${v(newN)} and discontinue the use of ${v(dropped)} as an alias/urf.',
          'That the requested update is limited to removal of the "urf/alias" and retention of the aforesaid name and does not amount to a change of identity or adoption of a different name of minor.',
          'That I am submitting the prescribed supporting document(s) in support of the name sought to be retained.',
          _undertake,
        ];
    }

    final vd = DateTime.tryParse(values['date'] ?? '');
    final day = vd == null ? '_______' : '${vd.day}';
    final monthYear = vd == null
        ? '____________'
        : '${_months[vd.month - 1]} ${vd.year}';
    final spec = AffidavitSpec(
      letter: letter,
      annexure: annexure,
      title: 'AFFIDAVIT',
      subtitle: subtitle,
      opening: opening,
      items: items,
      stampNote: _stamp,
      verification:
          'Verified at ${g('place')} on this $day day of $monthYear that the contents of this affidavit '
          'are true and correct to the best of my knowledge and belief, and nothing material has been concealed therefrom.',
      footer: 'This affidavit may be signed and attested in the presence of a Judicial Magistrate or Executive Magistrate/Notary Public',
      filename: 'Aadhaar_Name_Affidavit_Annexure_$letter.pdf',
      nonEnglish: nonEnglish,
    );
    return spec;
  }

  /// Date-of-birth forms: I / IA update affidavit, II / IIA operator-error self-declaration,
  /// III / IIIA reactivation affidavit.
  static AffidavitSpec buildDob(
    String letter, {
    required DateTime oldDob,
    required DateTime newDob,
    required bool updatedBefore,
    Map<String, String> values = const {},
  }) {
    var nonEnglish = false;
    String v(String s) {
      final c = _clean(s);
      if (c.isEmpty) return _line;
      if (!_latin(c)) {
        nonEnglish = true;
        return _line;
      }
      return c;
    }

    String g(String k) => v(
      _capKeys.contains(k)
          ? (values[k] ?? '').toUpperCase()
          : (values[k] ?? ''),
    );
    const l = _line;
    final o = _dmy(oldDob), n = _dmy(newDob);
    final child = letter.endsWith('A');
    final base = child ? letter.substring(0, letter.length - 1) : letter;
    final rel = const ['S/o', 'D/o', 'W/o'].contains(values['rel'])
        ? values['rel']!
        : 'S/D/W/o';
    final opening =
        'I, ${g('name')} $rel ${g('relName')}, resident of ${g('addr')} holding Aadhaar number ${_aadhaar(values['aadhaar'])}, do hereby solemnly affirm and declare as under:-';
    const stampPlain =
        '(To be printed on non-judicial stamp paper of minimum value of Rs. 10)';
    const attest =
        'This affidavit may be signed and attested in presence of a Judicial Magistrate or Executive Magistrate/Notary Public';

    final t = values['times'] ?? '';
    final times = (t == 'never' || t == 'once' || t == 'more than once')
        ? t
        : (updatedBefore ? '$l (never/ once/ more than once)' : 'never');
    final resident = base == 'III'
        ? 'That I am resident of the above said address.'
        : 'That I am the resident of the above said address.';
    final guardian =
        'That I am parent/legal guardian of the ${g('minorName')} holding Aadhaar number ${_aadhaar(values['minorAadhaar'])}.';
    const declare =
        'I hereby declare that all the information mentioned above is true to the best of my knowledge. In case of any discrepancies, the undersigned will be held responsible.';
    const declare2 =
        'I hereby declare that all the information mentioned above is true to the best of my knowledge. In case of any discrepancies if arises, the undersigned will be held responsible.';
    final who = child ? 'my child/ward' : 'I';
    final fraudNote =
        'fraudulent/false/forged/non-genuine or $who was not entitled for the said document';
    final docDate = _iso(values['docDate']).isEmpty
        ? l
        : _iso(values['docDate']);
    final earlier =
        '${g('docName')}, bearing number ${g('docNo')}, dated $docDate';
    final lostText = values['lost'] == 'lost'
        ? 'That I do not have possession of earlier submitted proof of date of birth document.'
        : (values['lost'] == 'invalid'
              ? 'That the document then submitted is no longer a valid proof of date of birth.'
              : 'That I do not have possession of earlier submitted proof of date of birth document/ the document then submitted is no longer a valid proof of date of birth. (choose applicable)');

    late final String title, annexure, sign;
    late final List<String> subtitle, roman, tail;
    var footer = attest;

    if (base == 'I') {
      title = 'Affidavit for date of birth updation';
      subtitle = [
        '(Applicable for cases where the DoB is verified in Aadhaar.)',
      ];
      sign = child
          ? 'Name & Signature of Parent /Guardian of Minor (Deponent)'
          : 'Name & Signature of Resident (Deponent)';
      annexure = child
          ? 'Annexure IA (for children)'
          : 'Annexure I (for adults)';
      roman = child
          ? [
              resident,
              guardian,
              'That correct date of birth of my child/ ward is $n.',
              'That the earlier recorded date of birth in Aadhaar of my child/ward is $o based on ${g('basisDoc')} document submitted by me.',
              'That I have $times updated my child/ward date of birth in Aadhaar.',
              'That birth certificate of my child/ward is being provided in support of DoB update request.',
              'That I wish to get my child/ward date of birth updated in the Aadhaar as $n, for which I am submitting his/her birth certificate as proof of date of birth.',
              'That I further undertake that my child/ward shall not be eligible for any further updation of date of birth in Aadhaar.',
            ]
          : [
              resident,
              'That my correct date of birth is $n.',
              'That the earlier recorded date of birth in Aadhaar is $o based on ${g('basisDoc')} document submitted by me.',
              'That I have $times updated my date of birth in Aadhaar.',
              'That currently a corrected version of the same document as mentioned in (iii) above / birth certificate (choose as applicable) is being provided in support of DoB update request.',
              'That I wish to get my date of birth updated in the Aadhaar as $n, for which I am submitting ${g('proofDoc')} as proof of date of birth.',
              'That I further undertake that I shall not be eligible for any further updation of my date of birth in Aadhaar.',
            ];
      tail = [
        'I undertake that if the document submitted as proof of date of birth is found to be $fraudNote, ${child ? 'the Aadhaar number of my child/ward' : 'my Aadhaar number'} may be deactivated as per Regulation 28 of the Aadhaar (Enrolment and Update) Regulations, 2016 and I shall be liable to be prosecuted under provisions of the applicable law.',
        declare,
      ];
    } else if (base == 'II') {
      title = 'Self-Declaration requesting DoB update for correcting operator error / typographical mistake';
      subtitle = [];
      footer = '';
      sign = child
          ? 'Name & Signature of Parent /Guardian of Minor'
          : 'Name & Signature of Resident';
      annexure = child
          ? 'Annexure IIA (for children)'
          : 'Annexure II (for adults)';
      roman = child
          ? [
              resident,
              guardian,
              'That I had earlier submitted a valid document- $earlier while enrolment / update through EID number ${g('eid')}, as proof of date of birth for updating date of birth of my child/ward in Aadhaar.',
              'That the date of birth of my child/ward was wrongly mentioned as $o in Aadhaar, while the date of birth mentioned in the submitted valid document was $n, which is indeed the correct date of birth of my child/ward.',
              lostText,
            ]
          : [
              resident,
              'That I had earlier submitted a valid document- $earlier while enrolment / update through EID number ${g('eid')}, as proof of date of birth for updating my date of birth in Aadhaar.',
              'That the date of birth was incorrectly mentioned as $o in Aadhaar, while the date of birth mentioned in the submitted valid document was $n, which is indeed my correct date of birth.',
              lostText,
            ];
      tail = [
        child
            ? 'I request UIDAI to update date of birth of my child / ward based on previously submitted and then valid proof of date of birth document.'
            : 'I request UIDAI to update my date of birth based on previously submitted and then valid proof of date of birth document.',
        'I undertake that if the earlier document submitted as proof of date of birth is found to be $fraudNote, ${child ? 'Aadhaar number of my child/ward' : 'my Aadhaar number'} may be deactivated as per Regulation 28 of the Aadhaar (Enrolment and Update) Regulations, 2016.',
        declare2,
      ];
    } else {
      title = 'Affidavit for reactivation of Aadhaar';
      subtitle = <String>[];
      sign = child
          ? 'Name & Signature of Parent /Guardian of Minor (Deponent)'
          : 'Name & Signature of Resident (Deponent)';
      annexure = child
          ? 'Annexure IIIA (for children)'
          : 'Annexure III (for adults)';
      final reactNo = child
          ? _aadhaar(values['minorAadhaar'])
          : _aadhaar(values['aadhaar']);
      roman = child
          ? [
              resident,
              guardian,
              'That I had earlier submitted an invalid document- $earlier or provided false information, while enrolment/update through EID number ${g('eid')}, as proof of date of birth of my child/ward.',
              'That I understand and accept that submission of such invalid document and false information is a violation of law and legal action may be taken against me for the same under Aadhaar Act and/or any other applicable laws.',
              'That I sincerely regret this act and tenders an unconditional apology and ensures that such mistake shall not be repeated.',
              'That I humbly seek pardon and request UIDAI to kindly reactivate my child/ward Aadhaar number $reactNo to enable its continued usage.',
              'That I undertake to submit only genuine, correct and verifiable proof of date of birth document ${g('reactDoc')} in support of my request to reactivate my child/ward Aadhaar.',
              'That I further undertake that my child/ward shall not be eligible for any further updation of date of birth in Aadhaar.',
            ]
          : [
              resident,
              'That I had earlier submitted an invalid document - $earlier and provided false information, while enrolment/update through EID number ${g('eid')}, as proof of date of birth.',
              'That I understand and accept that submission of such invalid document and false information is a violation of law and legal action may be taken against me for the same under Aadhaar Act and/or any other applicable laws.',
              'That I sincerely regret this act and tenders an unconditional apology and ensures that such mistake shall not be repeated.',
              'That I humbly seek pardon and request UIDAI to kindly reactivate my Aadhaar number $reactNo to enable its continued usage.',
              'That I undertake to submit only genuine, correct and verifiable proof of date of birth document ${g('reactDoc')} in support of my request to reactivate my Aadhaar.',
              'That I further undertake that I shall not be eligible for any further updation of my date of birth in Aadhaar.',
            ];
      tail = [
        'I undertake that if the document submitted as proof of date of birth is found to be $fraudNote, ${child ? 'Aadhaar number of my child/ward' : 'my Aadhaar number'} may again be deactivated as per Regulation 28 of the Aadhaar (Enrolment and Update) Regulations, 2016 and I shall be liable to be prosecuted under provisions of the applicable laws.',
        declare2,
      ];
    }
    final signed = _iso(values['date']);
    return AffidavitSpec(
      letter: letter,
      annexure: annexure,
      title: title,
      subtitle: subtitle,
      opening: opening,
      items: const [],
      romanItems: roman,
      tail: tail,
      verification: '',
      footer: footer,
      filename: 'Aadhaar_DOB_Affidavit_Annexure_$letter.pdf',
      nonEnglish: nonEnglish,
      signLabel: sign,
      showDate: true,
      dateText: signed,
      stampNote: base == 'II' ? '' : stampPlain,
    );
  }
}
