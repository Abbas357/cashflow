import 'dart:typed_data';

import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../l10n/shared_texts.dart';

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

  /// By entry.
  final Map<String, CashCategory> categories;
  const ReportSection(this.accountName, this.entries, {this.opening = 0, this.currency, this.categories = const {}});
}

/// Nothing may be added up over all of [sections].
bool severalCurrencies(List<ReportSection> sections) => {for (final s in sections) s.currency?.code}.length > 1;

/// A file where no entry has a category has no column for it.
bool anyCategory(List<ReportSection> sections) => sections.any((s) => s.entries.any((e) => s.categories.containsKey(e.id)));

String reportCsv(List<ReportSection> sections, {SharedTexts? say}) {
  final t = say ?? texts;
  String q(String s) => '"${s.replaceAll('"', '""')}"';
  final several = severalCurrencies(sections);
  final filed = anyCategory(sections);
  final heads = [t.account, t.date, t.time, t.entryType, t.amount, if (several) t.currency, t.notes, if (filed) t.category];
  final b = StringBuffer('${heads.map((h) => h.contains(RegExp('[,"]')) ? q(h) : h).join(',')}\n');
  for (final s in sections) {
    final sorted = [...s.entries]..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    for (final e in sorted) {
      b.writeln([
        q(s.accountName),
        Fmt.dayShort(e.occurredAt),
        Fmt.time(e.occurredAt),
        e.type.labelIn(t),
        e.amount.toStringAsFixed(2),
        if (several) q(s.currency?.code ?? ''),
        q(e.note),
        if (filed) q(s.categories[e.id]?.name ?? ''),
      ].join(','));
    }
  }
  return b.toString();
}
