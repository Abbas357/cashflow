import 'package:flutter/foundation.dart';

import '../data/models/models.dart';
import '../data/repositories/cash_links.dart';
import 'ledger_controller.dart';

/// The cash book lines that the payments of an account wrote, for the types that keep them in `cash_book_links`.
mixin CashLines on ChangeNotifier {
  LedgerController get ledger;
  String get accountId;

  List<Account> get cashBooks => ledger.cashBooksFor(accountId);

  Map<String, String> _links = const {};

  /// Each line: the cash book's name, whether it was deleted there, and the book's id.
  Map<String, (String, bool, String)> lines = const {};

  /// [entries] are lines that the payments name themselves.
  Future<void> readLines([Iterable<String> entries = const []]) async {
    _links = await CashLinks(ledger.repo).of(accountId);
    final names = {for (final a in ledger.accounts) a.id: a.name};
    lines = {
      for (final MapEntry(key: id, value: (account, gone)) in (await ledger.repo.entryAccounts([...entries, ..._links.values])).entries)
        if (names[account] case final name?) id: (name, gone, account),
    };
  }

  /// The line of a payment, by the payment's id. For a fee that is the receipt's.
  String? lineIdOf(String paymentId) => _links[paymentId];

  (String, bool, String)? lineOf(String paymentId) => lines[lineIdOf(paymentId)];

  /// False for a line that was deleted, or is in a cash book this person can only view.
  bool canTakeLine(String? entryId) {
    final line = entryId == null ? null : lines[entryId];
    return line != null && !line.$2 && ledger.writableIds.contains(line.$3);
  }

  /// Whether any of these payments has a line that is still in its cash book.
  bool anyLine(Iterable<String> paymentIds) => paymentIds.any((id) => lineOf(id)?.$2 == false);

  Account? bookOf(String? id) => id == null ? null : cashBooks.where((a) => a.id == id).firstOrNull;
}
