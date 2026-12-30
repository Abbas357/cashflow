import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import '../models/models.dart';
import 'ledger_repository.dart';

/// The categories and the monthly limit of a cash book. Nothing here writes to `entries` or to its history.
class CategoryRepository {
  final LedgerRepository ledger;

  const CategoryRepository(this.ledger);

  Database get db => ledger.db;

  /// The starter list's ids come from the name, so two members who start at the same time make one list.
  static String starterId(String accountId, String name) =>
      const Uuid().v5(Namespace.url.value, 'cashflow:cash:$accountId:starter:${CashCategory.keyOf(name)}');

  /// The same on every device (`cash_entry_category_id` in SQL gives the same).
  static String rowId(String entryId) => const Uuid().v5(Namespace.url.value, 'cashflow:cash:entry:$entryId:category');

  /// The same on every device (`cash_limit_id` in SQL gives the same).
  static String limitId(String accountId) => const Uuid().v5(Namespace.url.value, 'cashflow:cash:$accountId:limit');

  static List<CashCategory> starters(String accountId) => [
    for (final (i, (name, icon)) in CashCategory.starters.indexed)
      CashCategory(id: starterId(accountId, name), accountId: accountId, name: name, icon: icon, sortOrder: i),
  ];

  /// The starter list, which is not written yet, until something is saved in the book.
  Future<List<CashCategory>> of(String accountId) async {
    final rows = await db.query(
      'cash_categories',
      where: 'account_id = ?',
      whereArgs: [accountId],
      orderBy: 'sort_order, name COLLATE NOCASE',
    );
    if (rows.isEmpty) return starters(accountId);
    return [for (final r in rows) if (r['deleted_at'] == null) CashCategory.fromRow(r)];
  }

  /// By entry, the one saved last at the end. A category that was removed counts for none.
  Future<Map<String, CashCategory>> byEntry({String? accountId}) async {
    final categories = {
      for (final r in await db.query('cash_categories', where: 'deleted_at IS NULL')) r['id'] as String: CashCategory.fromRow(r),
    };
    if (categories.isEmpty) return const {};
    final rows = await db.rawQuery(
      '''SELECT c.entry_id, c.category_id FROM cash_entry_categories c
         JOIN entries e ON e.id = c.entry_id AND e.deleted_at IS NULL
         WHERE c.deleted_at IS NULL ${accountId == null ? '' : 'AND c.account_id = ?'}
         ORDER BY c.updated_at, e.occurred_at, e.created_at''',
      [?accountId],
    );
    return {for (final r in rows) r['entry_id'] as String: ?categories[r['category_id']]};
  }

  /// Null takes the category off.
  Future<void> file(Transaction txn, Entry entry, String? categoryId) async {
    final now = isoNow();
    final id = rowId(entry.id);
    if (categoryId == null) {
      await txn.update(
        'cash_entry_categories',
        {'deleted_at': now, 'updated_at': now},
        where: 'id = ? AND deleted_at IS NULL',
        whereArgs: [id],
      );
      return;
    }
    await _begin(txn, entry.accountId);
    final row = {'account_id': entry.accountId, 'category_id': categoryId, 'updated_at': now, 'deleted_at': null};
    final had = await txn.update('cash_entry_categories', row, where: 'id = ?', whereArgs: [id]);
    if (had == 0) await txn.insert('cash_entry_categories', {...row, 'id': id, 'entry_id': entry.id, 'created_at': now});
  }

  /// Writes the starter list the first time something is saved in a book. One whose categories were all removed has rows.
  Future<void> _begin(Transaction txn, String accountId) async {
    if ((await txn.query('cash_categories', where: 'account_id = ?', whereArgs: [accountId], limit: 1)).isNotEmpty) return;
    // A little before now: a change that follows at once must not look like a row that is still as it was made.
    final at = DateTime.now().subtract(const Duration(milliseconds: 1));
    for (final c in starters(accountId)) {
      await txn.insert('cash_categories', c.toRow(at));
    }
  }

  Future<CashCategory> add(String accountId, {required String name, required String icon}) => db.transaction((txn) async {
    await _begin(txn, accountId);
    final last = await txn.rawQuery('SELECT MAX(sort_order) AS n FROM cash_categories WHERE account_id = ?', [accountId]);
    final c = CashCategory(
      id: LedgerRepository.newId(),
      accountId: accountId,
      name: name.trim(),
      icon: icon,
      sortOrder: (last.first['n'] as num).toInt() + 1,
    );
    await txn.insert('cash_categories', c.toRow(DateTime.now()));
    return c;
  });

  Future<void> change(CashCategory c, {required String name, required String icon}) => _write(c, {'name': name.trim(), 'icon': icon});

  /// Its entries go back to having none.
  Future<void> remove(CashCategory c) => _write(c, {'deleted_at': isoNow()});

  Future<void> _write(CashCategory c, Map<String, Object?> values) => db.transaction((txn) async {
    await _begin(txn, c.accountId);
    await txn.update('cash_categories', {...values, 'updated_at': isoNow()}, where: 'id = ? AND account_id = ?', whereArgs: [c.id, c.accountId]);
  });

  /// What a person means to spend in a month in this book; 0 is no limit.
  Future<double> limit(String accountId) async {
    final rows = await db.query('cash_limits', where: 'id = ? AND deleted_at IS NULL', whereArgs: [limitId(accountId)]);
    return rows.isEmpty ? 0 : (rows.first['monthly'] as num).toDouble();
  }

  Future<void> setLimit(String accountId, double monthly) => db.transaction((txn) async {
    final now = isoNow();
    final id = limitId(accountId);
    final row = {'monthly': double.parse(monthly.toStringAsFixed(2)), 'updated_at': now, 'deleted_at': null};
    final had = await txn.update('cash_limits', row, where: 'id = ?', whereArgs: [id]);
    if (had == 0) await txn.insert('cash_limits', {...row, 'id': id, 'account_id': accountId, 'created_at': now});
  });
}
