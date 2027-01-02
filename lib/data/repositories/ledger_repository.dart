import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/shared_texts.dart';
import '../backup/backup_file.dart';
import '../db/app_database.dart';
import '../models/models.dart';

/// A random id until the person signs in, when it becomes their Supabase user id.
class Actor {
  final String id;
  final String name;
  const Actor(this.id, this.name);
}

typedef DeletedEntry = ({Entry entry, DateTime at, String by});

/// An invoice without a number is an estimate.
typedef FoundInvoice = ({String id, String accountId, String number, String customer});

typedef Found = ({List<Entry> entries, List<Person> people, List<FoundInvoice> invoices});

const Found noneFound = (entries: [], people: [], invoices: []);

/// Each write to an entry records an [EntryChange] in the same transaction, so history never drifts from the data.
class LedgerRepository {
  final Database db;
  Actor actor;

  LedgerRepository(this.db, this.actor);

  static const _uuid = Uuid();
  static String newId() => _uuid.v4();

  static int _firstInt(List<Map<String, Object?>> rows) =>
      rows.isEmpty ? 0 : (rows.first.values.first as num? ?? 0).toInt();

  Future<List<Account>> accounts() async {
    // A type row is read even when marked deleted: an account must never fall back to a cash book.
    final rows = await db.rawQuery('''
      SELECT a.*, t.type AS account_type, c.code AS currency_code, c.symbol AS currency_symbol,
             p.details AS pay_lines, p.qr_text AS pay_code FROM accounts a
      LEFT JOIN account_types t ON t.account_id = a.id
      LEFT JOIN account_currencies c ON c.account_id = a.id AND c.deleted_at IS NULL
      LEFT JOIN pay_details p ON p.account_id = a.id AND p.deleted_at IS NULL
      WHERE a.deleted_at IS NULL
      ORDER BY a.sort_order, a.name COLLATE NOCASE''');
    return rows.map(Account.fromRow).toList();
  }

  /// The type is fixed from here on.
  Future<Account> createAccount(
    String name, {
    String description = '',
    AccountType type = AccountType.expense,
  }) async {
    final now = DateTime.now();
    final count = _firstInt(await db.rawQuery('SELECT COUNT(*) FROM accounts'));
    final account = Account(
      id: newId(),
      name: name.trim(),
      description: description.trim(),
      ownerId: actor.id,
      sortOrder: count,
      createdAt: now,
      updatedAt: now,
      typeCode: type.code,
    );
    await db.transaction((txn) async {
      await txn.insert('accounts', account.toRow());
      await txn.insert(
        'account_members',
        AccountMember(
          id: newId(),
          accountId: account.id,
          userId: actor.id,
          displayName: actor.name,
          role: AccountRole.owner,
          joinedAt: now,
        ).toRow(),
      );
      final code = type.code;
      if (code != null) {
        await txn.insert('account_types', {
          'id': newId(),
          'account_id': account.id,
          'type': code,
          'created_at': toIso(now),
          'updated_at': toIso(now),
        });
      }
    });
    return account;
  }

  Future<void> updateAccount(Account account) async {
    await db.update(
      'accounts',
      {
        'name': account.name.trim(),
        'description': account.description.trim(),
        'sort_order': account.sortOrder,
        'updated_at': isoNow(),
      },
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  /// Those of accounts that were deleted with one, for their history.
  Future<Map<String, BookCurrency>> deletedCurrencies() async => {
    for (final r in await db.rawQuery('''
      SELECT c.account_id, c.code, c.symbol FROM account_currencies c
      JOIN accounts a ON a.id = c.account_id AND a.deleted_at = c.deleted_at'''))
      r['account_id'] as String: (code: r['code'] as String, symbol: r['symbol'] as String),
  };

  /// Made from the account's id, so that two devices make the same row.
  static String currencyId(String accountId) => _uuid.v5(Namespace.url.value, 'cashflow:currency:$accountId');

  /// Null takes it off again: the account then shows the currency of the device. No amount changes.
  Future<void> setCurrency(String accountId, BookCurrency? currency) => db.transaction((txn) async {
    final now = isoNow();
    if (currency == null) {
      await txn.update(
        'account_currencies',
        {'deleted_at': now, 'updated_at': now},
        where: 'account_id = ? AND deleted_at IS NULL',
        whereArgs: [accountId],
      );
      return;
    }
    final row = {'code': currency.code, 'symbol': currency.symbol, 'updated_at': now, 'deleted_at': null};
    final had = await txn.update('account_currencies', row, where: 'account_id = ?', whereArgs: [accountId]);
    if (had == 0) {
      await txn.insert('account_currencies', {...row, 'id': currencyId(accountId), 'account_id': accountId, 'created_at': now});
    }
  });

  Future<void> setPay(String accountId, PayDetails pay) => db.transaction((txn) async {
    final now = isoNow();
    final row = {'details': pay.details, 'qr_text': pay.code, 'updated_at': now, 'deleted_at': null};
    final had = await txn.update('pay_details', row, where: 'id = ?', whereArgs: [accountId]);
    if (had == 0) await txn.insert('pay_details', {...row, 'id': accountId, 'account_id': accountId, 'created_at': now});
  });

  /// A soft delete, so sync can pass the deletion on to other devices.
  Future<void> deleteAccount(String id, {Transaction? txn}) async {
    final now = isoNow();
    Future<void> write(Transaction txn) async {
      await txn.update(
        'accounts',
        {'deleted_at': now, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [id],
      );
      for (final t in _tables) {
        if (const {'accounts', 'account_members', 'entry_changes'}.contains(t)) continue;
        await txn.update(
          t,
          {'deleted_at': now, 'updated_at': now},
          where: 'account_id = ? AND deleted_at IS NULL',
          whereArgs: [id],
        );
      }
    }

    txn == null ? await db.transaction(write) : await write(txn);
  }

  Future<Map<String, (double, double, int)>> accountTotals() async {
    final rows = await db.rawQuery('''
      SELECT account_id,
             SUM(CASE WHEN type = 'in' THEN amount ELSE 0 END) AS cash_in,
             SUM(CASE WHEN type = 'out' THEN amount ELSE 0 END) AS cash_out,
             COUNT(*) AS n
      FROM entries WHERE deleted_at IS NULL GROUP BY account_id''');
    return {
      for (final r in rows)
        r['account_id'] as String: (
          (r['cash_in'] as num? ?? 0).toDouble(),
          (r['cash_out'] as num? ?? 0).toDouble(),
          r['n'] as int,
        ),
    };
  }

  Future<List<AccountMember>> members(String accountId) async {
    final rows = await db.query(
      'account_members',
      where: 'account_id = ?',
      whereArgs: [accountId],
      orderBy: 'joined_at',
    );
    return rows.map(AccountMember.fromRow).toList();
  }

  Future<void> invite({
    required String accountId,
    required String name,
    required String phone,
    required AccountRole role,
  }) async {
    final number = normalizePhone(phone);
    await db.transaction((txn) async {
      await txn.insert(
        'account_members',
        AccountMember(
          id: newId(),
          accountId: accountId,
          userId: 'phone:$number',
          displayName: name.trim(),
          phone: number,
          role: role,
          status: MemberStatus.pending,
          joinedAt: DateTime.now(),
        ).toRow(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.update(
        'accounts',
        {'is_shared': 1, 'updated_at': isoNow()},
        where: 'id = ?',
        whereArgs: [accountId],
      );
    });
  }

  Future<void> inviteByEmail({
    required String accountId,
    required String email,
    required AccountRole role,
  }) async {
    final address = email.trim().toLowerCase();
    await db.transaction((txn) async {
      final existing = await txn.query(
        'account_members',
        where: 'account_id = ? AND lower(email) = ?',
        whereArgs: [accountId, address],
      );
      if (existing.isEmpty) {
        await txn.insert(
          'account_members',
          AccountMember(
            id: newId(),
            accountId: accountId,
            userId: 'email:$address',
            displayName: '',
            email: address,
            role: role,
            status: MemberStatus.pending,
            joinedAt: DateTime.now(),
          ).toRow(),
        );
      } else {
        final m = AccountMember.fromRow(existing.first);
        await txn.update(
          'account_members',
          {
            'role': role.name,
            if (m.status == MemberStatus.declined) 'status': MemberStatus.pending.name,
          },
          where: 'id = ?',
          whereArgs: [m.id],
        );
      }
      await txn.update(
        'accounts',
        {'is_shared': 1, 'updated_at': isoNow()},
        where: 'id = ?',
        whereArgs: [accountId],
      );
    });
  }

  Future<Map<String, (int, DateTime?)>> entriesBy(String accountId) async {
    final rows = await db.rawQuery(
      '''SELECT created_by, COUNT(*) AS n, MAX(created_at) AS last FROM entries
         WHERE account_id = ? AND deleted_at IS NULL GROUP BY created_by''',
      [accountId],
    );
    return {
      for (final r in rows)
        r['created_by'] as String: (
          (r['n'] as num).toInt(),
          r['last'] == null ? null : fromIso(r['last'] as String),
        ),
    };
  }

  Future<void> setMemberRole(String memberId, AccountRole role) =>
      db.update('account_members', {'role': role.name}, where: 'id = ?', whereArgs: [memberId]);

  Future<void> removeMember(AccountMember m) async {
    await db.transaction((txn) async {
      await txn.delete('account_members', where: 'id = ?', whereArgs: [m.id]);
      final left = _firstInt(
        await txn.rawQuery(
          "SELECT COUNT(*) FROM account_members WHERE account_id = ? AND role != 'owner'",
          [m.accountId],
        ),
      );
      if (left == 0) {
        await txn.update(
          'accounts',
          {'is_shared': 0, 'updated_at': isoNow()},
          where: 'id = ?',
          whereArgs: [m.accountId],
        );
      }
    });
  }

  Future<List<Entry>> entries({String? accountId}) async {
    final rows = await db.query(
      'entries',
      where: accountId == null
          ? 'deleted_at IS NULL'
          : 'deleted_at IS NULL AND account_id = ?',
      whereArgs: accountId == null ? null : [accountId],
      orderBy: 'occurred_at, created_at',
    );
    return rows.map(Entry.fromRow).toList();
  }

  /// Those of every account that are dated [day] or later.
  Future<List<Entry>> entriesFrom(DateTime day) async {
    final rows = await db.query('entries', where: 'deleted_at IS NULL AND occurred_at >= ?', whereArgs: [toIso(day)]);
    return rows.map(Entry.fromRow).toList();
  }

  Future<Entry?> entry(String id) async {
    final rows = await db.query('entries', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Entry.fromRow(rows.first);
  }

  /// Where the two halves of a transfer are, or would be back when it was [deleted].
  Future<Set<String>> transferAccounts(String transferId, {bool deleted = false}) async {
    final rows = await db.query(
      'entries',
      columns: ['account_id'],
      where: 'transfer_id = ? AND ${deleted ? _canComeBack : 'deleted_at IS NULL'}',
      whereArgs: [transferId],
    );
    return {for (final r in rows) r['account_id'] as String};
  }

  Future<Entry> addEntry({
    String? id,
    required String accountId,
    required EntryType type,
    required double amount,
    String note = '',
    required DateTime occurredAt,
    String? attachment,
    String? transferId,
    Transaction? txn,
  }) async {
    final now = DateTime.now();
    final entry = Entry(
      id: id ?? newId(),
      accountId: accountId,
      type: type,
      amount: amount,
      note: note.trim(),
      occurredAt: occurredAt,
      attachment: attachment,
      transferId: transferId,
      createdBy: actor.id,
      updatedBy: actor.id,
      createdAt: now,
      updatedAt: now,
    );
    Future<void> write(DatabaseExecutor ex) async {
      await ex.insert('entries', entry.toRow());
      await _log(ex, entry, ChangeAction.created, null, entry.snapshot());
    }

    if (txn != null) {
      await _mustTakeLine(txn, accountId);
      await write(txn);
    } else {
      await db.transaction(write);
    }
    return entry;
  }

  /// The cash book may have become view only since it was chosen. Thrown inside the transaction, so what the line belongs to is not saved either.
  Future<void> _mustTakeLine(Transaction txn, String accountId) async {
    final rows = await txn.query('accounts', columns: ['role'], where: 'id = ? AND deleted_at IS NULL', whereArgs: [accountId]);
    if (rows.isEmpty) throw const ViewOnly(gone: true, cashBook: true);
    if (!AccountRole.parse(rows.first['role'] as String?).canEdit) throw const ViewOnly(cashBook: true);
  }

  /// When the entry is half of a transfer, the other half follows its amount and date.
  /// The other half of a transfer follows, but not its amount where that is in another currency by now.
  Future<void> updateEntry(Entry changed, {bool sameCurrency = true, Transaction? txn}) async {
    Future<void> write(Transaction txn) async {
      final rows = await txn.query(
        'entries',
        where: 'id = ?',
        whereArgs: [changed.id],
      );
      if (rows.isEmpty) return;
      final old = Entry.fromRow(rows.first);
      await _writeUpdate(txn, old, changed);

      if (old.transferId != null) {
        final pair = await txn.query(
          'entries',
          where: 'transfer_id = ? AND id != ? AND deleted_at IS NULL',
          whereArgs: [old.transferId, old.id],
        );
        for (final r in pair) {
          final other = Entry.fromRow(r);
          await _writeUpdate(
            txn,
            other,
            other.copyWith(
              amount: sameCurrency ? changed.amount : other.amount,
              occurredAt: changed.occurredAt,
            ),
          );
        }
      }
    }

    txn == null ? await db.transaction(write) : await write(txn);
  }

  Future<void> _writeUpdate(Transaction txn, Entry old, Entry changed) async {
    final before = old.snapshot();
    final after = changed.snapshot();
    final moved = after.keys.any((k) => before[k] != after[k]);
    final attachmentChanged = old.attachment != changed.attachment;
    final accountChanged = old.accountId != changed.accountId;
    if (!moved && !attachmentChanged && !accountChanged) return;

    await txn.update(
      'entries',
      {
        'account_id': changed.accountId,
        'type': changed.type.code,
        'amount': changed.amount,
        'note': changed.note.trim(),
        'occurred_at': toIso(changed.occurredAt),
        'attachment': changed.attachment,
        'updated_by': actor.id,
        'updated_at': isoNow(),
        'version': old.version + 1,
      },
      where: 'id = ?',
      whereArgs: [old.id],
    );
    if (moved) {
      await _log(txn, changed, ChangeAction.updated, before, after);
    }
  }

  /// For a transfer, its other half is deleted too.
  Future<void> deleteEntry(Entry entry, {Transaction? txn}) async {
    Future<void> write(Transaction txn) async {
      final targets = entry.transferId == null
          ? [entry]
          : (await txn.query(
              'entries',
              where: 'transfer_id = ? AND deleted_at IS NULL',
              whereArgs: [entry.transferId],
            )).map(Entry.fromRow).toList();
      final now = isoNow();
      for (final e in targets) {
        await txn.update(
          'entries',
          {
            'deleted_at': now,
            'updated_at': now,
            'updated_by': actor.id,
            'version': e.version + 1,
          },
          where: 'id = ?',
          whereArgs: [e.id],
        );
        await _log(txn, e, ChangeAction.deleted, e.snapshot(), null);
      }
    }

    if (txn != null) {
      await write(txn);
    } else {
      await db.transaction(write);
    }
  }

  /// One half of a transfer may have gone with its account, and stays gone.
  static const _canComeBack = 'deleted_at IS NOT NULL AND $_liveAccount';

  /// Puts a deleted entry back as it was, for a transfer both halves. A change of its own, so that it syncs like one:
  /// the cloud takes only created, updated and deleted, and in the history it was added again.
  Future<void> restoreEntry(Entry entry, {Transaction? txn}) async {
    Future<void> write(Transaction txn) async {
      final rows = await txn.query(
        'entries',
        where: '${entry.transferId == null ? 'id' : 'transfer_id'} = ? AND $_canComeBack',
        whereArgs: [entry.transferId ?? entry.id],
      );
      final now = isoNow();
      for (final e in rows.map(Entry.fromRow)) {
        await txn.update(
          'entries',
          {'deleted_at': null, 'updated_at': now, 'updated_by': actor.id, 'version': e.version + 1},
          where: 'id = ?',
          whereArgs: [e.id],
        );
        await _log(txn, e, ChangeAction.created, null, e.snapshot());
      }
    }

    txn == null ? await db.transaction(write) : await write(txn);
  }

  /// The tables whose rows point at the cash book line they wrote. A trip of Bus Fare points with its own two columns.
  /// Not `cash_entry_categories`: an entry whose category was taken off can still come back.
  static const linkedTables = [
    'shop_sales',
    'shop_stock_moves',
    'shop_payments',
    'shop_purchases',
    'bill_payments',
    'todo_payments',
    'staff_adjustments',
    'staff_payments',
    'invoice_payments',
    'grocery_purchases',
    'booking_payments',
    'clinic_payments',
    'tailor_payments',
    'instalment_payments',
    'cash_book_links',
  ];

  /// A line that went because its sale or payment was undone would come back without it. A trip that was opened again
  /// has let go of its lines, which are then known by their note alone.
  static final _notUndone = [
    for (final t in linkedTables) 'e.id NOT IN (SELECT entry_id FROM $t WHERE entry_id IS NOT NULL AND deleted_at IS NOT NULL)',
    '''(NOT (e.note GLOB 'Bus Fare: *, [0-9]* [A-Z][a-z][a-z] [0-9][0-9][0-9][0-9], *'
       OR e.note GLOB 'Bus Fare costs: *, [0-9]* [A-Z][a-z][a-z] [0-9][0-9][0-9][0-9], *')
       OR EXISTS (SELECT 1 FROM bus_trips WHERE e.id IN (cash_in_id, cash_out_id)))''',
  ].join(' AND ');

  /// Newest first, with who deleted each.
  Future<List<DeletedEntry>> deletedEntries(String accountId, {required DateTime since}) async {
    final rows = await db.rawQuery(
      '''SELECT e.*, (SELECT c.changed_by_name FROM entry_changes c
                      WHERE c.entry_id = e.id AND c.action = 'deleted'
                      ORDER BY c.changed_at DESC LIMIT 1) AS deleted_by
         FROM entries e WHERE e.account_id = ? AND e.deleted_at >= ? AND $_notUndone
         ORDER BY e.deleted_at DESC, e.occurred_at DESC''',
      [accountId, toIso(since)],
    );
    return [
      for (final r in rows)
        // Deleting counted as a version, and would show each as edited.
        (entry: Entry.fromRow({...r, 'version': (r['version'] as int) - 1}), at: fromIso(r['deleted_at'] as String), by: r['deleted_by'] as String? ?? ''),
    ];
  }

  Future<int> entryCount() async =>
      _firstInt(await db.rawQuery('SELECT COUNT(*) FROM entries WHERE deleted_at IS NULL AND $_liveAccount'));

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

  Future<void> transfer({
    required Account from,
    required Account to,
    required double amount,
    required DateTime at,
    String note = '',
  }) async {
    final transferId = newId();
    String noted(String what) => note.trim().isEmpty ? what : texts.withNote(what, note.trim());
    await db.transaction((txn) async {
      await addEntry(
        accountId: from.id,
        type: EntryType.cashOut,
        amount: amount,
        note: noted(texts.transferNoteTo(to.name)),
        occurredAt: at,
        transferId: transferId,
        txn: txn,
      );
      await addEntry(
        accountId: to.id,
        type: EntryType.cashIn,
        amount: amount,
        note: noted(texts.transferNoteFrom(from.name)),
        occurredAt: at,
        transferId: transferId,
        txn: txn,
      );
    });
  }

  static const _liveAccount = 'account_id IN (SELECT id FROM accounts WHERE deleted_at IS NULL)';

  Future<List<Person>> people({String? accountId}) async {
    final rows = await db.query(
      'people',
      where: 'deleted_at IS NULL AND ${accountId == null ? _liveAccount : 'account_id = ?'}',
      whereArgs: accountId == null ? null : [accountId],
      orderBy: 'name COLLATE NOCASE',
    );
    return rows.map(Person.fromRow).toList();
  }

  static const foundMost = 20;

  /// What the search of the menu finds on this device: entries of every cash book by note or amount, people by name or phone, and invoices by
  /// number or customer. One more than [foundMost] of each at most, so that the search can say when there are more.
  Future<Found> find(String typed) async {
    final q = typed.trim();
    if (q.length < 2) return noneFound;
    String like(String text) => '%${text.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}')}%';
    const has = "LIKE ? ESCAPE '\\'";

    final number = RegExp(r'^[\d,]*\.?\d+$').hasMatch(q) ? q.replaceAll(',', '') : null;
    final entries = await db.rawQuery(
      '''SELECT * FROM entries
         WHERE deleted_at IS NULL AND $_liveAccount
           AND (note $has${number == null ? '' : ' OR CAST(amount AS TEXT) $has OR ABS(amount - ?) < 0.005'})
         ORDER BY occurred_at DESC, created_at DESC LIMIT ${foundMost + 1}''',
      [like(q), if (number != null) ...[like(number), double.parse(number)]],
    );

    // A phone is found however it was written: with spaces or without, with 0 or the code of the country.
    final dialled = RegExp(r'^[\d\s()+-]+$').hasMatch(q) ? q.replaceAll(RegExp(r'\D'), '') : '';
    final phone = dialled.length > 4 && dialled.startsWith('0') ? dialled.substring(1) : dialled;
    const digits = "REPLACE(REPLACE(REPLACE(REPLACE(phone, ' ', ''), '-', ''), '(', ''), ')', '')";
    const own = "LTRIM($digits, '+0')";
    final people = await db.rawQuery(
      '''SELECT * FROM people WHERE deleted_at IS NULL AND $_liveAccount AND (name $has${phone.length < 2 ? '' : " OR $digits $has OR (LENGTH($own) > 6 AND ? LIKE '%' || $own)"})
         ORDER BY name COLLATE NOCASE LIMIT ${foundMost + 1}''',
      [like(q), if (phone.length >= 2) ...[like(phone), phone]],
    );

    final invoices = await db.rawQuery(
      '''SELECT i.id, i.account_id, i.prefix, i.number, COALESCE(p.name, '') AS name FROM invoices i LEFT JOIN people p ON p.id = i.person_id
         WHERE i.deleted_at IS NULL AND i.$_liveAccount AND (p.name $has OR i.prefix || i.number $has)
         ORDER BY i.issued_on DESC, i.number DESC LIMIT ${foundMost + 1}''',
      [like(q), like(q)],
    );
    return (
      entries: [for (final r in entries) Entry.fromRow(r)],
      people: [for (final r in people) Person.fromRow(r)],
      invoices: [
        for (final r in invoices)
          (
            id: r['id'] as String,
            accountId: r['account_id'] as String,
            number: r['number'] == null ? '' : '${r['prefix']}${r['number']}',
            customer: r['name'] as String,
          ),
      ],
    );
  }

  Future<Person> addPerson({
    required String accountId,
    required String name,
    String phone = '',
    String email = '',
  }) async {
    final now = DateTime.now();
    final person = Person(
      id: newId(),
      accountId: accountId,
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim().toLowerCase(),
      createdAt: now,
      updatedAt: now,
    );
    await db.insert('people', person.toRow());
    return person;
  }

  Future<void> updatePerson(Person p) async {
    final row = p.toRow()..['updated_at'] = isoNow();
    await db.update('people', row, where: 'id = ?', whereArgs: [p.id]);
  }

  Future<void> deletePerson(Person p) async {
    final now = isoNow();
    await db.transaction((txn) async {
      await txn.update('people', {'deleted_at': now, 'updated_at': now}, where: 'id = ?', whereArgs: [p.id]);
      await txn.update(
        'debt_entries',
        {'deleted_at': now, 'updated_at': now},
        where: 'person_id = ? AND deleted_at IS NULL',
        whereArgs: [p.id],
      );
    });
  }

  Future<List<DebtEntry>> debtEntries({String? accountId}) async {
    final rows = await db.query(
      'debt_entries',
      where: 'deleted_at IS NULL AND ${accountId == null ? _liveAccount : 'account_id = ?'}',
      whereArgs: accountId == null ? null : [accountId],
      orderBy: 'occurred_at, created_at',
    );
    return rows.map(DebtEntry.fromRow).toList();
  }

  Future<DebtEntry> addDebtEntry({
    required Person person,
    required DebtKind kind,
    required EntryType type,
    required double amount,
    String note = '',
    required DateTime occurredAt,
    DateTime? dueOn,
  }) async {
    final now = DateTime.now();
    final entry = DebtEntry(
      id: newId(),
      accountId: person.accountId,
      personId: person.id,
      kind: kind,
      type: type,
      amount: amount,
      note: note.trim(),
      occurredAt: occurredAt,
      dueOn: kind == DebtKind.settle ? null : dueOn,
      createdAt: now,
      updatedAt: now,
    );
    await db.insert('debt_entries', entry.toRow());
    return entry;
  }

  Future<void> updateDebtEntry(DebtEntry e) async {
    final row = e.toRow()..['updated_at'] = isoNow();
    await db.update('debt_entries', row, where: 'id = ?', whereArgs: [e.id]);
  }

  Future<void> deleteDebtEntry(DebtEntry e) async {
    final now = isoNow();
    await db.update('debt_entries', {'deleted_at': now, 'updated_at': now}, where: 'id = ?', whereArgs: [e.id]);
  }

  Future<List<String>> debtNoteSuggestions(String accountId) async {
    final rows = await db.rawQuery(
      '''SELECT note, COUNT(*) AS n FROM debt_entries
         WHERE account_id = ? AND deleted_at IS NULL AND note != ''
         GROUP BY note ORDER BY n DESC, MAX(occurred_at) DESC LIMIT 2000''',
      [accountId],
    );
    return rows.map((r) => r['note'] as String).toList();
  }

  Future<void> _log(
    DatabaseExecutor ex,
    Entry entry,
    ChangeAction action,
    Map<String, Object?>? before,
    Map<String, Object?>? after,
  ) => ex.insert('entry_changes', historyLine(entry, action, before, after));

  Map<String, Object?> historyLine(Entry entry, ChangeAction action, Map<String, Object?>? before, Map<String, Object?>? after) =>
      EntryChange(
        id: newId(),
        accountId: entry.accountId,
        entryId: entry.id,
        action: action,
        before: before,
        after: after,
        changedBy: actor.id,
        changedByName: actor.name,
        changedAt: DateTime.now(),
      ).toRow();

  Future<List<EntryChange>> historyOf(String entryId) async {
    final rows = await db.query(
      'entry_changes',
      where: 'entry_id = ?',
      whereArgs: [entryId],
      orderBy: 'changed_at DESC',
    );
    return rows.map(EntryChange.fromRow).toList();
  }

  Future<List<EntryChange>> activity({String? accountId, int limit = 300}) async {
    final rows = await db.query(
      'entry_changes',
      where: accountId == null ? null : 'account_id = ?',
      whereArgs: accountId == null ? null : [accountId],
      orderBy: 'changed_at DESC',
      limit: limit,
    );
    return rows.map(EntryChange.fromRow).toList();
  }

  Future<List<EntryChange>> changesByOthers(String me, {int limit = 200}) async {
    final rows = await db.query(
      'entry_changes',
      where: 'changed_by != ?',
      whereArgs: [me],
      orderBy: 'changed_at DESC',
      limit: limit,
    );
    return rows.map(EntryChange.fromRow).toList();
  }

  Future<List<String>> noteSuggestions(String accountId) async {
    final rows = await db.rawQuery(
      '''SELECT note, COUNT(*) AS n FROM entries
         WHERE account_id = ? AND deleted_at IS NULL AND note != ''
           AND transfer_id IS NULL
         GROUP BY note ORDER BY n DESC, MAX(occurred_at) DESC LIMIT 2000''',
      [accountId],
    );
    return rows.map((r) => r['note'] as String).toList();
  }

  /// Nothing has been written in the account yet; its members, type, currency, settings, categories, limit and how to pay do not count.
  Future<bool> isEmpty(String accountId) async {
    final tables = AppDatabase.syncedTables.where(
      (t) =>
          !const {'accounts', 'account_members', 'account_types', 'account_currencies', 'pay_details', ...AppDatabase.cashTables}.contains(t) &&
          !t.endsWith('_settings'),
    );
    final rows = await db.rawQuery(
      [for (final t in tables) 'SELECT EXISTS (SELECT 1 FROM $t WHERE account_id = ?1) AS n'].join(' UNION '),
      [accountId],
    );
    return rows.every((r) => r['n'] == 0);
  }

  /// A backup made before a table existed has no rows for it, and still restores.
  static const _tables = AppDatabase.syncedTables;

  /// Every column that says who wrote a row, or whose it is.
  static const personColumns = {
    'accounts': ['owner_id'],
    'account_members': ['user_id'],
    'entries': ['created_by', 'updated_by'],
    'entry_changes': ['changed_by'],
    'shop_purchases': _by,
    'shop_sales': _by,
    'shop_stock_moves': _by,
    'shop_payments': _by,
    'shop_shifts': _by,
    'savings_entries': _by,
    'committee_draws': _by,
    'committee_payments': _by,
    'committee_payouts': _by,
    'bill_payments': _by,
    'group_members': ['user_id'],
    'group_expenses': _by,
    'group_settlements': _by,
    'rent_payments': _by,
    'rent_costs': _by,
    'fee_charges': _by,
    'fee_payments': _by,
    'staff_adjustments': _by,
    'staff_payments': _by,
    'invoices': _by,
    'invoice_payments': _by,
    'grocery_purchases': _by,
    'bookings': _by,
    'booking_payments': _by,
    'clinic_visits': _by,
    'clinic_payments': _by,
    'clinic_costs': _by,
    'clinic_payouts': _by,
    'bus_trips': _by,
    'bus_tickets': _by,
    'bus_payments': _by,
    'bus_costs': _by,
    'tailor_sets': _by,
    'tailor_orders': _by,
    'tailor_payments': _by,
    'todo_items': ['finished_by'],
    'todo_payments': _by,
    'instalment_plans': _by,
    'instalment_changes': _by,
    'instalment_payments': _by,
  };
  static const _by = ['created_by'];

  /// What one person wrote is another id's from here on: they signed in, or the books came from another install.
  static Future<void> movePerson(Transaction txn, String from, String to) async {
    // Someone who restored the file of an account that was shared with them is in it twice. Not a removal to upload.
    final twice = [
      for (final r in await txn.rawQuery(
        'SELECT id FROM account_members WHERE user_id = ? AND account_id IN (SELECT account_id FROM account_members WHERE user_id = ?)',
        [from, to],
      ))
        r['id'],
    ];
    for (final id in twice) {
      await txn.delete('account_members', where: 'id = ?', whereArgs: [id]);
      await txn.delete('sync_outbox', where: "tbl = 'account_members' AND row_id = ?", whereArgs: [id]);
    }
    for (final MapEntry(key: table, value: columns) in personColumns.entries) {
      for (final c in columns) {
        await txn.rawUpdate('UPDATE $table SET $c = ? WHERE $c = ?', [to, from]);
      }
    }
  }

  /// In a transaction, so that nothing is written between one table and the next.
  Future<BackupData> dump() => db.transaction((txn) => readTables(txn, _tables));

  /// Another one once anything was written here, or a sync brought something: the queue's numbers and the cursors
  /// only ever go up.
  Future<String> mark() async {
    final rows = await db.rawQuery(
      '''SELECT (SELECT seq FROM sqlite_sequence WHERE name = 'sync_outbox') AS written,
                (SELECT SUM(julianday(value)) FROM sync_meta WHERE key LIKE 'cursor:%') AS synced,
                (SELECT COUNT(*) FROM accounts) AS accounts''',
    );
    return rows.first.values.join(' ');
  }

  Future<void> restore(Map<String, List<Map<String, Object?>>> data) async {
    await db.transaction((txn) async {
      for (final t in _tables.reversed) {
        await txn.delete(t);
      }
      for (final t in _tables) {
        final batch = txn.batch();
        for (final row in data[t] ?? const <Map<String, Object?>>[]) {
          batch.insert(t, row, conflictAlgorithm: ConflictAlgorithm.replace);
        }
        await batch.commit(noResult: true);
      }
    });
  }

  Future<List<String>> sharedAccountNames() async => [
    for (final r in await db.rawQuery(
      '''SELECT a.name FROM accounts a
         WHERE a.role = 'owner' AND a.deleted_at IS NULL
           AND EXISTS (SELECT 1 FROM account_members m
                       WHERE m.account_id = a.id AND m.role != 'owner' AND m.status = 'active')
         ORDER BY a.sort_order, a.name''',
    ))
      r['name'] as String,
  ];

  Future<void> wipe() async {
    await db.transaction((txn) async {
      for (final t in _tables.reversed) {
        await txn.delete(t);
      }
      // Or a later sign in would remove the people of a shared account in the cloud.
      await txn.delete('sync_outbox');
    });
  }
}
