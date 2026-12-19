import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'affidavit.dart';

const _roman = ['i', 'ii', 'iii', 'iv', 'v', 'vi', 'vii', 'viii', 'ix', 'x'];

/// Renders an affidavit as an A4 PDF in a stamp-paper print layout (Times, 1.5 line spacing,
/// left margin 3 cm, right 2 cm). [topCm] is left free at the top of the first page for the stamp.
Future<Uint8List> buildAffidavitPdf(AffidavitSpec s, {double topCm = 5}) async {
  const cm = PdfPageFormat.cm;
  final doc = pw.Document(title: 'Affidavit ${s.annexure}');
  final body = pw.TextStyle(
    font: pw.Font.times(),
    fontSize: 12.5,
    lineSpacing: 5,
  );
  final bold = pw.TextStyle(font: pw.Font.timesBold(), fontSize: 12.5);
  final hasRoman = s.romanItems.isNotEmpty;

  pw.Widget row(String label, String text, double left) => pw.Padding(
    padding: pw.EdgeInsets.only(left: left, top: 6),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(width: 28, child: pw.Text(label, style: body)),
        pw.Expanded(
          child: pw.Text(text, style: body, textAlign: pw.TextAlign.justify),
        ),
      ],
    ),
  );

  pw.Widget sign() => s.showDate
      ? pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              s.dateText.isEmpty ? 'Date' : 'Date: ${s.dateText}',
              style: bold,
            ),
            pw.Text(s.signLabel, style: bold),
          ],
        )
      : pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(s.signLabel, style: body),
        );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.fromLTRB(3 * cm, 2.5 * cm, 2 * cm, 2.5 * cm),
      build: (ctx) => [
        pw.SizedBox(
          height: math.max(0.0, topCm - 2.5) * cm,
        ), // room for the stamp on the first page
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(s.annexure, style: bold),
        ),
        pw.SizedBox(height: 14),
        pw.Center(
          child: pw.Text(
            s.title,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              font: pw.Font.timesBold(),
              fontSize: 14,
              decoration: pw.TextDecoration.underline,
            ),
          ),
        ),
        pw.SizedBox(height: 6),
        for (final t in s.subtitle)
          pw.Center(
            child: pw.Text(t, style: body, textAlign: pw.TextAlign.center),
          ),
        pw.SizedBox(height: 14),
        if (hasRoman) ...[
          row('1.', s.opening, 0),
          for (var i = 0; i < s.romanItems.length; i++)
            row('${_roman[i]})', s.romanItems[i], 22),
          for (var i = 0; i < s.tail.length; i++)
            row('${i + 2}.', s.tail[i], 0),
        ] else ...[
          pw.Paragraph(
            text: s.opening,
            style: body,
            textAlign: pw.TextAlign.justify,
          ),
          for (var i = 0; i < s.items.length; i++)
            row('${i + 1}.', s.items[i], 0),
        ],
        pw.SizedBox(height: 30),
        sign(),
        if (s.verification.isNotEmpty) ...[
          pw.SizedBox(height: 14),
          pw.Text('Verification:', style: bold),
          pw.SizedBox(height: 4),
          pw.Paragraph(
            text: s.verification,
            style: body,
            textAlign: pw.TextAlign.justify,
          ),
          pw.SizedBox(height: 30),
          sign(),
        ],
        if (s.footer.isNotEmpty) ...[
          pw.SizedBox(height: 18),
          pw.Center(
            child: pw.Text(
              '(${s.footer})',
              style: body,
              textAlign: pw.TextAlign.center,
            ),
          ),
        ],
      ],
    ),
  );
  return doc.save();
}

/// Opens the phone's share / save sheet with the PDF.
Future<void> shareAffidavit(AffidavitSpec s, {double topCm = 5}) async {
  await Printing.sharePdf(
    bytes: await buildAffidavitPdf(s, topCm: topCm),
    filename: s.filename,
  );
}
