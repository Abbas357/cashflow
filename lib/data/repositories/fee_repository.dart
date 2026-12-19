import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/models.dart';
import 'ledger_repository.dart';

/// A new person, or one of the account already there.
typedef MemberPerson = ({String? personId, String name, String phone});

/// Every read and write of Fee Collection; nothing here writes to
/// `entries`. Members are rows of `people` in the same account.
class FeeRepository {
  final LedgerRepository ledger;

  FeeRepository(this.ledger);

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
  Future<List<FeeGroup>> groups({String? accountId}) async => [
    for (final r in await _rows('fee_groups', accountId, 'sort_order, name COLLATE NOCASE')) FeeGroup.fromRow(r),
  ];

  Future<List<FeeMember>> members({String? accountId}) async => [
    for (final r in await _rows('fee_members', accountId, 'joined_on, created_at')) FeeMember.fromRow(r),
  ];

  Future<List<FeeChange>> changes({String? accountId}) async => [
    for (final r in await _rows('fee_changes', accountId, 'from_month, created_at')) FeeChange.fromRow(r),
  ];

  Future<List<FeeCharge>> charges({String? accountId}) async => [
    for (final r in await _rows('fee_charges', accountId, 'due_on, created_at')) FeeCharge.fromRow(r),
  ];

  /// Oldest first: the order they pay off months in.
  Future<List<FeePayment>> payments({String? accountId}) async => [
    for (final r in await _rows('fee_payments', accountId, 'occurred_at, created_at, id')) FeePayment.fromRow(r),
  ];

  Future<FeeGroup> addGroup({required String accountId, required String name, required double fee, required int dueDay}) =>
      db.transaction((txn) => _addGroup(txn, accountId, name, fee, dueDay));

  Future<FeeGroup> _addGroup(Transaction txn, String accountId, String name, double fee, int dueDay) async {
    final top = await txn.rawQuery(
      'SELECT MAX(sort_order) AS n FROM fee_groups WHERE account_id = ? AND deleted_at IS NULL',
      [accountId],
    );
    final now = DateTime.now();
    final group = FeeGroup(
      id: LedgerRepository.newId(),
      accountId: accountId,
      name: name.trim(),
      fee: fee,
      dueDay: dueDay,
      sortOrder: ((top.first['n'] as num?)?.toInt() ?? -1) + 1,
      createdAt: now,
      updatedAt: now,
    );
    await txn.insert('fee_groups', group.toRow());
    return group;
  }

  Future<void> updateGroup(FeeGroup group) =>
      db.update('fee_groups', {...group.toRow(), 'updated_at': isoNow()}, where: 'id = ?', whereArgs: [group.id]);

  /// Removes a group no member names, with its fee changes.
  Future<void> deleteGroup(FeeGroup group) => db.transaction((txn) async {
    final used = await txn.rawQuery(
      '''SELECT 1 FROM fee_members WHERE group_id = ? AND deleted_at IS NULL
         UNION SELECT 1 FROM fee_changes WHERE group_id = ? AND member_id IS NOT NULL AND deleted_at IS NULL LIMIT 1''',
      [group.id, group.id],
    );
    if (used.isNotEmpty) throw StateError('The group still has members');
    await txn.update('fee_groups', _gone, where: 'id = ?', whereArgs: [group.id]);
    await txn.update('fee_changes', _gone, where: 'group_id = ? AND member_id IS NULL AND deleted_at IS NULL', whereArgs: [group.id]);
  });

  /// The group's fee is [amount] from [fromMonth] on, for everyone on it; a
  /// change of the group from that month is replaced.
  Future<FeeChange> changeGroupFee(FeeGroup group, {required double amount, required DateTime fromMonth}) =>
      _change(group.accountId, null, group.id, amount, fromMonth, 'member_id IS NULL AND group_id = ?', [group.id]);

  /// From [fromMonth] the member pays [amount], or with null the group's
  /// fee again; a fee change of theirs from that month is replaced.
  Future<FeeChange> changeFee(FeeMember m, {required double? amount, required DateTime fromMonth}) =>
      _change(m.accountId, m.id, null, amount, fromMonth, 'member_id = ? AND group_id IS NULL', [m.id]);

  /// From [fromMonth] the member is in [groupId], paying its fee unless
  /// they have one of their own; a move of theirs from that month is
  /// replaced.
  Future<FeeChange> move(FeeMember m, {required String groupId, required DateTime fromMonth}) =>
      _change(m.accountId, m.id, groupId, null, fromMonth, 'member_id = ? AND group_id IS NOT NULL', [m.id]);

  Future<FeeChange> _change(
    String accountId,
    String? memberId,
    String? groupId,
    double? amount,
    DateTime fromMonth,
    String same,
    List<Object?> args,
  ) => db.transaction((txn) async {
    final month = DateTime(fromMonth.year, fromMonth.month);
    await txn.update(
      'fee_changes',
      _gone,
      where: '$same AND from_month = ? AND deleted_at IS NULL',
      whereArgs: [...args, dayCode(month)],
    );
    final now = DateTime.now();
    final change = FeeChange(
      id: LedgerRepository.newId(),
      accountId: accountId,
      memberId: memberId,
      groupId: groupId,
      amount: amount,
      fromMonth: month,
      createdAt: now,
      updatedAt: now,
    );
    await txn.insert('fee_changes', change.toRow());
    return change;
  });

  Future<void> deleteChange(FeeChange c) => db.update('fee_changes', _gone, where: 'id = ?', whereArgs: [c.id]);

  /// Puts members in a group, in one transaction: a new group from
  /// [newGroup] or [groupId], and a new person for each one without a
  /// `personId`. [fee] is their own fee; null keeps them on the group's.
  Future<List<FeeMember>> addMembers({
    required String accountId,
    String? groupId,
    ({String name, double fee, int dueDay})? newGroup,
    required List<MemberPerson> people,
    double? fee,
    required DateTime joinedOn,
    String note = '',
  }) {
    assert((groupId == null) != (newGroup == null));
    return db.transaction((txn) async {
      final group = groupId ?? (await _addGroup(txn, accountId, newGroup!.name, newGroup.fee, newGroup.dueDay)).id;
      final now = DateTime.now();
      final out = <FeeMember>[];
      for (final who in people) {
        var person = who.personId;
        if (person == null) {
          final p = Person(
            id: LedgerRepository.newId(),
            accountId: accountId,
            name: who.name.trim(),
            phone: who.phone.trim(),
            createdAt: now,
            updatedAt: now,
          );
          await txn.insert('people', p.toRow());
          person = p.id;
        }
        final member = FeeMember(
          id: LedgerRepository.newId(),
          accountId: accountId,
          personId: person,
          groupId: group,
          fee: fee,
          joinedOn: DateTime(joinedOn.year, joinedOn.month, joinedOn.day),
          note: note.trim(),
          createdAt: now,
          updatedAt: now,
        );
        await txn.insert('fee_members', member.toRow());
        out.add(member);
      }
      return out;
    });
  }

  Future<void> updateMember(FeeMember m) =>
      db.update('fee_members', {...m.toRow(), 'updated_at': isoNow()}, where: 'id = ?', whereArgs: [m.id]);

  /// Removes a member entered by mistake, with their changes, charges and
  /// payments, and the person when no other membership names them.
  Future<void> deleteMember(FeeMember m) => db.transaction((txn) async {
    await txn.update('fee_members', _gone, where: 'id = ?', whereArgs: [m.id]);
    for (final table in ['fee_changes', 'fee_charges', 'fee_payments']) {
      await txn.update(table, _gone, where: 'member_id = ? AND deleted_at IS NULL', whereArgs: [m.id]);
    }
    final others = await txn.query(
      'fee_members',
      columns: ['id'],
      where: 'person_id = ? AND deleted_at IS NULL',
      whereArgs: [m.personId],
      limit: 1,
    );
    if (others.isEmpty) await txn.update('people', _gone, where: 'id = ?', whereArgs: [m.personId]);
  });

  Future<void> leave(FeeMember m, DateTime leftOn) =>
      updateMember(m.copyWith(leftOn: DateTime(leftOn.year, leftOn.month, leftOn.day)));

  Future<void> stay(FeeMember m) => updateMember(m.copyWith(stay: true));

  Future<FeeCharge> addCharge(FeeMember m, {required String what, required double amount, required DateTime dueOn}) async =>
      (await addCharges([m], what: what, amount: amount, dueOn: dueOn)).single;

  /// The same charge for each of [members], such as an exam fee for a
  /// whole class, in one transaction.
  Future<List<FeeCharge>> addCharges(
    List<FeeMember> members, {
    required String what,
    required double amount,
    required DateTime dueOn,
  }) => db.transaction((txn) async {
    final now = DateTime.now();
    final out = <FeeCharge>[];
    for (final m in members) {
      final charge = FeeCharge(
        id: LedgerRepository.newId(),
        accountId: m.accountId,
        memberId: m.id,
        what: what.trim(),
        amount: amount,
        dueOn: DateTime(dueOn.year, dueOn.month, dueOn.day),
        createdBy: ledger.actor.id,
        createdAt: now,
        updatedAt: now,
      );
      await txn.insert('fee_charges', charge.toRow());
      out.add(charge);
    }
    return out;
  });

  /// Removes the charge and what was paid towards it.
  Future<void> deleteCharge(FeeCharge c) => db.transaction((txn) async {
    await txn.update('fee_charges', _gone, where: 'id = ?', whereArgs: [c.id]);
    await txn.update('fee_payments', _gone, where: 'charge_id = ? AND deleted_at IS NULL', whereArgs: [c.id]);
  });

  /// One collection from a member: [months] towards the monthly fees and an
  /// amount for each charge, as rows of one receipt. The first row's id is
  /// the receipt's.
  Future<List<FeePayment>> collect(
    FeeMember m, {
    required double months,
    List<(String, double)> charges = const [],
    required DateTime at,
    String note = '',
  }) => db.transaction((txn) async {
    final now = DateTime.now();
    final parts = [if (months >= 0.005) (null, months), for (final (id, a) in charges) if (a >= 0.005) (id, a)];
    final out = <FeePayment>[];
    String? receipt;
    for (final (chargeId, amount) in parts) {
      final id = LedgerRepository.newId();
      receipt ??= id;
      final p = FeePayment(
        id: id,
        accountId: m.accountId,
        memberId: m.id,
        chargeId: chargeId,
        receiptId: receipt,
        amount: amount,
        occurredAt: at,
        note: note.trim(),
        createdBy: ledger.actor.id,
        createdAt: now,
        updatedAt: now,
      );
      await txn.insert('fee_payments', p.toRow());
      out.add(p);
    }
    return out;
  });

  /// Takes back every row of one receipt.
  Future<void> deleteReceipt(String receiptId) =>
      db.update('fee_payments', _gone, where: 'receipt_id = ? AND deleted_at IS NULL', whereArgs: [receiptId]);

  /// Notes used before with payments, most used first.
  Future<List<String>> noteSuggestions(String accountId) => _used('fee_payments', 'note', 'occurred_at', accountId);

  /// What charges were for before, most used first.
  Future<List<String>> chargeSuggestions(String accountId) => _used('fee_charges', 'what', 'due_on', accountId);

  Future<List<String>> _used(String table, String column, String when, String accountId) async => [
    for (final r in await db.rawQuery(
      '''SELECT $column AS v, COUNT(*) AS n FROM $table
         WHERE account_id = ? AND deleted_at IS NULL AND $column != ''
         GROUP BY $column ORDER BY n DESC, MAX($when) DESC LIMIT 2000''',
      [accountId],
    ))
      r['v'] as String,
  ];
}
