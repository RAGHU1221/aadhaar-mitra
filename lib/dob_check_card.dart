import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'affidavit.dart';
import 'affidavit_form.dart';
import 'affidavit_output.dart';
import 'dob_engine.dart';
import 'query_engine.dart';
import 'ui.dart';

/// "DOB: Old -> New": pick both dates and see the documents and affidavits UIDAI's SOP asks for.
class DobCheckCard extends StatefulWidget {
  final QueryEngine engine;
  final bool ta;
  const DobCheckCard(this.engine, this.ta, {super.key});

  @override
  State<DobCheckCard> createState() => _DobCheckCardState();
}

class _DobCheckCardState extends State<DobCheckCard> {
  late final DobEngine _de = DobEngine(widget.engine);
  final _year = TextEditingController();
  final _ticked = <String>{};
  DateTime? _old, _new;
  String _res = 'resident';
  String _status = 'unsure';
  bool _updated = false;
  bool _operator = false;
  bool _shown = false;

  @override
  void dispose() {
    _year.dispose();
    super.dispose();
  }

  Future<void> _pick(bool old) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: (old ? _old : _new) ?? DateTime(now.year - 20, 1, 1),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (d != null) setState(() => old ? _old = d : _new = d);
  }

  DobInput? _input() {
    if (_old == null || _new == null) return null;
    return DobInput(
      oldDob: _old!,
      newDob: _new!,
      today: DateTime.now(),
      residency: _res,
      status: _status,
      updatedBefore: _updated,
      operatorError: _operator,
      enrolYear: int.tryParse(_year.text.trim()),
    );
  }

  /// Opens the fill-in form for the affidavit; the PDF is made when the form is submitted.
  Future<void> _download(String letter) async {
    final i = _input();
    if (i == null) return;
    final title = Affidavit.buildDob(
      letter,
      oldDob: i.oldDob,
      newDob: i.newDob,
      updatedBefore: i.updatedBefore,
    ).annexure;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AffidavitFormScreen(
          letter: letter,
          title: title,
          ta: widget.ta,
          prefill: AffidavitFields.prefillDob(
            letter,
            updatedBefore: i.updatedBefore,
            status: i.status,
          ),
          onCreate: (values, format, topCm) async {
            final spec = Affidavit.buildDob(
              letter,
              oldDob: i.oldDob,
              newDob: i.newDob,
              updatedBefore: i.updatedBefore,
              values: values,
            );
            await shareAffidavitFile(spec, format, topCm);
            if (!spec.nonEnglish) return null;
            return widget.ta
                ? 'ஆங்கிலம் அல்லாத எழுத்துகள் வெற்றிடமாக விடப்பட்டன. ஆங்கிலப் பெரிய எழுத்துகளில் உள்ளிடுங்கள்.'
                : 'Entries in other scripts were left blank. Type them in English block letters.';
          },
        ),
      ),
    );
  }

  Widget _pill(String label, bool on, VoidCallback tap) => Keycap(
    label,
    compact: true,
    top: on ? kLeatherTop : const Color(0xFFF9F3E5),
    bottom: on ? kLeatherBottom : const Color(0xFFD9CCB0),
    fg: on ? const Color(0xFFF6E7C8) : kInk,
    onTap: tap,
  );

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(
      t,
      style: const TextStyle(
        color: kSoft,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ta = widget.ta;
    final lang = ta ? 'ta' : 'en';
    final input = _input();
    String d(DateTime? x, String empty) => x == null ? empty : DobEngine.fmt(x);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ta ? 'பிறந்த தேதி: பழைய → புதிய' : 'Date of birth: Old → New',
                style: const TextStyle(
                  color: kInk,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              _label(
                ta
                    ? 'ஆதாரில் தற்போதுள்ள பிறந்த தேதி'
                    : 'Date of birth now in Aadhaar',
              ),
              Keycap(
                d(_old, ta ? 'தேதியைத் தேர்ந்தெடுங்கள்' : 'Pick date'),
                icon: Icons.event,
                compact: true,
                onTap: () => _pick(true),
              ),
              _label(
                ta
                    ? 'சரியான (புதிய) பிறந்த தேதி'
                    : 'Correct (new) date of birth',
              ),
              Keycap(
                d(_new, ta ? 'தேதியைத் தேர்ந்தெடுங்கள்' : 'Pick date'),
                icon: Icons.event_available,
                compact: true,
                onTap: () => _pick(false),
              ),
              _label(ta ? 'யார்' : 'Who'),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (final r in const [
                    ['resident', 'Indian resident', 'இந்தியாவில் வசிப்பவர்'],
                    ['nri', 'NRI', 'NRI'],
                    [
                      'foreign',
                      'Resident foreigner',
                      'வெளிநாட்டவர் (இங்கு வசிப்பவர்)',
                    ],
                  ])
                    _pill(
                      ta ? r[2] : r[1],
                      _res == r[0],
                      () => setState(() => _res = r[0]),
                    ),
                ],
              ),
              _label(
                ta
                    ? 'ஆதாரில் இந்தத் தேதி எப்படிப் பதிவு?'
                    : 'How does Aadhaar hold this date?',
              ),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (final r in const [
                    [
                      'declared',
                      "Declared / approximate",
                      "'declared / approximate'",
                    ],
                    [
                      'bc',
                      'Verified: Birth Certificate',
                      'உறுதி: பிறப்புச் சான்றிதழ்',
                    ],
                    ['other', 'Verified: other document', 'உறுதி: வேறு ஆவணம்'],
                    ['unsure', 'Not sure', 'தெரியாது'],
                  ])
                    _pill(
                      ta ? r[2] : r[1],
                      _status == r[0],
                      () => setState(() => _status = r[0]),
                    ),
                ],
              ),
              _label(
                ta
                    ? 'முன்பு பிறந்த தேதியைப் புதுப்பித்துள்ளீர்களா?'
                    : 'Has the date been updated before?',
              ),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  _pill(
                    ta ? 'இல்லை' : 'No',
                    !_updated,
                    () => setState(() => _updated = false),
                  ),
                  _pill(
                    ta ? 'ஆம்' : 'Yes',
                    _updated,
                    () => setState(() => _updated = true),
                  ),
                ],
              ),
              _label(
                ta
                    ? 'ஆதார் எடுத்த ஆண்டு (விருப்பம்)'
                    : 'Year Aadhaar was made (optional)',
              ),
              InsetBox(
                child: TextField(
                  controller: _year,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: kInk),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: ta ? 'எ.கா. 2013' : 'e.g. 2013',
                    hintStyle: const TextStyle(color: kSoft),
                  ),
                ),
              ),
              _label(ta ? 'சிறப்பு நிலை' : 'Special situation'),
              _pill(
                ta
                    ? 'ஆபரேட்டர் தவறு: முன்பு கொடுத்த ஆவணத்தில் புதிய தேதி உள்ளது'
                    : 'Operator error: my earlier document shows the new date',
                _operator,
                () => setState(() => _operator = !_operator),
              ),
              const SizedBox(height: 16),
              Keycap(
                ta ? 'ஆவணங்களைக் காட்டு' : 'Show documents',
                icon: Icons.fact_check,
                top: const Color(0xFF3F8A52),
                bottom: const Color(0xFF2A5F37),
                fg: Colors.white,
                onTap: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  setState(() {
                    _shown = true;
                    _ticked.clear();
                  });
                },
              ),
            ],
          ),
        ),
        if (_shown && input == null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              ta
                  ? 'இரு தேதிகளையும் தேர்ந்தெடுங்கள்.'
                  : 'Pick both dates first.',
              style: const TextStyle(color: kSoft),
            ),
          ),
        if (_shown && input != null)
          AppearIn(
            child: AnswerCard(
              a: _de.answer(input, lang: lang),
              ta: ta,
              keyPrefix: 'b',
              ticked: _ticked,
              onToggle: (k) => setState(
                () => _ticked.contains(k) ? _ticked.remove(k) : _ticked.add(k),
              ),
              onChip: (_) {},
              onForm: _download,
            ),
          ),
      ],
    );
  }
}
