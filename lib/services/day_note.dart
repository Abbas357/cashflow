import '../core/utils/days.dart';
import '../core/utils/formatters.dart';
import '../l10n/today_texts.dart';
import '../state/ledger_controller.dart';

/// What came in and went out on [day], over all cash books, each currency apart.
Future<String> dayNote(LedgerController ledger, DateTime day) async {
  await todayTexts.follow();
  if (ledger.settings.plainNotices) return todayWords.noteReady;
  final from = dayOf(day);
  final written = await ledger.repo.accountTotals(from: from, to: dayAfter(from, 1));
  String? said;
  for (final (currency, books) in ledger.byCurrency(ledger.accounts.where((a) => a.isCashBook && written.containsKey(a.id)))) {
    String sum(double Function((double, double, int)) of) =>
        Fmt.money(books.fold(0, (s, a) => s + of(written[a.id]!)), symbol: currency.symbol);
    final (cashIn, cashOut) = (sum((w) => w.$1), sum((w) => w.$2));
    said = said == null ? todayWords.noteToday(cashIn, cashOut) : todayWords.noteMore(said, cashIn, cashOut);
  }
  return said ?? todayWords.noteNothing;
}
