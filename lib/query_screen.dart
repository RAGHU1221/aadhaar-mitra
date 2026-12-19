import 'package:flutter/material.dart';

import 'centers.dart';
import 'centers_screen.dart';
import 'place_query.dart';
import 'query_engine.dart';
import 'ui.dart';

class QueryScreen extends StatefulWidget {
  final QueryEngine engine;
  final CenterBook book;
  final bool ta;
  const QueryScreen(this.engine, this.book, this.ta, {super.key});

  @override
  State<QueryScreen> createState() => _QueryScreenState();
}

class _QueryScreenState extends State<QueryScreen> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  final _queries = <String>[];
  final _ready = <int>{}; // queries whose answer has "arrived"
  final _ticked = <String>{};
  final _shown = <int, int>{}; // centers on screen for each place query
  late final _places = PlaceQuery(widget.book);

  String get _lang => widget.ta ? 'ta' : 'en';

  void _scrollEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send(String q) {
    final t = q.trim();
    if (t.isEmpty) return;
    final i = _queries.length;
    setState(() => _queries.add(t));
    _text.clear();
    _scrollEnd();
    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      setState(() => _ready.add(i));
      Future.delayed(const Duration(milliseconds: 320), () {
        if (mounted) _scrollEnd();
      });
    });
  }

  void _toggle(String k) =>
      setState(() => _ticked.contains(k) ? _ticked.remove(k) : _ticked.add(k));

  Widget _answer(int i, bool ta) {
    final place = _places.find(_queries[i]);
    if (place == null) {
      return AnswerCard(
        key: ValueKey('a$i'),
        a: widget.engine.ask(_queries[i], lang: _lang),
        ta: ta,
        keyPrefix: 'q$i',
        ticked: _ticked,
        onToggle: _toggle,
        onChip: (c) => _send(c.query),
      );
    }
    final total = place.centers.length;
    final shown = _shown[i] ?? 10;
    return Column(
      key: ValueKey('a$i'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaperCard(
          child: Text(
            total == 0
                ? (ta
                      ? '${place.label}: பொருந்தும் மையம் இல்லை.'
                      : '${place.label}: no matching centers.')
                : (ta
                      ? '${place.label}: $total மையங்கள்'
                      : '${place.label}: $total centers'),
            style: const TextStyle(color: kInk, fontWeight: FontWeight.w700),
          ),
        ),
        for (final c in place.centers.take(shown)) CenterCard(c, ta),
        if (total > shown)
          Keycap(
            ta
                ? 'மேலும் காட்டு (${total - shown})'
                : 'Show more (${total - shown})',
            onTap: () => setState(() => _shown[i] = shown + 10),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ta = widget.ta;
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.all(12),
            children: [
              if (_queries.isEmpty)
                AppearIn(
                  key: const ValueKey('intro'),
                  child: PaperCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ta
                              ? 'ஆதார் ஆவணங்கள் பற்றிக் கேளுங்கள். மையங்களுக்கு பின்கோடு, ஊர், வட்டம் அல்லது மாவட்டம் உள்ளிடுங்கள்.'
                              : 'Ask about Aadhaar documents, or type a pincode, village, taluk or district to see its centers.',
                          style: const TextStyle(color: kInk, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        ChipWrap(
                          widget.engine.starters(_lang),
                          (c) => _send(c.query),
                        ),
                      ],
                    ),
                  ),
                ),
              for (var i = 0; i < _queries.length; i++) ...[
                AppearIn(
                  key: ValueKey('b$i'),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(left: 48, bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFC9BC9E), Color(0xFFD8CCB2)],
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                          bottomLeft: Radius.circular(12),
                          bottomRight: Radius.circular(2),
                        ),
                      ),
                      child: Text(
                        _queries[i],
                        style: const TextStyle(color: kInk),
                      ),
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: ms(context, 260),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: AnimatedSwitcher(
                    duration: ms(context, 300),
                    layoutBuilder: topStackLayout,
                    child: _ready.contains(i)
                        ? _answer(i, ta)
                        : TypingDots(key: ValueKey('t$i')),
                  ),
                ),
              ],
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: const BoxDecoration(
            color: Color(0xFFDDD0B4),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                offset: Offset(0, -2),
                blurRadius: 5,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: InsetBox(
                  child: TextField(
                    controller: _text,
                    onSubmitted: _send,
                    textInputAction: TextInputAction.send,
                    style: const TextStyle(color: kInk),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: ta
                          ? 'எ.கா. பெயர் மாற்ற என்ன ஆவணங்கள் வேண்டும்?'
                          : 'e.g. documents for name change',
                      hintStyle: const TextStyle(color: kSoft),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Keycap(
                ta ? 'அனுப்பு' : 'Send',
                icon: Icons.send,
                top: const Color(0xFF3F8A52),
                bottom: const Color(0xFF2A5F37),
                fg: Colors.white,
                onTap: () => _send(_text.text),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
