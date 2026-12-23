/// Why an Aadhaar update request gets rejected, and how to fix each cause.
/// Plain data (no Flutter) so it can be tested.

class RejectReason {
  final String id, en, ta, causeEn, causeTa;
  final List<String> fixEn, fixTa;
  const RejectReason(
    this.id,
    this.en,
    this.ta,
    this.causeEn,
    this.causeTa,
    this.fixEn,
    this.fixTa,
  );
}

const rejectReasons = <RejectReason>[
  RejectReason(
    'unclear',
    'Unclear document',
    'ஆவணம் தெளிவாக இல்லை',
    'The uploaded file is blurred, cropped, incomplete, or important details cannot be read.',
    'பதிவேற்றிய கோப்பு மங்கலாக, வெட்டப்பட்டு, முழுமையற்று இருக்கலாம் அல்லது முக்கிய விவரங்கள் படிக்க முடியாமல் இருக்கலாம்.',
    [
      'Take the photo or scan again in good light, with the document flat.',
      'Keep all four corners and the full page inside the picture.',
      'Make sure every line of text can be read when you zoom in.',
    ],
    [
      'நல்ல வெளிச்சத்தில், ஆவணத்தை தட்டையாக வைத்து மீண்டும் போட்டோ / ஸ்கேன் எடுக்கவும்.',
      'நான்கு மூலைகளும் முழு பக்கமும் படத்தில் வர வேண்டும்.',
      'பெரிதாக்கிப் பார்க்கும்போது ஒவ்வொரு வரியும் தெளிவாகப் படிக்க முடிய வேண்டும்.',
    ],
  ),
  RejectReason(
    'name',
    'Name does not match',
    'பெயர் பொருந்தவில்லை',
    'The name entered differs from the Proof of Identity: a missing middle name, a different spelling, initials written another way, or a different surname.',
    'உள்ளிட்ட பெயர் அடையாளச் சான்றில் உள்ளதிலிருந்து வேறுபடுகிறது: நடுப்பெயர் இல்லை, எழுத்துப்பிழை, இனிஷியல் வேறு விதம், அல்லது குடும்பப் பெயர் வேறு.',
    [
      'Type the name exactly as it is written on the proof, letter for letter.',
      'Write initials the same way as on the proof.',
      'If the proof itself has a different name, use another proof that has the correct name.',
    ],
    [
      'சான்றில் உள்ளபடியே, எழுத்துக்கு எழுத்து பெயரை உள்ளிடவும்.',
      'இனிஷியலையும் சான்றில் உள்ளது போலவே எழுதவும்.',
      'சான்றிலேயே பெயர் வேறாக இருந்தால், சரியான பெயர் உள்ள வேறு சான்றைப் பயன்படுத்தவும்.',
    ],
  ),
  RejectReason(
    'invalid',
    'Document not accepted',
    'ஆவணம் ஏற்கப்படவில்லை',
    'The document is expired, unofficial, or not on the UIDAI list for this kind of update.',
    'ஆவணத்தின் காலம் முடிந்திருக்கலாம், அது அதிகாரப்பூர்வமற்றதாக இருக்கலாம் அல்லது இந்த மாற்றத்துக்கான UIDAI பட்டியலில் இல்லாமல் இருக்கலாம்.',
    [
      'Open the Documents tab in this app and check which documents are accepted for your update.',
      'Use a valid, unexpired, original document from that list.',
    ],
    [
      'இந்த ஆப்பின் "ஆவணங்கள்" பகுதியில் உங்கள் மாற்றத்துக்கு எந்த ஆவணங்கள் ஏற்கப்படும் என்று பார்க்கவும்.',
      'அந்தப் பட்டியலில் உள்ள, காலாவதியாகாத, உண்மையான ஆவணத்தைப் பயன்படுத்தவும்.',
    ],
  ),
  RejectReason(
    'address',
    'Address mistakes',
    'முகவரியில் தவறு',
    'Wrong PIN code, missing house number, wrong locality, spelling mistakes, or an address that does not match the Proof of Address.',
    'தவறான பின்கோடு, வீட்டு எண் விடுபட்டது, ஊர் / பகுதி தவறு, எழுத்துப்பிழை, அல்லது முகவரிச் சான்றுடன் பொருந்தாமை.',
    [
      'Copy the address exactly as it appears on the Proof of Address.',
      'Check the PIN code, house or door number and locality one by one.',
      'Read the address again for spelling mistakes before you submit.',
    ],
    [
      'முகவரிச் சான்றில் உள்ளபடியே முகவரியை உள்ளிடவும்.',
      'பின்கோடு, வீட்டு / கதவு எண், பகுதி ஆகியவற்றை ஒவ்வொன்றாகச் சரிபார்க்கவும்.',
      'சமர்ப்பிக்கும் முன் எழுத்துப்பிழை உள்ளதா என்று மீண்டும் படிக்கவும்.',
    ],
  ),
  RejectReason(
    'biometric',
    'Biometric (fingerprint / iris) failed',
    'பயோமெட்ரிக் (கைரேகை / கருவிழி) தோல்வி',
    'Fingerprints or iris could not be verified. This happens more often with senior citizens, manual labourers and people with worn fingerprints.',
    'கைரேகை அல்லது கருவிழியைச் சரிபார்க்க முடியவில்லை. முதியவர்கள், உடல் உழைப்புத் தொழிலாளர்கள், தேய்ந்த கைரேகை உள்ளவர்களுக்கு இது அதிகம் நடக்கும்.',
    [
      'Visit an Aadhaar centre, where the operator can help with biometric verification.',
      'Use the Centers tab to find the nearest one.',
    ],
    [
      'ஆதார் மையத்துக்குச் செல்லுங்கள்; பயோமெட்ரிக் சரிபார்ப்பில் ஆபரேட்டர் உதவுவார்.',
      '"மையங்கள்" பகுதியில் அருகிலுள்ள மையத்தைத் தேடவும்.',
    ],
  ),
  RejectReason(
    'dob',
    'Date of birth proof',
    'பிறந்த தேதிச் சான்று',
    'The document submitted does not support the date of birth you asked for.',
    'சமர்ப்பித்த ஆவணம் நீங்கள் கேட்ட பிறந்த தேதியை உறுதிப்படுத்தவில்லை.',
    [
      'Submit a valid proof that shows the same date of birth you are requesting.',
      'Check that the document is accurate and up to date.',
    ],
    [
      'நீங்கள் கேட்கும் அதே பிறந்த தேதி உள்ள செல்லுபடியாகும் சான்றைச் சமர்ப்பிக்கவும்.',
      'ஆவணம் சரியானதாகவும் புதியதாகவும் உள்ளதா என்று பார்க்கவும்.',
    ],
  ),
  RejectReason(
    'technical',
    'Incomplete form or technical error',
    'முழுமையற்ற படிவம் / தொழில்நுட்பப் பிழை',
    'The form was incomplete, a wrong file was uploaded, or there was a temporary technical problem.',
    'படிவம் முழுமையாக இல்லை, தவறான கோப்பு பதிவேற்றப்பட்டது, அல்லது தற்காலிகத் தொழில்நுட்பச் சிக்கல்.',
    [
      'Fill in every field and check each uploaded file before you submit.',
      'If nothing looks wrong, submit again a little later.',
    ],
    [
      'எல்லா இடங்களையும் நிரப்பி, பதிவேற்றிய ஒவ்வொரு கோப்பையும் சரிபார்த்த பின் சமர்ப்பிக்கவும்.',
      'தவறு எதுவும் தெரியவில்லை என்றால், சிறிது நேரம் கழித்து மீண்டும் சமர்ப்பிக்கவும்.',
    ],
  ),
];

const rejectSteps = <List<String>>[
  [
    'Check the status on the UIDAI website with your Update Request Number (URN).',
    'உங்கள் URN எண்ணை வைத்து UIDAI இணையதளத்தில் நிலையைப் பாருங்கள்.',
  ],
  [
    'Find the reason below and correct it.',
    'கீழே காரணத்தைக் கண்டுபிடித்து சரிசெய்யுங்கள்.',
  ],
  [
    'Keep the correct supporting documents ready.',
    'சரியான ஆதார ஆவணங்களைத் தயாராக வைத்திருங்கள்.',
  ],
  [
    'Submit a fresh update request. A new request generally needs the fee again.',
    'புதிய மாற்றக் கோரிக்கையைச் சமர்ப்பிக்கவும். பொதுவாக மீண்டும் கட்டணம் செலுத்த வேண்டும்.',
  ],
];

const rejectNoteEn =
    'Your Aadhaar number does not change when a request is rejected. '
    'Keep your acknowledgement slip and keep your registered mobile number active.';
const rejectNoteTa =
    'கோரிக்கை நிராகரிக்கப்பட்டாலும் உங்கள் ஆதார் எண் மாறாது. '
    'ஒப்புகைச் சீட்டை வைத்திருங்கள்; பதிவு செய்த மொபைல் எண் செயலில் இருக்கட்டும்.';
