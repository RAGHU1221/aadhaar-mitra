import 'dart:convert';

/// One Aadhaar center from assets/data/centers.json.
class AadhaarCenter {
  final Map<String, dynamic> _j;
  AadhaarCenter(this._j);

  String _t(String k, String lang) {
    final m = _j[k];
    return m is Map ? (m[lang] ?? m['en']).toString() : (m ?? '').toString();
  }

  String get id => _j['id'] as String;
  String name(String lang) => _t('name', lang);
  String district(String lang) => _t('district', lang);
  String taluk(String lang) => _t('taluk', lang);
  String address(String lang) => _t('address', lang);
  String get districtKey => (_j['district'] as Map)['en'] as String;
  String? get phone => _j['phone'] as String?;
  double? get lat => (_j['lat'] as num?)?.toDouble();
  double? get lng => (_j['lng'] as num?)?.toDouble();
  bool get sample => _j['sample'] == true;
  List<String> get services => [for (final s in _j['services'] as List) s as String];
  List<int> get days => [for (final d in _j['days'] as List) d as int]..sort();

  int _mins(String k) {
    final p = ((_j['hours'] as Map)[k] as String).split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  String get openText => (_j['hours'] as Map)['open'] as String;
  String get closeText => (_j['hours'] as Map)['close'] as String;

  /// weekday: 1 = Monday ... 7 = Sunday (same as DateTime.weekday).
  bool isOpenAt(DateTime t) {
    if (!days.contains(t.weekday)) return false;
    final m = t.hour * 60 + t.minute;
    return m >= _mins('open') && m < _mins('close');
  }

  String daysLabel(String lang) {
    const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const ta = ['திங்', 'செவ்', 'புத', 'வியா', 'வெள்', 'சனி', 'ஞாயி'];
    final n = lang == 'ta' ? ta : en;
    final d = days;
    if (d.isEmpty) return '';
    final contiguous = d.last - d.first == d.length - 1;
    if (contiguous && d.length > 1) return '${n[d.first - 1]}–${n[d.last - 1]}';
    return d.map((x) => n[x - 1]).join(', ');
  }
}

class CenterBook {
  final List<AadhaarCenter> centers;
  CenterBook(this.centers);

  factory CenterBook.fromJson(String s) {
    final m = jsonDecode(s) as Map<String, dynamic>;
    return CenterBook([
      for (final c in m['centers'] as List) AadhaarCenter(c as Map<String, dynamic>),
    ]);
  }

  /// English district name -> label in [lang], in file order.
  Map<String, String> districts(String lang) {
    final out = <String, String>{};
    for (final c in centers) {
      out.putIfAbsent(c.districtKey, () => c.district(lang));
    }
    return out;
  }

  List<AadhaarCenter> filter({String? district, bool openNow = false, DateTime? now}) {
    final t = now ?? DateTime.now();
    return [
      for (final c in centers)
        if ((district == null || c.districtKey == district) && (!openNow || c.isOpenAt(t))) c,
    ];
  }
}
