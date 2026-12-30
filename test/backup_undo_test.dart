import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/core/utils/formatters.dart';
import 'package:cash_flow/data/backup/backup_file.dart';
import 'package:cash_flow/data/backup/backup_saver_io.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/services/backups.dart';
import 'package:cash_flow/services/cloud_sync.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/ui/settings/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Signed in, with the server's part replaced.
class _Cloud extends CloudSync {
  _Cloud(super.ledger, super.settings);

  @override
  Future<void> deleteFromCloud() async {}
}

class _StuckSaver extends FolderSaver {
  final bool Function() stuck;

  const _StuckSaver(super._folder, this.stuck);

  @override
  Future<void> deleteAll() => stuck() ? throw const FileSystemException('in use') : super.deleteAll();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory folder;
  late Backups backups;
  late SettingsController settings;
  late LedgerController ledger;
  LedgerRepository repo() => ledger.repo;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'http://localhost:1',
      publishableKey: 'test',
      authOptions: const FlutterAuthClientOptions(localStorage: EmptyLocalStorage(), detectSessionInUri: false),
    );
  });

  Future<void> prepare() async {
    folder = Directory.systemTemp.createTempSync('cash_flow_backups');
    backups = Backups.instance = Backups(FolderSaver(() async => Directory('${folder.path}/backups')));
    SharedPreferences.setMockInitialValues({'profile_name': 'Ali'});
    settings = SettingsController(await SharedPreferences.getInstance());
    final db = await AppDatabase.openWith(databaseFactoryFfi, inMemoryDatabasePath);
    ledger = LedgerController(LedgerRepository(db, Actor(settings.userId, settings.displayName)), settings);
    await ledger.load();
  }

  Future<void> cleanUp() async {
    await repo().db.close();
    folder.deleteSync(recursive: true);
  }

  Future<Entry> add(num amount, {EntryType type = EntryType.cashIn, String note = '', String? attachment}) => repo().addEntry(
    accountId: ledger.current!.id,
    type: type,
    amount: amount.toDouble(),
    note: note,
    occurredAt: DateTime(2026, 12, 3, 9, 12),
    attachment: attachment,
  );

  Future<double> balance(String accountId) async {
    final rows = await repo().db.rawQuery(
      "SELECT SUM(CASE type WHEN 'in' THEN amount ELSE -amount END) AS b FROM entries WHERE account_id = ? AND deleted_at IS NULL",
      [accountId],
    );
    return (rows.first['b'] as num? ?? 0).toDouble();
  }

  Future<List<BackupKind>> kinds() async => [for (final b in await backups.list()) b.kind];

  group('backups', () {
    setUp(prepare);
    tearDown(cleanUp);

    test('the file reads as it did when it was written whole, and goes back in', () async {
      await add(500, note: 'Milk "fresh"\nand more, دودھ');
      final at = DateTime.utc(2026, 12, 30, 9, 12);
      final data = await repo().dump();

      final text = utf8.decode(await writeBackupFile(data, at));

      expect(
        text,
        const JsonEncoder.withIndent(' ').convert({
          'format': 'cash_flow_backup',
          'version': 1,
          'created_at': at.toIso8601String(),
          'data': data,
        }),
      );
      expect(readBackupFile(text).data, data);
      expect(() => readBackupFile('{"format": "other"}'), throwsFormatException);
    });

    test('one a day when something changed, the newest seven, and the other kinds stay', () async {
      Future<bool> day(int n, [int hour = 9]) => backups.daily(repo(), settings, now: DateTime(2026, 12, n, hour));

      expect(await day(1), isFalse, reason: 'nothing is written yet');
      for (var n = 1; n <= 8; n++) {
        await add(n);
        expect(await day(n), isTrue);
        await add(n);
        expect(await day(n, 21), isFalse, reason: 'once a day');
        if (n == 3) {
          await backups.beforeUpdate(repo().db);
          await backups.beforeRestore(repo());
        }
      }
      expect(await day(9), isTrue, reason: 'changed since the morning of the 8th');
      expect(await day(10), isFalse, reason: 'nothing changed since');

      final kept = await backups.list();
      final daily = [for (final b in kept) if (b.kind == BackupKind.daily) b.at.day];
      expect(daily, [9, 8, 7, 6, 5, 4, 3]);
      expect(kept.map((b) => b.kind).toSet(), BackupKind.values.toSet());

      final newest = kept.firstWhere((b) => b.kind == BackupKind.daily);
      expect(readBackupFile(utf8.decode(await backups.read(newest))).data, await repo().dump());
    });

    test('an older database is copied as it was before it is upgraded', () async {
      final path = '${folder.path}/old.db';
      final old = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute('''CREATE TABLE accounts (id TEXT PRIMARY KEY, name TEXT NOT NULL,
              description TEXT NOT NULL DEFAULT '', owner_id TEXT NOT NULL, role TEXT NOT NULL DEFAULT 'owner',
              is_shared INTEGER NOT NULL DEFAULT 0, sort_order INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT)''');
            await db.execute('''CREATE TABLE entries (id TEXT PRIMARY KEY, account_id TEXT NOT NULL,
              type TEXT NOT NULL, amount REAL NOT NULL, note TEXT NOT NULL DEFAULT '', occurred_at TEXT NOT NULL,
              attachment TEXT, transfer_id TEXT, created_by TEXT NOT NULL, updated_by TEXT NOT NULL,
              created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT, version INTEGER NOT NULL DEFAULT 1)''');
            await db.execute('''CREATE TABLE entry_changes (id TEXT PRIMARY KEY, account_id TEXT NOT NULL,
              entry_id TEXT NOT NULL, action TEXT NOT NULL, old_data TEXT, new_data TEXT,
              changed_by TEXT NOT NULL, changed_by_name TEXT NOT NULL DEFAULT '', changed_at TEXT NOT NULL)''');
            await db.execute('''CREATE TABLE account_members (id TEXT PRIMARY KEY, account_id TEXT NOT NULL,
              user_id TEXT NOT NULL, display_name TEXT NOT NULL DEFAULT '', email TEXT NOT NULL DEFAULT '',
              phone TEXT NOT NULL DEFAULT '', role TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'active',
              joined_at TEXT NOT NULL, UNIQUE (account_id, user_id))''');
          },
        ),
      );
      final now = isoNow();
      await old.insert('accounts', {'id': 'a-1', 'name': 'Home', 'owner_id': 'u-1', 'created_at': now, 'updated_at': now});
      for (var i = 0; i < 1500; i++) {
        await old.insert('entries', {
          'id': 'e-$i', 'account_id': 'a-1', 'type': 'out', 'amount': i + 0.5, 'note': 'Milk $i', 'occurred_at': now, //
          'created_by': 'u-1', 'updated_by': 'u-1', 'created_at': now, 'updated_at': now,
        });
      }
      final tables = ['accounts', 'entries', 'entry_changes', 'account_members'];
      final before = {for (final t in tables) t: await old.query(t)};
      await old.close();

      final db = await AppDatabase.openWith(databaseFactoryFfi, path, beforeUpgrade: backups.beforeUpdate);
      expect(await db.getVersion(), AppDatabase.version);
      expect(await kinds(), [BackupKind.update]);
      expect(readBackupFile(utf8.decode(await backups.read((await backups.list()).single))).data, before);
      await db.close();

      final again = await AppDatabase.openWith(databaseFactoryFfi, path, beforeUpgrade: backups.beforeUpdate);
      expect(await kinds(), hasLength(1), reason: 'only an upgrade makes one');
      await again.close();
    });

    test('a copy that cannot be written stops a restore but not an update', () async {
      await add(5);
      final broken = Backups(FolderSaver(() async => throw const FileSystemException('full')));
      await broken.beforeUpdate(repo().db);
      await expectLater(broken.beforeRestore(repo()), throwsA(isA<FileSystemException>()));
    });

    test('a full phone keeps no half of a backup', () async {
      final saver = FolderSaver(() async => folder);
      // A folder with that name stands in the way of the finished file.
      Directory('${folder.path}/daily_1.json/x').createSync(recursive: true);
      await expectLater(saver.write('daily_1.json', utf8.encode('{}')), throwsA(isA<FileSystemException>()));
      expect(File('${folder.path}/writing.tmp').existsSync(), isFalse);
    });

    test('a lost account leaves the backups, unless it was their own', () async {
      final mine = ledger.current!;
      final theirs = await ledger.createAccount('Theirs');
      for (final a in [mine, theirs]) {
        await repo().addEntry(accountId: a.id, type: EntryType.cashIn, amount: 7, note: '', occurredAt: DateTime(2026));
      }
      await repo().db.update('accounts', {'role': 'editor'}, where: 'id = ?', whereArgs: [theirs.id]);
      await backups.daily(repo(), settings);

      await backups.leaveOut({mine.id, theirs.id});

      final data = readBackupFile(utf8.decode(await backups.read((await backups.list()).single))).data;
      expect([for (final a in data['accounts']!) a['id']], [mine.id]);
      expect([for (final e in data['entries']!) e['account_id']], [mine.id]);
      expect(jsonEncode(data), isNot(contains(theirs.id)));
    });

    test('backups that could not be removed are not shown, and go later', () async {
      await add(5);
      await backups.daily(repo(), settings);
      var stuck = true;
      final saver = _StuckSaver(() async => Directory('${folder.path}/backups'), () => stuck);
      final again = Backups(saver);
      await again.forget(settings, repo().wipe);
      await settings.eraseAll();

      await expectLater(again.list(), throwsA(isA<FileSystemException>()));
      stuck = false;
      expect(await again.list(), isEmpty);
      expect(await saver.files(), isEmpty);
    });

    test('signing out and deleting the account remove them', () async {
      final cloud = _Cloud(ledger, settings);
      for (final leave in [cloud.signOut, cloud.deleteAccount]) {
        await add(5);
        expect(await backups.daily(repo(), settings), isTrue);
        await settings.setCopyOut(DateTime.now());

        await leave();

        expect(await backups.list(), isEmpty);
        expect(settings.copyOut, isNull);
        expect(await backups.daily(repo(), settings), isFalse, reason: 'there is nothing left to copy');
      }
    });
  });

  testWidgets('Delete all data removes the backups with the books', (tester) async {
    tester.view.physicalSize = const Size(400, 4200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await prepare();
      await add(5);
      await backups.daily(repo(), settings);
    });
    addTearDown(() => tester.runAsync(cleanUp));
    expect(await tester.runAsync(backups.list), hasLength(1));

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: ledger),
        ],
        child: const MaterialApp(home: SettingsPage()),
      ),
    );
    await tester.tap(find.text('Delete all data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete everything'));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('All data deleted'), findsOneWidget);
    expect(await tester.runAsync(backups.list), isEmpty);
    expect(await tester.runAsync(() => repo().db.query('entries')), isEmpty);
    await tester.pump(const Duration(seconds: 10));
  });

  group('undo', () {
    setUp(prepare);
    tearDown(cleanUp);

    test('a deleted entry comes back as it was, and waits for the cloud', () async {
      await add(2000);
      final e = await add(500, note: 'Rent of the shop', attachment: 'receipt.jpg');
      final db = repo().db;
      Future<Map<String, Object?>> row() async => (await db.query('entries', where: 'id = ?', whereArgs: [e.id])).single;
      final before = await row();

      await ledger.deleteEntry(e);
      expect(await balance(e.accountId), 2000);
      final [gone] = await repo().deletedEntries(e.accountId, since: DateTime.now().subtract(const Duration(days: 30)));
      expect((gone.entry.id, gone.by), (e.id, 'Ali'));
      await db.delete('sync_outbox');

      await ledger.restoreEntry(e);

      final after = await row();
      expect(await balance(e.accountId), 2500);
      const changes = ['updated_at', 'version'];
      expect({...after}..removeWhere((k, _) => changes.contains(k)), {...before}..removeWhere((k, _) => changes.contains(k)));
      expect(after['version'], greaterThan(before['version']! as int));
      final history = await db.query('entry_changes', where: 'entry_id = ?', whereArgs: [e.id], orderBy: 'changed_at, rowid');
      expect([for (final h in history) h['action']], ['created', 'deleted', 'created']);
      final waiting = {for (final r in await db.query('sync_outbox')) (r['tbl'], r['row_id'])};
      expect(waiting, containsAll([('entries', e.id), ('entry_changes', history.last['id'])]));
      expect(await repo().deletedEntries(e.accountId, since: DateTime(2026)), isEmpty);

      await ledger.restoreEntry(e);
      expect((await row())['version'], after['version'], reason: 'a second tap changes nothing');
    });

    test('a transfer comes back in both accounts', () async {
      final from = ledger.current!;
      final to = await ledger.createAccount('Shop');
      await ledger.transfer(from: from, to: to, amount: 1000, note: 'Float', at: DateTime(2026, 12, 3));
      final half = Entry.fromRow((await repo().db.query('entries', where: 'account_id = ?', whereArgs: [to.id])).single);

      await ledger.deleteEntry(half);
      expect((await balance(from.id), await balance(to.id)), (0, 0));
      await ledger.restoreEntry(half);
      expect((await balance(from.id), await balance(to.id)), (-1000, 1000));
    });

    test('a line that went with its payment is not offered', () async {
      final db = repo().db;
      final pointing = await db.rawQuery('''SELECT m.name FROM sqlite_master m JOIN pragma_table_info(m.name) c
        WHERE m.type = 'table' AND c.name = 'entry_id' AND m.name NOT IN ('entry_changes', 'cash_entry_categories') ''');
      expect(LedgerRepository.linkedTables, unorderedEquals([for (final r in pointing) r['name']]));

      Future<List<String>> offered() async =>
          [for (final d in await repo().deletedEntries(ledger.current!.id, since: DateTime(2026))) d.entry.note];
      final bill = await add(300, type: EntryType.cashOut, note: 'Gas bill');
      final now = isoNow();
      final payment = {
        'id': 'p-1', 'account_id': bill.accountId, 'bill_id': 'b-1', 'kind': 'paid', 'period': '2026-12-01', 'amount': 300.0, //
        'entry_id': bill.id, 'occurred_at': now, 'created_by': 'u', 'created_at': now, 'updated_at': now,
      };
      await db.execute('PRAGMA foreign_keys = OFF');
      await db.insert('bill_payments', payment);
      await ledger.deleteEntry(bill);
      expect(await offered(), ['Gas bill'], reason: 'deleted here, with the bill still paid');
      await db.update('bill_payments', {'deleted_at': now});
      expect(await offered(), isEmpty, reason: 'the payment was undone');

      await ledger.deleteEntry(await add(300, note: 'Bus Fare: Lahore, my way home'));
      await ledger.deleteEntry(await add(300, note: 'Bus Fare costs: Peshawar to Lahore, ${Fmt.stamp(DateTime(2026, 12, 3))}, Hino'));
      expect(await offered(), ['Bus Fare: Lahore, my way home'], reason: 'the other is of a trip that was opened again');
    });

    test('a viewer cannot put one back', () async {
      final e = await add(500);
      await ledger.deleteEntry(e);
      await repo().db.update('accounts', {'role': 'viewer'}, where: 'id = ?', whereArgs: [e.accountId]);
      await expectLater(ledger.restoreEntry(e), throwsA(isA<ViewOnly>()));
      expect(await balance(e.accountId), 0);
    });
  });
}
