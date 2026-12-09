/// Text of the UIDAI name-update affidavits (SOP Annexures B to F), prefilled with the names.
/// Pure Dart (no PDF code) so it can be unit tested.
class AffidavitSpec {
  final String letter, annexure, title, opening, verification, footer, filename;
  final List<String> subtitle, items;
  final bool nonEnglish;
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
}
