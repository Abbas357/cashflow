import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/utils/formatters.dart';
import '../state/bus_paper.dart';

class BusPdf {
  BusPdf._();

  static final _theme = pw.ThemeData.withFont(base: pw.Font.helvetica(), bold: pw.Font.helveticaBold());
  static const _brand = PdfColor.fromInt(0xFF006B3C);
  static const _orange = PdfColor.fromInt(0xFFB45309);
  static const _grey = PdfColor.fromInt(0xFF57534E);
  static const _rule = PdfColor.fromInt(0xFFD6D3D1);

  static PdfColor _head(BusPaperKind kind) => switch (kind) {
    BusPaperKind.ticket => _brand,
    BusPaperKind.reservation => _orange,
    BusPaperKind.cancelled => _grey,
  };

  /// A picture that cannot be read is left out; the ticket matters more.
  static pw.ImageProvider? _image(Uint8List? bytes) {
    if (bytes == null) return null;
    try {
      return pw.MemoryImage(bytes);
    } on Object {
      return null;
    }
  }

  static pw.TextStyle _bold(double size, [PdfColor? color]) => pw.TextStyle(fontSize: size, fontWeight: pw.FontWeight.bold, color: color);

  static pw.TextStyle _muted(double size) => pw.TextStyle(fontSize: size, color: _grey);

  static pw.Widget _row(String a, String b, {pw.TextStyle? left, pw.TextStyle? right, double gap = 2.5}) => pw.Padding(
    padding: pw.EdgeInsets.symmetric(vertical: gap),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(child: pw.Text(a, style: left)),
        pw.SizedBox(width: 10),
        pw.Text(b, style: right ?? left, textAlign: pw.TextAlign.right),
      ],
    ),
  );

  static pw.Widget _qr(String number, double size) =>
      pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: number, width: size, height: size, drawText: false);

  static Future<Uint8List> ticket(BusTicketPaper p, {required Uint8List logo, bool roll = false}) =>
      roll ? _roll(p, logo) : _sheet(p, logo);

  static Future<Uint8List> _sheet(BusTicketPaper p, Uint8List logo) {
    final doc = pw.Document(title: p.title, author: p.company);
    final photo = _image(p.photo);
    pw.Widget rule() => pw.Divider(height: 16, thickness: 0.8, color: _rule, borderStyle: pw.BorderStyle.dashed);
    const body = pw.TextStyle(fontSize: 10.5);

    doc.addPage(
      pw.MultiPage(
        theme: _theme,
        pageFormat: PdfPageFormat.a5.copyWith(marginLeft: 28, marginRight: 28, marginTop: 26, marginBottom: 26),
        build: (_) => [
          pw.Container(
            padding: const pw.EdgeInsets.fromLTRB(10, 8, 12, 8),
            decoration: pw.BoxDecoration(color: _head(p.kind), borderRadius: pw.BorderRadius.circular(6)),
            child: pw.Row(
              children: [
                pw.Image(pw.MemoryImage(logo), width: 22, height: 22),
                pw.SizedBox(width: 7),
                pw.Expanded(child: pw.Text('Cash Flow', style: _bold(12, PdfColors.white))),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(p.kind.label, style: _bold(10, PdfColors.white)),
                    pw.Text(p.number, style: const pw.TextStyle(fontSize: 9, color: PdfColors.white)),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text(p.company, style: _bold(16)),
          for (final l in p.companyLines) pw.Text(l, style: _muted(9)),
          if (p.heldText.isNotEmpty) ...[pw.SizedBox(height: 4), pw.Text(p.heldText, style: _bold(9.5, _orange))],
          rule(),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('${p.from} to ${p.to}', style: _bold(14)),
                    pw.SizedBox(height: 3),
                    pw.Text('${Fmt.day(p.leavesAt)}, ${Fmt.time(p.leavesAt)}', style: _bold(11, _head(p.kind))),
                    if (p.arrivesAt != null) pw.Text('Arrives about ${Fmt.time(p.arrivesAt!)}', style: _muted(9)),
                    pw.SizedBox(height: 7),
                    for (final (i, l) in p.busLines.indexed) pw.Text(l, style: i == 0 ? _bold(10.5) : _muted(9.5)),
                  ],
                ),
              ),
              if (photo != null) ...[
                pw.SizedBox(width: 10),
                pw.ClipRRect(horizontalRadius: 5, verticalRadius: 5, child: pw.Image(photo, width: 118, height: 74, fit: pw.BoxFit.cover)),
              ],
            ],
          ),
          rule(),
          for (final s in p.seats)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 3),
              child: pw.Row(
                children: [
                  pw.Container(
                    constraints: const pw.BoxConstraints(minWidth: 34),
                    padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    alignment: pw.Alignment.center,
                    decoration: pw.BoxDecoration(border: pw.Border.all(color: _head(p.kind), width: 1.2), borderRadius: pw.BorderRadius.circular(5)),
                    child: pw.Text(s.seat, style: _bold(15)),
                  ),
                  pw.SizedBox(width: 9),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('${s.from} to ${s.to}', style: body),
                        if (s.name.isNotEmpty) pw.Text(s.name, style: _muted(9)),
                      ],
                    ),
                  ),
                  pw.Text(Fmt.money(s.fare), style: body),
                ],
              ),
            ),
          rule(),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    for (final (label, value) in p.passengerLines) ...[
                      pw.Text(label, style: _muted(8)),
                      pw.Text(value, style: _bold(10.5)),
                      pw.SizedBox(height: 4),
                    ],
                  ],
                ),
              ),
              pw.SizedBox(width: 14),
              pw.SizedBox(
                width: 165,
                child: pw.Column(
                  children: [
                    for (final (label, value) in p.sumLines)
                      _row(label, Fmt.money(value), left: label == 'Total' || label == 'Balance' ? _bold(11) : body),
                  ],
                ),
              ),
            ],
          ),
          rule(),
          pw.Row(
            children: [
              _qr(p.number, 66),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(p.number, style: _bold(11)),
                    if (p.footer.isNotEmpty) pw.Text(p.footer, style: body),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return doc.save();
  }

  static Future<Uint8List> _roll(BusTicketPaper p, Uint8List logo) {
    final doc = pw.Document(title: p.title, author: p.company);
    final photo = _image(p.photo);
    const small = pw.TextStyle(fontSize: 8);
    const body = pw.TextStyle(fontSize: 9);
    pw.Widget rule() => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Divider(height: 1, thickness: 0.6, borderStyle: pw.BorderStyle.dashed),
    );
    pw.Widget center(String text, pw.TextStyle style) => pw.Center(
      child: pw.Text(text, style: style, textAlign: pw.TextAlign.center),
    );

    doc.addPage(
      pw.Page(
        theme: _theme,
        pageFormat: PdfPageFormat.roll80.copyWith(marginLeft: 12, marginRight: 12, marginTop: 14, marginBottom: 14),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Image(pw.MemoryImage(logo), width: 15, height: 15),
                pw.SizedBox(width: 5),
                pw.Text('Cash Flow', style: _bold(9)),
              ],
            ),
            pw.SizedBox(height: 4),
            center(p.company, _bold(13)),
            for (final l in p.companyLines) center(l, small),
            rule(),
            center(p.kind.label, _bold(10)),
            center(p.number, body),
            if (p.heldText.isNotEmpty) center(p.heldText, _bold(8.5)),
            rule(),
            center('${p.from} to ${p.to}', _bold(12)),
            center('${Fmt.day(p.leavesAt)}, ${Fmt.time(p.leavesAt)}', _bold(10)),
            if (p.arrivesAt != null) center('Arrives about ${Fmt.time(p.arrivesAt!)}', small),
            pw.SizedBox(height: 4),
            for (final (i, l) in p.busLines.indexed) center(l, i == 0 ? _bold(9) : small),
            if (photo != null)
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 5),
                child: pw.Center(child: pw.Image(photo, width: 130, height: 78, fit: pw.BoxFit.cover)),
              ),
            rule(),
            for (final s in p.seats)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Row(
                  children: [
                    pw.SizedBox(width: 34, child: pw.Text(s.seat, style: _bold(15))),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [pw.Text('${s.from} to ${s.to}', style: body), if (s.name.isNotEmpty) pw.Text(s.name, style: small)],
                      ),
                    ),
                    pw.SizedBox(width: 5),
                    pw.Text(Fmt.money(s.fare), style: body),
                  ],
                ),
              ),
            rule(),
            for (final (label, value) in p.passengerLines)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.SizedBox(width: 62, child: pw.Text(label, style: small)),
                    pw.Expanded(child: pw.Text(value, style: _bold(9))),
                  ],
                ),
              ),
            rule(),
            for (final (label, value) in p.sumLines)
              _row(label, Fmt.money(value), left: label == 'Total' || label == 'Balance' ? _bold(10.5) : body, gap: 1.5),
            rule(),
            pw.Center(child: _qr(p.number, 84)),
            if (p.footer.isNotEmpty) ...[pw.SizedBox(height: 5), center(p.footer, small)],
          ],
        ),
      ),
    );
    return doc.save();
  }

  static Future<Uint8List> passengers(PassengerListPaper p, {required Uint8List logo}) {
    final doc = pw.Document(title: '${p.title}, ${p.from} to ${p.to}', author: p.company);
    const body = pw.TextStyle(fontSize: 9.5);
    pw.Widget cell(String text, pw.TextStyle style) =>
        pw.Padding(padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 6), child: pw.Text(text, style: style));

    doc.addPage(
      pw.MultiPage(
        theme: _theme,
        pageFormat: PdfPageFormat.a4.copyWith(marginLeft: 34, marginRight: 34, marginTop: 34, marginBottom: 34),
        header: (c) => c.pageNumber == 1
            ? pw.SizedBox()
            : pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 8),
                child: pw.Text('${p.title}, ${p.from} to ${p.to}, ${p.when}', style: _muted(9)),
              ),
        footer: (c) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text('${c.pageNumber} / ${c.pagesCount}', style: _muted(8)),
        ),
        build: (_) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Image(pw.MemoryImage(logo), width: 30, height: 30),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [pw.Text(p.company, style: _bold(16)), for (final l in p.companyLines) pw.Text(l, style: _muted(9))],
                ),
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [pw.Text(p.title, style: _bold(14, _brand)), pw.Text(p.countText, style: _muted(9))],
              ),
            ],
          ),
          pw.Divider(height: 16, color: _brand, thickness: 1.2),
          for (final (label, value) in p.facts)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Row(children: [pw.SizedBox(width: 70, child: pw.Text(label, style: _muted(9))), pw.Expanded(child: pw.Text(value, style: _bold(10)))]),
            ),
          pw.SizedBox(height: 8),
          pw.Table(
            border: const pw.TableBorder(horizontalInside: pw.BorderSide(color: _rule, width: 0.6), bottom: pw.BorderSide(color: _rule, width: 0.6)),
            columnWidths: const {
              0: pw.FlexColumnWidth(0.7),
              1: pw.FlexColumnWidth(2.4),
              2: pw.FlexColumnWidth(2.1),
              3: pw.FlexColumnWidth(1.7),
              4: pw.FlexColumnWidth(1.5),
              5: pw.FlexColumnWidth(1.5),
            },
            children: [
              pw.TableRow(
                repeat: true,
                decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFEAF4EF)),
                children: [for (final h in PassengerListPaper.columns) cell(h, _bold(9))],
              ),
              for (final s in p.seats)
                pw.TableRow(
                  children: [
                    cell(s.seat, _bold(11)),
                    cell(s.name, body),
                    cell(s.card, body),
                    cell(s.phone, body),
                    cell(s.from, body),
                    cell(s.to, body),
                  ],
                ),
            ],
          ),
          if (p.seats.isEmpty) pw.Padding(padding: const pw.EdgeInsets.only(top: 14), child: pw.Text('No seat is booked yet.', style: body)),
        ],
      ),
    );
    return doc.save();
  }
}
