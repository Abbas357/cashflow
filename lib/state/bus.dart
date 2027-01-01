import 'dart:math' as math;

import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../data/repositories/bus_repository.dart';
import '../data/repositories/ledger_repository.dart';
import '../l10n/bus_texts.dart';
import '../l10n/shared_texts.dart';
import '../services/receipt.dart';
import '../services/reminders.dart';
import 'dues.dart';
import 'group.dart' show apportion, fromCents, toCents;

export '../services/receipt.dart' show receiptNumber;
export 'dues.dart';


/// [total] over [weights]; nothing to spread it by gives nothing to each.
List<int> _spread(int total, List<int> weights) =>
    total == 0 || weights.every((w) => w == 0) ? List.filled(weights.length, 0) : apportion(total, weights);

String clock(int minutes) => Fmt.time(DateTime(2000, 1, 1, 0, minutes));

String takesText(int minutes) {
  final h = minutes ~/ 60, m = minutes % 60;
  if (m == 0) return h == 0 ? '' : busWords.takesHours(h);
  return h == 0 ? busWords.takesMinutes(m) : busWords.takesBoth(h, m);
}

/// A ticket's money in whole cents: a discount is spread over the seats by their fares, so the destinations add up to what was charged.
class TicketSums {
  final List<int> fares;
  final int discount;
  final List<int> charges;

  const TicketSums._(this.fares, this.discount, this.charges);

  factory TicketSums.of(List<double> seatFares, {double discount = 0}) {
    final fares = [for (final f in seatFares) toCents(f)];
    final all = fares.fold(0, (s, f) => s + f);
    final off = math.min(math.max(toCents(discount), 0), all);
    final each = _spread(off, fares);
    return TicketSums._(fares, off, [for (final (i, f) in fares.indexed) f - each[i]]);
  }

  int get total => fares.fold(0, (s, f) => s + f);
  int get charged => total - discount;

  double get totalAmount => fromCents(total);
  double get discountAmount => fromCents(discount);
  double get chargedAmount => fromCents(charged);
}

enum TicketStatus { booked, reserved, ranOut, cancelled }

/// One seat of a ticket, with its part of the discount and of what was paid.
class SeatOf {
  final TicketState ticket;
  final TicketSeat seat;
  final int _charged;
  final int _paid;

  const SeatOf(this.ticket, this.seat, this._charged, this._paid);

  String get id => seat.id;
  String get name => seat.name.isEmpty ? ticket.name : seat.name;

  /// A seat with its own passenger never shows the card of the one who bought the ticket.
  String get card => seat.card.isNotEmpty || seat.name.isNotEmpty ? seat.card : ticket.ticket.card;

  double get charged => fromCents(_charged);
  double get paid => fromCents(_paid);

  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    final last = words.length > 1 ? String.fromCharCode(words.last.runes.first) : '';
    return '${String.fromCharCode(words.first.runes.first)}$last'.toUpperCase();
  }
}

class TicketState {
  final BusTicket ticket;
  final BusTrip trip;
  final List<BusPayment> payments;
  final DateTime now;
  late final List<SeatOf> seats;
  late final TicketSums sums;

  TicketState(this.ticket, this.trip, List<TicketSeat> own, this.payments, this.now) {
    sums = TicketSums.of([for (final s in own) s.fare], discount: ticket.discount);
    final paid = _spread(math.max(0, math.min(_net, sums.charged)), sums.charges);
    seats = [for (final (i, s) in own.indexed) SeatOf(this, s, sums.charges[i], paid[i])];
  }

  String get id => ticket.id;
  String get number => receiptNumber(ticket.id);
  String get name => ticket.name.isEmpty ? busWords.passenger : ticket.name;
  String get seatNames => seats.map((s) => s.seat.seat).join(texts.comma);
  String get seatsText => busWords.seatsNamed(seats.length, seatNames);

  static int _sum(Iterable<BusPayment> list) => list.fold(0, (s, p) => s + (p.refund ? -1 : 1) * toCents(p.amount));

  /// Money that came or went before the trip's day was over; later money belongs to the day it happened on.
  bool inTime(BusPayment p) => !p.day.isAfter(trip.lastDay);

  int get _net => _sum(payments);
  int get _netThen => _sum(payments.where(inTime));

  bool get cancelled => ticket.cancelledAt != null;

  /// Taking money confirms a reservation, also when the two reached this device apart.
  bool get booked => !cancelled && (ticket.confirmedAt != null || _net > 0);

  DateTime get heldUntil => trip.leavesAt.subtract(Duration(minutes: ticket.holdMinutes));

  TicketStatus get status {
    if (cancelled) return TicketStatus.cancelled;
    if (booked) return TicketStatus.booked;
    return now.isBefore(heldUntil) ? TicketStatus.reserved : TicketStatus.ranOut;
  }

  /// Its seats are not for anyone else.
  bool get holds => status == TicketStatus.booked || status == TicketStatus.reserved;

  double get fares => sums.totalAmount;
  double get discount => sums.discountAmount;
  double get charged => sums.chargedAmount;

  double get received => fromCents(_sum(payments.where((p) => !p.refund)));
  double get givenBack => fromCents(-_sum(payments.where((p) => p.refund)));
  double get paid => fromCents(_net);

  /// A reservation is not a sale yet, and a cancelled trip charges no one.
  bool get _charges => booked && !trip.cancelled;

  double get owed => _charges ? fromCents(math.max(0, sums.charged - _net)) : 0;
  bool get owing => owed >= 0.005;

  /// What was owed when the day ended, which no later payment changes.
  double get owedThen => _charges ? fromCents(math.max(0, sums.charged - _netThen)) : 0;

  /// Money that belongs to the passenger: all of it when the trip was cancelled, else what is past the charge.
  double get toGiveBack {
    if (cancelled) return 0;
    return fromCents(math.max(0, trip.cancelled ? _net : _net - (booked ? sums.charged : 0)));
  }

  /// Kept from a cancelled ticket: it stays as income.
  double get kept => cancelled ? fromCents(math.max(0, _net)) : 0;

  bool get allBoarded => seats.isNotEmpty && seats.every((s) => s.seat.boarded);

  String get payText => _pay(busWords.payWord);

  /// At the end of a line.
  String get payTextInside => _pay(busWords.payWordInside);

  String _pay(String Function(String pay) word) {
    if (cancelled) return kept >= 0.005 ? busWords.statusKept(Fmt.money(kept)) : word('cancelled');
    if (status != TicketStatus.booked) return word(status.name);
    if (toGiveBack >= 0.005) return busWords.cancelledToGiveBack(Fmt.money(toGiveBack));
    if (!owing) return word('paid');
    return paid >= 0.005 ? busWords.statusLeft(Fmt.money(owed)) : word('notPaid');
  }
}

enum SeatLook { free, reserved, booked }

class SeatState {
  final BusSeat seat;

  /// More than one only after two devices sold it offline.
  final List<SeatOf> holders;

  /// The seat is free again, and booking it cancels this reservation.
  final SeatOf? ranOut;

  const SeatState(this.seat, this.holders, this.ranOut);

  String get name => seat.name;
  bool get free => holders.isEmpty;
  bool get twice => holders.length > 1;
  SeatOf? get holder => holders.firstOrNull;

  SeatLook get look {
    if (free) return SeatLook.free;
    return holders.any((h) => h.ticket.booked) ? SeatLook.booked : SeatLook.reserved;
  }
}

enum TripStatus {
  open,
  left,
  closed,
  cancelled;

  String get label => switch (this) {
    open => busWords.tripOpen,
    left => busWords.tripLeft,
    closed => busWords.tripClosed,
    cancelled => busWords.tripCancelled,
  };
}

class TripState {
  final BusTrip trip;
  final List<TicketState> tickets;
  final List<BusCost> costs;
  final DateTime now;

  TripState(this.trip, this.tickets, this.costs, this.now);

  String get id => trip.id;
  String get title => trip.road.title;
  DateTime get leavesAt => trip.leavesAt;
  SeatPlan get plan => trip.bus.seats;

  /// Nothing about it can change any more, except money that is still owed or due back.
  bool get isFinal => trip.isFinal(now);

  bool get canChange => !isFinal && !trip.closed;
  bool get canBook => canChange && !trip.cancelled;

  /// Reserving is over once a reservation made now would already have run out.
  bool canReserve(int holdMinutes) => canBook && !trip.left && now.isBefore(leavesAt.subtract(Duration(minutes: holdMinutes)));

  TripStatus get status {
    if (trip.cancelled) return TripStatus.cancelled;
    if (trip.closed) return TripStatus.closed;
    return trip.left ? TripStatus.left : TripStatus.open;
  }

  late final Map<String, SeatState> _seats = () {
    final held = <String, List<SeatOf>>{}, late = <String, SeatOf>{};
    for (final t in tickets) {
      for (final s in t.seats) {
        if (t.holds) {
          (held[s.seat.seat] ??= []).add(s);
        } else if (t.status == TicketStatus.ranOut) {
          late[s.seat.seat] = s;
        }
      }
    }
    return {
      for (final s in plan.seats)
        s.name: SeatState(s, held[s.name] ?? const [], held[s.name] == null ? late[s.name] : null),
    };
  }();

  List<SeatState> get seats => _seats.values.toList();

  SeatState? seat(String name) => _seats[name];

  /// Seats sold on a bus that was changed for one without them.
  late final List<SeatOf> toPlace = [
    for (final t in tickets)
      if (t.holds)
        for (final s in t.seats)
          if (!_seats.containsKey(s.seat.seat)) s,
  ];

  List<SeatState> get twice => [for (final s in seats) if (s.twice) s];

  TicketState? ticket(String id) => tickets.where((t) => t.id == id).firstOrNull;

  /// The women beside [seat] on another ticket: said when it is being sold to a man, never refused (decision 23).
  List<SeatOf> womenBeside(String seat, {String? ticketId}) {
    final s = plan.seat(seat);
    if (s == null) return const [];
    return [
      for (final o in plan.beside(s))
        for (final h in _seats[o.name]!.holders)
          if (h.seat.sex == SeatSex.woman && h.ticket.id != ticketId) h,
    ];
  }

  /// Every passenger with a seat, in the order of the seats.
  List<SeatOf> get passengers => [for (final s in seats) ...s.holders.where((h) => h.ticket.booked), ...toPlace.where((s) => s.ticket.booked)];

  int _count(SeatLook look) => trip.cancelled ? 0 : seats.where((s) => s.look == look).length;

  int get total => trip.cancelled ? 0 : plan.count;
  int get booked => _count(SeatLook.booked);
  int get reserved => _count(SeatLook.reserved);
  int get available => total - booked - reserved;

  Iterable<BusPayment> get _inTime => tickets.expand((t) => t.payments.where(t.inTime));

  static double _money(Iterable<double> list) => fromCents(list.fold(0, (s, v) => s + toCents(v)));

  /// What the issued tickets were charged.
  double get fares => _money(tickets.where((t) => t._charges).map((t) => t.charged));

  double get received => _money(_inTime.where((p) => !p.refund).map((p) => p.amount));
  double get givenBack => _money(_inTime.where((p) => p.refund).map((p) => p.amount));

  /// What came in less what was given back, up to the end of the trip's day.
  double get collected => fromCents(toCents(received) - toCents(givenBack));

  double receivedBy(PayMethod m) => _money(_inTime.where((p) => !p.refund && p.method == m).map((p) => p.amount));

  double get toCollect => _money(tickets.map((t) => t.owedThen));

  double get cost => _money(costs.map((c) => c.amount));
  double get costFromCash => _money(costs.where((c) => c.fromCash).map((c) => c.amount));

  double get leftOver => fromCents(toCents(collected) - toCents(cost));

  double get cashInHand => fromCents(
    toCents(receivedBy(PayMethod.cash)) -
        toCents(_money(_inTime.where((p) => p.refund && p.method == PayMethod.cash).map((p) => p.amount))) -
        toCents(costFromCash),
  );

  /// Something done offline before it was closed reached this device after.
  bool get changedSinceClosed =>
      trip.closed &&
      (toCents(trip.closedIn ?? 0) != toCents(collected) || toCents(trip.closedOut ?? 0) != toCents(cost));

  /// Tickets of a cancelled trip still to be moved, cancelled or given their money back; once the day is over only the money is left.
  List<TicketState> get toSettle => [
    if (trip.cancelled)
      for (final t in tickets)
        if (t.toGiveBack >= 0.005 || (!isFinal && t.holds && t.payments.isEmpty)) t,
  ];
}

/// Money received or given back after the day of its trip was over.
typedef LaterMoney = ({TicketState ticket, BusPayment payment});

class TripSums {
  final int trips;
  final int seats;
  final int booked;
  final int reserved;
  final double fares;
  final double received;
  final double givenBack;
  final double toCollect;
  final double costs;

  const TripSums._(this.trips, this.seats, this.booked, this.reserved, this.fares, this.received, this.givenBack, this.toCollect, this.costs);

  factory TripSums.of(Iterable<TripState> list, {Iterable<LaterMoney> later = const []}) {
    int n(int Function(TripState t) of) => list.fold(0, (s, t) => s + of(t));
    double m(double Function(TripState t) of) => fromCents(list.fold(0, (s, t) => s + toCents(of(t))));
    double after({required bool refund}) =>
        fromCents(later.where((l) => l.payment.refund == refund).fold(0, (s, l) => s + toCents(l.payment.amount)));
    return TripSums._(
      n((t) => t.trip.cancelled ? 0 : 1),
      n((t) => t.total),
      n((t) => t.booked),
      n((t) => t.reserved),
      m((t) => t.fares),
      m((t) => t.received) + after(refund: false),
      m((t) => t.givenBack) + after(refund: true),
      m((t) => t.toCollect),
      m((t) => t.cost),
    );
  }

  int get available => seats - booked - reserved;
  double get collected => fromCents(toCents(received) - toCents(givenBack));
  double get left => fromCents(toCents(collected) - toCents(costs));

  /// 0 to 1.
  double get full => seats == 0 ? 0 : booked / seats;

  String get fullText => '${(full * 100).round()}%';
}

class BusDay {
  final DateTime day;
  final List<TripState> trips;
  final List<LaterMoney> later;
  final DateTime now;

  const BusDay(this.day, this.trips, this.later, this.now);

  bool get past => day.isBefore(dayOf(now));

  /// A night bus still on the road keeps its own trip open, not the whole day.
  bool get isFinal => past && trips.every((t) => t.isFinal);

  TripSums get sums => TripSums.of(trips, later: later);
}

typedef Destination = ({String from, String to, int seats, double fares, double usual});

typedef TripGroup = ({String name, TripSums sums});

class BusBook {
  /// By day, then by time. Trips of other days are here too, when money of theirs came or went in the days asked for.
  final List<TripState> trips;

  final DateTime now;

  const BusBook(this.trips, this.now);

  static final empty = BusBook(const [], DateTime(2000));

  factory BusBook.of({
    required List<BusTrip> trips,
    required List<BusTicket> tickets,
    required List<TicketSeat> seats,
    required List<BusPayment> payments,
    required List<BusCost> costs,
    DateTime? now,
  }) {
    final at = now ?? DateTime.now();
    Map<String, List<T>> by<T>(List<T> list, String Function(T v) key) {
      final out = <String, List<T>>{};
      for (final v in list) {
        (out[key(v)] ??= []).add(v);
      }
      return out;
    }

    final seatsOf = by(seats, (s) => s.ticketId), paid = by(payments, (p) => p.ticketId);
    final ticketsOf = by(tickets, (t) => t.tripId), costsOf = by(costs, (c) => c.tripId);
    return BusBook(
      [
        for (final t in trips)
          TripState(
            t,
            [
              for (final k in ticketsOf[t.id] ?? const <BusTicket>[])
                TicketState(
                  k,
                  t,
                  [...?seatsOf[k.id]]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
                  [...?paid[k.id]]..sort((a, b) => a.occurredAt.compareTo(b.occurredAt)),
                  at,
                ),
            ],
            costsOf[t.id] ?? const [],
            at,
          ),
      ]..sort((a, b) => a.leavesAt.compareTo(b.leavesAt)),
      at,
    );
  }

  DateTime get today => dayOf(now);

  TripState? trip(String id) => trips.where((t) => t.id == id).firstOrNull;

  TicketState? ticket(String id) {
    for (final t in trips) {
      if (t.ticket(id) case final k?) return k;
    }
    return null;
  }

  static bool _within(DateTime day, DateTime from, DateTime to) => !day.isBefore(from) && !day.isAfter(to);

  /// The trips from [from] up to and with [to].
  List<TripState> between(DateTime from, DateTime to) => [for (final t in trips) if (_within(t.trip.day, dayOf(from), dayOf(to))) t];

  List<LaterMoney> laterBetween(DateTime from, DateTime to) => [
    for (final t in trips)
      for (final k in t.tickets)
        for (final p in k.payments)
          if (!k.inTime(p) && _within(p.day, dayOf(from), dayOf(to))) (ticket: k, payment: p),
  ];

  BusDay day(DateTime d) => BusDay(dayOf(d), between(d, d), laterBetween(d, d), now);

  /// Each day from [from] up to and with [to] that has a trip or money.
  List<BusDay> days(DateTime from, DateTime to) {
    final trips = <DateTime, List<TripState>>{}, later = <DateTime, List<LaterMoney>>{};
    for (final t in between(from, to)) {
      (trips[t.trip.day] ??= []).add(t);
    }
    for (final l in laterBetween(from, to)) {
      (later[l.payment.day] ??= []).add(l);
    }
    final all = {...trips.keys, ...later.keys}.toList()..sort();
    return [for (final d in all) BusDay(d, trips[d] ?? const [], later[d] ?? const [], now)];
  }

  static List<Destination> destinations(Iterable<TripState> trips) {
    final seats = <(String, String), List<SeatOf>>{}, usual = <(String, String), double>{};
    for (final t in trips) {
      if (t.trip.cancelled) continue;
      for (final k in t.tickets.where((k) => k.booked)) {
        for (final s in k.seats) {
          final key = (s.seat.from, s.seat.to);
          (seats[key] ??= []).add(s);
          if (t.trip.road.fareOf(key.$1, key.$2) case final f?) usual[key] = f;
        }
      }
    }
    double most(List<SeatOf> list) {
      final times = <double, int>{};
      for (final s in list) {
        times[s.seat.fare] = (times[s.seat.fare] ?? 0) + 1;
      }
      return times.entries.reduce((a, b) => b.value > a.value ? b : a).key;
    }

    return [
      for (final MapEntry(:key, value: list) in seats.entries)
        (
          from: key.$1,
          to: key.$2,
          seats: list.length,
          fares: fromCents(list.fold(0, (s, v) => s + v._charged)),
          usual: usual[key] ?? most(list),
        ),
    ]..sort((a, b) => b.fares.compareTo(a.fares));
  }

  static List<TripGroup> grouped(Iterable<TripState> trips, String Function(TripState t) name) {
    final by = <String, List<TripState>>{};
    for (final t in trips) {
      (by[name(t)] ??= []).add(t);
    }
    return [for (final e in by.entries) (name: e.key, sums: TripSums.of(e.value))]
      ..sort((a, b) => b.sums.collected.compareTo(a.sums.collected));
  }

  /// When something here changes by itself: a reservation runs out, or a day ends.
  DateTime get nextChange {
    var next = dayAfter(today, 1);
    for (final t in trips) {
      for (final k in t.tickets) {
        if (k.status == TicketStatus.reserved && k.heldUntil.isBefore(next)) next = k.heldUntil;
      }
    }
    return next;
  }
}

class BusSetup {
  final BusSettings settings;
  final List<BusVehicle> vehicles;
  final List<BusRoute> routes;

  /// By time.
  final List<BusTiming> timings;

  const BusSetup(this.settings, this.vehicles, this.routes, this.timings);

  static const empty = BusSetup(BusSettings(accountId: ''), [], [], []);

  BusVehicle? vehicle(String? id) => vehicles.where((v) => v.id == id).firstOrNull;
  BusRoute? route(String? id) => routes.where((r) => r.id == id).firstOrNull;

  /// A trip can be added.
  bool get ready => vehicles.isNotEmpty && routes.isNotEmpty;

  /// The trips of the timetable that [day] does not have yet.
  List<BusTiming> offered(DateTime day, Iterable<TripState> trips) {
    final here = {for (final t in trips) t.id};
    return [
      for (final t in timings)
        if (t.runsOn(day) && route(t.routeId) != null && vehicle(t.vehicleId) != null && !here.contains(BusRepository.tripId(t.id, day))) t,
    ];
  }
}

/// On the morning of a trip with seats reserved and not paid; the day before for one whose reservations are over by then.
Future<List<DueItem>> busDue(LedgerRepository ledger, {bool forToday = false}) async {
  await busTexts.follow();
  final repo = BusRepository(ledger);
  final out = <DueItem>[];
  for (final a in await ledger.accounts()) {
    if (a.type != AccountType.bus || !forToday && !a.canEdit) continue;
    final book = await repo.withReservations(a.id);
    for (final t in book.trips) {
      if (!t.canBook) continue;
      final held = [for (final k in t.tickets) if (k.status == TicketStatus.reserved) k];
      if (held.isEmpty) continue;
      final day = t.trip.day;
      final until = held.map((k) => k.heldUntil).reduce((a, b) => a.isAfter(b) ? a : b);
      final early = !until.isAfter(DateTime(day.year, day.month, day.day, 10));
      final seats = held.fold(0, (n, k) => n + k.seats.length);
      final due = early && !forToday ? dayAfter(day, -1) : day;
      out.add(
        DueItem(
          key: 'bus:${t.id}',
          due: due,
          title: a.name,
          account: a.id,
          say: (days) => switch (days + daysBetween(due, day)) {
            0 => busWords.dueToday(t.title, clock(t.trip.leaves), seats),
            1 => busWords.dueTomorrow(t.title, clock(t.trip.leaves), seats),
            _ => busWords.dueOn(t.title, Fmt.dayNoYear(day), clock(t.trip.leaves), seats),
          },
          nudge: true,
          until: early ? null : until,
        ),
      );
    }
  }
  return out;
}
