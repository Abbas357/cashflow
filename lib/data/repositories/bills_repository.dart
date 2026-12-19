import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/models.dart';
import 'ledger_repository.dart';

/// Every read and write of Bills and Subscriptions. A payment can also
/// write an ordinary Cash Out line in a cash book of my choice, and undoing
/// the payment takes that line away again.
class BillsRepository {
  final LedgerRepository ledger;

  BillsRepository(this.ledger);

  Database get db => ledger.db;

  static const _liveAccount = 'account_id IN (SELECT id FROM accounts WHERE deleted_at IS NULL)';

  static Map<String, Object?> get _gone {
    final now = isoNow();
    return {'deleted_at': now, 'updated_at': now};
  }

  /// Bills not deleted, by name. Pass [accountId] for one account.
  Future<List<Bill>> bills({String? accountId}) async => [
    for (final r in await db.query(
      'bills',
      where: 'deleted_at IS NULL AND ${accountId == null ? _liveAccount : 'account_id = ?'}',
      whereArgs: accountId == null ? null : [accountId],
      orderBy: 'name COLLATE NOCASE, created_at',
    ))
      Bill.fromRow(r),
  ];

  /// Payments and skips not deleted, by the due day they settle. Pass
  /// [accountId] for one account.
  Future<List<BillPayment>> payments({String? accountId}) async => [
    for (final r in await db.query(
      'bill_payments',
      where: 'deleted_at IS NULL AND ${accountId == null ? _liveAccount : 'account_id = ?'}',
      whereArgs: accountId == null ? null : [accountId],
      orderBy: 'period, occurred_at, created_at',
    ))
      BillPayment.fromRow(r),
  ];

  Future<Bill> addBill(Bill bill) async {
    final now = DateTime.now();
    final saved = Bill(
      id: LedgerRepository.newId(),
      accountId: bill.accountId,
      name: bill.name.trim(),
      amount: bill.amount,
      varies: bill.varies,
      every: bill.every,
      everyN: bill.everyN,
      startsOn: bill.startsOn,
      dueDay: bill.dueDay,
      remindDays: bill.remindDays,
      category: bill.category,
      note: bill.note.trim(),
      createdAt: now,
      updatedAt: now,
    );
    await db.insert('bills', saved.toRow());
    return saved;
  }

  Future<void> updateBill(Bill bill) =>
      db.update('bills', {...bill.toRow(), 'updated_at': isoNow()}, where: 'id = ?', whereArgs: [bill.id]);

  /// Soft-deletes the bill and its history. Cash Out lines it wrote stay
  /// in their cash books: that money was spent.
  Future<void> deleteBill(Bill bill) async {
    await db.transaction((txn) async {
      await txn.update('bills', _gone, where: 'id = ?', whereArgs: [bill.id]);
      await txn.update('bill_payments', _gone, where: 'bill_id = ? AND deleted_at IS NULL', whereArgs: [bill.id]);
    });
  }

  /// Records [period] of [bill] as paid. With [cashBook] (an account id)
  /// the payment is also a Cash Out line there, in the same transaction.
  Future<BillPayment> pay({
    required Bill bill,
    required DateTime period,
    required double amount,
    required DateTime at,
    String note = '',
    String? cashBook,
  }) {
    return db.transaction((txn) async {
      final entry = cashBook == null
          ? null
          : await ledger.addEntry(
              accountId: cashBook,
              type: EntryType.cashOut,
              amount: amount,
              note: note.trim().isEmpty ? bill.name : '${bill.name}: ${note.trim()}',
              occurredAt: at,
              txn: txn,
            );
      final payment = _payment(bill, BillPaymentKind.paid, period, amount, at, note, entry?.id);
      await txn.insert('bill_payments', payment.toRow());
      return payment;
    });
  }

  /// Records [period] of [bill] as skipped: not paid, and not due any more.
  Future<BillPayment> skip({required Bill bill, required DateTime period, String note = ''}) async {
    final payment = _payment(bill, BillPaymentKind.skipped, period, 0, DateTime.now(), note, null);
    await db.insert('bill_payments', payment.toRow());
    return payment;
  }

  /// Saves [bill] running again, with [skipped] due days recorded as
  /// skipped, in one transaction.
  Future<void> restart(Bill bill, List<DateTime> skipped) async {
    await db.transaction((txn) async {
      await txn.update('bills', {...bill.toRow(), 'updated_at': isoNow()}, where: 'id = ?', whereArgs: [bill.id]);
      for (final d in skipped) {
        await txn.insert(
          'bill_payments',
          _payment(bill, BillPaymentKind.skipped, d, 0, DateTime.now(), 'Paused', null).toRow(),
        );
      }
    });
  }

  BillPayment _payment(
    Bill bill,
    BillPaymentKind kind,
    DateTime period,
    double amount,
    DateTime at,
    String note,
    String? entryId,
  ) {
    final now = DateTime.now();
    return BillPayment(
      id: LedgerRepository.newId(),
      accountId: bill.accountId,
      billId: bill.id,
      kind: kind,
      period: period,
      amount: amount,
      occurredAt: at,
      note: note.trim(),
      entryId: entryId,
      createdBy: ledger.actor.id,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Takes a payment or skip back, and the Cash Out line it wrote when
  /// that line is in one of [cashBooks], the ones this person can change.
  /// A line anywhere else stays.
  Future<void> undo(BillPayment payment, {required Set<String> cashBooks}) async {
    await db.transaction((txn) async {
      await txn.update('bill_payments', _gone, where: 'id = ?', whereArgs: [payment.id]);
      final id = payment.entryId;
      if (id == null) return;
      final rows = await txn.query('entries', where: 'id = ? AND deleted_at IS NULL', whereArgs: [id]);
      if (rows.isEmpty || !cashBooks.contains(rows.first['account_id'])) return;
      await ledger.deleteEntry(Entry.fromRow(rows.first), txn: txn);
    });
  }

  /// Where to record the next payment of [billId] as Cash Out: the cash
  /// book its last payment went to, or none when that one was not
  /// recorded. A bill never paid takes the last cash book of any bill in
  /// [accountId].
  Future<String?> lastCashBook({required String accountId, required String billId}) async {
    final last = await db.rawQuery(
      '''SELECT e.account_id FROM bill_payments p LEFT JOIN entries e ON e.id = p.entry_id
         WHERE p.bill_id = ? AND p.kind = 'paid' AND p.deleted_at IS NULL
         ORDER BY p.created_at DESC LIMIT 1''',
      [billId],
    );
    if (last.isNotEmpty) return last.first['account_id'] as String?;
    final any = await db.rawQuery(
      '''SELECT e.account_id FROM bill_payments p JOIN entries e ON e.id = p.entry_id
         WHERE p.account_id = ? AND p.deleted_at IS NULL
         ORDER BY p.created_at DESC LIMIT 1''',
      [accountId],
    );
    return any.isEmpty ? null : any.first['account_id'] as String?;
  }

  /// The account of each of [entryIds] on this device, and whether the
  /// line has since been deleted from its cash book.
  Future<Map<String, (String, bool)>> entryAccounts(Iterable<String> entryIds) async {
    final ids = entryIds.toSet().toList();
    final out = <String, (String, bool)>{};
    // In parts: SQLite takes a limited number of values in one query.
    for (var i = 0; i < ids.length; i += 500) {
      final part = ids.sublist(i, i + 500 > ids.length ? ids.length : i + 500);
      for (final r in await db.query(
        'entries',
        columns: ['id', 'account_id', 'deleted_at'],
        where: 'id IN (${List.filled(part.length, '?').join(', ')})',
        whereArgs: part,
      )) {
        out[r['id'] as String] = (r['account_id'] as String, r['deleted_at'] != null);
      }
    }
    return out;
  }

  /// Notes used before with payments in an account, most used first.
  Future<List<String>> noteSuggestions(String accountId) async => [
    for (final r in await db.rawQuery(
      '''SELECT note, COUNT(*) AS n FROM bill_payments
         WHERE account_id = ? AND deleted_at IS NULL AND note != ''
         GROUP BY note ORDER BY n DESC, MAX(occurred_at) DESC LIMIT 2000''',
      [accountId],
    ))
      r['note'] as String,
  ];
}
