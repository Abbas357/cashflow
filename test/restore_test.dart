import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/data/backup/backup_file.dart';
import 'package:cash_flow/data/backup/backup_saver_io.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/data/repositories/restore_repository.dart';
import 'package:cash_flow/services/backups.dart';
import 'package:cash_flow/services/restore.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory folder;
  late LedgerController old, phone;

  Future<LedgerController> device(String name) async {
    SharedPreferences.setMockInitialValues({'profile_name': name});
    final settings = SettingsController(await SharedPreferences.getInstance());
    final db = await AppDatabase.openWith(databaseFactoryFfi, '${folder.path}/$name.db');
    final ledger = LedgerController(LedgerRepository(db, Actor(settings.userId, name)), settings);
    await ledger.load();
    return ledger;
  }

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('cash_flow_restore');
    Backups.instance = Backups(FolderSaver(() async => Directory('${folder.path}/backups')));
    old = await device('Old');
    phone = await device('New');
  });

  tearDown(() async {
    await old.repo.db.close();
    await phone.repo.db.close();
    folder.deleteSync(recursive: true);
  });

  Future<Entry> add(LedgerController l, String account, num amount, {String note = ''}) => l.repo.addEntry(
    accountId: account,
    type: amount < 0 ? EntryType.cashOut : EntryType.cashIn,
    amount: amount.abs().toDouble(),
    note: note,
    occurredAt: DateTime(2026, 12, 3, 9, 12),
  );

  /// As a file on its way to another phone.
  Future<BackupFile> file(LedgerController l, {bool released = false}) async {
    final maker = released ? const BackupMaker() : backupMaker(l.settings);
    return readBackupFile(utf8.decode(await writeBackupFile(await l.repo.dump(), DateTime.now(), maker)));
  }

  /// The rows of a dump, without those of the [but] accounts.
  Map<String, List<Object?>> rows(BackupData data, {Set<String> but = const {}}) => {
    for (final MapEntry(key: table, value: list) in data.entries)
      table: [for (final r in list) if (!but.contains(r[table == 'accounts' ? 'id' : 'account_id'])) r],
  };

  Future<double> balance(LedgerController l, String account) async => Totals.of(await l.repo.entries(accountId: account)).balance;

  Future<int> count(String sql, [List<Object?>? args]) async => (await phone.repo.db.rawQuery(sql, args)).first.values.first as int;

  AccountLook of(List<AccountLook> all, String id) => all.singleWhere((a) => a.id == id);

  /// A cash book with a history, one shared by somebody else, and a shop.
  Future<(Account, Account, Account)> books() async {
    final flat = await old.repo.createAccount('Flat');
    final milk = await add(old, flat.id, -200, note: 'Milk');
    await old.repo.updateEntry(milk.copyWith(amount: 250));
    await old.repo.deleteEntry(await add(old, flat.id, 90));
    await add(old, flat.id, 1000);
    final office = await old.repo.createAccount('Office');
    await add(old, office.id, 70);
    await old.repo.db.update('accounts', {'role': 'editor', 'owner_id': 'boss'}, where: 'id = ?', whereArgs: [office.id]);
    final shop = await old.repo.createAccount('Shop', type: AccountType.shop);
    final now = isoNow();
    await old.repo.db.insert('shop_payments', {
      'id': 'pay-1', 'account_id': shop.id, 'person_id': 'p-1', 'type': 'in', 'amount': 40.0, 'occurred_at': now, //
      'created_by': old.repo.actor.id, 'created_at': now, 'updated_at': now,
    });
    return (flat, office, shop);
  }

  for (final base in [false, true]) {
    test('a file of the released app${base ? ' from before account types' : ''} restores onto a new phone', () async {
      final (flat, office, shop) = await books();
      var from = await file(old, released: true);
      if (base) from = BackupFile(from.at, from.maker, {for (final t in AppDatabase.baseTables) t: from.data[t]!});
      final restore = Restore(phone, null, from);
      final look = await restore.look();
      expect((of(look, flat.id).file.records, of(look, flat.id).file.balance), (2, 750.0));
      expect({for (final a in look) a.name: a.canRestore}, {'Personal': true, 'Flat': true, 'Office': false, 'Shop': true});

      await restore.run({flat.id, shop.id}, seen: await restore.look(), settingsToo: false);
      final (was, is_) = (old.repo.actor.id, phone.repo.actor.id);
      final wanted = jsonDecode(jsonEncode(from.data).replaceAll(was, is_)) as Map<String, dynamic>;
      final kept = await phone.repo.dump();
      for (final MapEntry(key: table, value: list) in wanted.entries) {
        final id = table == 'accounts' ? 'id' : 'account_id';
        expect(
          [for (final r in kept[table]!) if ({flat.id, shop.id}.contains(r[id])) r],
          unorderedEquals([for (final r in list as List) if ({flat.id, shop.id}.contains((r as Map)[id])) r]),
          reason: table,
        );
      }
      expect(await count('SELECT COUNT(*) FROM entry_changes WHERE account_id = ?', [flat.id]), 5);
      expect(phone.nameOf(office.id), isNull);
    });
  }

  test('every column that names a person is one that moves', () async {
    for (final table in AppDatabase.syncedTables) {
      final columns = [
        for (final c in await phone.repo.db.rawQuery('PRAGMA table_info($table)'))
          if (RegExp(r'(ed_by|^owner_id|^user_id)$').hasMatch(c['name'] as String)) c['name'],
      ];
      expect(LedgerRepository.personColumns[table] ?? const [], columns, reason: table);
    }
  });

  group('an account that was changed since', () {
    late Account flat, second, shop;
    late BackupFile then;
    late Map<String, List<Object?>> others;

    setUp(() async {
      flat = await phone.repo.createAccount('Flat');
      second = await phone.repo.createAccount('Second');
      shop = await phone.repo.createAccount('Shop', type: AccountType.shop);
      await add(phone, second.id, 5);
      final first = await add(phone, flat.id, 12_400, note: 'Salary');
      for (var i = 0; i < 212; i++) {
        await add(phone, flat.id, i.isEven ? 1 : -1);
      }
      final gone = await add(phone, flat.id, 100, note: 'Bonus');
      then = await file(phone);
      await phone.repo.updateEntry(first.copyWith(amount: 9_318, note: 'Pay'));
      for (var i = 0; i < 38; i++) {
        await add(phone, flat.id, i.isEven ? -1 : 0.1);
      }
      await phone.repo.deleteEntry(gone);
      await phone.repo.db.delete('sync_outbox');
      await phone.reload();
      others = rows(await phone.repo.dump(), but: {flat.id});
    });

    test('goes back to the backup, and Undo brings the newer one', () async {
      final before = await balance(phone, flat.id);
      final restore = Restore(phone, null, then);
      final look = of(await restore.look(), flat.id);
      expect((look.state, look.file.records, look.file.balance), (AccountState.newer, 214, 12_500.0));
      expect((look.here!.records, look.here!.balance, look.gone, look.changed, look.back), (251, before, 38, 1, 1));
      expect(of(await restore.look(), second.id).state, AccountState.same);
      expect(await count('SELECT COUNT(*) FROM sync_outbox'), 0, reason: 'a look writes nothing');

      final undo = await restore.run({flat.id}, seen: await restore.look(), settingsToo: false);
      expect(await balance(phone, flat.id), 12_500);
      expect(await phone.repo.deletedEntries(flat.id, since: DateTime(2026)), hasLength(38));
      expect(rows(await phone.repo.dump(), but: {flat.id}), others);
      expect(of(await restore.look(), flat.id).state, AccountState.same);
      expect(await count("SELECT COUNT(*) FROM sync_outbox WHERE tbl = 'entries'"), 40);
      expect(await count("SELECT COUNT(*) FROM sync_outbox WHERE tbl = 'account_members'"), 0);
      final salary = (await phone.repo.entries(accountId: flat.id)).singleWhere((e) => e.note == 'Salary');
      expect([for (final c in await phone.repo.historyOf(salary.id)) c.action], everyElement(isNot(ChangeAction.deleted)));
      expect((await phone.repo.historyOf(salary.id)).length, 3);
      expect([for (final b in await Backups.instance.list()) b.kind], [BackupKind.restore]);

      await add(phone, flat.id, 1000, note: 'Written after the restore');
      await undo();
      expect(await balance(phone, flat.id), before + 1000);
      expect((await phone.repo.entries(accountId: flat.id)).length, 252);
      expect(rows(await phone.repo.dump(), but: {flat.id}), others);
    });

    test('stays as it is when one row cannot be written', () async {
      then.data['entries']!.last['note'] = null;
      final before = await phone.repo.dump();
      final restore = Restore(phone, null, then);
      final seen = await restore.look();
      await expectLater(restore.run({flat.id, second.id}, seen: seen, settingsToo: true), throwsA(isA<DatabaseException>()));
      expect(await phone.repo.dump(), before);
      expect(await count('SELECT COUNT(*) FROM sync_outbox'), 0);
    });

    test('stays as it is when something was written after the look', () async {
      final restore = Restore(phone, null, then);
      final seen = await restore.look();
      await add(phone, second.id, 5);
      await add(phone, flat.id, 5, note: 'Came with a sync');
      final before = await phone.repo.dump();
      await expectLater(restore.run({flat.id}, seen: seen, settingsToo: false), throwsA(isA<BooksChanged>()));
      expect(await phone.repo.dump(), before);
      await restore.run({flat.id}, seen: await restore.look(), settingsToo: false);
      expect(await balance(phone, flat.id), 12_500);
    });

    test('comes back after it was deleted', () async {
      for (final id in [flat.id, shop.id]) {
        await phone.deleteAccount(phone.accounts.firstWhere((a) => a.id == id));
      }
      final restore = Restore(phone, null, then);
      expect(of(await restore.look(), flat.id).state, AccountState.deleted);
      final undo = await restore.run({flat.id, shop.id}, seen: await restore.look(), settingsToo: false);
      expect(await balance(phone, flat.id), 12_500);
      expect(phone.accounts.firstWhere((a) => a.id == shop.id).type, AccountType.shop);
      await undo();
      expect([phone.nameOf(flat.id), phone.nameOf(shop.id)], [null, null]);
    });

    test('takes the other half of a transfer along, and nothing else of that account', () async {
      final [from, to] = [for (final id in [flat.id, second.id]) phone.accounts.firstWhere((a) => a.id == id)];
      await phone.repo.transfer(from: from, to: to, amount: 300, at: DateTime(2026, 12, 4));
      final with300 = await file(phone);
      await phone.repo.deleteEntry((await phone.repo.entries(accountId: flat.id)).singleWhere((e) => e.transferId != null));
      await add(phone, second.id, 7);
      await phone.reload();
      final restore = Restore(phone, null, with300);
      expect(of(await restore.look(), flat.id).alongside, {second.id: (name: 'Second', transfers: 1, viewOnly: false)});
      final undo = await restore.run({flat.id}, seen: await restore.look(), settingsToo: false);
      expect(await balance(phone, second.id), 312);
      await undo();
      expect(await balance(phone, second.id), 12);
    });
  });

  test('Undo of an account that was not here leaves nothing of it', () async {
    final (flat, _, shop) = await books();
    final before = await phone.repo.dump();
    final restore = Restore(phone, null, await file(old));
    final undo = await restore.run({flat.id, shop.id}, seen: await restore.look(), settingsToo: true);
    expect(phone.settings.name, 'Old');
    expect(phone.current!.id, flat.id, reason: 'the empty book of a new phone hides it');
    await undo();
    expect(await phone.repo.dump(), before);
    expect(await count("SELECT COUNT(*) FROM sync_outbox WHERE tbl IN ('entries', 'shop_payments', 'entry_changes')"), 0);
    expect(phone.settings.name, 'New');
  });

  test('a file of a newer app, or of another Google account, is refused', () async {
    final data = await old.repo.dump();
    Restore with_(BackupMaker maker) => Restore(phone, null, BackupFile(DateTime.now(), maker, data));
    final before = await phone.repo.dump();
    final newer = with_(const BackupMaker(dbVersion: AppDatabase.version + 1));
    expect(newer.refusal, RestoreRefusal.newer);
    await expectLater(newer.run({data['accounts']!.first['id'] as String}, seen: const [], settingsToo: true), throwsStateError);
    expect(await phone.repo.dump(), before);

    const theirs = BackupMaker(dbVersion: AppDatabase.version, userId: 'google-1', signedIn: true);
    expect(with_(theirs).refusal, isNull);
    await phone.settings.setCloudUser('google-2');
    expect(with_(theirs).refusal, RestoreRefusal.otherAccount);
    await phone.settings.setCloudUser('google-1');
    expect(with_(theirs).refusal, isNull);
    expect(with_(const BackupMaker(userId: 'an-install')).refusal, isNull);
  });

  test('a file holds the listed settings and nothing else', () async {
    await old.settings.setProfile(name: 'Ali', address: 'Peshawar', phone: '0300');
    await old.settings.setCurrencyCode('INR');
    await old.settings.setDecimals(2);
    await old.settings.setWeekStart(DateTime.sunday);
    await old.settings.setCloudUser('google-1');
    final maker = (await file(old)).maker;
    expect((maker.dbVersion, maker.userId, maker.signedIn), (AppDatabase.version, 'google-1', true));
    expect(maker.settings, {
      'currency': 'INR', 'symbol': '₹', 'grouping': old.settings.grouping.name, 'decimals': 2, 'week_start': 7, //
      'name': 'Ali', 'address': 'Peshawar', 'phone': '0300', 'theme': 'system',
    });
    await phone.settings.takeFromBackup({...maker.settings!, 'theme': 'neon', 'cloud_user_id': 'google-1'});
    expect(phone.settings.forBackup, maker.settings);
    expect(phone.settings.cloudUserId, isNull);
  });
}
