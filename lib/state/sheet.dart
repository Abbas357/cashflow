/// A paper written once and drawn twice: on the screen (and as a picture) by `DrawnSheet`, and as a PDF by `SheetPdf`.
class Sheet {
  /// Beside the logo at the top, such as 'Receipt' and 'Order 12'.
  final String kind;
  final String number;
  final List<SheetPart> parts;

  const Sheet({required this.kind, this.number = '', required this.parts});

  String get words => [kind, number, for (final p in parts) p.words].join('\n');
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

class SheetRule extends SheetPart {
  const SheetRule();

  @override
  String get words => '';
}
