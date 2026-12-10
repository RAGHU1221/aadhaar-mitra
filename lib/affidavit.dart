/// Text of the UIDAI name-update affidavits (SOP Annexures B to F), prefilled with the names.
/// Pure Dart (no PDF code) so it can be unit tested.
class AffidavitSpec {
  final String letter, annexure, title, opening, verification, footer, filename, signLabel;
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
  });
}

class Affidavit {
  static const _line = '____________________';
  static const _stamp = '(To be printed on Non-Judicial Stamp Paper of minimum value of Rs. 10)';
  static const _undertake =
      'That I undertake if any declaration made herein or any document submitted by me is found to be '
      'false, fabricated, forged, fraudulent or otherwise not genuine, I shall be solely responsible for '
      'all legal consequences including deactivation of my Aadhaar number and prosecution under the applicable laws.';

  static String _clean(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');
  static bool _latin(String s) => s.runes.every((r) => r < 256);

  static AffidavitSpec build(String letter,
      {required String oldName, required String newName, required bool minor}) {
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

    final oldN = _clean(oldName), newN = _clean(newName);
    // Aadhaar name written as "A urf B" / "A alias B"
    final m = RegExp(r'\s+(?:urf|alias)\s+', caseSensitive: false).firstMatch(oldN);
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

    final personOpen =
        'I, Shri/Smt./Ms. $_line, S/o, D/o, W/o $_line, resident of $_line';
    final guardianOpen = '$personOpen, being the father/mother/legal guardian of minor ${v(newN)}';
    const close = ', do hereby solemnly affirm and declare as under:';

    late final String annexure, title, opening, file;
    late final List<String> subtitle, items;
    const dataErr =
        "(Applicable where the resident's name had been incorrectly recorded in Aadhaar due to data entry error)";
    const aliasSub =
        '(Applicable where the name is recorded in Aadhaar with "urf" or "alias" and the Aadhaar number holder seeks to retain one of the names)';

    switch (letter) {
      case 'B':
        annexure = 'Annexure B (for adults)';
        subtitle = [dataErr, _stamp];
        opening = '$personOpen$close';
        items = [
          'That I am the holder of Aadhaar number $_line.',
          'That my correct name is ${v(newN)}.',
          'That due to an inadvertent data entry error at the time of enrolment/update, my name had been recorded in Aadhaar as ${v(oldN)}, whereas my correct name is ${v(newN)}.',
          'That the update request pertains only to the correction of my name and does not amount to a change of identity or adoption of a different name.',
          'That I am submitting the prescribed supporting document evidencing my correct name.',
          _undertake,
        ];
      case 'C':
        annexure = 'Annexure C (for minors)';
        subtitle = [dataErr, _stamp];
        opening = '$guardianOpen$close';
        items = [
          'That minor ${v(newN)} is the holder of Aadhaar Number $_line.',
          'That correct name of the minor is ${v(newN)}.',
          'That due to an inadvertent data entry error at the time of enrolment/update, his/her name had been recorded in Aadhaar as ${v(oldN)}, whereas his/her correct name is ${v(newN)}.',
          "That the update request pertains only to the correction of his/her name and does not amount to a change of identity or adoption of a different name.",
          "That I am submitting the prescribed supporting document evidencing his/her correct name.",
          _undertake,
        ];
      case 'D':
        annexure = 'Annexure D';
        subtitle = ['(Applicable for change of surname in Aadhaar post Marriage/Divorce)', _stamp];
        opening = 'I, Smt./Ms. $_line, D/o $_line, W/o $_line (wherever applicable), resident of $_line$close';
        items = [
          'That I am the holder of Aadhaar number $_line.',
          'That my name prior to marriage/divorce was ${v(oldN)}.',
          'That consequent upon my marriage solemnized on /divorce becoming effective on $_line, I have adopted/am entitled to use the surname $_line, and my full name is now ${v(newN)}.',
          'That I request for name update in my Aadhaar by replacing my earlier surname $_line with my present surname $_line, while my identity as the individual remains same.',
          'That I am submitting the prescribed supporting document(s) in support of the said change of surname.',
          'That the requested name update is solely on account of marriage/divorce and does not involve any fraudulent assumption or concealment of identity.',
          _undertake,
        ];
      case 'E':
        annexure = 'Annexure E (for adults)';
        subtitle = [aliasSub, _stamp];
        opening = '$personOpen$close';
        items = [
          'That I am the holder of Aadhaar Number $_line.',
          'That my name is presently recorded/used as ${v(p1)} urf or alias ${v(p2)} in my Aadhaar, both names referring to one and the same person, i.e. myself.',
          'That I intend to retain the name ${v(newN)} and discontinue the use of ${v(dropped)} as an alias/urf.',
          'That the requested update is limited to removal of the "urf or alias" and retention of the aforesaid name and does not amount to a change of identity or adoption of a different name.',
          'That I am submitting the prescribed supporting document(s) in support of the name sought to be retained.',
          _undertake,
        ];
      default:
        annexure = 'Annexure F (for minors)';
        subtitle = [aliasSub, _stamp];
        opening = '$guardianOpen$close';
        items = [
          'That minor ${v(newN)} is the holder of Aadhaar Number $_line.',
          'That the name of the minor is presently recorded/used as ${v(p1)} urf or alias ${v(p2)}, in his/her Aadhaar, both names referring to one and the same minor.',
          'That I, being the father/mother/legal guardian of the minor, seek to retain the name ${v(newN)} and discontinue the use of ${v(dropped)} as an alias/urf.',
          'That the requested update is limited to removal of the "urf/alias" and retention of the aforesaid name and does not amount to a change of identity or adoption of a different name of minor.',
          'That I am submitting the prescribed supporting document(s) in support of the name sought to be retained.',
          _undertake,
        ];
    }
    title = 'AFFIDAVIT';
    file = 'Aadhaar_Name_Affidavit_Annexure_$letter.pdf';
    return AffidavitSpec(
      letter: letter,
      annexure: annexure,
      title: title,
      subtitle: subtitle,
      opening: opening,
      items: items,
      verification:
          'Verified at __________ on this _______ day of ____________ that the contents of this affidavit '
          'are true and correct to the best of my knowledge and belief, and nothing material has been concealed therefrom.',
      footer:
          'This affidavit may be signed and attested in the presence of a Judicial Magistrate or Executive Magistrate/Notary Public',
      filename: file,
      nonEnglish: nonEnglish,
    );
  }

  static String _d(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  /// Date-of-birth forms of UIDAI's DoB SOP (24 Dec 2025):
  /// I / IA update affidavit, II / IIA operator-error self-declaration, III / IIIA reactivation.
  static AffidavitSpec buildDob(String letter,
      {required DateTime oldDob, required DateTime newDob, required bool updatedBefore}) {
    const l = _line;
    final o = _d(oldDob), n = _d(newDob);
    final child = letter.endsWith('A');
    final base = child ? letter.substring(0, letter.length - 1) : letter;
    const opening =
        'I, $l S/D/W/o $l, resident of $l holding Aadhaar number $l, do hereby solemnly affirm and declare as under:-';
    const stampUpdate =
        '(Applicable for cases where the DoB is verified in Aadhaar. To be printed on non-judicial stamp paper of minimum value of Rs. 10)';
    const stampPlain = '(To be printed on non-judicial stamp paper of minimum value of Rs. 10)';
    const attest =
        'This affidavit may be signed and attested in presence of a Judicial Magistrate or Executive Magistrate/Notary Public';
    final times = updatedBefore ? '$l (never/ once/ more than once)' : 'never';
    final resident = base == 'III'
        ? 'That I am resident of the above said address.'
        : 'That I am the resident of the above said address.';
    final guardian = 'That I am parent/legal guardian of the $l holding Aadhaar number $l.';
    const declare =
        'I hereby declare that all the information mentioned above is true to the best of my knowledge. In case of any discrepancies, the undersigned will be held responsible.';
    const declare2 =
        'I hereby declare that all the information mentioned above is true to the best of my knowledge. In case of any discrepancies if arises, the undersigned will be held responsible.';
    const fraudNote =
        'fraudulent/false/forged/non-genuine or %WHO% was not entitled for the said document';

    late final String title, annexure, sign;
    late final List<String> subtitle, roman, tail;
    var footer = attest;

    if (base == 'I') {
      title = 'Affidavit for date of birth updation';
      subtitle = [stampUpdate];
      sign = child
          ? 'Name & Signature of Parent /Guardian of Minor (Deponent)'
          : 'Name & Signature of Resident (Deponent)';
      annexure = child ? 'Annexure IA (for children)' : 'Annexure I (for adults)';
      roman = child
          ? [
              resident,
              guardian,
              'That correct date of birth of my child/ ward is $n.',
              'That the earlier recorded date of birth in Aadhaar of my child/ward is $o based on $l document submitted by me.',
              'That I have $times updated my child/ward date of birth in Aadhaar.',
              'That birth certificate of my child/ward is being provided in support of DoB update request.',
              'That I wish to get my child/ward date of birth updated in the Aadhaar as $n, for which I am submitting his/her birth certificate as proof of date of birth.',
              'That I further undertake that my child/ward shall not be eligible for any further updation of date of birth in Aadhaar.',
            ]
          : [
              resident,
              'That my correct date of birth is $n.',
              'That the earlier recorded date of birth in Aadhaar is $o based on $l document submitted by me.',
              'That I have $times updated my date of birth in Aadhaar.',
              'That currently a corrected version of the same document as mentioned in (iii) above / birth certificate (choose as applicable) is being provided in support of DoB update request.',
              'That I wish to get my date of birth updated in the Aadhaar as $n, for which I am submitting $l as proof of date of birth.',
              'That I further undertake that I shall not be eligible for any further updation of my date of birth in Aadhaar.',
            ];
      tail = [
        'I undertake that if the document submitted as proof of date of birth is found to be ${fraudNote.replaceAll('%WHO%', child ? 'my child/ward' : 'I')}, ${child ? 'the Aadhaar number of my child/ward' : 'my Aadhaar number'} may be deactivated as per Regulation 28 of the Aadhaar (Enrolment and Update) Regulations, 2016 and I shall be liable to be prosecuted under provisions of the applicable law.',
        declare,
      ];
    } else if (base == 'II') {
      title = 'Self-Declaration requesting DoB update for correcting operator error / typographical mistake';
      subtitle = [];
      footer = '';
      sign = child ? 'Name & Signature of Parent /Guardian of Minor' : 'Name & Signature of Resident';
      annexure = child ? 'Annexure IIA (for children)' : 'Annexure II (for adults)';
      roman = child
          ? [
              resident,
              guardian,
              'That I had earlier submitted a valid document- $l, bearing number $l, dated $l while enrolment / update through EID number $l, as proof of date of birth for updating date of birth of my child/ward in Aadhaar.',
              'That the date of birth of my child/ward was wrongly mentioned as $o in Aadhaar, while the date of birth mentioned in the submitted valid document was $n, which is indeed the correct date of birth of my child/ward.',
              'That I do not have possession of earlier submitted proof of date of birth document/ the document then submitted is no longer a valid proof of date of birth. (choose applicable)',
            ]
          : [
              resident,
              'That I had earlier submitted a valid document- $l, bearing number $l, dated $l while enrolment / update through EID number $l, as proof of date of birth for updating my date of birth in Aadhaar.',
              'That the date of birth was incorrectly mentioned as $o in Aadhaar, while the date of birth mentioned in the submitted valid document was $n, which is indeed my correct date of birth.',
              'That I do not have possession of earlier submitted proof of date of birth document/ the document then submitted is no longer a valid proof of date of birth. (choose applicable)',
            ];
      tail = [
        child
            ? 'I request UIDAI to update date of birth of my child / ward based on previously submitted and then valid proof of date of birth document.'
            : 'I request UIDAI to update my date of birth based on previously submitted and then valid proof of date of birth document.',
        'I undertake that if the earlier document submitted as proof of date of birth is found to be ${fraudNote.replaceAll('%WHO%', child ? 'my child/ward' : 'I')}, ${child ? 'Aadhaar number of my child/ward' : 'my Aadhaar number'} may be deactivated as per Regulation 28 of the Aadhaar (Enrolment and Update) Regulations, 2016.',
        declare2,
      ];
    } else {
      title = 'Affidavit for reactivation of Aadhaar';
      subtitle = [stampPlain];
      sign = child
          ? 'Name & Signature of Parent /Guardian of Minor (Deponent)'
          : 'Name & Signature of Resident (Deponent)';
      annexure = child ? 'Annexure IIIA (for children)' : 'Annexure III (for adults)';
      roman = child
          ? [
              resident,
              guardian,
              'That I had earlier submitted an invalid document- $l, bearing number $l, dated $l or provided false information, while enrolment/update through EID number $l, as proof of date of birth of my child/ward.',
              'That I understand and accept that submission of such invalid document and false information is a violation of law and legal action may be taken against me for the same under Aadhaar Act and/or any other applicable laws.',
              'That I sincerely regret this act and tenders an unconditional apology and ensures that such mistake shall not be repeated.',
              'That I humbly seek pardon and request UIDAI to kindly reactivate my child/ward Aadhaar number $l to enable its continued usage.',
              'That I undertake to submit only genuine, correct and verifiable proof of date of birth document $l in support of my request to reactivate my child/ward Aadhaar.',
              'That I further undertake that my child/ward shall not be eligible for any further updation of date of birth in Aadhaar.',
            ]
          : [
              resident,
              'That I had earlier submitted an invalid document - $l, bearing number $l, dated $l and provided false information, while enrolment/update through EID number $l, as proof of date of birth.',
              'That I understand and accept that submission of such invalid document and false information is a violation of law and legal action may be taken against me for the same under Aadhaar Act and/or any other applicable laws.',
              'That I sincerely regret this act and tenders an unconditional apology and ensures that such mistake shall not be repeated.',
              'That I humbly seek pardon and request UIDAI to kindly reactivate my Aadhaar number $l to enable its continued usage.',
              'That I undertake to submit only genuine, correct and verifiable proof of date of birth document $l in support of my request to reactivate my Aadhaar.',
              'That I further undertake that I shall not be eligible for any further updation of my date of birth in Aadhaar.',
            ];
      tail = [
        'I undertake that if the document submitted as proof of date of birth is found to be ${fraudNote.replaceAll('%WHO%', child ? 'my child/ward' : 'I')}, ${child ? 'Aadhaar number of my child/ward' : 'my Aadhaar number'} may again be deactivated as per Regulation 28 of the Aadhaar (Enrolment and Update) Regulations, 2016 and I shall be liable to be prosecuted under provisions of the applicable laws.',
        declare2,
      ];
    }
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
      nonEnglish: false,
      signLabel: sign,
      showDate: true,
    );
  }
}
