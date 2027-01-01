import 'dart:convert';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../core/utils/days.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/tailor_texts.dart';
import '../models/models.dart';
import '../models/tailor_start.dart';
import 'ledger_repository.dart';

/// Refused: something the measurements, the order or its money does not allow.
class TailorRefused implements Exception {
  final String message;
  const TailorRefused(this.message);

  @override
  String toString() => message;
}

/// A garment of an order as chosen on a form; [id] is set on one the order already has.
typedef TailorItemDraft = ({
  String? id,
  String garmentId,
  int quantity,
  double price,
  String? setId,
  List<String> style,
  String note,
  ClothFrom clothFrom,
  String clothAmount,
  String colour,
  String? photo,
});

typedef TailorMoney = ({DateTime at, PayMethod method, String note, String? cashBook});

typedef TailorRows = ({
  TailorSettings settings,
  List<TailorGarment> garments,
  List<TailorCustomer> customers,
  List<TailorSet> sets,
  List<TailorSet> usedSets,
  List<TailorOrder> orders,
  List<TailorItem> items,
  List<TailorPayment> payments,
});

/// Nothing here writes to `entries`, except the Cash In line a payment is asked to write.
class TailorRepository {
  final LedgerRepository ledger;

  TailorRepository(this.ledger);

  Database get db => ledger.db;

  static double cents(double v) => (v * 100).roundToDouble() / 100;

  static int _cents(num v) => (v * 100).round();

  static Map<String, Object?> get _gone {
    final now = isoNow();
    return {'deleted_at': now, 'updated_at': now};
  }

  static Future<List<Map<String, Object?>>> _rows(DatabaseExecutor ex, String table, String accountId, [String orderBy = 'created_at']) =>
      ex.query(table, where: 'deleted_at IS NULL AND account_id = ?', whereArgs: [accountId], orderBy: orderBy);

  static Future<void> _upsert(DatabaseExecutor txn, String table, Map<String, Object?> row) async {
    final changed = await txn.update(table, {...row}..remove('created_at'), where: 'id = ?', whereArgs: [row['id']]);
    if (changed == 0) await txn.insert(table, row);
  }

  static Future<void> _patch(DatabaseExecutor ex, String table, String id, Map<String, Object?> values) =>
      ex.update(table, {...values, 'updated_at': isoNow()}, where: 'id = ?', whereArgs: [id]);

  Future<TailorRows> read(String accountId) => db.transaction((txn) async {
    final own = await txn.query('tailor_settings', where: 'id = ? AND deleted_at IS NULL', whereArgs: [accountId]);
    // Deleted on another device while an order here was made to it: the order still needs the set, with its numbers.
    const used = 'SELECT * FROM tailor_sets WHERE account_id = ?1 AND deleted_at IS NOT NULL AND id IN '
        '(SELECT set_id FROM tailor_items WHERE account_id = ?1 AND deleted_at IS NULL)';
    final usedSets = await txn.rawQuery(used, [accountId]);
    final values = <String, Map<String, double>>{};
    for (final r in await txn.rawQuery(
      'SELECT set_id, field_id, value FROM tailor_values WHERE account_id = ?1 AND (deleted_at IS NULL OR set_id IN (SELECT id FROM ($used)))',
      [accountId],
    )) {
      (values[r['set_id'] as String] ??= {})[r['field_id'] as String] = (r['value'] as num).toDouble();
    }
    TailorSet set(Map<String, Object?> r) => TailorSet.fromRow(r, values[r['id']] ?? const {});
    return (
      settings: own.isEmpty ? TailorSettings(accountId: accountId) : TailorSettings.fromRow(own.first),
      garments: await _garments(txn, accountId),
      customers: [for (final r in await _rows(txn, 'tailor_customers', accountId)) TailorCustomer.fromRow(r)],
      sets: [for (final r in await _rows(txn, 'tailor_sets', accountId, 'day, created_at')) set(r)],
      usedSets: [for (final r in usedSets) set(r)],
      orders: [for (final r in await _rows(txn, 'tailor_orders', accountId)) TailorOrder.fromRow(r)],
      items: [for (final r in await _rows(txn, 'tailor_items', accountId, 'order_id, sort_order, created_at')) TailorItem.fromRow(r)],
      payments: [for (final r in await _rows(txn, 'tailor_payments', accountId, 'occurred_at, created_at')) TailorPayment.fromRow(r)],
    );
  });

  static Future<List<TailorGarment>> _garments(DatabaseExecutor ex, String accountId) async {
    final fields = <String, List<TailorField>>{};
    for (final r in await _rows(ex, 'tailor_fields', accountId, 'sort_order, created_at')) {
      (fields[r['garment_id'] as String] ??= []).add(TailorField.fromRow(r));
    }
    return [for (final r in await _rows(ex, 'tailor_garments', accountId, 'sort_order, created_at')) TailorGarment.fromRow(r, fields[r['id']] ?? const [])];
  }

  // Setting up

  Future<void> saveSettings(TailorSettings s) =>
      db.transaction((txn) => _upsert(txn, 'tailor_settings', {...s.toRow(DateTime.now()), 'deleted_at': null}));

  /// The shop with the whole starting list; what is not in [prices] is not made here and starts hidden.
  Future<void> start(TailorSettings s, Map<String, double> prices) => db.transaction((txn) async {
    if (prices.isEmpty) throw TailorRefused(tailorWords.refuseNoGarment);
    final now = DateTime.now();
    await _upsert(txn, 'tailor_settings', {...s.toRow(now), 'deleted_at': null});
    final had = {
      for (final table in const ['tailor_garments', 'tailor_fields'])
        for (final r in await txn.query(table, columns: ['id'], where: 'account_id = ?', whereArgs: [s.accountId])) r['id'],
    };
    final all = txn.batch();
    void keep(String table, Map<String, Object?> row) => had.contains(row['id'])
        ? all.update(table, {...row}..remove('created_at'), where: 'id = ?', whereArgs: [row['id']])
        : all.insert(table, row);
    for (final (i, g) in tailorStart.indexed) {
      final garment = TailorGarment(
        id: tailorPartId(s.accountId, 'garment:${g.code}'),
        accountId: s.accountId,
        code: g.code,
        name: g.name,
        price: cents(prices[g.code] ?? 0),
        styles: g.styles,
        sortOrder: i,
        hidden: !prices.containsKey(g.code),
        createdAt: now,
        updatedAt: now,
      );
      keep('tailor_garments', {...garment.toRow(), 'deleted_at': null});
      for (final (j, (code, name, picture)) in g.fields.indexed) {
        keep('tailor_fields', {
          ...TailorField(
            id: tailorPartId(s.accountId, 'field:${g.code}.$code'),
            accountId: s.accountId,
            garmentId: garment.id,
            code: '${g.code}.$code',
            name: name,
            picture: picture,
            sortOrder: j,
            createdAt: now,
            updatedAt: now,
          ).toRow(),
          'deleted_at': null,
        });
      }
    }
    await all.commit(noResult: true);
  });

  Future<String> saveGarment({
    required String accountId,
    String? id,
    required String name,
    required double price,
    required List<String> styles,
    bool hidden = false,
  }) => db.transaction((txn) async {
    if (name.trim().isEmpty) throw TailorRefused(tailorWords.refuseGarmentName);
    final now = DateTime.now();
    if (id != null) {
      await _patch(txn, 'tailor_garments', id, {
        'name': name.trim(),
        'price': cents(price),
        'styles': jsonEncode(styles),
        'hidden': hidden ? 1 : 0,
      });
      return id;
    }
    final g = TailorGarment(
      id: LedgerRepository.newId(),
      accountId: accountId,
      name: name,
      price: cents(price),
      styles: styles,
      sortOrder: await _last(txn, 'tailor_garments', 'account_id', accountId) + 1,
      createdAt: now,
      updatedAt: now,
    );
    await txn.insert('tailor_garments', g.toRow());
    return g.id;
  });

  Future<String> saveField({
    required String accountId,
    required String garmentId,
    String? id,
    required String name,
    String picture = '',
    bool hidden = false,
  }) => db.transaction((txn) async {
    if (name.trim().isEmpty) throw TailorRefused(tailorWords.refuseFieldName);
    if (id != null) {
      await _patch(txn, 'tailor_fields', id, {'name': name.trim(), 'picture': picture, 'hidden': hidden ? 1 : 0});
      return id;
    }
    final now = DateTime.now();
    final f = TailorField(
      id: LedgerRepository.newId(),
      accountId: accountId,
      garmentId: garmentId,
      name: name,
      picture: picture,
      sortOrder: await _last(txn, 'tailor_fields', 'garment_id', garmentId) + 1,
      createdAt: now,
      updatedAt: now,
    );
    await txn.insert('tailor_fields', f.toRow());
    return f.id;
  });

  static Future<int> _last(DatabaseExecutor txn, String table, String of, String id) async =>
      ((await txn.rawQuery('SELECT MAX(sort_order) AS n FROM $table WHERE $of = ? AND deleted_at IS NULL', [id])).first['n'] as num? ?? -1).toInt();

  Future<void> orderGarments(List<String> ids) => _order('tailor_garments', ids);

  Future<void> orderFields(List<String> ids) => _order('tailor_fields', ids);

  Future<void> _order(String table, List<String> ids) => db.transaction((txn) async {
    for (final (i, id) in ids.indexed) {
      await txn.update(table, {'sort_order': i, 'updated_at': isoNow()}, where: 'id = ? AND sort_order != ?', whereArgs: [id, i]);
    }
  });

  // Customers

  static Future<int> _nextNumber(DatabaseExecutor txn, String table, String accountId) async =>
      ((await txn.rawQuery('SELECT MAX(number) AS n FROM $table WHERE account_id = ? AND deleted_at IS NULL', [accountId])).first['n'] as num? ?? 0)
          .toInt() +
      1;

  /// A new customer, or [personId] changed. With no [number] a new one takes the next free one.
  Future<String> saveCustomer({
    required String accountId,
    String? personId,
    required String name,
    String phone = '',
    String email = '',
    TailorFigure figure = TailorFigure.man,
    String card = '',
    String note = '',
    int? number,
  }) => db.transaction((txn) async {
    if (name.trim().isEmpty) throw TailorRefused(tailorWords.refuseCustomerName);
    if (number != null && number < 1) throw TailorRefused(tailorWords.refuseNumberLow);
    final now = DateTime.now();
    final old = personId == null
        ? null
        : (await txn.query('tailor_customers', where: 'id = ? AND deleted_at IS NULL', whereArgs: [personId])).map(TailorCustomer.fromRow).firstOrNull;
    // Leaving a number as it was is always allowed, also one another device gave to someone else.
    if (number != null && number != old?.number) {
      final taken = await txn.rawQuery(
        'SELECT p.name FROM tailor_customers c LEFT JOIN people p ON p.id = c.person_id '
        'WHERE c.account_id = ? AND c.number = ? AND c.deleted_at IS NULL AND c.id != ? LIMIT 1',
        [accountId, number, personId ?? ''],
      );
      if (taken.isNotEmpty) {
        final name = taken.first['name'] as String?;
        throw TailorRefused(name == null ? tailorWords.refuseNumberTaken('$number') : tailorWords.refuseNumberOf('$number', name));
      }
    }
    final person = Person(
      id: personId ?? LedgerRepository.newId(),
      accountId: accountId,
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim().toLowerCase(),
      createdAt: now,
      updatedAt: now,
    );
    await _upsert(txn, 'people', {...person.toRow(), 'deleted_at': null});
    final customer = TailorCustomer(
      personId: person.id,
      accountId: accountId,
      number: number ?? old?.number ?? await _nextNumber(txn, 'tailor_customers', accountId),
      figure: figure,
      card: card,
      note: note,
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
    );
    await _upsert(txn, 'tailor_customers', {...customer.toRow(), 'deleted_at': null});
    return person.id;
  });

  /// For a number given twice on two devices: this customer takes the next free one.
  Future<int> renumberCustomer(String accountId, String personId) => db.transaction((txn) async {
    final n = await _nextNumber(txn, 'tailor_customers', accountId);
    await _patch(txn, 'tailor_customers', personId, {'number': n});
    return n;
  });

  /// With an order, or measurements an order was made to, the customer stays.
  Future<void> deleteCustomer(String accountId, String personId) => db.transaction((txn) async {
    final orders = await txn.query('tailor_orders', columns: ['id'], where: 'person_id = ? AND deleted_at IS NULL', whereArgs: [personId], limit: 1);
    if (orders.isNotEmpty) throw TailorRefused(tailorWords.refuseCustomerOrders);
    final used = await txn.rawQuery(
      'SELECT i.id FROM tailor_items i JOIN tailor_sets s ON s.id = i.set_id WHERE s.person_id = ? AND i.deleted_at IS NULL LIMIT 1',
      [personId],
    );
    if (used.isNotEmpty) throw TailorRefused(tailorWords.refuseCustomerSets);
    await txn.update(
      'tailor_values',
      _gone,
      where: 'deleted_at IS NULL AND set_id IN (SELECT id FROM tailor_sets WHERE person_id = ?)',
      whereArgs: [personId],
    );
    await txn.update('tailor_sets', _gone, where: 'person_id = ? AND deleted_at IS NULL', whereArgs: [personId]);
    await txn.update('tailor_customers', _gone, where: 'id = ?', whereArgs: [personId]);
    await txn.update('people', _gone, where: 'id = ? AND account_id = ?', whereArgs: [personId, accountId]);
  });

  // Measurements

  /// Always a new set: the one before it is never written over.
  Future<TailorSet> saveSet({
    required String accountId,
    required String personId,
    required String garmentId,
    required DateTime day,
    required TailorUnit unit,
    required MeasuredFrom from,
    required Map<String, double> values,
    List<String> style = const [],
    String note = '',
  }) => db.transaction((txn) async {
    final kept = {for (final MapEntry(:key, :value) in values.entries) if (value > 0) key: (value * 1000).roundToDouble() / 1000};
    if (kept.isEmpty) throw TailorRefused(tailorWords.refuseSetEmpty);
    final now = DateTime.now();
    final set = TailorSet(
      id: LedgerRepository.newId(),
      accountId: accountId,
      personId: personId,
      garmentId: garmentId,
      day: dayOf(day),
      unit: unit,
      from: from,
      style: style,
      note: note.trim(),
      createdBy: ledger.actor.id,
      createdAt: now,
      updatedAt: now,
      values: kept,
    );
    await txn.insert('tailor_sets', set.toRow());
    for (final MapEntry(key: field, :value) in kept.entries) {
      await txn.insert('tailor_values', {
        'id': tailorPartId(set.id, 'value:$field'),
        'account_id': accountId,
        'set_id': set.id,
        'field_id': field,
        'value': value,
        'created_at': toIso(now),
        'updated_at': toIso(now),
      });
    }
    return set;
  });

  Future<void> deleteSet(String setId) => db.transaction((txn) async {
    final used = await txn.query('tailor_items', columns: ['id'], where: 'set_id = ? AND deleted_at IS NULL', whereArgs: [setId], limit: 1);
    if (used.isNotEmpty) throw TailorRefused(tailorWords.refuseSetUsed);
    await txn.update('tailor_values', _gone, where: 'set_id = ? AND deleted_at IS NULL', whereArgs: [setId]);
    await txn.update('tailor_sets', _gone, where: 'id = ?', whereArgs: [setId]);
  });

  // Orders

  static Future<TailorOrder> _order1(DatabaseExecutor txn, String id) async {
    final rows = await txn.query('tailor_orders', where: 'id = ? AND deleted_at IS NULL', whereArgs: [id]);
    if (rows.isEmpty) throw TailorRefused(tailorWords.orderGone);
    return TailorOrder.fromRow(rows.first);
  }

  static Future<int> _paid(DatabaseExecutor txn, String orderId) async {
    final rows = await txn.query('tailor_payments', columns: ['amount'], where: 'order_id = ? AND deleted_at IS NULL', whereArgs: [orderId]);
    return rows.fold<int>(0, (s, r) => s + _cents(r['amount'] as num));
  }

  static Future<int> _owed(DatabaseExecutor txn, TailorOrder o) async {
    final rows = await txn.query('tailor_items', columns: ['price', 'quantity'], where: 'order_id = ? AND deleted_at IS NULL', whereArgs: [o.id]);
    final total = rows.fold<int>(0, (s, r) => s + _cents(r['price'] as num) * (r['quantity'] as num).toInt());
    return total - _cents(o.discount) - await _paid(txn, o.id);
  }

  /// A new order, or [id] changed; an advance is received in the same step.
  Future<TailorOrder> saveOrder({
    required String accountId,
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
  }) => db.transaction((txn) async {
    if (items.isEmpty) throw TailorRefused(tailorWords.refuseOrderEmpty);
    if (dayOf(deliveryOn).isBefore(dayOf(takenOn))) throw TailorRefused(tailorWords.refuseDeliveryEarly);
    final old = id == null ? null : await _order1(txn, id);
    if (old != null && old.cancelled) throw TailorRefused(tailorWords.refuseOrderCancelled);
    final off = cents(discount < 0 ? 0 : discount);
    final total = items.fold<int>(0, (s, i) => s + _cents(i.price < 0 ? 0 : i.price) * i.quantity) - _cents(off);
    if (total < 0) throw TailorRefused(tailorWords.refuseDiscount);
    if (old != null && total < await _paid(txn, old.id)) {
      throw TailorRefused(tailorWords.refusePaidMore);
    }
    if (_cents(advance) > total) throw TailorRefused(tailorWords.refuseAdvance);
    final now = DateTime.now();
    final order = TailorOrder(
      id: old?.id ?? LedgerRepository.newId(),
      accountId: accountId,
      personId: personId,
      number: old?.number ?? await _nextNumber(txn, 'tailor_orders', accountId),
      takenOn: dayOf(takenOn),
      trialOn: trialOn == null ? null : dayOf(trialOn),
      deliveryOn: dayOf(deliveryOn),
      urgent: urgent,
      discount: off,
      note: note,
      createdBy: old?.createdBy ?? ledger.actor.id,
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
    );
    await _upsert(txn, 'tailor_orders', order.toRow());

    final had = {
      for (final r in await txn.query('tailor_items', where: 'order_id = ? AND deleted_at IS NULL', whereArgs: [order.id])) r['id'] as String: TailorItem.fromRow(r),
    };
    final names = {for (final r in await txn.query('tailor_garments', columns: ['id', 'name'], where: 'account_id = ?', whereArgs: [accountId])) r['id']: r['name'] as String};
    for (final (i, d) in items.indexed) {
      final was = had.remove(d.id);
      await _upsert(
        txn,
        'tailor_items',
        TailorItem(
          id: was?.id ?? LedgerRepository.newId(),
          accountId: accountId,
          orderId: order.id,
          garmentId: d.garmentId,
          name: was != null && was.garmentId == d.garmentId ? was.name : names[d.garmentId] ?? tailorWords.garment,
          quantity: d.quantity < 1 ? 1 : d.quantity,
          price: cents(d.price < 0 ? 0 : d.price),
          setId: d.setId,
          style: d.style,
          note: d.note,
          clothFrom: d.clothFrom,
          clothAmount: d.clothAmount,
          colour: d.colour,
          photo: d.photo,
          stage: was?.stage ?? TailorStage.taken,
          deliveredAt: was?.deliveredAt,
          sortOrder: i,
          createdAt: was?.createdAt ?? now,
          updatedAt: now,
        ).toRow(),
      );
    }
    for (final gone in had.values) {
      if (gone.stage == TailorStage.delivered) throw TailorRefused(tailorWords.refuseDelivered(gone.name));
      await txn.update('tailor_items', _gone, where: 'id = ?', whereArgs: [gone.id]);
    }
    if (_cents(advance) > 0) await _receive(txn, accountId, [(order, advance)], money!);
    return order;
  });

  /// For a number given twice on two devices: this order takes the next free one.
  Future<int> renumberOrder(String accountId, String orderId) => db.transaction((txn) async {
    final n = await _nextNumber(txn, 'tailor_orders', accountId);
    await _patch(txn, 'tailor_orders', orderId, {'number': n});
    return n;
  });

  Future<void> cancelOrder(String orderId) => db.transaction((txn) async {
    final o = await _order1(txn, orderId);
    if (o.cancelled) return;
    if (await _paid(txn, o.id) > 0) throw TailorRefused(tailorWords.refuseCancelPaid);
    final delivered = await txn.query('tailor_items', columns: ['id'], where: "order_id = ? AND deleted_at IS NULL AND state = 'delivered'", whereArgs: [o.id], limit: 1);
    if (delivered.isNotEmpty) throw TailorRefused(tailorWords.refuseCancelDelivered);
    await _patch(txn, 'tailor_orders', o.id, {'cancelled_at': isoNow()});
  });

  Future<void> setStage(List<String> itemIds, TailorStage stage) => db.transaction((txn) => _setStage(txn, itemIds, stage, DateTime.now()));

  static Future<void> _setStage(DatabaseExecutor txn, List<String> itemIds, TailorStage stage, DateTime at) async {
    for (final id in itemIds) {
      final live = await txn.rawQuery(
        'SELECT o.cancelled_at FROM tailor_items i JOIN tailor_orders o ON o.id = i.order_id WHERE i.id = ? AND i.deleted_at IS NULL AND o.deleted_at IS NULL',
        [id],
      );
      if (live.isEmpty || live.first['cancelled_at'] != null) throw TailorRefused(tailorWords.refuseNotMade);
      await _patch(txn, 'tailor_items', id, {'state': stage.name, 'delivered_at': stage == TailorStage.delivered ? toIso(at) : null});
    }
  }

  /// The clothes and, if [amount] is more than nothing, the money in one step. Returns the receipt id of the money.
  Future<String?> deliver(String accountId, String orderId, List<String> itemIds, {double amount = 0, required TailorMoney money}) =>
      db.transaction((txn) async {
        if (itemIds.isEmpty) throw TailorRefused(tailorWords.refuseNothingChosen);
        final o = await _order1(txn, orderId);
        await _setStage(txn, itemIds, TailorStage.delivered, money.at);
        return _cents(amount) > 0 ? await _receive(txn, accountId, [(o, amount)], money) : null;
      });

  // Money

  /// One payment that may pay several orders: one row each, one receipt id, and one Cash In line for all of it.
  Future<String> receive(String accountId, List<(TailorOrder, double)> parts, TailorMoney money) =>
      db.transaction((txn) => _receive(txn, accountId, parts, money));

  Future<String> _receive(Transaction txn, String accountId, List<(TailorOrder, double)> parts, TailorMoney m) async {
    final paying = [for (final (o, a) in parts) if (_cents(a) > 0) (await _order1(txn, o.id), cents(a))];
    if (paying.isEmpty) throw TailorRefused(tailorWords.refuseNoAmount);
    for (final (o, amount) in paying) {
      if (o.cancelled) throw TailorRefused(tailorWords.refuseCancelled('${o.number}'));
      if (_cents(amount) > await _owed(txn, o)) throw TailorRefused(tailorWords.refuseOverOrder('${o.number}'));
    }
    final now = DateTime.now();
    final receiptId = LedgerRepository.newId();
    final names = await txn.query('people', columns: ['name'], where: 'id = ?', whereArgs: [paying.first.$1.personId]);
    final name = names.firstOrNull?['name'] as String? ?? tailorWords.customer;
    final numbers = [for (final (o, _) in paying) o.number].join(texts.comma);
    final entry = m.cashBook == null
        ? null
        : await ledger.addEntry(
            accountId: m.cashBook!,
            type: EntryType.cashIn,
            amount: paying.fold(0, (s, p) => s + _cents(p.$2)) / 100,
            note: m.note.trim().isEmpty
                ? tailorWords.noteOrders(paying.length, numbers, name)
                : tailorWords.noteOrdersWith(paying.length, numbers, name, m.note.trim()),
            occurredAt: m.at,
            txn: txn,
          );
    for (final (o, amount) in paying) {
      await txn.insert(
        'tailor_payments',
        TailorPayment(
          id: LedgerRepository.newId(),
          accountId: accountId,
          orderId: o.id,
          receiptId: receiptId,
          amount: amount,
          occurredAt: m.at,
          method: m.method,
          note: m.note,
          entryId: entry?.id,
          createdBy: ledger.actor.id,
          createdAt: now,
          updatedAt: now,
        ).toRow(),
      );
    }
    return receiptId;
  }

  /// Takes back every row of the payment, and its Cash In line when it is in a cash book this person can change.
  Future<void> deleteReceipt(String accountId, String receiptId, {required Set<String> cashBooks}) => db.transaction((txn) async {
    const which = 'receipt_id = ? AND account_id = ? AND deleted_at IS NULL';
    final rows = await txn.query('tailor_payments', where: which, whereArgs: [receiptId, accountId]);
    await txn.update('tailor_payments', _gone, where: which, whereArgs: [receiptId, accountId]);
    final entryId = rows.map((r) => r['entry_id'] as String?).whereType<String>().firstOrNull;
    if (entryId == null) return;
    final line = await txn.query('entries', where: 'id = ? AND deleted_at IS NULL', whereArgs: [entryId]);
    if (line.isEmpty || !cashBooks.contains(line.first['account_id'])) return;
    await ledger.deleteEntry(Entry.fromRow(line.first), txn: txn);
  });

  Future<String?> lastCashBook(String accountId) async {
    final last = await db.rawQuery(
      '''SELECT e.account_id FROM tailor_payments p LEFT JOIN entries e ON e.id = p.entry_id
         WHERE p.account_id = ? AND p.deleted_at IS NULL ORDER BY p.created_at DESC LIMIT 1''',
      [accountId],
    );
    return last.isEmpty ? null : last.first['account_id'] as String?;
  }

  Future<List<String>> notes(String accountId) async => [
    for (final r in await db.rawQuery(
      '''SELECT note, COUNT(*) AS n FROM tailor_payments
         WHERE account_id = ? AND deleted_at IS NULL AND note != ''
         GROUP BY note ORDER BY n DESC, MAX(occurred_at) DESC LIMIT 500''',
      [accountId],
    ))
      r['note'] as String,
  ];
}
