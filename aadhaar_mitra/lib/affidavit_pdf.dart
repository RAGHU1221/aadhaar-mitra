import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'affidavit.dart';

/// Renders the affidavit as an A4 PDF (Times, like the UIDAI format).
Future<Uint8List> buildAffidavitPdf(AffidavitSpec s) async {
  final doc = pw.Document(title: 'Affidavit ${s.annexure}');
  final body = pw.TextStyle(font: pw.Font.times(), fontSize: 11.5, lineSpacing: 3);
  final bold = pw.TextStyle(font: pw.Font.timesBold(), fontSize: 11.5);
  pw.Widget deponent() => pw.Align(
      alignment: pw.Alignment.centerRight, child: pw.Text('Deponent', style: body));

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(56),
    build: (ctx) => [
      pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(s.annexure, style: bold)),
      pw.SizedBox(height: 14),
      pw.Center(
          child: pw.Text(s.title,
              style: pw.TextStyle(
                  font: pw.Font.timesBold(), fontSize: 14, decoration: pw.TextDecoration.underline))),
      pw.SizedBox(height: 6),
      for (final t in s.subtitle)
        pw.Center(child: pw.Text(t, style: body, textAlign: pw.TextAlign.center)),
      pw.SizedBox(height: 18),
      pw.Paragraph(text: s.opening, style: body, textAlign: pw.TextAlign.justify),
      for (var i = 0; i < s.items.length; i++)
        pw.Padding(
          padding: const pw.EdgeInsets.only(left: 20, top: 6),
          child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.SizedBox(width: 22, child: pw.Text('${i + 1}.', style: body)),
            pw.Expanded(
                child: pw.Text(s.items[i], style: body, textAlign: pw.TextAlign.justify)),
          ]),
        ),
      pw.SizedBox(height: 28),
      deponent(),
      pw.SizedBox(height: 14),
      pw.Text('Verification:', style: bold),
      pw.SizedBox(height: 4),
      pw.Paragraph(text: s.verification, style: body, textAlign: pw.TextAlign.justify),
      pw.SizedBox(height: 28),
      deponent(),
      pw.SizedBox(height: 18),
      pw.Center(child: pw.Text('(${s.footer})', style: body, textAlign: pw.TextAlign.center)),
    ],
  ));
  return doc.save();
}

/// Opens the phone's share / save sheet with the PDF.
Future<void> shareAffidavit(AffidavitSpec s) async {
  await Printing.sharePdf(bytes: await buildAffidavitPdf(s), filename: s.filename);
}
