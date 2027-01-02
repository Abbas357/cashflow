import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/bus_repository.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/services/cloud_sync.dart';
import 'package:cash_flow/state/bus_controller.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _road = BusRoad(
  from: 'Peshawar',
  to: 'Lahore',
  stops: ['Rawalpindi'],
  takes: 360,
  fare: 1500,
  parts: [(from: 'Peshawar', to: 'Rawalpindi', fare: 700)],
);

BusLook look(int seats, {SeatStand stand = SeatStand.twoTwo, String name = 'Bus 7'}) =>
    BusLook(name: name, plate: 'LEA 1234', seats: SeatPlan.make(seats, stand: stand));

Passenger who(String name, {String? id, String phone = '', String card = ''}) => (personId: id, name: name, phone: phone, email: '', card: card);

SeatDraft seat(String name, {String? id, double fare = 1500, String to = 'Lahore', SeatSex? sex, String passenger = ''}) =>
    (id: id, seat: name, from: 'Peshawar', to: to, fare: fare, name: passenger, card: '', sex: sex);

/// The cloud's REST API: without migration 0024 until [migrated].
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
    } else if (table.startsWith('bus') && !migrated) {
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
  sqfliteFfiInit();

  test('the rows are worked out from the number of seats', () {
    expect(SeatPlan.make(45).rowsText, '10 rows of 4 and a back row of 5');
    expect(SeatPlan.make(30, stand: SeatStand.twoOne).rowsText, '10 rows of 3');
    for (final stand in SeatStand.values) {
      for (final style in SeatStyle.values) {
        for (var n = 1; n <= 60; n++) {
          final p = SeatPlan.make(n, stand: stand, style: style, naming: n.isEven ? SeatNaming.letters : SeatNaming.numbers);
          expect(p.count, n);
          expect({for (final s in p.seats) s.name}, hasLength(n), reason: '$stand $style $n');
          expect({for (final s in p.seats) (s.level, s.row, s.col)}, hasLength(n), reason: '$stand $style $n');
        }
      }
    }
    final p = SeatPlan.decode(SeatPlan.make(45).encode());
    expect((p.seats.first.name, p.seats.last.name, p.placeOf(p.seat('2')!)), ('1', '45', 'aisle'));
    expect([for (final s in p.beside(p.seat('2')!)) s.name], ['1'], reason: 'across the aisle is not beside');
    expect(p.without('5').withSeat(0, 1, 0).seat('5'), isNotNull);
  });

  test('a discount is spread over the seats by their fares and always adds up', () {
    final s = TicketSums.of([1500, 700], discount: 220);
    expect((s.total, s.charges.join(' '), s.charged), (220000, '135000 63000', 198000));
    final odd = TicketSums.of([100, 100, 100], discount: 100);
    expect((odd.charges.fold(0, (a, b) => a + b), odd.charged), (20000, 20000));
    expect(TicketSums.of([0, 0], discount: 50).charged, 0);
  });

  group('on the device', () {
    late Directory dir;
    late LedgerRepository repo;
    late LedgerController ledger;
    late BusRepository bus;
    late String account;
    late DateTime now;
    final day = DateTime(2026, 12, 24);

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('cash_flow_bus');
      SharedPreferences.setMockInitialValues({});
      final settings = SettingsController(await SharedPreferences.getInstance());
      final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
      repo = LedgerRepository(db, Actor(settings.userId, 'Ali'));
      ledger = LedgerController(repo, settings);
      await ledger.load();
      await ledger.selectAccount(await ledger.createAccount('City Bus', type: AccountType.bus));
      account = ledger.current!.id;
      now = DateTime(2026, 12, 24, 8);
      bus = BusRepository(repo, clock: () => now);
    });

    tearDown(() async {
      await repo.db.close();
      await dir.delete(recursive: true);
    });

    Future<String> trip({DateTime? on, int leaves = 14 * 60, int seats = 45, BusRoad road = _road}) async =>
        (await bus.addTrip(accountId: account, day: on ?? day, leaves: leaves, road: road, bus: look(seats))).id;

    Matcher refused(String words) => throwsA(isA<BusLocked>().having((e) => e.message, 'message', contains(words)));

    test('3 seats at 1,500 less 500 is 4,000; 2,500 paid leaves 1,500 to collect and 42 seats free; a cancelled ticket keeps 500', () async {
      final id = await trip();
      expect((await bus.trip(id))!.available, 45);
      final a = await bus.saveTicket(
        tripId: id,
        who: who('Ali Raza'),
        seats: [seat('1'), seat('2'), seat('3')],
        discount: 500,
        paidNow: 2500,
      );
      var t = (await bus.trip(id))!;
      expect((t.ticket(a)!.charged, t.collected, t.toCollect, t.booked, t.available), (4000.0, 2500.0, 1500.0, 3, 42));
      expect(t.seat('2')!.look, SeatLook.booked);
      await expectLater(bus.saveTicket(tripId: id, who: who('Sara'), seats: [seat('4'), seat('2')]), refused('Seat 2 is already booked for Ali Raza'));
      await expectLater(bus.receive(a, 1600, PayMethod.cash), refused('Only'));
      await bus.receive(a, 1500, PayMethod.bank);

      final b = await bus.saveTicket(tripId: id, who: who('Sara', card: 'AB-99/x'), seats: [seat('10'), seat('11')], paidNow: 3000);
      await bus.cancelTicket(b, refund: 2500);
      t = (await bus.trip(id))!;
      expect((t.ticket(b)!.kept, t.givenBack, t.collected, t.booked, t.seat('10')!.free), (500.0, 2500.0, 4500.0, 3, true));
      expect((t.fares, t.toCollect, t.cashInHand), (4000.0, 0.0, 3000.0), reason: '1,500 came by bank');
    });

    test('a ticket to two places adds up in the destinations, less its part of the discount', () async {
      final id = await trip();
      await bus.saveTicket(tripId: id, who: who('Ali Raza'), seats: [seat('1'), seat('2', fare: 700, to: 'Rawalpindi')], discount: 220);
      final list = BusBook.destinations((await bus.book(account, day, day)).trips);
      expect([for (final d in list) (d.to, d.seats, d.fares, d.usual)], [('Lahore', 1, 1350.0, 1500.0), ('Rawalpindi', 1, 630.0, 700.0)]);
      await expectLater(
        bus.saveTicket(tripId: id, who: who('X'), seats: [(id: null, seat: '5', from: 'Lahore', to: 'Peshawar', fare: 1, name: '', card: '', sex: null)]),
        refused('does not go'),
      );
    });

    test('a reservation holds a seat, frees it when its time runs out, and is cancelled when the seat is booked', () async {
      final id = await trip();
      final held = await bus.saveTicket(tripId: id, who: who('Hamza'), seats: [seat('7'), seat('8')], reserve: true);
      var t = (await bus.trip(id))!;
      expect((t.seat('7')!.look, t.reserved, t.toCollect, t.ticket(held)!.heldUntil), (SeatLook.reserved, 2, 0.0, DateTime(2026, 12, 24, 13, 30)));
      await expectLater(bus.saveTicket(tripId: id, who: who('Sara'), seats: [seat('8')]), refused('Seat 8 is already reserved for Hamza'));
      await expectLater(bus.saveTicket(tripId: id, who: who('Sara'), seats: [seat('9')], reserve: true, paidNow: 100), refused('takes no money'));
      final due = (await bus.withReservations(account)).trips.single;
      expect(due.id, id);

      now = DateTime(2026, 12, 24, 13, 30);
      t = (await bus.trip(id))!;
      expect((t.seat('7')!.look, t.seat('7')!.ranOut!.name, t.available), (SeatLook.free, 'Hamza', 45));
      await expectLater(bus.saveTicket(tripId: id, who: who('Sara'), seats: [seat('9')], reserve: true), refused('Issue the ticket instead'));
      await bus.saveTicket(tripId: id, who: who('Sara'), seats: [seat('8')], paidNow: 1500);
      t = (await bus.trip(id))!;
      expect((t.ticket(held)!.status, t.seat('8')!.holder!.name, t.seat('7')!.ranOut), (TicketStatus.cancelled, 'Sara', null));

      now = DateTime(2026, 12, 24, 9);
      final kept = await bus.saveTicket(tripId: id, who: who('Nida'), seats: [seat('20')], reserve: true);
      await bus.confirm(kept, paidNow: 1500);
      expect((await bus.trip(id))!.seat('20')!.look, SeatLook.booked);
    });

    test('a past day is final below the screen; a balance for it comes in on the day it is paid', () async {
      final id = await trip();
      final a = await bus.saveTicket(tripId: id, who: who('Ali Raza'), seats: [seat('1'), seat('2')], paidNow: 1000);
      await bus.saveCost(tripId: id, kind: BusCostKind.diesel, amount: 800);
      final sold = (await bus.trip(id))!;
      final before = (await bus.book(account, day, day)).day(day).sums;

      now = DateTime(2026, 12, 25, 0, 5);
      for (final change in <Future<void> Function()>[
        () => bus.saveTicket(tripId: id, who: who('Late'), seats: [seat('3')]),
        () => bus.saveTicket(tripId: id, id: a, who: who('Ali'), seats: [seat('1', fare: 1)]),
        () => bus.cancelTicket(a, refund: 1000),
        () => bus.changeSeat(id, sold.ticket(a)!.seats.first.id, '9'),
        () => bus.setBoarded(id, [sold.ticket(a)!.seats.first.id], boarded: true),
        () => bus.saveCost(tripId: id, kind: BusCostKind.toll, amount: 50),
        () => bus.saveCost(tripId: id, id: sold.costs.single.id, kind: BusCostKind.toll, amount: 50),
        () => bus.deleteCost(sold.costs.single),
        () => bus.deletePayment(sold.ticket(a)!.payments.single),
        () => bus.changeTrip(id, leaves: 900, road: _road.copyWith(takes: 2880), crew: noCrew),
        () => bus.setLeft(id, left: true),
        () => bus.setCancelled(id, cancelled: true),
        () => bus.deleteTrip(id),
      ]) {
        await expectLater(change(), refused('final'));
      }
      await expectLater(trip(), refused('today or a day to come'));

      await bus.receive(a, 1500, PayMethod.cash);
      final book = await bus.book(account, day, dayAfter(day, 1));
      final then = book.day(day), next = book.day(dayAfter(day, 1));
      expect((then.isFinal, then.sums.collected, then.sums.toCollect, then.sums.left), (true, before.collected, before.toCollect, before.left));
      expect((next.trips.length, next.sums.collected, next.later.single.ticket.name), (0, 1500.0, 'Ali Raza'));
      expect(book.ticket(a)!.owed, 500);
      expect((await bus.owing(account)).trips.single.id, id);

      final home = ledger.accounts.firstWhere((a) => a.name == 'Personal').id;
      await bus.close(id, cashBook: home);
      expect([for (final e in await repo.entries(accountId: home)) e.amount]..sort(), [800.0, 1000.0], reason: 'what the trip itself collected');
      await expectLater(bus.reopen(id, cashBooks: {home}), refused('final'));
    });

    test('a night bus is open until the day it arrives is over', () async {
      final id = await trip(leaves: 23 * 60);
      now = DateTime(2026, 12, 25, 11);
      await bus.saveCost(tripId: id, kind: BusCostKind.diesel, amount: 9000);
      expect((await bus.book(account, day, day)).day(day).isFinal, isFalse);
      now = DateTime(2026, 12, 26, 0, 1);
      await expectLater(bus.saveCost(tripId: id, kind: BusCostKind.toll, amount: 100), refused('final'));
    });

    test('closing writes one line in and one out, reopening takes both away; 60,000 less 22,000 leaves 38,000', () async {
      final id = await trip();
      await bus.saveTicket(tripId: id, who: who('Group'), seats: [for (var i = 1; i <= 40; i++) seat('$i')], paidNow: 60000);
      await bus.saveCost(tripId: id, kind: BusCostKind.diesel, amount: 20000);
      await bus.saveCost(tripId: id, kind: BusCostKind.commission, amount: 2000, fromCash: false);
      final t = (await bus.trip(id))!;
      expect((t.leftOver, t.cashInHand), (38000.0, 40000.0));
      final home = ledger.accounts.firstWhere((a) => a.name == 'Personal').id;
      await bus.close(id, cashBook: home);
      expect({for (final e in await repo.entries(accountId: home)) (e.type, e.amount)}, {(EntryType.cashIn, 60000.0), (EntryType.cashOut, 22000.0)});
      expect(await bus.lastCashBook(account), home);
      await expectLater(bus.saveCost(tripId: id, kind: BusCostKind.toll, amount: 1), refused('Reopen'));
      await expectLater(bus.reopen(id, cashBooks: {}), refused('cannot change'));
      await bus.reopen(id, cashBooks: {home});
      expect(await repo.entries(accountId: home), isEmpty);
      expect((await bus.trip(id))!.status, TripStatus.open);
    });

    test('another bus keeps the seats it has and lists the others; a changed bus leaves its trips; moving a ticket takes its money along', () async {
      final v = await bus.saveVehicle(accountId: account, look: look(45));
      final id = (await bus.addTrip(accountId: account, day: day, leaves: 840, road: _road, bus: v.look, vehicleId: v.id)).id;
      final a = await bus.saveTicket(tripId: id, who: who('Ali Raza'), seats: [seat('5'), seat('44')], paidNow: 3000);
      await bus.saveVehicle(accountId: account, id: v.id, look: look(20));
      expect((await bus.trip(id))!.total, 45);

      await bus.changeTrip(id, leaves: 840, road: _road.copyWith(fare: 2000), bus: look(30), crew: noCrew);
      var t = (await bus.trip(id))!;
      expect((t.total, t.seat('5')!.look, t.toPlace.single.seat.seat), (30, SeatLook.booked, '44'));
      expect(t.ticket(a)!.fares, 3000, reason: 'a new fare never changes a seat already booked');
      await bus.changeSeat(id, t.toPlace.single.id, '6');
      expect((await bus.trip(id))!.toPlace, isEmpty);

      final next = await trip(on: dayAfter(day, 2));
      await bus.setCancelled(id, cancelled: true);
      t = (await bus.trip(id))!;
      expect((t.booked, t.toCollect, t.toSettle.single.toGiveBack), (0, 0.0, 3000.0));
      await bus.moveTicket(a, next, {t.tickets.single.seats[0].id: '1', t.tickets.single.seats[1].id: '2'});
      expect(((await bus.trip(id))!.collected, (await bus.trip(next))!.collected, (await bus.trip(next))!.booked), (0.0, 3000.0, 2));

      final b = await bus.saveTicket(tripId: next, who: who('Sara'), seats: [seat('9')], paidNow: 1500);
      await bus.setCancelled(next, cancelled: true);
      now = DateTime(2026, 12, 28);
      await bus.cancelTicket(b, refund: 1500);
      expect((await bus.book(account, dayAfter(day, 4), dayAfter(day, 4))).day(now).sums.givenBack, 1500);
    });

    test('changing a ticket leaves a reservation reserved and can make a paid ticket cheaper; money given back keeps its payment', () async {
      final id = await trip();
      final held = await bus.saveTicket(tripId: id, who: who('Hamza'), seats: [seat('1')], reserve: true);
      await bus.saveTicket(tripId: id, id: held, who: who('Hamza', phone: '0300 1'), seats: [seat('1')]);
      expect((await bus.trip(id))!.ticket(held)!.status, TicketStatus.reserved);

      final a = await bus.saveTicket(tripId: id, who: who('Ali'), seats: [seat('2')], paidNow: 1500);
      await bus.saveTicket(tripId: id, id: a, who: who('Ali'), seats: [seat('2')], discount: 200);
      expect((await bus.trip(id))!.ticket(a)!.toGiveBack, 200);
      await bus.giveBack(a, 200, PayMethod.cash);
      final t = (await bus.trip(id))!.ticket(a)!;
      await expectLater(bus.deletePayment(t.payments.firstWhere((p) => !p.refund)), refused('given back first'));

      await bus.setCancelled(id, cancelled: true);
      await bus.giveBack(a, 1300, PayMethod.cash);
      expect((await bus.trip(id))!.toSettle.single.id, held, reason: 'one with its money back is settled');
      await bus.cancelTicket(held);
      expect((await bus.trip(id))!.toSettle, isEmpty);
    });

    test('a man beside a woman on another ticket is noticed', () async {
      final id = await trip();
      final a = await bus.saveTicket(tripId: id, who: who('Sara'), seats: [seat('1', sex: SeatSex.woman)]);
      final t = (await bus.trip(id))!;
      expect(t.womenBeside('2').single.name, 'Sara');
      expect([...t.womenBeside('3'), ...t.womenBeside('2', ticketId: a)], isEmpty);
    });

    test('I am reminded in the morning of a trip with seats reserved, the day before when it leaves early', () async {
      Future<String> soon(int leaves) async {
        final t = await BusRepository(repo).addTrip(accountId: account, day: dayAfter(DateTime.now(), 3), leaves: leaves, road: _road, bus: look(45));
        await BusRepository(repo).saveTicket(tripId: t.id, who: who('Ali'), seats: [seat('1'), seat('2')], reserve: true);
        return t.id;
      }

      final late = await soon(14 * 60), early = await soon(6 * 60);
      final due = {for (final d in await busDue(repo)) d.key: d};
      expect((due['bus:$late']!.due, due['bus:$early']!.due), (dayAfter(DateTime.now(), 3), dayAfter(DateTime.now(), 2)));
      expect(due['bus:$early']!.say(0), contains('tomorrow at 06:00 AM: 2 seats are reserved'));
    });

    test('a database from before Bus Fare upgrades with nothing changed, and old backups restore', () async {
      final home = (await repo.accounts()).firstWhere((a) => a.name == 'Personal');
      await repo.addEntry(accountId: home.id, type: EntryType.cashOut, amount: 120, note: 'Milk', occurredAt: day);
      final before = await repo.dump();
      // Back to version 17: without this phase's tables.
      for (final t in [...AppDatabase.busTables, ...AppDatabase.tailorTables, ...AppDatabase.todoTables, ...AppDatabase.instalmentTables, 'account_currencies', ...AppDatabase.cashTables, 'pay_details', 'cash_book_links']) {
        before.remove(t);
        await repo.db.execute('DROP TABLE $t');
      }
      await repo.db.delete('sync_outbox');
      await repo.db.setVersion(17);
      await repo.db.close();

      final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
      repo = LedgerRepository(db, repo.actor);
      expect(await db.getVersion(), AppDatabase.version);
      expect((await repo.entries(accountId: home.id)).single.note, 'Milk');
      for (final t in [...AppDatabase.busTables, ...AppDatabase.tailorTables, ...AppDatabase.todoTables, ...AppDatabase.instalmentTables, 'account_currencies', ...AppDatabase.cashTables, 'pay_details', 'cash_book_links']) {
        expect(await db.query(t), isEmpty);
      }
      expect(await db.query('sync_outbox'), isEmpty, reason: 'nothing new to upload for old data');

      await BusRepository(repo).saveSettings(BusSettings(accountId: home.id, name: 'City Bus'));
      expect([for (final r in await db.query('sync_outbox')) r['tbl']], ['bus_settings']);
      await repo.restore(before);
      expect(await db.query('bus_settings'), isEmpty);
      expect((await repo.entries(accountId: home.id)).single.amount, 120);
    });

    test('sync: waits for migration 0024, then uploads, also for a day that is over; a seat sold on two phones shows twice until one is moved', () async {
      final v = await bus.saveVehicle(accountId: account, look: look(45), photo: 'AAAA');
      final r = await bus.saveRoute(accountId: account, road: _road);
      await bus.saveTiming(accountId: account, routeId: r.id, vehicleId: v.id, leaves: 840, weekdays: 127);
      final timing = (await bus.setup(account)).timings.single;
      await bus.addTimetable(account, day, [timing]);
      await bus.addTimetable(account, day, [timing]);
      final id = BusRepository.tripId(timing.id, day);
      expect((await bus.book(account, day, day)).trips.single.id, id, reason: 'the same trip on every device');
      expect((await bus.setup(account)).offered(day, (await bus.book(account, day, day)).trips), isEmpty);
      final mine = await bus.saveTicket(tripId: id, who: who('Ali Raza', phone: '0300 1234567'), seats: [seat('12')], paidNow: 1500);
      now = DateTime(2026, 12, 25, 9);

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final cloud = _FakeCloud(server, repo.db);
      await Supabase.initialize(
        url: 'http://127.0.0.1:${server.port}',
        publishableKey: 'test',
        authOptions: const FlutterAuthClientOptions(localStorage: EmptyLocalStorage(), detectSessionInUri: false),
      );
      await Supabase.instance.client.auth.recoverSession(
        jsonEncode({
          'access_token': 'test',
          'token_type': 'bearer',
          'user': {
            'id': '00000000-0000-4000-8000-000000000010',
            'aud': 'authenticated',
            'app_metadata': <String, Object>{},
            'user_metadata': <String, Object>{},
            'created_at': '2026-12-01T00:00:00Z',
          },
        }),
      );
      final sync = _Cloud(ledger, ledger.settings);
      await sync.start();
      expect((sync.status, sync.error), (SyncState.synced, null));
      expect((cloud.uploads['bus_trips'], cloud.uploads['people']!.single['name']), (null, 'Ali Raza'));

      cloud.migrated = true;
      final stamp = DateTime.now().toUtc().toIso8601String();
      const theirs = '00000000-0000-4000-8000-0000000000aa';
      final ticket = (await repo.db.query('bus_tickets')).single, sold = (await repo.db.query('bus_ticket_seats')).single;
      final late = {'created_at': stamp, 'updated_at': stamp};
      cloud.theirs['bus_tickets'] = [{...ticket, ...late, 'id': theirs, 'name': 'Sara Ahmed', 'created_by': '00000000-0000-4000-8000-000000000020'}];
      cloud.theirs['bus_ticket_seats'] = [{...sold, ...late, 'id': '00000000-0000-4000-8000-0000000000ab', 'ticket_id': theirs}];
      sync.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await sync.sync();
      expect((sync.status, sync.error), (SyncState.synced, null));
      for (final t in ['bus_vehicles', 'bus_photos', 'bus_routes', 'bus_fares', 'bus_timetable', 'bus_trips', 'bus_tickets', 'bus_ticket_seats', 'bus_payments']) {
        expect(cloud.uploads[t], hasLength(1), reason: t);
      }
      expect(cloud.uploads['bus_payments']!.single['created_by'], '00000000-0000-4000-8000-000000000010');
      expect(await repo.db.query('sync_outbox'), isEmpty);
      const rows = String.fromEnvironment('ROWS');
      // For trying the migration by hand: what the app really sends.
      if (rows.isNotEmpty) File(rows).writeAsStringSync(jsonEncode(cloud.uploads));

      now = DateTime(2026, 12, 24, 10);
      var t = (await bus.trip(id))!;
      expect({for (final h in t.twice.single.holders) h.name}, {'Ali Raza', 'Sara Ahmed'});
      expect((t.twice.single.name, t.booked), ('12', 1));
      await bus.changeSeat(id, t.ticket(mine)!.seats.single.id, '13');
      t = (await bus.trip(id))!;
      expect((t.twice.length, t.booked), (0, 2));
      sync.dispose();
    });
  });
}
