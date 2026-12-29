import 'dart:io';

import 'package:cash_flow/core/config/brand.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late LedgerController ledger;
  late Account mine, shared;
  final at = DateTime(2026, 12, 1, 9);

  Future<void> role(AccountRole r) async {
    await ledger.repo.db.update('accounts', {'role': r.name, 'is_shared': 1}, where: 'id = ?', whereArgs: [shared.id]);
  }

  Future<List<Object>> written() async => [
    for (final table in ['entries', 'entry_changes', 'sync_outbox']) await ledger.repo.db.query(table, orderBy: 'rowid'),
  ];

  Future<Entry> add(double amount) => ledger.addEntry(type: EntryType.cashOut, amount: amount, note: 'Rice', at: at);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController(await SharedPreferences.getInstance());
    final db = await AppDatabase.openWith(databaseFactoryFfi, inMemoryDatabasePath);
    ledger = LedgerController(LedgerRepository(db, const Actor('user-1', 'Ali')), settings);
    await ledger.load();
    mine = ledger.current!;
    shared = await ledger.createAccount('Family');
    await ledger.selectAccount(shared);
  });

  tearDown(() => ledger.repo.db.close());

  test('someone who can only view writes nothing, even when the role changed after the form was opened', () async {
    final e = await add(250);
    await ledger.transfer(from: mine, to: shared, amount: 100, at: at);
    final halves = [
      for (final a in [mine, shared]) (await ledger.repo.entries(accountId: a.id)).firstWhere((e) => e.transferId != null),
    ];
    // Not loaded again: the controller still holds the role of before.
    await role(AccountRole.viewer);
    final before = await written();

    final refused = throwsA(isA<ViewOnly>());
    await expectLater(add(75), refused);
    await expectLater(ledger.updateEntry(e.copyWith(amount: 900)), refused);
    await expectLater(ledger.deleteEntry(e), refused);
    // A transfer of 500 out of an account that can be edited, and the other way.
    await expectLater(ledger.transfer(from: mine, to: shared, amount: 500, at: at), refused);
    await expectLater(ledger.transfer(from: shared, to: mine, amount: 500, at: at), refused);
    // Either half of a transfer changes the other one too.
    for (final half in halves) {
      await expectLater(ledger.updateEntry(half.copyWith(amount: 900)), refused);
      await expectLater(ledger.deleteEntry(half), refused);
    }
    expect(await written(), before);
  });

  test('nothing is written for an account a sync took away while its form was open', () async {
    final e = await add(250);
    await ledger.repo.db.delete('entries', where: 'account_id = ?', whereArgs: [shared.id]);
    await ledger.repo.db.delete('accounts', where: 'id = ?', whereArgs: [shared.id]);
    final before = await written();
    final refused = throwsA(isA<ViewOnly>().having((v) => v.gone, 'gone', true));
    await expectLater(ledger.updateEntry(e.copyWith(amount: 900)), refused);
    await expectLater(ledger.transfer(from: mine, to: shared, amount: 500, at: at), refused);
    expect(await written(), before);
  });

  test('an owner and an editor save as before', () async {
    for (final r in [AccountRole.owner, AccountRole.editor]) {
      await role(r);
      final e = await add(250);
      await ledger.updateEntry(e.copyWith(amount: 300));
      expect((await ledger.repo.entry(e.id))!.amount, 300);
      await ledger.deleteEntry(e);
      expect(ledger.allEntries.where((x) => x.id == e.id), isEmpty);
      await ledger.transfer(from: mine, to: shared, amount: 500, at: at);
    }
    expect(ledger.allEntries.map((e) => e.signed), [500, 500]);
    expect((await ledger.repo.entries(accountId: mine.id)).map((e) => e.signed), [-500, -500]);
  });

  test('the version shown is the one in pubspec.yaml', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(line.split(':').last.trim().split('+').first, appVersion);
  });
}
