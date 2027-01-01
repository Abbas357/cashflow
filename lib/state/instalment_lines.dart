import 'dart:math' as math;

import '../data/models/models.dart';
import '../l10n/instalments_texts.dart';
import 'dues.dart';

int planCents(num v) => (v * 100).round();

int _ceil(int a, int b) => (a + b - 1) ~/ b;

/// Ten years of weeks and a little over.
const mostInstalments = 600;

typedef DayAmount = ({DateTime day, double amount});

/// Each a whole amount rounded up, and the last takes the rest. A price too small for that is split to the cent. Null when it cannot be split.
List<double>? splitPrice(double price, int count) {
  final total = planCents(price);
  if (total <= 0 || count < 1 || count > mostInstalments) return null;
  for (final unit in const [100, 1]) {
    final each = _ceil(total, count * unit) * unit;
    final last = total - each * (count - 1);
    if (last > 0) return [for (var i = 1; i < count; i++) each / 100, last / 100];
  }
  return null;
}

/// As many of [each] as it takes, and the last takes the rest.
List<double>? splitByAmount(double price, double each) {
  final total = planCents(price), one = planCents(each);
  if (total <= 0 || one <= 0) return null;
  final count = _ceil(total, one);
  if (count > mostInstalments) return null;
  return [for (var i = 1; i < count; i++) one / 100, (total - one * (count - 1)) / 100];
}

/// Counted from the first day each time, so the 31st comes back after a shorter month. [on] is the day of the month when
/// [first] itself falls in a shorter one.
DateTime instalmentDay(DateTime first, PlanEvery every, int n, {int? on}) => switch (every) {
  PlanEvery.month when on != null && on > first.day && _monthEnd(first) == first.day => _inMonth(first.year, first.month + n, on),
  PlanEvery.month => addMonths(first, n),
  PlanEvery.week => dayAfter(first, 7 * n),
  PlanEvery.fortnight => dayAfter(first, 14 * n),
};

List<DayAmount> instalmentDays(List<double> amounts, DateTime first, PlanEvery every, {int? on}) => [
  for (final (i, a) in amounts.indexed) (day: instalmentDay(dayOf(first), every, i, on: on), amount: a),
];

int _monthEnd(DateTime d) => DateTime(d.year, d.month + 1, 0).day;

DateTime _inMonth(int year, int month, int day) => DateTime(year, month, math.min(day, _monthEnd(DateTime(year, month))));

/// The day of the month [days] go by at [i]: 31 for 28 February when the one before or after is on the 31st.
int monthDay(List<DateTime> days, int i) {
  final d = days[i];
  if (d.day != _monthEnd(d)) return d.day;
  return [d.day, if (i > 0) days[i - 1].day, if (i + 1 < days.length) days[i + 1].day].reduce(math.max);
}

double amountOf(Iterable<DayAmount> lines) => lines.fold(0, (s, l) => s + planCents(l.amount)) / 100;

/// Something owed on a day: an instalment, or a late charge typed by hand.
class PlanLine {
  /// Counted from 1; none for a late charge.
  final int? number;
  final DateTime day;
  final double amount;
  final double paid;

  const PlanLine({required this.number, required this.day, required this.amount, this.paid = 0});

  bool get charge => number == null;
  double get left => math.max(0, planCents(amount) - planCents(paid)) / 100;
  bool get settled => left < 0.005;

  bool late(DateTime today) => !settled && day.isBefore(today);

  MonthMark mark(DateTime today) {
    if (settled) return MonthMark.paid;
    if (day.isBefore(today)) return MonthMark.late;
    if (paid >= 0.005) return MonthMark.part;
    return day == today ? MonthMark.due : MonthMark.upcoming;
  }

  String get name => nameIn(instalmentsWords);
  String nameIn(InstalmentsTexts words) => charge ? words.lateCharge : words.instalmentNumbered('$number');
}

/// The list of the latest change that has one, else the days agreed at first. One list counts whole, so two devices that both
/// move the days while offline never leave two lists added together.
List<InstalmentDue> duesNow(List<InstalmentDue> dues, List<InstalmentChange> changes) {
  final lists = duesByChange(dues);
  final order = [...changes]..sort((a, b) {
      final c = a.createdAt.compareTo(b.createdAt);
      return c != 0 ? c : a.id.compareTo(b.id);
    });
  for (final c in order.reversed) {
    if (lists[c.id] case final list?) return list;
  }
  return lists[null] ?? const [];
}

Map<String?, List<InstalmentDue>> duesByChange(List<InstalmentDue> dues) {
  final out = <String?, List<InstalmentDue>>{};
  for (final d in dues) {
    (out[d.changeId] ??= []).add(d);
  }
  for (final list in out.values) {
    list.sort((a, b) {
      final c = a.day.compareTo(b.day);
      return c != 0 ? c : a.sortOrder.compareTo(b.sortOrder);
    });
  }
  return out;
}

/// What is owed line by line, with what was paid on it.
class PlanLines {
  final List<PlanLine> lines;

  /// What each payment paid, by the payment's id, as places in [lines].
  final Map<String, List<(int, double)>> covers;

  /// Received past the whole of it, which two devices can do while offline.
  final double over;

  const PlanLines._(this.lines, this.covers, this.over);

  /// Payments and discounts pay the oldest line first, in the order given. What was given back pays nothing.
  factory PlanLines.of(List<InstalmentDue> dues, List<InstalmentPayment> payments) {
    final owed = <({int? number, DateTime day, int amount})>[
      for (final (i, d) in dues.indexed) (number: i + 1, day: d.day, amount: planCents(d.amount)),
    ];
    for (final p in payments) {
      if (p.kind != PlanMoneyKind.charge) continue;
      final day = dayOf(p.occurredAt);
      final after = owed.indexWhere((l) => l.day.isAfter(day));
      owed.insert(after < 0 ? owed.length : after, (number: null, day: day, amount: planCents(p.amount)));
    }
    final paid = List.filled(owed.length, 0);
    final covers = <String, List<(int, double)>>{};
    var k = 0, over = 0;
    for (final p in payments) {
      if (p.kind != PlanMoneyKind.payment && p.kind != PlanMoneyKind.discount) continue;
      var left = planCents(p.amount);
      final cover = covers[p.id] = [];
      while (left > 0 && k < owed.length) {
        final take = math.min(owed[k].amount - paid[k], left);
        if (take > 0) {
          paid[k] += take;
          left -= take;
          cover.add((k, take / 100));
        }
        if (paid[k] >= owed[k].amount) k++;
      }
      over += left;
    }
    return PlanLines._(
      [for (final (i, l) in owed.indexed) PlanLine(number: l.number, day: l.day, amount: l.amount / 100, paid: paid[i] / 100)],
      covers,
      over / 100,
    );
  }

  double get left => lines.fold(0, (s, l) => s + planCents(l.left)) / 100;

  /// Of the instalments alone, which is what moving the days spreads again.
  double get instalmentsLeft => lines.fold(0, (s, l) => s + (l.charge ? 0 : planCents(l.left))) / 100;

  /// The instalments as far as they are paid; moving the days leaves these where they are.
  List<DayAmount> get kept => [for (final l in lines) if (!l.charge && l.paid >= 0.005) (day: l.day, amount: l.paid)];
}
