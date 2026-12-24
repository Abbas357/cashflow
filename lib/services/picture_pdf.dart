import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'paper.dart';

/// A PDF of drawn pages, for words in letters that the PDF fonts do not have, such as Urdu.
class PicturePdf {
  PicturePdf._();

  static Future<Uint8List> build(String title, List<DrawnPage> pages, PaperSize size) {
    final doc = pw.Document(title: title);
    for (final p in pages) {
      const side = 4 * PdfPageFormat.mm;
      final format = switch (size) {
        PaperSize.a4 => PdfPageFormat.a4.copyWith(marginLeft: 0, marginTop: 0, marginRight: 0, marginBottom: 0),
        PaperSize.a5 => PdfPageFormat.a5.copyWith(marginLeft: 20, marginTop: 20, marginRight: 20, marginBottom: 20),
        PaperSize.roll => PdfPageFormat(
          80 * PdfPageFormat.mm,
          (80 * PdfPageFormat.mm - 2 * side) * p.height / p.width + 2 * side,
          marginAll: side,
        ),
      };
      doc.addPage(
        pw.Page(
          pageFormat: format,
          build: (_) => pw.Align(
            alignment: pw.Alignment.topCenter,
            child: pw.Image(pw.RawImage(bytes: p.rgba, width: p.width, height: p.height), fit: pw.BoxFit.contain),
          ),
        ),
      );
    }
    return doc.save();
  }
}
