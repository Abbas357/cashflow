import 'package:flutter/foundation.dart';

import '../data/models/models.dart';
import '../data/repositories/cash_book_links.dart';
import 'ledger_controller.dart';

/// The cash book lines of an account whose payments have a link, not an `entry_id` of their own.
mixin CashBookLines on ChangeNotifier {
  LedgerController get ledger;
  String get accountId;

  /// By the payment's id: the cash book's name, whether the line was deleted there, and the cash book's id.
  Map<String, (String, bool, String)> linked = const {};

  /// The payments whose line is in a cash book that is not on this device.
  Set<String> linkedElsewhere = const {};

  List<Account> get cashBooks => ledger.cashBooksFor(accountId);

  Account? cashBook(String? id) => cashBooks.where((a) => a.id == id).firstOrNull;

  Future<void> readLinked() async {
    final links = await CashBookLinks(ledger.repo).of(accountId);
    final names = {for (final a in ledger.accounts) a.id: a.name};
    final lines = await ledger.repo.entryAccounts([...links.values]);
    linkedElsewhere = {
      for (final MapEntry(key: payment, value: entry) in links.entries)
        if (!lines.containsKey(entry)) payment,
    };
    linked = {
      for (final MapEntry(key: payment, value: entry) in links.entries)
        if (lines[entry] case (final book, final gone) when names[book] != null) payment: (names[book]!, gone, book),
    };
  }

  /// Taking the payment back takes its line away too.
  bool canTakeLinked(String payment) {
    final line = linked[payment];
    return line != null && !line.$2 && ledger.writableIds.contains(line.$3);
  }
}
