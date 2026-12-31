import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/days.dart';
import '../data/models/models.dart';
import '../data/repositories/todo_repository.dart';
import '../l10n/shared_texts.dart';
import 'ledger_controller.dart';
import 'todo.dart';

export '../data/repositories/todo_repository.dart' show TodoDraft, TodoRefused, TodoStepDraft;
export 'todo.dart';

class TodoController extends ChangeNotifier {
  final LedgerController ledger;
  final TodoRepository repo;
  final String accountId;

  TodoController(this.ledger) : repo = TodoRepository(ledger.repo), accountId = ledger.current!.id {
    ledger.addListener(_onLedger);
  }

  bool loading = true;
  bool _writing = false;
  bool _gone = false;
  int _seen = -1;

  TodoBook book = TodoBook.empty;

  /// The cash books a payment can be written in.
  List<Account> get cashBooks => ledger.cashBooksFor(accountId);

  List<(Account, double)> _balances = const [];

  /// Every cash book here in this account's currency with what is in it, for "Can I afford it", which only reads.
  List<(Account, double)> get balances => [for (final b in _balances) if (ledger.sharesCurrency(accountId, b.$1)) b];

  /// Each line a payment wrote: the cash book's name, whether it was deleted there, and its id.
  Map<String, (String, bool, String)> lines = const {};
  Map<String, String> _names = const {};

  bool get canEdit => ledger.current?.id == accountId && (ledger.current?.canEdit ?? false);

  Account? get account => ledger.accounts.where((a) => a.id == accountId).firstOrNull;

  bool get shared => account?.isShared ?? false;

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

  /// The cash book for "Can I afford it" is a preference that tells nobody, so its screen asks for this.
  void redraw() => notifyListeners();

  /// What was due today is late tomorrow: called when the page comes back after midnight.
  void refreshDay() {
    if (!loading && !_writing && book.today != dayOf(DateTime.now())) unawaited(_reload());
  }

  Future<void> _reload() async {
    _seen = ledger.revision;
    final rows = await repo.read(accountId);
    final next = TodoBook.of(rows, await ledger.repo.people(accountId: accountId));
    final written = await ledger.repo.entryAccounts([for (final p in rows.payments) ?p.entryId]);
    final totals = await ledger.repo.accountTotals();
    final members = await ledger.repo.members(accountId);
    if (_gone) return;
    book = next;
    final books = [for (final a in ledger.accounts) if (a.isCashBook) a];
    _balances = [
      for (final a in books) (a, switch (totals[a.id]) { (final cashIn, final out, _) => cashIn - out, null => 0 }),
    ];
    final names = {for (final a in ledger.accounts) a.id: a.name};
    lines = {
      for (final MapEntry(key: id, value: (account, gone)) in written.entries)
        if (names[account] != null) id: (names[account]!, gone, account),
    };
    _names = {for (final m in members) m.userId: m.label};
    notifyListeners();
  }

  bool isMe(String? userId) => userId == ledger.repo.actor.id;

  /// "You" for the person here, else the member's name.
  String nameOf(String? userId) {
    if (userId == null) return '';
    if (isMe(userId)) return texts.you;
    final name = _names[userId]?.trim() ?? '';
    return name.isEmpty ? texts.someone : name;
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

  /// [person] is one already here, else someone new when [name] is given.
  Future<String> save(String? id, TodoDraft draft, {Person? person, String name = '', String? phone}) => _write(() async {
    var who = person;
    if (who == null && name.trim().isNotEmpty) {
      who = await ledger.repo.addPerson(accountId: accountId, name: name, phone: phone ?? '');
    } else if (who != null && phone != null && phone.trim() != who.phone) {
      who = who.copyWith(phone: phone.trim());
      await ledger.repo.updatePerson(who);
    }
    return repo.save(accountId, id, (
      kind: draft.kind,
      title: draft.title,
      amount: draft.amount,
      personId: who?.id,
      dueOn: draft.dueOn,
      dueTime: draft.dueTime,
      important: draft.important,
      note: draft.note,
      repeats: draft.repeats,
      remind: draft.remind,
      remindBefore: draft.remindBefore,
      steps: draft.steps,
      removed: draft.removed,
    ));
  });

  Future<void> tick(String stepId, bool done) => _write(() => repo.tick(stepId, done));

  Future<DateTime?> finish(String id, {double amount = 0, DateTime? day, String? cashBook}) =>
      _write(() => repo.finish(id, amount: amount, day: day ?? DateTime.now(), cashBook: cashBook));

  Future<({bool finished, DateTime? next})> payPart(String id, {required double amount, required DateTime day, String? cashBook}) =>
      _write(() => repo.payPart(id, amount: amount, day: day, cashBook: cashBook));

  Future<void> takeBackPart(TodoPayment p) => _write(() => repo.takeBackPart(p, cashBooks: ledger.writableIds));

  Future<void> reopen(String id) => _write(() => repo.reopen(id, cashBooks: ledger.writableIds));

  Future<DateTime?> drop(String id, {bool goOn = false}) => _write(() => repo.drop(id, goOn: goOn));

  Future<void> move(String id, DateTime? day, int? time) => _write(() => repo.move(id, day, time));

  Future<void> delete(String id) => _write(() => repo.delete(id));

  bool canTakeLine(String? entryId) {
    final line = entryId == null ? null : lines[entryId];
    return line != null && !line.$2 && ledger.writableIds.contains(line.$3);
  }

  Future<Account?> lastCashBook() async {
    final id = await repo.lastCashBook(accountId);
    return cashBooks.where((a) => a.id == id).firstOrNull;
  }
}
