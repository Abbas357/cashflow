import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/models.dart';
import '../data/repositories/instalment_repository.dart';
import 'instalments.dart';
import 'ledger_controller.dart';

export '../data/repositories/instalment_repository.dart' show InstalmentRefused, PartyDraft, PlanDraft, PlanMoney;
export 'instalments.dart';

class InstalmentController extends ChangeNotifier {
  final LedgerController ledger;
  final InstalmentRepository repo;
  final String accountId;

  InstalmentController(this.ledger) : repo = InstalmentRepository(ledger.repo), accountId = ledger.current!.id {
    ledger.addListener(_onLedger);
  }

  bool loading = true;
  bool _writing = false;
  bool _gone = false;
  int _seen = -1;

  InstalmentBook book = InstalmentBook.empty;

  List<Account> cashBooks = const [];

  /// Each cash book line a payment wrote: the cash book's name, whether it was deleted there, and its id.
  Map<String, (String, bool, String)> lines = const {};

  bool get canEdit => ledger.current?.id == accountId && (ledger.current?.canEdit ?? false);

  String get name => ledger.accounts.where((a) => a.id == accountId).firstOrNull?.name ?? 'Instalment Plans';

  /// The name at the top of the papers: the one set here, else the account's.
  String get shop => book.settings.name.trim().isEmpty ? name : book.settings.name.trim();

  @override
  void dispose() {
    _gone = true;
    ledger.removeListener(_onLedger);
    super.dispose();
  }

  void _onLedger() {
    if (_writing || loading || ledger.revision == _seen || ledger.current?.id != accountId) return;
    unawaited(_reload());
  }

  Future<void> load() async {
    await _reload();
    if (_gone) return;
    loading = false;
    notifyListeners();
  }

  Future<void> _reload() async {
    _seen = ledger.revision;
    final rows = await repo.read(accountId);
    final written = await ledger.repo.entryAccounts([for (final p in rows.payments) ?p.entryId]);
    if (_gone) return;
    book = InstalmentBook.of(rows);
    cashBooks = [
      for (final a in ledger.accounts)
        if (a.isCashBook && a.canEdit) a,
    ];
    final names = {for (final a in ledger.accounts) a.id: a.name};
    lines = {
      for (final MapEntry(key: id, value: (account, gone)) in written.entries)
        if (names[account] != null) id: (names[account]!, gone, account),
    };
    notifyListeners();
  }

  /// After any write: the ledger tells sync and reminders, then this reloads.
  Future<T> _write<T>(Future<T> Function() work) async {
    _writing = true;
    try {
      final result = await ledger.write(accountId, work);
      await ledger.changed();
      await _reload();
      return result;
    } finally {
      _writing = false;
    }
  }

  Set<String> get _cashIds => {for (final a in cashBooks) a.id};

  Future<void> saveSettings(InstalmentSettings s) => _write(() => repo.saveSettings(s));

  Future<String> savePlan(PlanDraft draft, {String? id, required PlanMoney money}) =>
      _write(() => repo.savePlan(accountId, draft, id: id, money: money, cashBooks: _cashIds));

  /// Each returns the receipt id.
  Future<String> pay(String planId, double amount, PlanMoney money) => _write(() => repo.pay(planId, amount, money));

  Future<String> finish(String planId, double discount, PlanMoney money) => _write(() => repo.finish(planId, discount, money));

  Future<String> charge(String planId, double amount, PlanMoney money) => _write(() => repo.charge(planId, amount, money));

  Future<void> move(String planId, List<DayAmount> open, {PlanEvery? every, required String what, String note = ''}) =>
      _write(() => repo.move(planId, open, every: every, what: what, note: note));

  Future<void> stop(String planId, {required DateTime day, double givenBack = 0, required PlanMoney money}) =>
      _write(() => repo.stop(planId, day: day, givenBack: givenBack, money: money));

  Future<void> resume(String planId) => _write(() => repo.resume(planId, cashBooks: _cashIds));

  Future<void> takeBack(String planId, String receiptId) => _write(() => repo.takeBack(planId, receiptId, cashBooks: _cashIds));

  Future<void> deletePlan(String planId) => _write(() => repo.deletePlan(planId, cashBooks: _cashIds));

  bool canTakeLine(String? entryId) {
    final line = entryId == null ? null : lines[entryId];
    return line != null && !line.$2 && cashBooks.any((a) => a.id == line.$3);
  }

  Future<Account?> lastCashBook() async {
    final id = await repo.lastCashBook(accountId);
    return cashBooks.where((a) => a.id == id).firstOrNull;
  }

  Future<List<String>> notes() => repo.notes(accountId);
}
