import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/core/utils/formatters.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/bills_repository.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/data/repositories/todo_repository.dart';
import 'package:cash_flow/services/cloud_sync.dart';
import 'package:cash_flow/services/due_sources.dart';
import 'package:cash_flow/services/reminders.dart';
import 'package:cash_flow/services/notifier.dart';
import 'package:cash_flow/state/bills.dart';
import 'package:cash_flow/state/bills_and_todo.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/state/todo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _made = DateTime(2026, 1, 1);

Bill _bill(String name, double amount, DateTime due, {String account = 'a1', BillEvery every = BillEvery.monthly, bool varies = false}) => Bill(
  id: name,
  accountId: account,
  name: name,
  amount: amount,
  varies: varies,
  every: every,
  startsOn: due,
  createdAt: _made,
  updatedAt: _made,
);

TodoDraft _thing(TodoKind kind, String title, double? amount, DateTime? on, {int? time, int before = 0, List<TodoStepDraft> steps = const []}) => (
  kind: kind,
  title: title,
  amount: amount,
  personId: null,
  dueOn: on,
  dueTime: time,
  important: false,
  note: '',
  repeats: TodoRepeat.never,
  remind: true,
  remindBefore: before,
  steps: steps,
  removed: const {},
);

/// The tables of Project, as every version up to Phase 29 made them, with the triggers that ask for an upload.
Future<void> _oldProjectTables(Database db) async {
  const account = 'id TEXT PRIMARY KEY, account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE';
  const stamps = 'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT';
  for (final (table, columns) in [
    ('projects', 'price REAL NOT NULL DEFAULT 0'),
    ('project_headings', 'name TEXT NOT NULL'),
    ('project_price_changes', 'amount REAL NOT NULL'),
    ('project_costs', 'amount REAL NOT NULL'),
    ('project_receipts', 'amount REAL NOT NULL'),
  ]) {
    await db.execute('CREATE TABLE $table ($account, $columns, $stamps)');
    for (final (event, row, op) in [('INSERT', 'NEW', 'upsert'), ('UPDATE', 'NEW', 'upsert'), ('DELETE', 'OLD', 'delete')]) {
      await db.execute(
        "CREATE TRIGGER sync_${table}_$event AFTER $event ON $table WHEN NOT EXISTS (SELECT 1 FROM sync_meta WHERE key = 'applying') "
        "BEGIN INSERT OR REPLACE INTO sync_outbox (tbl, row_id, op) VALUES ('$table', $row.id, '$op'); END",
      );
    }
  }
}

class _Cloud extends CloudSync {
  _Cloud(super.ledger, super.settings);

  @override
  bool get available => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;
  sqfliteFfiInit();

  final today = dayOf(DateTime.now());
  late Directory dir;
  late LedgerRepository repo;
  late LedgerController ledger;

  Future<void> open() async {
    final settings = SettingsController(await SharedPreferences.getInstance());
    final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
    repo = LedgerRepository(db, Actor(settings.userId, 'Ali'));
    ledger = LedgerController(repo, settings);
    await ledger.load();
  }

  /// As a version before Phase 30 saved it.
  Future<Account> savedAs(String name, String code) async {
    final a = await repo.createAccount(name);
    await repo.db.insert('account_types', {'id': 'type-$code', 'account_id': a.id, 'type': code, 'created_at': isoNow(), 'updated_at': isoNow()});
    await ledger.changed();
    return ledger.accounts.firstWhere((x) => x.id == a.id);
  }

  Future<BillsAndTodo> bookOf(String accountId) async {
    final br = BillsRepository(repo);
    return BillsAndTodo(
      BillsBook.of(await br.bills(accountId: accountId), await br.payments(accountId: accountId)),
      TodoBook.of(await TodoRepository(repo).read(accountId), await repo.people(accountId: accountId)),
    );
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('cash_flow_fewer');
    SharedPreferences.setMockInitialValues({});
    Fmt.currency = '';
    await open();
  });

  tearDown(() async {
    await repo.db.close();
    await dir.delete(recursive: true);
  });

  test('the type is saved as bills, one saved as todo is the same type, and project is none that opens', () {
    expect(AccountType.values, hasLength(17));
    expect((AccountType.bills.code, AccountType.bills.label), ('bills', 'Bills, To-do and Subscriptions'));
    expect([for (final code in ['todo', 'bills', null, 'project']) AccountType.fromCode(code)], [AccountType.bills, AccountType.bills, AccountType.expense, null]);
  });

  test('the totals of bills and things to do together: nothing is in two of them', () async {
    final id = (await repo.createAccount('Home', type: AccountType.bills)).id;
    final br = BillsRepository(repo), tr = TodoRepository(repo);
    // Once each, so that the numbers are the same on every day of the year.
    await br.addBill(_bill('Late bill', 2500, dayAfter(today, -2), account: id, every: BillEvery.once));
    await br.addBill(_bill('Due today', 1500, today, account: id, every: BillEvery.once));
    final paid = await br.addBill(_bill('Paid', 700, today, account: id, every: BillEvery.once));
    await br.pay(bill: paid, period: today, amount: 700, at: today);
    await br.addBill(_bill('Netflix', 1000, DateTime(today.year, today.month + 2, 5), account: id));
    await tr.save(id, null, _thing(TodoKind.pay, 'Late', 6500, dayAfter(today, -1)));
    await tr.save(id, null, _thing(TodoKind.pay, 'Later', 4000, dayAfter(today, 80)));
    await tr.save(id, null, _thing(TodoKind.buy, 'Shoes', 5000, null));
    await tr.save(id, null, _thing(TodoKind.other, 'Ask the bank', 9999, today));
    final plot = await tr.save(id, null, _thing(TodoKind.collect, 'The plot', 20000, today));
    await tr.payPart(plot, amount: 12000, day: today);
    final milk = await tr.save(id, null, _thing(TodoKind.buy, 'Milk', 300, today));
    await tr.finish(milk, amount: 250, day: today);

    final book = await bookOf(id);
    expect(book.totals, (toPay: 5500.0, toBuy: 5000.0, toCollect: 8000.0, overdue: 9000.0, late: 2, paidThisMonth: 950.0, done: 2));
    expect((book.bills.perMonth, book.bills.perYear), (1000.0, 12000.0), reason: 'what the bills cost is of the bills alone');
    expect([for (final r in book.open()) (BillsAndTodo.groupOf(r), switch (r) { ListedBill(:final bill) => bill.bill.name, ListedThing(:final thing) => thing.item.title, _ => '' })], [
      (ListGroup.late, 'Late bill'),
      (ListGroup.late, 'Late'),
      (ListGroup.today, 'Due today'),
      (ListGroup.today, 'Ask the bank'),
      (ListGroup.today, 'The plot'),
      (ListGroup.later, 'Netflix'),
      (ListGroup.later, 'Later'),
      (ListGroup.someday, 'Shoes'),
      (ListGroup.settled, 'Paid'),
    ]);
    expect([for (final f in ListFilter.values) book.open(filter: f).length], [4, 1, 1, 5, 1]);
    expect(book.closed(), hasLength(2));
  });

  test('60,000 with 20,000 to collect, 45,000 to buy and pay and a bill of 5,000 before the end leaves 30,000', () {
    final day = DateTime(2027, 3, 10), end = DateTime(2027, 3, 31);
    TodoItem item(TodoKind kind, double amount, DateTime on) => TodoItem(
      id: '$kind$amount',
      accountId: 'a1',
      kind: kind,
      title: 'x',
      amount: amount,
      dueOn: on,
      createdAt: _made,
      updatedAt: _made,
    );
    final todo = TodoBook.of((
      items: [item(TodoKind.collect, 20000, end), item(TodoKind.buy, 40000, day), item(TodoKind.pay, 5000, DateTime(2027, 3, 8))],
      steps: const [],
      payments: const [],
    ), const [], now: day);
    AffordAll left(List<Bill> bills, DateTime to) => BillsAndTodo(BillsBook.of(bills, const [], now: day), todo).afford(60000, to);

    final bills = [_bill('Electricity', 5000, DateTime(2027, 3, 25)), _bill('Rent', 45000, DateTime(2027, 4, 1))];
    expect(left(bills, end), (balance: 60000.0, collect: 20000.0, spend: 45000.0, bills: 5000.0, left: 30000.0, noDay: 0, noAmount: 0));
    expect(left(bills, DateTime(2027, 4, 1)).left, -15000, reason: 'the rent is due on the day chosen');
    expect(left([_bill('Weekly', 100, DateTime(2027, 2, 24), every: BillEvery.weekly)], end).bills, 600, reason: 'two late, and four more to come');
    expect(left([_bill('Gas', 0, DateTime(2027, 3, 20), varies: true)], end).noAmount, 1);
  });

  test('an account saved as todo opens as the one type with everything in it, and stays todo in the database', () async {
    final a = await savedAs('My list', 'todo');
    final tr = TodoRepository(repo);
    final eid = await tr.save(a.id, null, _thing(TodoKind.buy, 'Eid shopping', null, today, steps: [(id: null, title: 'Clothes', amount: 10000), (id: null, title: 'Shoes', amount: 5000)]));
    await tr.payPart(eid, amount: 4000, day: today);
    final done = await tr.save(a.id, null, _thing(TodoKind.pay, 'Gas', 300, today));
    await tr.finish(done, amount: 300, day: today);
    await repo.db.close();
    await open();

    final now = ledger.accounts.firstWhere((x) => x.id == a.id);
    expect((now.type, now.canEdit), (AccountType.bills, true));
    var book = await bookOf(a.id);
    expect((book.todo.state(eid)!.steps.length, book.todo.state(eid)!.left, book.todo.done.single.id), (2, 11000.0, done));
    // A bill beside them, and a rename: the type's row is left as it was, for older versions.
    await BillsRepository(repo).addBill(_bill('Internet', 2500, today, account: a.id));
    await ledger.renameAccount(now, 'Home');
    book = await bookOf(a.id);
    expect((book.bills.bills.length, book.open().length), (1, 2));
    expect((await repo.db.query('account_types', where: 'account_id = ?', whereArgs: [a.id])).single['type'], 'todo');
  });

  test('a bill and a thing to do in one account remind under the keys and at the times they had', () async {
    final id = (await savedAs('Home', 'todo')).id;
    final due = dayAfter(today, 5);
    final bill = await BillsRepository(repo).addBill(_bill('Internet', 2500, due, account: id));
    final thing = await TodoRepository(repo).save(id, null, _thing(TodoKind.buy, 'Shoes', 4500, due, time: 1050, before: 1));
    final items = [
      for (final (type, source) in dueSources)
        if (type == AccountType.bills) ...await source(repo),
    ];
    expect({for (final d in items) d.key}, {'bill:${bill.id}:${dayCode(due)}', 'todo:$thing:${dayCode(due)}:1050'});
    final plan = Reminders.plan(items, DateTime(today.year, today.month, today.day));
    DateTime at(int before, int hour, [int minute = 0]) => DateTime(due.year, due.month, due.day - before, hour, minute);
    expect([for (final p in plan.where((p) => p.$5 == null).take(4)) p.$2], [at(3, 10), at(0, 9), at(0, 13), at(0, 18)]);
    expect([for (final p in plan.where((p) => p.$5 == thingAddress(id, thing)).take(2)) p.$2], [at(1, 10), at(0, 17, 30)]);
  });

  test('a database and a backup with a Project account open and restore, the rest as before, and the sync goes on', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final asked = <String>{};
    server.listen((req) async {
      asked.add(req.uri.pathSegments.last);
      await utf8.decoder.bind(req).join();
      if (req.method == 'POST') req.response.statusCode = 201;
      req.response.headers.contentType = ContentType.json;
      req.response.write(
        req.uri.pathSegments.last == 'account_members'
            ? jsonEncode([for (final m in await repo.db.query('account_members')) {...m, 'updated_at': m['joined_at']}])
            : '[]',
      );
      await req.response.close();
    });
    const me = '00000000-0000-4000-8000-000000000030';
    await Supabase.initialize(
      url: 'http://127.0.0.1:${server.port}',
      publishableKey: 'test',
      authOptions: const FlutterAuthClientOptions(localStorage: EmptyLocalStorage(), detectSessionInUri: false),
    );
    await Supabase.instance.client.auth.recoverSession(
      jsonEncode({
        'access_token': 'test',
        'token_type': 'bearer',
        'user': {'id': me, 'aud': 'authenticated', 'app_metadata': <String, Object>{}, 'user_metadata': <String, Object>{}, 'created_at': '2026-12-01T00:00:00Z'},
      }),
    );

    final home = ledger.accounts.firstWhere((a) => a.isCashBook);
    await repo.addEntry(accountId: home.id, type: EntryType.cashOut, amount: 120, note: 'Milk', occurredAt: today);
    await _oldProjectTables(repo.db);
    final house = await savedAs('House', 'project');
    Map<String, Object?> cost(String id) => {'id': id, 'account_id': house.id, 'amount': 85000.0, 'created_at': isoNow(), 'updated_at': isoNow()};
    await repo.db.insert('project_costs', cost('c1'));
    // As an older version wrote its backups: with the tables of Project in them.
    final backup = {...await repo.dump(), 'project_costs': [cost('c1')], 'projects': <Map<String, Object?>>[]};
    await repo.db.close();
    await open();

    final old = ledger.accounts.firstWhere((a) => a.id == house.id);
    expect((old.type, old.isProject, old.role.canManage), (null, true, true));
    expect((await repo.entries(accountId: home.id)).single.note, 'Milk');
    expect((await repo.db.query('project_costs')).single['amount'], 85000, reason: 'the app deletes nothing');

    final sync = _Cloud(ledger, ledger.settings);
    await sync.start();
    expect((sync.status, sync.error, sync.pending, sync.rejected), (SyncState.synced, null, 0, 0));
    expect(asked, contains('entries'));
    expect(asked.where((t) => t.startsWith('project')), isEmpty);
    expect((await repo.db.query('sync_outbox')).map((r) => r['tbl']), ['project_costs'], reason: 'only what nobody asks for any more waits');
    sync.dispose();

    await repo.restore(backup);
    await ledger.changed();
    expect(ledger.accounts.firstWhere((a) => a.id == house.id).isProject, isTrue);
    expect((await repo.entries(accountId: home.id)).single.amount, 120);
    await ledger.deleteAccount(ledger.accounts.firstWhere((a) => a.id == house.id));
    expect(ledger.accounts.any((a) => a.id == house.id), isFalse);
    expect(await repo.entries(accountId: home.id), hasLength(1));
  });
}
