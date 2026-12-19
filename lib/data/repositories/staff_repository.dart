import 'package:intl/intl.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/models.dart';
import 'ledger_repository.dart';

/// One salary payment to write: who, for which month, how much.
typedef StaffPay = ({StaffMember member, String name, DateTime month, double amount});

/// Every read and write of Staff and Salary. Employees are rows of
/// `people` in the same account. An advance or a salary payment can also
/// write an ordinary Cash Out line in a cash book of my choice, and taking
/// it back takes that line away again.
class StaffRepository {
  final LedgerRepository ledger;

  StaffRepository(this.ledger);

  Database get db => ledger.db;

  static const _liveAccount = 'account_id IN (SELECT id FROM accounts WHERE deleted_at IS NULL)';

  static Map<String, Object?> get _gone {
    final now = isoNow();
    return {'deleted_at': now, 'updated_at': now};
  }

  Future<List<Map<String, Object?>>> _rows(String table, String? accountId, String orderBy) => db.query(
    table,
    where: 'deleted_at IS NULL AND ${accountId == null ? _liveAccount : 'account_id = ?'}',
    whereArgs: accountId == null ? null : [accountId],
    orderBy: orderBy,
  );

  /// Pass [accountId] for one account; without it, every live account.
  Future<List<StaffSettings>> settings({String? accountId}) async => [
    for (final r in await _rows('staff_settings', accountId, 'created_at')) StaffSettings.fromRow(r),
  ];

  Future<List<StaffMember>> members({String? accountId}) async => [
    for (final r in await _rows('staff_members', accountId, 'joined_on, created_at')) StaffMember.fromRow(r),
  ];

  Future<List<StaffChange>> changes({String? accountId}) async => [
    for (final r in await _rows('staff_changes', accountId, 'from_month, created_at')) StaffChange.fromRow(r),
  ];

  Future<List<StaffAdjustment>> adjustments({String? accountId}) async => [
    for (final r in await _rows('staff_adjustments', accountId, 'month, occurred_at, created_at')) StaffAdjustment.fromRow(r),
  ];

  Future<List<StaffPayment>> payments({String? accountId}) async => [
    for (final r in await _rows('staff_payments', accountId, 'month, occurred_at, created_at')) StaffPayment.fromRow(r),
  ];

  /// Saves the pay day in the account's one settings row, whose id is the
  /// account's, so two devices write the same row.
  Future<void> setPayDay(String accountId, int payDay) => db.transaction((txn) async {
    final now = isoNow();
    final found = await txn.query('staff_settings', columns: ['id'], where: 'id = ?', whereArgs: [accountId]);
    if (found.isEmpty) {
      await txn.insert('staff_settings', {
        'id': accountId,
        'account_id': accountId,
        'pay_day': payDay,
        'created_at': now,
        'updated_at': now,
      });
    } else {
      await txn.update(
        'staff_settings',
        {'pay_day': payDay, 'updated_at': now, 'deleted_at': null},
        where: 'id = ?',
        whereArgs: [accountId],
      );
    }
  });

  /// A new employee, and a new person when [personId] is null, in one
  /// transaction.
  Future<StaffMember> addMember({
    required String accountId,
    String? personId,
    required String name,
    String phone = '',
    String role = '',
    bool daily = false,
    required double salary,
    required DateTime joinedOn,
    DateTime? payFrom,
    String note = '',
  }) => db.transaction((txn) async {
    final now = DateTime.now();
    var person = personId;
    if (person == null) {
      final p = Person(
        id: LedgerRepository.newId(),
        accountId: accountId,
        name: name.trim(),
        phone: phone.trim(),
        createdAt: now,
        updatedAt: now,
      );
      await txn.insert('people', p.toRow());
      person = p.id;
    }
    final member = StaffMember(
      id: LedgerRepository.newId(),
      accountId: accountId,
      personId: person,
      role: role.trim(),
      per: daily ? StaffMember.perDay : StaffMember.monthly,
      salary: salary,
      joinedOn: DateTime(joinedOn.year, joinedOn.month, joinedOn.day),
      payFrom: payFrom == null ? null : DateTime(payFrom.year, payFrom.month),
      note: note.trim(),
      createdAt: now,
      updatedAt: now,
    );
    await txn.insert('staff_members', member.toRow());
    return member;
  });

  Future<void> updateMember(StaffMember m) =>
      db.update('staff_members', {...m.toRow(), 'updated_at': isoNow()}, where: 'id = ?', whereArgs: [m.id]);

  /// Removes an employee entered by mistake, with their changes,
  /// adjustments and payments, and the person when no other employee row
  /// names them. Cash Out lines they wrote stay: that money was paid.
  Future<void> deleteMember(StaffMember m) => db.transaction((txn) async {
    await txn.update('staff_members', _gone, where: 'id = ?', whereArgs: [m.id]);
    for (final table in ['staff_changes', 'staff_adjustments', 'staff_payments']) {
      await txn.update(table, _gone, where: 'member_id = ? AND deleted_at IS NULL', whereArgs: [m.id]);
    }
    final others = await txn.query(
      'staff_members',
      columns: ['id'],
      where: 'person_id = ? AND deleted_at IS NULL',
      whereArgs: [m.personId],
      limit: 1,
    );
    if (others.isEmpty) await txn.update('people', _gone, where: 'id = ?', whereArgs: [m.personId]);
  });

  Future<void> leave(StaffMember m, DateTime leftOn) =>
      updateMember(m.copyWith(leftOn: DateTime(leftOn.year, leftOn.month, leftOn.day)));

  Future<void> stay(StaffMember m) => updateMember(m.copyWith(stay: true));

  /// The salary (or daily rate) is [salary] from [fromMonth] on; a change
  /// of theirs from that month is replaced.
  Future<StaffChange> changeSalary(StaffMember m, {required double salary, required DateTime fromMonth}) =>
      db.transaction((txn) async {
        final month = DateTime(fromMonth.year, fromMonth.month);
        await txn.update(
          'staff_changes',
          _gone,
          where: 'member_id = ? AND from_month = ? AND deleted_at IS NULL',
          whereArgs: [m.id, dayCode(month)],
        );
        final now = DateTime.now();
        final change = StaffChange(
          id: LedgerRepository.newId(),
          accountId: m.accountId,
          memberId: m.id,
          salary: salary,
          fromMonth: month,
          createdAt: now,
          updatedAt: now,
        );
        await txn.insert('staff_changes', change.toRow());
        return change;
      });

  Future<void> deleteChange(StaffChange c) => db.update('staff_changes', _gone, where: 'id = ?', whereArgs: [c.id]);

  /// Records an advance, deduction, bonus, days absent or days worked in
  /// [month]. With [cashBook] (an account id) an advance is also a Cash Out
  /// line there, in the same transaction; [name] is the employee's.
  Future<StaffAdjustment> addAdjustment(
    StaffMember m, {
    required String name,
    required StaffKind kind,
    required DateTime month,
    double amount = 0,
    double days = 0,
    double? perMonth,
    String reason = '',
    required DateTime at,
    String? cashBook,
  }) => db.transaction((txn) async {
    final entry = cashBook == null || kind != StaffKind.advance
        ? null
        : await ledger.addEntry(
            accountId: cashBook,
            type: EntryType.cashOut,
            amount: amount,
            note: 'Advance: ${name.trim()}${reason.trim().isEmpty ? '' : ', ${reason.trim()}'}',
            occurredAt: at,
            txn: txn,
          );
    final now = DateTime.now();
    final a = StaffAdjustment(
      id: LedgerRepository.newId(),
      accountId: m.accountId,
      memberId: m.id,
      kind: kind,
      kindCode: kind.name,
      month: DateTime(month.year, month.month),
      amount: amount,
      days: days,
      perMonth: perMonth,
      reason: reason.trim(),
      occurredAt: at,
      entryId: entry?.id,
      createdBy: ledger.actor.id,
      createdAt: now,
      updatedAt: now,
    );
    await txn.insert('staff_adjustments', a.toRow());
    return a;
  });

  /// Takes an adjustment back, and the Cash Out line of an advance when it
  /// is in one of [cashBooks], the ones this person can change.
  Future<void> deleteAdjustment(StaffAdjustment a, {required Set<String> cashBooks}) => db.transaction((txn) async {
    await txn.update('staff_adjustments', _gone, where: 'id = ?', whereArgs: [a.id]);
    await _takeLine(txn, a.entryId, cashBooks);
  });

  /// Pays each of [pays] in one transaction, each with its own Cash Out
  /// line in [cashBook] when one is given.
  Future<List<StaffPayment>> pay(List<StaffPay> pays, {required DateTime at, String note = '', String? cashBook}) =>
      db.transaction((txn) async {
        final now = DateTime.now();
        final out = <StaffPayment>[];
        for (final p in pays) {
          if (p.amount < 0.005) continue;
          final month = DateTime(p.month.year, p.month.month);
          final entry = cashBook == null
              ? null
              : await ledger.addEntry(
                  accountId: cashBook,
                  type: EntryType.cashOut,
                  amount: p.amount,
                  note: 'Salary: ${p.name.trim()}, ${DateFormat('MMMM yyyy').format(month)}'
                      '${note.trim().isEmpty ? '' : ', ${note.trim()}'}',
                  occurredAt: at,
                  txn: txn,
                );
          final payment = StaffPayment(
            id: LedgerRepository.newId(),
            accountId: p.member.accountId,
            memberId: p.member.id,
            month: month,
            amount: p.amount,
            occurredAt: at,
            note: note.trim(),
            entryId: entry?.id,
            createdBy: ledger.actor.id,
            createdAt: now,
            updatedAt: now,
          );
          await txn.insert('staff_payments', payment.toRow());
          out.add(payment);
        }
        return out;
      });

  /// Takes a payment back, and its Cash Out line when it is in one of
  /// [cashBooks].
  Future<void> deletePayment(StaffPayment p, {required Set<String> cashBooks}) => db.transaction((txn) async {
    await txn.update('staff_payments', _gone, where: 'id = ?', whereArgs: [p.id]);
    await _takeLine(txn, p.entryId, cashBooks);
  });

  /// A line in a cash book not on this device, or one this person can only
  /// view, stays.
  Future<void> _takeLine(Transaction txn, String? entryId, Set<String> cashBooks) async {
    if (entryId == null) return;
    final rows = await txn.query('entries', where: 'id = ? AND deleted_at IS NULL', whereArgs: [entryId]);
    if (rows.isEmpty || !cashBooks.contains(rows.first['account_id'])) return;
    await ledger.deleteEntry(Entry.fromRow(rows.first), txn: txn);
  }

  /// The cash book the last payment or advance of [accountId] was recorded
  /// in; none when it was not recorded in one.
  Future<String?> lastCashBook(String accountId) async {
    final last = await db.rawQuery(
      '''SELECT e.account_id FROM (
           SELECT entry_id, created_at FROM staff_payments WHERE account_id = ? AND deleted_at IS NULL
           UNION ALL
           SELECT entry_id, created_at FROM staff_adjustments
           WHERE account_id = ? AND kind = 'advance' AND deleted_at IS NULL
         ) x LEFT JOIN entries e ON e.id = x.entry_id
         ORDER BY x.created_at DESC LIMIT 1''',
      [accountId, accountId],
    );
    return last.isEmpty ? null : last.first['account_id'] as String?;
  }

  /// Reasons given before for [kind], most used first.
  Future<List<String>> reasonSuggestions(String accountId, StaffKind kind) async => [
    for (final r in await db.rawQuery(
      '''SELECT reason, COUNT(*) AS n FROM staff_adjustments
         WHERE account_id = ? AND kind = ? AND deleted_at IS NULL AND reason != ''
         GROUP BY reason ORDER BY n DESC, MAX(occurred_at) DESC LIMIT 2000''',
      [accountId, kind.name],
    ))
      r['reason'] as String,
  ];

  /// Roles given before, most used first.
  Future<List<String>> roleSuggestions(String accountId) async => [
    for (final r in await db.rawQuery(
      '''SELECT role, COUNT(*) AS n FROM staff_members
         WHERE account_id = ? AND deleted_at IS NULL AND role != ''
         GROUP BY role ORDER BY n DESC LIMIT 200''',
      [accountId],
    ))
      r['role'] as String,
  ];
}
