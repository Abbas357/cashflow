DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// The start of the day [days] calendar days after [d].
DateTime dayAfter(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

/// Whole days from [from] to [to], by the calendar, not by 24 hours (a day
/// with a clock change is 23 or 25 hours long).
int daysBetween(DateTime from, DateTime to) => (dayOf(to).difference(dayOf(from)).inHours / 24).round();
