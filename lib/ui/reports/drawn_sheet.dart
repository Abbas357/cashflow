import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/models.dart';
import '../../state/sheet.dart';
import '../navigation/app_menu.dart' show BrandMark;
import 'paper_page.dart';
import 'pdf_door.dart';

const _ink = Color(0xFF16201B);
const _quiet = Color(0xFF5B6660);
const _line = Color(0xFFCBD5D0);
const _warn = Color(0xFFC62828);

/// The papers written as [Sheet]s, one page each, ready to open.
Future<Paper> sheetPaper(String title, List<Sheet> sheets, {required String by, String? message, Person? to}) async {
  final logo = (await rootBundle.load(BrandMark.png)).buffer.asUint8List();
  return Paper(
    title: title,
    pages: [for (final s in sheets) DrawnSheet(s)],
    width: DrawnSheet.width,
    words: '$title\n$by\n${[for (final s in sheets) s.words].join('\n')}',
    pdf: (size) => Pdf.sheets(title, sheets, by: by, logo: logo, roll: size == PaperSize.roll),
    message: message,
    to: to,
  );
}

class DrawnSheet extends StatelessWidget {
  static const width = 380.0;

  final Sheet sheet;

  const DrawnSheet(this.sheet, {super.key});

  static const _small = TextStyle(fontSize: 12, color: _quiet, height: 1.35);
  static const _body = TextStyle(fontSize: 14, color: _ink, height: 1.3);
  static final _bold = _body.copyWith(fontWeight: FontWeight.w700);

  Widget _part(SheetPart part) => switch (part) {
    SheetHead(:final name, :final lines) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: _bold.copyWith(fontSize: 19)),
        for (final l in lines) Text(l, style: _small),
      ],
    ),
    SheetTitle(:final text, :final under, :final mark) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: _bold.copyWith(fontSize: 22, height: 1.2)),
              if (under.isNotEmpty) Text(under, style: _body.copyWith(color: _quiet)),
            ],
          ),
        ),
        if (mark.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(left: 10, top: 2),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: _warn, borderRadius: BorderRadius.circular(6)),
            child: Text(mark, style: _bold.copyWith(color: Colors.white)),
          ),
      ],
    ),
    SheetFacts(:final rows) => Column(
      children: [
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 118, child: Text(label, style: _small.copyWith(height: 1.55))),
                Expanded(child: Text(value, style: _bold)),
              ],
            ),
          ),
      ],
    ),
    SheetSums(:final rows) => Column(
      children: [
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.label, style: r.strong ? _bold.copyWith(fontSize: 16) : _body),
                      if (r.under.isNotEmpty) Text(r.under, style: _small),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(r.value, style: r.strong ? _bold.copyWith(fontSize: 16) : _body),
              ],
            ),
          ),
      ],
    ),
    SheetFigures(:final cells) => Column(
      children: [
        for (var i = 0; i < cells.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final cell in [cells[i], cells.elementAtOrNull(i + 1)])
                  Expanded(
                    child: cell == null
                        ? const SizedBox()
                        : Container(
                            margin: const EdgeInsets.all(3),
                            padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
                            decoration: BoxDecoration(border: Border.all(color: _line), borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(cell.label, style: _bold.copyWith(height: 1.15)),
                                      if (cell.under.isNotEmpty) Text(cell.under, style: _small),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(cell.value, style: _bold.copyWith(fontSize: 27, height: 1.1)),
                              ],
                            ),
                          ),
                  ),
              ],
            ),
          ),
      ],
    ),
    SheetNote(:final text, :final strong) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(text, style: strong ? _bold.copyWith(fontSize: 16, height: 1.35) : _body.copyWith(fontSize: 13, color: _quiet)),
    ),
    SheetRule() => const Padding(
      padding: EdgeInsets.symmetric(vertical: 11),
      child: CustomPaint(size: Size(double.infinity, 1), painter: _Dashes()),
    ),
  };

  @override
  Widget build(BuildContext context) => DefaultTextStyle(
    style: _body,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: AppTheme.brandColor,
          padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
          child: Row(
            children: [
              const BrandMark(size: 30),
              const SizedBox(width: 9),
              const Expanded(
                child: Text('Cash Flow', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(sheet.kind, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                  if (sheet.number.isNotEmpty) Text(sheet.number, style: const TextStyle(color: Colors.white, fontSize: 13)),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final p in sheet.parts) _part(p)]),
        ),
      ],
    ),
  );
}

class _Dashes extends CustomPainter {
  const _Dashes();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _line
      ..strokeWidth = 1.4;
    for (var x = 0.0; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, 0), Offset(x + 5, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => false;
}
