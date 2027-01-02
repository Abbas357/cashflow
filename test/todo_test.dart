import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/core/utils/days.dart';
import 'package:cash_flow/core/utils/formatters.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/data/repositories/todo_repository.dart';
import 'package:cash_flow/services/cloud_sync.dart';
import 'package:cash_flow/services/notifier.dart';
import 'package:cash_flow/services/reminders.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/state/todo_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The cloud's REST API: without migration 0026 until [migrated].
class _FakeCloud {
  final Database db;
  bool migrated = false;
  final uploads = <String, List<Map<String, dynamic>>>{};
  final theirs = <String, List<Map<String, dynamic>>>{};

  /// The ids sent as made by a repeat, which the cloud keeps only when it has none with that id.
  final made = <Object?>{};

  _FakeCloud(HttpServer server, this.db) {
    server.listen(_answer);
  }

  Future<void> _answer(HttpRequest req) async {
    final body = await utf8.decoder.bind(req).join();
    final table = req.uri.pathSegments.last;
    final res = req.response..headers.contentType = ContentType.json;
    if (req.uri.pathSegments.contains('rpc') || req.uri.pathSegments.contains('functions')) {
      res.write('[]');
    } else if (table.startsWith('todo') && !migrated) {
      res.statusCode = 404;
      res.write(jsonEncode({'code': 'PGRST205', 'message': "Could not find the table 'public.$table'"}));
    } else if (req.method == 'POST') {
      final sent = jsonDecode(body);
      final rows = sent is List ? sent.cast<Map<String, dynamic>>() : [sent as Map<String, dynamic>];
      (uploads[table] ??= []).addAll(rows);
      if ('${req.headers['prefer']}'.contains('ignore-duplicates')) made.addAll([for (final r in rows) r['id']]);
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

TodoDraft draft(
  TodoKind kind,
  String title, {
  double? amount,
  DateTime? on,
  int? time,
  TodoRepeat repeats = TodoRepeat.never,
  bool remind = true,
  int before = 0,
  bool important = false,
  List<TodoStepDraft> steps = const [],
  Set<String> removed = const {},
}) => (
  kind: kind,
  title: title,
  amount: amount,
  personId: null,
  dueOn: on,
  dueTime: time,
  important: important,
  note: '',
  repeats: repeats,
  remind: remind,
  remindBefore: before,
  steps: steps,
  removed: removed,
);

void main() {
  test('repeats are counted from the start: the 31st falls on the last day of a shorter month and comes back', () {
    final from = DateTime(2027, 1, 31);
    DateTime month(DateTime after) => nextTodoDay(from, TodoRepeat.month, after);
    expect(month(from), DateTime(2027, 2, 28));
    expect(month(DateTime(2027, 2, 28)), DateTime(2027, 3, 31));
    expect(month(DateTime(2027, 5, 3)), DateTime(2027, 5, 31), reason: 'finished late: never a day already gone');
    expect(nextTodoDay(from, TodoRepeat.day, DateTime(2027, 2, 3)), DateTime(2027, 2, 4));
    expect(nextTodoDay(from, TodoRepeat.week, DateTime(2027, 2, 7)), DateTime(2027, 2, 14));
    expect(nextTodoDay(from, TodoRepeat.week, DateTime(2027, 2, 6)), DateTime(2027, 2, 7));
    expect(nextTodoDay(DateTime(2028, 2, 29), TodoRepeat.year, DateTime(2028, 3, 1)), DateTime(2029, 2, 28));
    expect(nextTodoDay(DateTime(2028, 2, 29), TodoRepeat.year, DateTime(2031, 6, 1)), DateTime(2032, 2, 29));
  });

  test('reminders: a time of its own is one reminder on the day, and every other type keeps its hours', () {
    final due = DateTime(2027, 5, 10);
    expect(Reminders.times(due).take(5), [
      (DateTime(2027, 5, 9, 10), 1),
      (DateTime(2027, 5, 10, 9), 0),
      (DateTime(2027, 5, 10, 13), 0),
      (DateTime(2027, 5, 10, 18), 0),
      (DateTime(2027, 5, 11, 10), -1),
    ]);
    expect(Reminders.times(due, before: 0, time: 17 * 60 + 30).take(3), [
      (DateTime(2027, 5, 10, 17, 30), 0),
      (DateTime(2027, 5, 11, 10), -1),
      (DateTime(2027, 5, 12, 10), -2),
    ]);
    expect(Reminders.times(due, before: 3, time: 540).first, (DateTime(2027, 5, 7, 10), 3));
    expect(Reminders.times(due, before: 0, time: 540).skip(1), Reminders.times(due, before: 0).skip(3), reason: 'late as the others');
    expect(readThingAddress(thingAddress('a1', 'b2')), ('a1', 'b2'));
    expect([for (final s in [null, '', '/account/a1', '/settings?open=b2']) readThingAddress(s)], everyElement(isNull));
  });

  group('on the device', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = null;
    sqfliteFfiInit();

    final today = dayOf(DateTime.now());
    late Directory dir;
    late LedgerRepository repo;
    late LedgerController ledger;
    late Account home;
    late TodoController c;

    TodoState of(String id) => c.book.state(id)!;

    Future<List<Entry>> lines() => repo.entries(accountId: home.id);

    /// The same moment on another device: this one's books, in a database of its own.
    Future<TodoRepository> otherDevice(String user) async {
      final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/other.db');
      final other = LedgerRepository(db, Actor(user, 'Sara'));
      await other.restore(await repo.dump());
      addTearDown(db.close);
      return TodoRepository(other);
    }

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('cash_flow_todo');
      SharedPreferences.setMockInitialValues({});
      final settings = SettingsController(await SharedPreferences.getInstance());
      final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
      repo = LedgerRepository(db, Actor(settings.userId, 'Ali'));
      ledger = LedgerController(repo, settings);
      await ledger.load();
      home = ledger.accounts.firstWhere((a) => a.isCashBook);
      await ledger.selectAccount(await ledger.createAccount('My list', type: AccountType.bills));
      c = TodoController(ledger);
      await c.load();
      Fmt.currency = '';
    });

    tearDown(() async {
      c.dispose();
      await repo.db.close();
      await dir.delete(recursive: true);
    });

    test('Eid shopping of 10,000 and 5,000 is 15,000; finished at 16,200 it writes one Cash Out and is 1,200 over; undo takes it back', () async {
      final id = await c.save(
        null,
        draft(TodoKind.buy, 'Eid shopping', amount: 99, on: today, steps: [(id: null, title: 'Clothes', amount: 10000), (id: null, title: 'Shoes', amount: 5000)]),
      );
      expect((of(id).planned, c.book.totals.buy, of(id).item.amount), (15000.0, 15000.0, null), reason: 'the steps stand in place of the amount');
      await c.tick(of(id).steps.first.id, true);
      expect((of(id).stepsDone, of(id).left), (1, 15000.0));

      await c.finish(id, amount: 16200, cashBook: home.id);
      final line = (await lines()).single;
      expect((line.type, line.amount, line.note), (EntryType.cashOut, 16200.0, 'Eid shopping'));
      expect((of(id).finished, of(id).over, c.book.totals.buy, c.nameOf(of(id).item.finishedBy)), (true, 1200.0, 0.0, 'You'));
      expect((await c.lastCashBook())?.id, home.id);
      await expectLater(c.finish(id, amount: 1), throwsA(isA<TodoRefused>()), reason: 'a second tap does nothing');

      await c.reopen(id);
      expect(((await lines()).length, of(id).isOpen, of(id).left, of(id).payments.length), (0, true, 15000.0, 0));
      await c.finish(id, amount: 15000);
      expect((of(id).over, of(id).payments.single.amount, (await lines()).length), (0.0, 15000.0, 0), reason: 'no line unless asked');

      // Steps are changed, added and taken away on the form; one that somebody added meanwhile stays.
      await c.reopen(id);
      final [clothes, shoes] = of(id).steps;
      await c.save(id, draft(TodoKind.buy, 'Eid shopping', amount: 700, on: today, steps: [(id: null, title: 'Gifts', amount: null), (id: clothes.id, title: 'Clothes', amount: null)], removed: {shoes.id}));
      expect(([for (final s in of(id).steps) (s.title, s.done)].join(), of(id).planned), ('(Gifts, false)(Clothes, true)', 700.0));
      await c.save(id, draft(TodoKind.buy, 'Eid shopping', on: today));
      expect(of(id).steps, hasLength(2));
    });

    test('20,000 to collect with 12,000 received has 8,000 left, and finishes when it comes; it can end with something left over', () async {
      final id = await c.save(null, draft(TodoKind.collect, 'The rest of the plot', amount: 20000, on: today), name: 'Ali Raza', phone: '0300 1234567');
      expect(await c.payPart(id, amount: 12000, day: dayAfter(today, -2), cashBook: home.id), (finished: false, next: null));
      expect((of(id).left, c.book.totals.collect, of(id).isOpen), (8000.0, 8000.0, true));
      expect((await lines()).single.note, 'The rest of the plot: Ali Raza');
      expect(todoAskText(of(id)), 'Hello Ali, a reminder: 8,000 for "The rest of the plot" is to be collected today. Thank you.');
      const pay = PayDetails(details: 'Meezan Bank 0123');
      expect(todoAskText(of(id), pay: pay), endsWith('\n\nHow to pay:\nMeezan Bank 0123'));
      final drill = await c.save(null, draft(TodoKind.collect, 'Drill', on: today), name: 'Ali Raza');
      expect(todoAskText(of(drill), pay: pay), todoAskText(of(drill)), reason: 'a thing to get back asks for no money');
      await c.delete(drill);
      expect((await c.payPart(id, amount: 8000, day: today, cashBook: home.id)).finished, isTrue);
      expect((of(id).finished, of(id).over, of(id).paid), (true, 0.0, 20000.0));
      expect([for (final e in await lines()) e.type], [EntryType.cashIn, EntryType.cashIn]);

      await c.reopen(id);
      expect((of(id).left, (await lines()).single.amount), (8000.0, 12000.0), reason: 'the part before stays, with its line');
      await c.finish(id, amount: 0);
      expect((of(id).finished, of(id).over, of(id).paid), (true, -8000.0, 12000.0));
      await c.reopen(id);
      await c.takeBackPart(of(id).payments.single);
      expect((of(id).left, (await lines()).length), (20000.0, 0));
      expect([for (final p in c.book.named) p.name], ['Ali Raza']);

      await c.payPart(id, amount: 100, day: today);
      await expectLater(c.save(id, draft(TodoKind.pay, 'The rest of the plot', amount: 20000, on: today)), throwsA(isA<TodoRefused>()), reason: 'its money came in');
      final ali = of(id).person!;
      await c.save(id, draft(TodoKind.collect, 'The rest of the plot', amount: 20000, on: today), person: ali, phone: '');
      expect(of(id).person?.phone, '');
    });

    test('two devices that finish one offline with the same cash book write one line, and undo takes it away', () async {
      final id = await c.save(null, draft(TodoKind.buy, 'Fridge', amount: 40000, on: today));
      final sara = await otherDevice('sara');
      await c.finish(id, amount: 40000, cashBook: home.id);
      await sara.finish(id, amount: 40000, day: today, cashBook: home.id);
      final mine = (await lines()).single;
      expect((await sara.ledger.entries(accountId: home.id)).single.id, mine.id);
      // The payment that came last may name another line, or none.
      await repo.db.update('todo_payments', {'entry_id': null});
      await c.load();
      await c.reopen(id);
      expect(await lines(), isEmpty);
      await c.finish(id, amount: 39000, cashBook: home.id);
      expect(((await lines()).single.amount, (await lines()).single.id == mine.id), (39000.0, false));
    });

    test('put off or brought forward, a repeating one keeps its days, also when its time is changed', () async {
      final from = DateTime(today.year + 1, 1, 31), feb = DateTime(today.year + 1, 3, 0), mar = DateTime(today.year + 1, 3, 31);
      final first = await c.save(null, draft(TodoKind.pay, 'School fee', amount: 100, on: from, repeats: TodoRepeat.month));
      await c.finish(first, amount: 100, day: from);
      final second = c.book.open.single.id;
      expect(of(second).item.dueOn, feb);
      await c.save(second, draft(TodoKind.pay, 'School fee', amount: 100, on: feb, time: 1020, repeats: TodoRepeat.month));
      await c.finish(second, amount: 100, day: feb);
      final third = c.book.open.single.id;
      expect((of(third).item.dueOn, of(third).item.dueTime), (mar, 1020));

      await c.move(third, DateTime(today.year + 1, 3, 26), null);
      final april = DateTime(today.year + 1, 4, 30);
      expect([for (final (day, _) in of(third).amountsTo(april)) day], [DateTime(today.year + 1, 3, 26), april], reason: 'not again on the 31st');
      expect(await c.finish(third, amount: 100, day: DateTime(today.year + 1, 3, 26)), april);
    });

    test('60,000 with 20,000 to collect and 45,000 to buy and pay by the end of the month leaves 35,000', () async {
      final end = DateTime(today.year, today.month + 1, 0);
      await repo.addEntry(accountId: home.id, type: EntryType.cashIn, amount: 60000, occurredAt: today);
      await c.save(null, draft(TodoKind.collect, 'Rent of the shop', amount: 20000, on: end));
      await c.save(null, draft(TodoKind.buy, 'Fridge', amount: 40000, on: today));
      final late = await c.save(null, draft(TodoKind.pay, 'Electrician', amount: 5000, on: dayAfter(today, -3)));
      await c.save(null, draft(TodoKind.pay, 'After the month', amount: 7000, on: dayAfter(end, 1)));
      final someday = await c.save(null, draft(TodoKind.buy, 'A car', amount: 900000));
      await c.save(null, draft(TodoKind.other, 'Ask about the loan', amount: 1000, on: today));
      await c.load();
      final balance = c.balances.firstWhere((b) => b.$1.id == home.id).$2;
      expect(c.book.afford(balance, end), (balance: 60000.0, collect: 20000.0, spend: 45000.0, left: 35000.0, noDay: 1));
      expect((of(late).group, of(late).days, of(someday).group, of(someday).isLate), (TodoGroup.late, -3, TodoGroup.someday, false));
      expect(c.book.totals, (buy: 940000.0, collect: 20000.0, pay: 12000.0), reason: 'Other is in no total');

      await c.drop(someday);
      expect((of(someday).dropped, c.book.totals.buy, c.book.done.single.id), (true, 40000.0, someday));
      await c.reopen(someday);
      expect(of(someday).isOpen, isTrue);
      // Weekly from today: counted on each of its days, as finishing it would make them.
      await c.save(null, draft(TodoKind.pay, 'Gardener', amount: 100, on: today, repeats: TodoRepeat.week));
      expect(c.book.afford(0, dayAfter(today, 15)).spend, c.book.open.where((s) => s.item.dueOn != null && !s.item.dueOn!.isAfter(dayAfter(today, 15)) && s.kind != TodoKind.collect && s.kind != TodoKind.other).fold(0.0, (s, x) => s + x.left) + 200);
      final months = c.book.comingUp();
      expect((months.first.from, months.first.pay, months.length), (null, 5000.0, 13));
      expect((c.book.beyond().noDay.buy, c.book.finishedIn(null).length), (900000.0, 0));
    });

    test('a monthly one is made once when two devices finish it offline, with its steps, and undo takes back only an untouched one', () async {
      final year = today.year - 1, first = DateTime(year, 1, 31);
      final id = await c.save(
        null,
        draft(TodoKind.pay, 'School fee', on: first, time: 600, repeats: TodoRepeat.month, steps: [(id: null, title: 'Sara', amount: 3000), (id: null, title: 'Omar', amount: 2500)]),
      );
      final sara = await otherDevice('sara');
      final day = DateTime(year, 2, 3);
      final next = nextTodoDay(first, TodoRepeat.month, day);
      expect(next, DateTime(year, 3, 0));
      expect(await c.finish(id, amount: 5500, day: day), next);
      expect(await sara.finish(id, amount: 5500, day: day), next);
      final here = await TodoRepository(repo).read(c.accountId), there = await sara.read(c.accountId);
      Set<String> ids(TodoRows r) => {for (final i in r.items) i.id, for (final s in r.steps) s.id, for (final p in r.payments) p.id};
      expect(ids(here), ids(there));
      expect((here.items.length, here.steps.length, here.payments.length), (2, 4, 1));
      final made = c.book.open.single;
      expect((made.item.afterId, made.planned, made.stepsDone, made.item.dueTime, made.item.repeatFrom), (id, 5500.0, 0, 600, first));

      await c.reopen(id);
      expect([for (final s in c.book.open) s.id], [id], reason: 'the next one goes while nobody has touched it');
      await c.finish(id, amount: 5500, day: day);
      expect((c.book.open.single.id, c.book.open.single.steps.length), (made.id, 2), reason: 'and comes back as the same one');
      // Put off and with a later hour, only this one moves: the one after it keeps the last day of the month.
      await c.move(made.id, DateTime(year, 3, 4), 1080);
      expect(await c.drop(made.id, goOn: true), nextTodoDay(first, TodoRepeat.month, today));
      expect((c.book.open.single.item.dueTime, c.book.open.length), (600, 1));
      await c.reopen(id);
      expect(c.book.state(made.id), isNotNull, reason: 'changed since, so it stays');
      await c.delete(made.id);
      expect(c.book.state(made.id), isNull);
    });

    test('one at 17:30 reminds at 17:30 with its address, and not once it is finished; with no day, or told not to, never', () async {
      final on = dayAfter(today, 2);
      final id = await c.save(null, draft(TodoKind.buy, 'school shoes', amount: 4500, on: on, time: 17 * 60 + 30));
      final morning = await c.save(null, draft(TodoKind.other, 'Call the bank', on: on, before: 1));
      await c.save(null, draft(TodoKind.pay, 'Quiet', amount: 10, on: on, remind: false));
      await c.save(null, draft(TodoKind.buy, 'A car', amount: 900000));
      List<PlannedReminder> plan(List<DueItem> due, String of) => [for (final p in Reminders.plan(due, DateTime.now())) if (p.$5 == thingAddress(c.accountId, of)) p];
      var due = await todoDue(repo);
      expect(due, hasLength(2));
      final at = DateTime(on.year, on.month, on.day, 17, 30);
      expect((plan(due, id).first.$2, plan(due, id).first.$3, plan(due, id).first.$4), (at, 'My list', 'Today at 05:30 PM: Buy school shoes, 4,500'));
      expect([for (final p in plan(due, morning).take(2)) (p.$2, p.$4)], [
        (DateTime(on.year, on.month, on.day - 1, 10), 'Tomorrow: Call the bank'),
        (DateTime(on.year, on.month, on.day, 9), 'Today: Call the bank'),
      ]);
      await c.finish(id, amount: 4500);
      await c.move(morning, dayAfter(on, 7), null);
      due = await todoDue(repo);
      expect((due.single.key, plan(due, id).length), ('todo:$morning:${dayCode(dayAfter(on, 7))}:', 0));
    });

    test('someone else finishing one is told once, and an account seen for the first time is only noted', () async {
      final id = await c.save(null, draft(TodoKind.buy, 'Buy school shoes', amount: 5000));
      final mine = await c.save(null, draft(TodoKind.pay, 'Milk', amount: 100));
      final (told, first) = finishedByOthers(c.accountId, c.book, const {}, me: 'me');
      expect(first, isEmpty);
      await c.finish(mine, amount: 100);
      await repo.db.update('todo_items', {'finished_by': 'me'}, where: 'id = ?', whereArgs: [mine]);
      final sara = TodoRepository(LedgerRepository(repo.db, const Actor('sara', 'Sara')));
      await sara.finish(id, amount: 4500, day: DateTime.now());
      await c.load();
      final (now, news) = finishedByOthers(c.accountId, c.book, told, me: 'me');
      expect(finishedText('Sara', news), 'Sara finished: Buy school shoes, 4,500');
      expect(finishedByOthers(c.accountId, c.book, now, me: 'me').$2, isEmpty);
      expect(finishedByOthers(c.accountId, c.book, const {}, me: 'me').$2, isEmpty);
    });

    test('a database from before the to-do upgrades with nothing changed, and old backups restore', () async {
      await repo.addEntry(accountId: home.id, type: EntryType.cashOut, amount: 120, note: 'Milk', occurredAt: today);
      final before = await repo.dump();
      // Back to version 19: without this phase's tables and those after it.
      for (final t in [...AppDatabase.todoTables, ...AppDatabase.instalmentTables, 'account_currencies', ...AppDatabase.cashTables, 'pay_details', 'cash_book_links']) {
        before.remove(t);
        await repo.db.execute('DROP TABLE $t');
      }
      await repo.db.delete('sync_outbox');
      await repo.db.setVersion(19);
      await repo.db.close();

      final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
      repo = LedgerRepository(db, repo.actor);
      expect(await db.getVersion(), AppDatabase.version);
      expect((await repo.entries(accountId: home.id)).single.note, 'Milk');
      for (final t in AppDatabase.todoTables) {
        expect(await db.query(t), isEmpty);
      }
      expect(await db.query('sync_outbox'), isEmpty, reason: 'nothing new to upload for old data');

      await TodoRepository(repo).save(home.id, null, draft(TodoKind.buy, 'Shoes'));
      expect([for (final r in await db.query('sync_outbox')) r['tbl']], ['todo_items']);
      await repo.restore(before);
      expect(await db.query('todo_items'), isEmpty);
      expect((await repo.entries(accountId: home.id)).single.amount, 120);
    });

    test('sync: the list waits for migration 0026, then uploads as the person signed in, and takes what comes back', () async {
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
      final id = await c.save(null, draft(TodoKind.buy, 'Shoes', on: today, time: 1050, repeats: TodoRepeat.week, steps: [(id: null, title: 'Size 9', amount: 300)]));
      await c.finish(id, amount: 300);
      final sync = _Cloud(ledger, ledger.settings);
      await sync.start();
      expect((sync.status, sync.error, cloud.uploads['todo_items']), (SyncState.synced, null, null));

      cloud.migrated = true;
      final next = c.book.open.single;
      final stamp = DateTime.now().toUtc().add(const Duration(minutes: 1)).toIso8601String();
      cloud.theirs['todo_items'] = [
        {...next.item.toRow(), 'finished_on': dayCode(today), 'finished_by': 'sara', 'updated_at': stamp, 'deleted_at': null},
      ];
      sync.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await sync.sync();
      expect((sync.status, sync.error), (SyncState.synced, null));
      expect({for (final t in AppDatabase.todoTables) t: cloud.uploads[t]?.length}, {'todo_items': 2, 'todo_steps': 2, 'todo_payments': 1});
      expect(cloud.uploads['todo_items']!.firstWhere((r) => r['id'] == id)['finished_by'], me);
      expect(cloud.uploads['todo_payments']!.single['created_by'], me);
      expect(await repo.db.query('sync_outbox'), isEmpty);
      expect(cloud.made, {next.id, next.steps.single.id}, reason: 'it must not open again what someone finished');
      await c.load();
      expect((of(next.id).item.finishedBy, of(next.id).item.dueTime, c.book.open.length), ('sara', 1050, 0));
      sync.dispose();
    });
  });
}
