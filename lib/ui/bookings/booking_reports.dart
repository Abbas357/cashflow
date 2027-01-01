import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../l10n/bookings_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/booking_controller.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../reports/type_report.dart';
import 'booking_pane.dart';

Widget bookingReport(String name) => _Provide(switch (name) {
  'bookings-use' => const _Use(),
  'bookings-dues' => const _Dues(),
  'bookings-deposits' => const _Deposits(),
  _ => const _ByMonth(),
});

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => BookingController(context.read<LedgerController>())..load(),
      child: child,
    );
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

String _money(double v) => v.abs() < 0.005 ? '' : Fmt.money(v);

ReportTone _owedTone(double v) => v >= 0.005 ? ReportTone.bad : ReportTone.plain;

/// Bookings month by month for a year, by the month each starts in.
class _ByMonth extends StatefulWidget {
  const _ByMonth();

  @override
  State<_ByMonth> createState() => _ByMonthState();
}

class _ByMonthState extends State<_ByMonth> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.yearly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BookingController>();
    final title = texts.reportBookings;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final now = DateTime.now();
    final first = book.firstMonth;
    final latest = book.bookings.isEmpty ? null : DateTime(book.bookings.last.starts.year, book.bookings.last.starts.month);
    final thisMonth = DateTime(now.year, now.month);
    final last = latest != null && latest.isAfter(thisMonth) ? latest : thisMonth;
    final months = [
      for (final m in _period.months)
        if (first != null && !m.isBefore(first) && !m.isAfter(last)) book.month(m),
    ];
    double sum(double Function(MonthBookings) f) => months.fold(0.0, (s, m) => s + f(m));
    final value = sum((m) => m.value), received = sum((m) => m.received), owed = sum((m) => m.toCollect);
    final count = months.fold(0, (s, m) => s + m.count);
    return ReportView(
      title: title,
      period: ReportPeriodBar(period: _period, kinds: const [PeriodKind.yearly], onChanged: (p) => setState(() => _period = p)),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal(bookingsWords.bookings, '$count'),
          ReportTotal(bookingsWords.reportValue, Fmt.money(value)),
          ReportTotal(bookingsWords.received, Fmt.money(received), ReportTone.good),
          ReportTotal(bookingsWords.reportStillToCollect, Fmt.money(owed), _owedTone(owed)),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(texts.month),
              ReportColumn(bookingsWords.bookings, number: true),
              ReportColumn(bookingsWords.reportValue, number: true),
              ReportColumn(bookingsWords.received, number: true),
              ReportColumn(bookingsWords.toCollect, number: true),
            ],
            rows: [
              for (final m in months.reversed)
                [
                  ReportCell(Fmt.month(m.month)),
                  ReportCell(m.count == 0 ? '' : '${m.count}'),
                  ReportCell(_money(m.value)),
                  ReportCell(_money(m.received), ReportTone.good),
                  ReportCell(_money(m.toCollect), _owedTone(m.toCollect)),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell('$count'),
              ReportCell(Fmt.money(value)),
              ReportCell(Fmt.money(received), ReportTone.good),
              ReportCell(Fmt.money(owed), _owedTone(owed)),
            ],
            empty: bookingsWords.reportNoneIn(_period.label),
          ),
        ],
      ),
    );
  }
}

/// How much each thing was booked in a month or a year.
class _Use extends StatefulWidget {
  const _Use();

  @override
  State<_Use> createState() => _UseState();
}

class _UseState extends State<_Use> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BookingController>();
    final title = texts.reportUse;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final (from, to) = _period.bounds!;
    final days = (to.difference(from).inHours / 24).round();
    final use = book.use(from, to);
    final earned = use.fold(0.0, (s, u) => s + u.earned);
    final busiest = [...use]..sort((a, b) => b.days.compareTo(a.days));
    return ReportView(
      title: title,
      period: ReportPeriodBar(
        period: _period,
        kinds: const [PeriodKind.monthly, PeriodKind.yearly],
        onChanged: (p) => setState(() => _period = p),
      ),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal(bookingsWords.reportEarned, Fmt.money(earned), ReportTone.good),
          ReportTotal(bookingsWords.reportThings, '${use.length}'),
          ReportTotal(bookingsWords.reportBooked, busiest.isEmpty || busiest.first.days == 0 ? texts.none : busiest.first.item.name),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(bookingsWords.reportThing),
              ReportColumn(bookingsWords.reportHave, number: true),
              ReportColumn(bookingsWords.bookings, number: true),
              ReportColumn(bookingsWords.reportDaysBooked, number: true),
              ReportColumn(texts.reportUse, number: true),
              ReportColumn(bookingsWords.reportEarned, number: true),
            ],
            rows: [
              for (final u in use)
                [
                  ReportCell(u.item.name),
                  ReportCell('${u.item.quantity}'),
                  ReportCell(u.bookings == 0 ? '' : '${u.bookings}'),
                  ReportCell(u.days == 0 ? '' : bookingsWords.reportDaysOf('${u.days}', '$days')),
                  ReportCell(u.days == 0 ? '' : '${(u.days * 100 / days).round()}%'),
                  ReportCell(_money(u.earned), ReportTone.good),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell.blank,
              ReportCell.blank,
              ReportCell.blank,
              ReportCell.blank,
              ReportCell(Fmt.money(earned), ReportTone.good),
            ],
            empty: bookingsWords.reportNothing,
          ),
        ],
      ),
    );
  }
}

/// Customers who owe for a booking, how much and since when.
class _Dues extends StatelessWidget {
  const _Dues();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BookingController>();
    final title = texts.reportDues;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final dues = book.dues;
    final owed = dues.fold(0.0, (s, d) => s + d.owed);
    final unpaid = [for (final d in dues) ...d.bookings];
    final started = unpaid.where((b) => !b.starts.isAfter(book.now)).fold(0.0, (s, b) => s + b.balance);
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(book.today)),
        totals: [
          ReportTotal(bookingsWords.reportOwed, Fmt.money(owed), _owedTone(owed)),
          ReportTotal(bookingsWords.reportCustomersOwing, '${dues.length}'),
          ReportTotal(bookingsWords.reportStarted, Fmt.money(started), _owedTone(started)),
          ReportTotal(bookingsWords.reportNotStarted, Fmt.money(owed - started)),
        ],
        tables: [
          ReportTable(
            title: texts.reportByCustomer,
            columns: [
              ReportColumn(bookingsWords.customer),
              ReportColumn(bookingsWords.bookings, number: true),
              ReportColumn(bookingsWords.reportSince),
              ReportColumn(bookingsWords.reportOwed, number: true),
            ],
            rows: [
              for (final d in dues)
                [
                  ReportCell(d.person.name),
                  ReportCell('${d.bookings.length}'),
                  ReportCell(Fmt.dayShort(d.since)),
                  ReportCell(Fmt.money(d.owed), ReportTone.bad),
                ],
            ],
            total: dues.isEmpty
                ? null
                : [
                    ReportCell(texts.total),
                    ReportCell('${unpaid.length}'),
                    ReportCell.blank,
                    ReportCell(Fmt.money(owed), ReportTone.bad),
                  ],
            empty: bookingsWords.reportNobodyOwes,
            onTap: (r) => openBookingPage(context, dues[r].bookings.first.id),
          ),
          ReportTable(
            title: bookingsWords.reportEach,
            columns: [
              ReportColumn(bookingsWords.customer),
              ReportColumn(bookingsWords.formWhen),
              ReportColumn(texts.total, number: true),
              ReportColumn(bookingsWords.reportOwed, number: true),
            ],
            rows: [
              for (final b in unpaid)
                [
                  ReportCell(b.name),
                  ReportCell(b.when),
                  ReportCell(Fmt.money(b.total)),
                  ReportCell(Fmt.money(b.balance), ReportTone.bad),
                ],
            ],
            empty: bookingsWords.reportNone,
            onTap: (r) => openBookingPage(context, unpaid[r].id),
          ),
        ],
      ),
    );
  }
}

/// Deposits held now, and those given back or kept in a period.
class _Deposits extends StatefulWidget {
  const _Deposits();

  @override
  State<_Deposits> createState() => _DepositsState();
}

class _DepositsState extends State<_Deposits> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BookingController>();
    final title = texts.reportDeposits;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final (from, to) = _period.bounds!;
    final held = [for (final b in book.bookings) if (b.depositHeld >= 0.005) b];
    final settled = book.depositsSettled(from, to);
    final back = settled.fold(0.0, (s, e) => s + e.$2), kept = settled.fold(0.0, (s, e) => s + e.$3);
    return ReportView(
      title: title,
      period: ReportPeriodBar(
        period: _period,
        kinds: const [PeriodKind.monthly, PeriodKind.yearly],
        onChanged: (p) => setState(() => _period = p),
      ),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal(bookingsWords.depositHeldNow, Fmt.money(book.depositsHeld)),
          ReportTotal(bookingsWords.depositGivenBack, Fmt.money(back)),
          ReportTotal(bookingsWords.reportKept, Fmt.money(kept), ReportTone.good),
          ReportTotal(bookingsWords.reportHeldFor, bookingsWords.bookingsCount(held.length)),
        ],
        tables: [
          ReportTable(
            title: bookingsWords.depositHeldNow,
            columns: [
              ReportColumn(bookingsWords.customer),
              ReportColumn(bookingsWords.formWhen),
              ReportColumn(bookingsWords.reportStatus),
              ReportColumn(bookingsWords.reportHeld, number: true),
            ],
            rows: [
              for (final b in held)
                [
                  ReportCell(b.name),
                  ReportCell(b.when),
                  ReportCell(b.statusLabel, b.late ? ReportTone.bad : ReportTone.plain),
                  ReportCell(Fmt.money(b.depositHeld)),
                ],
            ],
            total: held.isEmpty
                ? null
                : [ReportCell(texts.total), ReportCell.blank, ReportCell.blank, ReportCell(Fmt.money(book.depositsHeld))],
            empty: bookingsWords.reportDepositsNone,
            onTap: (r) => openBookingPage(context, held[r].id),
          ),
          ReportTable(
            title: bookingsWords.reportSettled(_period.label),
            columns: [
              ReportColumn(bookingsWords.customer),
              ReportColumn(texts.date),
              ReportColumn(bookingsWords.depositTaken, number: true),
              ReportColumn(bookingsWords.depositGivenBack, number: true),
              ReportColumn(bookingsWords.reportKept, number: true),
            ],
            rows: [
              for (final (b, given, keep, on) in settled)
                [
                  ReportCell(b.name),
                  ReportCell(Fmt.dayShort(on)),
                  ReportCell(Fmt.money(b.depositTaken)),
                  ReportCell(_money(given)),
                  ReportCell(_money(keep), ReportTone.good),
                ],
            ],
            total: settled.isEmpty
                ? null
                : [
                    ReportCell(texts.total),
                    ReportCell.blank,
                    ReportCell(Fmt.money(settled.fold(0.0, (s, e) => s + e.$1.depositTaken))),
                    ReportCell(Fmt.money(back)),
                    ReportCell(Fmt.money(kept), ReportTone.good),
                  ],
            empty: bookingsWords.reportSettledNone(_period.label),
            onTap: (r) => openBookingPage(context, settled[r].$1.id),
          ),
        ],
      ),
    );
  }
}
