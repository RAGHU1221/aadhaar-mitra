import 'package:flutter_test/flutter_test.dart';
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
