import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/core/utils/currencies.dart';
import 'package:cash_flow/core/utils/formatters.dart';
import 'package:cash_flow/data/backup/backup_file.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/data/repositories/restore_repository.dart';
import 'package:cash_flow/services/backups.dart';
import 'package:cash_flow/services/cloud_sync.dart';
import 'package:cash_flow/services/report.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/ui/reports/report_data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The cloud's REST API: without migration 0030 until [migrated].
class _FakeCloud {
  final Database db;
  bool migrated = false;
  final uploads = <String, List<Map<String, dynamic>>>{};
  final theirs = <String, List<Map<String, dynamic>>>{};

  _FakeCloud(HttpServer server, this.db) {
    server.listen(_answer);
  }

  Future<void> _answer(HttpRequest req) async {
    final body = await utf8.decoder.bind(req).join();
    final table = req.uri.pathSegments.last;
    final res = req.response..headers.contentType = ContentType.json;
    if (req.uri.pathSegments.contains('rpc') || req.uri.pathSegments.contains('functions')) {
      res.write('[]');
    } else if (table == 'account_currencies' && !migrated) {
      res.statusCode = 404;
      res.write(jsonEncode({'code': 'PGRST205', 'message': "Could not find the table 'public.$table'"}));
    } else if (req.method == 'POST') {
      final sent = jsonDecode(body);
      (uploads[table] ??= []).addAll(sent is List ? sent.cast() : [sent as Map<String, dynamic>]);
      res.statusCode = 201;
    } else if (table == 'account_members') {
      res.write(jsonEncode([for (final m in await db.query('account_members')) {...m, 'updated_at': m['joined_at']}]));
    } else {
      res.write(jsonEncode(theirs.remove(table) ?? const []));
    }
    await res.close();
  }
}

class _Cloud extends CloudSync {
  _Cloud(super.ledger, super.settings);

  @override
  bool get available => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;
  late LedgerRepository repo;
  late LedgerController ledger;
  late Account home, dubai;
  final day = DateTime(2026, 12, 20, 9);
  final aed = Currency.byCode('AED');

  Future<void> open() async {
    final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
    final settings = SettingsController(await SharedPreferences.getInstance());
    repo = LedgerRepository(db, Actor(settings.userId, 'Ali'));
    ledger = LedgerController(repo, settings);
    await ledger.load();
  }

  Future<void> add(Account a, EntryType type, double amount) => repo.addEntry(accountId: a.id, type: type, amount: amount, occurredAt: day);

  setUp(() async {
    HttpOverrides.global = null;
    SharedPreferences.setMockInitialValues({'currency': 'Rs', 'currency_code': 'PKR', 'cloud_ok': true});
    dir = Directory.systemTemp.createTempSync('cash_flow_currency');
    await open();
    home = ledger.current!;
    dubai = await ledger.createAccount('Dubai');
    await add(home, EntryType.cashIn, 12000);
    await add(dubai, EntryType.cashIn, 500);
    await add(dubai, EntryType.cashOut, 200);
  });

  tearDown(() async {
    await repo.db.close();
    dir.deleteSync(recursive: true);
    Fmt.currency = '';
    Fmt.book = null;
  });

  Account now(Account a) => ledger.accounts.singleWhere((b) => b.id == a.id);

  test('a database from before a currency for a book upgrades with every row as it was', () async {
    final before = await repo.dump()
      ..remove('account_currencies');
    for (final t in ['account_currencies', ...AppDatabase.cashTables, 'pay_details', 'cash_book_links']) {
      await repo.db.execute('DROP TABLE $t');
    }
    await repo.db.delete('sync_outbox');
    await repo.db.setVersion(21);
    await repo.db.close();

    await open();
    expect(await repo.db.getVersion(), AppDatabase.version);
    expect(await repo.dump(), {...before, 'account_currencies': isEmpty});
    expect(await repo.db.query('sync_outbox'), isEmpty, reason: 'nothing new to upload for old data');
    expect(ledger.byCurrency(ledger.accounts), hasLength(1));
  });

  test('the open book has its own symbol, no amount changes, and the device keeps its own', () async {
    final rows = await repo.db.query('entries', orderBy: 'id');
    await ledger.selectAccount(dubai);
    expect(Fmt.money(500), 'Rs 500');
    await ledger.setCurrency(dubai, aed);
    expect(Fmt.money(500), 'AED 500');
    await ledger.settings.setCurrencyCode('INR');
    expect(Fmt.money(500), 'AED 500');
    expect(ledger.symbolOf(home.id), '₹');
    await ledger.selectAccount(now(home));
    expect(Fmt.money(500), '₹ 500');
    expect(Fmt.inBook(ledger.symbolOf(dubai.id), () => Fmt.money(500)), 'AED 500');
    await ledger.setCurrency(now(dubai), null);
    expect(ledger.symbolOf(dubai.id), '₹');
    expect(await repo.db.query('entries', orderBy: 'id'), rows);
    expect(await repo.db.query('account_currencies'), hasLength(1), reason: 'marked deleted, so that the change syncs');
  });

  test('two currencies are two totals and never one, in every screen and file', () async {
    await ledger.setCurrency(dubai, aed);
    final all = AllData(ledger.accounts, await repo.entries());
    Map<String, double> nets() => {
      for (final (c, books) in ledger.byCurrency(ledger.accounts))
        c.code: Totals.of([for (final a in books) ...all.of(a.id)]).balance,
    };
    await ledger.selectAccount(now(home));
    expect(nets(), {'PKR': 12000, 'AED': 300});
    expect(Totals.of(all.inOpenCurrency(ledger).entries).balance, 12000);
    await ledger.selectAccount(now(dubai));
    expect(nets().keys, ['AED', 'PKR'], reason: 'the open book comes first');
    expect(Totals.of(all.inOpenCurrency(ledger).entries).balance, 300);

    List<ReportSection> sections() => [
      for (final a in ledger.accounts) ReportSection(a.name, all.of(a.id), currency: ledger.currencyOf(a.id)),
    ];
    final lines = reportCsv(sections()).trim().split('\n');
    expect(lines.first, 'Account,Date,Time,Type,Amount,Currency,Notes');
    expect(lines.where((l) => l.contains(',"AED",') || l.contains(',AED,')), hasLength(2));
    await ledger.setCurrency(dubai, null);
    expect(reportCsv(sections()), startsWith('Account,Date,Time,Type,Amount,Notes\n'));
  });

  test('two rupees with one symbol are two currencies, and a book in the device\'s own is not', () async {
    await ledger.setCurrency(dubai, Currency.byCode('INR'));
    expect(ledger.byCurrency(ledger.accounts), hasLength(2));
    await ledger.setCurrency(dubai, Currency.byCode('PKR'));
    expect(ledger.byCurrency(ledger.accounts), hasLength(1));
    await ledger.setCurrency(dubai, Currency.byCode('NPR'));
    expect((ledger.symbolOf(home.id), ledger.symbolOf(dubai.id)), ('Rs', 'Rs'));
    expect(ledger.byCurrency(ledger.accounts), hasLength(2));
  });

  test('a payment is offered only the cash books in its currency, and can be taken back from any', () async {
    final loans = await ledger.createAccount('Loans', type: AccountType.debt);
    List<String> offered() => [for (final a in ledger.cashBooksFor(loans.id)) a.id];
    expect(offered(), unorderedEquals([home.id, dubai.id]));
    await ledger.setCurrency(dubai, aed);
    expect(offered(), [home.id]);
    await ledger.setCurrency(now(loans), aed);
    expect(offered(), [dubai.id]);
    expect(ledger.writableIds, {home.id, dubai.id});
  });

  test('a bill is offered no shop to be written in', () async {
    final shop = await ledger.createAccount('Shop', type: AccountType.shop);
    final bills = await ledger.createAccount('Bills', type: AccountType.bills);
    expect([for (final a in ledger.cashBooksFor(bills.id, shops: false)) a.id], unorderedEquals([home.id, dubai.id]));
    expect([for (final a in ledger.cashBooksFor(bills.id)) a.id], contains(shop.id));
  });

  test('a transfer from before a book got its currency: a corrected half leaves the amount of the other alone', () async {
    await ledger.transfer(from: home, to: dubai, amount: 700, at: day);
    Future<Entry> half(Account a) async => (await repo.entries(accountId: a.id)).singleWhere((e) => e.transferId != null);
    await ledger.updateEntry((await half(dubai)).copyWith(amount: 800));
    expect((await half(home)).amount, 800);
    await ledger.setCurrency(dubai, aed);
    final later = day.add(const Duration(days: 1));
    await ledger.updateEntry((await half(dubai)).copyWith(amount: 10, occurredAt: later));
    expect(((await half(home)).amount, (await half(home)).occurredAt, (await half(dubai)).amount), (800, later, 10));
  });

  test('the history of a deleted book keeps its currency', () async {
    await ledger.setCurrency(dubai, aed);
    await ledger.deleteAccount(now(dubai));
    expect(ledger.symbolOf(dubai.id), 'AED');
  });

  test('only the owner sets it', () async {
    await repo.db.update('accounts', {'role': 'editor'}, where: 'id = ?', whereArgs: [dubai.id]);
    await expectLater(ledger.setCurrency(dubai, aed), throwsA(isA<ViewOnly>()));
    expect(await repo.db.query('account_currencies'), isEmpty);
  });

  test('a backup brings a currency back, and one from before this never takes one away', () async {
    Future<BackupFile> file(BackupData data) async =>
        readBackupFile(utf8.decode(await writeBackupFile(data, DateTime.now(), backupMaker(ledger.settings))));
    final old = await file(await repo.dump()..remove('account_currencies'));
    final without = await file(await repo.dump());
    await ledger.setCurrency(dubai, aed);
    final with_ = await file(await repo.dump());

    Future<String> after(BackupFile from) async {
      await RestoreRepository(repo).write(from, {dubai.id});
      await ledger.reload();
      return ledger.currencyOf(dubai.id).code;
    }

    expect(await after(old), 'AED');
    final look = (await RestoreRepository(repo).look(without)).singleWhere((a) => a.id == dubai.id);
    expect((look.currency, look.currencyHere?.code), (null, 'AED'));
    expect(await after(without), 'PKR');
    expect(await after(with_), 'AED');
    await ledger.deleteAccount(now(dubai));
    expect(await after(old), 'AED', reason: 'it was deleted together with the account');
  });

  test('sync: a currency waits for migration 0030, goes up under the id the cloud makes, and one set elsewhere arrives', () async {
    expect(LedgerRepository.currencyId('11111111-1111-4111-8111-111111111111'), '2cfa8994-7922-5cae-a3a3-965c66aef2a0');
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final cloud = _FakeCloud(server, repo.db);
    await Supabase.initialize(
      url: 'http://127.0.0.1:${server.port}',
      publishableKey: 'test',
      authOptions: const FlutterAuthClientOptions(localStorage: EmptyLocalStorage(), detectSessionInUri: false),
    );
    await Supabase.instance.client.auth.recoverSession(
      jsonEncode({
        'access_token': 'test',
        'token_type': 'bearer',
        'user': {
          'id': '00000000-0000-4000-8000-000000000011',
          'aud': 'authenticated',
          'app_metadata': <String, Object>{},
          'user_metadata': <String, Object>{},
          'created_at': '2026-12-01T00:00:00Z',
        },
      }),
    );
    await ledger.setCurrency(dubai, aed);
    // A book of someone else, with a row this person must not send.
    final office = await ledger.createAccount('Office');
    await ledger.setCurrency(office, aed);
    await repo.db.update('accounts', {'role': 'editor', 'owner_id': 'boss'}, where: 'id = ?', whereArgs: [office.id]);
    await repo.db.update('account_members', {'role': 'editor'}, where: 'account_id = ?', whereArgs: [office.id]);
    await ledger.reload();

    final sync = _Cloud(ledger, ledger.settings);
    await sync.start();
    expect((sync.status, sync.error, sync.rejected), (SyncState.synced, null, 0));
    expect(cloud.uploads['entries'], hasLength(3));
    expect(cloud.uploads['account_currencies'], isNull);

    cloud.migrated = true;
    final stamp = DateTime.now().toUtc().add(const Duration(minutes: 1)).toIso8601String();
    cloud.theirs['account_currencies'] = [
      {
        'id': LedgerRepository.currencyId(home.id), 'account_id': home.id, 'code': 'GBP', 'symbol': '£', //
        'created_at': stamp, 'updated_at': stamp, 'deleted_at': null,
      },
    ];
    await sync.sync();
    sync.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await sync.sync();
    expect((sync.status, sync.error), (SyncState.synced, null));
    expect([for (final r in cloud.uploads['account_currencies']!) (r['id'], r['code'], r['symbol'])], [
      (LedgerRepository.currencyId(dubai.id), 'AED', 'AED'),
    ]);
    expect((ledger.currencyOf(home.id).code, ledger.currencyOf(dubai.id).code), ('GBP', 'AED'));
    sync.dispose();
  });
}
