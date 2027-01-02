import 'dart:io';

import 'package:cash_flow/core/utils/currencies.dart';
import 'package:cash_flow/core/utils/formatters.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/services/due_sources.dart';
import 'package:cash_flow/services/notifier.dart';
import 'package:cash_flow/services/reminders.dart';
import 'package:cash_flow/state/bills_controller.dart';
import 'package:cash_flow/state/booking_controller.dart';
import 'package:cash_flow/state/committee_controller.dart';
import 'package:cash_flow/state/day_note.dart';
import 'package:cash_flow/state/fee_controller.dart';
import 'package:cash_flow/state/instalment_controller.dart';
import 'package:cash_flow/state/invoice_controller.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/rent_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/state/shop_controller.dart';
import 'package:cash_flow/state/staff_controller.dart';
import 'package:cash_flow/state/today.dart';
import 'package:cash_flow/state/todo_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  const pkr = (code: 'PKR', symbol: 'Rs'), usd = (code: 'USD', symbol: r'$');
  final today = dayOf(DateTime.now());
  DateTime day(int n) => dayAfter(today, n);

  group('the sums', () {
    Account account(String id, AccountType type) => Account(id: id, name: id, ownerId: 'me', typeCode: type.code, createdAt: today, updatedAt: today);
    final cash = account('Cash', AccountType.expense), bills = account('Bills', AccountType.bills);
    DueItem item(String key, int due, double amount, EntryType side, {Account? of}) =>
        DueItem(key: key, due: day(due), title: '', account: (of ?? bills).id, say: (_) => key, amount: amount, side: side);

    test('12,000 in hand, 18,500 to pay within 7 days and 9,000 to collect: short by 6,500, and the 9,000 is not added', () {
      final book = TodayBook.of(
        today: today,
        accounts: [
          (pkr, [cash, bills]),
        ],
        items: [
          item('bill', -2, 5000, EntryType.cashOut),
          item('salaries', 4, 13500, EntryType.cashOut),
          item('rent', 2, 9000, EntryType.cashIn),
          item('later', 20, 700, EntryType.cashOut),
          item('too far', 31, 99000, EntryType.cashOut),
        ],
        totals: {cash.id: (20000, 8000, 3), bills.id: (500, 0, 1)},
        entries: const [],
      );
      expect({for (final MapEntry(:key, :value) in book.groups.entries) key: [for (final r in value) r.item.key]}, {
        TodayWhen.late: ['bill'],
        TodayWhen.week: ['rent', 'salaries'],
        TodayWhen.month: ['later'],
      });
      final s = book.shorts.single;
      expect((s.toPay, s.cash, s.short, s.toCollect), (18500, 12000, 6500, 9000));
      expect(book.notCounted, isEmpty);
      final week = TodaySums.of(book.rows(TodayWhen.week)).single;
      expect((week.toPay, week.toCollect), (13500, 9000));
    });

    test('two currencies are never added together', () {
      final dubai = account('Dubai', AccountType.bills);
      TodayBook of(double due) => TodayBook.of(
        today: today,
        accounts: [
          (pkr, [cash, bills]),
          (usd, [dubai]),
        ],
        items: [item('a', 1, due, EntryType.cashOut), item('b', 1, 300, EntryType.cashOut, of: dubai)],
        totals: {cash.id: (1000, 0, 1)},
        entries: const [],
      );
      expect([for (final s in TodaySums.of(of(1000).rows(TodayWhen.week))) (s.currency.code, s.toPay)], [('PKR', 1000), ('USD', 300)]);
      expect(of(1000).shorts, isEmpty);
      final short = of(1000.5);
      expect(short.shorts.single.short, 0.5);
      expect(short.notCounted, ['USD']);
    });
  });

  test('left alone, every reminder comes when it came before; changed, it moves, and midday and evening can be off', () {
    final due = DateTime(2027, 3, 10);
    expect(Reminders.times(due).take(5), [
      (DateTime(2027, 3, 9, 10), 1),
      (DateTime(2027, 3, 10, 9), 0),
      (DateTime(2027, 3, 10, 13), 0),
      (DateTime(2027, 3, 10, 18), 0),
      (DateTime(2027, 3, 11, 10), -1),
    ]);
    expect(Reminders.times(due, nudge: true), [(DateTime(2027, 3, 10, 10), 0)]);
    const mine = (morning: 7 * 60 + 30, midday: null, evening: 7 * 60 + 30, other: 20 * 60);
    expect(Reminders.times(due, hours: mine).take(3), [
      (DateTime(2027, 3, 9, 20), 1),
      (DateTime(2027, 3, 10, 7, 30), 0),
      (DateTime(2027, 3, 11, 20), -1),
    ]);
    expect(Reminders.times(due, time: 17 * 60, hours: mine)[1], (DateTime(2027, 3, 10, 17), 0), reason: 'a thing to do keeps its own');
  });

  group('on the device', () {
    late Directory dir;
    late SettingsController settings;
    late LedgerController ledger;
    LedgerRepository repo() => ledger.repo;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('cash_flow_today');
      SharedPreferences.setMockInitialValues({'currency': 'PKR'});
      settings = SettingsController(await SharedPreferences.getInstance());
      final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
      ledger = LedgerController(LedgerRepository(db, Actor(settings.userId, 'Ali')), settings);
      await ledger.load();
    });

    tearDown(() async {
      await repo().db.close();
      await dir.delete(recursive: true);
    });

    /// A new account of [type], open, with what [write] does in it.
    Future<Account> book<C extends ChangeNotifier>(AccountType type, C Function(LedgerController) open, Future<void> Function(C c) write) async {
      await ledger.selectAccount(await ledger.createAccount(type.name, type: type));
      final c = open(ledger);
      await (c as dynamic).load();
      await write(c);
      c.dispose();
      return ledger.current!;
    }

    TodoDraft thing(TodoKind kind, String title, double amount, {bool remind = true}) => (
      kind: kind,
      title: title,
      amount: amount,
      personId: null,
      dueOn: day(2),
      dueTime: null,
      important: false,
      note: '',
      repeats: TodoRepeat.never,
      remind: remind,
      remindBefore: 0,
      steps: const [],
      removed: const {},
    );

    PlanDraft plan(PlanSide side, String name, List<DayAmount> lines) => (
      side: side,
      person: (personId: null, name: name, phone: '', email: '', card: '', address: ''),
      guarantors: const [],
      item: '',
      serial: '',
      cashPrice: null,
      price: lines.fold(0, (s, l) => s + l.amount),
      advance: 0,
      startOn: day(-90),
      every: PlanEvery.month,
      lines: lines,
      remindDays: 1,
      note: '',
    );

    Future<void> everyType() async {
      final loans = await ledger.createAccount('debt', type: AccountType.debt);
      await ledger.selectAccount(loans);
      for (final (name, kind) in [('Sara', DebtKind.give), ('Omar', DebtKind.take)]) {
        final p = await repo().addPerson(accountId: loans.id, name: name);
        await ledger.addDebt(person: p, kind: kind, amount: 900, at: today, dueOn: day(1));
        if (kind == DebtKind.give) await ledger.addDebt(person: p, kind: DebtKind.settle, amount: 200, at: today);
      }
      await book(AccountType.shop, ShopController.new, (c) async {
        final rice = await c.addProduct(ShopProduct(id: '', accountId: c.accountId, name: 'Rice', price: 500), opening: 20);
        final sara = await c.addPerson(name: 'Sara');
        c.addToTicket(rice, quantity: 4);
        c.setCustomer(sara.id);
        await c.charge(paid: 500, dueOn: day(7));
      });
      await book(AccountType.committee, CommitteeController.new, (c) async {
        await c.setUp(Committee(accountId: c.accountId, amount: 5000, startOn: day(3), createdAt: today, updatedAt: today), [
          for (final n in ['Ali', 'Sara']) (name: n, phone: '', email: '', shares: 1, person: null),
        ]);
        await c.collect(c.book.members.first, 1, 5000, today);
      });
      final bills = await book(AccountType.bills, BillsController.new, (c) async {
        await c.addBill(
          Bill(id: 'b', accountId: c.accountId, name: 'Gas', amount: 2500, every: BillEvery.monthly, startsOn: day(5), createdAt: today, updatedAt: today),
        );
      });
      final todo = TodoController(ledger);
      await todo.load();
      await todo.save(null, thing(TodoKind.buy, 'Shoes', 4500));
      await todo.save(null, thing(TodoKind.collect, 'Advance', 300, remind: false));
      todo.dispose();
      expect(ledger.current!.id, bills.id);
      await book(AccountType.rent, RentController.new, (c) async {
        final t = await c.addTenancy(
          newUnit: (name: 'Flat 2', address: ''),
          newPerson: (name: 'Sara', phone: ''),
          rent: 20000,
          dueDay: 1,
          startOn: DateTime(today.year, today.month - 2),
        );
        await c.collect(t, amount: 30000, at: today);
      });
      await book(AccountType.fees, FeeController.new, (c) async {
        await c.addMembers(
          newGroup: (name: 'Class 5', fee: 3000, dueDay: 1),
          people: [(personId: null, name: 'Ali', phone: ''), (personId: null, name: 'Sara', phone: '')],
          joinedOn: DateTime(today.year, today.month),
        );
      });
      await book(AccountType.staff, StaffController.new, (c) async {
        final m = await c.addMember(name: 'Ali', salary: 30000, joinedOn: DateTime(today.year, today.month));
        await c.setPayDay(StaffSettings.lastDay);
        await c.addAdjustment(c.member(m.id)!, kind: StaffKind.advance, month: DateTime(today.year, today.month), amount: 5000, at: today);
      });
      await book(AccountType.invoices, InvoiceController.new, (c) async {
        final i = await c.save(
          newPerson: (name: 'Ali', phone: '', email: ''),
          issuedOn: day(-20),
          dueOn: day(-5),
          lines: [(what: 'Work', quantity: 1, price: 800)],
          issue: true,
        );
        await c.receive(personId: i.personId, invoiceId: i.id, amount: 100, at: today);
      });
      await book(AccountType.bookings, BookingController.new, (c) async {
        final hall = await c.saveItem(name: 'Hall', by: ChargeBy.booking, rate: 50000, quantity: 1);
        Future<Booking> make(int from) => c.save(
          newPerson: (name: 'Ali', phone: '', email: ''),
          starts: day(from),
          ends: day(from),
          lines: [(itemId: hall.id, name: hall.name, quantity: 1, rate: hall.rate, by: hall.charge)],
          deposit: 0,
        );
        final back = await make(-3);
        await c.handOver(back, day(-3));
        await c.returned(c.booking(back.id)!.booking, at: today);
        await make(4);
      });
      await book(AccountType.instalments, InstalmentController.new, (c) async {
        final money = (at: today, method: PayMethod.cash, note: '', cashBook: null);
        await c.savePlan(plan(PlanSide.collect, 'Ali', [for (final n in [-40, -10, 0, 20]) (day: day(n), amount: 4000)]), money: money);
        await c.savePlan(plan(PlanSide.collect, 'Sara', [(day: day(20), amount: 1000)]), money: money);
        await c.savePlan(plan(PlanSide.pay, 'Ravi', [for (final n in [-40, -10, 9]) (day: day(n), amount: 3000)]), money: money);
      });
    }

    test('each type gives the figure and the side of its own book, and no sum is in two rows', () async {
      await everyType();
      final read = await readToday(ledger);
      expect(read.failed, isEmpty);
      final rows = [for (final when in TodayWhen.values) ...read.rows(when)];
      List<(double?, EntryType?, int)> of(AccountType type) => [for (final r in rows) if (r.account.type == type) (r.item.amount, r.item.side, r.days)];
      const to = EntryType.cashIn, pay = EntryType.cashOut;

      expect(of(AccountType.debt), unorderedEquals([(700, to, 1), (900, pay, 1)]));
      expect(of(AccountType.shop), [(1500, to, 7)]);
      expect(of(AccountType.committee), [(5000, to, 3)]);
      expect(of(AccountType.bills), unorderedEquals([(2500, pay, 5), (4500, pay, 2), (300, to, 2)]));
      expect(of(AccountType.rent).fold(0.0, (s, r) => s + r.$1!), 30000);
      expect([for (final f in of(AccountType.fees)) (f.$1, f.$2)], everyElement((6000, to)));
      expect(of(AccountType.invoices), [(700, to, -5)]);
      expect(of(AccountType.bookings), [(50000, to, 0), (null, null, 4)]);
      // Two late ones are one row, and no later row says them again.
      expect(of(AccountType.instalments), unorderedEquals([(8000, to, -40), (4000, to, 0), (5000, to, 20), (6000, pay, -40), (3000, pay, 9)]));

      // With nothing paid this month is carried into the next, which the reminder of that day says and the list does not.
      final next = DateTime(today.year, today.month + 1);
      final listed = <double?>[], told = <double?>[];
      for (final (type, source) in dueSources) {
        if (type != AccountType.staff) continue;
        listed.addAll([for (final i in await source(repo(), ask: const DueAsk(today: true))) i.amount]);
        told.addAll([for (final i in await source(repo())) i.amount]);
      }
      expect(listed, [25000, 30000], reason: 'the salary of ${Fmt.month(next)} alone');
      expect(told, [25000, 55000]);

      for (final r in rows) {
        final words = Fmt.inBook('Rs', () => r.item.say(r.days));
        if (r.item.amount case final amount?) expect(words, contains(Fmt.money(amount, symbol: 'Rs')));
        expect(Fmt.inBook('Rs', () => r.item.say(r.days), dots: '••••'), isNot(contains('Rs')), reason: 'hidden amounts');
      }
      final start = rows.singleWhere((r) => r.item.key.startsWith('bookings:start'));
      expect((start.item.say(4), readThingAddress(start.item.address)?.$1), ('In 4 days: Ali, Hall', start.account.id));
    });

    test('what was not paid in time stays under Late, with all that is late and nothing that is not', () async {
      final month = DateTime(today.year, today.month);
      DateTime months(int n, [int day = 1]) => DateTime(month.year, month.month + n, day);
      final tomorrow = day(1).month == today.month ? day(1).day : null;
      await book(AccountType.bills, BillsController.new, (c) async {
        for (final (id, every, from) in [('Net', BillEvery.weekly, day(-16)), ('Gas', BillEvery.weekly, day(-3))]) {
          await c.addBill(Bill(id: id, accountId: c.accountId, name: id, amount: 2500, every: every, startsOn: from, createdAt: today, updatedAt: today));
        }
      });
      await book(AccountType.fees, FeeController.new, (c) async {
        await c.addMembers(
          newGroup: (name: 'Class 5', fee: 3000, dueDay: 1),
          people: [(personId: null, name: 'Ali', phone: '')],
          joinedOn: months(-3),
        );
      });
      await book(AccountType.rent, RentController.new, (c) async {
        await c.addTenancy(
          newUnit: (name: 'Flat 2', address: ''),
          newPerson: (name: 'Sara', phone: ''),
          rent: 20000,
          dueDay: tomorrow ?? 1,
          startOn: months(-1),
        );
      });
      await book(AccountType.staff, StaffController.new, (c) async {
        final m = await c.addMember(name: 'Ali', salary: 30000, joinedOn: months(-3));
        await c.setPayDay(StaffSettings.lastDay);
        // Written for this month, it pays the oldest first.
        await c.pay([(member: c.member(m.id)!.member, name: 'Ali', month: month, amount: 15000)], at: today);
      });
      await book(AccountType.bookings, BookingController.new, (c) async {
        final hall = await c.saveItem(name: 'Hall', by: ChargeBy.booking, rate: 50000, quantity: 1);
        await c.save(
          newPerson: (name: 'Ali', phone: '', email: ''),
          starts: day(-1),
          ends: day(-1),
          lines: [(itemId: hall.id, name: hall.name, quantity: 1, rate: hall.rate, by: hall.charge)],
          deposit: 0,
        );
      });
      final read = await readToday(ledger);
      List<(double?, String)> late(AccountType type) => [
        for (final r in read.rows(TodayWhen.late)) if (r.account.type == type) (r.item.amount, Fmt.inBook('Rs', () => r.item.say(r.days))),
      ];
      expect(late(AccountType.bills), [(7500, 'Overdue by 16 days: Net, 3 payments, Rs 7,500 in all'), (2500, 'Overdue by 3 days: Gas, Rs 2,500')]);
      expect(late(AccountType.fees).fold(0.0, (s, r) => s + r.$1!), today.day == 1 ? 9000 : 12000);
      expect(late(AccountType.bookings), [(null, 'Not handed over, 1 day late: Hall for Ali')]);
      // Three months are unpaid at 30,000, less the 15,000.
      if (today.day < daysInMonth(today)) {
        expect(late(AccountType.staff).single.$1, 75000);
        expect([for (final r in read.rows(TodayWhen.month)) if (r.account.type == AccountType.staff) r.item.amount], everyElement(30000));
      }
      if (tomorrow != null) {
        expect(late(AccountType.rent).single.$1, 20000);
        expect([for (final r in read.rows(TodayWhen.week)) if (r.account.type == AccountType.rent) r.item.amount], [20000]);
      }
    });

    test('an account that can only be viewed is in the list and has no reminder', () async {
      await everyType();
      final before = (await readToday(ledger)).groups.values.expand((g) => g).map((r) => r.item.key).toSet();
      await repo().db.update('accounts', {'role': 'viewer', 'is_shared': 1}, where: "id IN (SELECT account_id FROM account_types WHERE type <> 'expense')");
      await ledger.syncArrived();
      expect((await readToday(ledger)).groups.values.expand((g) => g).map((r) => r.item.key).toSet(), before);
      for (final (type, source) in dueSources) {
        expect(await source(repo()), isEmpty, reason: type.name);
      }
    });

    test('the note at the end of the day says what came in and went out, each currency apart', () async {
      final home = ledger.writableCashBooks.first;
      Future<void> write(Account a, EntryType type, double amount, DateTime at) =>
          repo().addEntry(accountId: a.id, type: type, amount: amount, note: '', occurredAt: at);
      Future<List<String?>> notes() async => [for (final (_, said) in await dayNotesOf(ledger, today)) said];
      expect((await notes()).toSet(), {'Nothing was written today'});

      await write(home, EntryType.cashIn, 4200, today);
      await write(home, EntryType.cashOut, 3100, today.add(const Duration(hours: 23, minutes: 59)));
      await write(home, EntryType.cashOut, 50, today.subtract(const Duration(minutes: 1)));
      expect((await notes()).first, 'Today: in PKR 4,200, out PKR 3,100');
      expect((await notes())[1], 'Nothing was written today');

      // Money moved between two of the books is not earned or spent.
      final bank = await ledger.createAccount('Bank');
      await ledger.transfer(from: home, to: bank, amount: 1000, at: today, note: '');
      expect((await notes()).first, 'Today: in PKR 4,200, out PKR 3,100');

      final dubai = await ledger.createAccount('Dubai');
      await ledger.setCurrency(dubai, Currency.byCode('USD'));
      await write(dubai, EntryType.cashOut, 20, today);
      expect((await notes()).first, r'Today in PKR: in PKR 4,200, out PKR 3,100. Today in USD: in $ 0, out $ 20');
      final cash = (await readToday(ledger)).cash;
      expect([for (final c in cash) (c.currency.code, c.total, c.inToday, c.outToday)], [('PKR', 1050, 4200, 3100), ('USD', -20, 0, 20)]);
    });
  });
}
