import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'mis_store.dart';

/// The MIS report as an A4 PDF for one day or for several days. English only (the built-in
/// PDF fonts have no Tamil), and "Rs." because they have no rupee sign either.
Future<Uint8List> buildMisPdf(
  MisBook book,
  List<String> keys, {
  required DateTime now,
}) async {
  final multi = keys.length > 1;
  final ordered = [...keys]..sort();
  final total = book.combined(keys);
  final doc = pw.Document(title: 'MIS Report');

  final b = pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10);
  const n = pw.TextStyle(fontSize: 10);

  pw.Widget cell(
    String t, {
    bool bold = false,
    pw.Alignment a = pw.Alignment.centerLeft,
  }) => pw.Container(
    alignment: a,
    padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
    child: pw.Text(t, style: bold ? b : n),
  );
  const right = pw.Alignment.centerRight;

  pw.Widget table(
    List<List<String>> rows,
    List<int> rightCols, {
    bool lastBold = false,
  }) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey600, width: .5),
      children: [
        for (var r = 0; r < rows.length; r++)
          pw.TableRow(
            decoration: r == 0
                ? const pw.BoxDecoration(color: PdfColors.grey300)
                : null,
            children: [
              for (var c = 0; c < rows[r].length; c++)
                cell(
                  rows[r][c],
                  bold: r == 0 || (lastBold && r == rows.length - 1),
                  a: rightCols.contains(c) ? right : pw.Alignment.centerLeft,
                ),
            ],
          ),
      ],
    );
  }

  String rs(int v) => 'Rs. ${inr(v)}';
  final period = multi
      ? '${dayLabel(ordered.first)} to ${dayLabel(ordered.last)}'
      : dayLabel(ordered.first);
  final g = now;
  final stamp =
      '${dayLabel(dayKey(g))} '
      '${g.hour.toString().padLeft(2, '0')}:${g.minute.toString().padLeft(2, '0')}';

  final services = [for (final s in misServices) s]
      .where((s) => total.byService.containsKey(s.id))
      .toList();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (ctx) => [
        pw.Text(
          'Aadhaar Mitra - MIS Report',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          multi ? 'Period: $period' : 'Date: $period',
          style: const pw.TextStyle(fontSize: 11),
        ),
        pw.Text(
          'Generated: $stamp',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 14),
        table(
          [
            ['', 'Entries', 'Amount'],
            ['Cash', '${total.cashCount}', rs(total.cash)],
            ['UPI', '${total.upiCount}', rs(total.upi)],
            ['Total', '${total.count}', rs(total.total)],
          ],
          [1, 2],
          lastBold: true,
        ),
        if (multi) ...[
          pw.SizedBox(height: 14),
          pw.Text('Day-wise', style: b),
          pw.SizedBox(height: 4),
          table(
            [
              ['Date', 'Entries', 'Cash', 'UPI', 'Total', 'Status'],
              for (final k in ordered)
                () {
                  final s = book.summary(k);
                  return [
                    dayLabel(k),
                    '${s.count}',
                    rs(s.cash),
                    rs(s.upi),
                    rs(s.total),
                    s.closed ? 'Closed' : 'Open',
                  ];
                }(),
              [
                'TOTAL',
                '${total.count}',
                rs(total.cash),
                rs(total.upi),
                rs(total.total),
                '',
              ],
            ],
            [1, 2, 3, 4],
            lastBold: true,
          ),
        ] else
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 6),
            child: pw.Text(
              'Status: ${book.isClosed(ordered.first) ? 'Closed' : 'Open'}',
              style: n,
            ),
          ),
        if (services.isNotEmpty) ...[
          pw.SizedBox(height: 14),
          pw.Text('By service', style: b),
          pw.SizedBox(height: 4),
          table(
            [
              ['Service', 'Entries', 'Amount'],
              for (final s in services)
                [
                  s.en,
                  '${total.byService[s.id]!.count}',
                  rs(total.byService[s.id]!.amount),
                ],
            ],
            [1, 2],
          ),
        ],
        for (final k in ordered) ...[
          pw.SizedBox(height: 16),
          pw.Text('Entries - ${dayLabel(k)}', style: b),
          pw.SizedBox(height: 4),
          if (book.entriesOn(k).isEmpty)
            pw.Text(
              'No entries',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            )
          else
            table(
              [
                ['Time', 'Service', 'Payment', 'Amount'],
                for (final e in book.entriesOn(k))
                  [
                    e.time,
                    serviceById(e.service).en,
                    e.method == 'upi' ? 'UPI' : 'Cash',
                    rs(e.amount),
                  ],
              ],
              [3],
            ),
        ],
      ],
    ),
  );
  return doc.save();
}
