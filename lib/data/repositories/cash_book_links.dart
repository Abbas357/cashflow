import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/models.dart';
import 'ledger_repository.dart';

/// The cash book line of a payment whose own table has no `entry_id`: the payment, the line and the link are written in one transaction.
class CashBookLinks {
  final LedgerRepository ledger;

  const CashBookLinks(this.ledger);

  static const _live = 'source = ? AND source_id = ? AND deleted_at IS NULL';

  static Map<String, Object?> get _gone {
    final now = isoNow();
    return {'deleted_at': now, 'updated_at': now};
  }

  /// Nothing without a [cashBook]. [account] and [sourceId] are those of the payment, which is in the table [source].
  Future<void> write(
    Transaction txn, {
    required String account,
    required String source,
    required String sourceId,
    required String? cashBook,
    required EntryType type,
    required double amount,
    required String note,
    required DateTime at,
  }) async {
    if (cashBook == null) return;
    // The link to a line that was deleted there goes, so that putting that line back does not count the money twice.
    await txn.update('cash_book_links', _gone, where: _live, whereArgs: [source, sourceId]);
    final line = await ledger.addEntry(accountId: cashBook, type: type, amount: amount, note: note, occurredAt: at, txn: txn);
    final now = isoNow();
    await txn.insert('cash_book_links', {
      'id': LedgerRepository.newId(),
      'account_id': account,
      'source': source,
      'source_id': sourceId,
      'entry_id': line.id,
      'created_at': now,
      'updated_at': now,
    });
  }

  /// Takes the line away with its payment. One in a cash book not on this device, or that this person can only view, stays.
  Future<void> takeBack(Transaction txn, String source, String sourceId, {required Set<String> cashBooks}) async {
    for (final line in await _lines(txn, source, sourceId, cashBooks)) {
      await ledger.deleteEntry(line, txn: txn);
    }
    await txn.update('cash_book_links', _gone, where: _live, whereArgs: [source, sourceId]);
  }

  /// The line follows a payment that was changed, in what was changed.
  Future<void> follow(
    Transaction txn,
    String source,
    String sourceId, {
    required Set<String> cashBooks,
    double? amount,
    String? note,
    DateTime? at,
  }) async {
    for (final line in await _lines(txn, source, sourceId, cashBooks)) {
      await ledger.updateEntry(line.copyWith(amount: amount, note: note, occurredAt: at), txn: txn);
    }
  }

  Future<List<Entry>> _lines(Transaction txn, String source, String sourceId, Set<String> cashBooks) async => [
    for (final r in await txn.rawQuery(
      'SELECT * FROM entries WHERE deleted_at IS NULL AND id IN (SELECT entry_id FROM cash_book_links WHERE $_live)',
      [source, sourceId],
    ))
      if (cashBooks.contains(r['account_id'])) Entry.fromRow(r),
  ];

  /// The cash book the line of a payment is in, empty when that is not on this device; null when it has none that is still there.
  Future<String?> bookOf(Transaction txn, String source, String sourceId) async {
    final rows = await txn.rawQuery(
      '''SELECT COALESCE(e.account_id, '') AS book FROM (SELECT entry_id FROM cash_book_links WHERE $_live) l
         LEFT JOIN entries e ON e.id = l.entry_id LEFT JOIN accounts a ON a.id = e.account_id
         WHERE e.id IS NULL OR (e.deleted_at IS NULL AND a.deleted_at IS NULL)''',
      [source, sourceId],
    );
    return rows.isEmpty ? null : rows.first['book'] as String;
  }

  /// The line of each payment of an account, by the payment's id.
  Future<Map<String, String>> of(String accountId) async => {
    for (final r in await ledger.db.query(
      'cash_book_links',
      columns: ['source_id', 'entry_id'],
      where: 'account_id = ? AND deleted_at IS NULL',
      whereArgs: [accountId],
      orderBy: 'created_at',
    ))
      r['source_id'] as String: r['entry_id'] as String,
  };

  /// Where the payment made last was written too; null when it was not. [key] is the column a link names, and [only] leaves rows out.
  Future<String?> lastCashBook(String accountId, String source, {String key = 'id', String only = '1 = 1'}) async {
    final last = await ledger.db.rawQuery(
      '''SELECT e.account_id FROM (
           SELECT $key AS source_id, created_at FROM $source WHERE account_id = ? AND deleted_at IS NULL AND $only
           ORDER BY created_at DESC LIMIT 1
         ) p
         LEFT JOIN cash_book_links l ON l.source_id = p.source_id AND l.source = ? AND l.deleted_at IS NULL
         LEFT JOIN entries e ON e.id = l.entry_id
         ORDER BY l.created_at DESC LIMIT 1''',
      [accountId, source],
    );
    return last.isEmpty ? null : last.first['account_id'] as String?;
  }
}
