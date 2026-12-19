import 'dart:convert';

/// MIS: the day-wise record of enrollments and what was collected (cash / UPI).
/// Pure Dart (no Flutter) so it can be unit tested. Entries older than 7 days are dropped.

class MisService {
  final String id, en, ta;
  final int fee; // usual amount, filled in when the service is picked
  const MisService(this.id, this.en, this.ta, this.fee);
}

const misServices = <MisService>[
  MisService('demo', 'Demographic Update', 'விவரப் புதுப்பிப்பு', 75),
  MisService('bio', 'Biometric Update', 'பயோமெட்ரிக் புதுப்பிப்பு', 125),
  MisService('freem', 'Free Mandatory Update', 'இலவச கட்டாயப் புதுப்பிப்பு', 0),
  MisService(
    'paidm',
    'Paid Mandatory Update',
    'கட்டணக் கட்டாயப் புதுப்பிப்பு',
    125,
  ),
  MisService('new', 'New Enrollment', 'புதிய பதிவு', 0),
  MisService('doc', 'Document Update', 'ஆவணப் புதுப்பிப்பு', 75),
];

MisService serviceById(String id) => misServices.firstWhere(
  (s) => s.id == id,
  orElse: () => MisService(id, id, id, 0),
);

const misKeepDays = 7; // today and the 6 days before it

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// 12/03/2026 style, for screens and reports.
String dayLabel(String key) {
  final p = key.split('-');
  return p.length == 3 ? '${p[2]}/${p[1]}/${p[0]}' : key;
}

/// 1250000 -> "12,50,000" (Indian grouping).
String inr(int n) {
  final neg = n < 0;
  final s = n.abs().toString();
  if (s.length <= 3) return neg ? '-$s' : s;
  var head = s.substring(0, s.length - 3);
  final out = <String>[];
  while (head.length > 2) {
    out.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  if (head.isNotEmpty) out.insert(0, head);
  return '${neg ? '-' : ''}${out.join(',')},${s.substring(s.length - 3)}';
}

class MisEntry {
  final int id;
  final DateTime at;
  final String service; // MisService.id
  final int amount; // rupees
  final String method; // 'cash' | 'upi'
  const MisEntry(this.id, this.at, this.service, this.amount, this.method);

  String get day => dayKey(at);
  String get time =>
      '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
    'id': id,
    'at': at.toIso8601String(),
    's': service,
    'a': amount,
    'm': method,
  };

  static MisEntry fromJson(Map<String, dynamic> j) {
    final m = j['m'] == 'upi' ? 'upi' : 'cash';
    return MisEntry(
      j['id'] as int,
      DateTime.parse(j['at'] as String),
      j['s'] as String,
      j['a'] as int,
      m,
    );
  }
}

class ServiceTotal {
  int count = 0, amount = 0;
}

class DaySummary {
  final String key;
  final bool closed;
  int count = 0, cash = 0, upi = 0, cashCount = 0, upiCount = 0;
  final byService = <String, ServiceTotal>{};
  DaySummary(this.key, this.closed);
  int get total => cash + upi;
}

class MisBook {
  final List<MisEntry> entries;
  final Set<String> closed; // days whose report is completed
  MisBook([List<MisEntry>? e, Set<String>? c])
    : entries = e ?? [],
      closed = c ?? {};

  bool isClosed(String key) => closed.contains(key);

  /// Adds an entry to the day of [now]. Returns null if that day is already closed.
  MisEntry? add(String service, int amount, String method, DateTime now) {
    if (isClosed(dayKey(now)) || amount < 0) return null;
    var id = now.microsecondsSinceEpoch;
    while (entries.any((e) => e.id == id)) {
      id++;
    }
    final e = MisEntry(
      id,
      now,
      service,
      amount,
      method == 'upi' ? 'upi' : 'cash',
    );
    entries.add(e);
    return e;
  }

  bool remove(int id) {
    final i = entries.indexWhere((e) => e.id == id);
    if (i < 0 || isClosed(entries[i].day)) return false;
    entries.removeAt(i);
    return true;
  }

  void close(String key) => closed.add(key);
  void reopen(String key) => closed.remove(key);

  List<MisEntry> entriesOn(String key) =>
      entries.where((e) => e.day == key).toList()
        ..sort((a, b) => a.at.compareTo(b.at));

  /// The last 7 days, today first.
  static List<String> lastDays(DateTime now) => [
    for (var i = 0; i < misKeepDays; i++)
      dayKey(DateTime(now.year, now.month, now.day - i)),
  ];

  /// Drops everything older than 7 days.
  void purge(DateTime now) {
    final keep = lastDays(now).toSet();
    final oldest = keep.reduce((a, b) => a.compareTo(b) < 0 ? a : b);
    entries.removeWhere((e) => e.day.compareTo(oldest) < 0);
    closed.removeWhere((k) => k.compareTo(oldest) < 0);
  }

  DaySummary summary(String key) {
    final s = DaySummary(key, isClosed(key));
    for (final e in entriesOn(key)) {
      s.count++;
      if (e.method == 'upi') {
        s.upi += e.amount;
        s.upiCount++;
      } else {
        s.cash += e.amount;
        s.cashCount++;
      }
      final t = s.byService.putIfAbsent(e.service, () => ServiceTotal());
      t.count++;
      t.amount += e.amount;
    }
    return s;
  }

  /// Several days added together (for the weekly report).
  DaySummary combined(List<String> keys) {
    final t = DaySummary('', false);
    for (final k in keys) {
      final s = summary(k);
      t.count += s.count;
      t.cash += s.cash;
      t.upi += s.upi;
      t.cashCount += s.cashCount;
      t.upiCount += s.upiCount;
      s.byService.forEach((id, v) {
        final x = t.byService.putIfAbsent(id, () => ServiceTotal());
        x.count += v.count;
        x.amount += v.amount;
      });
    }
    return t;
  }

  String toJsonString() => jsonEncode({
    'v': 1,
    'entries': [for (final e in entries) e.toJson()],
    'closed': closed.toList()..sort(),
  });

  static MisBook fromJsonString(String s) {
    final m = jsonDecode(s) as Map<String, dynamic>;
    final es = <MisEntry>[];
    for (final j in (m['entries'] as List? ?? const [])) {
      try {
        es.add(MisEntry.fromJson(j as Map<String, dynamic>));
      } catch (_) {} // skip a damaged row, keep the rest
    }
    return MisBook(es, {
      for (final k in (m['closed'] as List? ?? const [])) k as String,
    });
  }

  String _q(String s) =>
      s.contains(RegExp(r'[",\n]')) ? '"${s.replaceAll('"', '""')}"' : s;

  /// A spreadsheet file: one row per entry, then the day-wise totals.
  String csv(List<String> keys) {
    final b = StringBuffer('\uFEFFDate,Time,Service,Payment,Amount\r\n');
    for (final k in keys) {
      for (final e in entriesOn(k)) {
        b.write(
          '${dayLabel(k)},${e.time},${_q(serviceById(e.service).en)},'
          '${e.method == 'upi' ? 'UPI' : 'Cash'},${e.amount}\r\n',
        );
      }
    }
    b.write('\r\nDate,Entries,Cash,UPI,Total,Status\r\n');
    for (final k in keys) {
      final s = summary(k);
      b.write(
        '${dayLabel(k)},${s.count},${s.cash},${s.upi},${s.total},'
        '${s.closed ? 'Closed' : 'Open'}\r\n',
      );
    }
    if (keys.length > 1) {
      final t = combined(keys);
      b.write('TOTAL,${t.count},${t.cash},${t.upi},${t.total},\r\n');
    }
    return b.toString();
  }
}
