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
