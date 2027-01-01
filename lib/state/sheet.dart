import '../l10n/shared_texts.dart';
import 'how_to_pay.dart';

/// A paper written once and drawn twice: on the screen (and as a picture) by `DrawnSheet`, and as a PDF by `SheetPdf`.
class Sheet {
  /// Beside the logo at the top, such as 'Receipt' and 'Order 12'.
  final String kind;
  final String number;

  /// The language it is written in.
  final SharedTexts texts;
  final List<SheetPart> parts;

  /// A whole A4 page, in place of A5 or a roll.
  final bool wide;

  Sheet({required this.kind, this.number = '', required this.parts, this.wide = false, SharedTexts? texts})
    : texts = texts ?? sharedTexts.now;

  String get words => [kind, number, for (final p in parts) p.words, texts.signatureAndDate].join('\n');
}

sealed class SheetPart {
  const SheetPart();

  String get words;
}

/// Who gives the paper.
class SheetHead extends SheetPart {
  final String name;
  final List<String> lines;

  const SheetHead(this.name, this.lines);

  @override
  String get words => [name, ...lines].join('\n');
}

class SheetTitle extends SheetPart {
  final String text;
  final String under;

  /// Set in the warning colour, such as Urgent.
  final String mark;

  const SheetTitle(this.text, {this.under = '', this.mark = ''});

  @override
  String get words => '$text\n$under\n$mark';
}

class SheetFacts extends SheetPart {
  final List<(String, String)> rows;

  const SheetFacts(this.rows);

  @override
  String get words => [for (final (a, b) in rows) '$a $b'].join('\n');
}

typedef SheetRow = ({String label, String under, String value, bool strong});

/// Labels with an amount at the end of the line.
class SheetSums extends SheetPart {
  final List<SheetRow> rows;

  const SheetSums(this.rows);

  @override
  String get words => [for (final r in rows) '${r.label} ${r.under} ${r.value}'].join('\n');
}

/// Large figures in boxes, two or more beside each other: readable from the other side of a table.
class SheetFigures extends SheetPart {
  final List<({String label, String under, String value})> cells;

  const SheetFigures(this.cells);

  @override
  String get words => [for (final c in cells) '${c.label} ${c.under} ${c.value}'].join('\n');
}

class SheetNote extends SheetPart {
  final String text;
  final bool strong;

  const SheetNote(this.text, {this.strong = false});

  @override
  String get words => text;
}

/// Blocks next to each other, only for a [Sheet.wide] page.
class SheetBeside extends SheetPart {
  final List<List<SheetPart>> blocks;

  const SheetBeside(this.blocks);

  @override
  String get words => [for (final b in blocks) for (final p in b) p.words].join('\n');
}

typedef SheetColumn = ({String label, int flex, bool end});

class SheetTable extends SheetPart {
  final List<SheetColumn> columns;
  final List<List<String>> rows;

  const SheetTable(this.columns, this.rows);

  @override
  String get words => [[for (final c in columns) c.label], ...rows].map((r) => r.join(' ')).join('\n');
}

/// A line for each to sign on, with who signs under it.
class SheetSign extends SheetPart {
  final List<({String role, String name})> people;

  const SheetSign(this.people);

  @override
  String get words => [for (final p in people) '${p.role} ${p.name}'].join('\n');
}

/// How to pay the one who gives the paper: their lines and their payment code.
class SheetPay extends SheetPart {
  final PayDetails pay;

  const SheetPay(this.pay);

  /// Without the code: it is drawn, so its letters need no font.
  @override
  String get words => pay.details;
}

class SheetRule extends SheetPart {
  const SheetRule();

  @override
  String get words => '';
}
