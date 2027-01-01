import 'package:flutter/foundation.dart';

import '../core/utils/days.dart';
import '../data/models/models.dart';
import '../services/reminders.dart';
import 'ledger_controller.dart';

enum DueGroup {
  late,
  today,
  week,
  month;

  /// Null for what is further away than Today looks.
  static DueGroup? of(int days) => switch (days) {
    < 0 => late,
    0 => today,
    <= 7 => week,
    <= 30 => month,
    _ => null,
  };
}

class DueRow {
  final Account account;
  final BookCurrency currency;
  final DueItem item;

  /// Until it is due, less than 0 when it is late.
  final int days;

  const DueRow(this.account, this.currency, this.item, this.days);

  /// Whether [DueItem.say] has no day in it, so that the day has to stand beside it.
  bool get dayless => days != 0 && item.say(days) == item.say(0);
}

/// What is to pay and to collect in one currency.
typedef DueSums = ({BookCurrency currency, double pay, double collect});

/// The cash books in one currency.
class CashInHand {
  final BookCurrency currency;
  final List<(Account, double)> books;

  /// Written for today.
  final double cashIn;
  final double cashOut;

  const CashInHand(this.currency, this.books, this.cashIn, this.cashOut);

  double get total => _sum(books.map((b) => b.$2));
}

/// To pay by the end of the next 7 days, against the cash in hand in the same currency.
class Shortfall {
  final BookCurrency currency;
  final double pay;
  final double cash;

  /// Never added to [cash]: it may not come.
  final double collect;

  const Shortfall(this.currency, this.pay, this.cash, this.collect);

  double get short => _sum([pay, -cash]);
}

double _sum(Iterable<double> amounts) => amounts.fold(0, (s, a) => s + (a * 100).round()) / 100;

/// What every account gives for today. It works out no day and no amount: each row is what its type's own book says.
class TodayBook {
  final DateTime today;

  /// By currency, that of the open account first.
  final List<CashInHand> cash;
  final Map<DueGroup, List<DueRow>> groups;

  /// Types that could not be read.
  final List<AccountType> unread;

  TodayBook._(this.today, this.cash, this.groups, this.unread);

  factory TodayBook.of({
    required DateTime today,
    required List<(BookCurrency, List<Account>)> accounts,
    required Map<String, (double, double, int)> totals,
    required Map<String, (double, double, int)> written,
    required List<DueItem> items,
    List<AccountType> unread = const [],
  }) {
    final byId = {for (final (currency, some) in accounts) for (final a in some) a.id: (a, currency)};
    final cash = <CashInHand>[];
    for (final (currency, some) in accounts) {
      final books = [for (final a in some) if (a.isCashBook) a];
      if (books.isEmpty) continue;
      (double, double, int) of(Map<String, (double, double, int)> from, Account a) => from[a.id] ?? (0, 0, 0);
      cash.add(
        CashInHand(
          currency,
          [for (final a in books) (a, _sum([of(totals, a).$1, -of(totals, a).$2]))],
          _sum(books.map((a) => of(written, a).$1)),
          _sum(books.map((a) => of(written, a).$2)),
        ),
      );
    }
    final groups = {for (final g in DueGroup.values) g: <DueRow>[]};
    for (final item in items) {
      final days = daysBetween(today, item.due);
      if (byId[item.account] case (final account, final currency)) groups[DueGroup.of(days)]?.add(DueRow(account, currency, item, days));
    }
    for (final rows in groups.values) {
      rows.sort((a, b) => a.days != b.days ? a.days.compareTo(b.days) : a.item.key.compareTo(b.item.key));
    }
    return TodayBook._(today, cash, groups, unread);
  }

  static Future<TodayBook> read(LedgerController ledger, List<(AccountType, DueSource)> sources) async {
    final today = dayOf(DateTime.now());
    final accounts = ledger.accounts;
    final types = {for (final a in accounts) a.type};
    final unread = <AccountType>{};
    Future<List<DueItem>> due(AccountType type, DueSource source) async {
      try {
        return await source(ledger.repo, forToday: true);
      } catch (e) {
        debugPrint('Cash Flow: could not read what is due in ${type.name}: $e');
        unread.add(type);
        return const [];
      }
    }

    final cash = accounts.any((a) => a.isCashBook);
    final items = await Future.wait([
      for (final (type, source) in sources)
        if (types.contains(type)) due(type, source),
    ]);
    return TodayBook.of(
      today: today,
      accounts: ledger.byCurrency(accounts),
      totals: cash ? await ledger.repo.accountTotals() : const {},
      written: cash ? await ledger.repo.accountTotals(from: today, to: dayAfter(today, 1)) : const {},
      items: [for (final some in items) ...some],
      unread: [...unread],
    );
  }

  bool get nothingDue => groups.values.every((rows) => rows.isEmpty);

  /// Of [some], by currency: they are never added together.
  List<DueSums> sums(Iterable<DueGroup> some) {
    final out = <String, (BookCurrency, List<double>, List<double>)>{for (final c in cash) c.currency.code: (c.currency, [], [])};
    for (final group in some) {
      for (final row in groups[group]!) {
        final amount = row.item.amount;
        if (amount == null) continue;
        final (_, pay, collect) = out[row.currency.code] ??= (row.currency, [], []);
        (row.item.collect ? collect : pay).add(amount);
      }
    }
    return [
      for (final (currency, pay, collect) in out.values)
        if (pay.isNotEmpty || collect.isNotEmpty) (currency: currency, pay: _sum(pay), collect: _sum(collect)),
    ];
  }

  static const _soon = [DueGroup.late, DueGroup.today, DueGroup.week];

  /// The currencies in which the cash in hand does not reach to what is late or due in the next 7 days.
  List<Shortfall> get shortfalls => [
    for (final sum in sums(_soon))
      for (final c in cash)
        if (c.currency.code == sum.currency.code && sum.pay > c.total && sum.pay > 0) Shortfall(c.currency, sum.pay, c.total, sum.collect),
  ];

  /// To pay by then in a currency no cash book is in, so that [shortfalls] cannot count it.
  List<DueSums> get leftOut => [
    for (final sum in sums(_soon))
      if (sum.pay > 0 && !cash.any((c) => c.currency.code == sum.currency.code)) sum,
  ];
}
