import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import 'analytics.dart';
import 'savings.dart' show ordinal;

/// Whole, with what is worked out put in its places, so that it can be translated.
class Sentence {
  final String text;

  /// The part of [text] that compares two amounts, in the colour of Cash Out when it is [more] and of Cash In when it is less.
  final String? mark;
  final bool more;

  const Sentence(this.text, {this.mark, this.more = false});
}

/// What Insights says about a book in plain words, by fixed rules (39.7 and 39.8 of `docs/prompt/phases`). Transfers are left out.
class InWords {
  InWords._();

  static String _money(double v) => Fmt.moneyInText(v);

  static String _than(double by) => '${_money(by.abs())} ${by > 0 ? 'more' : 'less'}';

  static double _gap(double a, double b) => ((a - b) * 100).roundToDouble() / 100;

  /// Of this month, in the order they are shown.
  static List<Sentence> month(List<Entry> entries, {Map<String, CashCategory> categories = const {}, DateTime? now}) {
    final n = now ?? DateTime.now();
    final here = [
      for (final e in Analytics.withoutTransfers(entries))
        if (e.occurredAt.year == n.year && e.occurredAt.month == n.month) e,
    ];
    final total = Analytics.lastMonths(here, 1, Fmt.monthName, now: n).single;
    final left = _gap(total.cashIn, total.cashOut);
    final most = Analytics.topSpending(here, categories: categories, limit: 1).firstOrNull;
    final week = Analytics.week(entries, now: n);
    final days = Analytics.daysRecorded(entries, now: n);
    return [
      if (here.isNotEmpty)
        Sentence(
          'In ${total.label} you received ${_money(total.cashIn)} and spent ${_money(total.cashOut)}. '
          '${left < 0 ? 'That is ${_money(-left)} more than came in.' : '${_money(left)} is left over.'}',
        ),
      if (most != null && (most.category != null || most.name != Analytics.noNote))
        Sentence('Most went to ${most.name}: ${_money(most.total)}.'),
      if (Analytics.byThisDay(entries, now: n) case (:final now, :final before))
        switch (_gap(now, before)) {
          0 => Sentence('By this day last month you had spent ${_money(before)}. This month is the same.'),
          final by => Sentence(
            'By this day last month you had spent ${_money(before)}. This month is ${_than(by)}.',
            mark: _than(by),
            more: by > 0,
          ),
        },
      // With nothing spent in all of the 35 days there is nothing to say.
      if (week case (:final last, :final usual) when last > 0 || usual > 0)
        switch (_gap(last, usual)) {
          0 => Sentence('Last 7 days: ${_money(last)}. A usual week: ${_money(usual)}. That is the same.'),
          final by => Sentence(
            'Last 7 days: ${_money(last)}. A usual week: ${_money(usual)}. That is ${_than(by)}.',
            mark: _than(by),
            more: by > 0,
          ),
        },
      if (days > 0) Sentence('You recorded on $days ${days == 1 ? 'day' : 'days'} this month.'),
    ];
  }

  /// Under "Spent this month".
  static Sentence spentNote(List<Entry> entries, {DateTime? now}) {
    final both = Analytics.byThisDay(entries, now: now);
    if (both == null) return const Sentence('Nothing spent by this day last month');
    final by = _gap(both.now, both.before);
    return by == 0
        ? const Sentence('The same as by this day last month')
        : Sentence('${_than(by)} than by this day last month', mark: _than(by), more: by > 0);
  }

  /// "Kept this month", and what stands under it. [month] is without transfers.
  static (String, String) kept(Bucket month) {
    final left = _gap(month.cashIn, month.cashOut);
    return (
      left < 0 ? '${_money(-left)} short' : _money(left),
      month.cashIn == 0 ? 'No cash in this month yet' : 'Of ${_money(month.cashIn)} cash in',
    );
  }

  static String comesBack(Entry e) => '${e.note.trim()}, about ${_money(e.amount)}, around the ${ordinal(e.occurredAt.day)}';
}
