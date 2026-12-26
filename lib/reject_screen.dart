import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import 'reject_guide.dart';
import 'reject_match.dart';
import 'ui.dart';

/// "Rejected?" tab: photograph (or paste) the error message from the status page and see the
/// cause and the fix, or pick the kind of error by hand.
class RejectScreen extends StatefulWidget {
  final bool ta;
  const RejectScreen(this.ta, {super.key});

  @override
  State<RejectScreen> createState() => _RejectScreenState();
}

class _RejectScreenState extends State<RejectScreen> {
  String? _reason;
  final _msgCtl = TextEditingController();
  List<RejectMatch>? _found; // null until a message has been checked
  bool _busy = false;

  bool get _ta => widget.ta;
  String _t(String en, String ta) => _ta ? ta : en;

  @override
  void dispose() {
    _msgCtl.dispose();
    super.dispose();
  }

  void _msg(String s) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(duration: const Duration(seconds: 3), content: Text(s)),
    );

  Future<void> _openUidai() async {
    try {
      await launchUrl(
        Uri.parse('https://myaadhaar.uidai.gov.in/CheckAadhaarStatus'),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      if (mounted)
        _msg(_t('Could not open the browser', 'உலாவியைத் திறக்க முடியவில்லை'));
    }
  }

  /// Reads the text in a photo or screenshot of the error message (on this phone).
  Future<void> _read(ImageSource source) async {
    setState(() => _busy = true);
    final rec = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final f = await ImagePicker().pickImage(source: source);
      if (f == null) return;
      final result = await rec.processImage(InputImage.fromFilePath(f.path));
      if (!mounted) return;
      final text = result.text.trim();
      setState(() {
        _msgCtl.text = text;
        _found = text.isEmpty ? null : matchRejection(text);
      });
      if (text.isEmpty) {
        _msg(
          _t(
            'No text found in the picture. Try again or type the message.',
            'படத்தில் எழுத்து கிடைக்கவில்லை. மீண்டும் முயலவும் அல்லது செய்தியை டைப் செய்யவும்.',
          ),
        );
      }
    } catch (_) {
      if (mounted)
        _msg(
          _t(
            'Could not read this picture',
            'இந்தப் படத்தைப் படிக்க முடியவில்லை',
          ),
        );
    } finally {
      await rec.close();
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _pill(String label, bool on, VoidCallback tap) => Keycap(
    label,
    compact: true,
    top: on ? kLeatherTop : const Color(0xFFF9F3E5),
    bottom: on ? kLeatherBottom : const Color(0xFFD9CCB0),
    fg: on ? const Color(0xFFF6E7C8) : kInk,
    onTap: tap,
  );

  Widget _title(String s) => Text(
    s,
    style: const TextStyle(
      color: kInk,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    ),
  );

  Widget _bullet(String s, {Color color = kInk}) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('• ', style: TextStyle(color: color)),
        Expanded(
          child: Text(s, style: TextStyle(color: color, fontSize: 13)),
        ),
      ],
    ),
  );

  Widget _detail(RejectReason r) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        _ta ? r.ta : r.en,
        style: const TextStyle(
          color: kInk,
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        _t('Why it happens', 'ஏன் நடக்கிறது'),
        style: const TextStyle(color: kInk, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 2),
      Text(
        _ta ? r.causeTa : r.causeEn,
        style: const TextStyle(color: kInk, fontSize: 13),
      ),
      const SizedBox(height: 8),
      Text(
        _t('How to fix it', 'எப்படி சரிசெய்வது'),
        style: const TextStyle(color: kGreen, fontWeight: FontWeight.w700),
      ),
      for (final s in (_ta ? r.fixTa : r.fixEn)) _bullet(s),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final sel = _reason == null
        ? null
        : rejectReasons.firstWhere((r) => r.id == _reason);
    final found = _found;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // ---- what to do first
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _title(
                _t(
                  'Enrolment / update rejected?',
                  'ஆதார் பதிவு / மாற்றம் நிராகரிக்கப்பட்டதா?',
                ),
              ),
              const SizedBox(height: 4),
              for (var i = 0; i < rejectSteps.length; i++)
                _bullet('${i + 1}. ${rejectSteps[i][_ta ? 1 : 0]}'),
              const SizedBox(height: 10),
              Keycap(
                _t('Check status on UIDAI', 'UIDAI-இல் நிலை பார்க்க'),
                icon: Icons.open_in_new,
                onTap: _openUidai,
              ),
              const SizedBox(height: 8),
              Text(
                _ta ? rejectNoteTa : rejectNoteEn,
                style: const TextStyle(color: kSoft, fontSize: 12),
              ),
            ],
          ),
        ),

        // ---- read the error message
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _title(_t('Read my error message', 'என் பிழைச் செய்தியைப் படி')),
              const SizedBox(height: 4),
              Text(
                _t(
                  'After you check the status, take a photo or screenshot of the error message. The app reads it on this phone and shows the solution. You can also type or paste the message.',
                  'நிலையைப் பார்த்த பின் வரும் பிழைச் செய்தியை போட்டோ / ஸ்கிரீன்ஷாட் எடுக்கவும். ஆப் இந்த போனிலேயே படித்து தீர்வு காட்டும். செய்தியை டைப் செய்தும் / ஒட்டியும் தரலாம்.',
                ),
                style: const TextStyle(color: kSoft, fontSize: 12),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Keycap(
                      _t('Camera', 'கேமரா'),
                      icon: Icons.photo_camera,
                      onTap: () {
                        if (!_busy) _read(ImageSource.camera);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Keycap(
                      _t('Gallery', 'கேலரி'),
                      icon: Icons.photo_library,
                      onTap: () {
                        if (!_busy) _read(ImageSource.gallery);
                      },
                    ),
                  ),
                ],
              ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: LinearProgressIndicator(),
                ),
              const SizedBox(height: 10),
              InsetBox(
                child: TextField(
                  controller: _msgCtl,
                  minLines: 2,
                  maxLines: 6,
                  style: const TextStyle(color: kInk, fontSize: 13),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: _t(
                      'Error message (read from the photo, or type / paste here)',
                      'பிழைச் செய்தி (போட்டோவில் இருந்து வரும்; அல்லது டைப் / ஒட்டவும்)',
                    ),
                    hintStyle: const TextStyle(color: kSoft),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Keycap(
                _t('Find solution', 'தீர்வு காண்'),
                icon: Icons.search,
                onTap: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  setState(() => _found = matchRejection(_msgCtl.text));
                },
              ),
              if (found != null) ...[
                const SizedBox(height: 12),
                if (found.isEmpty)
                  Text(
                    _t(
                      'Could not match this message. Pick the kind of error below, or visit an Aadhaar centre.',
                      'இந்தச் செய்தியைப் பொருத்த முடியவில்லை. கீழே பிழை வகையைத் தேர்வு செய்யவும் அல்லது ஆதார் மையத்துக்குச் செல்லவும்.',
                    ),
                    style: const TextStyle(color: kRed, fontSize: 13),
                  )
                else ...[
                  Text(
                    found.length > 1
                        ? _t('Most likely causes', 'அதிக வாய்ப்புள்ள காரணங்கள்')
                        : _t('Most likely cause', 'அதிக வாய்ப்புள்ள காரணம்'),
                    style: const TextStyle(color: kSoft, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  for (final m in found) ...[
                    _detail(m.reason),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${_t('Matched words', 'பொருந்திய சொற்கள்')}: ${m.hits.join(', ')}',
                        style: const TextStyle(color: kSoft, fontSize: 11),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    _t(
                      'This is a best guess from the words in the message. If it looks wrong, pick the error type below.',
                      'இது செய்தியில் உள்ள சொற்களை வைத்த ஊகம். தவறாகத் தெரிந்தால் கீழே பிழை வகையைத் தேர்வு செய்யவும்.',
                    ),
                    style: const TextStyle(color: kSoft, fontSize: 11),
                  ),
                ],
              ],
            ],
          ),
        ),

        // ---- pick the error type by hand
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _title(_t('What kind of error?', 'என்ன வகைப் பிழை?')),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (final r in rejectReasons)
                    _pill(
                      _ta ? r.ta : r.en,
                      _reason == r.id,
                      () => setState(
                        () => _reason = _reason == r.id ? null : r.id,
                      ),
                    ),
                ],
              ),
              if (sel != null) ...[const SizedBox(height: 12), _detail(sel)],
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
