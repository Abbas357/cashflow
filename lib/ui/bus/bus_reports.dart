import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/bus_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/bus_controller.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../reports/type_report.dart';
import '../widgets/common.dart';
import 'bus_widgets.dart';
import 'ticket_pane.dart';

Widget busReport(String name) => _Provide(switch (name) {
  'bus-destinations' => const _Destinations(),
  'bus-by-month' => const _ByMonth(),
  'bus-routes' => const _RoutesAndBuses(),
  'bus-coming' => const _Coming(),
  'bus-dues' => const _Dues(),
  _ => const _Day(),
});

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => BusController(context.read<LedgerController>())..load(),
      child: child,
    );
  }
}

/// Reads the trips a report is about, and reads them again when something was written or synced.
class _Read extends StatefulWidget {
  final Object of;
  final Future<BusBook> Function(BusController c) read;
  final Widget Function(BuildContext context, BusBook? book) builder;

  _Read({required this.of, required this.read, required this.builder}) : super(key: ValueKey(of));

  @override
  State<_Read> createState() => _ReadState();
}

class _ReadState extends State<_Read> {
  late final _c = context.read<BusController>();
  BusBook? _book;

  @override
  void initState() {
    super.initState();
    _c.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    _c.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final b = await widget.read(_c);
    if (mounted) setState(() => _book = b);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _book);
}

/// First and last day; a period ends where the next one starts.
(DateTime, DateTime) _daysOf(Period p) {
  final (from, end) = p.bounds!;
  return (from, dayAfter(end, -1));
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

String _money(double v) => v.abs() < 0.005 ? '' : Fmt.money(v);

String _count(int n) => n == 0 ? '' : '$n';

ReportTone _owed(double v) => v >= 0.005 ? ReportTone.warn : ReportTone.plain;

ReportTone _left(double v) => v < 0 ? ReportTone.bad : ReportTone.good;

/// How full each line is, in the colours of the seats.
class _Bars extends StatelessWidget {
  final List<(String, TripSums)> rows;

  /// The names are long: on a phone each stands over its bar.
  final bool names;

  const _Bars(this.rows, {this.names = false});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final seats = rows.fold((0, 0, 0), (s, r) => (s.$1 + r.$2.available, s.$2 + r.$2.reserved, s.$3 + r.$2.booked));
    final over = names && context.isPhone;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(alignment: Alignment.centerLeft, child: SeatLegend(free: seats.$1, held: seats.$2, booked: seats.$3)),
            const SizedBox(height: 10),
            for (final (name, s) in rows)
              if (s.seats > 0) ...[
                if (over)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.bodySmall),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      if (!over) ...[
                        SizedBox(
                          width: names ? 210 : 104,
                          child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.bodySmall),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(child: FullBar.of(s, height: 12)),
                      SizedBox(
                        width: 44,
                        child: Text(s.fullText, textAlign: TextAlign.end, style: t.bodySmall?.copyWith(color: c.muted, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

/// A day's trips; a trip opens to its seats.
class _Day extends StatefulWidget {
  const _Day();

  @override
  State<_Day> createState() => _DayState();
}

class _DayState extends State<_Day> {
  late DateTime _day = context.read<BusController>().today;

  @override
  Widget build(BuildContext context) {
    final c = context.read<BusController>();
    final title = texts.reportDay;
    return _Read(
      of: _day,
      read: (c) => c.repo.book(c.accountId, _day, _day),
      builder: (context, book) {
        final day = book?.day(_day);
        final s = day?.sums;
        return ReportView(
          title: title,
          period: BusDayBar(
            day: _day,
            today: c.today,
            isFinal: day?.isFinal ?? false,
            onDay: (d) => setState(() => _day = d),
            onCalendar: () async {
              final d = await showBusCalendar(context, c);
              if (d != null && mounted) setState(() => _day = d);
            },
          ),
          above: day == null || day.trips.isEmpty ? null : _Bars([for (final t in day.trips) ('${clock(t.trip.leaves)} ${t.title}', TripSums.of([t]))], names: true),
          doc: day == null || s == null
              ? null
              : ReportDoc(
                  title: title,
                  account: _account(context),
                  period: Fmt.day(_day),
                  totals: [
                    ReportTotal(busWords.seatsBooked, busWords.seatsOf(s.booked, s.seats)),
                    ReportTotal(busWords.collected, Fmt.money(s.collected), ReportTone.good),
                    ReportTotal(busWords.costs, Fmt.money(s.costs), s.costs >= 0.005 ? ReportTone.bad : ReportTone.plain),
                    ReportTotal(busWords.left, Fmt.money(s.left), _left(s.left)),
                  ],
                  tables: [
                    ReportTable(
                      title: busWords.trips,
                      columns: [
                        ReportColumn(busWords.trip),
                        ReportColumn(busWords.seats, number: true),
                        ReportColumn(busWords.booked, number: true),
                        ReportColumn(busWords.fares, number: true),
                        ReportColumn(busWords.collected, number: true),
                        ReportColumn(busWords.givenBack, number: true),
                        ReportColumn(busWords.costs, number: true),
                        ReportColumn(busWords.left, number: true),
                      ],
                      rows: [
                        for (final t in day.trips)
                          [
                            ReportCell(t.trip.cancelled ? busWords.reportCancelled('${clock(t.trip.leaves)}  ${t.title}') : '${clock(t.trip.leaves)}  ${t.title}'),
                            ReportCell('${t.total}'),
                            ReportCell('${t.booked}'),
                            ReportCell(_money(t.fares)),
                            ReportCell(_money(t.collected), ReportTone.good),
                            ReportCell(_money(t.givenBack)),
                            ReportCell(_money(t.cost), ReportTone.bad),
                            ReportCell(_money(t.leftOver), _left(t.leftOver)),
                          ],
                      ],
                      onTap: (i) {
                        final id = day.trips[i].id;
                        openAdaptive<void>(
                          context,
                          ChangeNotifierProvider.value(value: c, child: _TripSeats(tripId: id, account: context.read<LedgerController>().current?.name ?? '')),
                          width: 900,
                          height: 860,
                        );
                      },
                      total: [
                        ReportCell(texts.total),
                        ReportCell('${s.seats}'),
                        ReportCell('${s.booked}'),
                        ReportCell(Fmt.money(s.fares)),
                        ReportCell(Fmt.money(s.collected), ReportTone.good),
                        ReportCell(_money(s.givenBack)),
                        ReportCell(_money(s.costs), ReportTone.bad),
                        ReportCell(Fmt.money(s.left), _left(s.left)),
                      ],
                      empty: busWords.reportNoTripsOn(Fmt.dayShort(_day)),
                    ),
                    if (day.later.isNotEmpty)
                      ReportTable(
                        title: busWords.reportLater,
                        columns: [
                          ReportColumn(busWords.passenger),
                          ReportColumn(busWords.trip),
                          ReportColumn(busWords.received, number: true),
                          ReportColumn(busWords.givenBack, number: true),
                        ],
                        rows: [
                          for (final l in day.later)
                            [
                              ReportCell(l.ticket.name),
                              ReportCell('${l.ticket.trip.road.title}, ${Fmt.dayShort(l.ticket.trip.day)}'),
                              ReportCell(l.payment.refund ? '' : Fmt.money(l.payment.amount), ReportTone.good),
                              ReportCell(l.payment.refund ? Fmt.money(l.payment.amount) : '', ReportTone.bad),
                            ],
                        ],
                        empty: '',
                      ),
                  ],
                ),
        );
      },
    );
  }
}

/// A trip's seats one by one.
class _TripSeats extends StatelessWidget {
  final String tripId;
  final String account;

  const _TripSeats({required this.tripId, required this.account});

  @override
  Widget build(BuildContext context) => _Read(
    of: tripId,
    read: (c) async {
      final t = await c.repo.trip(tripId);
      return BusBook([?t], c.now);
    },
    builder: (context, book) {
      final title = busWords.reportTripSeats;
      final trip = book?.trip(tripId);
      if (trip == null) return ReportView(title: title, doc: null);
      final list = [for (final s in trip.passengers) if (s.ticket.booked) s];
      double sum(double Function(SeatOf s) of) => list.fold(0.0, (a, s) => a + of(s));
      return ReportView(
        title: title,
        doc: ReportDoc(
          title: title,
          account: account,
          period: '${trip.title}, ${Fmt.day(trip.trip.day)}, ${clock(trip.trip.leaves)}, ${trip.trip.bus.title}',
          totals: [
            ReportTotal(busWords.booked, busWords.seatsOf(trip.booked, trip.total)),
            ReportTotal(busWords.fares, Fmt.money(trip.fares)),
            ReportTotal(busWords.collected, Fmt.money(trip.collected), ReportTone.good),
            ReportTotal(busWords.toCollect, Fmt.money(trip.toCollect), _owed(trip.toCollect)),
          ],
          tables: [
            ReportTable(
              title: busWords.reportAfterDiscount,
              columns: [
                ReportColumn(busWords.seat),
                ReportColumn(busWords.passenger),
                ReportColumn(busWords.placeFrom),
                ReportColumn(busWords.placeTo),
                ReportColumn(busWords.fare, number: true),
                ReportColumn(busWords.paid, number: true),
              ],
              rows: [
                for (final s in list)
                  [
                    ReportCell(s.seat.seat),
                    ReportCell(s.name),
                    ReportCell(s.seat.from),
                    ReportCell(s.seat.to),
                    ReportCell(Fmt.money(s.charged)),
                    ReportCell(_money(s.paid), s.paid + 0.004 < s.charged ? ReportTone.warn : ReportTone.good),
                  ],
              ],
              onTap: (i) => openTicketPage(context, list[i].ticket.id),
              total: [
                ReportCell(texts.total),
                ReportCell('${list.length}'),
                ReportCell.blank,
                ReportCell.blank,
                ReportCell(Fmt.money(sum((s) => s.charged))),
                ReportCell(Fmt.money(sum((s) => s.paid)), ReportTone.good),
              ],
              empty: busWords.reportNoSeat,
            ),
          ],
        ),
      );
    },
  );
}

/// For a period, each from and to.
class _Destinations extends StatefulWidget {
  const _Destinations();

  @override
  State<_Destinations> createState() => _DestinationsState();
}

class _DestinationsState extends State<_Destinations> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  @override
  Widget build(BuildContext context) {
    final title = texts.reportDestinations;
    final (from, to) = _daysOf(_period);
    return _Read(
      of: (from, to),
      read: (c) => c.repo.book(c.accountId, from, to),
      builder: (context, book) {
        final rows = book == null ? const <Destination>[] : BusBook.destinations(book.between(from, to));
        final fares = rows.fold(0.0, (s, r) => s + r.fares);
        final seats = rows.fold(0, (s, r) => s + r.seats);
        return ReportView(
          title: title,
          period: ReportPeriodBar(period: _period, kinds: _kinds, onChanged: (p) => setState(() => _period = p)),
          doc: book == null
              ? null
              : ReportDoc(
                  title: title,
                  account: _account(context),
                  period: _period.label,
                  totals: [
                    ReportTotal(busWords.reportPlaces, '${rows.length}'),
                    ReportTotal(busWords.seatsBooked, '$seats'),
                    ReportTotal(busWords.fares, Fmt.money(fares)),
                    ReportTotal(busWords.reportMostFares, rows.isEmpty ? texts.none : rows.first.to),
                  ],
                  tables: [
                    ReportTable(
                      title: busWords.reportAfterDiscount,
                      columns: [
                        ReportColumn(busWords.reportFromAndTo),
                        ReportColumn(busWords.seats, number: true),
                        ReportColumn(busWords.fares, number: true),
                        ReportColumn(busWords.usualFare, number: true),
                        ReportColumn(busWords.reportShare, number: true),
                      ],
                      rows: [
                        for (final r in rows)
                          [
                            ReportCell(busWords.fromTo(r.from, r.to)),
                            ReportCell('${r.seats}'),
                            ReportCell(Fmt.money(r.fares)),
                            ReportCell(Fmt.money(r.usual)),
                            ReportCell(fares < 0.005 ? '' : '${(r.fares / fares * 100).round()}%'),
                          ],
                      ],
                      total: [ReportCell(texts.total), ReportCell('$seats'), ReportCell(Fmt.money(fares)), ReportCell.blank, ReportCell.blank],
                      empty: busWords.reportNoSeatsIn(_period.label),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

const _kinds = [PeriodKind.daily, PeriodKind.weekly, PeriodKind.monthly, PeriodKind.yearly];

/// Each day of a month.
class _ByMonth extends StatefulWidget {
  const _ByMonth();

  @override
  State<_ByMonth> createState() => _ByMonthState();
}

class _ByMonthState extends State<_ByMonth> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  @override
  Widget build(BuildContext context) {
    final title = texts.reportByMonth;
    final (from, to) = _daysOf(_period);
    return _Read(
      of: (from, to),
      read: (c) => c.repo.book(c.accountId, from, to),
      builder: (context, book) {
        final days = book?.days(from, to) ?? const <BusDay>[];
        final s = TripSums.of([for (final d in days) ...d.trips], later: [for (final d in days) ...d.later]);
        return ReportView(
          title: title,
          period: ReportPeriodBar(period: _period, kinds: const [PeriodKind.monthly], onChanged: (p) => setState(() => _period = p)),
          above: days.isEmpty ? null : _Bars([for (final d in days) (Fmt.dayShort(d.day), d.sums)]),
          doc: book == null
              ? null
              : ReportDoc(
                  title: title,
                  account: _account(context),
                  period: _period.label,
                  totals: [
                    ReportTotal(busWords.trips, '${s.trips}'),
                    ReportTotal(busWords.seatsBooked, busWords.seatsOf(s.booked, s.seats)),
                    ReportTotal(busWords.collected, Fmt.money(s.collected), ReportTone.good),
                    ReportTotal(busWords.left, Fmt.money(s.left), _left(s.left)),
                  ],
                  tables: [
                    ReportTable(
                      columns: [
                        ReportColumn(texts.reportDay),
                        ReportColumn(busWords.trips, number: true),
                        ReportColumn(busWords.seatsBooked, number: true),
                        ReportColumn(busWords.collected, number: true),
                        ReportColumn(busWords.costs, number: true),
                        ReportColumn(busWords.left, number: true),
                      ],
                      rows: [for (final d in days) _line(Fmt.dayShort(d.day), d.sums)],
                      total: _line(texts.total, s),
                      empty: busWords.reportNoTripsIn(_period.label),
                    ),
                  ],
                ),
        );
      },
    );
  }

  static List<ReportCell> _line(String name, TripSums s) => [
    ReportCell(name),
    ReportCell(_count(s.trips)),
    ReportCell(_count(s.booked)),
    ReportCell(_money(s.collected), ReportTone.good),
    ReportCell(_money(s.costs), ReportTone.bad),
    ReportCell(_money(s.left), _left(s.left)),
  ];
}

/// For a period, each route and each bus.
class _RoutesAndBuses extends StatefulWidget {
  const _RoutesAndBuses();

  @override
  State<_RoutesAndBuses> createState() => _RoutesAndBusesState();
}

class _RoutesAndBusesState extends State<_RoutesAndBuses> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  @override
  Widget build(BuildContext context) {
    final title = texts.reportRoutesAndBuses;
    final (from, to) = _daysOf(_period);
    return _Read(
      of: (from, to),
      read: (c) => c.repo.book(c.accountId, from, to),
      builder: (context, book) {
        final trips = book?.between(from, to) ?? const <TripState>[];
        final routes = BusBook.grouped(trips, (t) => t.title);
        final buses = BusBook.grouped(trips, (t) => t.trip.bus.title);
        final s = TripSums.of(trips);
        ReportTable table(List<TripGroup> rows, {required String title, required String head}) => ReportTable(
          title: title,
          columns: [
            ReportColumn(head),
            ReportColumn(busWords.trips, number: true),
            ReportColumn(busWords.reportFull, number: true),
            ReportColumn(busWords.collected, number: true),
            ReportColumn(busWords.costs, number: true),
            ReportColumn(busWords.left, number: true),
          ],
          rows: [for (final r in rows) _line(r.name, r.sums)],
          total: _line(texts.total, s),
          empty: busWords.reportNoTripsIn(_period.label),
        );
        return ReportView(
          title: title,
          period: ReportPeriodBar(period: _period, kinds: _kinds, onChanged: (p) => setState(() => _period = p)),
          above: trips.isEmpty ? null : _Bars([for (final r in routes) (r.name, r.sums)], names: true),
          doc: book == null
              ? null
              : ReportDoc(
                  title: title,
                  account: _account(context),
                  period: _period.label,
                  totals: [
                    ReportTotal(busWords.trips, '${s.trips}'),
                    ReportTotal(busWords.seatsBooked, s.fullText),
                    ReportTotal(busWords.collected, Fmt.money(s.collected), ReportTone.good),
                    ReportTotal(busWords.left, Fmt.money(s.left), _left(s.left)),
                  ],
                  tables: [
                    table(routes, title: busWords.reportByRoute, head: busWords.route),
                    table(buses, title: busWords.reportByBus, head: busWords.bus),
                  ],
                ),
        );
      },
    );
  }

  static List<ReportCell> _line(String name, TripSums s) => [
    ReportCell(name),
    ReportCell(_count(s.trips)),
    ReportCell(s.fullText),
    ReportCell(_money(s.collected), ReportTone.good),
    ReportCell(_money(s.costs), ReportTone.bad),
    ReportCell(_money(s.left), _left(s.left)),
  ];
}

/// Each day after today that has a trip.
class _Coming extends StatelessWidget {
  const _Coming();

  @override
  Widget build(BuildContext context) {
    final title = texts.reportComingDays;
    final from = dayAfter(context.watch<BusController>().today, 1), to = dayAfter(from, 400);
    return _Read(
      of: from,
      read: (c) => c.repo.book(c.accountId, from, to),
      builder: (context, book) {
        final days = [for (final d in book?.days(from, to) ?? const <BusDay>[]) if (d.trips.isNotEmpty) d];
        final s = TripSums.of([for (final d in days) ...d.trips]);
        List<ReportCell> line(String name, TripSums s) => [
          ReportCell(name),
          ReportCell(_count(s.trips)),
          ReportCell(busWords.seatsOf(s.booked, s.seats)),
          ReportCell(_count(s.reserved)),
          ReportCell(s.fullText),
          ReportCell(_money(s.collected), ReportTone.good),
          ReportCell(_money(s.toCollect), _owed(s.toCollect)),
        ];
        return ReportView(
          title: title,
          above: days.isEmpty ? null : _Bars([for (final d in days) (Fmt.dayShort(d.day), d.sums)]),
          doc: book == null
              ? null
              : ReportDoc(
                  title: title,
                  account: _account(context),
                  period: busWords.reportFrom(Fmt.dayShort(from)),
                  totals: [
                    ReportTotal(busWords.reportDays, '${days.length}'),
                    ReportTotal(busWords.seatsBooked, busWords.seatsOf(s.booked, s.seats)),
                    ReportTotal(busWords.reportAhead, Fmt.money(s.collected), ReportTone.good),
                    ReportTotal(busWords.stillToCollect, Fmt.money(s.toCollect), _owed(s.toCollect)),
                  ],
                  tables: [
                    ReportTable(
                      columns: [
                        ReportColumn(texts.reportDay),
                        ReportColumn(busWords.trips, number: true),
                        ReportColumn(busWords.booked, number: true),
                        ReportColumn(busWords.reserved, number: true),
                        ReportColumn(busWords.reportFull, number: true),
                        ReportColumn(busWords.reportAhead, number: true),
                        ReportColumn(busWords.toCollect, number: true),
                      ],
                      rows: [for (final d in days) line(Fmt.dayShort(d.day), d.sums)],
                      total: line(texts.total, s),
                      empty: busWords.reportNonePlanned,
                    ),
                  ],
                ),
        );
      },
    );
  }
}

/// Passengers who have not paid in full, by trip.
class _Dues extends StatelessWidget {
  const _Dues();

  @override
  Widget build(BuildContext context) => _Read(
    of: 'dues',
    read: (c) => c.repo.owing(c.accountId),
    builder: (context, book) {
      final title = texts.reportDues;
      final trips = [
        for (final t in book?.trips ?? const <TripState>[])
          if ([for (final k in t.tickets) if (k.owing) k] case final list when list.isNotEmpty) (t, list),
      ];
      final tickets = [for (final (_, list) in trips) ...list];
      final owed = tickets.fold(0.0, (s, k) => s + k.owed);
      final past = tickets.where((k) => book!.trip(k.trip.id)!.isFinal).fold(0.0, (s, k) => s + k.owed);
      return ReportView(
        title: title,
        doc: book == null
            ? null
            : ReportDoc(
                title: title,
                account: _account(context),
                period: busWords.reportUntil(Fmt.dayShort(book.today)),
                totals: [
                  ReportTotal(busWords.stillToPay, Fmt.money(owed), _owed(owed)),
                  ReportTotal(busWords.reportTickets, '${tickets.length}'),
                  ReportTotal(busWords.reportOver, Fmt.money(past), past >= 0.005 ? ReportTone.bad : ReportTone.plain),
                ],
                tables: [
                  if (trips.isEmpty) ReportTable(columns: [ReportColumn(busWords.passenger)], rows: [], empty: busWords.allPaid),
                  for (final (t, list) in trips)
                    ReportTable(
                      title: '${t.title}, ${Fmt.dayShort(t.trip.day)}, ${clock(t.trip.leaves)}',
                      columns: [
                        ReportColumn(busWords.passenger),
                        ReportColumn(busWords.mobile),
                        ReportColumn(busWords.seats),
                        ReportColumn(texts.total, number: true),
                        ReportColumn(busWords.paid, number: true),
                        ReportColumn(busWords.reportToPay, number: true),
                      ],
                      rows: [
                        for (final k in list)
                          [
                            ReportCell(k.name),
                            ReportCell(k.ticket.phone),
                            ReportCell(k.seatNames),
                            ReportCell(Fmt.money(k.charged)),
                            ReportCell(_money(k.paid), ReportTone.good),
                            ReportCell(Fmt.money(k.owed), ReportTone.warn),
                          ],
                      ],
                      onTap: (i) => openTicketPage(context, list[i].id),
                      empty: '',
                    ),
                ],
              ),
      );
    },
  );
}
