import 'package:cash_flow/core/utils/formatters.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/data/repositories/todo_repository.dart';
import 'package:cash_flow/services/day_note.dart';
import 'package:cash_flow/services/due_sources.dart';
import 'package:cash_flow/services/reminders.dart';
import 'package:cash_flow/state/bills_controller.dart';
import 'package:cash_flow/state/booking_controller.dart';
import 'package:cash_flow/state/committee_controller.dart';
import 'package:cash_flow/state/fee_controller.dart';
import 'package:cash_flow/state/instalment_controller.dart';
import 'package:cash_flow/state/invoice_controller.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/rent_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/state/shop_controller.dart';
import 'package:cash_flow/state/staff_controller.dart';
import 'package:cash_flow/state/today.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final _day = DateTime(2027, 1, 10);

DueItem _due(String account, double amount, int days, {bool collect = false}) => DueItem(
  key: '$account:$amount',
  due: dayAfter(_day, days),
  title: account,
  account: account,
  say: (_) => 'x',
  amount: amount,
  collect: collect,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  final today = dayOf(DateTime.now());
  late LedgerRepository repo;
  late LedgerController ledger;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController(await SharedPreferences.getInstance());
    repo = LedgerRepository(await AppDatabase.openWith(databaseFactoryFfi, inMemoryDatabasePath), const Actor('user-1', 'Ali'));
    ledger = LedgerController(repo, settings);
    await ledger.load();
  });

  tearDown(() => repo.db.close());

  test('18,500 to pay against 12,000 is short by 6,500; what may come and another currency are not counted', () {
    const rupees = (code: 'PKR', symbol: 'Rs'), dollars = (code: 'USD', symbol: r'$');
    Account account(String id, AccountType type) =>
        Account(id: id, name: id, typeCode: type.code, ownerId: 'user-1', createdAt: _day, updatedAt: _day);
    final books = [account('home', AccountType.expense), account('shop', AccountType.shop)];
    TodayBook of(List<DueItem> items, {double home = 7000}) => TodayBook.of(
      today: _day,
      accounts: [
        (rupees, [...books, account('bills', AccountType.bills), account('staff', AccountType.staff), account('rent', AccountType.rent)]),
        (dollars, [account('abroad', AccountType.bills)]),
      ],
      totals: {'home': (home, 0, 1), 'shop': (6000, 1000, 2)},
      written: {'home': (300, 0, 1), 'shop': (0, 200.5, 1)},
      items: items,
    );

    final items = [_due('bills', 5000, -3), _due('staff', 13500, 4), _due('rent', 9000, 2, collect: true), _due('bills', 700, 8), _due('abroad', 40, 1)];
    final book = of(items);
    final cash = book.cash.single;
    expect((cash.total, cash.cashIn, cash.cashOut), (12000.0, 300.0, 200.5));
    final short = book.shortfalls.single;
    expect((short.pay, short.cash, short.short, short.collect), (18500.0, 12000.0, 6500.0, 9000.0));
    expect((book.leftOut.single.currency, book.leftOut.single.pay), (dollars, 40.0));
    expect([for (final g in DueGroup.values) book.groups[g]!.length], [1, 0, 3, 1]);
    expect([for (final s in book.sums([DueGroup.week])) (s.currency.code, s.pay, s.collect)], [('PKR', 13500.0, 9000.0), ('USD', 40.0, 0.0)]);
    expect(of(items, home: 13500).shortfalls, isEmpty, reason: 'exactly enough');
    expect(of([_due('bills', 700, 8)], home: -9000).shortfalls, isEmpty, reason: 'nothing to pay in the next 7 days');
    expect(of([_due('bills', 700, 31)]).nothingDue, isTrue);
  });

  test('each type gives the amount and the side of its own book, to a viewer too, who gets no reminder', () async {
    final now = DateTime.now();
    final wanted = <AccountType, Set<(double?, bool)>>{};
    Future<Account> open(AccountType type, Set<(double?, bool)> due) async {
      wanted[type] = due;
      final a = await ledger.createAccount(type.name, type: type);
      await ledger.selectAccount(a);
      return a;
    }

    final soon = dayAfter(today, 3);
    final loans = await open(AccountType.debt, {(900, true), (400, false)});
    for (final (name, kind, amount) in [('Sara', DebtKind.give, 900.0), ('Omar', DebtKind.take, 400.0)]) {
      await ledger.addDebt(person: await repo.addPerson(accountId: loans.id, name: name), kind: kind, amount: amount, at: now, dueOn: soon);
    }

    final till = await open(AccountType.shop, {(1500, true)});
    final shop = ShopController(ledger);
    await shop.load();
    final rice = await shop.addProduct(
      ShopProduct(id: '', accountId: till.id, name: 'Rice', price: 500, cost: 400),
      opening: 20,
    );
    shop.addToTicket(rice, quantity: 4);
    shop.setCustomer((await shop.addPerson(name: 'Sara')).id);
    await shop.charge(paid: 500, dueOn: soon);

    final round = await open(AccountType.committee, {(10000, true)});
    final committee = CommitteeController(ledger);
    await committee.load();
    await committee.setUp(Committee(accountId: round.id, amount: 5000, startOn: today, createdAt: now, updatedAt: now), [
      for (final n in ['Sara', 'Omar']) (name: n, phone: '', email: '', shares: 1, person: null),
    ]);

    final home = await open(AccountType.bills, {(2500, false), (4500, false), (800, true), (null, false)});
    final bills = BillsController(ledger);
    await bills.load();
    await bills.addBill(Bill(id: '', accountId: home.id, name: 'Internet', amount: 2500, startsOn: soon, createdAt: now, updatedAt: now));
    for (final (kind, amount) in [(TodoKind.buy, 4500.0), (TodoKind.collect, 800.0), (TodoKind.other, 300.0)]) {
      await TodoRepository(repo).save(home.id, null, (
        kind: kind,
        title: 'x',
        amount: amount,
        personId: null,
        dueOn: soon,
        dueTime: null,
        important: false,
        note: '',
        repeats: TodoRepeat.never,
        remind: false,
        remindBefore: 0,
        steps: const [],
        removed: const {},
      ));
    }

    await open(AccountType.rent, {(25000, true)});
    final rent = RentController(ledger);
    await rent.load();
    await rent.addTenancy(newUnit: (name: 'House 1', address: ''), newPerson: (name: 'Ali', phone: ''), rent: 25000, dueDay: today.day, startOn: today);

    await open(AccountType.fees, {(3000, true)});
    final fees = FeeController(ledger);
    await fees.load();
    await fees.addMembers(
      newGroup: (name: 'Class 5', fee: 1500, dueDay: today.day),
      people: [for (final n in ['Sara', 'Omar']) (personId: null, name: n, phone: '')],
      joinedOn: today,
    );

    await open(AccountType.staff, {(40000, false)});
    final staff = StaffController(ledger);
    await staff.load();
    await staff.addMember(name: 'Bilal', salary: 40000, joinedOn: DateTime(today.year, today.month));

    await open(AccountType.invoices, {(2000, true)});
    final invoices = InvoiceController(ledger);
    await invoices.load();
    await invoices.save(
      newPerson: (name: 'Ali', phone: '', email: ''),
      issuedOn: today,
      dueOn: soon,
      lines: [(what: 'Logo', quantity: 2, price: 1000)],
      issue: true,
    );

    await open(AccountType.bookings, {(50000, true)});
    final bookings = BookingController(ledger);
    await bookings.load();
    final hall = await bookings.saveItem(name: 'Hall', by: ChargeBy.day, rate: 50000, quantity: 1);
    final b = await bookings.save(
      newPerson: (name: 'Ali', phone: '', email: ''),
      starts: dayAfter(today, -1),
      ends: dayAfter(today, -1),
      lines: [(itemId: hall.id, name: hall.name, quantity: 1, rate: hall.rate, by: hall.charge)],
    );
    await bookings.handOver(b, dayAfter(today, -1));
    await bookings.returned(b, at: now);

    await open(AccountType.instalments, {(1000, true), (700, false)});
    final plans = InstalmentController(ledger);
    await plans.load();
    for (final (side, amount) in [(PlanSide.collect, 1000.0), (PlanSide.pay, 700.0)]) {
      await plans.savePlan((
        side: side,
        person: (personId: null, name: side.name, phone: '', email: '', card: '', address: ''),
        guarantors: const [],
        item: '',
        serial: '',
        cashPrice: null,
        price: amount,
        advance: 0,
        startOn: today,
        every: PlanEvery.month,
        lines: [(day: soon, amount: amount)],
        remindDays: 1,
        note: '',
      ), money: (at: now, method: PayMethod.cash, note: '', cashBook: null));
    }

    // Bills and things to do are one type with two sources.
    Future<Map<AccountType, Set<(double?, bool)>>> given({bool forToday = false}) async {
      final out = <AccountType, Set<(double?, bool)>>{};
      for (final (type, source) in dueSources) {
        for (final d in await source(repo, forToday: forToday)) {
          (out[type] ??= {}).add((d.amount, d.collect));
        }
      }
      return out;
    }

    expect(await given(forToday: true), wanted);
    expect((await given()).keys, unorderedEquals(wanted.keys));
    await repo.db.update('accounts', {'role': 'viewer'});
    expect(await given(forToday: true), wanted, reason: 'who can only view sees them too');
    expect(await given(), isEmpty, reason: 'and is reminded of none');
  });

  test('what was not paid before is late, each day adds only its own, and a booking not handed over stays', () async {
    final now = DateTime.now(), last = DateTime(today.year, today.month - 1);
    final home = await ledger.createAccount('Home', type: AccountType.bills);
    await ledger.selectAccount(home);
    final bills = BillsController(ledger);
    await bills.load();
    await bills.addBill(
      Bill(id: '', accountId: home.id, name: 'Milk', amount: 100, every: BillEvery.weekly, startsOn: dayAfter(today, -10), createdAt: now, updatedAt: now),
    );
    await ledger.selectAccount(await ledger.createAccount('Bakery', type: AccountType.staff));
    final staff = StaffController(ledger);
    await staff.load();
    await staff.addMember(name: 'Bilal', salary: 40000, joinedOn: last);
    await ledger.selectAccount(await ledger.createAccount('School', type: AccountType.fees));
    final fees = FeeController(ledger);
    await fees.load();
    await fees.addMembers(newGroup: (name: 'Class 5', fee: 1500, dueDay: 28), people: [(personId: null, name: 'Sara', phone: '')], joinedOn: last);
    await ledger.selectAccount(await ledger.createAccount('Tents', type: AccountType.bookings));
    final bookings = BookingController(ledger);
    await bookings.load();
    final tent = await bookings.saveItem(name: 'Tent', by: ChargeBy.day, rate: 500, quantity: 9);
    for (final day in [dayAfter(today, -2), today, dayAfter(today, 1)]) {
      await bookings.save(
        newPerson: (name: 'Ali', phone: '', email: ''),
        starts: day,
        ends: dayAfter(day, 1),
        lines: [(itemId: tent.id, name: tent.name, quantity: 1, rate: tent.rate, by: tent.charge)],
      );
    }

    final given = <AccountType, List<DueItem>>{};
    for (final (type, source) in dueSources) {
      (given[type] ??= []).addAll(await source(repo, forToday: true));
    }
    List<(int, double?)> of(AccountType type) => [for (final d in given[type]!) (daysBetween(today, d.due), d.amount)];
    expect(of(AccountType.bills), [(-10, 100.0), (-3, 100.0), (4, 100.0), (11, 100.0), (18, 100.0), (25, 100.0)]);
    expect([for (final d in given[AccountType.staff]!) d.amount], [40000, 40000, 40000], reason: 'last month, this one and the next');
    expect(given[AccountType.staff]!.first.due, DateTime(today.year, today.month, 0));
    expect([for (final d in given[AccountType.fees]!) (d.due.month, d.amount)], [for (var k = 0; k < 3; k++) (monthAfter(last, k).month, 1500.0)]);
    expect([for (final d in given[AccountType.bookings]!) d.say(daysBetween(today, d.due)).split(':').first]..sort(), ['Not handed over', 'Starts today', 'Tomorrow']);
  });

  test('reminders keep their hours until they are changed, and one switched off is not said', () {
    List<DateTime> on(List<(DateTime, int)> times) => [for (final (at, _) in times.take(5)) at];
    expect(on(Reminders.times(_day)), [
      DateTime(2027, 1, 9, 10),
      DateTime(2027, 1, 10, 9),
      DateTime(2027, 1, 10, 13),
      DateTime(2027, 1, 10, 18),
      DateTime(2027, 1, 11, 10),
    ]);
    expect(ledger.settings.reminderHours, usualHours);
    expect(on(Reminders.times(_day, hours: (morning: 450, midday: null, evening: 1200, rest: 480))).take(4), [
      DateTime(2027, 1, 9, 8),
      DateTime(2027, 1, 10, 7, 30),
      DateTime(2027, 1, 10, 20),
      DateTime(2027, 1, 11, 8),
    ]);
    final until = DateTime(2027, 1, 10, 13);
    expect(Reminders.times(_day, nudge: true, until: until), [(DateTime(2027, 1, 10, 10), 0)]);
    expect(
      Reminders.times(_day, nudge: true, until: until, hours: (morning: 540, midday: null, evening: null, rest: 1080)),
      [(DateTime(2027, 1, 9, 18), 1)],
      reason: 'seats held until 13:00 are of no use to hear about at 18:00',
    );
  });

  test('the note of a day has the cash books of that day, each currency apart', () async {
    expect(await dayNote(ledger, today), 'Nothing was written today');
    final at = today.add(const Duration(hours: 12));
    await ledger.addEntry(type: EntryType.cashIn, amount: 5000, note: '', at: at);
    await ledger.addEntry(type: EntryType.cashOut, amount: 2300, note: '', at: at);
    await ledger.addEntry(type: EntryType.cashOut, amount: 99, note: '', at: dayAfter(today, -1));
    final symbol = ledger.byCurrency(ledger.accounts).single.$1.symbol;
    final note = await dayNote(ledger, today);
    expect(note, allOf(contains(Fmt.money(5000, symbol: symbol)), contains(Fmt.money(2300, symbol: symbol))));
  });
}
