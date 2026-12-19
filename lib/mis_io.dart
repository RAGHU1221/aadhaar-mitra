import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'mis_report.dart';
import 'mis_store.dart';

Future<File> _store() async =>
    File('${(await getApplicationDocumentsDirectory()).path}/mis_data.json');

/// Reads the saved MIS data and drops anything older than 7 days.
Future<MisBook> loadMis() async {
  var book = MisBook();
  try {
    final f = await _store();
    if (await f.exists()) book = MisBook.fromJsonString(await f.readAsString());
  } catch (_) {}
  book.purge(DateTime.now());
  return book;
}

Future<void> saveMis(MisBook book) async {
  final f = await _store();
  final tmp = File('${f.path}.tmp');
  await tmp.writeAsString(book.toJsonString(), flush: true);
  await tmp.rename(f.path);
}

String _name(List<String> keys, String ext) {
  final k = [...keys]..sort();
  return k.length > 1
      ? 'MIS_${k.first}_to_${k.last}.$ext'
      : 'MIS_${k.first}.$ext';
}

/// Opens the phone's share / save sheet with the PDF report.
Future<void> shareMisPdf(MisBook book, List<String> keys) async {
  final bytes = await buildMisPdf(book, keys, now: DateTime.now());
  await Printing.sharePdf(bytes: bytes, filename: _name(keys, 'pdf'));
}

/// Opens the phone's share / save sheet with the CSV report (opens in Excel / Sheets).
Future<void> shareMisCsv(MisBook book, List<String> keys) async {
  final name = _name(keys, 'csv');
  final file = File('${(await getTemporaryDirectory()).path}/$name');
  await file.writeAsString(book.csv(keys), flush: true);
  await Share.shareXFiles([
    XFile(file.path, mimeType: 'text/csv', name: name),
  ], subject: name);
}
