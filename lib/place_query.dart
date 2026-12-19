import 'centers.dart';

/// Turns an Ask message such as "Guduvanchery", "603202" or "Madurai district center list"
/// into the centers of that place. Block names are not in the source lists: taluk is used.
class PlaceResult {
  final String label;
  final List<AadhaarCenter> centers;
  const PlaceResult(this.label, this.centers);
}

class PlaceQuery {
  final CenterBook book;
  final _places = <String, List<AadhaarCenter>>{};
  final _pins = <String, List<AadhaarCenter>>{};

  PlaceQuery(this.book) {
    for (final d in book.districts) {
      for (final c in d.centers) {
        _pins.putIfAbsent(c.pincode, () => []).add(c);
        final keys = <String>{_key(d.nameEn), _key(d.nameTa), _key(c.taluk)};
        for (final v in c.vtc.split(' / ')) {
          keys.add(_key(v));
          keys.add(_key(v.replaceAll(RegExp(r'\(.*?\)'), '')));
        }
        keys.remove('');
        for (final k in keys) {
          _places.putIfAbsent(k, () => []).add(c);
        }
      }
    }
    _aliases.forEach((alias, name) {
      final list = _places[_key(name)];
      if (list != null) _places.putIfAbsent(alias, () => list);
    });
  }

  static const _aliases = {
    'trichy': 'Tiruchirappalli',
    'kanyakumari': 'Kanniyakumari',
    'kanchipuram': 'Kancheepuram',
    'nilgiris': 'The Nilgiris',
    'ooty': 'The Nilgiris',
    'tuticorin': 'Thoothukkudi',
    'tiruvarur': 'Thiruvarur',
    'viluppuram': 'Villupuram',
    'tirupathur': 'Tirupattur',
  };

  static const _centerWords = {
    'center',
    'centers',
    'centre',
    'centres',
    'மையம்',
    'மையங்கள்',
  };

  /// Words that say nothing about which place is meant.
  static const _filler = {
    'aadhaar',
    'aadhar',
    'adhar',
    'enrolment',
    'enrollment',
    'list',
    'in',
    'at',
    'near',
    'of',
    'the',
    'show',
    'la',
    'le',
    'il',
    'irukkura',
    'irukkum',
    'venum',
    'kattu',
    'district',
    'dist',
    'taluk',
    'taluka',
    'block',
    'village',
    'town',
    'city',
    'area',
    'pincode',
    'pin',
    'code',
    'ஆதார்',
    'பட்டியல்',
    'மாவட்டம்',
    'வட்டம்',
    'தாலுகா',
    'ஒன்றியம்',
    'கிராமம்',
    'ஊர்',
    'பின்கோடு',
    'அருகில்',
    'உள்ள',
  };

  static String _key(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[\s.\-]+'), '');

  /// Null when the message is not about a place, so that it is answered from the documents list.
  PlaceResult? find(String message) {
    final words = message
        .toLowerCase()
        .split(RegExp(r'[\s,;:?!]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final asksCenter = words.any(_centerWords.contains);
    final rest = words
        .where((w) => !_filler.contains(w) && !_centerWords.contains(w))
        .toList();

    final pins = rest.where(RegExp(r'^\d{6}$').hasMatch).toList();
    rest.removeWhere(pins.contains);

    // Longest run of words first, so that "the nilgiris" or "madurai south" stay together.
    final sets = <List<AadhaarCenter>>[
      for (final p in pins) _pins[p] ?? const [],
    ];
    final names = <String>[...pins];
    var i = 0;
    var unknown = false;
    while (i < rest.length) {
      var end = rest.length;
      while (end > i &&
          !_places.containsKey(_key(rest.sublist(i, end).join()))) {
        end--;
      }
      if (end == i) {
        unknown = true;
        break;
      }
      final name = rest.sublist(i, end).join(' ');
      sets.add(_places[_key(name)]!);
      names.add(name);
      i = end;
    }

    if (unknown) {
      if (!asksCenter) return null;
      // A place that only appears inside an address.
      return PlaceResult(
        rest.join(' '),
        book.search(query: [...pins, ...rest].join(' ')),
      );
    }
    if (sets.isEmpty) return null;

    var hits = sets.first;
    for (final s in sets.skip(1)) {
      final ids = s.map((c) => c.id).toSet();
      hits = hits.where((c) => ids.contains(c.id)).toList();
    }
    return PlaceResult(names.join(', '), hits);
  }
}
