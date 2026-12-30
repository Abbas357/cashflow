import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/core/utils/formatters.dart';
import 'package:cash_flow/data/backup/backup_file.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/category_repository.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/data/repositories/restore_repository.dart';
import 'package:cash_flow/services/backups.dart';
import 'package:cash_flow/state/analytics.dart';
import 'package:cash_flow/state/in_words.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  final now = DateTime(2026, 12, 20, 15);
  var made = 0;
  Entry entry(EntryType type, double amount, DateTime at, {String note = '', String? transfer, String book = 'home'}) => Entry(
    id: 'e${made++}',
    accountId: book,
    type: type,
    amount: amount,
    note: note,
    occurredAt: at,
    createdBy: 'me',
    updatedBy: 'me',
    createdAt: at,
    updatedAt: at,
    transferId: transfer,
  );
  Entry spent(double amount, DateTime at, {String note = '', String? transfer, String book = 'home'}) =>
      entry(EntryType.cashOut, amount, at, note: note, transfer: transfer, book: book);
  Entry got(double amount, DateTime at, {String note = ''}) => entry(EntryType.cashIn, amount, at, note: note);
  // As it is read: the space inside an amount is one that does not break.
  String plain(String text) => text.replaceAll('\u00A0', ' ');
  List<String> words(List<Entry> entries, {DateTime? on, Map<String, CashCategory> categories = const {}}) => [
    for (final s in InWords.month(entries, categories: categories, now: on ?? now)) plain(s.text),
  ];

  setUp(() => Fmt.currency = 'Rs');

  test('the limit leaves transfers out, and its blocks are full tenths', () {
    MonthlyLimit limit(double out) => MonthlyLimit.of(20000, [
      spent(900, DateTime(2026, 11, 30, 23, 59)),
      spent(out - 500, DateTime(2026, 12)),
      spent(5000, DateTime(2026, 12, 3), transfer: 't'),
      got(700, DateTime(2026, 12, 4)),
      spent(500, DateTime(2026, 12, 31, 23, 59)),
    ], now: now)!;
    (String, int) line(double out) => (limit(out).line(Fmt.money), limit(out).blocks);
    expect(line(13500), ('Rs 6,500 left of Rs 20,000', 6));
    expect(line(21200), ('Rs 1,200 over the limit of Rs 20,000', 10));
    expect(line(20000), ('Rs 0 left of Rs 20,000', 10));
    expect(line(19999.99), ('Rs 0.01 left of Rs 20,000', 9));
    expect(limit(21200).over, isTrue);
    expect(MonthlyLimit.of(20000, const [], now: now)!.line(Fmt.money), 'Rs 20,000 left of Rs 20,000');
    expect(MonthlyLimit.of(0, const [], now: now), isNull);
  });

  test('the month in sentences, without transfers', () {
    final food = CashCategory(id: 'food', accountId: 'home', name: 'Food', icon: 'food');
    final milk = spent(9000, DateTime(2026, 12, 2), note: 'Milk');
    final meat = spent(3400, DateTime(2026, 12, 20, 9), note: 'Meat');
    final entries = [
      spent(41300, DateTime(2026, 11, 20, 23), note: 'All'),
      spent(8000, DateTime(2026, 11, 21), note: 'Later'),
      got(60000, DateTime(2026, 12), note: 'Salary'),
      milk,
      spent(33100, DateTime(2026, 12, 5)),
      spent(7000, DateTime(2026, 12, 5), transfer: 't'),
      meat,
    ];
    final filed = {milk.id: food, meat.id: food};
    expect(words(entries, categories: filed), [
      'In December you received Rs 60,000 and spent Rs 45,500. Rs 14,500 is left over.',
      'By this day last month you had spent Rs 41,300. This month is Rs 4,200 more.',
      'You recorded on 4 days this month.',
    ], reason: 'most went to entries without a note');
    final rent = spent(33100, DateTime(2026, 12, 5), note: 'Rent');
    expect(words([for (final e in entries) if (e.amount != 33100) e, rent], categories: filed)[1], 'Most went to Rent: Rs 33,100.');

    final both = InWords.spentNote(entries, now: now);
    expect((plain(both.text), plain(both.mark!), both.more), ('Rs 4,200 more than by this day last month', 'Rs 4,200 more', true));
    final month = Analytics.lastMonths(Analytics.withoutTransfers(entries), 1, Fmt.monthName, now: now).single;
    final (kept, of) = InWords.kept(month);
    expect((plain(kept), plain(of)), ('Rs 14,500', 'Of Rs 60,000 cash in'));

    final short = [got(60000, DateTime(2026, 12)), spent(65500, DateTime(2026, 12, 2))];
    expect(words(short).first, 'In December you received Rs 60,000 and spent Rs 65,500. That is Rs 5,500 more than came in.');
    expect(plain(InWords.kept(Analytics.lastMonths(short, 1, Fmt.monthName, now: now).single).$1), 'Rs 5,500 short');
    expect(words([spent(100, DateTime(2026, 12, 2), transfer: 't')]), ['You recorded on 1 day this month.']);
    expect(words([spent(100, DateTime(2026, 11, 30))]), isEmpty, reason: 'nothing by this day of last month');
    expect(InWords.spentNote(const [], now: now).text, 'Nothing spent by this day last month');
  });

  test('a shorter last month counts to its end', () {
    final entries = [spent(300, DateTime(2026, 2, 28, 22)), spent(100, DateTime(2026, 3, 31, 8)), spent(100, DateTime(2026, 3, 2))];
    expect(words(entries, on: DateTime(2026, 3, 31, 12)), contains('By this day last month you had spent Rs 300. This month is Rs 100 less.'));
    expect(words(entries, on: DateTime(2026, 3, 30, 12)), contains('By this day last month you had spent Rs 300. This month is Rs 200 less.'));
  });

  test('a usual week, once the first entry is 35 days old', () {
    List<Entry> since(DateTime first) => [
      got(1, first),
      spent(5600, DateTime(2026, 11, 16)),
      spent(4000, DateTime(2026, 12, 13, 23)),
      spent(3000, DateTime(2026, 12, 14)),
      spent(800, DateTime(2026, 12, 15), transfer: 't'),
      spent(100, DateTime(2026, 12, 20, 9)),
      spent(70, DateTime(2026, 12, 21)),
    ];
    const line = 'Last 7 days: Rs 3,100. A usual week: Rs 2,400. That is Rs 700 more.';
    expect(words(since(DateTime(2026, 11, 15, 20))), contains(line));
    expect(words(since(DateTime(2026, 11, 16))), isNot(contains(line)));
    final usual = [spent(1.6, DateTime(2026, 11, 20)), spent(0.4, DateTime(2026, 12, 20)), got(1, DateTime(2026, 11))];
    expect(words(usual), contains('Last 7 days: Rs 0.4. A usual week: Rs 0.4. That is the same.'));
    expect(words([got(5, DateTime(2026, 12)), spent(10, DateTime(2026, 12, 20))]).where((w) => w.startsWith('Last 7')), isEmpty);
  });

  test('what comes back: once in each of the last three whole months, in one direction', () {
    final entries = [
      for (final (month, day, amount) in [(8, 5, 20000.0), (9, 4, 24000.0), (10, 6, 24000.0), (11, 5, 25000.0)])
        spent(amount, DateTime(2026, month, day), note: month.isEven ? 'rent ' : 'Rent'),
      for (final month in [9, 10, 11]) ...[
        got(60000, DateTime(2026, month), note: 'Salary'),
        spent(50, DateTime(2026, month, 2), note: 'Milk'),
        spent(900, DateTime(2026, month, 3), note: 'Savings', transfer: 't$month'),
        spent(20, DateTime(2026, month, 3)),
        if (month != 10) spent(700, DateTime(2026, month, 9), note: 'Doctor'),
        if (month == 10) got(700, DateTime(2026, month, 9), note: 'Doctor'),
        // Another book has a rent of its own.
        spent(9000, DateTime(2026, month, 12), note: 'Rent', book: 'shop'),
      ],
      spent(50, DateTime(2026, 11, 28), note: 'milk'),
      got(62000, DateTime(2026, 12), note: 'Salary'),
      spent(99999, DateTime(2026, 12, 25), note: 'Rent'),
    ]..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    expect([for (final e in Analytics.comesBack(entries, now: now)) plain(InWords.comesBack(e))], [
      'Salary, about Rs 62,000, around the 1st',
      'Rent, about Rs 25,000, around the 5th',
      'Rent, about Rs 9,000, around the 12th',
    ]);
  });

  test('a limit is one row beside the entries, and a backup has it', () async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory.systemTemp.createTempSync('cash_flow_limit');
    final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
    final settings = SettingsController(await SharedPreferences.getInstance());
    final repo = LedgerRepository(db, Actor(settings.userId, 'Ali'));
    final ledger = LedgerController(repo, settings);
    addTearDown(() async {
      await db.close();
      dir.deleteSync(recursive: true);
    });
    Future<BackupFile> backup({bool old = false}) async {
      final data = await repo.dump();
      if (old) data.removeWhere((t, _) => AppDatabase.cashTables.contains(t));
      return readBackupFile(utf8.decode(await writeBackupFile(data, DateTime.now(), backupMaker(settings))));
    }

    await ledger.load();
    final home = ledger.current!;
    await ledger.addEntry(type: EntryType.cashOut, amount: 120, note: 'Milk', at: DateTime(2026, 12, 20));
    Future<List<Object>> untouched() async => [await db.query('entries'), await db.query('entry_changes')];
    final before = await untouched();
    final old = await backup(old: true);

    await ledger.setMonthlyLimit(home.id, 20000);
    final set = await backup();
    await ledger.setMonthlyLimit(home.id, 0);
    expect((ledger.monthlyLimit, (await db.query('cash_limits')).length), (0, 1));
    await ledger.setMonthlyLimit(home.id, 25000.5);
    expect((await db.query('cash_limits')).single['id'], CategoryRepository.limitId(home.id));
    expect(await untouched(), before);
    // As cash_limit_id of migration 0031 makes it.
    expect(CategoryRepository.limitId('11111111-1111-4111-8111-111111111111'), '7a6d4e2a-fe9a-5ce1-bf40-da78339a2e3e');

    final other = await ledger.createAccount('Other');
    await ledger.selectAccount(other);
    expect(ledger.monthlyLimit, 0);
    await ledger.selectAccount(home);

    final restore = RestoreRepository(repo);
    for (final (file, then) in [(old, 25000.5), (set, 20000.0)]) {
      await restore.write(file, {home.id});
      await ledger.reload();
      expect(ledger.monthlyLimit, then);
    }
  });
}
