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
import 'package:cash_flow/state/insight_words.dart';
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
  Entry entry(DateTime at, double amount, {String note = '', bool isIn = false, bool transfer = false, String book = 'a'}) => Entry(
    id: '${made++}',
    accountId: book,
    type: isIn ? EntryType.cashIn : EntryType.cashOut,
    amount: amount,
    note: note,
    occurredAt: at,
    transferId: transfer ? 't' : null,
    createdBy: 'me',
    updatedBy: 'me',
    createdAt: at,
    updatedAt: at,
  );
  DateTime dec(int day, [int hour = 9]) => DateTime(2026, 12, day, hour);
  DateTime nov(int day, [int hour = 9]) => DateTime(2026, 11, day, hour);
  Bucket month(List<Entry> entries) => Analytics.lastMonths(Analytics.own(entries), 6, Fmt.monthShort, now: now).last;

  setUp(() => Fmt.currency = 'Rs');

  test('the limit counts the cash out of this month, and no transfer', () {
    List<Entry> spent(double amount) => [
      entry(nov(30, 23), 900),
      entry(dec(1, 0), 500),
      entry(dec(18), amount - 500),
      entry(dec(19), 5000, transfer: true),
      entry(dec(19), 70000, isIn: true),
    ];
    MonthlyLimit limit(double amount) => MonthlyLimit(20000, Analytics.spentThisMonth(spent(amount), now: now));
    expect((limitWords(limit(13500)), limit(13500).tenths, limit(13500).isOver), ('Rs 6,500 left of Rs 20,000', 6, false));
    expect((limitWords(limit(20000)), limit(20000).tenths, limit(20000).isOver), ('Rs 0 left of Rs 20,000', 10, false));
    expect((limitWords(limit(21200)), limit(21200).tenths, limit(21200).isOver), ('Rs 1,200 over the limit of Rs 20,000', 10, true));
    expect(const MonthlyLimit(0.3, 0.09).tenths, 3);
  });

  test('the month in words: what came in and went out, and what most went to', () {
    final entries = [
      entry(dec(1), 60000, isIn: true, note: 'Salary'),
      entry(dec(2), 5000, isIn: true, transfer: true),
      entry(dec(5), 33100, transfer: true),
      entry(dec(5), 33100, note: 'Rent'),
      entry(dec(6), 12400, note: 'Rent to come'),
    ];
    expect(monthWords(month(entries)), 'In December you received Rs 60,000 and spent Rs 45,500. Rs 14,500 is left over.');
    expect(keptWords(month(entries)), (amount: 'Rs 14,500', note: 'Of Rs 60,000 cash in'));
    expect(mostWords(Analytics.most(entries, now: now)!), 'Most went to Rent: Rs 33,100.');

    final more = [...entries, entry(dec(20), 20000)];
    expect(monthWords(month(more)), 'In December you received Rs 60,000 and spent Rs 65,500. That is Rs 5,500 more than came in.');
    expect(keptWords(month(more)).amount, 'Rs 5,500 short');
    expect(Analytics.most([...more, entry(dec(20), 20000)], now: now), isNull, reason: 'most of it has no note');
    expect(Analytics.most([entry(nov(5), 100, note: 'Rent'), entry(dec(2), 100, isIn: true)], now: now), isNull);

    final food = CashCategory(id: 'c', accountId: 'a', name: 'Food', icon: 'food');
    expect(mostWords(Analytics.most(entries, categories: {for (final e in entries.skip(4)) e.id: food, entries[3].id: food}, now: now)!), 'Most went to Food: Rs 45,500.');
  });

  test('this month is set against the same day of the last one', () {
    final last = [entry(nov(1), 41000), entry(nov(20, 23), 300), entry(nov(21, 0), 9999), entry(nov(3), 7000, transfer: true)];
    List<Entry> after(double amount) => [...last, entry(dec(20, 23), amount), entry(dec(21, 0), 1), entry(dec(4), 7000, transfer: true)];
    final more = Analytics.byThisDay(after(45500), now: now)!;
    expect(byThisDayWords(more).text, 'By this day last month you had spent Rs 41,300. This month is <b>Rs 4,200 more</b>.');
    expect(spentNote(more), 'Rs 4,200 more than by this day last month');
    final less = byThisDayWords(Analytics.byThisDay(after(40000), now: now)!);
    expect((less.text.split('. ').last, less.more), ('This month is <b>Rs 1,300 less</b>.', -1300));
    expect(byThisDayWords(Analytics.byThisDay(after(41300), now: now)!).text, endsWith('This month is the same.'));
    expect(Analytics.byThisDay([entry(nov(21), 500), entry(dec(2), 500)], now: now), isNull);

    // February ends before the 31st.
    final feb = Analytics.byThisDay(
      [entry(DateTime(2026, 2, 28, 22), 100), entry(DateTime(2026, 3, 1), 30), entry(DateTime(2026, 3, 31, 22), 40)],
      now: DateTime(2026, 3, 31, 9),
    );
    expect(feb, (now: 70, before: 100));
  });

  test('the last 7 days are set against a usual week, once the book is 35 days old', () {
    // The seven days start on 14 December, and the 28 before them on 16 November.
    final entries = [
      entry(dec(20), 1100),
      entry(dec(14, 0), 2000),
      entry(dec(15), 800, transfer: true),
      entry(dec(13, 23), 600),
      entry(nov(16, 0), 9000),
      entry(nov(15, 23), 5000),
    ];
    final week = weekWords(Analytics.week(entries, now: now)!);
    expect((week.text, week.more), ('Last 7 days: Rs 3,100. A usual week: Rs 2,400. That is <b>Rs 700 more</b>.', 700));
    expect(Analytics.week(entries.take(5).toList(), now: now), isNull, reason: 'the first entry is 34 days old');
    expect(Analytics.week([entry(nov(1), 5000)], now: now), isNull, reason: 'nothing went out in all that time');
    final small = Analytics.week([entry(nov(1), 1), entry(dec(2), 10), entry(dec(19), 2.5)], now: now)!;
    expect(weekWords(small).text, 'Last 7 days: Rs 2.5. A usual week: Rs 2.5. That is the same.');
  });

  test('what comes back every month is once in each of the last three whole months', () {
    DateTime on(int month, int day) => DateTime(2026, month, day, 9);
    final entries = [
      entry(on(9, 5), 24000, note: 'Rent'),
      entry(on(10, 6), 24000, note: 'rent '),
      entry(on(11, 5), 25000, note: 'Rent'),
      entry(on(12, 5), 26000, note: 'Rent'),
      for (final m in [9, 10, 11]) ...[
        entry(on(m, 1), 60000, note: 'Salary', isIn: true),
        entry(on(m, 2), 120, note: 'Milk'),
        entry(on(m, 9), 120, note: 'Milk'),
        entry(on(m, 3), 5000, note: 'To savings', transfer: true),
        entry(on(m, 4), 80),
        entry(on(m, 11), 900, note: 'Rent', book: 'b'),
      ],
      entry(on(8, 7), 700, note: 'Gas'),
      entry(on(10, 7), 700, note: 'Gas'),
      entry(on(11, 7), 700, note: 'Gas'),
      entry(on(9, 8), 500, note: 'Ali'),
      entry(on(10, 8), 500, note: 'Ali', isIn: true),
      entry(on(11, 8), 500, note: 'Ali'),
    ];
    expect([for (final e in Analytics.everyMonth(entries, now: now)) everyMonthWords(e)], [
      'Salary, about Rs 60,000, around the 1st',
      'Rent, about Rs 25,000, around the 5th',
      'Rent, about Rs 900, around the 11th',
    ]);
  });

  test('the days recorded are the days of this month with an entry', () {
    expect(Analytics.daysRecorded([for (final d in [dec(1), dec(1, 20), dec(7), nov(8), DateTime(2025, 12, 9)]) entry(d, 10)], now: now), 2);
    expect((daysWords(1), daysWords(18)), ('You recorded on 1 day this month.', 'You recorded on 18 days this month.'));
  });

  test('a limit is one row of its own, and a backup brings it back', () async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory.systemTemp.createTempSync('cash_flow_limit');
    final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
    addTearDown(() async {
      await db.close();
      dir.deleteSync(recursive: true);
    });
    final settings = SettingsController(await SharedPreferences.getInstance());
    final repo = LedgerRepository(db, Actor(settings.userId, 'Ali'));
    final ledger = LedgerController(repo, settings);
    await ledger.load();
    final home = ledger.current!;
    final flat = await ledger.createAccount('Flat');
    await ledger.selectAccount(home);
    expect(await repo.isEmpty(home.id), isTrue);

    await ledger.setMonthlyLimit(home.id, 20000);
    await ledger.setMonthlyLimit(home.id, 25000.004);
    expect((ledger.monthlyLimit, await repo.isEmpty(home.id)), (25000, true));
    expect((await db.query('cash_limits')).single['id'], CategoryRepository.limitId(home.id));
    expect(await db.query('entry_changes'), isEmpty);
    await ledger.selectAccount(flat);
    expect(ledger.monthlyLimit, 0);
    await ledger.selectAccount(home);

    final file = readBackupFile(utf8.decode(await writeBackupFile(await repo.dump(), DateTime.now(), backupMaker(settings))));
    await ledger.setMonthlyLimit(home.id, 0);
    expect(ledger.monthlyLimit, 0);
    final look = (await RestoreRepository(repo).look(file)).singleWhere((a) => a.id == home.id);
    expect((look.canRestore, look.gone + look.changed + look.back), (true, 0));
    await RestoreRepository(repo).write(file, {home.id});
    await ledger.reload();
    expect(ledger.monthlyLimit, 25000);

    // As the function cash_limit_id of migration 0031 makes it.
    expect(CategoryRepository.limitId('11111111-1111-4111-8111-111111111111'), '7a6d4e2a-fe9a-5ce1-bf40-da78339a2e3e');
  });
}
