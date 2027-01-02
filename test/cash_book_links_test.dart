import 'dart:io';

import 'package:cash_flow/core/utils/formatters.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/state/booking_controller.dart';
import 'package:cash_flow/state/clinic_controller.dart';
import 'package:cash_flow/state/fee_controller.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/rent_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;
  late LedgerRepository repo;
  late LedgerController ledger;
  late Account home;
  final today = dayOf(DateTime.now());
  final month = DateTime(today.year, today.month);

  Future<void> open() async {
    final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
    final settings = SettingsController(await SharedPreferences.getInstance());
    repo = LedgerRepository(db, Actor(settings.userId, 'Ali'));
    ledger = LedgerController(repo, settings);
    await ledger.load();
    home = ledger.accounts.firstWhere((a) => a.isCashBook);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({'currency': 'Rs', 'currency_code': 'PKR'});
    dir = Directory.systemTemp.createTempSync('cash_flow_links');
    await open();
  });

  tearDown(() async {
    await repo.db.close();
    dir.deleteSync(recursive: true);
  });

  Future<List<(EntryType, double, String)>> lines([Account? book]) async => [
    for (final e in await repo.entries(accountId: (book ?? home).id)) (e.type, e.amount, e.note),
  ];

  Future<RentController> rentBook() async {
    await ledger.selectAccount(await ledger.createAccount('Market', type: AccountType.rent));
    final rent = RentController(ledger);
    await rent.load();
    addTearDown(rent.dispose);
    return rent;
  }

  Future<Tenancy> tenant(RentController rent) => rent.addTenancy(
    newUnit: (name: 'Shop 4', address: ''),
    newPerson: (name: 'Bilal Khan', phone: ''),
    rent: 25000,
    dueDay: 1,
    startOn: month,
  );

  test('rent and a cost of a unit: one line with the tick, none without, and gone when taken back', () async {
    final rent = await rentBook();
    final t = await tenant(rent);
    final unit = rent.book.units.single.unit;
    await rent.collect(t, amount: 5000, at: today);
    await rent.addCost(unit, what: 'Paint', amount: 900, at: today);
    expect(await lines(), isEmpty);
    expect((await rent.lastRentBook(), await rent.lastCostBook()), (null, null));
    await rent.deletePayment(rent.tenancy(t.id)!.payments.single);

    final paid = await rent.collect(t, amount: 25000, at: today, note: 'By bank', cashBook: home);
    final cost = await rent.addCost(unit, what: 'Repair', amount: 1200, at: today, cashBook: home);
    expect((await lines()).toSet(), {
      (EntryType.cashIn, 25000.0, 'Rent: Bilal Khan, ${Fmt.month(month)}, By bank'),
      (EntryType.cashOut, 1200.0, 'Shop 4: Repair'),
    });
    expect(rent.linked[paid.id], (home.name, false, home.id));
    expect((await rent.lastRentBook())?.id, home.id);
    expect((await rent.lastCostBook())?.id, home.id);

    await rent.deletePayment(paid);
    await rent.deleteCost(cost);
    expect(await lines(), isEmpty);
    expect(rent.linked, isEmpty);
  });

  test('a line deleted in the cash book leaves the payment, which says so; one in a book I can only view stays', () async {
    final rent = await rentBook();
    final t = await tenant(rent);
    final gone = await rent.collect(t, amount: 1000, at: today, cashBook: home);
    await repo.deleteEntry((await repo.entries(accountId: home.id)).single);
    await ledger.changed();
    await rent.load();
    expect((rent.tenancy(t.id)!.paidTotal, rent.linked[gone.id]), (1000.0, (home.name, true, home.id)));

    final kept = await rent.collect(t, amount: 2000, at: today, cashBook: home);
    await repo.db.update('accounts', {'role': 'viewer'}, where: 'id = ?', whereArgs: [home.id]);
    await ledger.load();
    expect(rent.canTakeLinked(kept.id), isFalse);
    await rent.deletePayment(kept);
    expect(await lines(), hasLength(1));
  });

  test('a fee receipt is one line for its whole sum, and follows a charge that is deleted', () async {
    await ledger.selectAccount(await ledger.createAccount('Academy', type: AccountType.fees));
    final fees = FeeController(ledger);
    await fees.load();
    addTearDown(fees.dispose);
    await fees.addMembers(
      newGroup: (name: 'Class 5', fee: 3000, dueDay: 1),
      people: [(personId: null, name: 'Sara', phone: '')],
      joinedOn: month,
    );
    final m = fees.book.members.single.member;
    final exam = await fees.addCharge(m, what: 'Exam fee', amount: 800, dueOn: today);
    final plain = await fees.collect(m, months: 1000, at: today);
    expect(await lines(), isEmpty);
    await fees.deleteReceipt(plain!);

    final receipt = (await fees.collect(m, months: 3000, charges: [(exam.id, 800)], at: today, cashBook: home))!;
    expect(await lines(), [(EntryType.cashIn, 3800.0, 'Fee: Sara, ${Fmt.month(month)}, Exam fee')]);
    expect((await fees.lastCashBook())?.id, home.id);
    await fees.deleteCharge(exam);
    expect((await lines()).single.$2, 3000);
    await fees.deleteReceipt(receipt);
    expect(await lines(), isEmpty);

    final late = await fees.addCharge(m, what: 'Books', amount: 500, dueOn: today);
    await fees.collect(m, months: 0, charges: [(late.id, 500)], at: today, cashBook: home);
    expect(await lines(), hasLength(1));
    await fees.deleteCharge(late);
    expect(await lines(), isEmpty, reason: 'nothing of its receipt is left');
  });

  test('a cost of a clinic and a payment to a doctor; a cost that is changed takes its line along', () async {
    final shop = await ledger.createAccount('Chemist', type: AccountType.shop);
    await ledger.selectAccount(await ledger.createAccount('Clinic', type: AccountType.clinic));
    final c = ClinicController(ledger);
    await c.load();
    addTearDown(c.dispose);
    final doctor = await c.saveDoctor(name: 'Dr Ayesha', kind: ShareKind.percent, value: 40);
    final plain = await c.addCost(what: 'Tea', amount: 50, at: today);
    await c.payDoctor(doctorId: doctor.id, amount: 100, at: today);
    expect(await lines(), isEmpty);

    final paid = await c.payDoctor(doctorId: doctor.id, amount: 700, at: today, cashBook: home);
    expect(await lines(), [(EntryType.cashOut, 700.0, 'Clinic: paid to Dr Ayesha')]);
    await c.deletePayout(paid);
    expect(await lines(), isEmpty);

    await c.addCost(id: plain.id, what: 'Tea', amount: 60, at: today, cashBook: home);
    expect(await lines(), [(EntryType.cashOut, 60.0, 'Clinic: Tea')], reason: 'ticked later');
    await c.addCost(id: plain.id, what: 'Tea and milk', amount: 75, at: today, cashBook: home);
    expect(await lines(), [(EntryType.cashOut, 75.0, 'Clinic: Tea and milk')]);
    await c.addCost(id: plain.id, what: 'Tea and milk', amount: 75, at: today, cashBook: shop);
    expect(((await lines()).length, (await lines(shop)).length), (0, 1));
    await c.addCost(id: plain.id, what: 'Tea and milk', amount: 75, at: today);
    expect(await lines(shop), isEmpty);
    expect(c.linked, isEmpty);

    final last = await c.addCost(what: 'Power', amount: 900, at: today, cashBook: home);
    expect(await lines(), hasLength(1));
    await c.deleteCost(last);
    expect(await lines(), isEmpty);

    Future<List<Object?>> live() async => [
      for (final r in await repo.db.query('cash_book_links', where: 'deleted_at IS NULL')) r['entry_id'],
    ];
    final again = await c.addCost(what: 'Gloves', amount: 200, at: today, cashBook: home);
    await repo.deleteEntry((await repo.entries(accountId: home.id)).single);
    await c.addCost(id: again.id, what: 'Gloves', amount: 200, at: today, cashBook: home);
    expect(await live(), [(await repo.entries(accountId: home.id)).single.id], reason: 'the line that was deleted is no longer its own');
    // Its line is in a cash book that somebody else did not share.
    await repo.db.update('cash_book_links', {'entry_id': LedgerRepository.newId()}, where: 'deleted_at IS NULL');
    await c.load();
    expect(c.linkedElsewhere, {again.id});
    await c.addCost(id: again.id, what: 'Gloves', amount: 250, at: today, cashBook: home);
    expect(((await lines()).single.$2, (await live()).length), (200, 1), reason: 'no second line for one cost');
  });

  test('a deposit taken is a Cash In line of its own, given back a Cash Out line, and kept it writes none', () async {
    await ledger.selectAccount(await ledger.createAccount('Royal Hall', type: AccountType.bookings));
    final c = BookingController(ledger);
    await c.load();
    addTearDown(c.dispose);
    final hall = await c.saveItem(name: 'Hall', by: ChargeBy.booking, rate: 50000, quantity: 1, deposit: 10000);
    Future<Booking> make(int ahead) => c.save(
      newPerson: (name: 'Ali Raza', phone: '', email: ''),
      starts: dayAfter(today, ahead),
      ends: dayAfter(today, ahead),
      lines: [(itemId: hall.id, name: 'Hall', quantity: 1, rate: 50000, by: ChargeBy.booking)],
      deposit: 10000,
    );

    final b = await make(1);
    final number = bookingNumber(b.id);
    final plain = await c.receive(bookingId: b.id, deposit: 10000, at: today);
    expect(await lines(), isEmpty);
    expect(c.depositBook(c.booking(b.id)!), isNull);
    await c.receive(bookingId: b.id, deposit: 500, at: today, depositBook: home);
    expect(c.depositBook(c.booking(b.id)!), isNull, reason: 'only a part of it went there');
    await c.deleteReceipt(c.booking(b.id)!.payments.last.receiptId);
    await c.deleteReceipt(plain);

    final both = await c.receive(bookingId: b.id, payment: 20000, deposit: 10000, at: today, cashBook: home, depositBook: home);
    expect((await lines()).toSet(), {
      (EntryType.cashIn, 20000.0, 'Booking $number: Ali Raza'),
      (EntryType.cashIn, 10000.0, 'Booking $number: deposit from Ali Raza'),
    });
    await c.deleteReceipt(both);
    expect(await lines(), isEmpty, reason: 'both lines go');

    await c.receive(bookingId: b.id, deposit: 10000, at: today, depositBook: home);
    expect((await c.lastCashBook(kind: BookingPayKind.deposit))?.id, home.id);
    expect(await c.lastCashBook(), null, reason: 'the tick of a payment does not follow the deposit');
    await c.handOver(c.booking(b.id)!.booking, today);
    await c.returned(c.booking(b.id)!.booking, at: today, depositBack: 8500, depositBook: c.depositBook(c.booking(b.id)!));
    expect((await lines()).toSet(), {
      (EntryType.cashIn, 10000.0, 'Booking $number: deposit from Ali Raza'),
      (EntryType.cashOut, 8500.0, 'Booking $number: deposit given back to Ali Raza'),
    });

    final off = await make(3);
    await c.receive(bookingId: off.id, deposit: 10000, at: today);
    await c.cancel(c.booking(off.id)!.booking, at: today, depositBook: home);
    expect((await lines()).where((l) => l.$1 == EntryType.cashOut), hasLength(2));
  });

  test('a database from before the links upgrades with every row as it was, and its backup restores', () async {
    final rent = await rentBook();
    final t = await tenant(rent);
    await rent.collect(t, amount: 5000, at: today);
    final before = await repo.dump()
      ..remove('cash_book_links');
    await repo.db.execute('DROP TABLE cash_book_links');
    await repo.db.delete('sync_outbox');
    await repo.db.setVersion(24);
    await repo.db.close();

    await open();
    expect(await repo.db.getVersion(), AppDatabase.version);
    expect(await repo.dump(), {...before, 'cash_book_links': isEmpty});
    expect(await repo.db.query('sync_outbox'), isEmpty, reason: 'nothing new to upload for old data');

    await ledger.selectAccount(ledger.accounts.firstWhere((a) => a.type == AccountType.rent));
    final now = RentController(ledger);
    await now.load();
    addTearDown(now.dispose);
    await now.collect(t, amount: 1000, at: today, cashBook: home);
    expect([for (final r in await repo.db.query('sync_outbox')) r['tbl']], containsAll(['cash_book_links', 'entries', 'rent_payments']));
    final after = await repo.dump();
    expect(after['cash_book_links'], hasLength(1));

    await repo.restore(before);
    await ledger.load();
    expect(await lines(), isEmpty);
    expect((await repo.dump())['rent_payments'], hasLength(1));
    await repo.restore(after);
    await ledger.load();
    await now.load();
    expect((await lines()).single.$2, 1000);
    expect(now.linked.values.single.$2, isFalse);
  });
}
