import 'package:flutter_test/flutter_test.dart';
import 'package:aadhaar_mitra/mis_store.dart';

void main() {
  final t0 = DateTime(2026, 12, 18, 10, 30);

  test('cash and UPI totals for a day', () {
    final b = MisBook();
    b.add('new', 100, 'cash', t0);
    b.add('demo', 75, 'upi', t0.add(const Duration(minutes: 5)));
    b.add('new', 100, 'upi', t0.add(const Duration(minutes: 9)));
    final s = b.summary('2026-12-18');
    expect(
      [s.count, s.cash, s.upi, s.total, s.cashCount, s.upiCount],
      [3, 100, 175, 275, 1, 2],
    );
    expect(s.byService['new']!.count, 2);
    expect(s.byService['new']!.amount, 200);
    expect([for (final v in misServices) v.fee], [75, 125, 0, 125, 0, 75]);
  });

  test('a closed day takes no changes until it is reopened', () {
    final b = MisBook();
    final e = b.add('new', 100, 'cash', t0)!;
    b.close('2026-12-18');
    expect(b.add('new', 10, 'cash', t0), isNull);
    expect(b.remove(e.id), isFalse);
    b.reopen('2026-12-18');
    expect(b.remove(e.id), isTrue);
    expect(b.entries, isEmpty);
  });

  test('only the last 7 days are kept', () {
    final b = MisBook();
    for (var i = 0; i < 10; i++) {
      b.add('new', 10, 'cash', DateTime(2026, 12, 18 - i, 11));
    }
    b.close('2026-12-10');
    b.close('2026-12-15');
    b.purge(t0);
    expect(b.entries.length, 7);
    expect(b.entriesOn('2026-12-12').length, 1);
    expect(b.entriesOn('2026-12-11'), isEmpty);
    expect(b.closed, {'2026-12-15'});
    expect(MisBook.lastDays(t0).first, '2026-12-18');
    expect(MisBook.lastDays(t0).last, '2026-12-12');
    expect(
      MisBook.lastDays(DateTime(2027, 1, 2)).last,
      '2026-12-27',
    ); // across the year end
  });

  test('saved data comes back the same, damaged rows are skipped', () {
    final b = MisBook();
    b.add('doc', 25, 'upi', t0);
    b.add('bio', 75, 'cash', t0.add(const Duration(minutes: 1)));
    b.close('2026-12-18');
    final c = MisBook.fromJsonString(b.toJsonString());
    expect(c.entries.length, 2);
    expect(c.summary('2026-12-18').total, 100);
    expect(c.isClosed('2026-12-18'), isTrue);
    final bad = MisBook.fromJsonString(
      '{"entries":[{"id":1},{"id":2,"at":"2026-12-18T10:00:00","s":"new","a":5,"m":"upi"}]}',
    );
    expect(bad.entries.length, 1);
  });

  test('csv has every entry and the day totals', () {
    final b = MisBook();
    b.add('new', 100, 'cash', t0);
    b.add('paidm', 30, 'upi', t0.add(const Duration(minutes: 2)));
    final csv = b.csv(['2026-12-18']);
    expect(csv, contains('18/12/2026,10:30,New Enrollment,Cash,100'));
    expect(csv, contains('18/12/2026,10:32,Paid Mandatory Update,UPI,30'));
    expect(csv, contains('18/12/2026,2,100,30,130,Open'));
    final w = b.csv(MisBook.lastDays(t0));
    expect(w, contains('TOTAL,2,100,30,130,'));
  });

  test('rupee amounts use Indian grouping', () {
    expect(
      [inr(0), inr(999), inr(1000), inr(12500), inr(125000), inr(1250000)],
      ['0', '999', '1,000', '12,500', '1,25,000', '12,50,000'],
    );
    expect(dayLabel('2026-12-18'), '18/12/2026');
  });
}
