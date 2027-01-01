import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../core/utils/days.dart';
import '../db/app_database.dart';
import '../models/models.dart';
import 'ledger_repository.dart';

/// What the cash book line of a payment says.
typedef CashLine = ({double amount, String note, DateTime at});

/// The cash book line of a payment whose own table has no `entry_id`: `cash_book_links` says which one it is.
/// Every write is part of the transaction that writes the payment.
class CashLinks {
  final LedgerRepository ledger;

  const CashLinks(this.ledger);

  static const _table = AppDatabase.linkTable;

  static Map<String, Object?> get _gone {
    final now = isoNow();
    return {'deleted_at': now, 'updated_at': now};
  }

  /// Nothing without a [cashBook].
  Future<void> write(
    Transaction txn, {
    required String accountId,
    required String source,
    required String sourceId,
    required String? cashBook,
    required EntryType type,
    required CashLine line,
  }) async {
    if (cashBook == null) return;
    final entry = await ledger.addEntry(accountId: cashBook, type: type, amount: line.amount, note: line.note, occurredAt: line.at, txn: txn);
    final now = isoNow();
    await txn.insert(_table, {
      'id': LedgerRepository.newId(),
      'account_id': accountId,
      'source': source,
      'source_id': sourceId,
      'entry_id': entry.id,
      'created_at': now,
      'updated_at': now,
    });
  }

  /// The payment is taken back, and its line too when it is in one of [cashBooks], those this person can change.
  Future<void> takeBack(Transaction txn, String source, String sourceId, {required Set<String> cashBooks}) async {
    final line = await _line(txn, source, sourceId, cashBooks);
    await txn.update(_table, _gone, where: 'source = ? AND source_id = ? AND deleted_at IS NULL', whereArgs: [source, sourceId]);
    if (line != null) await ledger.deleteEntry(line, txn: txn);
  }

  /// The payment is another one now, and its line follows, but for what was changed in the cash book itself.
  Future<void> follow(
    Transaction txn,
    String source,
    String sourceId, {
    required CashLine was,
    required CashLine now,
    required Set<String> cashBooks,
  }) async {
    final line = await _line(txn, source, sourceId, cashBooks);
    if (line == null) return;
    await ledger.updateEntry(
      line.copyWith(
        amount: (line.amount - was.amount).abs() < 0.005 ? now.amount : null,
        note: line.note == was.note.trim() ? now.note : null,
        occurredAt: dayOf(line.occurredAt) == dayOf(was.at) ? now.at : null,
      ),
      txn: txn,
    );
  }

  /// Part of the payment is taken back. A line whose amount was changed in the cash book stays as it is.
  Future<void> lower(
    Transaction txn,
    String source,
    String sourceId, {
    required double was,
    required double now,
    required Set<String> cashBooks,
  }) async {
    final line = await _line(txn, source, sourceId, cashBooks);
    if (line != null && (line.amount - was).abs() < 0.005) await ledger.updateEntry(line.copyWith(amount: now), txn: txn);
  }

  static Future<Entry?> _line(Transaction txn, String source, String sourceId, Set<String> cashBooks) async {
    final rows = await txn.rawQuery(
      '''SELECT e.* FROM $_table l JOIN entries e ON e.id = l.entry_id AND e.deleted_at IS NULL
         WHERE l.source = ? AND l.source_id = ? AND l.deleted_at IS NULL''',
      [source, sourceId],
    );
    return rows.isEmpty || !cashBooks.contains(rows.first['account_id']) ? null : Entry.fromRow(rows.first);
  }

  /// By the id of the payment, the id of its line.
  Future<Map<String, String>> of(String accountId) async => {
    for (final r in await ledger.db.query(_table, where: 'account_id = ? AND deleted_at IS NULL', whereArgs: [accountId]))
      r['source_id'] as String: r['entry_id'] as String,
  };

  /// Where the last payment of [source] was recorded, or null when it was not. [id] is the column a link names.
  Future<String?> lastBook(String accountId, String source, {String id = 'id', String? unless}) async {
    final last = await ledger.db.rawQuery(
      '''SELECT e.account_id FROM $source p
         LEFT JOIN $_table l ON l.source = ? AND l.source_id = p.$id AND l.deleted_at IS NULL
         LEFT JOIN entries e ON e.id = l.entry_id
         WHERE p.account_id = ? AND p.deleted_at IS NULL${unless == null ? '' : ' AND p.note != ?'}
         ORDER BY p.created_at DESC LIMIT 1''',
      [source, accountId, ?unless],
    );
    return last.isEmpty ? null : last.first['account_id'] as String?;
  }
}
