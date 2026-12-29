import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/models/models.dart';
import '../data/repositories/bus_repository.dart';
import 'bus.dart';
import 'ledger_controller.dart';

export '../data/repositories/bus_repository.dart' show BusLocked, Passenger, SeatDraft;
export 'bus.dart';

class BusController extends ChangeNotifier {
  final LedgerController ledger;
  final BusRepository repo;
  final String accountId;

  BusController(this.ledger, {BusRepository? repo}) : repo = repo ?? BusRepository(ledger.repo), accountId = ledger.current!.id {
    day = dayOf(this.repo.clock());
    ledger.addListener(_onLedger);
  }

  bool loading = true;
  bool _writing = false;
  bool _gone = false;
  int _seen = -1;
  Timer? _next;

  BusSetup setup = BusSetup.empty;

  /// The day on the screen, and the two before it for a bus that is still on the road.
  BusBook book = BusBook.empty;

  late DateTime day;

  List<Account> cashBooks = const [];

  bool get canEdit => ledger.current?.id == accountId && (ledger.current?.canEdit ?? false);

  String get name => ledger.accounts.where((a) => a.id == accountId).firstOrNull?.name ?? busStand;

  /// What a ticket is headed with: the company's own name, or the account's.
  String get company => setup.settings.name.isEmpty ? name : setup.settings.name;

  DateTime get now => repo.clock();
  DateTime get today => dayOf(now);

  /// Today or a day to come: trips can be added to it.
  bool get toCome => !day.isBefore(today);

  BusDay get onDay => book.day(day);

  /// Trips of the days before that are not over yet, shown on today's screen.
  List<TripState> get stillOpen => day != today
      ? const []
      : [for (final t in book.trips) if (t.trip.day.isBefore(day) && t.canBook) t];

  List<BusTiming> get offered => toCome ? setup.offered(day, book.trips) : const [];

  @override
  void dispose() {
    _gone = true;
    _next?.cancel();
    ledger.removeListener(_onLedger);
    super.dispose();
  }

  void _onLedger() {
    if (_writing || loading || ledger.revision == _seen || ledger.current?.id != accountId) return;
    unawaited(_reload());
  }

  Future<void> load() async {
    await _reload();
    loading = false;
    if (!_gone) notifyListeners();
  }

  Future<void> _reload() async {
    _photos.clear();
    _seen = ledger.revision;
    final of = day;
    final (s, b) = await (repo.setup(accountId), repo.book(accountId, dayAfter(of, -2), of)).wait;
    // Another day was opened while this one was read.
    if (_gone || of != day) return;
    setup = s;
    book = b;
    cashBooks = [
      for (final a in ledger.accounts)
        if (a.isCashBook && a.canEdit) a,
    ];
    _waitForNext();
    notifyListeners();
  }

  /// A reservation that runs out, or midnight, changes the screen with no one touching it.
  void _waitForNext() {
    _next?.cancel();
    final wait = book.nextChange.difference(now);
    _next = Timer(wait + const Duration(seconds: 1), () {
      if (!_writing) unawaited(_reload());
    });
  }

  Future<void> show(DateTime d) async {
    day = dayOf(d);
    await _reload();
  }

  /// After any write: the ledger tells sync and reminders, then this reloads.
  Future<T> _write<T>(Future<T> Function() work) async {
    _writing = true;
    try {
      final result = await ledger.write(accountId, work);
      await ledger.changed();
      await _reload();
      return result;
    } finally {
      _writing = false;
    }
  }

  /// A ticket of a day that is not on the screen, such as one still owed.
  Future<TicketState?> findTicket(String id) => repo.ticket(id);

  Future<TripState?> findTripOf(String ticketId) async {
    final t = await repo.ticket(ticketId);
    return t == null ? null : repo.trip(t.trip.id);
  }

  final _photos = <String, Future<Uint8List?>>{};

  /// Read once: an empty answer is kept too.
  Future<Uint8List?> photo(String? vehicleId) => vehicleId == null
      ? Future.value()
      : _photos[vehicleId] ??= repo.photo(vehicleId).then((p) {
          try {
            return p == null || p.isEmpty ? null : base64Decode(p);
          } on FormatException {
            return null;
          }
        });

  /// Read when a form opens, not with every change: a bus carries many people.
  Future<List<Person>> people() => ledger.repo.people(accountId: accountId);

  /// Who a ticket is sent to: the phone and email as given for it.
  Person passenger(TicketState t) => Person(
    id: t.ticket.personId,
    accountId: accountId,
    name: t.name,
    phone: t.ticket.phone,
    email: t.ticket.email,
    createdAt: t.ticket.createdAt,
    updatedAt: t.ticket.updatedAt,
  );

  Set<String> get _books => {for (final a in cashBooks) a.id};

  Future<void> saveSettings(BusSettings s) => _write(() => repo.saveSettings(s));

  Future<BusVehicle> saveVehicle({String? id, required BusLook look, String? photo}) =>
      _write(() => repo.saveVehicle(accountId: accountId, id: id, look: look, photo: photo));

  Future<void> deleteVehicle(BusVehicle v) => _write(() => repo.deleteVehicle(v));

  Future<BusRoute> saveRoute({String? id, required BusRoad road}) => _write(() => repo.saveRoute(accountId: accountId, id: id, road: road));

  Future<void> deleteRoute(BusRoute r) => _write(() => repo.deleteRoute(r));

  Future<void> saveTiming({String? id, required String routeId, required String vehicleId, required int leaves, required int weekdays}) =>
      _write(() => repo.saveTiming(accountId: accountId, id: id, routeId: routeId, vehicleId: vehicleId, leaves: leaves, weekdays: weekdays));

  Future<void> deleteTiming(BusTiming t) => _write(() => repo.deleteTiming(t));

  Future<void> addTimetable(List<BusTiming> timings) => _write(() => repo.addTimetable(accountId, day, timings));

  Future<BusTrip> addTrip({required DateTime day, required int leaves, required BusRoad road, required BusVehicle bus, String? routeId, BusCrew crew = noCrew}) =>
      _write(
        () => repo.addTrip(accountId: accountId, day: day, leaves: leaves, road: road, bus: bus.look, vehicleId: bus.id, routeId: routeId, crew: crew),
      );

  Future<void> changeTrip(String id, {required int leaves, required BusRoad road, BusVehicle? bus, required BusCrew crew}) =>
      _write(() => repo.changeTrip(id, leaves: leaves, road: road, bus: bus?.look, vehicleId: bus?.id, crew: crew));

  Future<void> setLeft(String id, {required bool left}) => _write(() => repo.setLeft(id, left: left));

  Future<void> setCancelled(String id, {required bool cancelled}) => _write(() => repo.setCancelled(id, cancelled: cancelled));

  Future<void> deleteTrip(String id) => _write(() => repo.deleteTrip(id));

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
  }) => _write(
    () => repo.saveTicket(
      tripId: tripId,
      id: id,
      who: who,
      seats: seats,
      discount: discount,
      note: note,
      reserve: reserve,
      paidNow: paidNow,
      method: method,
    ),
  );

  Future<void> confirm(String ticketId, {double paidNow = 0, PayMethod method = PayMethod.cash}) =>
      _write(() => repo.confirm(ticketId, paidNow: paidNow, method: method));

  Future<void> receive(String ticketId, double amount, PayMethod method) => _write(() => repo.receive(ticketId, amount, method));

  Future<void> giveBack(String ticketId, double amount, PayMethod method) => _write(() => repo.giveBack(ticketId, amount, method));

  Future<void> cancelTicket(String ticketId, {double refund = 0, PayMethod method = PayMethod.cash}) =>
      _write(() => repo.cancelTicket(ticketId, refund: refund, method: method));

  Future<void> changeSeat(String tripId, String ticketSeatId, String to) => _write(() => repo.changeSeat(tripId, ticketSeatId, to));

  Future<void> moveTicket(String ticketId, String toTripId, Map<String, String> seats) => _write(() => repo.moveTicket(ticketId, toTripId, seats));

  Future<void> setBoarded(String tripId, Iterable<String> ticketSeatIds, {required bool boarded}) =>
      _write(() => repo.setBoarded(tripId, ticketSeatIds, boarded: boarded));

  Future<void> deletePayment(BusPayment p) => _write(() => repo.deletePayment(p));

  Future<void> saveCost({required String tripId, String? id, required BusCostKind kind, required double amount, String note = '', bool fromCash = true}) =>
      _write(() => repo.saveCost(tripId: tripId, id: id, kind: kind, amount: amount, note: note, fromCash: fromCash));

  Future<void> deleteCost(BusCost c) => _write(() => repo.deleteCost(c));

  Future<void> close(String tripId, {Account? cashBook}) => _write(() => repo.close(tripId, cashBook: cashBook?.id));

  Future<void> reopen(String tripId) => _write(() => repo.reopen(tripId, cashBooks: _books));

  Future<Account?> lastCashBook() async {
    final id = await repo.lastCashBook(accountId);
    return cashBooks.where((a) => a.id == id).firstOrNull;
  }
}
