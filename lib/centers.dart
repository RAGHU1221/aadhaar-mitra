import 'dart:convert';

/// One Aadhaar center from assets/data/centers.json (built from the Bhuvan Aadhaar Centers lists).
class AadhaarCenter {
  final String id, district, taluk, vtc, name, address, pincode, kind;
  final String _hay;

  AadhaarCenter(
    this.id,
    this.district,
    this.taluk,
    this.vtc,
    this.name,
    this.address,
    this.pincode,
  ) : kind = kindOf(name),
      _hay = '$name $address $vtc $taluk $pincode'.toLowerCase();

  /// Who runs the center, worked out from its name:
  /// post | csc | elcot | tactv | icds | uidai (Aadhaar Seva Kendra) | bank | other
  static String kindOf(String name) {
    final l = name.toLowerCase();
    if (l.contains('department of post') || l.contains('post office'))
      return 'post';
    if (l.contains('csc')) return 'csc';
    if (l.contains('elcot')) return 'elcot';
    if (l.contains('tactv')) return 'tactv';
    if (l.contains('icds')) return 'icds';
    if (l.contains('uidai') || l.contains('seva kendra')) return 'uidai';
    if (l.contains('bank')) return 'bank';
    return 'other';
  }

  static const kinds = [
    'post',
    'bank',
    'csc',
    'elcot',
    'tactv',
    'icds',
    'uidai',
    'other',
  ];
  static const _kindLabels = {
    'post': ['Post Office', 'அஞ்சல் அலுவலகம்'],
    'bank': ['Bank', 'வங்கி'],
    'csc': ['CSC', 'CSC'],
    'elcot': ['ELCOT', 'ELCOT'],
    'tactv': ['TACTV', 'TACTV'],
    'icds': ['ICDS', 'ICDS'],
    'uidai': ['Aadhaar Seva Kendra', 'ஆதார் சேவா கேந்திரா'],
    'other': ['BSNL / other', 'BSNL / பிற'],
  };
  static String kindLabel(String kind, bool ta) =>
      (_kindLabels[kind] ?? [kind, kind])[ta ? 1 : 0];

  String _join(List<String> parts) =>
      parts.where((p) => p.isNotEmpty).join(', ');

  /// For the Google Maps search.
  String get mapQuery =>
      _join([name, address, vtc, taluk, district, 'Tamil Nadu $pincode']);

  /// For "copy address".
  String get copyText =>
      _join([name, address, vtc, taluk, district]) + ' - $pincode';
}

class DistrictName {
  final String en, ta;
  const DistrictName(this.en, this.ta);
}

class DistrictData {
  final String nameEn, nameTa;
  final List<AadhaarCenter> centers;
  const DistrictData(this.nameEn, this.nameTa, this.centers);

  String label(bool ta) => ta ? nameTa : nameEn;

  List<String> get taluks =>
      (centers.map((c) => c.taluk).toSet().toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase())));
}

class CenterBook {
  final List<DistrictData> districts;
  final List<DistrictName>
  notAdded; // Tamil Nadu districts that have no list yet
  final String source, asOf;
  CenterBook(this.districts, this.notAdded, this.source, this.asOf);

  factory CenterBook.fromJson(String s) {
    final m = jsonDecode(s) as Map<String, dynamic>;
    final ds = <DistrictData>[];
    for (final d in m['districts'] as List) {
      final en = d['en'] as String;
      var i = 0;
      ds.add(
        DistrictData(en, d['ta'] as String, [
          for (final r in d['rows'] as List)
            AadhaarCenter(
              '$en-${i++}',
              en,
              r[0] as String,
              r[1] as String,
              r[2] as String,
              r[3] as String,
              r[4] as String,
            ),
        ]),
      );
    }
    final have = ds.map((d) => d.nameEn).toSet();
    return CenterBook(
      ds,
      [
        for (final a in m['all'] as List)
          if (!have.contains(a['en']))
            DistrictName(a['en'] as String, a['ta'] as String),
      ],
      m['source'] as String,
      m['asOf'] as String,
    );
  }

  int get total => districts.fold(0, (n, d) => n + d.centers.length);

  /// Every word of [query] must appear in the center's name, address, area, taluk or pincode.
  List<AadhaarCenter> search({
    String? district,
    String? taluk,
    String? kind,
    String query = '',
  }) {
    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final out = <AadhaarCenter>[];
    for (final d in districts) {
      if (district != null && d.nameEn != district) continue;
      for (final c in d.centers) {
        if (taluk != null && c.taluk != taluk) continue;
        if (kind != null && c.kind != kind) continue;
        if (words.every((w) => c._hay.contains(w))) out.add(c);
      }
    }
    return out;
  }
}
