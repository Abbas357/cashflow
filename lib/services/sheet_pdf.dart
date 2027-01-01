import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../l10n/shared_texts.dart';
import '../state/sheet.dart';
import 'pay_block.dart';

/// The PDF of papers written as [Sheet]s; `DrawnSheet` draws the same on the screen.
class SheetPdf {
  SheetPdf._();

  static final _theme = pw.ThemeData.withFont(base: pw.Font.helvetica(), bold: pw.Font.helveticaBold());
  static const _brand = PdfColor.fromInt(0xFF006B3C);
  static const _grey = PdfColor.fromInt(0xFF57534E);
  static const _rule = PdfColor.fromInt(0xFFD6D3D1);
  static const _warn = PdfColor.fromInt(0xFFC62828);

  static pw.TextStyle _bold(double size, [PdfColor? color]) => pw.TextStyle(fontSize: size, fontWeight: pw.FontWeight.bold, color: color);

  static pw.TextStyle _plain(double size, [PdfColor? color]) => pw.TextStyle(fontSize: size, color: color);

  static Future<Uint8List> build(String title, List<Sheet> sheets, {required String by, required Uint8List logo, bool roll = false}) {
    final doc = pw.Document(title: title, author: by);
    final mark = pw.MemoryImage(logo);
    for (final s in sheets) {
      if (roll) {
        doc.addPage(
          pw.Page(
            theme: _theme,
            pageFormat: PdfPageFormat.roll80.copyWith(marginLeft: 12, marginRight: 12, marginTop: 14, marginBottom: 14),
            build: (_) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [pw.Image(mark, width: 15, height: 15), pw.SizedBox(width: 5), pw.Text('Cash Flow', style: _bold(9))],
                ),
                pw.SizedBox(height: 4),
                pw.Center(child: pw.Text([s.kind, if (s.number.isNotEmpty) s.number].join(s.texts.comma), style: _bold(10))),
                pw.SizedBox(height: 5),
                for (final p in s.parts) _part(p, s.texts, roll: true),
              ],
            ),
          ),
        );
      } else {
        doc.addPage(
          pw.MultiPage(
            theme: _theme,
            pageFormat: s.wide
                ? PdfPageFormat.a4.copyWith(marginLeft: 40, marginRight: 40, marginTop: 36, marginBottom: 36)
                : PdfPageFormat.a5.copyWith(marginLeft: 28, marginRight: 28, marginTop: 26, marginBottom: 26),
            build: (_) => [
              pw.Container(
                padding: const pw.EdgeInsets.fromLTRB(10, 8, 12, 8),
                decoration: pw.BoxDecoration(color: _brand, borderRadius: pw.BorderRadius.circular(6)),
                child: pw.Row(
                  children: [
                    pw.Image(mark, width: 22, height: 22),
                    pw.SizedBox(width: 7),
                    pw.Expanded(child: pw.Text('Cash Flow', style: _bold(12, PdfColors.white))),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(s.kind, style: _bold(10, PdfColors.white)),
                        if (s.number.isNotEmpty) pw.Text(s.number, style: _plain(9, PdfColors.white)),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              for (final p in s.parts) ..._parts(p, s.texts),
            ],
          ),
        );
      }
    }
    return doc.save();
  }

  /// Boxes and tables go row by row and a note line by line, so that a long one can go on to the next page.
  static List<pw.Widget> _parts(SheetPart p, SharedTexts t) => switch (p) {
    SheetFigures(:final cells) => [for (var i = 0; i < cells.length; i += 2) _figures(cells.skip(i).take(2).toList(), roll: false)],
    SheetNote(:final text, :final strong) => [
      pw.SizedBox(height: 3),
      for (final line in text.split('\n')) pw.Text(line.isEmpty ? ' ' : line, style: _note(strong, roll: false)),
      pw.SizedBox(height: 3),
    ],
    SheetTable(:final columns, :final rows) => [
      _row(columns, [for (final c in columns) c.label], _bold(9, _grey), _grey),
      for (final r in rows) _row(columns, r, _plain(10), _rule),
      pw.SizedBox(height: 4),
    ],
    _ => [_part(p, t, roll: false)],
  };

  static pw.Widget _row(List<SheetColumn> columns, List<String> cells, pw.TextStyle style, PdfColor under) => pw.Container(
    padding: const pw.EdgeInsets.symmetric(vertical: 3.2),
    decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: under, width: 0.5))),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (final (i, c) in columns.indexed)
          pw.Expanded(
            flex: c.flex,
            child: pw.Padding(
              padding: pw.EdgeInsets.only(right: i == columns.length - 1 ? 0 : 8),
              child: pw.Text(cells[i], style: style, textAlign: c.end ? pw.TextAlign.right : pw.TextAlign.left),
            ),
          ),
      ],
    ),
  );

  static pw.TextStyle _note(bool strong, {required bool roll}) =>
      strong ? _bold(roll ? 10 : 12.5) : _plain(roll ? 8 : 9, roll ? null : _grey);

  static pw.Widget _figures(List<({String label, String under, String value})> cells, {required bool roll}) => pw.Row(
    children: [
      for (final c in [cells.first, cells.elementAtOrNull(1)])
        pw.Expanded(
          child: c == null
              ? pw.SizedBox()
              : pw.Container(
                  margin: const pw.EdgeInsets.all(2),
                  padding: pw.EdgeInsets.symmetric(horizontal: roll ? 4 : 9, vertical: roll ? 3 : 6),
                  constraints: pw.BoxConstraints(minHeight: roll ? 30 : 38),
                  decoration: pw.BoxDecoration(border: pw.Border.all(color: roll ? PdfColors.black : _rule, width: 0.8), borderRadius: pw.BorderRadius.circular(5)),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(c.label, style: _bold(roll ? 8 : 10.5)),
                            if (c.under.isNotEmpty) pw.Text(c.under, style: _plain(roll ? 7 : 8.5, roll ? null : _grey)),
                          ],
                        ),
                      ),
                      pw.SizedBox(width: 4),
                      pw.Text(c.value, style: _bold(roll ? 15 : 22)),
                    ],
                  ),
                ),
        ),
    ],
  );

  static pw.Widget _part(SheetPart part, SharedTexts t, {required bool roll}) {
    final body = roll ? 9.0 : 10.5;
    final small = roll ? 8.0 : 9.0;
    // A thermal printer has no grey.
    final grey = roll ? null : _grey;
    final align = roll ? pw.CrossAxisAlignment.center : pw.CrossAxisAlignment.start;
    final text = roll ? pw.TextAlign.center : pw.TextAlign.left;
    pw.Widget wide(List<pw.Widget> children) => pw.SizedBox(
      width: double.infinity,
      child: pw.Column(crossAxisAlignment: align, children: children),
    );

    return switch (part) {
      SheetHead(:final name, :final lines) => wide([
        pw.Text(name, style: _bold(roll ? 13 : 16), textAlign: text),
        for (final l in lines) pw.Text(l, style: _plain(small, grey), textAlign: text),
      ]),
      SheetTitle(:final text, :final under, :final mark) => pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [pw.Text(text, style: _bold(roll ? 13 : 17)), if (under.isNotEmpty) pw.Text(under, style: _plain(body, grey))],
            ),
          ),
          if (mark.isNotEmpty)
            pw.Container(
              margin: const pw.EdgeInsets.only(left: 8),
              padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: pw.BoxDecoration(color: roll ? PdfColors.black : _warn, borderRadius: pw.BorderRadius.circular(4)),
              child: pw.Text(mark, style: _bold(body, PdfColors.white)),
            ),
        ],
      ),
      SheetFacts(:final rows) => pw.Column(
        children: [
          for (final (label, value) in rows)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(width: roll ? 72 : 96, child: pw.Text(label, style: _plain(small, grey))),
                  pw.Expanded(child: pw.Text(value, style: _bold(body))),
                ],
              ),
            ),
        ],
      ),
      SheetSums(:final rows) => pw.Column(
        children: [
          for (final r in rows)
            pw.Padding(
              padding: pw.EdgeInsets.symmetric(vertical: roll ? 1.5 : 2.5),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(r.label, style: r.strong ? _bold(body + 1) : _plain(body)),
                        if (r.under.isNotEmpty) pw.Text(r.under, style: _plain(small, grey)),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 10),
                  pw.Text(r.value, style: r.strong ? _bold(body + 1) : _plain(body)),
                ],
              ),
            ),
        ],
      ),
      SheetFigures(:final cells) => pw.Column(children: [for (var i = 0; i < cells.length; i += 2) _figures(cells.skip(i).take(2).toList(), roll: roll)]),
      SheetNote(:final text, :final strong) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Text(text, style: _note(strong, roll: roll)),
      ),
      SheetBeside(:final blocks) => pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          for (final (i, b) in blocks.indexed) ...[
            if (i > 0) pw.SizedBox(width: 20),
            pw.Expanded(
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [for (final p in b) _part(p, t, roll: roll)]),
            ),
          ],
        ],
      ),
      SheetTable() => pw.Column(children: _parts(part, t)),
      SheetSign(:final people) => pw.Column(
        children: [
          for (var i = 0; i < people.length; i += 2)
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (final (j, p) in [people[i], people.elementAtOrNull(i + 1)].indexed) ...[
                  if (j > 0) pw.SizedBox(width: 28),
                  pw.Expanded(
                    child: p == null
                        ? pw.SizedBox()
                        : pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                            children: [
                              pw.SizedBox(height: 34),
                              pw.Divider(height: 1, thickness: 0.8, color: PdfColors.black),
                              pw.SizedBox(height: 3),
                              pw.Text(t.labelled(p.role, p.name), style: _bold(small)),
                              pw.Text(t.signatureAndDate, style: _plain(small, grey)),
                            ],
                          ),
                  ),
                ],
              ],
            ),
        ],
      ),
      SheetPay(:final pay) => payBlock(pay, t, size: body, roll: roll),
      SheetRule() => pw.Padding(
        padding: pw.EdgeInsets.symmetric(vertical: roll ? 4 : 7),
        child: pw.Divider(height: 1, thickness: roll ? 0.6 : 0.8, color: roll ? PdfColors.black : _rule, borderStyle: pw.BorderStyle.dashed),
      ),
    };
  }
}
