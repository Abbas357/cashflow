import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../l10n/shared_texts.dart';
import '../state/how_to_pay.dart';

/// "How to pay" under the totals of a paper: the lines with the code beside them, or on a [roll] the code under them, as wide as the roll.
pw.Widget payBlock(PayDetails pay, SharedTexts t, {double size = 10, bool roll = false}) {
  final words = pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.Text(t.howToPay, style: pw.TextStyle(fontSize: size + 1, fontWeight: pw.FontWeight.bold)),
      if (pay.lines.isNotEmpty) pw.SizedBox(height: 3),
      for (final l in pay.lines) pw.Text(l.isEmpty ? ' ' : l, style: pw.TextStyle(fontSize: size)),
    ],
  );
  if (pay.code.isEmpty) return words;
  final code = pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: pay.code);
  if (roll) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [words, pw.SizedBox(height: 10), pw.AspectRatio(aspectRatio: 1, child: code), pw.SizedBox(height: 6)],
    );
  }
  final side = pay.codeSize * PdfPageFormat.mm;
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(child: words),
      // White all around it, which a scanner needs to find it.
      pw.Padding(padding: const pw.EdgeInsets.fromLTRB(16, 4, 8, 8), child: pw.SizedBox(width: side, height: side, child: code)),
    ],
  );
}
