import '../core/utils/days.dart';
import '../data/models/models.dart';
import '../l10n/shared_texts.dart';
import 'entry_memory.dart' show noteKey;

class Bucket {
  final DateTime start;
  final String label;
  double cashIn = 0;
  double cashOut = 0;
  int count = 0;

  /// Balance at the end of the bucket, across all earlier entries too.
  double closing = 0;

  Bucket(this.start, this.label);

  double get net => cashIn - cashOut;

  void add(Entry e) {
    if (e.isIn) {
      cashIn += e.amount;
    } else {
      cashOut += e.amount;
    }
    count++;
  }
}

/// One line of what money was spent on: a category, or the note of entries that have none.
/// [noNote] marks the entries with neither a category nor a note, whose name is only a word for that.
typedef Spending = ({String name, CashCategory? category, bool noNote, double total, int count});

double _cents(double v) => (v * 100).roundToDouble() / 100;

/// What a person means to spend in a month in one cash book, beside what was spent there in this one.
class MonthlyLimit {
  final double monthly;
  final double spent;

  const MonthlyLimit(this.monthly, this.spent);

  /// Null when there is no limit. [entries] are those of the book.
  static MonthlyLimit? of(double monthly, List<Entry> entries, {DateTime? now}) {
    if (monthly <= 0) return null;
    final n = now ?? DateTime.now();
    return MonthlyLimit(monthly, Analytics.spent(entries, DateTime(n.year, n.month), DateTime(n.year, n.month + 1, 0)));
  }

  double get left => _cents(monthly - spent);
  bool get over => left < 0;

  /// Of ten, one for each full tenth that is spent.
  int get blocks => over ? 10 : (spent * 100).round() * 10 ~/ (monthly * 100).round();

  String line(String Function(double amount) money) =>
      over ? texts.limitOver(money(-left), money(monthly)) : texts.limitLeft(money(left), money(monthly));
}

class Analytics {
  Analytics._();

  /// Empty months are included, so a chart has no gaps.
  static List<Bucket> lastMonths(
    List<Entry> entries,
    int months,
    String Function(DateTime) label, {
    DateTime? now,
  }) {
    final n = now ?? DateTime.now();
    final buckets = [
      for (var i = months - 1; i >= 0; i--)
        Bucket(DateTime(n.year, n.month - i), label(DateTime(n.year, n.month - i))),
    ];
    final first = buckets.first.start;
    var opening = 0.0;
    for (final e in entries) {
      if (e.occurredAt.isBefore(first)) {
        opening += e.signed;
        continue;
      }
      final k = DateTime(e.occurredAt.year, e.occurredAt.month);
      for (final b in buckets) {
        if (b.start == k) {
          b.add(e);
          break;
        }
      }
    }
    var running = opening;
    for (final b in buckets) {
      running += b.net;
      b.closing = running;
    }
    return buckets;
  }

  static bool _isSpending(Entry e) => !e.isIn && e.transferId == null;

  /// Without transfers: money moved to another book is neither spent nor earned.
  static List<Entry> withoutTransfers(List<Entry> entries) => [for (final e in entries) if (e.transferId == null) e];

  /// Cash Out, without transfers, from one day to another, both included.
  static double spent(List<Entry> entries, DateTime from, DateTime to) {
    final (start, end) = (dayOf(from), dayAfter(to, 1));
    var sum = 0.0;
    for (final e in entries) {
      if (_isSpending(e) && !e.occurredAt.isBefore(start) && e.occurredAt.isBefore(end)) sum += e.amount;
    }
    return _cents(sum);
  }

  /// What was spent from the 1st to the day number of today, in this month and in the last one. A shorter last month
  /// counts to its end. Null when it has nothing by that day.
  static ({double now, double before})? byThisDay(List<Entry> entries, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final before = spent(entries, DateTime(n.year, n.month - 1), addMonths(n, -1));
    return before == 0 ? null : (now: spent(entries, DateTime(n.year, n.month), n), before: before);
  }

  /// What was spent today and in the six days before, and a usual week: the 28 days before those, divided by 4.
  /// Null until the first entry is 35 days old.
  static ({double last, double usual})? week(List<Entry> entries, {DateTime? now}) {
    final today = dayOf(now ?? DateTime.now());
    final old = dayAfter(today, -34);
    if (!entries.any((e) => e.occurredAt.isBefore(old))) return null;
    return (last: spent(entries, dayAfter(today, -6), today), usual: _cents(spent(entries, old, dayAfter(today, -7)) / 4));
  }

  /// The days of this month that have an entry, a transfer too.
  static int daysRecorded(List<Entry> entries, {DateTime? now}) {
    final n = now ?? DateTime.now();
    return {for (final e in entries) if (e.occurredAt.year == n.year && e.occurredAt.month == n.month) e.occurredAt.day}.length;
  }

  /// What comes back every month: a note that a book had exactly once in each of the last three whole months, in the same
  /// direction. Each is its latest entry until today, by the day of the month. [entries] are oldest first.
  static List<Entry> comesBack(List<Entry> entries, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final (from, month, end) = (DateTime(n.year, n.month - 3), DateTime(n.year, n.month), dayAfter(n, 1));
    final times = <(String, EntryType, String), List<int>>{};
    final latest = <(String, EntryType, String), Entry>{};
    for (final e in entries) {
      final (at, note) = (e.occurredAt, noteKey(e.note));
      if (note.isEmpty || e.transferId != null || at.isBefore(from) || !at.isBefore(end)) continue;
      final key = (e.accountId, e.type, note);
      if (at.isBefore(month)) (times[key] ??= [0, 0, 0])[(at.year - from.year) * 12 + at.month - from.month]++;
      latest[key] = e;
    }
    return [
      for (final MapEntry(:key, value: months) in times.entries)
        if (months.every((n) => n == 1)) latest[key]!,
    ]..sort((a, b) => a.occurredAt.day.compareTo(b.occurredAt.day));
  }

  /// [categories] is by entry. Those of the same name in different books are one line.
  static List<Spending> topSpending(List<Entry> entries, {Map<String, CashCategory> categories = const {}, int limit = 8}) {
    final map = <(bool, String), Spending>{};
    for (final e in entries) {
      if (!_isSpending(e)) continue;
      final category = categories[e.id];
      final noNote = category == null && e.note.trim().isEmpty;
      final name = category?.name ?? (noNote ? texts.noteNone : e.note.trim());
      final key = (category != null, name.toLowerCase());
      final cur = map[key];
      map[key] = (
        name: cur?.name ?? name,
        category: cur?.category ?? category,
        noNote: cur?.noNote ?? noNote,
        total: (cur?.total ?? 0) + e.amount,
        count: (cur?.count ?? 0) + 1,
      );
    }
    final list = map.values.toList()..sort((a, b) => b.total.compareTo(a.total));
    return list.take(limit).toList();
  }

  /// Whether any of what [topSpending] counts has a category.
  static bool anyFiled(List<Entry> entries, Map<String, CashCategory> categories) =>
      entries.any((e) => _isSpending(e) && categories.containsKey(e.id));

  static List<double> byWeekday(List<Entry> entries) {
    final out = List<double>.filled(7, 0);
    for (final e in entries) {
      if (_isSpending(e)) out[e.occurredAt.weekday - 1] += e.amount;
    }
    return out;
  }
}
