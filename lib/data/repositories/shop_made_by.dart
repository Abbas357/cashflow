import 'ledger_repository.dart';

/// Apart from ShopRepository, so that the entry page does not put the whole Shop in the first download of the web.
enum ShopMadeBy { sale, giveBack, payment, purchase }

/// What in the shop wrote the cash book line [entryId], with the number of its sale, or null when someone typed it.
Future<(ShopMadeBy, int)?> shopMadeBy(LedgerRepository ledger, String entryId) async {
  final db = ledger.db;
  final sale = await db.query('shop_sales', columns: ['number'], where: 'entry_id = ?', whereArgs: [entryId]);
  if (sale.isNotEmpty) return (ShopMadeBy.sale, (sale.first['number'] as num).toInt());
  final back = await db.rawQuery(
    'SELECT s.number FROM shop_stock_moves m JOIN shop_sales s ON s.id = m.sale_id WHERE m.entry_id = ? LIMIT 1',
    [entryId],
  );
  if (back.isNotEmpty) return (ShopMadeBy.giveBack, (back.first['number'] as num).toInt());
  if ((await db.query('shop_payments', columns: ['id'], where: 'entry_id = ?', whereArgs: [entryId])).isNotEmpty) {
    return (ShopMadeBy.payment, 0);
  }
  if ((await db.query('shop_purchases', columns: ['id'], where: 'entry_id = ?', whereArgs: [entryId])).isNotEmpty) {
    return (ShopMadeBy.purchase, 0);
  }
  return null;
}
