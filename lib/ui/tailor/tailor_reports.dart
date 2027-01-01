import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/tailor_texts.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../../state/tailor_controller.dart';
import '../reports/type_report.dart';
import 'customers.dart';

Widget tailorReport(String name) => _Provide(switch (name) {
  'tailor-work' => const _Work(),
  'tailor-garments' => const _Garments(),
  'tailor-dues' => const _Dues(),
  _ => const _Orders(),
});

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => TailorController(context.read<LedgerController>())..load(),
      child: child,
    );
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

String _money(double v) => v.abs() < 0.005 ? '' : Fmt.money(v);

String _count(int n) => n == 0 ? '' : '$n';

ReportTone _owedTone(double v) => v >= 0.005 ? ReportTone.bad : ReportTone.plain;

/// Month by month for a year.
class _Orders extends StatefulWidget {
  const _Orders();

  @override
  State<_Orders> createState() => _OrdersState();
}

class _OrdersState extends State<_Orders> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.yearly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final title = texts.reportOrders;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final now = monthOf(book.today), first = book.firstMonth;
    final months = [
      for (final m in _period.months)
        if (first != null && !m.isBefore(first) && !m.isAfter(now)) book.monthOrders(m),
    ];
    int count(int Function(MonthOrders) f) => months.fold(0, (s, m) => s + f(m));
    double sum(double Function(MonthOrders) f) => months.fold(0.0, (s, m) => s + f(m));
    final orders = count((m) => m.orders), pieces = count((m) => m.pieces), delivered = count((m) => m.delivered);
    final value = sum((m) => m.value), received = sum((m) => m.received);
    return ReportView(
      title: title,
      period: ReportPeriodBar(period: _period, kinds: const [PeriodKind.yearly], onChanged: (p) => setState(() => _period = p)),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal(tailorWords.reportTaken, '$orders'),
          ReportTotal(tailorWords.reportPiecesTaken, '$pieces'),
          ReportTotal(tailorWords.reportValue, Fmt.money(value)),
          ReportTotal(tailorWords.received, Fmt.money(received), ReportTone.good),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(texts.month),
              ReportColumn(texts.reportOrders, number: true),
              ReportColumn(tailorWords.pieces, number: true),
              ReportColumn(tailorWords.delivered, number: true),
              ReportColumn(tailorWords.reportValue, number: true),
              ReportColumn(tailorWords.received, number: true),
            ],
            rows: [
              for (final m in months.reversed)
                [
                  ReportCell(Fmt.month(m.month)),
                  ReportCell(_count(m.orders)),
                  ReportCell(_count(m.pieces)),
                  ReportCell(_count(m.delivered)),
                  ReportCell(_money(m.value)),
                  ReportCell(_money(m.received), ReportTone.good),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell('$orders'),
              ReportCell('$pieces'),
              ReportCell('$delivered'),
              ReportCell(Fmt.money(value)),
              ReportCell(Fmt.money(received), ReportTone.good),
            ],
            empty: tailorWords.reportNoOrders(_period.label),
          ),
        ],
      ),
    );
  }
}

/// Pieces still to be given, by the day they were promised for.
class _Work extends StatelessWidget {
  const _Work();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final title = texts.reportWork;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    const stages = [TailorStage.taken, TailorStage.cutting, TailorStage.stitching, TailorStage.ready];
    int all(WorkDay d) => d.pieces.values.fold(0, (s, n) => s + n);
    int of(Iterable<WorkDay> days, TailorStage s) => days.fold(0, (n, d) => n + (d.pieces[s] ?? 0));
    final late = [for (final d in book.work) if (d.day.isBefore(book.today)) d];
    final coming = [for (final d in book.work) if (!d.day.isBefore(book.today)) d];
    ReportTable table(String name, List<WorkDay> days, {required bool bad, required String empty}) => ReportTable(
      title: name,
      columns: [
        ReportColumn(tailorWords.deliveryDay),
        for (final s in stages) ReportColumn(s.label, number: true),
        ReportColumn(tailorWords.pieces, number: true),
      ],
      rows: [
        for (final d in days)
          [
            ReportCell(d.day == book.today ? texts.today : Fmt.day(d.day), bad ? ReportTone.bad : ReportTone.plain),
            for (final s in stages) ReportCell(_count(d.pieces[s] ?? 0), s == TailorStage.ready ? ReportTone.good : ReportTone.plain),
            ReportCell('${all(d)}', bad ? ReportTone.bad : ReportTone.plain),
          ],
      ],
      total: days.isEmpty
          ? null
          : [
              ReportCell(texts.total),
              for (final s in stages) ReportCell(_count(of(days, s)), s == TailorStage.ready ? ReportTone.good : ReportTone.plain),
              ReportCell('${days.fold(0, (n, d) => n + all(d))}'),
            ],
      empty: empty,
    );
    final left = book.work.fold(0, (n, d) => n + all(d)), ready = of(book.work, TailorStage.ready), behind = late.fold(0, (n, d) => n + all(d));
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(book.today)),
        totals: [
          ReportTotal(tailorWords.reportToGive, '$left'),
          ReportTotal(tailorWords.reportToMake, '${left - ready}'),
          ReportTotal(tailorWords.ready, '$ready', ReportTone.good),
          ReportTotal(texts.late, '$behind', behind > 0 ? ReportTone.bad : ReportTone.plain),
        ],
        tables: [
          if (late.isNotEmpty) table(texts.late, late, bad: true, empty: ''),
          table(tailorWords.reportToCome, coming, bad: false, empty: tailorWords.reportNonePromised),
        ],
      ),
    );
  }
}

class _Garments extends StatefulWidget {
  const _Garments();

  @override
  State<_Garments> createState() => _GarmentsState();
}

class _GarmentsState extends State<_Garments> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final title = texts.reportGarments;
    if (c.loading) return ReportView(title: title, doc: null);
    final (from, to) = _period.bounds ?? (DateTime(1970), DateTime(9999));
    final sales = c.book.garmentSales(from, to);
    final pieces = sales.fold(0, (s, g) => s + g.pieces);
    final value = sales.fold(0.0, (s, g) => s + g.value);
    return ReportView(
      title: title,
      period: ReportPeriodBar(
        period: _period,
        kinds: const [PeriodKind.monthly, PeriodKind.yearly, PeriodKind.all, PeriodKind.custom],
        onChanged: (p) => setState(() => _period = p),
      ),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal(tailorWords.pieces, '$pieces'),
          ReportTotal(tailorWords.reportValueBefore, Fmt.money(value)),
          if (sales.isNotEmpty) ReportTotal(tailorWords.reportMostMade, sales.first.name),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(tailorWords.garment),
              ReportColumn(texts.reportOrders, number: true),
              ReportColumn(tailorWords.pieces, number: true),
              ReportColumn(tailorWords.reportValue, number: true),
            ],
            rows: [
              for (final g in sales) [ReportCell(g.name), ReportCell('${g.orders}'), ReportCell('${g.pieces}'), ReportCell(Fmt.money(g.value))],
            ],
            total: sales.isEmpty ? null : [ReportCell(texts.total), ReportCell.blank, ReportCell('$pieces'), ReportCell(Fmt.money(value))],
            empty: tailorWords.reportNoneTaken,
          ),
        ],
      ),
    );
  }
}

class _Dues extends StatelessWidget {
  const _Dues();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final title = texts.reportDues;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final dues = book.dues;
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(book.today)),
        totals: [
          ReportTotal(tailorWords.reportStillToCollect, Fmt.money(book.toCollect), _owedTone(book.toCollect)),
          ReportTotal(tailorWords.reportOnDelivered, Fmt.money(book.owedOnDelivered), _owedTone(book.owedOnDelivered)),
          ReportTotal(tailorWords.reportOwing, '${dues.length}'),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(tailorWords.customer),
              ReportColumn(texts.phone),
              ReportColumn(tailorWords.reportSince),
              ReportColumn(texts.reportOrders, number: true),
              ReportColumn(tailorWords.reportOwed, number: true),
            ],
            rows: [
              for (final d in dues)
                [
                  ReportCell(d.number.isEmpty ? d.name : '${d.name}, ${d.number}'),
                  ReportCell(d.person.phone),
                  ReportCell(Fmt.dayShort(d.owingSince!)),
                  ReportCell('${d.orders.where((o) => o.owing).length}'),
                  ReportCell(Fmt.money(d.owed), ReportTone.bad),
                ],
            ],
            total: dues.isEmpty
                ? null
                : [ReportCell(texts.total), ReportCell.blank, ReportCell.blank, ReportCell.blank, ReportCell(Fmt.money(dues.fold(0.0, (s, d) => s + d.owed)), ReportTone.bad)],
            empty: tailorWords.owedNobody,
            onTap: (r) => openCustomerPage(context, dues[r].id),
          ),
        ],
      ),
    );
  }
}
