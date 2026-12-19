import 'package:flutter/material.dart';

import 'affidavit.dart';
import 'affidavit_form.dart';
import 'affidavit_output.dart';
import 'formatters.dart';
import 'name_engine.dart';
import 'query_engine.dart';
import 'ui.dart';

/// "Old name -> New name": type both names and see the documents UIDAI's SOP asks for.
class NameCheckCard extends StatefulWidget {
  final QueryEngine engine;
  final bool ta;
  const NameCheckCard(this.engine, this.ta, {super.key});

  @override
  State<NameCheckCard> createState() => _NameCheckCardState();
}

class _NameCheckCardState extends State<NameCheckCard> {
  late final NameEngine _ne = NameEngine(widget.engine);
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _ticked = <String>{};
  bool _minor = false;
  bool _shown = false;
  String? _reason;

  static const _reasons = [
    ['h', 'Marriage / divorce', 'திருமணம் / விவாகரத்து'],
    ['i', 'Gender change', 'பாலின மாற்றம்'],
    ['f', 'Data entry error', 'தரவு உள்ளீட்டுப் பிழை'],
    ['g', 'Regional-language error', 'பிராந்திய மொழிப் பிழை'],
  ];

  /// Opens the fill-in form for the affidavit; the PDF is made when the form is submitted.
  Future<void> _download(String letter) async {
    final title = Affidavit.build(
      letter,
      oldName: _old.text,
      newName: _new.text,
      minor: _minor,
    ).annexure;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AffidavitFormScreen(
          letter: letter,
          title: title,
          ta: widget.ta,
          prefill: AffidavitFields.prefillName(letter, _old.text, _new.text),
          onCreate: (values, format, topCm) async {
            final spec = Affidavit.build(
              letter,
              oldName: _old.text,
              newName: _new.text,
              minor: _minor,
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

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    super.dispose();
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

  Widget _field(TextEditingController c, String hint, {bool upper = false}) =>
      InsetBox(
        child: TextField(
          controller: c,
          onChanged: (_) => setState(() {}),
          textCapitalization: upper
              ? TextCapitalization.characters
              : TextCapitalization.none,
          inputFormatters: [if (upper) const UpperCaseFormatter()],
          style: const TextStyle(color: kInk),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: hint,
            hintStyle: const TextStyle(color: kSoft),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final ta = widget.ta;
    final lang = ta ? 'ta' : 'en';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ta ? 'பழைய பெயர் → புதிய பெயர்' : 'Old name → New name',
                style: const TextStyle(
                  color: kInk,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              _label(
                ta
                    ? 'ஆதாரில் தற்போதுள்ள பெயர் (ஆதாரில் உள்ளபடியே)'
                    : 'Name now in Aadhaar (exactly as it is shown)',
              ),
              _field(_old, ta ? 'எ.கா. K RAGHU' : 'e.g. K RAGHU'),
              _label(
                ta
                    ? 'விரும்பும் புதிய பெயர் (பெரிய எழுத்துகளில்)'
                    : 'Name you want (CAPITAL letters)',
              ),
              _field(
                _new,
                ta ? 'எ.கா. KANNAN RAGHU' : 'e.g. KANNAN RAGHU',
                upper: true,
              ),
              _label(
                ta
                    ? 'ஆதார் வைத்திருப்பவரின் வயது'
                    : 'Age of the Aadhaar holder',
              ),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  _pill(
                    ta ? '18 மற்றும் மேல்' : '18 and above',
                    !_minor,
                    () => setState(() => _minor = false),
                  ),
                  _pill(
                    ta ? '18-க்குக் கீழ்' : 'Below 18',
                    _minor,
                    () => setState(() => _minor = true),
                  ),
                ],
              ),
              _label(
                ta
                    ? 'சிறப்பு காரணம் (பொருந்தினால் மட்டும்)'
                    : 'Special reason (only if it applies)',
              ),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (final r in _reasons)
                    _pill(
                      ta ? r[2] : r[1],
                      _reason == r[0],
                      () => setState(
                        () => _reason = _reason == r[0] ? null : r[0],
                      ),
                    ),
                ],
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
        if (_shown)
          AppearIn(
            child: AnswerCard(
              a: _ne.answer(
                _old.text,
                _new.text,
                minor: _minor,
                reason: _reason,
                lang: lang,
              ),
              ta: ta,
              keyPrefix: 'n',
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
