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
      'If fingers or iris cannot be captured (injury, amputation, deformity), ask the operator to enrol under the biometric exception process, which needs supervisor authentication.',
      'Use the Centers tab to find the nearest one.',
    ],
    [
      'ஆதார் மையத்துக்குச் செல்லுங்கள்; பயோமெட்ரிக் சரிபார்ப்பில் ஆபரேட்டர் உதவுவார்.',
      'காயம், விரல் இழப்பு, குறைபாடு காரணமாகக் கைரேகை / கருவிழி பதிவாகவில்லை என்றால், பயோமெட்ரிக் விதிவிலக்கு முறையில் (மேற்பார்வையாளர் அங்கீகாரத்துடன்) பதிவு செய்யுமாறு ஆபரேட்டரிடம் கேளுங்கள்.',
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
  RejectReason(
    'selfattest',
    'Not self-attested / wrong document',
    'சுயசான்று இல்லை / தவறான ஆவணம்',
    'For online (SSUP) or postal updates, the supporting documents must be self-attested and the right proof must be uploaded. A wrong proof, a document that is not self-attested, or a document that is not in your own name gets the request rejected.',
    'இணைய (SSUP) அல்லது தபால் மூலம் மாற்றம் செய்யும்போது ஆவணங்களில் சுயசான்று (கையொப்பம்) இருக்க வேண்டும்; சரியான சான்றையும் பதிவேற்ற வேண்டும். தவறான சான்று, சுயசான்று இல்லாத ஆவணம், அல்லது உங்கள் பெயரில் இல்லாத ஆவணம் இருந்தால் கோரிக்கை நிராகரிக்கப்படும்.',
    [
      'Self-attest (sign) each document copy the way UIDAI asks before you scan or post it.',
      'Upload the right proof: an identity proof for a name change, an address proof for an address change.',
      'Use a document that is in the name of the Aadhaar holder.',
    ],
    [
      'ஸ்கேன் செய்யும் / தபாலில் அனுப்பும் முன், UIDAI கேட்கும் முறைப்படி ஒவ்வொரு ஆவண நகலிலும் சுயசான்று (கையொப்பம்) இடவும்.',
      'சரியான சான்றைப் பதிவேற்றவும்: பெயர் மாற்றத்துக்கு அடையாளச் சான்று, முகவரி மாற்றத்துக்கு முகவரிச் சான்று.',
      'ஆதார் வைத்திருப்பவரின் பெயரில் உள்ள ஆவணத்தைப் பயன்படுத்தவும்.',
    ],
  ),
  RejectReason(
    'translit',
    'Spelling / language (transliteration) error',
    'எழுத்துப்பெயர்ப்பு (மொழி) பிழை',
    'The English and the local language (Tamil) versions of the name or address do not match each other, or a word was converted wrongly from one language to the other.',
    'பெயர் அல்லது முகவரியின் ஆங்கிலப் பதிப்பும் உள்ளூர் மொழி (தமிழ்) பதிப்பும் ஒன்றோடொன்று பொருந்தவில்லை, அல்லது ஒரு மொழியிலிருந்து மற்றொன்றுக்கு மாற்றும்போது சொல் தவறாக மாறியுள்ளது.',
    [
      'Read the Tamil and the English spelling side by side: both must say the same name and address.',
      'Check and confirm every spelling on the screen with the operator before you finish.',
    ],
    [
      'தமிழ், ஆங்கில எழுத்துக்கூட்டலை அருகருகே படியுங்கள்: இரண்டும் ஒரே பெயர், ஒரே முகவரியைக் குறிக்க வேண்டும்.',
      'முடிக்கும் முன் திரையில் உள்ள ஒவ்வொரு எழுத்துக்கூட்டலையும் ஆபரேட்டருடன் சேர்ந்து சரிபார்த்து உறுதி செய்யவும்.',
    ],
  ),
  RejectReason(
    'duplicate',
    'Duplicate enrolment / same biometrics',
    'இரட்டைப் பதிவு / ஒரே பயோமெட்ரிக்',
    'The system found that this person, or the same fingerprints and iris, is already enrolled. This can be an earlier enrolment of your own, and it can also happen with identical twins whose biometrics look alike.',
    'இந்த நபர் அல்லது அதே கைரேகை, கருவிழி ஏற்கனவே பதிவாகியுள்ளதாக அமைப்பு கண்டுபிடித்துள்ளது. இது உங்களின் முந்தைய பதிவாக இருக்கலாம்; ஒரே மாதிரியான பயோமெட்ரிக் உள்ள இரட்டையர்களுக்கும் இது நடக்கலாம்.',
    [
      'UIDAI advises not to enrol again when the rejection is for duplicate enrolment.',
      'Get your earlier enrolment ID or Aadhaar number from the resident portal (or at an Aadhaar centre) and download the e-Aadhaar.',
      'If you never enrolled before, or for twins, visit a centre or call UIDAI on 1947 with your details.',
    ],
    [
      'இரட்டைப் பதிவுக்காக நிராகரிக்கப்பட்டால் மீண்டும் பதிவு செய்ய வேண்டாம் என்று UIDAI அறிவுறுத்துகிறது.',
      'முந்தைய பதிவு எண் (EID) அல்லது ஆதார் எண்ணை resident portal-இல் (அல்லது ஆதார் மையத்தில்) பெற்று e-Aadhaar பதிவிறக்கவும்.',
      'முன்பு பதிவு செய்யவில்லை என்றால், அல்லது இரட்டையர்களுக்கு, மையத்துக்குச் செல்லுங்கள் அல்லது விவரங்களுடன் UIDAI-ஐ 1947-இல் அழையுங்கள்.',
    ],
  ),
  RejectReason(
    'enrolfail',
    'New enrolment rejected (quality / technical)',
    'புதிய பதிவு நிராகரிப்பு (தரம் / தொழில்நுட்பம்)',
    'Aadhaar generation involves several quality checks. A new enrolment can be rejected for quality or other technical reasons, for example poor biometric capture, an incomplete name or address, abusive words in the name or address, or a photo that is of an object, of another photo, or does not match the age of the person.',
    'ஆதார் உருவாக்கத்தில் பல தரச் சோதனைகள் உள்ளன. கைரேகை சரியாகப் பதிவாகாதது, முழுமையற்ற பெயர் / முகவரி, பெயர் அல்லது முகவரியில் தகாத சொற்கள், பொருளின் படம் / படத்தின் படம் / வயதுக்குப் பொருந்தாத புகைப்படம் போன்ற தரம் / தொழில்நுட்பக் காரணங்களுக்காகப் புதிய பதிவு நிராகரிக்கப்படலாம்.',
    [
      'If you got an SMS that the enrolment is rejected for quality or technical reasons, UIDAI recommends enrolling again at a centre.',
      'Before you finish, check every detail on the screen with the operator.',
      'Keep your acknowledgement slip (enrolment ID) and call UIDAI on 1947 if you are not sure.',
    ],
    [
      'தரம் / தொழில்நுட்பக் காரணத்துக்காக பதிவு நிராகரிக்கப்பட்டதாக SMS வந்தால், மையத்தில் மீண்டும் பதிவு செய்யுமாறு UIDAI பரிந்துரைக்கிறது.',
      'முடிக்கும் முன் திரையில் உள்ள ஒவ்வொரு விவரத்தையும் ஆபரேட்டருடன் சரிபார்க்கவும்.',
      'ஒப்புகைச் சீட்டை (பதிவு எண்) வைத்திருங்கள்; சந்தேகம் இருந்தால் UIDAI-ஐ 1947-இல் அழையுங்கள்.',
    ],
  ),
  RejectReason(
    'copy',
    'Photocopy used instead of the original',
    'அசல் ஆவணத்துக்குப் பதிலாக நகல்',
    'UIDAI rejects a request when a photocopy of the Proof of Identity or Proof of Address was used instead of the original document.',
    'அடையாளச் சான்று அல்லது முகவரிச் சான்றின் அசல் ஆவணத்துக்குப் பதிலாக நகல் (ஜெராக்ஸ்) பயன்படுத்தினால் UIDAI கோரிக்கையை நிராகரிக்கும்.',
    [
      'Take the original documents to the centre. The operator scans them and gives them back to you.',
      'For an online update, upload a clear colour scan of the original document.',
      'Check that the document is on the UIDAI list of supporting documents.',
    ],
    [
      'அசல் ஆவணங்களை மையத்துக்கு எடுத்துச் செல்லுங்கள். ஆபரேட்டர் ஸ்கேன் செய்து அவற்றைத் திருப்பித் தருவார்.',
      'இணையத்தில் மாற்றம் செய்தால், அசல் ஆவணத்தின் தெளிவான வண்ண ஸ்கேனைப் பதிவேற்றவும்.',
      'ஆவணம் UIDAI ஆதார ஆவணப் பட்டியலில் உள்ளதா என்று பார்க்கவும்.',
    ],
  ),
  RejectReason(
    'limit',
    'Update limit exceeded',
    'மாற்ற வரம்பு தாண்டியது',
    'Aadhaar allows a name update twice, a gender update once and a date of birth update once in a lifetime. A further request for the same detail is rejected as limit exceeded.',
    'ஆதாரில் பெயரை இரண்டு முறை, பாலினத்தை ஒரு முறை, பிறந்த தேதியை ஒரு முறை மட்டுமே வாழ்நாளில் மாற்ற முடியும். அதே விவரத்துக்கு மீண்டும் கோரினால் வரம்பு தாண்டியதாக நிராகரிக்கப்படும்.',
    [
      'Name: you need a Gazette notification for the name change, with a photo ID that has your old name (or a marriage certificate, divorce decree or adoption certificate).',
      'Gender: a medical certificate or a transgender ID card is needed.',
      'After the rejection, call UIDAI on 1947 or email help@uidai.gov.in with your EID and ask for exception processing through the regional office. For date of birth, exceptions are given only in special cases.',
    ],
    [
      'பெயர்: பெயர் மாற்றத்துக்கான அரசிதழ் (Gazette) அறிவிப்பும், பழைய பெயருடன் புகைப்பட அடையாளச் சான்றும் (அல்லது திருமணச் சான்றிதழ், விவாகரத்து ஆணை, தத்தெடுப்புச் சான்றிதழ்) தேவை.',
      'பாலினம்: மருத்துவச் சான்றிதழ் அல்லது திருநங்கை அடையாள அட்டை தேவை.',
      'நிராகரிப்புக்குப் பின் 1947-இல் அழையுங்கள் அல்லது உங்கள் EID உடன் help@uidai.gov.in-க்கு மின்னஞ்சல் அனுப்பி, மண்டல அலுவலகம் மூலம் விதிவிலக்குப் பரிசீலனை கேளுங்கள். பிறந்த தேதிக்கு சிறப்பு நிலைகளில் மட்டுமே விதிவிலக்கு தரப்படும்.',
    ],
  ),
  RejectReason(
    'relation',
    'Relationship (family head / child) proof mismatch',
    'உறவுச் சான்று பொருந்தவில்லை',
    'In a Head of Family (HoF) or child enrolment or update, the details in the form do not match the Proof of Relationship document, or the document does not show both people.',
    'குடும்பத் தலைவர் (HoF) அடிப்படையிலான அல்லது குழந்தைப் பதிவு / மாற்றத்தில், படிவத்தில் உள்ள விவரங்கள் உறவுச் சான்றுடன் பொருந்தவில்லை, அல்லது ஆவணத்தில் இருவரின் பெயரும் இல்லை.',
    [
      'Use a valid relationship document that shows both the Head of Family and the applicant. The family head must come to the centre too.',
      'The head of family name and Aadhaar number in the form must match the head\'s Aadhaar letter exactly.',
      'For a child born on or after 1 October 2023, a birth certificate is mandatory. For a child below 5, the parent or guardian must already have Aadhaar, and their name and Aadhaar number are required.',
    ],
    [
      'குடும்பத் தலைவர், விண்ணப்பதாரர் இருவரையும் காட்டும் செல்லுபடியாகும் உறவுச் சான்றைப் பயன்படுத்தவும். குடும்பத் தலைவரும் மையத்துக்கு வர வேண்டும்.',
      'படிவத்தில் உள்ள குடும்பத் தலைவரின் பெயர், ஆதார் எண் அவரது ஆதார் கடிதத்துடன் சரியாகப் பொருந்த வேண்டும்.',
      '1 அக்டோபர் 2023-க்குப் பின் பிறந்த குழந்தைக்கு பிறப்புச் சான்றிதழ் கட்டாயம். 5 வயதுக்குக் கீழ் உள்ள குழந்தைக்கு பெற்றோர் / பாதுகாவலருக்கு ஆதார் இருக்க வேண்டும்; அவர்களின் பெயர், ஆதார் எண் தேவை.',
    ],
  ),
];

const rejectSteps = <List<String>>[
  [
    'Check the status on the UIDAI website with your Update Request Number (URN) or enrolment ID (EID).',
    'உங்கள் URN (மாற்றம்) அல்லது EID (பதிவு) எண்ணை வைத்து UIDAI இணையதளத்தில் நிலையைப் பாருங்கள்.',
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
    'Submit a fresh update request, or enrol again if it was a new enrolment. A new update request generally needs the fee again, and a rejected online update is not refunded.',
    'புதிய மாற்றக் கோரிக்கையைச் சமர்ப்பிக்கவும்; புதிய பதிவு என்றால் மீண்டும் பதிவு செய்யவும். புதிய மாற்றக் கோரிக்கைக்கு பொதுவாக மீண்டும் கட்டணம் செலுத்த வேண்டும்; இணையத்தில் நிராகரிக்கப்பட்ட மாற்றத்துக்கு கட்டணம் திரும்பத் தரப்படாது.',
  ],
  [
    'Still stuck? Call UIDAI toll free on 1947 or email help@uidai.gov.in with your UID / EID / URN.',
    'இன்னும் தீரவில்லையா? உங்கள் UID / EID / URN உடன் UIDAI-ஐ 1947 (கட்டணமில்லா) எண்ணில் அழையுங்கள் அல்லது help@uidai.gov.in-க்கு மின்னஞ்சல் அனுப்புங்கள்.',
  ],
];

const rejectNoteEn =
    'Your Aadhaar number does not change when a request is rejected. '
    'Keep your acknowledgement slip and keep your registered mobile number active. '
    'An update can take up to 90 days, so a request that is still pending is not rejected.';
const rejectNoteTa =
    'கோரிக்கை நிராகரிக்கப்பட்டாலும் உங்கள் ஆதார் எண் மாறாது. '
    'ஒப்புகைச் சீட்டை வைத்திருங்கள்; பதிவு செய்த மொபைல் எண் செயலில் இருக்கட்டும். '
    'மாற்றத்துக்கு 90 நாட்கள் வரை ஆகலாம்; எனவே இன்னும் நிலுவையில் உள்ள கோரிக்கை நிராகரிக்கப்பட்டது அல்ல.';
