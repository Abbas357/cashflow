import 'dart:convert';

import '../../core/utils/days.dart';
import '../../l10n/bus_texts.dart';
import '../../l10n/shared_texts.dart';
import 'models.dart';

export 'bus_seats.dart';

double _num(Object? v) => (v as num? ?? 0).toDouble();

int _int(Object? v) => (v as num? ?? 0).toInt();

String _text(Object? v) => v as String? ?? '';

DateTime? _at(Object? v) => v == null ? null : fromIso(v as String);

String? _iso(DateTime? d) => d == null ? null : toIso(d);

List<Object?> _list(Object? v) {
  try {
    return jsonDecode(v as String? ?? '[]') as List;
  } on Object {
    return const [];
  }
}

/// The company at the top of a ticket. One per account: its id is the account's.
class BusSettings {
  final String accountId;
  final String name;
  final String address;
  final String phone;
  final String footer;

  /// A reservation is held until this many minutes before the trip leaves.
  final int holdMinutes;

  final DateTime? createdAt;

  const BusSettings({
    required this.accountId,
    this.name = '',
    this.address = '',
    this.phone = '',
    this.footer = '',
    this.holdMinutes = 30,
    this.createdAt,
  });

  factory BusSettings.fromRow(Map<String, Object?> r) => BusSettings(
    accountId: r['account_id'] as String,
    name: _text(r['name']),
    address: _text(r['address']),
    phone: _text(r['phone']),
    footer: _text(r['footer']),
    holdMinutes: (r['hold_minutes'] as num?)?.toInt() ?? 30,
    createdAt: fromIso(r['created_at'] as String),
  );

  Map<String, Object?> toRow(DateTime now) => {
    'id': accountId,
    'account_id': accountId,
    'name': name.trim(),
    'address': address.trim(),
    'phone': phone.trim(),
    'footer': footer.trim(),
    'hold_minutes': holdMinutes < 0 ? 0 : holdMinutes,
    'created_at': toIso(createdAt ?? now),
    'updated_at': toIso(now),
  };
}

/// What prints on a ticket about the bus. A trip keeps its own copy of it.
class BusLook {
  final String name;
  final String plate;
  final String className;

  /// Typed as it should read: "Wi-Fi, charging, meals".
  final String onBoard;

  final SeatPlan seats;

  const BusLook({required this.name, this.plate = '', this.className = '', this.onBoard = '', this.seats = const SeatPlan()});

  /// "Daewoo 7, LEA 1234".
  String get title => [name, plate].where((s) => s.isNotEmpty).join(texts.comma);

  String get extras => [className, onBoard].where((s) => s.isNotEmpty).join(texts.comma);
}

class BusVehicle {
  final String id;
  final String accountId;
  final BusLook look;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BusVehicle({required this.id, required this.accountId, required this.look, required this.createdAt, required this.updatedAt});

  String get name => look.name;

  factory BusVehicle.fromRow(Map<String, Object?> r) => BusVehicle(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    look: BusLook(
      name: _text(r['name']),
      plate: _text(r['plate']),
      className: _text(r['class_name']),
      onBoard: _text(r['on_board']),
      seats: SeatPlan.decode(r['seats'] as String?),
    ),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'name': look.name.trim(),
    'plate': look.plate.trim(),
    'class_name': look.className.trim(),
    'on_board': look.onBoard.trim(),
    'seats': look.seats.encode(),
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

typedef PartFare = ({String from, String to, double fare});

/// From one place to another: a route has one, and each trip keeps its own copy.
class BusRoad {
  final String from;
  final String to;
  final List<String> stops;

  /// Minutes; 0 when it was not typed.
  final int takes;

  final double fare;

  /// The fares of a part of the way.
  final List<PartFare> parts;

  const BusRoad({required this.from, required this.to, this.stops = const [], this.takes = 0, this.fare = 0, this.parts = const []});

  /// In the order the bus reaches them.
  List<String> get places => [from, ...stops, to];

  bool has(String from, String to) {
    final a = places.indexOf(from), b = places.lastIndexOf(to);
    return a >= 0 && b > a;
  }

  /// Null when no fare was kept for that part of the way.
  double? fareOf(String from, String to) {
    if (from == this.from && to == this.to) return fare;
    return parts.where((p) => p.from == from && p.to == to).firstOrNull?.fare;
  }

  BusRoad copyWith({int? takes, double? fare, List<PartFare>? parts}) =>
      BusRoad(from: from, to: to, stops: stops, takes: takes ?? this.takes, fare: fare ?? this.fare, parts: parts ?? this.parts);
}

/// Apart from the class, so that on the web the texts stay out of the first download.
extension BusRoadText on BusRoad {
  String get title => busWords.fromTo(from, to);
}

Map<String, Object?> _roadRow(BusRoad r) => {
  'from_place': r.from.trim(),
  'to_place': r.to.trim(),
  'stops': jsonEncode(r.stops),
  'takes': r.takes < 0 ? 0 : r.takes,
  'fare': r.fare,
};

class BusRoute {
  final String id;
  final String accountId;
  final BusRoad road;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BusRoute({required this.id, required this.accountId, required this.road, required this.createdAt, required this.updatedAt});

  String get title => road.title;

  factory BusRoute.fromRow(Map<String, Object?> r, List<PartFare> parts) => BusRoute(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    road: BusRoad(
      from: _text(r['from_place']),
      to: _text(r['to_place']),
      stops: [for (final s in _list(r['stops'])) '$s'],
      takes: _int(r['takes']),
      fare: _num(r['fare']),
      parts: parts,
    ),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    ..._roadRow(road),
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

PartFare partFareOf(Map<String, Object?> r) => (from: _text(r['from_place']), to: _text(r['to_place']), fare: _num(r['fare']));

/// A trip that runs by itself on some weekdays.
class BusTiming {
  final String id;
  final String accountId;
  final String routeId;
  final String vehicleId;

  /// Minutes after midnight.
  final int leaves;

  /// One bit for each day, Monday first.
  final int weekdays;

  final DateTime createdAt;
  final DateTime updatedAt;

  const BusTiming({
    required this.id,
    required this.accountId,
    required this.routeId,
    required this.vehicleId,
    required this.leaves,
    this.weekdays = 127,
    required this.createdAt,
    required this.updatedAt,
  });

  bool runsOn(DateTime day) => weekdays & (1 << (day.weekday - 1)) != 0;

  factory BusTiming.fromRow(Map<String, Object?> r) => BusTiming(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    routeId: r['route_id'] as String,
    vehicleId: r['vehicle_id'] as String,
    leaves: _int(r['leaves']),
    weekdays: _int(r['weekdays']),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'route_id': routeId,
    'vehicle_id': vehicleId,
    'leaves': leaves,
    'weekdays': weekdays,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

typedef BusCrew = ({String driver, String driverPhone, String conductor, String conductorPhone});

const noCrew = (driver: '', driverPhone: '', conductor: '', conductorPhone: '');

class BusTrip {
  final String id;
  final String accountId;
  final String? timetableId;
  final String? routeId;
  final String? vehicleId;

  /// The calendar day it leaves, which is the day it belongs to.
  final DateTime day;

  /// Minutes after midnight.
  final int leaves;

  final BusRoad road;
  final BusLook bus;
  final BusCrew crew;
  final DateTime? leftAt;
  final DateTime? closedAt;
  final DateTime? cancelledAt;
  final String? cashInId;
  final String? cashOutId;

  /// What was collected and spent when it was closed.
  final double? closedIn;
  final double? closedOut;

  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BusTrip({
    required this.id,
    required this.accountId,
    this.timetableId,
    this.routeId,
    this.vehicleId,
    required this.day,
    required this.leaves,
    required this.road,
    required this.bus,
    this.crew = noCrew,
    this.leftAt,
    this.closedAt,
    this.cancelledAt,
    this.cashInId,
    this.cashOutId,
    this.closedIn,
    this.closedOut,
    this.createdBy = '',
    required this.createdAt,
    required this.updatedAt,
  });

  DateTime get leavesAt => DateTime(day.year, day.month, day.day, 0, leaves);

  DateTime get arrivesAt => DateTime(day.year, day.month, day.day, 0, leaves + road.takes);

  /// It can be changed until this day is over: a night bus still has its costs to write the next morning.
  DateTime get lastDay => dayOf(arrivesAt);

  bool isFinal(DateTime now) => dayOf(now).isAfter(lastDay);

  bool get left => leftAt != null;
  bool get closed => closedAt != null;
  bool get cancelled => cancelledAt != null;

  factory BusTrip.fromRow(Map<String, Object?> r) => BusTrip(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    timetableId: r['timetable_id'] as String?,
    routeId: r['route_id'] as String?,
    vehicleId: r['vehicle_id'] as String?,
    day: parseDay(r['day'] as String?)!,
    leaves: _int(r['leaves']),
    road: BusRoad(
      from: _text(r['from_place']),
      to: _text(r['to_place']),
      stops: [for (final s in _list(r['stops'])) '$s'],
      takes: _int(r['takes']),
      fare: _num(r['fare']),
      parts: [
        for (final p in _list(r['fares']))
          if (p case [final Object from, final Object to, final num fare]) (from: '$from', to: '$to', fare: fare.toDouble()),
      ],
    ),
    bus: BusLook(
      name: _text(r['vehicle_name']),
      plate: _text(r['plate']),
      className: _text(r['class_name']),
      onBoard: _text(r['on_board']),
      seats: SeatPlan.decode(r['seats'] as String?),
    ),
    crew: (
      driver: _text(r['driver']),
      driverPhone: _text(r['driver_phone']),
      conductor: _text(r['conductor']),
      conductorPhone: _text(r['conductor_phone']),
    ),
    leftAt: _at(r['left_at']),
    closedAt: _at(r['closed_at']),
    cancelledAt: _at(r['cancelled_at']),
    cashInId: r['cash_in_id'] as String?,
    cashOutId: r['cash_out_id'] as String?,
    closedIn: (r['closed_in'] as num?)?.toDouble(),
    closedOut: (r['closed_out'] as num?)?.toDouble(),
    createdBy: _text(r['created_by']),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'timetable_id': timetableId,
    'day': dayCode(day),
    'created_by': createdBy,
    'left_at': _iso(leftAt),
    'closed_at': _iso(closedAt),
    'cancelled_at': _iso(cancelledAt),
    'cash_in_id': cashInId,
    'cash_out_id': cashOutId,
    'closed_in': closedIn,
    'closed_out': closedOut,
    ...planRow(),
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };

  /// What can be changed about a trip while it is open.
  Map<String, Object?> planRow() => {
    'route_id': routeId,
    'vehicle_id': vehicleId,
    'leaves': leaves,
    ..._roadRow(road),
    'fares': jsonEncode([for (final p in road.parts) [p.from, p.to, p.fare]]),
    'vehicle_name': bus.name.trim(),
    'plate': bus.plate.trim(),
    'class_name': bus.className.trim(),
    'on_board': bus.onBoard.trim(),
    'seats': bus.seats.encode(),
    'driver': crew.driver.trim(),
    'driver_phone': crew.driverPhone.trim(),
    'conductor': crew.conductor.trim(),
    'conductor_phone': crew.conductorPhone.trim(),
  };
}

class BusTicket {
  final String id;
  final String accountId;
  final String tripId;
  final String personId;

  /// As given for this ticket, so a past day reads as it was when the person's details change later.
  final String name;
  final String phone;
  final String email;
  final String card;

  final double discount;
  final String note;
  final int holdMinutes;
  final DateTime? reservedAt;
  final DateTime? confirmedAt;
  final DateTime? cancelledAt;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BusTicket({
    required this.id,
    required this.accountId,
    required this.tripId,
    required this.personId,
    this.name = '',
    this.phone = '',
    this.email = '',
    this.card = '',
    this.discount = 0,
    this.note = '',
    this.holdMinutes = 30,
    this.reservedAt,
    this.confirmedAt,
    this.cancelledAt,
    this.createdBy = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory BusTicket.fromRow(Map<String, Object?> r) => BusTicket(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    tripId: r['trip_id'] as String,
    personId: r['person_id'] as String,
    name: _text(r['name']),
    phone: _text(r['phone']),
    email: _text(r['email']),
    card: _text(r['card']),
    discount: _num(r['discount']),
    note: _text(r['note']),
    holdMinutes: _int(r['hold_minutes']),
    reservedAt: _at(r['reserved_at']),
    confirmedAt: _at(r['confirmed_at']),
    cancelledAt: _at(r['cancelled_at']),
    createdBy: _text(r['created_by']),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'trip_id': tripId,
    'person_id': personId,
    'name': name.trim(),
    'phone': phone.trim(),
    'email': email.trim().toLowerCase(),
    'card': card.trim(),
    'discount': discount,
    'note': note.trim(),
    'hold_minutes': holdMinutes,
    'reserved_at': _iso(reservedAt),
    'confirmed_at': _iso(confirmedAt),
    'cancelled_at': _iso(cancelledAt),
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

enum SeatSex {
  man,
  woman;

  static SeatSex? parse(Object? v) => values.where((s) => s.name == v).firstOrNull;
}

extension SeatSexText on SeatSex {
  String get label => this == SeatSex.man ? busWords.sexMan : busWords.sexWoman;
}

class TicketSeat {
  final String id;
  final String accountId;
  final String ticketId;

  /// The seat's name in the trip's own copy of the seats.
  final String seat;

  final String from;
  final String to;
  final double fare;

  /// Empty when the seat goes under the ticket's name.
  final String name;
  final String card;
  final SeatSex? sex;
  final DateTime? boardedAt;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TicketSeat({
    required this.id,
    required this.accountId,
    required this.ticketId,
    required this.seat,
    required this.from,
    required this.to,
    required this.fare,
    this.name = '',
    this.card = '',
    this.sex,
    this.boardedAt,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get boarded => boardedAt != null;

  factory TicketSeat.fromRow(Map<String, Object?> r) => TicketSeat(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    ticketId: r['ticket_id'] as String,
    seat: r['seat'] as String,
    from: _text(r['from_place']),
    to: _text(r['to_place']),
    fare: _num(r['fare']),
    name: _text(r['name']),
    card: _text(r['card']),
    sex: SeatSex.parse(r['sex']),
    boardedAt: _at(r['boarded_at']),
    sortOrder: _int(r['sort_order']),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'ticket_id': ticketId,
    'seat': seat,
    'from_place': from.trim(),
    'to_place': to.trim(),
    'fare': fare,
    'name': name.trim(),
    'card': card.trim(),
    'sex': sex?.name ?? '',
    'boarded_at': _iso(boardedAt),
    'sort_order': sortOrder,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

class BusPayment {
  final String id;
  final String accountId;
  final String ticketId;

  /// Money given back to the passenger, not taken from them.
  final bool refund;

  final double amount;
  final DateTime occurredAt;
  final PayMethod method;
  final String note;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BusPayment({
    required this.id,
    required this.accountId,
    required this.ticketId,
    this.refund = false,
    required this.amount,
    required this.occurredAt,
    this.method = PayMethod.cash,
    this.note = '',
    this.createdBy = '',
    required this.createdAt,
    required this.updatedAt,
  });

  DateTime get day => dayOf(occurredAt);

  factory BusPayment.fromRow(Map<String, Object?> r) => BusPayment(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    ticketId: r['ticket_id'] as String,
    refund: r['kind'] == 'refund',
    amount: _num(r['amount']),
    occurredAt: fromIso(r['occurred_at'] as String),
    method: PayMethod.parse(r['method'] as String?),
    note: _text(r['note']),
    createdBy: _text(r['created_by']),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'ticket_id': ticketId,
    'kind': refund ? 'refund' : 'payment',
    'amount': amount,
    'occurred_at': toIso(occurredAt),
    'method': method.name,
    'note': note.trim(),
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

enum BusCostKind {
  diesel,
  toll,
  crew,
  food,
  commission,
  repairs,
  other;

  static BusCostKind parse(Object? v) => values.where((k) => k.name == v).firstOrNull ?? other;
}

extension BusCostKindText on BusCostKind {
  String get label => switch (this) {
    BusCostKind.diesel => busWords.costDiesel,
    BusCostKind.toll => busWords.costToll,
    BusCostKind.crew => busWords.crew,
    BusCostKind.food => busWords.costFood,
    BusCostKind.commission => busWords.costCommission,
    BusCostKind.repairs => busWords.costRepairs,
    BusCostKind.other => busWords.costOther,
  };
}

class BusCost {
  final String id;
  final String accountId;
  final String tripId;
  final BusCostKind kind;
  final String note;
  final double amount;
  final DateTime occurredAt;

  /// Paid from the trip's cash, so it comes off the cash that should be in hand.
  final bool fromCash;

  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BusCost({
    required this.id,
    required this.accountId,
    required this.tripId,
    this.kind = BusCostKind.other,
    this.note = '',
    required this.amount,
    required this.occurredAt,
    this.fromCash = true,
    this.createdBy = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory BusCost.fromRow(Map<String, Object?> r) => BusCost(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    tripId: r['trip_id'] as String,
    kind: BusCostKind.parse(r['what']),
    note: _text(r['note']),
    amount: _num(r['amount']),
    occurredAt: fromIso(r['occurred_at'] as String),
    fromCash: _int(r['from_cash']) != 0,
    createdBy: _text(r['created_by']),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'trip_id': tripId,
    'what': kind.name,
    'note': note.trim(),
    'amount': amount,
    'occurred_at': toIso(occurredAt),
    'from_cash': fromCash ? 1 : 0,
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}
