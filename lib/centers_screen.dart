import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'centers.dart';
import 'ui.dart';

Future<void> _open(Uri u) async {
  try {
    await launchUrl(u, mode: LaunchMode.externalApplication);
  } catch (_) {}
}

class CentersScreen extends StatefulWidget {
  final CenterBook book;
  final bool ta;
  const CentersScreen(this.book, this.ta, {super.key});

  @override
  State<CentersScreen> createState() => _CentersScreenState();
}

class _CentersScreenState extends State<CentersScreen> {
  String? _district, _taluk, _kind;
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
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

  Widget _dropdown(
    String? value,
    String allLabel,
    Map<String, String> items,
    void Function(String?) change,
  ) => InsetBox(
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String?>(
        value: value,
        isExpanded: true,
        dropdownColor: kCard,
        style: const TextStyle(color: kInk, fontSize: 14),
        items: [
          DropdownMenuItem<String?>(value: null, child: Text(allLabel)),
          for (final e in items.entries)
            DropdownMenuItem<String?>(value: e.key, child: Text(e.value)),
        ],
        onChanged: change,
      ),
    ),
  );

  String _date(String iso) {
    final p = iso.split('-');
    return p.length == 3 ? '${p[2]}/${p[1]}/${p[0]}' : iso;
  }

  @override
  Widget build(BuildContext context) {
    final ta = widget.ta;
    final book = widget.book;
    final results = book.search(
      district: _district,
      taluk: _taluk,
      kind: _kind,
      query: _q.text,
    );
    final dist = _district == null
        ? null
        : book.districts.firstWhere((d) => d.nameEn == _district);

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: results.length + 2,
      itemBuilder: (context, i) {
        if (i == 0) return _header(ta, book, dist, results.length);
        if (i == results.length + 1) return _footer(ta, book);
        final c = results[i - 1];
        return AppearIn(
          key: ValueKey(c.id),
          delayMs: ((i - 1) % 6) * 50,
          child: CenterCard(c, ta),
        );
      },
    );
  }

  Widget _header(bool ta, CenterBook book, DistrictData? dist, int count) {
    return PaperCard(
      key: const ValueKey('centers-header'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Keycap(
            ta ? 'என் அருகில் (Google Maps)' : 'Near me (Google Maps)',
            icon: Icons.my_location,
            top: const Color(0xFF4F86D8),
            bottom: const Color(0xFF2A5AA8),
            fg: Colors.white,
            onTap: () => _open(
              Uri.parse(
                'https://www.google.com/maps/search/?api=1&query=Aadhaar+enrolment+center+near+me',
              ),
            ),
          ),
          const SizedBox(height: 14),
          _dropdown(
            _district,
            ta ? 'அனைத்து மாவட்டங்கள்' : 'All districts',
            {
              for (final d in book.districts)
                d.nameEn: '${d.label(ta)} (${d.centers.length})',
            },
            (v) => setState(() {
              _district = v;
              _taluk = null;
            }),
          ),
          if (dist != null) ...[
            const SizedBox(height: 10),
            _dropdown(
              _taluk,
              ta ? 'அனைத்து வட்டங்கள் (தாலுகா)' : 'All taluks',
              {for (final t in dist.taluks) t: t},
              (v) => setState(() => _taluk = v),
            ),
          ],
          const SizedBox(height: 10),
          InsetBox(
            child: TextField(
              controller: _q,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: kInk),
              decoration: InputDecoration(
                border: InputBorder.none,
                icon: const Icon(Icons.search, color: kSoft, size: 20),
                hintText: ta
                    ? 'பெயர், பகுதி அல்லது பின்கோடு தேடுங்கள்'
                    : 'Search name, area or pincode',
                hintStyle: const TextStyle(color: kSoft),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: [
              _pill(
                ta ? 'அனைத்தும்' : 'All',
                _kind == null,
                () => setState(() => _kind = null),
              ),
              for (final k in AadhaarCenter.kinds)
                _pill(
                  AadhaarCenter.kindLabel(k, ta),
                  _kind == k,
                  () => setState(() => _kind = _kind == k ? null : k),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            ta ? '$count மையங்கள்' : '$count centers',
            style: const TextStyle(color: kInk, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            ta
                ? 'இந்தப் பட்டியலில் நேரம், தொலைபேசி எண் இல்லை. செல்லும் முன் உறுதிசெய்யுங்கள்.'
                : 'This list has no timings or phone numbers. Check before you go.',
            style: const TextStyle(color: kSoft, fontSize: 12),
          ),
          if (count == 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                ta ? 'பொருந்தும் மையம் இல்லை.' : 'No matching centers.',
                style: const TextStyle(
                  color: kRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _footer(bool ta, CenterBook book) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 4, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (book.notAdded.isNotEmpty)
          Text(
            ta
                ? 'இந்த மாவட்டங்களின் பட்டியல் இன்னும் சேர்க்கப்படவில்லை: ${book.notAdded.map((d) => d.ta).join(', ')}. அவற்றுக்கு "என் அருகில்" பயன்படுத்துங்கள்.'
                : 'Not added yet: ${book.notAdded.map((d) => d.en).join(', ')}. Use "Near me" for these.',
            style: const TextStyle(color: kSoft, fontSize: 12, height: 1.4),
          ),
        const SizedBox(height: 8),
        Text(
          ta
              ? 'ஆதாரம்: Bhuvan Aadhaar Centers, ${_date(book.asOf)}'
              : 'Source: ${book.source}, ${_date(book.asOf)}',
          style: const TextStyle(color: kSoft, fontSize: 11),
        ),
      ],
    ),
  );
}

/// One center with Directions and Copy address. Used here and on the Ask tab.
class CenterCard extends StatelessWidget {
  final AadhaarCenter c;
  final bool ta;
  const CenterCard(this.c, this.ta, {super.key});

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.name,
            style: const TextStyle(
              color: kInk,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFE7D7B0),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              AadhaarCenter.kindLabel(c.kind, ta),
              style: const TextStyle(color: Color(0xFF5A3519), fontSize: 11),
            ),
          ),
          const SizedBox(height: 8),
          if (c.address.isNotEmpty)
            Text(c.address, style: const TextStyle(color: kInk, fontSize: 13))
          else
            Text(
              ta ? 'முகவரி பட்டியலில் இல்லை' : 'Address not given in the list',
              style: const TextStyle(
                color: kSoft,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            '${c.vtc} · ${c.taluk} · ${c.district} · ${c.pincode}',
            style: const TextStyle(color: kSoft, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Keycap(
                  ta ? 'வழி' : 'Directions',
                  icon: Icons.directions,
                  top: const Color(0xFF4F86D8),
                  bottom: const Color(0xFF2A5AA8),
                  fg: Colors.white,
                  onTap: () => _open(
                    Uri.https('www.google.com', '/maps/search/', {
                      'api': '1',
                      'query': c.mapQuery,
                    }),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Keycap(
                  ta ? 'முகவரி நகல்' : 'Copy address',
                  icon: Icons.copy,
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(ClipboardData(text: c.copyText));
                    messenger.showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 2),
                        content: Text(
                          ta ? 'முகவரி நகலெடுக்கப்பட்டது' : 'Address copied',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
