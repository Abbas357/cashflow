import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import 'analytics.dart';
import 'savings.dart' show ordinal;

/// A sentence that sets two amounts side by side. [more] is above zero when more went out than before; what stands
/// between `<b>` and `</b>` says so in words, and takes the colour.
typedef Compared = ({String text, double more});

/// [text] with each amount kept on one line with its symbol.
String unbroken(String text) {
  final symbol = Fmt.currency;
  if (symbol.isEmpty) return text;
  return Fmt.symbolAfter ? text.replaceAll(' $symbol', '\u00A0$symbol') : text.replaceAll('$symbol ', '$symbol\u00A0');
}

String limitWords(MonthlyLimit l, {String Function(double) money = Fmt.money}) =>
    l.isOver ? '${money(-l.left)} over the limit of ${money(l.limit)}' : '${money(l.left)} left of ${money(l.limit)}';

String monthWords(Bucket month) {
  final (name, cashIn, cashOut) = (Fmt.monthName(month.start), Fmt.money(month.cashIn), Fmt.money(month.cashOut));
  final net = Analytics.cents(month.net);
  return net < 0
      ? 'In $name you received $cashIn and spent $cashOut. That is ${Fmt.money(-net)} more than came in.'
      : 'In $name you received $cashIn and spent $cashOut. ${Fmt.money(net)} is left over.';
}

String mostWords(Spending most) => 'Most went to ${most.name}: ${Fmt.money(most.total)}.';

Compared byThisDayWords(({double now, double before}) s) {
  final more = Analytics.cents(s.now - s.before);
  final (before, by) = (Fmt.money(s.before), Fmt.money(more.abs()));
  return (
    more: more,
    text: more == 0
        ? 'By this day last month you had spent $before. This month is the same.'
        : more > 0
        ? 'By this day last month you had spent $before. This month is <b>$by more</b>.'
        : 'By this day last month you had spent $before. This month is <b>$by less</b>.',
  );
}

/// The same as [byThisDayWords], under the amount of this month.
String spentNote(({double now, double before})? s) {
  if (s == null) return 'Nothing spent by this day last month';
  final more = Analytics.cents(s.now - s.before);
  final by = Fmt.money(more.abs());
  return more == 0
      ? 'The same as by this day last month'
      : more > 0
      ? '$by more than by this day last month'
      : '$by less than by this day last month';
}

({String amount, String note}) keptWords(Bucket month) {
  final net = Analytics.cents(month.net);
  final cashIn = Fmt.money(month.cashIn);
  return (
    amount: net < 0 ? '${Fmt.money(-net)} short' : Fmt.money(net),
    note: month.cashIn == 0
        ? 'No cash in this month yet'
        : net < 0
        ? 'Against $cashIn cash in'
        : 'Of $cashIn cash in',
  );
}

Compared weekWords(({double last, double usual}) w) {
  final more = Analytics.cents(w.last - w.usual);
  final (last, usual, by) = (Fmt.money(w.last), Fmt.money(w.usual), Fmt.money(more.abs()));
  return (
    more: more,
    text: more == 0
        ? 'Last 7 days: $last. A usual week: $usual. That is the same.'
        : more > 0
        ? 'Last 7 days: $last. A usual week: $usual. That is <b>$by more</b>.'
        : 'Last 7 days: $last. A usual week: $usual. That is <b>$by less</b>.',
  );
}

String daysWords(int days) => days == 1 ? 'You recorded on 1 day this month.' : 'You recorded on $days days this month.';

String everyMonthWords(Entry latest) =>
    '${latest.note.trim()}, about ${Fmt.money(latest.amount)}, around the ${ordinal(latest.occurredAt.day)}';
