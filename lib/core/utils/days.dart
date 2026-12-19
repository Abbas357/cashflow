import 'dart:math' as math;

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// The start of the day [days] calendar days after [d].
DateTime dayAfter(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

/// Whole days from [from] to [to], by the calendar, not by 24 hours (a day
/// with a clock change is 23 or 25 hours long).
int daysBetween(DateTime from, DateTime to) => (dayOf(to).difference(dayOf(from)).inHours / 24).round();

/// [d] moved by [months] calendar months, on the same day of the month or
/// the month's last day when it is shorter.
DateTime addMonths(DateTime d, int months) {
  final first = DateTime(d.year, d.month + months);
  final last = DateTime(first.year, first.month + 1, 0).day;
  return DateTime(first.year, first.month, math.min(d.day, last));
}
