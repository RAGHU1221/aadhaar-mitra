import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'affidavit.dart';

/// Builds a Word (.docx) file for an affidavit in a stamp-paper print layout:
/// A4, Times New Roman 13 pt, 1.5 line spacing, justified, with [topCm] left free at the top of the
/// first page for the stamp. Written as a plain OpenXML zip (no packages needed).
Uint8List buildAffidavitDocx(AffidavitSpec s, {double topCm = 5}) {
  return _zipStore([
    MapEntry('[Content_Types].xml', utf8.encode(_contentTypes)),
    MapEntry('_rels/.rels', utf8.encode(_rels)),
    MapEntry('word/document.xml', utf8.encode(documentXml(s, topCm))),
  ]);
}

const _contentTypes =
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
    '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
    '<Default Extension="xml" ContentType="application/xml"/>'
    '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
    '</Types>';

const _rels =
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
    '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
    '</Relationships>';

const _font =
    '<w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman"/>';
const _roman = ['i', 'ii', 'iii', 'iv', 'v', 'vi', 'vii', 'viii', 'ix', 'x'];
// A4 width minus left margin 3 cm and right margin 2 cm, in twips
const _textWidth = 11906 - 1701 - 1134;

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

String _run(String text, {bool bold = false, bool underline = false}) =>
    '<w:r><w:rPr>$_font${bold ? '<w:b/>' : ''}<w:sz w:val="26"/><w:szCs w:val="26"/>'
    '${underline ? '<w:u w:val="single"/>' : ''}</w:rPr><w:t xml:space="preserve">${_esc(text)}</w:t></w:r>';

String _tab() =>
    '<w:r><w:rPr>$_font<w:sz w:val="26"/><w:szCs w:val="26"/></w:rPr><w:tab/></w:r>';

String _para(
  String runs, {
  String align = 'both',
  int before = 0,
  int after = 120,
  int left = 0,
  int hanging = 0,
  String tabs = '',
}) {
  final ind = (left != 0 || hanging != 0)
      ? '<w:ind w:left="$left" w:hanging="$hanging"/>'
      : '';
  return '<w:p><w:pPr>$tabs<w:spacing w:before="$before" w:after="$after" w:line="360" w:lineRule="auto"/>'
      '$ind<w:jc w:val="$align"/></w:pPr>$runs</w:p>';
}

/// The word/document.xml part (public so it can be unit tested).
String documentXml(AffidavitSpec s, double topCm) {
  final first = math.max(0, ((topCm - 2.5) * 567).round());
  final body = StringBuffer();
  body.write(
    _para(_run(s.annexure, bold: true), align: 'right', before: first),
  );
  body.write(
    _para(_run(s.title, bold: true, underline: true), align: 'center'),
  );
  for (final t in s.subtitle) {
    body.write(_para(_run(t), align: 'center'));
  }
  if (s.romanItems.isNotEmpty) {
    body.write(
      _para(
        '${_run('1.')}${_tab()}${_run(s.opening)}',
        left: 567,
        hanging: 567,
      ),
    );
    for (var i = 0; i < s.romanItems.length; i++) {
      body.write(
        _para(
          '${_run('${_roman[i]})')}${_tab()}${_run(s.romanItems[i])}',
          left: 1134,
          hanging: 567,
        ),
      );
    }
    for (var i = 0; i < s.tail.length; i++) {
      body.write(
        _para(
          '${_run('${i + 2}.')}${_tab()}${_run(s.tail[i])}',
          left: 567,
          hanging: 567,
        ),
      );
    }
  } else {
    body.write(_para(_run(s.opening)));
    for (var i = 0; i < s.items.length; i++) {
      body.write(
        _para(
          '${_run('${i + 1}.')}${_tab()}${_run(s.items[i])}',
          left: 567,
          hanging: 567,
        ),
      );
    }
  }
  String sign() {
    if (s.showDate) {
      final d = s.dateText.isEmpty ? 'Date' : 'Date: ${s.dateText}';
      return _para(
        '${_run(d, bold: true)}${_tab()}${_run(s.signLabel, bold: true)}',
        align: 'left',
        before: 480,
        tabs: '<w:tabs><w:tab w:val="right" w:pos="$_textWidth"/></w:tabs>',
      );
    }
    return _para(_run(s.signLabel), align: 'right', before: 480);
  }

  body.write(sign());
  if (s.verification.isNotEmpty) {
    body.write(
      _para(_run('Verification:', bold: true), align: 'left', before: 240),
    );
    body.write(_para(_run(s.verification)));
    body.write(sign());
  }
  if (s.footer.isNotEmpty) {
    body.write(_para(_run('(${s.footer})'), align: 'center', before: 240));
  }
  const sect =
      '<w:sectPr><w:pgSz w:w="11906" w:h="16838"/>'
      '<w:pgMar w:top="1417" w:right="1134" w:bottom="1417" w:left="1701" w:header="709" w:footer="709" w:gutter="0"/></w:sectPr>';
  return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>'
      '$body$sect</w:body></w:document>';
}

final List<int> _crcTable = () {
  final t = List<int>.filled(256, 0);
  for (var n = 0; n < 256; n++) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? (0xEDB88320 ^ (c >> 1)) : (c >> 1);
    }
    t[n] = c;
  }
  return t;
}();

int _crc32(List<int> data) {
  var c = 0xFFFFFFFF;
  for (final b in data) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

/// Minimal zip writer (stored, no compression); Word opens these without complaint.
Uint8List _zipStore(List<MapEntry<String, List<int>>> files) {
  final out = BytesBuilder();
  final central = BytesBuilder();
  void u16(BytesBuilder b, int v) {
    b.addByte(v & 0xFF);
    b.addByte((v >> 8) & 0xFF);
  }

  void u32(BytesBuilder b, int v) {
    u16(b, v & 0xFFFF);
    u16(b, (v >> 16) & 0xFFFF);
  }

  for (final f in files) {
    final name = utf8.encode(f.key);
    final crc = _crc32(f.value);
    final offset = out.length;
    u32(out, 0x04034b50);
    u16(out, 20); // version needed
    u16(out, 0); // flags
    u16(out, 0); // method: stored
    u16(out, 0); // time
    u16(out, 0x5C21); // date
    u32(out, crc);
    u32(out, f.value.length);
    u32(out, f.value.length);
    u16(out, name.length);
    u16(out, 0);
    out.add(name);
    out.add(f.value);

    u32(central, 0x02014b50);
    u16(central, 20);
    u16(central, 20);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0x5C21);
    u32(central, crc);
    u32(central, f.value.length);
    u32(central, f.value.length);
    u16(central, name.length);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u32(central, 0);
    u32(central, offset);
    central.add(name);
  }
  final cdOffset = out.length;
  final cdBytes = central.toBytes();
  out.add(cdBytes);
  u32(out, 0x06054b50);
  u16(out, 0);
  u16(out, 0);
  u16(out, files.length);
  u16(out, files.length);
  u32(out, cdBytes.length);
  u32(out, cdOffset);
  u16(out, 0);
  return out.toBytes();
}
