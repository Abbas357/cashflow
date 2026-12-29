import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/core/config/brand.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/services/cloud_sync.dart';
import 'package:cash_flow/state/bills_controller.dart';
import 'package:cash_flow/state/booking_controller.dart';
import 'package:cash_flow/state/bus_controller.dart';
import 'package:cash_flow/state/clinic_controller.dart';
import 'package:cash_flow/state/committee_controller.dart';
import 'package:cash_flow/state/fee_controller.dart';
import 'package:cash_flow/state/grocery_controller.dart';
import 'package:cash_flow/state/group_controller.dart';
import 'package:cash_flow/state/instalment_controller.dart';
import 'package:cash_flow/state/invoice_controller.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/rent_controller.dart';
import 'package:cash_flow/state/savings_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/state/shop_controller.dart';
import 'package:cash_flow/state/staff_controller.dart';
import 'package:cash_flow/state/tailor_controller.dart';
import 'package:cash_flow/state/todo_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// One write of every type, with the controller that is open while it is made.
final _writes = <String, (AccountType, ChangeNotifier Function(LedgerController), Future<void> Function(dynamic, String))>{
  'bills': (AccountType.bills, BillsController.new, (c, a) => c.addBill(_bill(a))),
  'to-do': (
    AccountType.bills,
    TodoController.new,
    (c, a) => c.save(null, (
      kind: TodoKind.buy,
      title: 'Rice',
      amount: 500.0,
      personId: null,
      dueOn: null,
      dueTime: null,
      important: false,
      note: '',
      repeats: TodoRepeat.never,
      remind: false,
      remindBefore: 0,
      steps: <TodoStepDraft>[],
      removed: <String>{},
    )),
  ),
  'savings': (
    AccountType.savings,
    SavingsController.new,
    (c, a) => c.addGoal(SavingsGoal(id: 'g', accountId: a, name: 'Phone', target: 100, color: 0xFF0369A1, createdAt: _day, updatedAt: _day)),
  ),
  'committee': (
    AccountType.committee,
    CommitteeController.new,
    (c, a) => c.setUp(
      Committee(accountId: a, amount: 5000, startOn: _day, createdAt: _day, updatedAt: _day),
      <NewMember>[(name: 'Sara', phone: '', email: '', shares: 1, person: null)],
    ),
  ),
  'group': (AccountType.group, GroupController.new, (c, a) => c.addMe()),
  'shop': (AccountType.shop, ShopController.new, (c, a) => c.addCategory('Tea', 0xFF0369A1)),
  'rent': (AccountType.rent, RentController.new, (c, a) => c.addUnit('House 1', '')),
  'fees': (AccountType.fees, FeeController.new, (c, a) => c.addGroup('Class 5', 1000.0, 5)),
  'staff': (AccountType.staff, StaffController.new, (c, a) => c.setPayDay(5)),
  'invoices': (AccountType.invoices, InvoiceController.new, (c, a) => c.saveItem(name: 'Tea', price: 10.0)),
  'grocery': (AccountType.grocery, GroceryController.new, (c, a) => c.startMonth(_day, budget: 100.0)),
  'bookings': (AccountType.bookings, BookingController.new, (c, a) => c.saveItem(name: 'Hall', by: ChargeBy.day, rate: 100.0, quantity: 1)),
  'clinic': (AccountType.clinic, ClinicController.new, (c, a) => c.saveDoctor(name: 'Dr Khan', kind: ShareKind.none)),
  'bus': (AccountType.bus, BusController.new, (c, a) => c.saveSettings(BusSettings(accountId: a, name: 'Khan'))),
  'tailor': (AccountType.tailor, TailorController.new, (c, a) => c.saveGarment(name: 'Shirt', price: 100.0, styles: <String>[])),
  'instalments': (AccountType.instalments, InstalmentController.new, (c, a) => c.saveSettings(InstalmentSettings(accountId: a, name: 'Khan'))),
};

class _Cloud extends CloudSync {
  _Cloud(super.ledger, super.settings);

  @override
  bool get available => true;
}

final _day = DateTime(2026, 12);

Bill _bill(String account) =>
    Bill(id: 'b', accountId: account, name: 'Internet', amount: 2500, startsOn: _day, createdAt: _day, updatedAt: _day);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The test binding answers every request with 400; one test here talks to its own cloud.
  HttpOverrides.global = null;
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

  Future<Map<String, Object>> everything() async => {
    for (final t in await ledger.repo.db.query('sqlite_master', columns: ['name'], where: "type = 'table'"))
      t['name'] as String: await ledger.repo.db.query(t['name'] as String),
  };

  Future<void> open(AccountType type) async {
    shared = await ledger.createAccount('Test', type: type);
    await ledger.selectAccount(shared);
  }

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

  test('a new entry never lands in the account that a sync opened in place of its own', () async {
    await ledger.repo.db.delete('accounts', where: 'id = ?', whereArgs: [shared.id]);
    await ledger.syncArrived();
    expect(ledger.current!.id, mine.id);
    final before = await written();
    await expectLater(
      ledger.addEntry(account: shared.id, type: EntryType.cashIn, amount: 250, at: at),
      throwsA(isA<ViewOnly>().having((v) => v.gone, 'gone', true)),
    );
    expect(await written(), before);
  });

  test('a debt is refused for a viewer, and for an account a sync took away', () async {
    await open(AccountType.debt);
    final sara = await ledger.addPerson(name: 'Sara');
    Future<DebtEntry> give(double amount) => ledger.addDebt(person: sara, kind: DebtKind.give, amount: amount, at: at);
    final given = await give(500);

    Future<void> refusesAll() async {
      final before = await everything();
      final refused = throwsA(isA<ViewOnly>());
      await expectLater(give(75), refused);
      await expectLater(ledger.updateDebt(given.copyWith(amount: 900)), refused);
      await expectLater(ledger.deleteDebt(given), refused);
      await expectLater(ledger.addPerson(account: shared.id, name: 'Ali'), refused);
      await expectLater(ledger.updatePerson(sara.copyWith(name: 'Sana')), refused);
      await expectLater(ledger.deletePerson(sara), refused);
      expect(await everything(), before);
    }

    await role(AccountRole.viewer);
    await refusesAll();
    await ledger.repo.db.delete('accounts', where: 'id = ?', whereArgs: [shared.id]);
    await ledger.syncArrived();
    await refusesAll();
  });

  for (final MapEntry(key: name, value: (type, make, write)) in _writes.entries) {
    test('$name: an editor saves, and once view only nothing is written and the reason is shown', () async {
      final shown = <ViewOnly>[];
      ledger.onRefused = shown.add;
      await open(type);
      await role(AccountRole.editor);
      final dynamic c = make(ledger);
      await c.load();
      final empty = await everything();
      await write(c, shared.id);
      final before = await everything();
      expect(before, isNot(empty));
      expect(shown, isEmpty);

      await role(AccountRole.viewer);
      final held = await everything();
      await expectLater(write(c, shared.id), throwsA(isA<ViewOnly>()));
      expect(await everything(), held);
      expect(shown, hasLength(1));
      c.dispose();
    });
  }

  test('a payment is not saved without the line of a cash book that became view only', () async {
    final book = shared;
    await open(AccountType.bills);
    final c = BillsController(ledger);
    await c.load();
    final bill = await c.addBill(_bill(shared.id));
    Future<void> pay() => c.pay(bill: bill, period: _day, amount: 2500, at: at, cashBook: book);
    await ledger.repo.db.update('accounts', {'role': 'viewer'}, where: 'id = ?', whereArgs: [book.id]);
    final before = await everything();
    await expectLater(pay(), throwsA(isA<ViewOnly>().having((v) => v.cashBook, 'cashBook', true)));
    expect(await everything(), before);

    await ledger.repo.db.update('accounts', {'role': 'editor'}, where: 'id = ?', whereArgs: [book.id]);
    await pay();
    expect((await ledger.repo.entries(accountId: book.id)).map((e) => e.signed), [-2500]);
    c.dispose();
  });

  test('a sync that brings nothing but a new role tells the screens', () async {
    var role = 'owner';
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((req) async {
      final members = req.method == 'GET' && req.uri.pathSegments.last == 'account_members';
      final rows = members ? await ledger.repo.db.query('account_members') : const <Map<String, Object?>>[];
      req.response
        ..statusCode = req.method == 'POST' ? 201 : 200
        ..headers.contentType = ContentType.json
        ..write(jsonEncode([for (final m in rows) {...m, 'role': role, 'updated_at': m['joined_at']}]));
      await req.response.close();
    });
    await Supabase.initialize(
      url: 'http://127.0.0.1:${server.port}',
      publishableKey: 'test',
      authOptions: const FlutterAuthClientOptions(localStorage: EmptyLocalStorage(), detectSessionInUri: false),
    );
    await Supabase.instance.client.auth.recoverSession(jsonEncode({
      'access_token': 'test',
      'token_type': 'bearer',
      'user': {
        'id': '00000000-0000-4000-8000-000000000001',
        'aud': 'authenticated',
        'app_metadata': <String, Object>{},
        'user_metadata': <String, Object>{},
        'created_at': '2026-12-01T00:00:00Z',
      },
    }));
    ledger.repo.actor = Actor(ledger.settings.userId, 'Ali');
    await ledger.selectAccount(await ledger.createAccount('Home'));
    final sync = _Cloud(ledger, ledger.settings);
    await sync.start();
    expect(sync.status, SyncState.synced);
    expect(ledger.canEdit, isTrue);

    final seen = ledger.revision;
    await sync.sync();
    expect(ledger.revision, seen, reason: 'nothing arrived');

    role = 'viewer';
    await sync.sync();
    expect(ledger.canEdit, isFalse);
    expect(ledger.revision, seen + 1);
    sync.dispose();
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
