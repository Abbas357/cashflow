import '../l10n/shared_texts.dart';

/// How a figure reads: good is the colour of money in, bad of money out.
enum ReportTone { plain, good, bad, warn, muted }

class ReportCell {
  final String text;
  final ReportTone tone;

  const ReportCell(this.text, [this.tone = ReportTone.plain]);

  static const blank = ReportCell('');
}

class ReportColumn {
  final String label;
  final bool number;

  const ReportColumn(this.label, {this.number = false});
}

/// On a phone each row is a line: the first cell is its title and the last its figure.
class ReportTable {
  final String title;
  final List<ReportColumn> columns;
  final List<List<ReportCell>> rows;
  final List<ReportCell>? total;
  /// What stands there with no rows. Null is the usual words.
  final String? empty;

  /// On screen only: a tap on a row opens what it stands for. The PDF ignores it.
  final void Function(int row)? onTap;

  const ReportTable({
    this.title = '',
    required this.columns,
    required this.rows,
    this.total,
    this.empty,
    this.onTap,
  });
}

class ReportTotal {
  final String label;
  final String value;
  final ReportTone tone;

  const ReportTotal(this.label, this.value, [this.tone = ReportTone.plain]);
}

/// A title, totals and tables: what a type's report shows and what its PDF prints.
class ReportDoc {
  /// The language of what the paper itself says, such as the line at the bottom of a page.
  final SharedTexts texts;

  final String title;
  final String account;
  final String period;
  final List<ReportTotal> totals;
  final List<ReportTable> tables;

  ReportDoc({
    SharedTexts? texts,
    required this.title,
    required this.account,
    this.period = '',
    required this.totals,
    required this.tables,
  }) : texts = texts ?? sharedTexts.now;
}
