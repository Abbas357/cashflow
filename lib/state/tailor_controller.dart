import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/models.dart';
import '../data/repositories/tailor_repository.dart';
import 'ledger_controller.dart';
import 'tailor.dart';

export '../data/repositories/tailor_repository.dart' show TailorItemDraft, TailorMoney, TailorRefused;
export 'tailor.dart';

class TailorController extends ChangeNotifier {
  final LedgerController ledger;
  final TailorRepository repo;
  final String accountId;

  TailorController(this.ledger) : repo = TailorRepository(ledger.repo), accountId = ledger.current!.id {
    ledger.addListener(_onLedger);
  }

  bool loading = true;
  bool _writing = false;
  bool _gone = false;
  int _seen = -1;

  TailorBook book = TailorBook.empty;

  List<Account> cashBooks = const [];

  /// Each Cash In line a payment wrote: the cash book's name, whether it was deleted there, and its id.
  Map<String, (String, bool, String)> lines = const {};

  bool get canEdit => ledger.current?.id == accountId && (ledger.current?.canEdit ?? false);

  String get name => ledger.accounts.where((a) => a.id == accountId).firstOrNull?.name ?? 'Tailor';

  /// The name at the top of a receipt: the shop set here, else the account's name.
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
    final next = TailorBook.of(rows, await ledger.repo.people(accountId: accountId));
    final written = await ledger.repo.entryAccounts([for (final p in rows.payments) ?p.entryId]);
    if (_gone) return;
    book = next;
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

  Future<void> saveSettings(TailorSettings s) => _write(() => repo.saveSettings(s));

  Future<void> start(TailorSettings s, Map<String, double> prices) => _write(() => repo.start(s, prices));

  Future<String> saveGarment({String? id, required String name, required double price, required List<String> styles, bool hidden = false}) =>
      _write(() => repo.saveGarment(accountId: accountId, id: id, name: name, price: price, styles: styles, hidden: hidden));

  Future<String> saveField({required String garmentId, String? id, required String name, String picture = '', bool hidden = false}) =>
      _write(() => repo.saveField(accountId: accountId, garmentId: garmentId, id: id, name: name, picture: picture, hidden: hidden));

  Future<void> orderGarments(List<String> ids) => _write(() => repo.orderGarments(ids));

  Future<void> orderFields(List<String> ids) => _write(() => repo.orderFields(ids));

  Future<String> saveCustomer({
    String? personId,
    required String name,
    String phone = '',
    String email = '',
    TailorFigure figure = TailorFigure.man,
    String card = '',
    String note = '',
    int? number,
  }) => _write(
    () => repo.saveCustomer(
      accountId: accountId,
      personId: personId,
      name: name,
      phone: phone,
      email: email,
      figure: figure,
      card: card,
      note: note,
      number: number,
    ),
  );

  Future<int> renumberCustomer(String personId) => _write(() => repo.renumberCustomer(accountId, personId));

  Future<void> deleteCustomer(String personId) => _write(() => repo.deleteCustomer(accountId, personId));

  Future<TailorSet> saveSet({
    required String personId,
    required String garmentId,
    required DateTime day,
    required TailorUnit unit,
    required MeasuredFrom from,
    required Map<String, double> values,
    List<String> style = const [],
    String note = '',
  }) => _write(
    () => repo.saveSet(accountId: accountId, personId: personId, garmentId: garmentId, day: day, unit: unit, from: from, values: values, style: style, note: note),
  );

  Future<void> deleteSet(String setId) => _write(() => repo.deleteSet(setId));

  Future<TailorOrder> saveOrder({
    String? id,
    required String personId,
    required DateTime takenOn,
    DateTime? trialOn,
    required DateTime deliveryOn,
    bool urgent = false,
    double discount = 0,
    String note = '',
    required List<TailorItemDraft> items,
    double advance = 0,
    TailorMoney? money,
  }) => _write(
    () => repo.saveOrder(
      accountId: accountId,
      id: id,
      personId: personId,
      takenOn: takenOn,
      trialOn: trialOn,
      deliveryOn: deliveryOn,
      urgent: urgent,
      discount: discount,
      note: note,
      items: items,
      advance: advance,
      money: money,
    ),
  );

  Future<int> renumberOrder(String orderId) => _write(() => repo.renumberOrder(accountId, orderId));

  Future<void> cancelOrder(String orderId) => _write(() => repo.cancelOrder(orderId));

  Future<void> setStage(List<String> itemIds, TailorStage stage) => _write(() => repo.setStage(itemIds, stage));

  /// Returns the receipt id when money came with it.
  Future<String?> deliver(String orderId, List<String> itemIds, {double amount = 0, required TailorMoney money}) =>
      _write(() => repo.deliver(accountId, orderId, itemIds, amount: amount, money: money));

  /// On [orderId], or from [personId] the oldest order first. Returns the receipt id.
  Future<String> receive({String? orderId, required String personId, required double amount, required TailorMoney money}) => _write(() {
    final order = orderId == null ? null : book.order(orderId);
    final parts = order != null ? [(order, amount)] : book.allocate(personId, amount);
    return repo.receive(accountId, [for (final (o, a) in parts) (o.order, a)], money);
  });

  Future<void> deleteReceipt(String receiptId) =>
      _write(() => repo.deleteReceipt(accountId, receiptId, cashBooks: {for (final a in cashBooks) a.id}));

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
