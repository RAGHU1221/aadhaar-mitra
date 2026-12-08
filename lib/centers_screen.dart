import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'centers.dart';
import 'ui.dart';

const _svcLabels = {
  'enrolment': ['Enrolment', 'புதிய சேர்க்கை'],
  'update': ['Update', 'திருத்தம்'],
  'biometric': ['Biometric', 'பயோமெட்ரிக்'],
};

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
  String? _district;
  bool _openNow = false;

  @override
  Widget build(BuildContext context) {
    final ta = widget.ta;
    final lang = ta ? 'ta' : 'en';
    final now = DateTime.now();
    final list = widget.book.filter(district: _district, openNow: _openNow, now: now);
    final districts = widget.book.districts(lang);

    return ListView(padding: const EdgeInsets.all(12), children: [
      PaperCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Keycap(ta ? 'என் அருகில் (Google Maps)' : 'Near me (Google Maps)',
              icon: Icons.my_location,
              top: const Color(0xFF4F86D8),
              bottom: const Color(0xFF2A5AA8),
              fg: Colors.white,
              onTap: () => _open(Uri.parse(
                  'https://www.google.com/maps/search/?api=1&query=Aadhaar+enrolment+center+near+me'))),
          const SizedBox(height: 14),
          InsetBox(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: _district,
                isExpanded: true,
                dropdownColor: kCard,
                style: const TextStyle(color: kInk, fontSize: 14),
                items: [
                  DropdownMenuItem<String?>(value: null, child: Text(ta ? 'அனைத்து மாவட்டங்கள்' : 'All districts')),
                  for (final e in districts.entries)
                    DropdownMenuItem<String?>(value: e.key, child: Text(e.value)),
                ],
                onChanged: (v) => setState(() => _district = v),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Keycap(ta ? 'இப்போது திறந்திருப்பவை' : 'Open now',
                compact: true,
                icon: _openNow ? Icons.check_box : Icons.check_box_outline_blank,
                top: _openNow ? const Color(0xFF3F8A52) : const Color(0xFFF9F3E5),
                bottom: _openNow ? const Color(0xFF2A5F37) : const Color(0xFFD9CCB0),
                fg: _openNow ? Colors.white : kInk,
                onTap: () => setState(() => _openNow = !_openNow)),
          ),
        ]),
      ),
      if (list.isEmpty)
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(ta ? 'பொருந்தும் மையம் இல்லை.' : 'No matching centers.',
              style: const TextStyle(color: kSoft)),
        ),
      for (var k = 0; k < list.length; k++)
        AppearIn(
            key: ValueKey(list[k].id),
            delayMs: k * 70,
            child: _card(list[k], lang, ta, list[k].isOpenAt(now))),
    ]);
  }

  Widget _card(AadhaarCenter c, String lang, bool ta, bool open) {
    return PaperCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Text(c.name(lang),
                  style: const TextStyle(color: kInk, fontSize: 15, fontWeight: FontWeight.w700))),
          const SizedBox(width: 8),
          Led(open ? (ta ? 'திறந்துள்ளது' : 'OPEN') : (ta ? 'மூடப்பட்டது' : 'CLOSED'), open),
        ]),
        if (c.sample) ...[const SizedBox(height: 6), Stamp(ta ? 'மாதிரி தரவு' : 'SAMPLE DATA', kAmber)],
        const SizedBox(height: 8),
        Text(c.address(lang), style: const TextStyle(color: kInk, fontSize: 13)),
        const SizedBox(height: 4),
        Text('${c.daysLabel(lang)}, ${c.openText} - ${c.closeText}',
            style: const TextStyle(color: kSoft, fontSize: 12)),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final s in c.services)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                  color: const Color(0xFFE7D7B0), borderRadius: BorderRadius.circular(4)),
              child: Text((_svcLabels[s] ?? [s, s])[ta ? 1 : 0],
                  style: const TextStyle(color: Color(0xFF5A3519), fontSize: 11)),
            ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          if (c.phone != null) ...[
            Expanded(
                child: Keycap(ta ? 'அழை' : 'Call',
                    icon: Icons.phone,
                    onTap: () => _open(Uri(scheme: 'tel', path: c.phone)))),
            const SizedBox(width: 10),
          ],
          if (c.lat != null && c.lng != null)
            Expanded(
              child: Keycap(ta ? 'வழி' : 'Directions',
                  icon: Icons.directions,
                  top: const Color(0xFF4F86D8),
                  bottom: const Color(0xFF2A5AA8),
                  fg: Colors.white,
                  onTap: () => _open(Uri.parse(
                      'https://www.google.com/maps/dir/?api=1&destination=${c.lat},${c.lng}'))),
            ),
        ]),
      ]),
    );
  }
}
