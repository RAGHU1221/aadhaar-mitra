import 'reject_guide.dart';

/// Finds which rejection reasons a message (read from a photo or typed) is talking about.
/// Plain keyword matching on the English wording. It is a best guess, so the screen shows the
/// words it matched and lets the person pick the error type by hand.

class RejectMatch {
  final RejectReason reason;
  final List<String> hits;
  const RejectMatch(this.reason, this.hits);
}

const _keywords = <String, List<String>>{
  'unclear': [
    'blur',
    'unclear',
    'not clear',
    'illegible',
    'unreadable',
    'not legible',
    'not readable',
    'cropped',
    'incomplete document',
    'poor quality',
    'low quality',
    'not visible',
    'not clearly',
  ],
  'name': [
    'name',
    'mismatch',
    'not match',
    'does not match',
    'spelling',
    'initial',
    'surname',
    'middle name',
  ],
  'invalid': [
    'invalid',
    'expired',
    'not acceptable',
    'not accepted',
    'unsupported',
    'unofficial',
    'not valid',
    'not in list',
    'not as per',
  ],
  'address': [
    'address',
    'pincode',
    'pin code',
    'house no',
    'door no',
    'locality',
    'proof of address',
    'poa',
  ],
  'biometric': [
    'biometric',
    'fingerprint',
    'finger print',
    'iris',
    'finger',
    'authentication fail',
  ],
  'dob': ['dob', 'date of birth', 'birth'],
  'technical': [
    'technical',
    'try again',
    'timeout',
    'timed out',
    'server',
    'incomplete form',
    'form incomplete',
    'mandatory field',
    'something went wrong',
    'not submitted',
  ],
  'selfattest': [
    'self attest',
    'not attested',
    'attestation',
    'attested',
    'wrong poi',
    'wrong poa',
    'wrong document',
  ],
  'translit': [
    'transliteration',
    'translation',
    'local language',
    'regional language',
    'tamil',
    'language mismatch',
  ],
  'copy': [
    'photo copy',
    'photocopy',
    'xerox',
    'instead of original',
    'not original',
    'original document',
  ],
  'limit': ['limit', 'exceeded', 'exceed', 'twice', 'beyond'],
  'relation': [
    'relationship',
    'proof of relationship',
    'head of family',
    'hof',
    'birth certificate',
    'guardian',
    'parent',
  ],
  'duplicate': ['duplicate', 'already enrolled', 'already exists', 'twin'],
  'enrolfail': [
    'quality',
    'enrolment rejected',
    'enrollment rejected',
    're enrol',
    're enroll',
    'reenrol',
  ],
};

/// Best matches first; empty when nothing in the text looks like a known reason.
List<RejectMatch> matchRejection(String text) {
  final t = text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
  if (t.isEmpty) return const [];
  final out = <RejectMatch>[];
  for (final r in rejectReasons) {
    final hits = <String>[];
    for (final k in _keywords[r.id] ?? const <String>[]) {
      // The word must start at a word boundary; "blur" also finds "blurred".
      if (RegExp('\\b${RegExp.escape(k)}').hasMatch(t)) hits.add(k);
    }
    if (hits.isNotEmpty) out.add(RejectMatch(r, hits));
  }
  out.sort(
    (a, b) => b.hits.length.compareTo(a.hits.length),
  ); // stable: ties keep list order
  return out.take(3).toList();
}
