import 'package:flutter_test/flutter_test.dart';
import 'package:aadhaar_mitra/reject_guide.dart';
import 'package:aadhaar_mitra/reject_match.dart';

List<String> ids(String s) => [for (final m in matchRejection(s)) m.reason.id];

void main() {
  test('the main reasons are found in typical messages', () {
    expect(
      ids('Your request is rejected as the document uploaded is not clear')[0],
      'unclear',
    );
    expect(ids('REJECTED: Document is blurred and cropped')[0], 'unclear');
    expect(ids('Name mismatch with Proof of Identity')[0], 'name');
    expect(ids('Expired document submitted')[0], 'invalid');
    expect(ids('Fingerprint authentication failed')[0], 'biometric');
    expect(ids('Wrong PIN code in the address')[0], 'address');
    expect(
      ids('Request failed due to a technical error, try again later')[0],
      'technical',
    );
  });

  test('wording from UIDAI messages and the new reasons', () {
    expect(
      ids(
        'Your Aadhaar UPDATE request is Rejected due to Biometric issue. Please visit nearest Enrolment Centre',
      )[0],
      'biometric',
    );
    expect(ids('Documents not self attested')[0], 'selfattest');
    expect(ids('Rejected: Transliteration error')[0], 'translit');
    expect(ids('Duplicate enrolment found')[0], 'duplicate');
    expect(
      ids('Aadhaar enrolment rejected due to quality or technical reason')[0],
      'enrolfail',
    );
  });

  test('wording UIDAI uses in real rejection reasons', () {
    expect(
      ids(
        'Use of photo copy of Proof of Identity document instead of original',
      )[0],
      'copy',
    );
    expect(
      ids(
        'Mismatch of details in Enrolment/update form and Proof of Relationship document',
      )[0],
      'relation',
    );
    expect(
      ids(
        'Mismatch of details in Enrolment/update form and Proof of Address document',
      )[0],
      'address',
    );
    expect(ids('Name update request rejected as limit exceeded')[0], 'limit');
  });

  test('every reason is complete in both languages', () {
    expect(rejectReasons.length, 14);
    for (final r in rejectReasons) {
      expect(
        [r.en, r.ta, r.causeEn, r.causeTa].every((s) => s.isNotEmpty),
        isTrue,
        reason: r.id,
      );
      expect(r.fixEn.length, r.fixTa.length, reason: r.id);
      expect(r.fixEn, isNotEmpty, reason: r.id);
    }
    expect(rejectSteps.every((s) => s.length == 2), isTrue);
  });

  test('several reasons can be returned, best first', () {
    final r = ids('DOB proof is invalid');
    expect(r, contains('dob'));
    expect(r, contains('invalid'));
  });

  test('unknown text and empty text give nothing', () {
    expect(ids('hello world'), isEmpty);
    expect(ids(''), isEmpty);
    expect(ids('   \n '), isEmpty);
  });
}
