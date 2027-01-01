import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/data/backup/backup_file.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/booking_repository.dart';
import 'package:cash_flow/data/repositories/clinic_repository.dart';
import 'package:cash_flow/data/repositories/fee_repository.dart';
import 'package:cash_flow/data/repositories/invoice_repository.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/data/repositories/rent_repository.dart';
import 'package:cash_flow/data/repositories/restore_repository.dart';
import 'package:cash_flow/services/backups.dart';
import 'package:cash_flow/state/rent_controller.dart';
import 'package:cash_flow/state/ledger_controller.dart';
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
  final day = DateTime(2026, 12, 20, 9);

  Future<void> open() async {
    final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
    final settings = SettingsController(await SharedPreferences.getInstance());
    repo = LedgerRepository(db, Actor(settings.userId, 'Ali'));
    ledger = LedgerController(repo, settings);
    await ledger.load();
  }

  Future<Account> account(AccountType type) => repo.createAccount(type.name, type: type);

  /// What the cash book holds: in or out, the amount and the note.
  Future<List<(bool, double, String)>> lines() async => [for (final e in await repo.entries(accountId: home.id)) (e.isIn, e.amount, e.note)];
  Future<int> links() async => (await repo.db.query(AppDatabase.linkTable, where: 'deleted_at IS NULL')).length;

  Future<Tenancy> rentOut(RentRepository rent, Account a, {String name = 'Ali Raza', String phone = '0300 1234567'}) => rent.addTenancy(
    accountId: a.id,
    newUnit: (name: 'Flat 2', address: ''),
    newPerson: (name: name, phone: phone),
    rent: 25000,
    dueDay: 5,
    startOn: DateTime(2026, 12),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dir = Directory.systemTemp.createTempSync('cash_flow_links');
    await open();
    home = ledger.current!;
  });

  tearDown(() async {
    await repo.db.close();
    dir.deleteSync(recursive: true);
  });

  test('a database from before the phase upgrades with every row as it was', () async {
    final rent = RentRepository(repo);
    final a = await account(AccountType.rent);
    await rent.collect(await rentOut(rent, a), amount: 25000, at: day);
    final before = await repo.dump()
      ..remove(AppDatabase.linkTable);
    await repo.db.execute('DROP TABLE ${AppDatabase.linkTable}');
    await repo.db.delete('sync_outbox');
    await repo.db.setVersion(23);
    await repo.db.close();

    await open();
    expect(await repo.db.getVersion(), AppDatabase.version);
    expect(await repo.dump(), {...before, AppDatabase.linkTable: isEmpty});
    expect(await repo.db.query('sync_outbox'), isEmpty, reason: 'nothing new to upload for old data');
  });

  test('rent of 25,000 with the tick is one Cash In line of 25,000, and a cost one Cash Out line, until they are taken back', () async {
    final a = await account(AccountType.rent);
    await ledger.reload();
    await ledger.selectAccount(ledger.accounts.singleWhere((x) => x.id == a.id));
    await rentOut(RentRepository(repo), a);
    final c = RentController(ledger);
    await c.load();
    final t = c.book.tenancies.single;
    await c.collect(t.tenancy, amount: 25000, at: day, cashBook: home);
    expect(await lines(), [(true, 25000.0, 'Rent: Ali Raza, December 2026')]);
    expect(c.lineOf(c.tenancy(t.id)!.payments.single.id)?.$2, isFalse);

    final unit = c.book.units.single.unit;
    await c.addCost(unit, what: 'Plumber', amount: 1500, at: day, cashBook: home);
    expect((await lines()).last, (false, 1500.0, 'Plumber, Flat 2'));
    expect(await links(), 2);

    await c.deletePayment(c.tenancy(t.id)!.payments.single);
    await c.deleteCost(c.book.units.single.costs.single);
    expect([...await lines(), await links()], [0]);

    await c.collect(t.tenancy, amount: 25000, at: day);
    await c.addCost(unit, what: 'Plumber', amount: 1500, at: day);
    expect([...await lines(), await links()], [0], reason: 'not ticked, so the cash book is not written');

    // Deleted in the cash book itself, the line leaves the payment, which says so.
    await c.collect(t.tenancy, amount: 5000, at: day, cashBook: home);
    await repo.deleteEntry((await repo.entries(accountId: home.id)).single);
    await c.load();
    final paid = c.tenancy(t.id)!.payments.singleWhere((p) => p.amount == 5000);
    expect(c.lineOf(paid.id)?.$2, isTrue);
    await c.deletePayment(paid);
    c.dispose();
  });

  test('a fee of two parts is one line, which a charge that is deleted lowers, and the receipt takes away', () async {
    final fees = FeeRepository(repo);
    final a = await account(AccountType.fees);
    final [m] = await fees.addMembers(
      accountId: a.id,
      newGroup: (name: 'Class 5', fee: 2000, dueDay: 5),
      people: [(personId: null, name: 'Sara', phone: '')],
      joinedOn: DateTime(2026, 12),
    );
    final exam = await fees.addCharge(m, what: 'Exam', amount: 500, dueOn: day);
    final books = {home.id};
    final paid = await fees.collect(m, months: 2000, charges: [(exam.id, 500)], at: day, cashBook: home.id, lineNote: 'Fee: Sara');
    expect((paid.length, await links()), (2, 1));
    expect(await lines(), [(true, 2500.0, 'Fee: Sara')]);
    await fees.deleteCharge(exam, cashBooks: books);
    expect(await lines(), [(true, 2000.0, 'Fee: Sara')]);
    await fees.deleteReceipt(paid.first.receiptId, cashBooks: books);
    expect([...await lines(), await links()], [0]);
    await fees.collect(m, months: 2000, at: day);
    expect([...await lines(), await links()], [0]);
  });

  test('a clinic cost and a payment to a doctor are Cash Out lines; a cost that is changed changes its line', () async {
    final clinic = ClinicRepository(repo);
    final a = await account(AccountType.clinic);
    final books = {home.id};
    final d = await clinic.saveDoctor(accountId: a.id, name: 'Dr Khan', kind: ShareKind.none);
    final cost = await clinic.addCost(accountId: a.id, what: 'Gloves', amount: 800, at: day, cashBook: home.id);
    final pay = await clinic.payDoctor(accountId: a.id, doctorId: d.id, doctor: d.name, amount: 6000, at: day, cashBook: home.id);
    expect(await lines(), [(false, 800.0, 'Clinic: Gloves'), (false, 6000.0, 'Clinic: paid to Dr Khan')]);
    final changed = await clinic.addCost(accountId: a.id, id: cost.id, what: 'Gloves', amount: 850, at: day, cashBooks: books);
    expect((await lines()).first, (false, 850.0, 'Clinic: Gloves'));
    await clinic.deleteCost(changed, cashBooks: books);
    await clinic.deletePayout(pay, cashBooks: books);
    expect([...await lines(), await links()], [0]);
    await clinic.addCost(accountId: a.id, what: 'Gloves', amount: 800, at: day);
    await clinic.payDoctor(accountId: a.id, doctorId: d.id, amount: 6000, at: day);
    expect([...await lines(), await links()], [0]);
  });

  test('a deposit is Cash In when taken and Cash Out when given back, and what is kept of it writes nothing', () async {
    final bookings = BookingRepository(repo);
    final a = await account(AccountType.bookings);
    final hall = await bookings.saveItem(accountId: a.id, name: 'Hall', by: ChargeBy.booking, rate: 50000, quantity: 1);
    Future<Booking> book(int month) => bookings.save(
      accountId: a.id,
      newPerson: (name: 'Bilal', phone: '', email: ''),
      starts: DateTime(2026, month, 5),
      ends: DateTime(2026, month, 5),
      lines: [(itemId: hall.id, name: hall.name, quantity: 1, rate: hall.rate, by: hall.charge)],
      deposit: 10000,
    );
    final books = {home.id};
    final b = await book(12);

    final wrong = await bookings.receive(booking: b, customer: 'Bilal', payment: 4000, deposit: 10000, at: day, cashBook: home.id, depositBook: home.id);
    expect([for (final (isIn, amount, _) in await lines()) (isIn, amount)], unorderedEquals([(true, 4000.0), (true, 10000.0)]));
    await bookings.deleteReceipt(a.id, wrong, cashBooks: books);
    expect(await lines(), isEmpty);

    await bookings.receive(booking: b, customer: 'Bilal', deposit: 10000, at: day, depositBook: home.id);
    await bookings.handOver(b, day);
    await bookings.returned(b, at: day, damage: 1500, depositBack: 8500, cashBook: home.id);
    expect([for (final (isIn, amount, _) in await lines()) (isIn, amount)], [(true, 10000.0), (false, 8500.0)]);

    final other = await book(11);
    await bookings.receive(booking: other, customer: 'Bilal', deposit: 10000, at: day);
    await bookings.cancel(other, at: day, cashBooks: books);
    expect(await lines(), hasLength(2), reason: 'neither was ticked');
  });

  test('a backup from before the phase restores, and takes no link away', () async {
    final rent = RentRepository(repo);
    final a = await account(AccountType.rent);
    final t = await rentOut(rent, a);
    final first = await rent.collect(t, amount: 25000, at: day, cashBook: home.id, lineNote: 'Rent');
    final old = readBackupFile(
      utf8.decode(await writeBackupFile(await repo.dump()..remove(AppDatabase.linkTable), DateTime.now(), backupMaker(ledger.settings))),
    );
    await rent.collect(t, amount: 9000, at: day, cashBook: home.id, lineNote: 'More');

    final restore = RestoreRepository(repo);
    Future<AccountLook> look() async => (await restore.look(old)).singleWhere((x) => x.id == a.id);
    final now = await look();
    expect((now.gone, now.leavesLines), (1, true));
    await restore.write(old, {a.id});
    expect([for (final p in await rent.payments()) p.id], [first.id]);
    expect((await look()).state, AccountState.same);
    expect(await lines(), hasLength(2), reason: 'the cash book is another account');
    await rent.deletePayment(first, cashBooks: {home.id});
    expect([for (final (_, amount, _) in await lines()) amount], [9000.0]);
  });

  test('the search finds an entry, a person and an invoice of any account, and nothing of a deleted one', () async {
    final shop = await account(AccountType.shop);
    final gone = await repo.createAccount('Old book');
    Future<Entry> add(String book, double amount, String note, int days) => repo.addEntry(
      accountId: book,
      type: EntryType.cashOut,
      amount: amount,
      note: note,
      occurredAt: day.add(Duration(days: days)),
    );
    final milk = await add(home.id, 120, 'Milk', 0);
    final bread = await add(shop.id, 1250.5, 'Milk and 100% bread', 1);
    await add(gone.id, 120, 'Milk', 2);
    await repo.deleteAccount(gone.id);
    final books = [home.id, shop.id];
    Future<List<String>> entries(String q) async => [for (final e in await repo.findEntries(books, q)) e.id];
    expect(await entries('milk'), [bread.id, milk.id], reason: 'newest first');
    expect(await entries('1,250.50'), [bread.id]);
    expect(await entries('12'), [bread.id, milk.id]);
    expect(await entries('0%'), [bread.id], reason: 'a sign is only a sign');
    expect(await entries('25'), isEmpty);
    for (var i = 0; i < 25; i++) {
      await add(home.id, 10, 'Bus', i);
    }
    expect(await entries('bus'), hasLength(20));

    final rent = await account(AccountType.rent);
    await rentOut(RentRepository(repo), rent);
    await rentOut(RentRepository(repo), rent, name: 'Omar', phone: '+92 (321) 765-4321');
    Future<List<String>> people(String q) async => [for (final p in await repo.findPeople([rent.id], q)) p.name];
    expect(await people('raza'), ['Ali Raza']);
    for (final typed in ['0300 123', '+92 300 1234567', '1234567']) {
      expect(await people(typed), ['Ali Raza'], reason: typed);
    }
    expect(await people('0321 7654321'), ['Omar']);
    expect(await repo.findPeople([home.id], 'raza'), isEmpty);

    final bills = await account(AccountType.invoices);
    final invoices = InvoiceRepository(repo);
    Future<Invoice> invoice(String who, {required bool issue}) => invoices.save(
      accountId: bills.id,
      newPerson: (name: who, phone: '', email: ''),
      issuedOn: day,
      dueOn: day,
      lines: [(what: 'Work', quantity: 1, price: 100)],
      issue: issue,
    );
    final sent = await invoice('Zain', issue: true);
    final estimate = await invoice('Hina', issue: false);
    final [found] = await repo.findInvoices([bills.id], sent.numberText);
    expect((found.id, found.number, found.customer), (sent.id, sent.numberText, 'Zain'));
    expect([for (final i in await repo.findInvoices([bills.id], 'hina')) (i.id, i.number)], [(estimate.id, '')]);
  });
}
