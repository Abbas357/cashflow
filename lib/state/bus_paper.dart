import 'dart:math' as math;
import 'dart:typed_data';

import '../core/utils/formatters.dart';
import '../core/utils/id_card.dart';
import '../data/models/models.dart';
import '../l10n/bus_texts.dart';
import '../l10n/shared_texts.dart';
import 'bus.dart';
import 'how_to_pay.dart';

typedef PaperSeat = ({String seat, String from, String to, double fare, String name});

/// [owed] is the balance when something is still to be paid.
typedef PaperSum = ({String label, double value, bool bold, bool owed});

enum BusPaperKind { ticket, reservation, cancelled }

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

  /// The language it is written in. It goes along, since a PDF is drawn apart from the app.
  final BusTexts texts;
  final SharedTexts say;

  BusTicketPaper({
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
    BusTexts? texts,
    SharedTexts? say,
  }) : texts = texts ?? busWords,
       say = say ?? sharedTexts.now;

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

  String get kindText => texts.paperKind(kind.name);
  String get title => texts.paperTitle(kind.name, number);

  /// The bus with its plate, then its class and what is on board.
  List<String> get busLines => [bus.title, bus.extras].where((s) => s.isNotEmpty).toList();

  List<String> get companyLines => [address, companyPhone].where((s) => s.isNotEmpty).toList();

  List<(String, String)> get passengerLines => [
    (texts.passenger, passenger),
    if (phone.isNotEmpty) (texts.mobile, phone),
    if (card.isNotEmpty) (texts.identityCard, texts.cardEnds(card)),
    if (note.isNotEmpty) (texts.note, note),
  ];

  List<PaperSum> get sumLines {
    PaperSum line(String label, double value, {bool bold = false, bool owed = false}) => (label: label, value: value, bold: bold, owed: owed);
    return [
      if (discount >= 0.005) ...[line(seats.length == 1 ? texts.fare : texts.fares, fares), line(texts.discount, -discount)],
      line(say.total, total, bold: true),
      line(texts.paid, paid),
      if (kind != BusPaperKind.cancelled) line(texts.balance, balance, bold: true, owed: balance >= 0.005),
    ];
  }

  String get heldText => heldUntil == null ? '' : texts.paperHeld(Fmt.stamp(heldUntil!));

  String get text {
    final b = StringBuffer()
      ..writeln(company)
      ..writeln(title);
    if (heldText.isNotEmpty) b.writeln(heldText);
    b
      ..writeln()
      ..writeln(texts.fromTo(from, to))
      ..writeln('${Fmt.day(leavesAt)}, ${Fmt.time(leavesAt)}')
      ..writeln(say.labelled(texts.bus, busLines.join(say.comma)));
    for (final s in seats) {
      final fare = Fmt.money(s.fare);
      b.writeln(s.name.isEmpty ? texts.paperSeat(s.seat, s.from, s.to, fare) : texts.paperSeatNamed(s.seat, s.from, s.to, fare, s.name));
    }
    b.writeln();
    for (final (label, value) in passengerLines) {
      b.writeln(say.labelled(label, value));
    }
    for (final l in sumLines) {
      b.writeln(say.labelled(l.label, Fmt.money(l.value)));
    }
    for (final l in [footer, ...companyLines]) {
      if (l.isNotEmpty) b.writeln(l);
    }
    return b.toString().trimRight();
  }
}

/// What a passenger with a balance or a reservation is reminded of.
String busReminder(TicketState t, {required String company, required BusSettings settings, PayDetails? pay}) {
  final at = t.trip.leavesAt;
  final from = t.seats.firstOrNull?.seat.from ?? t.trip.road.from;
  final to = t.seats.firstOrNull?.seat.to ?? t.trip.road.to;
  final due = t.booked ? t.owed : t.charged;
  // Apart from where the bus leaves: a return trip starts somewhere else.
  final office = [settings.address, settings.phone].where((s) => s.isNotEmpty).join(texts.comma);
  final hello = t.booked ? busWords.remindBooked : busWords.remindReserved;
  final text = [
    hello(t.seats.length, t.name.split(' ').first, company, t.seatNames, from, to, Fmt.day(at)),
    busWords.remindLeaves(t.trip.road.from, Fmt.time(at)),
    if (due >= 0.005)
      t.booked || !t.now.isBefore(t.heldUntil)
          ? busWords.remindPay(Fmt.money(due))
          : busWords.remindPayBefore(t.seats.length, Fmt.money(due), Fmt.stamp(t.heldUntil)),
    if (office.isNotEmpty) texts.labelled(company, office),
  ].join('\n');
  return withHowToPay(text, due >= 0.005 ? pay : null);
}

typedef ListedSeat = ({String seat, String name, String card, String phone, String from, String to, bool boarded});

/// For the driver and a check on the road: the one paper with identity card numbers in full (decision 22).
class PassengerListPaper {
  static const perPage = 24;


  final String company;
  final List<String> companyLines;
  final BusLook bus;
  final BusCrew crew;
  final String from;
  final String to;
  final DateTime leavesAt;
  final int seatCount;
  final List<ListedSeat> seats;

  /// As on a ticket.
  final BusTexts texts;
  final SharedTexts say;

  PassengerListPaper({
    required this.company,
    this.companyLines = const [],
    required this.bus,
    this.crew = noCrew,
    required this.from,
    required this.to,
    required this.leavesAt,
    required this.seatCount,
    required this.seats,
    BusTexts? texts,
    SharedTexts? say,
  }) : texts = texts ?? busWords,
       say = say ?? sharedTexts.now;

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

  String get title => texts.passengerList;
  String get heading => texts.paperList(from, to);
  String get pageHeading => texts.paperListPage(from, to, when);
  String get fileName => texts.paperListFile(from, to, Fmt.dayShort(leavesAt));

  List<String> get columns => [texts.seat, texts.paperName, texts.identityCard, texts.mobile, texts.placeFrom, texts.placeTo];

  String get when => '${Fmt.day(leavesAt)}, ${Fmt.time(leavesAt)}';

  String get countText => texts.paperCount(seats.length, seatCount);

  List<(String, String)> get facts => [
    (texts.route, texts.fromTo(from, to)),
    (texts.paperLeaves, when),
    (texts.bus, [bus.title, bus.className].where((s) => s.isNotEmpty).join(say.comma)),
    if (crew.driver.isNotEmpty) (texts.driver, [crew.driver, crew.driverPhone].where((s) => s.isNotEmpty).join(say.comma)),
    if (crew.conductor.isNotEmpty) (texts.conductor, [crew.conductor, crew.conductorPhone].where((s) => s.isNotEmpty).join(say.comma)),
  ];

  List<List<ListedSeat>> get pages => [
    for (var i = 0; i == 0 || i < seats.length; i += perPage) seats.skip(i).take(perPage).toList(),
  ];

  /// Every word on it, to know whether the letters of a PDF can write them. Never sent as a message.
  String get words => [
    company,
    ...companyLines,
    for (final (label, value) in facts) say.labelled(label, value),
    for (final s in seats) '${s.seat} ${s.name} ${s.card} ${s.phone} ${s.from} ${s.to}',
  ].join('\n');
}
