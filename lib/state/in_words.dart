import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../l10n/shared_texts.dart';
import 'analytics.dart';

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

  static String _than(double by) => (by > 0 ? texts.wordsMore : texts.wordsLess)(_money(by.abs()));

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
          (left < 0 ? texts.wordsMonthOver : texts.wordsMonthLeft)(
            total.label,
            _money(total.cashIn),
            _money(total.cashOut),
            _money(left.abs()),
          ),
        ),
      if (most != null && !most.noNote) Sentence(texts.wordsMost(most.name, _money(most.total))),
      if (Analytics.byThisDay(entries, now: n) case (:final now, :final before))
        switch (_gap(now, before)) {
          0 => Sentence(texts.wordsByDaySame(_money(before))),
          final by => Sentence(texts.wordsByDay(_money(before), _than(by)), mark: _than(by), more: by > 0),
        },
      // With nothing spent in all of the 35 days there is nothing to say.
      if (week case (:final last, :final usual) when last > 0 || usual > 0)
        switch (_gap(last, usual)) {
          0 => Sentence(texts.wordsWeekSame(_money(last), _money(usual))),
          final by => Sentence(texts.wordsWeek(_money(last), _money(usual), _than(by)), mark: _than(by), more: by > 0),
        },
      if (days > 0) Sentence(texts.wordsDays(days)),
    ];
  }

  /// Under "Spent this month".
  static Sentence spentNote(List<Entry> entries, {DateTime? now}) {
    final both = Analytics.byThisDay(entries, now: now);
    if (both == null) return Sentence(texts.wordsNothingByDay);
    final by = _gap(both.now, both.before);
    return by == 0
        ? Sentence(texts.wordsSameByDay)
        : Sentence(texts.wordsThanByDay(_than(by)), mark: _than(by), more: by > 0);
  }

  /// "Kept this month", and what stands under it. [month] is without transfers.
  static (String, String) kept(Bucket month) {
    final left = _gap(month.cashIn, month.cashOut);
    return (
      left < 0 ? texts.wordsShort(_money(-left)) : _money(left),
      month.cashIn == 0 ? texts.wordsNoCashIn : texts.wordsOfCashIn(_money(month.cashIn)),
    );
  }

  static String comesBack(Entry e) => texts.wordsComesBack(e.note.trim(), _money(e.amount), '${e.occurredAt.day}');
}
