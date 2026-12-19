import 'package:flutter/material.dart';

import 'dob_check_card.dart';
import 'name_check_card.dart';
import 'query_engine.dart';
import 'ui.dart';

class _Tile {
  final String key, en, ta;
  final IconData icon;
  const _Tile(this.key, this.icon, this.en, this.ta);
}

const _tiles = [
  _Tile(
    'namecheck',
    Icons.compare_arrows,
    'Old → New name',
    'பழைய → புதிய பெயர்',
  ),
  _Tile(
    'dobcheck',
    Icons.event_repeat,
    'DOB: Old → New',
    'பிறந்த தேதி: பழைய → புதிய',
  ),
  _Tile('enrol', Icons.person_add, 'New Aadhaar', 'புதிய ஆதார்'),
  _Tile('name', Icons.badge, 'Name change', 'பெயர் மாற்றம்'),
  _Tile('address', Icons.home, 'Address change', 'முகவரி மாற்றம்'),
  _Tile('dob', Icons.cake, 'Date of birth', 'பிறந்த தேதி'),
  _Tile('relationship', Icons.family_restroom, 'Relationship', 'உறவு'),
];

class DocumentsScreen extends StatefulWidget {
  final QueryEngine engine;
  final bool ta;
  const DocumentsScreen(this.engine, this.ta, {super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  Answer Function(String lang)? _cur;
  String? _sel;
  int _ver = 0; // changes on every new answer so the switcher cross-fades
  final _ticked = <String>{};

  String get _lang => widget.ta ? 'ta' : 'en';

  void _toggle(String k) =>
      setState(() => _ticked.contains(k) ? _ticked.remove(k) : _ticked.add(k));

  void _show(Answer Function(String lang) f, {String? sel}) => setState(() {
    _sel = sel ?? _sel;
    _ticked.clear();
    _ver++;
    _cur = f;
  });

  Widget _tileKey(_Tile t, bool ta) => Keycap(
    ta ? t.ta : t.en,
    icon: t.icon,
    top: _sel == t.key ? kLeatherTop : const Color(0xFFF9F3E5),
    bottom: _sel == t.key ? kLeatherBottom : const Color(0xFFD9CCB0),
    fg: _sel == t.key ? const Color(0xFFF6E7C8) : kInk,
    onTap: () => (t.key == 'namecheck' || t.key == 'dobcheck')
        ? setState(() {
            _sel = t.key;
            _cur = null;
            _ticked.clear();
            _ver++;
          })
        : _show((l) => widget.engine.forService(t.key, lang: l), sel: t.key),
  );

  @override
  Widget build(BuildContext context) {
    final ta = widget.ta;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ta ? 'என்ன செய்ய வேண்டும்?' : 'What do you need?',
                style: const TextStyle(
                  color: kInk,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 12,
                children: [
                  for (var k = 0; k < _tiles.length; k++)
                    AppearIn(delayMs: k * 60, child: _tileKey(_tiles[k], ta)),
                ],
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: ms(context, 260),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: ms(context, 300),
            layoutBuilder: topStackLayout,
            child: _sel == 'namecheck'
                ? NameCheckCard(
                    widget.engine,
                    ta,
                    key: const ValueKey('namecheck'),
                  )
                : _sel == 'dobcheck'
                ? DobCheckCard(
                    widget.engine,
                    ta,
                    key: const ValueKey('dobcheck'),
                  )
                : _cur != null
                ? AnswerCard(
                    key: ValueKey('a$_ver'),
                    a: _cur!(_lang),
                    ta: ta,
                    keyPrefix: 'd',
                    ticked: _ticked,
                    onToggle: _toggle,
                    onChip: (c) =>
                        _show((l) => widget.engine.ask(c.query, lang: l)),
                  )
                : Padding(
                    key: const ValueKey('hint'),
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      ta
                          ? 'மேலே ஒன்றைத் தேர்ந்தெடுங்கள். தேவையான ஆவணங்களின் பட்டியல் வரும்; எடுத்துச் செல்வதைத் தொட்டுக் குறித்துக்கொள்ளலாம்.'
                          : 'Pick one above to see the documents you need. Tap a document to tick it off as you collect it.',
                      style: const TextStyle(color: kSoft),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
