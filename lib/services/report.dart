import 'dart:typed_data';

import '../core/utils/formatters.dart';
import '../data/models/models.dart';

class ReportProfile {
  final String name;
  final String address;
  final String phone;

  final Uint8List? logo;

  const ReportProfile({this.name = '', this.address = '', this.phone = '', this.logo});
}

class ReportSection {
  final String accountName;
  final List<Entry> entries;
  final double opening;

  /// Null is that of the open book.
  final BookCurrency? currency;
  const ReportSection(this.accountName, this.entries, {this.opening = 0, this.currency});
}

/// Nothing may be added up over all of [sections].
bool severalCurrencies(List<ReportSection> sections) => {for (final s in sections) s.currency?.code}.length > 1;

String reportCsv(List<ReportSection> sections) {
  String q(String s) => '"${s.replaceAll('"', '""')}"';
  final several = severalCurrencies(sections);
  final b = StringBuffer('Account,Date,Time,Type,Amount,${several ? 'Currency,' : ''}Notes\n');
  for (final s in sections) {
    final sorted = [...s.entries]..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    for (final e in sorted) {
      b.writeln([
        q(s.accountName),
        Fmt.dayShort(e.occurredAt),
        Fmt.time(e.occurredAt),
        e.isIn ? 'Cash In' : 'Cash Out',
        e.amount.toStringAsFixed(2),
        if (several) q(s.currency?.code ?? ''),
        q(e.note),
      ].join(','));
    }
  }
  return b.toString();
}
