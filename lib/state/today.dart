import '../core/utils/days.dart';
import '../data/models/models.dart';
import '../services/due_sources.dart';
import '../services/reminders.dart';
import 'day_note.dart' show inAndOut;
import 'ledger_controller.dart';

int _cents(double v) => (v * 100).round();

double _sum(Iterable<double> of) => of.fold(0, (s, v) => s + _cents(v)) / 100;

enum TodayWhen {
  late,
  today,
  week,
  month;

  /// Null for what is further away than the page looks.
  static TodayWhen? of(int days) => switch (days) {
    < 0 => late,
    0 => today,
    <= 7 => week,
    <= 30 => month,
    _ => null,
  };
}

class TodayRow {
  final DueItem item;
  final Account account;
  final BookCurrency currency;
  final int days;

  const TodayRow(this.item, this.account, this.currency, this.days);
}

/// What is to pay and to collect in one currency.
class TodaySums {
  final BookCurrency currency;
  final double toPay;
  final double toCollect;

  const TodaySums(this.currency, this.toPay, this.toCollect);

  /// One for each currency that has an amount, in the order of the rows.
  static List<TodaySums> of(Iterable<TodayRow> rows) {
    final by = <String, List<TodayRow>>{};
    for (final r in rows) {
      if (r.item.amount != null && r.item.side != null) by.putIfAbsent(r.currency.code, () => []).add(r);
    }
    double side(List<TodayRow> rows, EntryType side) => _sum([for (final r in rows) if (r.item.side == side) r.item.amount!]);
    return [for (final g in by.values) TodaySums(g.first.currency, side(g, EntryType.cashOut), side(g, EntryType.cashIn))];
  }
}

class CashInHand {
  final BookCurrency currency;
  final List<(Account, double)> books;
  final double inToday;
  final double outToday;

  const CashInHand(this.currency, this.books, this.inToday, this.outToday);

  double get total => _sum(books.map((b) => b.$2));
}

/// More is to pay, late and in the next 7 days, than there is cash. What is to collect by then is told apart: it may not come.
class TodayShort {
  final BookCurrency currency;
  final double toPay;
  final double cash;
  final double toCollect;

  const TodayShort(this.currency, this.toPay, this.cash, this.toCollect);

  double get short => _sum([toPay, -cash]);
}

/// Amounts of two currencies are never added together.
class TodayBook {
  final DateTime today;
  final Map<TodayWhen, List<TodayRow>> groups;
  final List<CashInHand> cash;
  final List<TodayShort> shorts;

  /// The currencies of what is to pay within the 7 days that no cash book is in, when [shorts] says something.
  final List<String> notCounted;

  /// The types that could not be read.
  final List<AccountType> failed;

  const TodayBook._(this.today, this.groups, this.cash, this.shorts, this.notCounted, this.failed);

  /// [accounts] as `LedgerController.byCurrency` gives them, [totals] as `LedgerRepository.accountTotals` does, and the [entries] of today.
  factory TodayBook.of({
    required DateTime today,
    required List<(BookCurrency, List<Account>)> accounts,
    required List<DueItem> items,
    required Map<String, (double, double, int)> totals,
    required List<Entry> entries,
    List<AccountType> failed = const [],
  }) {
    final of = {for (final (currency, list) in accounts) for (final a in list) a.id: (a, currency)};
    final rows = [
      for (final i in items)
        if (of[i.account] case (final account, final currency)?) TodayRow(i, account, currency, daysBetween(today, i.due)),
    ]..sort((a, b) {
      final byDay = a.item.due.compareTo(b.item.due);
      return byDay != 0 ? byDay : a.account.name.toLowerCase().compareTo(b.account.name.toLowerCase());
    });
    final groups = <TodayWhen, List<TodayRow>>{};
    for (final r in rows) {
      final when = TodayWhen.of(r.days);
      if (when != null) groups.putIfAbsent(when, () => []).add(r);
    }

    final cash = <CashInHand>[];
    for (final (currency, list) in accounts) {
      final books = [
        for (final a in list)
          if (a.isCashBook) (a, _sum([totals[a.id]?.$1 ?? 0, -(totals[a.id]?.$2 ?? 0)])),
      ];
      if (books.isEmpty) continue;
      final ids = {for (final (a, _) in books) a.id};
      final (cashIn, cashOut) = inAndOut([for (final e in entries) if (ids.contains(e.accountId) && dayOf(e.occurredAt) == today) e]);
      cash.add(CashInHand(currency, books, cashIn, cashOut));
    }

    final soon = TodaySums.of([for (final when in [TodayWhen.late, TodayWhen.today, TodayWhen.week]) ...?groups[when]]);
    final shorts = <TodayShort>[], others = <String>[];
    for (final s in soon) {
      if (s.toPay < 0.005) continue;
      final c = cash.where((c) => c.currency.code == s.currency.code).firstOrNull;
      if (c == null) {
        others.add(s.currency.code);
      } else if (_cents(s.toPay) > _cents(c.total)) {
        shorts.add(TodayShort(s.currency, s.toPay, c.total, s.toCollect));
      }
    }
    return TodayBook._(today, groups, cash, shorts, shorts.isEmpty ? const [] : others, failed);
  }

  List<TodayRow> rows(TodayWhen when) => groups[when] ?? const [];
}

/// Reads only the types that have an account. One that cannot be read, or on the web fetched, is left out and named.
Future<TodayBook> readToday(LedgerController ledger) async {
  final today = dayOf(DateTime.now());
  final accounts = ledger.byCurrency(ledger.accounts);
  final types = {for (final a in ledger.accounts) a.type};
  final failed = <AccountType>{};
  final items = await Future.wait([
    for (final (type, source) in dueSources)
      if (types.contains(type))
        source(ledger.repo, ask: const DueAsk(today: true)).catchError((Object _) {
          failed.add(type);
          return const <DueItem>[];
        }),
  ]);
  return TodayBook.of(
    today: today,
    accounts: accounts,
    items: [for (final list in items) ...list],
    totals: await ledger.repo.accountTotals(),
    entries: await ledger.repo.entriesFrom(today),
    failed: [for (final type in AccountType.values) if (failed.contains(type)) type],
  );
}
