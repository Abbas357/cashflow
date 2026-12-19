import 'dart:math' as math;

import 'package:intl/intl.dart';

import '../core/utils/days.dart';
import '../core/utils/formatters.dart';
import 'debts.dart' show dueIn;

export '../core/utils/days.dart';
export 'debts.dart' show dueIn;

/// The first day of [d]'s month.
DateTime monthOf(DateTime d) => DateTime(d.year, d.month);

/// [month] moved by [n] calendar months.
DateTime monthAfter(DateTime month, int n) => DateTime(month.year, month.month + n);

/// Calendar months from the month of [from] to that of [to]: 0 in the same month.
int monthSpan(DateTime from, DateTime to) => (to.year - from.year) * 12 + to.month - from.month;

/// The day of [month] something due on [day] falls on; 31 is the last day
/// of a shorter month.
DateTime dayInMonth(DateTime month, int day) {
  final last = DateTime(month.year, month.month + 1, 0).day;
  return DateTime(month.year, month.month, math.min(math.max(day, 1), last));
}

int _cents(num v) => (v * 100).round();

/// The most months looked at past the last one due: 50 years paid ahead.
const _most = 600;

/// What one person owes every month, such as rent or a monthly fee: an
/// amount from [start], changed from a month on by [changes], up to the
/// month of [end].
class DuePlan {
  /// The first day owed; its month is owed in full.
  final DateTime start;

  /// The last day; the whole month it falls in is owed, nothing after.
  final DateTime? end;

  /// The day of the month it is due on; 31 is the last day of a shorter
  /// month.
  final int dueDay;

  /// Owed each month from the start.
  final double amount;

  /// A new amount from a month on. For two from the same month, the later
  /// one in the list counts.
  final List<(DateTime, double)> changes;

  DuePlan({required DateTime start, DateTime? end, required this.dueDay, required this.amount, List<(DateTime, double)> changes = const []})
    : start = dayOf(start),
      end = end == null ? null : dayOf(end),
      changes = [for (final (m, a) in changes) (monthOf(m), a)]..sort((a, b) => a.$1.compareTo(b.$1));

  DateTime get firstMonth => monthOf(start);

  /// The last month owed; null while it goes on.
  DateTime? get lastMonth {
    final e = end;
    if (e == null) return null;
    final m = monthOf(e);
    return m.isBefore(firstMonth) ? firstMonth : m;
  }

  bool covers(DateTime month) {
    final m = monthOf(month);
    final last = lastMonth;
    return !m.isBefore(firstMonth) && (last == null || !m.isAfter(last));
  }

  /// What [month] is owed: the last change made from it or earlier, or
  /// the amount from the start. Nothing outside the plan.
  double amountIn(DateTime month) {
    if (!covers(month)) return 0;
    final m = monthOf(month);
    var v = amount;
    for (final (from, a) in changes) {
      if (from.isAfter(m)) break;
      v = a;
    }
    return v;
  }

  /// The day [month] is due: its due day, or the start in the first month
  /// when that comes later.
  DateTime dueOnIn(DateTime month) {
    final d = dayInMonth(monthOf(month), dueDay);
    return monthOf(month) == firstMonth && start.isAfter(d) ? start : d;
  }
}

/// How one month shows on the month grid.
enum MonthMark {
  paid,

  /// Some paid, the rest not late yet.
  part,

  /// Not fully paid after its due day.
  late,

  /// Not paid, due this month and not late yet.
  due,

  /// A later month not paid yet.
  upcoming,
}

/// One month of a plan: what it is owed and what has been paid of it.
class DueMonth {
  /// Its first day.
  final DateTime month;
  final DateTime dueOn;
  final double amount;
  final double paid;

  const DueMonth(this.month, this.dueOn, this.amount, this.paid);

  double get left => math.max(0, _cents(amount) - _cents(paid)) / 100;
  bool get settled => left < 0.005;
  bool get partPaid => paid >= 0.005 && !settled;

  MonthMark mark(DateTime today) {
    if (settled) return MonthMark.paid;
    if (dueOn.isBefore(dayOf(today))) return MonthMark.late;
    if (partPaid) return MonthMark.part;
    return monthOf(today).isBefore(month) ? MonthMark.upcoming : MonthMark.due;
  }
}

/// Where a plan stands this month.
enum DueStatus {
  paid,
  partPaid,
  notPaid,

  /// Something is owed after its due day.
  overdue,

  /// It starts later.
  notStarted,

  /// It ended and nothing is owed.
  settled,
}

/// A plan and its payments worked out month by month. Every payment pays
/// off the oldest month still owed first, then the next; money beyond the
/// months owed so far pays later months ahead.
class MonthlyDues {
  final DuePlan plan;

  /// The start of the day this was worked out for.
  final DateTime today;

  /// Every month from the first to this one (or to the last, once it
  /// ended), then any later month paid ahead, oldest first.
  final List<DueMonth> months;

  /// For each payment, by its id: the months it paid and how much of each.
  final Map<String, List<(DateTime, double)>> covers;

  /// Paid beyond every month of a plan that ended.
  final double extra;

  const MonthlyDues._(this.plan, this.today, this.months, this.covers, this.extra);

  /// [payments] are the id, the day paid and the amount; they pay off
  /// months in the order of their day, then the order given.
  factory MonthlyDues.of(DuePlan plan, List<(String, DateTime, double)> payments, {DateTime? now}) {
    final today = dayOf(now ?? DateTime.now());
    final first = plan.firstMonth;
    final last = plan.lastMonth;
    final through = last != null && last.isBefore(monthOf(today)) ? last : monthOf(today);
    final due = math.max(0, monthSpan(first, through) + 1);

    final owed = <int>[];
    final paid = <int>[];
    int owedAt(int k) {
      while (owed.length <= k) {
        owed.add(_cents(plan.amountIn(monthAfter(first, owed.length))));
        paid.add(0);
      }
      return owed[k];
    }

    final order = [for (final (i, p) in payments.indexed) (i, p)]
      ..sort((a, b) {
        final c = dayOf(a.$2.$2).compareTo(dayOf(b.$2.$2));
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    final covers = <String, List<(DateTime, double)>>{};
    var extra = 0;
    var k = 0;
    for (final (_, (id, _, amount)) in order) {
      var left = _cents(amount);
      final cover = covers[id] = [];
      while (left > 0) {
        final m = monthAfter(first, k);
        if ((last != null && m.isAfter(last)) || k >= due + _most) {
          extra += left;
          break;
        }
        final room = owedAt(k) - paid[k];
        if (room <= 0) {
          k++;
          continue;
        }
        final take = math.min(room, left);
        paid[k] += take;
        left -= take;
        cover.add((m, take / 100));
      }
    }
    if (due > 0) owedAt(due - 1);
    return MonthlyDues._(
      plan,
      today,
      [
        for (var i = 0; i < owed.length; i++)
          if (i < due || paid[i] > 0)
            DueMonth(monthAfter(first, i), plan.dueOnIn(monthAfter(first, i)), owed[i] / 100, paid[i] / 100),
      ],
      covers,
      extra / 100,
    );
  }

  DateTime get thisMonth => monthOf(today);

  /// The months owed by now: up to and including this one.
  Iterable<DueMonth> get dueMonths => months.where((m) => !m.month.isAfter(thisMonth));

  DueMonth? month(DateTime m) {
    final key = monthOf(m);
    return months.where((d) => d.month == key).firstOrNull;
  }

  /// This month, when the plan owes it.
  DueMonth? get current => plan.covers(thisMonth) ? month(thisMonth) : null;

  /// Still owed from months before this one.
  double get arrears => _sum(dueMonths.where((m) => m.month.isBefore(thisMonth)));

  /// Still owed for this month and every month before it.
  double get owed => _sum(dueMonths);

  static double _sum(Iterable<DueMonth> list) => list.fold(0, (s, m) => s + _cents(m.left)) / 100;

  /// Months owed by now and not fully paid, oldest first.
  List<DueMonth> get unpaid => [for (final m in dueMonths) if (!m.settled) m];

  /// Days since the due day of the oldest month still owed; 0 when nothing
  /// owed is late.
  int get lateDays {
    final m = unpaid.firstOrNull;
    return m == null || !m.dueOn.isBefore(today) ? 0 : daysBetween(m.dueOn, today);
  }

  /// The first month not fully paid, owed now or later; null once a plan
  /// that ended is paid up.
  DueMonth? get next {
    for (final m in months) {
      if (!m.settled) return m;
    }
    final after = months.isEmpty ? plan.firstMonth : monthAfter(months.last.month, 1);
    if (!plan.covers(after)) return null;
    return DueMonth(after, plan.dueOnIn(after), plan.amountIn(after), 0);
  }

  /// Every month not fully paid, oldest first: those owed by now, then the
  /// months to come while the plan lasts, for paying several at once.
  Iterable<DueMonth> get open sync* {
    for (final m in months) {
      if (!m.settled) yield m;
    }
    var after = months.isEmpty ? plan.firstMonth : monthAfter(months.last.month, 1);
    for (var i = 0; i < _most && plan.covers(after); i++, after = monthAfter(after, 1)) {
      yield DueMonth(after, plan.dueOnIn(after), plan.amountIn(after), 0);
    }
  }

  /// The last month paid in full with every month before it; null when the
  /// first is not paid yet.
  DateTime? get paidUpTo {
    DateTime? out;
    for (final m in months) {
      if (!m.settled) break;
      out = m.month;
    }
    return out;
  }

  DueStatus get status {
    if (today.isBefore(plan.start)) return DueStatus.notStarted;
    if (lateDays > 0) return DueStatus.overdue;
    final c = current;
    if (c == null) return owed >= 0.005 ? DueStatus.notPaid : DueStatus.settled;
    if (c.settled) return DueStatus.paid;
    return c.partPaid ? DueStatus.partPaid : DueStatus.notPaid;
  }

  /// "Paid", "Part paid", "Not paid", "Overdue by 4 days".
  String get statusLabel => switch (status) {
    DueStatus.paid => 'Paid',
    DueStatus.partPaid => 'Part paid',
    DueStatus.notPaid => 'Not paid',
    DueStatus.overdue => dueIn(-lateDays),
    DueStatus.notStarted => 'Not started',
    DueStatus.settled => 'Settled',
  };
}

/// "March 2027", "March and April 2027", "January to April 2027",
/// "December 2026 to February 2027", for months in a row.
String monthsText(List<DateTime> months) {
  if (months.isEmpty) return '';
  final a = months.first, b = months.last;
  if (months.length == 1) return Fmt.month(a);
  final join = months.length == 2 ? 'and' : 'to';
  return a.year == b.year ? '${DateFormat('MMMM').format(a)} $join ${Fmt.month(b)}' : '${Fmt.month(a)} $join ${Fmt.month(b)}';
}
