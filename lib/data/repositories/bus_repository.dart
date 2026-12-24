import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/formatters.dart';
import '../../state/bus.dart';
import '../models/models.dart';
import 'ledger_repository.dart';

/// Refused: a day that is final, a closed trip, a seat that is taken, or money that does not add up.
class BusLocked implements Exception {
  final String message;
  const BusLocked(this.message);

  @override
  String toString() => message;
}

/// Who a ticket is for, as typed. With no [personId] a new person is added.
typedef Passenger = ({String? personId, String name, String phone, String email, String card});

typedef SeatDraft = ({String? id, String seat, String from, String to, double fare, String name, String card, SeatSex? sex});

/// Every change goes through [_change], [_sell] or a payment's own rule, so a day that is past stays as it was whatever a screen asks for.
class BusRepository {
  final LedgerRepository ledger;

  final DateTime Function() clock;

  BusRepository(this.ledger, {this.clock = DateTime.now});

  Database get db => ledger.db;

  /// Two days: a trip that takes longer would never become final.
  static const longest = 2 * 24 * 60;

  static String partId(String id, String part) => const Uuid().v5(Namespace.url.value, 'cashflow:bus:$id:$part');

  /// The same on every device, so a timetable's trip added on two of them is one trip.
  static String tripId(String timetableId, DateTime day) => partId(timetableId, dayCode(day));

  static double cents(double v) => (v * 100).roundToDouble() / 100;

  static Map<String, Object?> get _gone {
    final now = isoNow();
    return {'deleted_at': now, 'updated_at': now};
  }

  static Future<List<Map<String, Object?>>> _rows(DatabaseExecutor ex, String table, String accountId) =>
      ex.query(table, where: 'deleted_at IS NULL AND account_id = ?', whereArgs: [accountId], orderBy: 'created_at');

  static Future<void> _upsert(DatabaseExecutor txn, String table, Map<String, Object?> row) async {
    final changed = await txn.update(table, {...row}..remove('created_at'), where: 'id = ?', whereArgs: [row['id']]);
    if (changed == 0) await txn.insert(table, row);
  }

  static Future<void> _patch(DatabaseExecutor ex, String table, String id, Map<String, Object?> values) =>
      ex.update(table, {...values, 'updated_at': isoNow()}, where: 'id = ?', whereArgs: [id]);

  // Setting up

  Future<BusSetup> setup(String accountId) async {
    final own = await db.query('bus_settings', where: 'id = ? AND deleted_at IS NULL', whereArgs: [accountId]);
    final fares = <String, List<Map<String, Object?>>>{};
    for (final r in await _rows(db, 'bus_fares', accountId)) {
      (fares[r['route_id'] as String] ??= []).add(r);
    }
    int place(Map<String, Object?> r) => (r['sort_order'] as num? ?? 0).toInt();
    return BusSetup(
      own.isEmpty ? BusSettings(accountId: accountId) : BusSettings.fromRow(own.first),
      [for (final r in await _rows(db, 'bus_vehicles', accountId)) BusVehicle.fromRow(r)],
      [
        for (final r in await _rows(db, 'bus_routes', accountId))
          BusRoute.fromRow(r, [
            for (final f in [...?fares[r['id']]]..sort((a, b) => place(a).compareTo(place(b)))) partFareOf(f),
          ]),
      ],
      [for (final r in await _rows(db, 'bus_timetable', accountId)) BusTiming.fromRow(r)]..sort((a, b) => a.leaves.compareTo(b.leaves)),
    );
  }

  Future<void> saveSettings(BusSettings s) => db.transaction((txn) => _upsert(txn, 'bus_settings', {...s.toRow(DateTime.now()), 'deleted_at': null}));

  /// [photo] is the small picture as base64: null leaves it as it is, empty takes it away.
  Future<BusVehicle> saveVehicle({required String accountId, String? id, required BusLook look, String? photo}) => db.transaction((txn) async {
    if (look.name.trim().isEmpty) throw ArgumentError('A bus needs a name or a number');
    if (look.seats.count == 0) throw ArgumentError('A bus needs seats');
    final now = DateTime.now();
    final v = BusVehicle(id: id ?? LedgerRepository.newId(), accountId: accountId, look: look, createdAt: now, updatedAt: now);
    await _upsert(txn, 'bus_vehicles', v.toRow());
    if (photo != null) {
      final own = partId(v.id, 'photo');
      if (photo.isEmpty) {
        await txn.update('bus_photos', _gone, where: 'id = ? AND deleted_at IS NULL', whereArgs: [own]);
      } else {
        await _upsert(txn, 'bus_photos', {
          'id': own,
          'account_id': accountId,
          'vehicle_id': v.id,
          'photo': photo,
          'created_at': toIso(now),
          'updated_at': toIso(now),
          'deleted_at': null,
        });
      }
    }
    return v;
  });

  /// The picture of a bus as base64, read only when it is shown.
  Future<String?> photo(String vehicleId) async {
    final rows = await db.query('bus_photos', columns: ['photo'], where: 'id = ? AND deleted_at IS NULL', whereArgs: [partId(vehicleId, 'photo')]);
    return rows.firstOrNull?['photo'] as String?;
  }

  /// Trips already made keep their own copy of the bus.
  Future<void> deleteVehicle(BusVehicle v) => db.transaction((txn) async {
    await txn.update('bus_photos', _gone, where: 'vehicle_id = ? AND deleted_at IS NULL', whereArgs: [v.id]);
    await txn.update('bus_timetable', _gone, where: 'vehicle_id = ? AND deleted_at IS NULL', whereArgs: [v.id]);
    await txn.update('bus_vehicles', _gone, where: 'id = ?', whereArgs: [v.id]);
  });

  Future<BusRoute> saveRoute({required String accountId, String? id, required BusRoad road}) => db.transaction((txn) async {
    final clean = _road(road);
    final now = DateTime.now();
    final r = BusRoute(id: id ?? LedgerRepository.newId(), accountId: accountId, road: clean, createdAt: now, updatedAt: now);
    await _upsert(txn, 'bus_routes', r.toRow());
    await txn.update(
      'bus_fares',
      _gone,
      where: 'route_id = ? AND deleted_at IS NULL AND sort_order >= ?',
      whereArgs: [r.id, clean.parts.length],
    );
    for (final (i, p) in clean.parts.indexed) {
      await _upsert(txn, 'bus_fares', {
        'id': partId(r.id, 'fare:$i'),
        'account_id': accountId,
        'route_id': r.id,
        'from_place': p.from,
        'to_place': p.to,
        'fare': p.fare,
        'sort_order': i,
        'created_at': toIso(now),
        'updated_at': toIso(now),
        'deleted_at': null,
      });
    }
    return r;
  });

  static BusRoad _road(BusRoad r) {
    final from = r.from.trim(), to = r.to.trim();
    if (from.isEmpty || to.isEmpty) throw ArgumentError('A route needs a from and a to');
    if (r.takes < 0 || r.takes > longest) throw ArgumentError('A trip takes at most two days');
    final stops = [for (final s in r.stops) if (s.trim().isNotEmpty) s.trim()];
    final clean = BusRoad(from: from, to: to, stops: stops, takes: r.takes, fare: cents(r.fare < 0 ? 0 : r.fare));
    return clean.copyWith(
      parts: [
        for (final p in r.parts)
          if (clean.has(p.from.trim(), p.to.trim()) && p.fare > 0) (from: p.from.trim(), to: p.to.trim(), fare: cents(p.fare)),
      ],
    );
  }

  Future<void> deleteRoute(BusRoute r) => db.transaction((txn) async {
    await txn.update('bus_fares', _gone, where: 'route_id = ? AND deleted_at IS NULL', whereArgs: [r.id]);
    await txn.update('bus_timetable', _gone, where: 'route_id = ? AND deleted_at IS NULL', whereArgs: [r.id]);
    await txn.update('bus_routes', _gone, where: 'id = ?', whereArgs: [r.id]);
  });

  Future<void> saveTiming({required String accountId, String? id, required String routeId, required String vehicleId, required int leaves, required int weekdays}) =>
      db.transaction((txn) async {
        if (weekdays & 127 == 0) throw ArgumentError('Choose at least one day');
        final now = DateTime.now();
        await _upsert(
          txn,
          'bus_timetable',
          BusTiming(
            id: id ?? LedgerRepository.newId(),
            accountId: accountId,
            routeId: routeId,
            vehicleId: vehicleId,
            leaves: leaves,
            weekdays: weekdays & 127,
            createdAt: now,
            updatedAt: now,
          ).toRow(),
        );
      });

  Future<void> deleteTiming(BusTiming t) => db.update('bus_timetable', _gone, where: 'id = ?', whereArgs: [t.id]);

  // Reading

  /// The trips of the days asked for, and those of other days whose money came or went in them.
  Future<BusBook> book(String accountId, DateTime from, DateTime to) async {
    final a = dayOf(from), b = dayOf(to);
    final rows = await db.rawQuery(
      '''SELECT id FROM bus_trips WHERE account_id = ? AND day BETWEEN ? AND ?
         UNION
         SELECT t.trip_id FROM bus_payments p JOIN bus_tickets t ON t.id = p.ticket_id
         WHERE p.account_id = ? AND p.deleted_at IS NULL AND p.occurred_at >= ? AND p.occurred_at < ?''',
      [accountId, dayCode(a), dayCode(b), accountId, toIso(a), toIso(dayAfter(b, 1))],
    );
    return _book(db, [for (final r in rows) r['id'] as String]);
  }

  Future<BusBook> withReservations(String accountId) async {
    final rows = await db.rawQuery(
      '''SELECT DISTINCT t.trip_id AS id FROM bus_tickets t JOIN bus_trips r ON r.id = t.trip_id
         WHERE t.account_id = ? AND t.deleted_at IS NULL AND t.confirmed_at IS NULL AND t.cancelled_at IS NULL
           AND r.cancelled_at IS NULL AND r.closed_at IS NULL AND r.day >= ?''',
      [accountId, dayCode(clock())],
    );
    return _book(db, [for (final r in rows) r['id'] as String]);
  }

  /// Every trip with a ticket not paid in full, or with money to give back.
  Future<BusBook> owing(String accountId) async {
    final rows = await db.rawQuery(
      '''SELECT DISTINCT trip_id AS id FROM (
           SELECT t.trip_id, r.cancelled_at AS off,
             (SELECT COALESCE(SUM(s.fare), 0) FROM bus_ticket_seats s WHERE s.ticket_id = t.id AND s.deleted_at IS NULL) AS fares,
             t.discount AS discount,
             (SELECT COALESCE(SUM(CASE p.kind WHEN 'refund' THEN -p.amount ELSE p.amount END), 0)
                FROM bus_payments p WHERE p.ticket_id = t.id AND p.deleted_at IS NULL) AS paid
           FROM bus_tickets t JOIN bus_trips r ON r.id = t.trip_id
           WHERE t.account_id = ? AND t.deleted_at IS NULL AND t.cancelled_at IS NULL)
         WHERE (off IS NULL AND ABS(MAX(fares - discount, 0) - paid) > 0.004) OR (off IS NOT NULL AND paid > 0.004)''',
      [accountId],
    );
    return _book(db, [for (final r in rows) r['id'] as String]);
  }

  Future<BusBook> _book(DatabaseExecutor ex, List<String> ids) async {
    final trips = <BusTrip>[], tickets = <BusTicket>[], seats = <TicketSeat>[], payments = <BusPayment>[], costs = <BusCost>[];
    // SQLite takes a limited number of values in one question.
    for (var i = 0; i < ids.length; i += 400) {
      final part = ids.sublist(i, i + 400 > ids.length ? ids.length : i + 400);
      final marks = List.filled(part.length, '?').join(', ');
      Future<List<Map<String, Object?>>> own(String table) => ex.rawQuery(
        '''SELECT x.* FROM $table x JOIN bus_tickets t ON t.id = x.ticket_id
           WHERE x.deleted_at IS NULL AND t.deleted_at IS NULL AND t.trip_id IN ($marks)''',
        part,
      );
      // A trip deleted on one device while a seat was sold on another stays, with its ticket.
      for (final r in await ex.rawQuery(
        '''SELECT * FROM bus_trips r WHERE id IN ($marks)
           AND (deleted_at IS NULL OR EXISTS (SELECT 1 FROM bus_tickets t WHERE t.trip_id = r.id AND t.deleted_at IS NULL))''',
        part,
      )) {
        trips.add(BusTrip.fromRow(r));
      }
      for (final r in await ex.query('bus_tickets', where: 'deleted_at IS NULL AND trip_id IN ($marks)', whereArgs: part, orderBy: 'created_at')) {
        tickets.add(BusTicket.fromRow(r));
      }
      seats.addAll([for (final r in await own('bus_ticket_seats')) TicketSeat.fromRow(r)]);
      payments.addAll([for (final r in await own('bus_payments')) BusPayment.fromRow(r)]);
      for (final r in await ex.query('bus_costs', where: 'deleted_at IS NULL AND trip_id IN ($marks)', whereArgs: part, orderBy: 'created_at')) {
        costs.add(BusCost.fromRow(r));
      }
    }
    return BusBook.of(trips: trips, tickets: tickets, seats: seats, payments: payments, costs: costs, now: clock());
  }

  Future<TripState> _trip(DatabaseExecutor ex, String id) async {
    final t = (await _book(ex, [id])).trip(id);
    if (t == null) throw const BusLocked('This trip is no longer here.');
    return t;
  }

  Future<TripState?> trip(String id) async => (await _book(db, [id])).trip(id);

  Future<TicketState> _ticket(DatabaseExecutor ex, String id) async {
    final rows = await ex.query('bus_tickets', columns: ['trip_id'], where: 'id = ? AND deleted_at IS NULL', whereArgs: [id]);
    final t = rows.isEmpty ? null : (await _trip(ex, rows.first['trip_id'] as String)).ticket(id);
    if (t == null) throw const BusLocked('This ticket is no longer here.');
    return t;
  }

  Future<TicketState?> ticket(String id) async {
    final rows = await db.query('bus_tickets', columns: ['trip_id'], where: 'id = ? AND deleted_at IS NULL', whereArgs: [id]);
    return rows.isEmpty ? null : (await trip(rows.first['trip_id'] as String))?.ticket(id);
  }

  /// The ticket a scanned number belongs to, wherever it is.
  Future<TicketState?> byNumber(String accountId, String number) async {
    final m = RegExp(r'^R-([0-9A-F]{8})$').firstMatch(number.trim().toUpperCase());
    if (m == null) return null;
    final rows = await db.query(
      'bus_tickets',
      columns: ['id'],
      where: 'account_id = ? AND deleted_at IS NULL AND id LIKE ?',
      whereArgs: [accountId, '${m[1]!.toLowerCase()}%'],
      limit: 1,
    );
    return rows.isEmpty ? null : ticket(rows.first['id'] as String);
  }

  // The rules

  static void _change(TripState t) {
    if (t.isFinal) throw BusLocked('${Fmt.dayShort(t.trip.day)} is over, so it is final. Nothing in it can be changed.');
    if (t.trip.closed) throw const BusLocked('This trip is closed. Reopen it first.');
  }

  static void _sell(TripState t) {
    _change(t);
    if (t.trip.cancelled) throw const BusLocked('This trip is cancelled.');
  }

  void _toCome(DateTime day) {
    if (dayOf(day).isBefore(dayOf(clock()))) throw const BusLocked('A trip can only be added for today or a day to come.');
  }

  /// Refused with the name of who has a seat. A reservation that ran out on one of them is cancelled in the same step.
  static Future<void> _take(Transaction txn, TripState t, Iterable<String> seats, String? ticketId, DateTime now) async {
    final list = seats.toList();
    if (list.isEmpty) throw const BusLocked('Choose a seat first.');
    if (list.toSet().length != list.length) throw const BusLocked('The same seat is chosen twice.');
    final late = <String>{};
    for (final name in list) {
      final s = t.seat(name);
      if (s == null) throw BusLocked('This bus has no seat $name.');
      final other = s.holders.where((h) => h.ticket.id != ticketId).firstOrNull;
      if (other != null) {
        throw BusLocked('Seat $name is already ${other.ticket.booked ? 'booked' : 'reserved'} for ${other.name}.');
      }
      if (s.ranOut case final r? when r.ticket.id != ticketId) late.add(r.ticket.id);
    }
    for (final id in late) {
      await _patch(txn, 'bus_tickets', id, {'cancelled_at': toIso(now)});
    }
  }

  // Trips

  BusTrip _newTrip(String id, String accountId, DateTime day, int leaves, BusRoad road, BusLook bus, {String? timetableId, String? routeId, String? vehicleId, BusCrew crew = noCrew}) {
    if (bus.seats.count == 0) throw ArgumentError('Choose a bus');
    final now = DateTime.now();
    return BusTrip(
      id: id,
      accountId: accountId,
      timetableId: timetableId,
      routeId: routeId,
      vehicleId: vehicleId,
      day: dayOf(day),
      leaves: leaves.clamp(0, 1439),
      road: _road(road),
      bus: bus,
      crew: crew,
      createdBy: ledger.actor.id,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> addTimetable(String accountId, DateTime day, List<BusTiming> timings) async {
    _toCome(day);
    final s = await setup(accountId);
    await db.transaction((txn) async {
      for (final t in timings) {
        final route = s.route(t.routeId), bus = s.vehicle(t.vehicleId);
        if (route == null || bus == null) continue;
        final id = tripId(t.id, day);
        final here = await txn.query('bus_trips', columns: ['deleted_at'], where: 'id = ?', whereArgs: [id]);
        if (here.isNotEmpty && here.first['deleted_at'] == null) continue;
        final trip = _newTrip(id, accountId, day, t.leaves, route.road, bus.look, timetableId: t.id, routeId: route.id, vehicleId: bus.id);
        await _upsert(txn, 'bus_trips', {...trip.toRow(), 'deleted_at': null});
      }
    });
  }

  Future<BusTrip> addTrip({
    required String accountId,
    required DateTime day,
    required int leaves,
    required BusRoad road,
    required BusLook bus,
    String? routeId,
    String? vehicleId,
    BusCrew crew = noCrew,
  }) async {
    _toCome(day);
    final t = _newTrip(LedgerRepository.newId(), accountId, day, leaves, road, bus, routeId: routeId, vehicleId: vehicleId, crew: crew);
    await db.insert('bus_trips', t.toRow());
    return t;
  }

  /// For this trip alone. Its day stays, and no fare of a seat already booked changes.
  Future<void> changeTrip(String id, {required int leaves, required BusRoad road, BusLook? bus, String? vehicleId, required BusCrew crew}) =>
      db.transaction((txn) async {
        final old = await _trip(txn, id);
        _sell(old);
        final t = old.trip;
        final changed = _newTrip(
          id,
          t.accountId,
          t.day,
          leaves,
          road,
          bus ?? t.bus,
          routeId: t.routeId,
          vehicleId: bus == null ? t.vehicleId : vehicleId,
          crew: crew,
        );
        if (changed.isFinal(clock())) throw const BusLocked('With this time the trip would already be over.');
        await _patch(txn, 'bus_trips', id, changed.planRow());
      });

  Future<void> setLeft(String id, {required bool left}) => db.transaction((txn) async {
    _sell(await _trip(txn, id));
    await _patch(txn, 'bus_trips', id, {'left_at': left ? toIso(clock()) : null});
  });

  Future<void> setCancelled(String id, {required bool cancelled}) => db.transaction((txn) async {
    _change(await _trip(txn, id));
    await _patch(txn, 'bus_trips', id, {'cancelled_at': cancelled ? toIso(clock()) : null});
  });

  /// Only a trip that nothing was written on; any other is cancelled instead.
  Future<void> deleteTrip(String id) => db.transaction((txn) async {
    final t = await _trip(txn, id);
    _change(t);
    if (t.tickets.isNotEmpty || t.costs.isNotEmpty) throw const BusLocked('This trip has tickets or costs. Cancel it instead.');
    await txn.update('bus_trips', _gone, where: 'id = ?', whereArgs: [id]);
  });

  // Tickets

  Future<String> _person(Transaction txn, String accountId, Passenger who) async {
    if (who.personId case final id?) return id;
    if (who.name.trim().isEmpty) throw ArgumentError('Type the name of the passenger');
    final now = DateTime.now();
    final p = Person(
      id: LedgerRepository.newId(),
      accountId: accountId,
      name: who.name.trim(),
      phone: who.phone.trim(),
      email: who.email.trim().toLowerCase(),
      createdAt: now,
      updatedAt: now,
    );
    await txn.insert('people', p.toRow());
    return p.id;
  }

  Future<void> _pay(Transaction txn, BusTicket t, double amount, PayMethod method, {bool refund = false}) async {
    final now = DateTime.now();
    await txn.insert(
      'bus_payments',
      BusPayment(
        id: LedgerRepository.newId(),
        accountId: t.accountId,
        ticketId: t.id,
        refund: refund,
        amount: cents(amount),
        occurredAt: clock(),
        method: method,
        createdBy: ledger.actor.id,
        createdAt: now,
        updatedAt: now,
      ).toRow(),
    );
  }

  /// Issues a ticket, or with [reserve] holds its seats; with [id] it changes one. A reservation takes no money: money makes it a ticket.
  Future<String> saveTicket({
    required String tripId,
    String? id,
    required Passenger who,
    required List<SeatDraft> seats,
    double discount = 0,
    String note = '',
    bool reserve = false,
    double paidNow = 0,
    PayMethod method = PayMethod.cash,
  }) => db.transaction((txn) async {
    final trip = await _trip(txn, tripId);
    _sell(trip);
    final old = id == null ? null : trip.ticket(id);
    if (id != null && (old == null || old.cancelled)) throw const BusLocked('This ticket is no longer here.');
    final now = clock();
    await _take(txn, trip, [for (final s in seats) s.seat], id, now);
    for (final s in seats) {
      if (!trip.trip.road.has(s.from, s.to)) throw BusLocked('The bus does not go from ${s.from} to ${s.to}.');
    }
    final sums = TicketSums.of([for (final s in seats) s.fare < 0 ? 0 : s.fare], discount: discount);
    final paying = cents(paidNow);
    if (reserve && paying >= 0.01) throw const BusLocked('A reservation takes no money. Issue the ticket instead.');
    final hold = old?.ticket.holdMinutes ?? (await _holdMinutes(txn, trip.trip.accountId));
    if (reserve && old == null && !trip.canReserve(hold)) {
      throw BusLocked('Seats are held until $hold minutes before the trip leaves, and that time has come. Issue the ticket instead.');
    }
    if (paying >= 0.01 && paying > cents(sums.chargedAmount - (old?.paid ?? 0)) + 0.004) throw const BusLocked('That is more than the ticket costs.');

    final made = DateTime.now();
    final ticket = BusTicket(
      id: id ?? LedgerRepository.newId(),
      accountId: trip.trip.accountId,
      tripId: tripId,
      personId: await _person(txn, trip.trip.accountId, who),
      name: who.name,
      phone: who.phone,
      email: who.email,
      card: who.card,
      discount: sums.discountAmount,
      note: note,
      holdMinutes: hold,
      reservedAt: old?.ticket.reservedAt ?? (reserve ? now : null),
      // Changing a reservation does not confirm it.
      confirmedAt: old == null ? (reserve ? null : now) : old.ticket.confirmedAt,
      createdBy: old?.ticket.createdBy ?? ledger.actor.id,
      createdAt: old?.ticket.createdAt ?? made,
      updatedAt: made,
    );
    await _upsert(txn, 'bus_tickets', ticket.toRow());
    final was = {for (final s in old?.seats ?? const <SeatOf>[]) s.id: s.seat};
    for (final (i, s) in seats.indexed) {
      final before = was.remove(s.id);
      await _upsert(
        txn,
        'bus_ticket_seats',
        TicketSeat(
          id: before?.id ?? LedgerRepository.newId(),
          accountId: ticket.accountId,
          ticketId: ticket.id,
          seat: s.seat,
          from: s.from,
          to: s.to,
          fare: cents(s.fare < 0 ? 0 : s.fare),
          name: s.name,
          card: s.card,
          sex: s.sex,
          boardedAt: before?.boardedAt,
          sortOrder: i,
          createdAt: before?.createdAt ?? made,
          updatedAt: made,
        ).toRow(),
      );
    }
    for (final gone in was.keys) {
      await txn.update('bus_ticket_seats', _gone, where: 'id = ?', whereArgs: [gone]);
    }
    if (paying >= 0.01) await _pay(txn, ticket, paying, method);
    return ticket.id;
  });

  Future<int> _holdMinutes(DatabaseExecutor ex, String accountId) async {
    final rows = await ex.query('bus_settings', columns: ['hold_minutes'], where: 'id = ? AND deleted_at IS NULL', whereArgs: [accountId]);
    return (rows.firstOrNull?['hold_minutes'] as num?)?.toInt() ?? 30;
  }

  /// Also one whose time ran out, while its seats are still free.
  Future<void> confirm(String ticketId, {double paidNow = 0, PayMethod method = PayMethod.cash}) => db.transaction((txn) async {
    final t = await _ticket(txn, ticketId);
    final trip = await _trip(txn, t.trip.id);
    _sell(trip);
    if (t.cancelled) throw const BusLocked('This reservation is cancelled.');
    await _take(txn, trip, [for (final s in t.seats) s.seat.seat], ticketId, clock());
    if (cents(paidNow) > cents(t.charged - t.paid) + 0.004) throw const BusLocked('That is more than the ticket costs.');
    await _patch(txn, 'bus_tickets', ticketId, {'confirmed_at': toIso(t.ticket.confirmedAt ?? clock())});
    if (cents(paidNow) >= 0.01) await _pay(txn, t.ticket, paidNow, method);
  });

  /// Also for a day that is past: the money is a new line on the day it comes in.
  Future<void> receive(String ticketId, double amount, PayMethod method) => db.transaction((txn) async {
    final t = await _ticket(txn, ticketId);
    final trip = await _trip(txn, t.trip.id);
    if (!trip.isFinal) _sell(trip);
    if (cents(amount) < 0.01) throw const BusLocked('Enter the amount.');
    if (!t.owing || cents(amount) > t.owed + 0.004) throw BusLocked('Only ${Fmt.money(t.owed)} is still to pay on this ticket.');
    await _pay(txn, t.ticket, amount, method);
  });

  /// Money that was paid past what the ticket costs.
  Future<void> giveBack(String ticketId, double amount, PayMethod method) => db.transaction((txn) async {
    final t = await _ticket(txn, ticketId);
    final trip = await _trip(txn, t.trip.id);
    if (!trip.isFinal) _change(trip);
    if (cents(amount) < 0.01) throw const BusLocked('Enter the amount.');
    if (cents(amount) > t.toGiveBack + 0.004) throw BusLocked('Only ${Fmt.money(t.toGiveBack)} is due back on this ticket.');
    await _pay(txn, t.ticket, amount, method, refund: true);
  });

  /// Frees the seats and gives [refund] back; the rest of what was paid stays as income. On a cancelled trip it can still be done after the day is over.
  Future<void> cancelTicket(String ticketId, {double refund = 0, PayMethod method = PayMethod.cash}) => db.transaction((txn) async {
    final t = await _ticket(txn, ticketId);
    final trip = await _trip(txn, t.trip.id);
    if (!(trip.isFinal && trip.trip.cancelled && t.toGiveBack >= 0.005)) _change(trip);
    if (t.cancelled) throw const BusLocked('This ticket is already cancelled.');
    if (cents(refund) > t.paid + 0.004) throw BusLocked('Only ${Fmt.money(t.paid)} was paid on this ticket.');
    if (cents(refund) >= 0.01) await _pay(txn, t.ticket, refund, method, refund: true);
    await _patch(txn, 'bus_tickets', ticketId, {'cancelled_at': toIso(clock())});
  });

  Future<void> changeSeat(String tripId, String ticketSeatId, String to) => db.transaction((txn) async {
    final trip = await _trip(txn, tripId);
    _sell(trip);
    final own = [for (final t in trip.tickets) for (final s in t.seats) if (s.id == ticketSeatId) s].firstOrNull;
    if (own == null || own.ticket.cancelled) throw const BusLocked('This ticket is no longer here.');
    if (own.ticket.seats.any((s) => s.seat.seat == to)) throw BusLocked('Seat $to is on this ticket already.');
    await _take(txn, trip, [to], own.ticket.id, clock());
    await _patch(txn, 'bus_ticket_seats', ticketSeatId, {'seat': to});
  });

  /// With its money and its fares. [seats] names the new seat of each of its seats.
  Future<void> moveTicket(String ticketId, String toTripId, Map<String, String> seats) => db.transaction((txn) async {
    final t = await _ticket(txn, ticketId);
    _change(await _trip(txn, t.trip.id));
    if (t.cancelled) throw const BusLocked('This ticket is cancelled.');
    final to = await _trip(txn, toTripId);
    _sell(to);
    if (to.id == t.trip.id) throw const BusLocked('The ticket is on this trip already.');
    if (!t.booked && !to.canReserve(t.ticket.holdMinutes)) throw const BusLocked('That trip leaves too soon to hold a seat on it. Confirm the reservation first.');
    if (t.seats.any((s) => seats[s.id] == null)) throw const BusLocked('Choose a seat for each passenger.');
    await _take(txn, to, [for (final s in t.seats) seats[s.id]!], ticketId, clock());
    await _patch(txn, 'bus_tickets', ticketId, {'trip_id': toTripId});
    for (final s in t.seats) {
      final same = to.trip.road.has(s.seat.from, s.seat.to);
      await _patch(txn, 'bus_ticket_seats', s.id, {
        'seat': seats[s.id],
        'boarded_at': null,
        if (!same) 'from_place': to.trip.road.from,
        if (!same) 'to_place': to.trip.road.to,
      });
    }
  });

  Future<void> setBoarded(String tripId, Iterable<String> ticketSeatIds, {required bool boarded}) => db.transaction((txn) async {
    final trip = await _trip(txn, tripId);
    _sell(trip);
    final here = {for (final t in trip.tickets) if (t.booked) for (final s in t.seats) s.id};
    for (final id in ticketSeatIds) {
      if (!here.contains(id)) throw const BusLocked('Only a passenger with a ticket can be marked as boarded.');
      await _patch(txn, 'bus_ticket_seats', id, {'boarded_at': boarded ? toIso(clock()) : null});
    }
  });

  /// One typed by mistake. Money that came in after the trip's day can be taken back only on the day it came.
  Future<void> deletePayment(BusPayment p) => db.transaction((txn) async {
    final t = await _ticket(txn, p.ticketId);
    final trip = await _trip(txn, t.trip.id);
    if (t.inTime(p)) {
      _change(trip);
    } else if (p.day != dayOf(clock())) {
      throw BusLocked('${Fmt.dayShort(p.day)} is over, so it is final. Nothing in it can be changed.');
    }
    if (!p.refund && cents(t.received - p.amount) < t.givenBack - 0.004) {
      throw const BusLocked('Money was given back from this payment. Delete the money given back first.');
    }
    await txn.update('bus_payments', _gone, where: 'id = ?', whereArgs: [p.id]);
  });

  // The money of a trip

  Future<void> saveCost({required String tripId, String? id, required BusCostKind kind, required double amount, String note = '', bool fromCash = true}) =>
      db.transaction((txn) async {
        final trip = await _trip(txn, tripId);
        _change(trip);
        if (cents(amount) < 0.01) throw const BusLocked('Enter the amount.');
        final old = trip.costs.where((c) => c.id == id).firstOrNull;
        if (id != null && old == null) throw const BusLocked('This cost is no longer here.');
        final now = DateTime.now();
        await _upsert(
          txn,
          'bus_costs',
          BusCost(
            id: id ?? LedgerRepository.newId(),
            accountId: trip.trip.accountId,
            tripId: tripId,
            kind: kind,
            note: note,
            amount: cents(amount),
            occurredAt: old?.occurredAt ?? clock(),
            fromCash: fromCash,
            createdBy: old?.createdBy ?? ledger.actor.id,
            createdAt: now,
            updatedAt: now,
          ).toRow(),
        );
      });

  Future<void> deleteCost(BusCost c) => db.transaction((txn) async {
    _change(await _trip(txn, c.tripId));
    await txn.update('bus_costs', _gone, where: 'id = ?', whereArgs: [c.id]);
  });

  /// Also a trip that is past, as closing changes no number in it.
  Future<void> close(String tripId, {String? cashBook}) => db.transaction((txn) async {
    final t = await _trip(txn, tripId);
    if (t.trip.cancelled) throw const BusLocked('This trip is cancelled.');
    if (t.trip.closed) throw const BusLocked('This trip is already closed.');
    final now = clock();
    if (dayOf(now).isBefore(t.trip.day)) throw const BusLocked('A trip can be closed from the day it leaves.');
    final what = '${t.title}, ${Fmt.stamp(t.leavesAt)}${t.trip.bus.name.isEmpty ? '' : ', ${t.trip.bus.name}'}';
    Future<String?> line(EntryType type, double amount, String note) async {
      if (cashBook == null || amount < 0.01) return null;
      final e = await ledger.addEntry(accountId: cashBook, type: type, amount: amount, note: note, occurredAt: now, txn: txn);
      return e.id;
    }

    await _patch(txn, 'bus_trips', tripId, {
      'closed_at': toIso(now),
      'closed_in': t.collected,
      'closed_out': t.cost,
      'cash_in_id': await line(EntryType.cashIn, t.collected, '$busStand: $what'),
      'cash_out_id': await line(EntryType.cashOut, t.cost, '$busStand costs: $what'),
    });
  });

  /// Takes its cash book lines away. Refused when one of them is in a cash book this person cannot change, or closing again would count it twice.
  Future<void> reopen(String tripId, {required Set<String> cashBooks}) => db.transaction((txn) async {
    final t = await _trip(txn, tripId);
    if (t.isFinal) throw BusLocked('${Fmt.dayShort(t.trip.day)} is over, so it is final. The trip stays closed.');
    if (!t.trip.closed) return;
    for (final id in [t.trip.cashInId, t.trip.cashOutId].nonNulls) {
      final rows = await txn.query('entries', where: 'id = ?', whereArgs: [id]);
      if (rows.isEmpty || !cashBooks.contains(rows.first['account_id'])) {
        throw const BusLocked('Its lines are in a cash book you cannot change. The person who closed the trip can reopen it.');
      }
      if (rows.first['deleted_at'] == null) await ledger.deleteEntry(Entry.fromRow(rows.first), txn: txn);
    }
    await _patch(txn, 'bus_trips', tripId, {'closed_at': null, 'closed_in': null, 'closed_out': null, 'cash_in_id': null, 'cash_out_id': null});
  });

  Future<String?> lastCashBook(String accountId) async {
    final last = await db.rawQuery(
      '''SELECT e.account_id FROM bus_trips t LEFT JOIN entries e ON e.id = COALESCE(t.cash_in_id, t.cash_out_id)
         WHERE t.account_id = ? AND t.deleted_at IS NULL AND t.closed_at IS NOT NULL ORDER BY t.closed_at DESC LIMIT 1''',
      [accountId],
    );
    return last.firstOrNull?['account_id'] as String?;
  }
}
