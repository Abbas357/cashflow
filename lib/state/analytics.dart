import '../data/models/models.dart';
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
typedef Spending = ({String name, CashCategory? category, double total, int count});

/// A cash book's limit for a month, and what the month has spent of it.
class MonthlyLimit {
  final double limit;
  final double spent;

  const MonthlyLimit(this.limit, this.spent);

  bool get isOver => left < 0;

  /// Below zero when over the limit.
  double get left => Analytics.cents(limit - spent);

  /// The full tenths that are spent, ten at the most.
  int get tenths => ((spent * 100).round() * 10 ~/ (limit * 100).round()).clamp(0, 10);
}

class Analytics {
  Analytics._();

  static double cents(double v) => (v * 100).roundToDouble() / 100;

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

  /// Without transfers: money that went to another book of the same person is neither spent nor received.
  static List<Entry> own(List<Entry> entries) => [for (final e in entries) if (e.transferId == null) e];

  static bool _isSpending(Entry e) => !e.isIn && e.transferId == null;

  static const noNote = 'No note';

  /// [categories] is by entry. Those of the same name in different books are one line.
  static List<Spending> topSpending(List<Entry> entries, {Map<String, CashCategory> categories = const {}, int limit = 8}) {
    final map = <(bool, String), Spending>{};
    for (final e in entries) {
      if (!_isSpending(e)) continue;
      final category = categories[e.id];
      final name = category?.name ?? (e.note.trim().isEmpty ? noNote : e.note.trim());
      final key = (category != null, name.toLowerCase());
      final cur = map[key];
      map[key] = (
        name: cur?.name ?? name,
        category: cur?.category ?? category,
        total: (cur?.total ?? 0) + e.amount,
        count: (cur?.count ?? 0) + 1,
      );
    }
    final list = map.values.toList()..sort((a, b) => b.total.compareTo(a.total));
    return list.take(limit).toList();
  }

  /// The first line of [topSpending] for this month. Null when it has none, or that line says no more than "No note".
  static Spending? most(List<Entry> entries, {Map<String, CashCategory> categories = const {}, DateTime? now}) {
    final n = now ?? DateTime.now();
    final month = [for (final e in entries) if (e.occurredAt.year == n.year && e.occurredAt.month == n.month) e];
    final first = topSpending(month, categories: categories, limit: 1).firstOrNull;
    return first == null || first.category == null && first.name == noNote ? null : first;
  }

  /// Whether any of what [topSpending] counts has a category.
  static bool anyFiled(List<Entry> entries, Map<String, CashCategory> categories) =>
      entries.any((e) => _isSpending(e) && categories.containsKey(e.id));

  static double _spent(List<Entry> entries, DateTime from, DateTime until) => cents(
    entries
        .where((e) => _isSpending(e) && !e.occurredAt.isBefore(from) && e.occurredAt.isBefore(until))
        .fold(0.0, (s, e) => s + e.amount),
  );

  /// Of the calendar month of [now].
  static double spentThisMonth(List<Entry> entries, {DateTime? now}) {
    final n = now ?? DateTime.now();
    return _spent(entries, DateTime(n.year, n.month), DateTime(n.year, n.month + 1));
  }

  /// What went out up to today's day of this month, and up to the same day of the last one, or its end when it is
  /// shorter. Null when nothing had by then.
  static ({double now, double before})? byThisDay(List<Entry> entries, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final (start, last) = (DateTime(n.year, n.month), DateTime(n.year, n.month - 1));
    final day = DateTime(last.year, last.month, n.day + 1);
    final before = _spent(entries, last, day.isAfter(start) ? start : day);
    return before == 0 ? null : (now: _spent(entries, start, DateTime(n.year, n.month, n.day + 1)), before: before);
  }

  /// What went out today and in the six days before, and in a usual week: a quarter of the 28 days before those. Null
  /// until the first entry is 35 days old, and when nothing went out in all of them.
  static ({double last, double usual})? week(List<Entry> entries, {DateTime? now}) {
    final n = now ?? DateTime.now();
    DateTime ago(int days) => DateTime(n.year, n.month, n.day - days);
    if (!entries.any((e) => e.occurredAt.isBefore(ago(34)))) return null;
    final last = _spent(entries, ago(6), ago(-1));
    final usual = cents(_spent(entries, ago(34), ago(6)) / 4);
    return last == 0 && usual == 0 ? null : (last: last, usual: usual);
  }

  /// The days of this month with an entry. Only ever that: never the days without one, and never a row of days.
  static int daysRecorded(List<Entry> entries, {DateTime? now}) {
    final n = now ?? DateTime.now();
    return {
      for (final e in entries)
        if (e.occurredAt.year == n.year && e.occurredAt.month == n.month) e.occurredAt.day,
    }.length;
  }

  /// What came once in each of the last three whole months, with the same note, direction and book: the latest entry of
  /// each, by its day of the month.
  static List<Entry> everyMonth(List<Entry> entries, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final (from, until) = (DateTime(n.year, n.month - 3), DateTime(n.year, n.month));
    final found = <(String, EntryType, String), List<Entry>>{};
    for (final e in own(entries)) {
      final key = noteKey(e.note);
      if (key.isEmpty || e.occurredAt.isBefore(from) || !e.occurredAt.isBefore(until)) continue;
      (found[(e.accountId, e.type, key)] ??= []).add(e);
    }
    return [
      for (final some in found.values)
        if (some.length == 3 && {for (final e in some) e.occurredAt.month}.length == 3)
          some.reduce((a, b) => b.occurredAt.isAfter(a.occurredAt) ? b : a),
    ]..sort((a, b) => a.occurredAt.day.compareTo(b.occurredAt.day));
  }

  static List<double> byWeekday(List<Entry> entries) {
    final out = List<double>.filled(7, 0);
    for (final e in entries) {
      if (_isSpending(e)) out[e.occurredAt.weekday - 1] += e.amount;
    }
    return out;
  }
}
