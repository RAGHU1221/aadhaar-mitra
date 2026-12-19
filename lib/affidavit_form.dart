import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'affidavit.dart';
import 'formatters.dart';
import 'ui.dart';

/// "Fill the affidavit": asks for every detail the annexure needs (names in CAPITAL letters, as
/// Aadhaar records them), then calls [onCreate] with the typed values, the chosen file format
/// ('pdf' or 'docx') and the space to leave at the top for the stamp. Nothing is saved or sent anywhere.
/// [onCreate] returns a message to show (or null) once the file has been created.
class AffidavitFormScreen extends StatefulWidget {
  final String letter, title;
  final bool ta;
  final Map<String, String> prefill;
  final Future<String?> Function(
    Map<String, String> values,
    String format,
    double topCm,
  )
  onCreate;
  const AffidavitFormScreen({
    super.key,
    required this.letter,
    required this.title,
    required this.ta,
    required this.prefill,
    required this.onCreate,
  });

  @override
  State<AffidavitFormScreen> createState() => _AffidavitFormScreenState();
}

class _AffidavitFormScreenState extends State<AffidavitFormScreen> {
  late final List<FieldDef> _fields = AffidavitFields.forLetter(widget.letter);
  final _ctl = <String, TextEditingController>{};
  final _choice = <String, String>{};
  final _date = <String, DateTime>{};
  final _top = TextEditingController(text: '5');
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final f in _fields) {
      final pre = widget.prefill[f.key] ?? '';
      if (f.kind == 'choice') {
        if (pre.isNotEmpty) _choice[f.key] = pre;
      } else if (f.kind == 'date') {
        final d = DateTime.tryParse(pre);
        if (d != null) _date[f.key] = d;
      } else {
        _ctl[f.key] = TextEditingController(text: pre);
      }
    }
  }

  @override
  void dispose() {
    for (final c in _ctl.values) {
      c.dispose();
    }
    _top.dispose();
    super.dispose();
  }

  Map<String, String> _values() => {
    for (final e in _ctl.entries) e.key: e.value.text.trim(),
    ..._choice,
    for (final e in _date.entries)
      e.key: e.value.toIso8601String().substring(0, 10),
  };

  String? _validate() {
    final ta = widget.ta;
    for (final f in _fields) {
      if (f.kind != 'aadhaar') continue;
      final digits = (_ctl[f.key]?.text ?? '').replaceAll(RegExp(r'\D'), '');
      if (digits.isNotEmpty && digits.length != 12) {
        return ta
            ? 'ஆதார் எண் 12 இலக்கங்களாக இருக்க வேண்டும்.'
            : 'An Aadhaar number must have 12 digits.';
      }
    }
    return null;
  }

  Future<void> _create(String format) async {
    if (_busy) return;
    final err = _validate();
    setState(() => _error = err);
    if (err != null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final topCm = (double.tryParse(_top.text.trim()) ?? 5.0)
        .clamp(2.5, 12.0)
        .toDouble();
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final msg = await widget.onCreate(_values(), format, topCm);
      if (msg != null) messenger.showSnackBar(SnackBar(content: Text(msg)));
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.ta
                ? 'கோப்பை உருவாக்க முடியவில்லை.'
                : 'Could not create the file.',
          ),
        ),
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  Widget _pill(String label, bool on, VoidCallback tap) => Keycap(
    label,
    compact: true,
    top: on ? kLeatherTop : const Color(0xFFF9F3E5),
    bottom: on ? kLeatherBottom : const Color(0xFFD9CCB0),
    fg: on ? const Color(0xFFF6E7C8) : kInk,
    onTap: tap,
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        color: kSoft,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _field(FieldDef f) {
    final ta = widget.ta;
    final caps = f.caps;
    final capNote = caps == 'upper'
        ? (ta ? ' (பெரிய எழுத்துகளில்)' : ' (CAPITAL letters)')
        : (caps == 'title'
              ? (ta
                    ? ' (ஒவ்வொரு சொல்லின் முதல் எழுத்து பெரிய எழுத்து)'
                    : ' (First Letter Capital)')
              : '');
    Widget input;
    if (f.kind == 'choice') {
      input = Wrap(
        spacing: 8,
        runSpacing: 10,
        children: [
          for (final o in f.options)
            _pill(ta ? o[2] : o[1], _choice[f.key] == o[0], () {
              setState(() {
                if (_choice[f.key] == o[0]) {
                  _choice.remove(f.key);
                } else {
                  _choice[f.key] = o[0];
                }
              });
            }),
        ],
      );
    } else if (f.kind == 'date') {
      final d = _date[f.key];
      input = Wrap(
        spacing: 8,
        runSpacing: 10,
        children: [
          Keycap(
            d == null
                ? (ta ? 'தேதியைத் தேர்ந்தெடுங்கள்' : 'Pick date')
                : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}',
            icon: Icons.event,
            compact: true,
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: d ?? now,
                firstDate: DateTime(1900),
                lastDate: DateTime(now.year + 1, 12, 31),
              );
              if (picked != null) setState(() => _date[f.key] = picked);
            },
          ),
          if (d != null)
            _pill(
              ta ? 'அழி' : 'Clear',
              false,
              () => setState(() => _date.remove(f.key)),
            ),
        ],
      );
    } else {
      input = InsetBox(
        child: TextField(
          controller: _ctl[f.key],
          keyboardType: f.kind == 'aadhaar'
              ? TextInputType.number
              : TextInputType.text,
          textCapitalization: caps == 'upper'
              ? TextCapitalization.characters
              : (caps == 'title'
                    ? TextCapitalization.words
                    : TextCapitalization.none),
          inputFormatters: [
            if (f.kind == 'aadhaar') ...[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(12),
            ],
            if (caps == 'upper') const UpperCaseFormatter(),
            if (caps == 'title') const TitleCaseFormatter(),
          ],
          minLines: f.kind == 'multi' ? 2 : 1,
          maxLines: f.kind == 'multi' ? 4 : 1,
          style: const TextStyle(color: kInk),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: f.kind == 'aadhaar'
                ? (ta ? '12 இலக்கங்கள்' : '12 digits')
                : (ta ? f.hintTa : f.hintEn),
            hintStyle: const TextStyle(color: kSoft),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_label('${ta ? f.ta : f.en}$capNote'), input],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ta = widget.ta;
    return Scaffold(
      body: Column(
        children: [
          LeatherHeader(
            ta ? 'விவரங்களை நிரப்புங்கள்' : 'Fill the affidavit',
            trailing: Keycap(
              ta ? 'பின்' : 'Back',
              icon: Icons.arrow_back,
              compact: true,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                PaperCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          color: kInk,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ta
                            ? 'நீங்கள் உள்ளிடுவது இந்த ஃபோனிலேயே இருக்கும். எங்கும் சேமிக்கப்படாது, அனுப்பப்படாது. பெயர்கள் ஆதார் பதிவுபோல் பெரிய எழுத்துகளில் தானாக மாறும். விடுபட்டவை வெற்றிடக் கோடுகளாக இருக்கும்; கையால் நிரப்பலாம்.'
                            : 'What you type stays on this phone. It is not saved or sent anywhere. Names turn into CAPITAL letters automatically, as Aadhaar records them. Anything left empty stays a blank line to fill by hand.',
                        style: const TextStyle(
                          color: kSoft,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                PaperCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [for (final f in _fields) _field(f)],
                  ),
                ),
                PaperCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ta
                            ? 'முத்திரைத் தாள் அச்சு அமைப்பு'
                            : 'Stamp paper print layout',
                        style: const TextStyle(
                          color: kInk,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      _label(
                        ta
                            ? 'மேலே முத்திரைக்காக விட வேண்டிய இடம் (செ.மீ.)'
                            : 'Space to leave at the top for the stamp (cm)',
                      ),
                      InsetBox(
                        child: TextField(
                          controller: _top,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.]'),
                            ),
                          ],
                          style: const TextStyle(color: kInk),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: '5',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ta
                            ? 'A4 அளவு, Times New Roman, 1.5 வரி இடைவெளி. இடது ஓரம் 3 செ.மீ., வலது 2 செ.மீ. முதலில் சாதாரண தாளில் சோதனை அச்சிட்டு, முத்திரை மறையாதவாறு இடத்தை மாற்றுங்கள்.'
                            : 'A4, Times New Roman, 1.5 line spacing, left margin 3 cm and right 2 cm. Test-print on plain paper first and change the space so the stamp is not covered.',
                        style: const TextStyle(
                          color: kSoft,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: kRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                Keycap(
                  _busy
                      ? (ta ? 'உருவாக்குகிறது...' : 'Creating...')
                      : (ta
                            ? 'PDF உருவாக்கு (முத்திரைத் தாள்)'
                            : 'Create PDF (stamp paper)'),
                  icon: Icons.picture_as_pdf,
                  top: const Color(0xFF3F8A52),
                  bottom: const Color(0xFF2A5F37),
                  fg: Colors.white,
                  onTap: () => _create('pdf'),
                ),
                const SizedBox(height: 12),
                Keycap(
                  ta
                      ? 'Word கோப்பு உருவாக்கு (.docx)'
                      : 'Create Word file (.docx)',
                  icon: Icons.description,
                  top: const Color(0xFF4F86D8),
                  bottom: const Color(0xFF2A5AA8),
                  fg: Colors.white,
                  onTap: () => _create('docx'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
