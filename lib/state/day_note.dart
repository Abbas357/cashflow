import '../core/utils/days.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../l10n/today_texts.dart';
import 'ledger_controller.dart';

/// How many evenings are planned ahead. They are written anew whenever the books change.
const _evenings = 7;

/// Money moved from one of the books to another came from nowhere and went nowhere.
(double, double) inAndOut(List<Entry> entries) {
  final halves = <String, int>{};
  for (final e in entries) {
    if (e.transferId case final id?) halves[id] = (halves[id] ?? 0) + 1;
  }
  var cashIn = 0, cashOut = 0;
  for (final e in entries) {
    if (halves[e.transferId] == 2) continue;
    final cents = (e.amount * 100).round();
    e.type.isIn ? cashIn += cents : cashOut += cents;
  }
  return (cashIn / 100, cashOut / 100);
}

/// What came in and went out on the day [from] and on those after it, over all cash books. Null where this phone cannot know it.
Future<List<(DateTime, String?)>> dayNotesOf(LedgerController ledger, DateTime from) async {
  await todayTexts.follow();
  final books = [for (final a in ledger.accounts) if (a.isCashBook) a];
  if (books.isEmpty) return const [];
  final entries = await ledger.repo.entriesFrom(from);
  final groups = ledger.byCurrency(books);
  return [
    for (final day in [for (var i = 0; i < _evenings; i++) dayAfter(from, i)])
      () {
        final said = <String>[];
        for (final (currency, accounts) in groups) {
          final ids = {for (final a in accounts) a.id};
          final here = [for (final e in entries) if (ids.contains(e.accountId) && dayOf(e.occurredAt) == day) e];
          if (here.isEmpty) continue;
          final (cashIn, cashOut) = inAndOut(here);
          final shownIn = Fmt.money(cashIn, symbol: currency.symbol), shownOut = Fmt.money(cashOut, symbol: currency.symbol);
          said.add(groups.length > 1 ? todayWords.noteTotalsIn(currency.code, shownIn, shownOut) : todayWords.noteTotals(shownIn, shownOut));
        }
        if (said.isNotEmpty) return (day, said.join('. '));
        // Another device may write on a day when the app was not opened here.
        return (day, day == from || ledger.settings.cloudUserId == null ? todayWords.noteNone : null);
      }(),
  ];
}
