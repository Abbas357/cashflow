import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show Transaction;

import '../core/utils/calculator.dart';
import '../core/utils/currencies.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/ledger_repository.dart';
import '../l10n/shared_texts.dart';
import 'debts.dart';
import 'period.dart';
import 'settings_controller.dart';

enum SortField { date, notes }

class Totals {
  final double cashIn;
  final double cashOut;
  final int count;

  const Totals(this.cashIn, this.cashOut, this.count);

  double get balance => cashIn - cashOut;

  static Totals of(Iterable<Entry> entries) {
    var i = 0.0, o = 0.0, n = 0;
    for (final e in entries) {
      if (e.isIn) {
        i += e.amount;
      } else {
        o += e.amount;
      }
      n++;
    }
    return Totals(i, o, n);
  }
}

class LedgerController extends ChangeNotifier {
  final LedgerRepository repo;
  final SettingsController settings;

  LedgerController(this.repo, this.settings) {
    settings.addListener(_onSettings);
  }

  bool loading = true;
  List<Account> accounts = [];

  Account? _current;
  Account? get current => _current;

  /// Amounts are written in the open book's currency from the moment it is open.
  set current(Account? a) {
    _current = a;
    Fmt.book = a?.currency?.symbol;
  }

  List<Entry> _entries = [];

  Map<String, double> _running = {};

  late final _filing = CategoryRepository(repo);

  /// Those of the open cash book.
  List<CashCategory> categories = const [];

  /// The category of each entry of the open cash book that has one, the one saved last at the end.
  Map<String, CashCategory> filed = const {};

  /// What the person means to spend in a month in the open cash book; 0 is no limit.
  double monthlyLimit = 0;

  List<Person> _people = const [];
  DebtBook _debts = DebtBook.empty;

  List<Person> get people => _people;
  DebtBook get debts => _debts;

  /// Bumped on every write so pages that load their own data know to reload.
  int revision = 0;

  /// Only what was written here, not what a sync brought.
  int writes = 0;

  PeriodKind _kind = PeriodKind.all;
  DateTime _anchor = DateTime.now();
  DateTimeRange? _range;
  String search = '';
  SortField sortField = SortField.date;
  bool ascending = false;

  EntryType? _onlyType;
  double? _minAmount;
  double? _maxAmount;

  /// The filter of the home screen: one direction, and amounts from one to another, both included. Null is no limit.
  /// Who may only view has no filter.
  EntryType? get onlyType => canEdit ? _onlyType : null;
  double? get minAmount => canEdit ? _minAmount : null;
  double? get maxAmount => canEdit ? _maxAmount : null;

  bool get filtered => onlyType != null || minAmount != null || maxAmount != null;

  String? get typeFilterLabel => onlyType == null ? null : (onlyType!.isIn ? texts.inOnlyLong : texts.outOnlyLong);

  String? get amountFilterLabel => switch ((minAmount, maxAmount)) {
    (null, null) => null,
    (final from?, null) => texts.amountOrMore(Fmt.money(from)),
    (null, final to?) => texts.amountOrLess(Fmt.money(to)),
    (final from?, final to?) => texts.amountBetween(Fmt.money(from), Fmt.money(to)),
  };

  /// Null once the account is no longer here.
  String? nameOf(String account) => accounts.where((a) => a.id == account).firstOrNull?.name;

  Map<String, BookCurrency> _deleted = const {};

  Future<void> _readAccounts() async {
    final (now, gone) = (await repo.accounts(), await repo.deletedCurrencies());
    accounts = now;
    _deleted = gone;
  }

  Account? _account(String? id) => accounts.where((a) => a.id == id).firstOrNull;

  /// The currency of an account that need not be the open one.
  BookCurrency currencyOf(String? account) => _deleted[account] ?? settings.currencyOf(_account(account));
  String symbolOf(String? account) => currencyOf(account).symbol;

  /// Whether amounts of the two may stand in one sum, or move from one to the other as they are.
  bool sameCurrency(Account a, Account b) => settings.currencyOf(a).code == settings.currencyOf(b).code;

  /// By the account, never the open one: a paper must not carry the details of another.
  PayDetails? payOf(String account) => _account(account)?.pay;

  /// What the open account's amounts are in.
  BookCurrency get openCurrency => settings.currencyOf(current);

  /// The accounts by the currency their amounts are in, that of the open one first.
  List<(BookCurrency, List<Account>)> byCurrency(Iterable<Account> some) {
    final out = <String, (BookCurrency, List<Account>)>{};
    for (final a in some) {
      final c = settings.currencyOf(a);
      (out[c.code] ??= (c, [])).$2.add(a);
    }
    final open = out.remove(openCurrency.code);
    return [?open, ...out.values];
  }

  /// The cash books this person may write to.
  List<Account> get writableCashBooks => [for (final a in accounts) if (a.canEdit && a.isCashBook) a];

  /// Where a line may be taken back, whatever the currency of its book is by now.
  Set<String> get writableIds => {for (final a in writableCashBooks) a.id};

  /// Those a payment of [account] may also be written in: a line has the payment's own amount, so only books in its currency.
  List<Account> cashBooksFor(String account, {bool shops = true}) => [
    for (final b in writableCashBooks)
      if (sharesCurrency(account, b) && (shops || b.type == AccountType.expense)) b,
  ];

  bool sharesCurrency(String account, Account book) {
    final of = _account(account);
    return of == null || sameCurrency(of, book);
  }

  Period get period => settings.period(_kind, anchor: _anchor, range: _range);

  /// A cash book this person may write to. Other types open their own screens, or a notice to update.
  bool get canEdit => (current?.canEdit ?? false) && (current?.isCashBook ?? false);

  /// The cash book for an entry that is started outside the app: the open one, or else the first this person may write to.
  Account? get bookToAdd => canEdit ? current : accounts.where((a) => a.canEdit && a.isCashBook).firstOrNull;

  bool get canEditDebts => current?.type == AccountType.debt && (current?.canEdit ?? false);

  void _onSettings() {
    repo.actor = Actor(settings.userId, settings.displayName);
    notifyListeners();
  }

  @override
  void dispose() {
    settings.removeListener(_onSettings);
    super.dispose();
  }

  Future<void> load() async {
    await _readAccounts();
    if (accounts.isEmpty) {
      final a = await repo.createAccount(texts.accountFirstName);
      if (!settings.onboarded) await settings.setGuideDue(a.id, true);
      await _readAccounts();
    }
    final last = settings.lastAccountId;
    current = accounts.firstWhere(
      (a) => a.id == last,
      orElse: () => accounts.first,
    );
    await _loadEntries();
    loading = false;
    notifyListeners();
  }

  Future<void> _loadEntries() async {
    final acc = current;
    if (acc != null) settings.saveLastType(acc.typeCode);
    if (acc?.type case final type?) settings.setTypeOpened(type.name);
    _entries = acc == null ? [] : await repo.entries(accountId: acc.id);
    var bal = 0.0;
    _running = {
      for (final e in _entries) e.id: bal += e.signed,
    };
    final book = acc != null && acc.isCashBook;
    categories = book ? await _filing.of(acc.id) : const [];
    filed = book ? await _filing.byEntry(accountId: acc.id) : const {};
    monthlyLimit = book ? await _filing.limit(acc.id) : 0;
    if (acc?.type == AccountType.debt) {
      _people = await repo.people(accountId: acc!.id);
      _debts = DebtBook.of(_people, await repo.debtEntries(accountId: acc.id));
    } else {
      _people = const [];
      _debts = DebtBook.empty;
    }
  }

  Future<void> _refresh() async {
    revision++;
    writes++;
    await _readAccounts();
    if (current != null) {
      current = accounts.where((a) => a.id == current!.id).firstOrNull ??
          (accounts.isEmpty ? null : accounts.first);
    }
    await _loadEntries();
    notifyListeners();
  }

  Future<void> reload() async {
    loading = true;
    notifyListeners();
    await load();
    revision++;
    notifyListeners();
  }

  Future<void> syncArrived() async {
    await _readAccounts();
    if (accounts.isEmpty) {
      await repo.createAccount(texts.accountFirstName);
      await _readAccounts();
    }
    current = accounts.where((a) => a.id == current?.id).firstOrNull ??
        accounts.where((a) => a.id == settings.lastAccountId).firstOrNull ??
        accounts.first;
    await _loadEntries();
    revision++;
    notifyListeners();
  }

  Future<void> selectAccount(Account a) async {
    current = a;
    await settings.setLastAccount(a.id);
    await _loadEntries();
    notifyListeners();
  }

  Future<Account> createAccount(
    String name, {
    String description = '',
    AccountType type = AccountType.expense,
  }) async {
    final first = !accounts.any((a) => a.type == type && a.canEdit);
    final a = await repo.createAccount(name, description: description, type: type);
    if (first && !settings.guideSeen.contains(type.name)) await settings.setGuideDue(a.id, true);
    await _refresh();
    return a;
  }

  Future<void> renameAccount(Account a, String name, {String? description}) async {
    await repo.updateAccount(a.copyWith(name: name, description: description));
    await _refresh();
  }

  /// Null is the currency of the device. No amount is converted.
  Future<void> setCurrency(Account a, Currency? c) async {
    await _mustOwn(a);
    await repo.setCurrency(a.id, c == null ? null : (code: c.code, symbol: c.symbol));
    await _refresh();
  }

  /// Only the owner: who could change an account number could turn the customers' payments to another account.
  Future<void> setPay(Account a, PayDetails pay) async {
    await _mustOwn(a);
    await repo.setPay(a.id, pay);
    await _refresh();
  }

  Future<void> _mustOwn(Account a) async {
    final saved = (await repo.accounts()).where((s) => s.id == a.id).firstOrNull;
    if (saved != null && saved.role.canManage) return;
    final why = ViewOnly(gone: saved == null);
    onRefused?.call(why);
    throw why;
  }

  Future<void> deleteAccount(Account a) async {
    await repo.deleteAccount(a.id);
    if (current?.id == a.id) current = null;
    await _readAccounts();
    if (accounts.isEmpty) {
      await repo.createAccount(texts.accountFirstName);
      await _readAccounts();
    }
    current ??= accounts.first;
    await settings.setLastAccount(current!.id);
    await _refresh();
  }

  Future<void> reorderAccounts(int oldIndex, int newIndex) async {
    // newIndex already accounts for the item being removed first.
    final list = [...accounts];
    list.insert(newIndex, list.removeAt(oldIndex));
    accounts = list;
    notifyListeners();
    for (var i = 0; i < list.length; i++) {
      if (list[i].sortOrder != i) {
        await repo.updateAccount(list[i].copyWith(sortOrder: i));
      }
    }
    await _refresh();
  }

  /// Shows why a write was refused, set by the app.
  void Function(ViewOnly why)? onRefused;

  /// Runs a write of any type but the cash book. Refused, it says so and throws, so whatever follows, such as closing the form, does not run.
  Future<T> write<T>(String account, Future<T> Function() work, {String? outcome}) async {
    try {
      await _mustEdit({account});
      return await work();
    } on ViewOnly catch (why) {
      onRefused?.call(why.but(outcome));
      rethrow;
    }
  }

  /// Asked of what is saved, as a sync may have changed the role since the form was opened.
  Future<void> _mustEdit(Set<String> accounts, {String? transferId, bool deleted = false}) async {
    final all = {...accounts, if (transferId != null) ...await repo.transferAccounts(transferId, deleted: deleted)};
    final saved = await repo.accounts();
    if (!saved.map((a) => a.id).toSet().containsAll(accounts)) throw const ViewOnly(gone: true);
    if (saved.any((a) => all.contains(a.id) && !a.canEdit)) throw const ViewOnly();
  }

  /// [account] is the one the form was opened in: when a sync takes that away, another one is open by the time of saving.
  /// [category] is saved with the entry or not at all.
  Future<Entry> addEntry({
    String? account,
    required EntryType type,
    required double amount,
    String note = '',
    required DateTime at,
    String? attachment,
    CashCategory? category,
  }) async {
    final into = account ?? current!.id;
    await _mustEdit({into});
    Future<Entry> add([Transaction? txn]) => repo.addEntry(
      accountId: into,
      type: type,
      amount: amount,
      note: note,
      occurredAt: at,
      attachment: attachment,
      txn: txn,
    );
    final e = category == null
        ? await add()
        : await repo.db.transaction((txn) async {
            final e = await add(txn);
            await _filing.file(txn, e, category.id);
            return e;
          });
    await _refresh();
    return e;
  }

  /// Null takes it off. The entry itself is not written: its history would gain a change with nothing in it.
  Future<void> setCategory(Entry e, CashCategory? category) async {
    await _mustEdit({e.accountId});
    await repo.db.transaction((txn) => _filing.file(txn, e, category?.id));
    await _refresh();
  }

  Future<CashCategory> addCategory(String account, {required String name, required String icon}) async {
    final c = await write(account, () => _filing.add(account, name: name, icon: icon));
    await _refresh();
    return c;
  }

  Future<void> changeCategory(CashCategory c, {required String name, required String icon}) async {
    await write(c.accountId, () => _filing.change(c, name: name, icon: icon));
    await _refresh();
  }

  Future<void> removeCategory(CashCategory c) async {
    await write(c.accountId, () => _filing.remove(c));
    await _refresh();
  }

  /// 0 takes it off.
  Future<void> setMonthlyLimit(String account, double monthly) async {
    await write(account, () => _filing.setLimit(account, monthly));
    await _refresh();
  }

  Future<void> updateEntry(Entry e) async {
    await _mustEdit({e.accountId}, transferId: e.transferId);
    final of = {
      if (e.transferId case final id?)
        for (final a in await repo.transferAccounts(id)) currencyOf(a).code,
    };
    await repo.updateEntry(e, sameCurrency: of.length < 2);
    await _refresh();
  }

  Future<void> deleteEntry(Entry e) async {
    await _mustEdit({e.accountId}, transferId: e.transferId);
    await repo.deleteEntry(e);
    await _refresh();
  }

  Future<void> restoreEntry(Entry e) async {
    await _mustEdit({e.accountId}, transferId: e.transferId, deleted: true);
    await repo.restoreEntry(e);
    await _refresh();
  }

  Future<void> transfer({
    required Account from,
    required Account to,
    required double amount,
    required DateTime at,
    String note = '',
  }) async {
    await _mustEdit({from.id, to.id});
    await repo.transfer(from: from, to: to, amount: amount, at: at, note: note);
    await _refresh();
  }

  Future<void> changed() => _refresh();

  Future<Person> addPerson({String? account, required String name, String phone = '', String email = ''}) async {
    final into = account ?? current!.id;
    final p = await write(into, () => repo.addPerson(accountId: into, name: name, phone: phone, email: email));
    await _refresh();
    return p;
  }

  Future<void> updatePerson(Person p) async {
    await write(p.accountId, () => repo.updatePerson(p));
    await _refresh();
  }

  Future<void> deletePerson(Person p) async {
    await write(p.accountId, () => repo.deletePerson(p));
    await _refresh();
  }

  /// A settle comes in while they owe me and goes out while I owe them.
  Future<DebtEntry> addDebt({
    required Person person,
    required DebtKind kind,
    required double amount,
    required DateTime at,
    DateTime? dueOn,
    String note = '',
  }) async {
    final owed = _debts.person(person.id)?.balance ?? 0;
    final e = await write(
      person.accountId,
      () => repo.addDebtEntry(
        person: person,
        kind: kind,
        type: switch (kind) {
          DebtKind.give => EntryType.cashOut,
          DebtKind.take => EntryType.cashIn,
          DebtKind.settle => owed < 0 ? EntryType.cashOut : EntryType.cashIn,
        },
        amount: amount,
        note: note,
        occurredAt: at,
        dueOn: dueOn,
      ),
    );
    await _refresh();
    return e;
  }

  Future<void> updateDebt(DebtEntry e) async {
    await write(e.accountId, () => repo.updateDebtEntry(e));
    await _refresh();
  }

  Future<void> deleteDebt(DebtEntry e) async {
    await write(e.accountId, () => repo.deleteDebtEntry(e));
    await _refresh();
  }

  void setPeriodKind(PeriodKind k) {
    _kind = k;
    if (k != PeriodKind.custom) {
      _range = null;
      _anchor = DateTime.now();
    }
    notifyListeners();
  }

  void setRange(DateTimeRange r) {
    _range = r;
    _kind = PeriodKind.custom;
    notifyListeners();
  }

  void stepPeriod(int by) {
    final p = period.step(by);
    _anchor = p.anchor;
    notifyListeners();
  }

  void jumpTo(DateTime d) {
    _anchor = d;
    notifyListeners();
  }

  void setSearch(String q) {
    search = q;
    notifyListeners();
  }

  void setSort(SortField f, {bool? ascending}) {
    sortField = f;
    if (ascending != null) this.ascending = ascending;
    notifyListeners();
  }

  void setAscending(bool asc) {
    ascending = asc;
    notifyListeners();
  }

  void setOnlyType(EntryType? type) {
    _onlyType = type;
    notifyListeners();
  }

  void setAmountRange(double? from, double? to) {
    _minAmount = from;
    _maxAmount = to;
    notifyListeners();
  }

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static const viewKeys = {'period', 'date', 'from', 'to', 'q', 'only', 'min', 'max', 'sort', 'order'};

  static double? _amount(String? text) {
    final v = double.tryParse(text ?? '');
    return v != null && v.isFinite && v > 0 ? v : null;
  }

  /// Defaults are left out, so a plain view keeps a short address.
  Map<String, String> get viewQuery {
    final r = _range;
    return {
      if (_kind != PeriodKind.all) 'period': _kind.name,
      if (_kind != PeriodKind.all && _kind != PeriodKind.custom) 'date': _ymd(_anchor),
      if (_kind == PeriodKind.custom && r != null) ...{
        'from': _ymd(r.start),
        'to': _ymd(r.end),
      },
      if (search.trim().isNotEmpty) 'q': search.trim(),
      'only': ?onlyType?.code,
      if (minAmount != null) 'min': amountText(minAmount!),
      if (maxAmount != null) 'max': amountText(maxAmount!),
      if (sortField == SortField.notes) 'sort': 'notes',
      // Dates default to newest first, notes to A to Z.
      if (ascending != (sortField == SortField.notes)) 'order': ascending ? 'asc' : 'desc',
    };
  }

  /// Anything unknown or malformed is ignored.
  Future<void> applyQuery(Map<String, String> q) async {
    final account = accounts.where((a) => a.id == q['account']).firstOrNull;
    if (account != null && account.id != current?.id) await selectAccount(account);

    final kind = PeriodKind.values.where((k) => k.name == q['period']).firstOrNull;
    final date = DateTime.tryParse(q['date'] ?? '');
    final from = DateTime.tryParse(q['from'] ?? '');
    final to = DateTime.tryParse(q['to'] ?? '');
    if (kind == PeriodKind.custom && from != null && to != null && !to.isBefore(from)) {
      _kind = PeriodKind.custom;
      _range = DateTimeRange(start: from, end: to);
    } else if (kind != null && kind != PeriodKind.custom) {
      _kind = kind;
      _range = null;
      _anchor = date ?? DateTime.now();
    }

    search = q['q'] ?? '';
    _onlyType = EntryType.values.where((t) => t.code == q['only']).firstOrNull;
    final (min, max) = (_amount(q['min']), _amount(q['max']));
    final wrong = min != null && max != null && max < min;
    _minAmount = wrong ? null : min;
    _maxAmount = wrong ? null : max;
    sortField = q['sort'] == 'notes' ? SortField.notes : SortField.date;
    ascending = switch (q['order']) {
      'asc' => true,
      'desc' => false,
      _ => sortField == SortField.notes,
    };
    notifyListeners();
  }

  List<Entry> get allEntries => _entries;

  List<Entry> get visible {
    final p = period;
    final q = search.trim().toLowerCase();
    final (only, min, max) = (onlyType, minAmount, maxAmount);
    final list = _entries.where((e) {
      if (!p.contains(e.occurredAt)) return false;
      if (only != null && e.type != only) return false;
      if (min != null && e.amount < min || max != null && e.amount > max) return false;
      if (q.isEmpty) return true;
      return e.note.toLowerCase().contains(q) ||
          e.amount.toString().contains(q);
    }).toList();
    if (sortField == SortField.notes) {
      list.sort((a, b) {
        final c = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        return c != 0 ? c : a.occurredAt.compareTo(b.occurredAt);
      });
      return ascending ? list : list.reversed.toList();
    }
    // _entries is already oldest first.
    return ascending ? list : list.reversed.toList();
  }

  Totals get visibleTotals => Totals.of(visible);
  Totals get accountTotals => Totals.of(_entries);

  double? runningBalance(String entryId) => _running[entryId];

  double get openingBalance {
    final b = period.bounds;
    if (b == null) return 0;
    return _entries
        .where((e) => e.occurredAt.isBefore(b.$1))
        .fold(0.0, (s, e) => s + e.signed);
  }
}
