import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/data/backup/backup_file.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/category_repository.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/data/repositories/restore_repository.dart';
import 'package:cash_flow/services/backups.dart';
import 'package:cash_flow/services/report.dart';
import 'package:cash_flow/state/analytics.dart';
import 'package:cash_flow/state/entry_memory.dart';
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
  late Account home;
  final day = DateTime(2026, 12, 20, 9);

  Future<void> open() async {
    final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
    final settings = SettingsController(await SharedPreferences.getInstance());
    repo = LedgerRepository(db, Actor(settings.userId, 'Ali'));
    ledger = LedgerController(repo, settings);
    await ledger.load();
  }

  Future<Entry> add(double amount, String note, {String? category, int days = 0}) => ledger.addEntry(
    type: EntryType.cashOut,
    amount: amount,
    note: note,
    at: day.add(Duration(days: days)),
    category: category == null ? null : ledger.categories.singleWhere((c) => c.name == category),
  );
  CashCategory named(String name) => ledger.categories.singleWhere((c) => c.name == name);
  List<(String, double, int)> spent() => [
    for (final s in Analytics.topSpending(ledger.allEntries, categories: ledger.filed)) (s.name, s.total, s.count),
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dir = Directory.systemTemp.createTempSync('cash_flow_categories');
    await open();
    home = ledger.current!;
  });

  tearDown(() async {
    await repo.db.close();
    dir.deleteSync(recursive: true);
  });

  test('a database from before categories upgrades with every row as it was', () async {
    await add(120, 'Milk');
    final before = await repo.dump()
      ..removeWhere((t, _) => AppDatabase.cashTables.contains(t));
    for (final t in [...AppDatabase.cashTables, 'pay_details', 'cash_book_links']) {
      await repo.db.execute('DROP TABLE $t');
    }
    await repo.db.delete('sync_outbox');
    await repo.db.setVersion(22);
    await repo.db.close();

    await open();
    expect(await repo.db.getVersion(), AppDatabase.version);
    expect(await repo.dump(), {...before, for (final t in AppDatabase.cashTables) t: isEmpty});
    expect(await repo.db.query('sync_outbox'), isEmpty, reason: 'nothing new to upload for old data');
  });

  test('a category writes its own row and nothing else, and the book gets its starter list with the first one', () async {
    final milk = await add(120, 'Milk');
    expect(ledger.categories, hasLength(12));
    expect(await repo.db.query('cash_categories'), isEmpty);
    expect(await repo.isEmpty(home.id), isFalse);
    Future<List<Object>> untouched() async => [await repo.db.query('entries'), await repo.db.query('entry_changes')];
    final before = await untouched();

    await ledger.setCategory(milk, named('Food'));
    await ledger.setCategory(milk, named('Family'));
    expect(ledger.filed[milk.id]!.name, 'Family');
    expect(await repo.db.query('cash_entry_categories'), hasLength(1));
    expect(await repo.db.query('cash_categories'), hasLength(12));
    await ledger.setCategory(milk, null);
    expect(ledger.filed, isEmpty);
    expect(await untouched(), before);

    // As the functions of migrations 0021 and 0031 make them.
    const id = '11111111-1111-4111-8111-111111111111';
    expect(CategoryRepository.rowId(id), '8b0e58d0-feb3-5230-ad8d-a8762d5dc898');
    expect(CategoryRepository.starterId(id, ' food'), CategoryRepository.starterId(id, 'Food'));
  });

  test('a list alone leaves an account empty, and one that was cleared does not start again', () async {
    await ledger.changeCategory(named('Food'), name: 'Kitchen', icon: 'groceries');
    expect((named('Kitchen').icon, ledger.categories.length), ('groceries', 12));
    expect(await repo.isEmpty(home.id), isTrue);
    for (final c in [...ledger.categories]) {
      await ledger.removeCategory(c);
    }
    expect(ledger.categories, isEmpty);
  });

  test('spending is one line for a category, and by note without one', () async {
    final milk = await add(120, 'Milk');
    final more = await add(250, 'milk 2 litres');
    final bus = await add(60, 'Bus');
    expect(spent(), [('milk 2 litres', 250, 1), ('Milk', 120, 1), ('Bus', 60, 1)]);
    expect(Analytics.anyFiled(ledger.allEntries, ledger.filed), isFalse);

    await ledger.setCategory(milk, named('Food'));
    await ledger.setCategory(more, named('Food'));
    expect(spent(), [('Food', 370, 2), ('Bus', 60, 1)]);
    expect(Analytics.anyFiled(ledger.allEntries, ledger.filed), isTrue);
    expect(Analytics.anyFiled([bus], ledger.filed), isFalse);

    // The same name in another book is the same line.
    final second = await ledger.createAccount('Flat');
    await ledger.selectAccount(second);
    await add(30, 'Eggs', category: 'Food');
    final all = Analytics.topSpending(await repo.entries(), categories: await CategoryRepository(repo).byEntry());
    expect([for (final s in all) (s.name, s.total)], [('Food', 400), ('Bus', 60)]);

    await ledger.selectAccount(home);
    await ledger.deleteEntry(more);
    expect(spent(), [('Food', 120, 1), ('Bus', 60, 1)]);
    await ledger.restoreEntry(more);
    expect(spent().first, ('Food', 370, 2));
    await ledger.removeCategory(named('Food'));
    expect(spent(), [('milk 2 litres', 250, 1), ('Milk', 120, 1), ('Bus', 60, 1)]);
  });

  test('a note brings the category last saved with it', () async {
    String? last(String note) => EntryMemory.of(ledger.allEntries, categories: ledger.filed).category(note);
    await add(120, 'Milk', category: 'Food', days: 5);
    expect((last('milk '), last('Milk 2')), (named('Food').id, null));
    await add(130, 'Milk', days: 6);
    expect(last('Milk'), named('Food').id);
    // Saved later, for an earlier day.
    await add(140, 'milk', category: 'Family', days: 1);
    expect(last('Milk'), named('Family').id);
    await ledger.removeCategory(named('Family'));
    expect(last('Milk'), named('Food').id);
  });

  test('the CSV file has a column for categories only when an entry in it has one', () async {
    await add(120, 'Milk');
    ReportSection section() => ReportSection('Home', ledger.allEntries, categories: ledger.filed);
    final before = reportCsv([section()]);
    expect(before, startsWith('Account,Date,Time,Type,Amount,Notes\n'));
    final bus = await add(60, 'Bus', category: 'Transport', days: 1);
    final lines = reportCsv([section()]).trim().split('\n');
    expect(lines.first, 'Account,Date,Time,Type,Amount,Notes,Category');
    expect([lines[1], lines[2]], [endsWith('"Milk",""'), endsWith('"Bus","Transport"')]);
    await ledger.deleteEntry(bus);
    expect(reportCsv([section()]), before);
  });

  test('a backup brings categories back, and one from before them takes none away', () async {
    Future<BackupFile> file(BackupData data) async =>
        readBackupFile(utf8.decode(await writeBackupFile(data, DateTime.now(), backupMaker(ledger.settings))));
    final milk = await add(120, 'Milk');
    final none = await file(await repo.dump());
    await ledger.setCategory(milk, named('Food'));
    final old = await file(await repo.dump()..removeWhere((t, _) => AppDatabase.cashTables.contains(t)));
    final food = await file(await repo.dump());
    await ledger.setCategory(milk, named('Family'));
    await add(60, 'Bus', category: 'Transport');

    final restore = RestoreRepository(repo);
    Future<AccountLook> look(BackupFile from) async => (await restore.look(from)).singleWhere((a) => a.id == home.id);
    Future<List<String?>> after(BackupFile from) async {
      await restore.write(from, {home.id});
      await ledger.reload();
      return [for (final e in ledger.allEntries) ledger.filed[e.id]?.name];
    }

    final now = await look(food);
    expect((now.file.records, now.here!.records, now.gone, now.changed), (1, 2, 1, 0), reason: 'only entries are counted');
    expect(await after(old), ['Family']);
    expect((await look(old)).state, AccountState.same);
    expect(await after(food), ['Food']);
    expect(await after(none), [null]);
    expect(ledger.categories, hasLength(12), reason: 'the book had no list of its own yet, so there is none to go back to');
    expect(await after(food), ['Food']);
    await ledger.createAccount('Other');
    await ledger.deleteAccount(home);
    expect(await after(old), isEmpty, reason: 'another account is open');
    await ledger.selectAccount(ledger.accounts.singleWhere((a) => a.id == home.id));
    expect(ledger.filed[milk.id]!.name, 'Food', reason: 'it was deleted together with the account');
  });
}
