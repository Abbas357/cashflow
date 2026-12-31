import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';
import '../l10n/shared_texts.dart';

enum PeriodKind {
  all,
  daily,
  weekly,
  monthly,
  yearly,
  custom;

  String get label => switch (this) {
    all => texts.all,
    daily => texts.periodDaily,
    weekly => texts.periodWeekly,
    monthly => texts.periodMonthly,
    yearly => texts.periodYearly,
    custom => texts.periodRange,
  };
}

class Period {
  final PeriodKind kind;
  final DateTime anchor;
  final DateTimeRange? range;
  final int weekStart;

  /// The month the year starts in.
  final int yearStart;

  const Period({
    required this.kind,
    required this.anchor,
    this.range,
    this.weekStart = DateTime.monday,
    this.yearStart = DateTime.january,
  });

  /// Another period of the same week and year.
  Period at(PeriodKind kind, DateTime anchor) =>
      Period(kind: kind, anchor: anchor, range: range, weekStart: weekStart, yearStart: yearStart);

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Inclusive start, exclusive end. Null for "All".
  (DateTime, DateTime)? get bounds {
    final a = _day(anchor);
    switch (kind) {
      case PeriodKind.all:
        return null;
      case PeriodKind.daily:
        return (a, DateTime(a.year, a.month, a.day + 1));
      case PeriodKind.weekly:
        final back = (a.weekday - weekStart + 7) % 7;
        final start = DateTime(a.year, a.month, a.day - back);
        return (start, DateTime(start.year, start.month, start.day + 7));
      case PeriodKind.monthly:
        return (DateTime(a.year, a.month), DateTime(a.year, a.month + 1));
      case PeriodKind.yearly:
        final year = a.month < yearStart ? a.year - 1 : a.year;
        return (DateTime(year, yearStart), DateTime(year + 1, yearStart));
      case PeriodKind.custom:
        final r = range!;
        final end = _day(r.end);
        return (_day(r.start), DateTime(end.year, end.month, end.day + 1));
    }
  }

  bool contains(DateTime d) {
    final b = bounds;
    if (b == null) return true;
    return !d.isBefore(b.$1) && d.isBefore(b.$2);
  }

  /// The first day of each month in it. None for "All".
  Iterable<DateTime> get months sync* {
    final b = bounds;
    if (b == null) return;
    for (var m = DateTime(b.$1.year, b.$1.month); m.isBefore(b.$2); m = DateTime(m.year, m.month + 1)) {
      yield m;
    }
  }

  bool get canStep => kind != PeriodKind.all && kind != PeriodKind.custom;

  Period step(int by) {
    final a = anchor;
    final next = switch (kind) {
      PeriodKind.daily => DateTime(a.year, a.month, a.day + by),
      PeriodKind.weekly => DateTime(a.year, a.month, a.day + 7 * by),
      PeriodKind.monthly => DateTime(a.year, a.month + by, 1),
      PeriodKind.yearly => DateTime(bounds!.$1.year + by, yearStart),
      _ => a,
    };
    return at(kind, next);
  }

  String get label {
    final b = bounds;
    switch (kind) {
      case PeriodKind.all:
        return texts.allTime;
      case PeriodKind.daily:
        return Fmt.relativeDay(anchor);
      case PeriodKind.weekly:
        final end = b!.$2.subtract(const Duration(days: 1));
        return texts.periodFromTo(Fmt.dayShort(b.$1), Fmt.dayShort(end));
      case PeriodKind.monthly:
        return Fmt.month(anchor);
      case PeriodKind.yearly:
        final (start, end) = b!;
        if (yearStart == DateTime.january) return '${start.year}';
        return texts.monthsSpan(Fmt.monthYear(start), Fmt.monthYear(DateTime(end.year, end.month - 1)));
      case PeriodKind.custom:
        final end = b!.$2.subtract(const Duration(days: 1));
        return texts.periodFromTo(Fmt.dayShort(b.$1), Fmt.dayShort(end));
    }
  }
}
