import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'affidavit.dart';
import 'affidavit_docx.dart';
import 'affidavit_pdf.dart';

const _docxMime =
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document';

/// Creates the affidavit in the chosen [format] ('pdf' or 'docx') and opens the share / save sheet.
Future<void> shareAffidavitFile(
  AffidavitSpec s,
  String format,
  double topCm,
) async {
  if (format == 'docx') {
    final name = s.filename.replaceAll('.pdf', '.docx');
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(buildAffidavitDocx(s, topCm: topCm), flush: true);
    await Share.shareXFiles([
      XFile(file.path, mimeType: _docxMime, name: name),
    ], subject: name);
  } else {
    await shareAffidavit(s, topCm: topCm);
  }
}
