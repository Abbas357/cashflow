import 'dart:math' as math;
import 'dart:typed_data';

import '../core/utils/formatters.dart';
import '../core/utils/id_card.dart';
import '../data/models/models.dart';
import 'bus.dart';

typedef PaperSeat = ({String seat, String from, String to, double fare, String name});

enum BusPaperKind {
  ticket('Ticket'),
  reservation('Reservation, not confirmed'),
  cancelled('Cancelled ticket');

  final String label;
  const BusPaperKind(this.label);
}

/// All that a ticket shows, on the screen, as a picture, in a PDF and on a roll.
class BusTicketPaper {
  final BusPaperKind kind;
  final String number;
  final String company;
  final String address;
  final String companyPhone;
  final String footer;
  final BusLook bus;
  final Uint8List? photo;
  final String from;
  final String to;
  final DateTime leavesAt;

  /// Null when the length of the way was not typed.
  final DateTime? arrivesAt;

  final DateTime? heldUntil;
  final List<PaperSeat> seats;
  final String passenger;
  final String phone;
  final String card;
  final String note;
  final double fares;
  final double discount;
  final double total;
  final double paid;
  final double balance;

  const BusTicketPaper({
    required this.kind,
    required this.number,
    required this.company,
    this.address = '',
    this.companyPhone = '',
    this.footer = '',
    required this.bus,
    this.photo,
    required this.from,
    required this.to,
    required this.leavesAt,
    this.arrivesAt,
    this.heldUntil,
    required this.seats,
    required this.passenger,
    this.phone = '',
    this.card = '',
    this.note = '',
    required this.fares,
    this.discount = 0,
    required this.total,
    required this.paid,
    required this.balance,
  });

  factory BusTicketPaper.of(TicketState t, {required BusSettings settings, required String company, Uint8List? photo}) {
    final trip = t.trip;
    return BusTicketPaper(
      kind: t.cancelled || trip.cancelled ? BusPaperKind.cancelled : (t.booked ? BusPaperKind.ticket : BusPaperKind.reservation),
      number: t.number,
      company: company,
      address: settings.address,
      companyPhone: settings.phone,
      footer: settings.footer,
      bus: trip.bus,
      photo: photo,
      from: trip.road.from,
      to: trip.road.to,
      leavesAt: trip.leavesAt,
      arrivesAt: trip.road.takes > 0 ? trip.arrivesAt : null,
      heldUntil: t.booked || t.cancelled || trip.cancelled ? null : t.heldUntil,
      seats: [
        for (final s in t.seats)
          (seat: s.seat.seat, from: s.seat.from, to: s.seat.to, fare: s.seat.fare, name: s.name == t.name ? '' : s.name),
      ],
      passenger: t.name,
      phone: t.ticket.phone,
      card: idCardEnd(t.ticket.card),
      note: t.ticket.note,
      fares: t.fares,
      discount: t.discount,
      total: t.charged,
      paid: t.paid,
      balance: math.max(0, t.charged - t.paid),
    );
  }

  String get title => '${kind == BusPaperKind.ticket ? 'Ticket' : kind.label} $number';

  /// The bus with its plate, then its class and what is on board.
  List<String> get busLines => [bus.title, bus.extras].where((s) => s.isNotEmpty).toList();

  List<String> get companyLines => [address, companyPhone].where((s) => s.isNotEmpty).toList();

  List<(String, String)> get passengerLines => [
    ('Passenger', passenger),
    if (phone.isNotEmpty) ('Mobile', phone),
    if (card.isNotEmpty) ('Identity card', 'ends in $card'),
    if (note.isNotEmpty) ('Note', note),
  ];

  List<(String, double)> get sumLines => [
    if (discount >= 0.005) ...[(seats.length == 1 ? 'Fare' : 'Fares', fares), ('Discount', -discount)],
    ('Total', total),
    ('Paid', paid),
    if (kind != BusPaperKind.cancelled) ('Balance', balance),
  ];

  String get heldText => heldUntil == null ? '' : 'Held until ${Fmt.stamp(heldUntil!)}. Pay before then to confirm it.';

  String get text {
    final b = StringBuffer()
      ..writeln(company)
      ..writeln(title);
    if (heldText.isNotEmpty) b.writeln(heldText);
    b
      ..writeln()
      ..writeln('$from to $to')
      ..writeln('${Fmt.day(leavesAt)}, ${Fmt.time(leavesAt)}')
      ..writeln('Bus: ${busLines.join(', ')}');
    for (final s in seats) {
      b.writeln('Seat ${s.seat}: ${s.from} to ${s.to}, ${Fmt.money(s.fare)}${s.name.isEmpty ? '' : ' (${s.name})'}');
    }
    b.writeln();
    for (final (label, value) in passengerLines) {
      b.writeln('$label: $value');
    }
    for (final (label, value) in sumLines) {
      b.writeln('$label: ${Fmt.money(value)}');
    }
    for (final l in [footer, ...companyLines]) {
      if (l.isNotEmpty) b.writeln(l);
    }
    return b.toString().trimRight();
  }
}

/// What a passenger with a balance or a reservation is reminded of.
String busReminder(TicketState t, {required String company, required BusSettings settings}) {
  final at = t.trip.leavesAt;
  final from = t.seats.firstOrNull?.seat.from ?? t.trip.road.from;
  final to = t.seats.firstOrNull?.seat.to ?? t.trip.road.to;
  final due = t.booked ? t.owed : t.charged;
  // Apart from where the bus leaves: a return trip starts somewhere else.
  final office = [settings.address, settings.phone].where((s) => s.isNotEmpty).join(', ');
  final seat = t.seats.length == 1 ? 'seat ${t.seatNames} is' : 'seats ${t.seatNames} are';
  return [
    'Hello ${t.name.split(' ').first}, a reminder from $company: your $seat ${t.booked ? 'booked' : 'reserved'} on the bus from $from to $to, '
        '${Fmt.day(at)}.',
    'It leaves ${t.trip.road.from} at ${Fmt.time(at)}.',
    if (due >= 0.005)
      t.booked || !t.now.isBefore(t.heldUntil)
          ? 'Still to pay: ${Fmt.money(due)}.'
          : 'Still to pay: ${Fmt.money(due)}, before ${Fmt.stamp(t.heldUntil)} to keep ${t.seats.length == 1 ? 'the seat' : 'the seats'}.',
    if (office.isNotEmpty) '$company: $office',
  ].join('\n');
}

typedef ListedSeat = ({String seat, String name, String card, String phone, String from, String to, bool boarded});

/// For the driver and a check on the road: the one paper with identity card numbers in full (decision 22).
class PassengerListPaper {
  static const perPage = 24;
  static const columns = ['Seat', 'Name', 'Identity card', 'Mobile', 'From', 'To'];

  final String company;
  final List<String> companyLines;
  final BusLook bus;
  final BusCrew crew;
  final String from;
  final String to;
  final DateTime leavesAt;
  final int seatCount;
  final List<ListedSeat> seats;

  const PassengerListPaper({
    required this.company,
    this.companyLines = const [],
    required this.bus,
    this.crew = noCrew,
    required this.from,
    required this.to,
    required this.leavesAt,
    required this.seatCount,
    required this.seats,
  });

  factory PassengerListPaper.of(TripState t, {required BusSettings settings, required String company}) => PassengerListPaper(
    company: company,
    companyLines: [settings.address, settings.phone].where((s) => s.isNotEmpty).toList(),
    bus: t.trip.bus,
    crew: t.trip.crew,
    from: t.trip.road.from,
    to: t.trip.road.to,
    leavesAt: t.leavesAt,
    seatCount: t.plan.count,
    seats: [
      for (final s in t.passengers)
        (
          seat: s.seat.seat,
          name: s.name,
          card: s.card,
          phone: s.ticket.ticket.phone,
          from: s.seat.from,
          to: s.seat.to,
          boarded: s.seat.boarded,
        ),
    ],
  );

  String get title => 'Passenger list';

  String get when => '${Fmt.day(leavesAt)}, ${Fmt.time(leavesAt)}';

  String get countText => '${seats.length} of $seatCount seats booked';

  List<(String, String)> get facts => [
    ('Route', '$from to $to'),
    ('Leaves', when),
    ('Bus', [bus.title, bus.className].where((s) => s.isNotEmpty).join(', ')),
    if (crew.driver.isNotEmpty) ('Driver', [crew.driver, crew.driverPhone].where((s) => s.isNotEmpty).join(', ')),
    if (crew.conductor.isNotEmpty) ('Conductor', [crew.conductor, crew.conductorPhone].where((s) => s.isNotEmpty).join(', ')),
  ];

  List<List<ListedSeat>> get pages => [
    for (var i = 0; i == 0 || i < seats.length; i += perPage) seats.skip(i).take(perPage).toList(),
  ];

  /// Every word on it, to know whether the letters of a PDF can write them. Never sent as a message.
  String get words => [
    company,
    ...companyLines,
    for (final (label, value) in facts) '$label: $value',
    for (final s in seats) '${s.seat} ${s.name} ${s.card} ${s.phone} ${s.from} ${s.to}',
  ].join('\n');
}
