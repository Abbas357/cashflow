import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/core/utils/formatters.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/instalment_repository.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/services/cloud_sync.dart';
import 'package:cash_flow/services/reminders.dart';
import 'package:cash_flow/services/sheet_pdf.dart';
import 'package:cash_flow/state/instalment_controller.dart';
import 'package:cash_flow/state/instalment_paper.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/ui/instalments/schedule_editor.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The cloud's REST API: without migration 0027 until [migrated].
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
    } else if (table.startsWith('instalment') && !migrated) {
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
  test('each instalment is whole and rounded up, and the last takes the rest; the amount of one gives their number', () {
    expect(splitPrice(48000, 12), List.filled(12, 4000.0), reason: '60,000 with 12,000 in advance');
    expect(splitPrice(50000, 12), [...List.filled(11, 4167.0), 4163.0]);
    expect(splitByAmount(48000, 4000), hasLength(12));
    expect(splitByAmount(48000, 5000), [...List.filled(9, 5000.0), 3000.0]);
    expect(splitPrice(100, 60), [...List.filled(59, 1.67), 1.47], reason: 'too small for whole amounts, so to the cent');
    for (final (price, count) in [(1.0, 1), (999.99, 7), (123456.78, 599), (0.5, 50)]) {
      final split = splitPrice(price, count)!;
      expect((split.length, split.every((a) => a > 0), planCents(split.fold(0, (s, a) => s + a))), (count, true, planCents(price)));
    }
    expect((splitPrice(0.1, 50), splitPrice(0, 3), splitPrice(100, 0), splitByAmount(1000, 0), splitByAmount(1000, 1)), (null, null, null, null, null));
  });

  test('due on the 31st falls on the last day of a shorter month and is on the 31st again after it; weeks count days', () {
    List<String> days(DateTime first, PlanEvery every, int n) => [for (final l in instalmentDays(List.filled(n, 1), first, every)) dayCode(l.day)];
    expect(days(DateTime(2027, 1, 31), PlanEvery.month, 5), ['2027-01-31', '2027-02-28', '2027-03-31', '2027-04-30', '2027-05-31']);
    expect(days(DateTime(2027, 12, 31), PlanEvery.month, 3), ['2027-12-31', '2028-01-31', '2028-02-29']);
    expect(days(DateTime(2027, 2, 22), PlanEvery.week, 2), ['2027-02-22', '2027-03-01']);
    // Changed or moved from a shorter month on, a plan of the 31st stays one of the 31st, and one of the 28th of the 28th.
    for (final (first, on) in [(DateTime(2027, 1, 31), 31), (DateTime(2027, 1, 30), 30), (DateTime(2027, 1, 28), 28)]) {
      final all = [for (final l in instalmentDays(List.filled(5, 1), first, PlanEvery.month)) l.day];
      expect(monthDay(all, 1), on);
      expect([for (final l in instalmentDays(List.filled(4, 1), all[1], PlanEvery.month, on: on)) l.day], all.sublist(1));
    }
    final s = Schedule(total: 3, first: DateTime(2030), lines: instalmentDays(List.filled(3, 1), DateTime(2027, 2, 28), PlanEvery.month, on: 31));
    s.total = 6;
    expect([for (final l in s.lines) (dayCode(l.day), l.amount)], [('2027-02-28', 2.0), ('2027-03-31', 2.0), ('2027-04-30', 2.0)], reason: 'a new price keeps the days');
    s.dispose();
    expect(days(DateTime(2027, 2, 22), PlanEvery.fortnight, 2), ['2027-02-22', '2027-03-08']);
  });

  group('on the device', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = null;
    sqfliteFfiInit();

    final today = dayOf(DateTime.now());
    late Directory dir;
    late LedgerRepository repo;
    late LedgerController ledger;
    late InstalmentController c;

    PlanMoney money({DateTime? at, Account? book, String note = ''}) => (at: at ?? DateTime.now(), method: PayMethod.cash, note: note, cashBook: book?.id);

    PartyDraft who(String name, {String? id, String phone = '', String card = '', String address = ''}) =>
        (personId: id, name: name, phone: phone, email: '', card: card, address: address);

    PlanDraft draft(
      double price,
      List<DayAmount> lines, {
      PartyDraft? person,
      List<PartyDraft> guarantors = const [],
      PlanSide side = PlanSide.collect,
      double advance = 0,
      double? cash,
      String item = '',
      String serial = '',
      int remind = 1,
    }) => (
      side: side,
      person: person ?? who('Ali Raza'),
      guarantors: guarantors,
      item: item,
      serial: serial,
      cashPrice: cash,
      price: price,
      advance: advance,
      startOn: today,
      every: PlanEvery.month,
      lines: lines,
      remindDays: remind,
      note: '',
    );

    /// [count] of 4,000, every 30 days, the first [first] days from today.
    List<DayAmount> fours(int count, int first) => [for (var i = 0; i < count; i++) (day: dayAfter(today, first + 30 * i), amount: 4000)];

    Future<PlanState> plan(PlanDraft d, {PlanMoney? paid}) async {
      final id = await c.savePlan(d, money: paid ?? money());
      return c.book.plan(id)!;
    }

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('cash_flow_instalments');
      SharedPreferences.setMockInitialValues({});
      final settings = SettingsController(await SharedPreferences.getInstance());
      final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
      repo = LedgerRepository(db, Actor(settings.userId, 'Ali'));
      ledger = LedgerController(repo, settings);
      await ledger.load();
      await ledger.selectAccount(await ledger.createAccount('City Motors', type: AccountType.instalments));
      c = InstalmentController(ledger);
      await c.load();
      Fmt.currency = 'Rs';
    });

    tearDown(() async {
      c.dispose();
      await repo.db.close();
      await dir.delete(recursive: true);
    });

    test('a name, a price and a number are enough; with 4,000 a month, 10,000 pays two and leaves 2,000 on the third', () async {
      var p = await plan(draft(48000, fours(12, 0)));
      expect((p.name, p.left, p.profit, p.status, p.suggested, p.next!.mark(today)), ('Ali Raza', 48000.0, null, PlanStatus.running, 4000.0, MonthMark.due));
      await expectLater(c.pay(p.id, 48000.01, money()), throwsA(isA<InstalmentRefused>()));
      final id = await c.pay(p.id, 10000, money());
      p = c.book.plan(p.id)!;
      expect([for (final l in p.lines.take(4)) (l.paid, l.left, l.mark(today))], [
        (4000.0, 0.0, MonthMark.paid),
        (4000.0, 0.0, MonthMark.paid),
        (2000.0, 2000.0, MonthMark.part),
        (0.0, 4000.0, MonthMark.upcoming),
      ]);
      final r = p.receipt(id)!;
      expect((r.paidText, r.leftAfter, r.nextAfter!.left, p.moved), ('Instalments 1 and 2, part of instalment 3', 38000.0, 2000.0, 10000.0));
      await c.pay(p.id, 6000, money());
      await c.pay(p.id, 1000, money(at: dayAfter(today, -3)));
      await c.move(p.id, instalmentDays([31000], dayAfter(today, 90), PlanEvery.week), every: PlanEvery.week, what: 'Moved');
      p = c.book.plan(p.id)!;
      final again = p.receipt(id)!;
      expect(
        (again.paidText, again.leftAfter, again.nextAfter!.left, again.nextAfter!.day, p.left, p.plan.every),
        (r.paidText, 38000.0, 2000.0, r.nextAfter!.day, 31000.0, PlanEvery.week),
        reason: 'an older receipt still says what it said',
      );
    });

    test('two of 4,000 past their day are late by 8,000 and I am reminded; what I collect and what I pay are never in one total', () async {
      final late = await plan(draft(16000, fours(4, -40), person: who('Ali Raza', phone: '0300 1234567'), item: 'Honda CD 70', serial: 'EN-778', guarantors: [who('Bilal Khan', phone: '0321')]));
      expect((late.status, late.lateCount, late.lateAmount, late.lateDays, late.statusText), (PlanStatus.late, 2, 8000.0, 40, '2 instalments, Rs 8,000, 40 days'));
      final today1 = await plan(draft(8000, fours(2, 0), person: who('Sara')));
      final mine = await plan(draft(9000, [(day: dayAfter(today, 7), amount: 9000)], side: PlanSide.pay, person: who('Ravi Motors'), remind: 7));
      expect([for (final p in c.book.plans) p.id], [late.id, today1.id, mine.id]);
      expect((c.book.collect.left, c.book.collect.late, c.book.collect.toCome, c.book.pay.left, c.book.pay.late), (24000.0, 8000.0, 16000.0, 9000.0, 0.0));
      expect([for (final f in PlanFilter.values) c.book.shown(f).length], [3, 1, 1, 1, 0, 2, 1]);
      expect([for (final q in ['honda', 'en-77', '+92 300 1234567', 'ali', 'zzz', 'Vespa 123']) c.book.shown(PlanFilter.all, q).length], [1, 1, 1, 1, 0, 0]);

      final due = await instalmentsDue(repo);
      expect((due.first.title, due.first.due, due.first.once, due.first.say(0)), ('City Motors', today, true, '1 instalment due today, Rs 4,000. 2 instalments late, Rs 8,000'));
      final pay = due.singleWhere((d) => d.key.startsWith('instalments:pay'));
      expect((pay.due, pay.before, pay.say(7), pay.say(-2)), (dayAfter(today, 7), 7, 'Due in 7 days: Rs 9,000 to Ravi Motors', 'Overdue by 2 days: Rs 9,000 to Ravi Motors'));
      expect(Reminders.plan(due, today).first.$2, DateTime(today.year, today.month, today.day, 10));
      expect(due.where((d) => d.due == today), hasLength(1), reason: 'one for all of a day');
      expect(instalmentAskText(late, 'City Motors'), contains('2 instalments for Honda CD 70, Rs 8,000, are late since'));
      expect(guarantorAskText(late, late.guarantors.single, 'City Motors'), allOf(startsWith('Hello Bilal, this is City Motors.'), contains('Rs 8,000')));
    });

    test('a cash price of 50,000 and a price of 60,000 show 10,000 profit; the advance is received with the plan', () async {
      final home = c.cashBooks.firstWhere((a) => a.name == 'Personal');
      final p = await plan(draft(60000, fours(12, 10), advance: 12000, cash: 50000, item: 'Fridge'), paid: money(book: home));
      expect((p.profit, p.moved, p.left, c.book.collect.moved), (10000.0, 12000.0, 48000.0, 12000.0));
      final line = (await repo.entries(accountId: home.id)).single;
      expect((line.amount, line.type, line.note), (12000.0, EntryType.cashIn, 'Advance: Ali Raza, Fridge'));

      await c.savePlan(draft(58000, fours(12, 10), advance: 10000, cash: 50000, person: who('Ali Raza', id: p.plan.personId)), id: p.id, money: money());
      final now = c.book.plan(p.id)!;
      expect((now.profit, now.moved, now.left, now.payments.length, (await repo.entries(accountId: home.id)).length), (8000.0, 10000.0, 48000.0, 1, 0));
      expect(now.history.single.change.what, contains('Before: price Rs 60,000, advance Rs 12,000, 12 instalments'));
      expect((now.receipts.single.leftAfter, c.book.collect.progress), (48000.0, 0.0), reason: 'an advance pays no instalment of the month');

      // Agreed ten days earlier after all: the advance and its cash book line go with it.
      final other = await plan(draft(9000, fours(2, 10), advance: 1000, person: who('Sara')), paid: money(book: home));
      final d = draft(9000, fours(2, 10), advance: 1000, person: who('Sara', id: other.plan.personId));
      await c.savePlan((
        side: d.side,
        person: d.person,
        guarantors: d.guarantors,
        item: d.item,
        serial: d.serial,
        cashPrice: d.cashPrice,
        price: d.price,
        advance: d.advance,
        startOn: dayAfter(today, -10),
        every: d.every,
        lines: d.lines,
        remindDays: d.remindDays,
        note: d.note,
      ), id: other.id, money: money());
      expect((dayOf(c.book.plan(other.id)!.advanceOn), dayOf((await repo.entries(accountId: home.id)).single.occurredAt)), (dayAfter(today, -10), dayAfter(today, -10)));
      await c.pay(p.id, 4000, money());
      await expectLater(c.savePlan(draft(50000, fours(10, 10), advance: 10000), id: p.id, money: money()), throwsA(isA<InstalmentRefused>()));
      await expectLater(c.deletePlan(p.id), throwsA(isA<InstalmentRefused>()));
      await expectLater(plan(draft(50000, fours(12, 10))), throwsA(isA<InstalmentRefused>()), reason: 'the days must add up to the price');
    });

    test('with 20,000 left, a discount of 1,500 takes 18,500 and the plan is finished; a late charge is owed only when typed', () async {
      final home = c.cashBooks.firstWhere((a) => a.name == 'Personal');
      final p = await plan(draft(20000, fours(5, -10), side: PlanSide.pay));
      final charge = await c.charge(p.id, 500, money());
      expect((c.book.plan(p.id)!.left, c.book.plan(p.id)!.lines[1].name), (20500.0, 'Late charge'));
      await c.takeBack(p.id, charge);
      await expectLater(c.finish(p.id, 20001, money()), throwsA(isA<InstalmentRefused>()));
      final id = await c.finish(p.id, 1500, money(book: home));
      final done = c.book.plan(p.id)!;
      expect((done.status, done.left, done.moved, done.discount, done.receipt(id)!.amount, done.progress), (PlanStatus.finished, 0.0, 18500.0, 1500.0, 18500.0, 1.0));
      expect([for (final e in await repo.entries(accountId: home.id)) (e.amount, e.type)], [(18500.0, EntryType.cashOut)]);
      expect(await instalmentsDue(repo), isEmpty);
      await c.takeBack(p.id, id);
      expect((c.book.plan(p.id)!.left, (await repo.entries(accountId: home.id)).length), (20000.0, 0), reason: 'the discount goes with it');
    });

    test('moving the days keeps the payments and the days before; moved on two devices at once, only one list counts', () async {
      final p = await plan(draft(16000, fours(4, -40)));
      await c.pay(p.id, 6000, money());
      final open = splitPrice(10000, 5)!;
      await expectLater(c.move(p.id, instalmentDays([...open, 1], dayAfter(today, 20), PlanEvery.week), what: ''), throwsA(isA<InstalmentRefused>()));
      await c.move(p.id, instalmentDays(open, dayAfter(today, 20), PlanEvery.week), what: 'Moved', note: 'Asked by phone');
      var now = c.book.plan(p.id)!;
      expect([for (final l in now.lines) (l.amount, l.left)], [(4000.0, 0.0), (2000.0, 0.0), for (var i = 0; i < 5; i++) (2000.0, 2000.0)]);
      expect((now.status, now.left, now.moved, now.next!.day), (PlanStatus.running, 10000.0, 6000.0, dayAfter(today, 20)));
      expect([for (final d in now.history.single.before) (d.day, d.amount)], [for (final l in fours(4, -40)) (l.day, 4000.0)]);

      // As another phone wrote it while both were offline.
      final at = toIso(DateTime.now().add(const Duration(minutes: 5)));
      Map<String, Object?> row(String id, Map<String, Object?> values) =>
          {'id': id, 'account_id': c.accountId, 'plan_id': p.id, ...values, 'created_at': at, 'updated_at': at};
      await repo.db.insert('instalment_changes', row('theirs', {'day': dayCode(today), 'kind': 'moved', 'what': 'Theirs', 'created_by': 'b'}));
      for (final (i, a) in [4000, 2000, 10000].indexed) {
        await repo.db.insert('instalment_dues', row('d$i', {'change_id': 'theirs', 'day': dayCode(dayAfter(today, 40 * i - 40)), 'amount': a, 'sort_order': i}));
      }
      await c.load();
      now = c.book.plan(p.id)!;
      expect((now.lines.length, now.left, now.history.length), (3, 10000.0, 2));
    });

    test('stopping keeps what was received and takes what is left out of the totals; starting again undoes it', () async {
      final home = c.cashBooks.firstWhere((a) => a.name == 'Personal');
      final p = await plan(draft(16000, fours(4, -10)));
      await c.pay(p.id, 5000, money());
      await expectLater(c.stop(p.id, day: today, givenBack: 5001, money: money()), throwsA(isA<InstalmentRefused>()));
      await c.stop(p.id, day: today, givenBack: 3000, money: money(book: home));
      final stopped = c.book.plan(p.id)!;
      expect((stopped.status, stopped.left, stopped.moved, stopped.givenBack), (PlanStatus.stopped, 0.0, 5000.0, 3000.0));
      expect((c.book.collect.left, c.book.collect.late, c.book.collect.toCome, c.book.collect.moved), (0.0, 0.0, 0.0, 5000.0));
      expect((await repo.entries(accountId: home.id)).single.type, EntryType.cashOut);
      await expectLater(c.pay(p.id, 10, money()), throwsA(isA<InstalmentRefused>()));
      await c.resume(p.id);
      expect((c.book.plan(p.id)!.left, c.book.plan(p.id)!.givenBack, (await repo.entries(accountId: home.id)).length), (11000.0, 0.0, 0));
    });

    test('only the agreement has identity card numbers; a long plan goes over pages', () async {
      await c.saveSettings(InstalmentSettings(accountId: c.accountId, name: 'City Motors', phone: '0300 7654321', card: '35202-9999999-9', footer: 'Thank you'));
      final p = await plan(
        draft(
          104000,
          instalmentDays(splitPrice(104000, 104)!, dayAfter(today, -30), PlanEvery.week),
          person: who('Ali Raza', phone: '0300 1234567', card: '3520212345671', address: 'Street 4'),
          guarantors: [who('Bilal Khan', card: '3520276543210')],
          item: 'Honda CD 70',
          serial: 'EN-778',
        ),
      );
      final receipt = await c.pay(p.id, 1500, money());
      final now = c.book.plan(p.id)!, s = c.book.settings;
      final agreement = agreementPapers(now, s, shop: c.shop, country: 'PK');
      final signed = [for (final x in agreement) x.words].join('\n');
      expect(signed, allOf(contains('35202-1234567-1'), contains('35202-7654321-0'), contains('35202-9999999-9'), contains('EN-778'), contains('Signature')));
      for (final l in now.dues) {
        expect(signed, contains(Fmt.day(l.day)));
      }
      final statement = statementPapers(now, s, shop: c.shop);
      final r = now.receipt(receipt)!;
      final rest = [
        for (final x in statement) x.words,
        planReceipt(r, s, shop: c.shop).words,
        receiptText(r, s, shop: c.shop),
        instalmentAskText(now, c.shop),
        guarantorAskText(now, now.guarantors.single, c.shop),
        for (final d in await instalmentsDue(repo)) d.say(0),
      ].join('\n').replaceAll('-', '');
      for (final card in ['3520212345671', '3520276543210', '3520299999999', '12345671', '5671']) {
        expect(rest, isNot(contains(card)));
      }
      expect((agreement.length, statement.length), (2, 4));
      final logo = File('assets/brand/app_icon.png').readAsBytesSync();
      expect(await SheetPdf.build('Agreement', agreement, by: '', logo: logo), isNotEmpty);
      expect(await SheetPdf.build('Statement', statement, by: '', logo: logo), isNotEmpty);
    });

    test('a database from before Instalment Plans upgrades with nothing changed, and old backups restore', () async {
      final home = (await repo.accounts()).firstWhere((a) => a.name == 'Personal');
      await repo.addEntry(accountId: home.id, type: EntryType.cashOut, amount: 120, note: 'Milk', occurredAt: today);
      await repo.db.insert('todo_items', TodoItem(id: 'shoes', accountId: home.id, kind: TodoKind.buy, title: 'Shoes', createdAt: today, updatedAt: today).toRow());
      final before = await repo.dump();
      // Back to version 20, which the to-do was published with: without this phase's tables.
      for (final t in [...AppDatabase.instalmentTables, 'account_currencies', ...AppDatabase.cashTables, 'pay_details', 'cash_book_links']) {
        before.remove(t);
        await repo.db.execute('DROP TABLE $t');
      }
      await repo.db.delete('sync_outbox');
      await repo.db.setVersion(20);
      await repo.db.close();

      final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
      repo = LedgerRepository(db, repo.actor);
      expect(await db.getVersion(), AppDatabase.version);
      expect((await repo.entries(accountId: home.id)).single.note, 'Milk');
      for (final t in [...AppDatabase.instalmentTables, 'account_currencies', ...AppDatabase.cashTables, 'pay_details', 'cash_book_links']) {
        expect(await db.query(t), isEmpty);
      }
      expect((await db.query('todo_items')).single['title'], 'Shoes');
      expect(await db.query('sync_outbox'), isEmpty, reason: 'nothing new to upload for old data');

      await InstalmentRepository(repo).saveSettings(InstalmentSettings(accountId: home.id, name: 'City Motors'));
      expect([for (final r in await db.query('sync_outbox')) r['tbl']], ['instalment_settings']);
      await repo.restore(before);
      expect(await db.query('instalment_settings'), isEmpty);
      expect((await repo.entries(accountId: home.id)).single.amount, 120);
    });

    test('sync: a plan waits for migration 0027, then uploads; payments taken offline on two devices both count', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final cloud = _FakeCloud(server, repo.db);
      await Supabase.initialize(
        url: 'http://127.0.0.1:${server.port}',
        publishableKey: 'test',
        authOptions: const FlutterAuthClientOptions(localStorage: EmptyLocalStorage(), detectSessionInUri: false),
      );
      const me = '00000000-0000-4000-8000-000000000010';
      await Supabase.instance.client.auth.recoverSession(
        jsonEncode({
          'access_token': 'test',
          'token_type': 'bearer',
          'user': {
            'id': me,
            'aud': 'authenticated',
            'app_metadata': <String, Object>{},
            'user_metadata': <String, Object>{},
            'created_at': '2026-12-01T00:00:00Z',
          },
        }),
      );

      final p = await plan(draft(16000, fours(4, -10), guarantors: [who('Bilal Khan')]));
      await c.move(p.id, fours(4, 5), what: 'Moved');
      await c.pay(p.id, 4000, money());
      final sync = _Cloud(ledger, ledger.settings);
      await sync.start();
      expect((sync.status, sync.error), (SyncState.synced, null));
      expect(cloud.uploads['instalment_plans'], isNull);
      expect(cloud.uploads['people'], hasLength(2));

      cloud.migrated = true;
      final now = toIso(DateTime.now());
      cloud.theirs['instalment_payments'] = [
        {
          'id': '00000000-0000-4000-8000-0000000000aa',
          'account_id': c.accountId,
          'plan_id': p.id,
          'receipt_id': '00000000-0000-4000-8000-0000000000ab',
          'kind': 'payment',
          'amount': 3000,
          'occurred_at': now,
          'method': 'cash',
          'note': '',
          'entry_id': null,
          'created_by': '00000000-0000-4000-8000-000000000020',
          'created_at': now,
          'updated_at': now,
          'deleted_at': null,
        },
      ];
      sync.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await sync.sync();
      expect((sync.status, sync.error), (SyncState.synced, null));
      expect({for (final t in AppDatabase.instalmentTables) t: cloud.uploads[t]?.length}, {
        'instalment_settings': null,
        'instalment_plans': 1,
        'instalment_people': 2,
        'instalment_changes': 1,
        'instalment_dues': 8,
        'instalment_payments': 1,
      });
      expect((cloud.uploads['instalment_payments']!.single['created_by'], cloud.uploads['instalment_plans']!.single['created_by']), (me, me));
      expect(await repo.db.query('sync_outbox'), isEmpty);
      await c.load();
      expect((c.book.plan(p.id)!.moved, c.book.plan(p.id)!.left, c.book.plan(p.id)!.payments.length), (7000.0, 9000.0, 2));
      sync.dispose();
    });
  });
}
