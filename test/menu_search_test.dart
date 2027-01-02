import 'dart:io';

import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/invoice_repository.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test('the search of the menu finds entries, people and invoices in every live account, each as it may be typed', () async {
    final dir = Directory.systemTemp.createTempSync('cash_flow_find');
    final repo = LedgerRepository(await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db'), const Actor('me', 'Ali'));
    addTearDown(() async {
      await repo.db.close();
      dir.deleteSync(recursive: true);
    });
    final home = await repo.createAccount('Home');
    final shop = await repo.createAccount('Shop', type: AccountType.shop);
    final old = await repo.createAccount('Old');
    final bills = await repo.createAccount('Sales', type: AccountType.invoices);
    Future<void> entry(Account a, double amount, String note, int day) =>
        repo.addEntry(accountId: a.id, type: EntryType.cashOut, amount: amount, note: note, occurredAt: DateTime(2026, 10, day));
    await entry(home, 1250, 'Milk 50% off', 1);
    await entry(shop, 12.5, 'Milk for tea', 3);
    await entry(home, 700, '', 2);
    await entry(old, 90, 'Milk', 4);
    await repo.deleteAccount(old.id);
    final ahmed = await repo.addPerson(accountId: bills.id, name: 'Ahmed Ali', phone: '+92 300-1234567');
    await repo.db.insert('invoices', {
      'id': LedgerRepository.newId(),
      'account_id': bills.id,
      'person_id': ahmed.id,
      'prefix': 'INV-',
      'number': 14,
      'issued_on': '2026-10-01',
      'due_on': '2026-10-01',
      'created_by': 'me',
      'created_at': isoNow(),
      'updated_at': isoNow(),
    });
    expect((await InvoiceRepository(repo).invoices(bills.id)).single.numberText, 'INV-14');

    Future<List<String>> notes(String q) async => [for (final e in (await repo.find(q)).entries) e.note];
    expect(await notes('milk'), ['Milk for tea', 'Milk 50% off'], reason: 'the newest first, and none of a deleted account');
    expect(await notes('50%'), ['Milk 50% off']);
    expect(await notes('1,250'), ['Milk 50% off']);
    expect(await notes('12.50'), ['Milk for tea']);
    expect(await notes('700'), ['']);
    expect(await notes('m'), isEmpty);

    for (final q in ['ahmed', '0300 1234567', '3001234', '+92300', '+92 300 1234567']) {
      expect((await repo.find(q)).people.map((p) => p.id), [ahmed.id], reason: q);
    }
    final sara = await repo.addPerson(accountId: home.id, name: 'Sara', phone: '0321 7654321');
    for (final q in ['+92 321 7654321', '0321 765', '7654321']) {
      expect((await repo.find(q)).people.map((p) => p.id), [sara.id], reason: q);
    }
    for (final q in ['inv-14', 'ali']) {
      expect((await repo.find(q)).invoices.map((i) => (i.number, i.customer, i.accountId)), [('INV-14', 'Ahmed Ali', bills.id)], reason: q);
    }
  });
}
