import 'dart:io';

import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/services/receipt.dart';
import 'package:cash_flow/state/how_to_pay.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;
  late LedgerRepository repo;
  late LedgerController ledger;
  const pay = PayDetails(details: 'Meezan Bank, Ali Traders\nPK36 MEZN 0000 0012 3456 7890', code: ' 000201 علی ٹریڈرز é\n6304A1B2 ');

  Future<void> open() async {
    final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
    final settings = SettingsController(await SharedPreferences.getInstance());
    repo = LedgerRepository(db, Actor(settings.userId, 'Ali'));
    ledger = LedgerController(repo, settings);
    await ledger.load();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({'currency': 'Rs', 'currency_code': 'PKR'});
    dir = Directory.systemTemp.createTempSync('cash_flow_pay');
    await open();
  });

  tearDown(() async {
    await repo.db.close();
    dir.deleteSync(recursive: true);
  });

  test('the text of a code comes back letter for letter, and a backup brings it back', () async {
    final shop = await ledger.createAccount('Shop', type: AccountType.shop);
    final home = ledger.accounts.firstWhere((a) => a.id != shop.id);
    final none = await repo.dump();
    await ledger.setPay(shop, pay);
    expect(ledger.payOf(shop.id), pay);
    expect(ledger.payOf(home.id), isNull);
    expect((await repo.db.query('pay_details')).single['id'], shop.id);
    expect((await repo.db.query('sync_outbox', where: "tbl = 'pay_details'")).single['row_id'], shop.id);

    final all = await repo.dump();
    await repo.restore(none..remove('pay_details'));
    await ledger.load();
    expect(ledger.payOf(shop.id), isNull);
    await repo.restore(all);
    await ledger.load();
    expect(ledger.payOf(shop.id)!.code.codeUnits, pay.code.codeUnits);

    await ledger.setPay(shop, const PayDetails());
    expect(ledger.payOf(shop.id), isNull);
  });

  test('only the owner can save them', () async {
    final shop = await ledger.createAccount('Shop', type: AccountType.shop);
    await ledger.setPay(shop, pay);
    for (final role in ['editor', 'viewer']) {
      await repo.db.update('accounts', {'role': role}, where: 'id = ?', whereArgs: [shop.id]);
      await ledger.load();
      await expectLater(ledger.setPay(shop, const PayDetails(details: 'Another bank')), throwsA(isA<ViewOnly>()));
      expect(ledger.payOf(shop.id), pay, reason: role);
    }
  });

  test('a database from before them upgrades with every row as it was', () async {
    final before = await repo.dump()
      ..remove('pay_details');
    for (final t in ['pay_details', 'cash_book_links']) {
      await repo.db.execute('DROP TABLE $t');
    }
    await repo.db.delete('sync_outbox');
    await repo.db.setVersion(23);
    await repo.db.close();

    await open();
    expect(await repo.db.getVersion(), AppDatabase.version);
    expect(await repo.dump(), {...before, 'pay_details': isEmpty});
    expect(await repo.db.query('sync_outbox'), isEmpty, reason: 'nothing new to upload for old data');
  });

  test('a message gets the lines once, and a receipt only while something is owed', () {
    const ask = 'Hello Ahmed, 8,000 is left on INV-4.';
    expect(withHowToPay(ask, null), ask);
    expect(withHowToPay(ask, const PayDetails(code: 'a code')), ask);
    expect(withHowToPay(ask, pay), '$ask\n\nHow to pay:\n${pay.details}');

    MoneyReceipt receipt(double left, [PayDetails? pay]) => MoneyReceipt(
      title: 'Receipt',
      number: 'R-1',
      date: DateTime(2027),
      issuer: 'Ali Traders',
      payer: 'Ahmed',
      lines: const [('INV-4', 4000)],
      amount: 4000,
      outstanding: left,
      pay: pay,
    );
    expect(receipt(8000, pay).howToPay, pay);
    expect(receipt(8000, pay).text, '${receipt(8000).text}\n\nHow to pay:\n${pay.details}');
    expect(receipt(0, pay).howToPay, isNull);
    expect(receipt(0, pay).text, receipt(0).text);
  });
}
