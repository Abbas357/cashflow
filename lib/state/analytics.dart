import '../data/models/models.dart';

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

  /// [categories] is by entry. Those of the same name in different books are one line.
  static List<Spending> topSpending(List<Entry> entries, {Map<String, CashCategory> categories = const {}, int limit = 8}) {
    final map = <(bool, String), Spending>{};
    for (final e in entries) {
      if (!_isSpending(e)) continue;
      final category = categories[e.id];
      final name = category?.name ?? (e.note.trim().isEmpty ? 'No note' : e.note.trim());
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
