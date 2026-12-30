import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../state/instalment_controller.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../reports/type_report.dart';
import 'plan_pane.dart';

Widget instalmentReport(String name) => _Provide(switch (name) {
  'instalments-late' => const _Late(),
  'instalments-coming' => const _Coming(),
  'instalments-plans' => const _Plans(),
  _ => const _Collection(),
});

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => InstalmentController(context.read<LedgerController>())..load(),
      child: child,
    );
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

String _money(double v) => v.abs() < 0.005 ? '' : Fmt.money(v);

ReportTone _bad(double v) => v >= 0.005 ? ReportTone.bad : ReportTone.plain;

/// The two sides are two tables, never one total.
List<SideTotals> _sides(InstalmentBook book) => [book.collect, if (book.pay.plans.isNotEmpty) book.pay];

String _title(InstalmentBook book, SideTotals s) => book.pay.plans.isEmpty ? '' : s.side.label;

/// Month by month for a year.
class _Collection extends StatefulWidget {
  const _Collection();

  @override
  State<_Collection> createState() => _CollectionState();
}

class _CollectionState extends State<_Collection> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.yearly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InstalmentController>();
    const title = 'Collection';
    if (c.loading) return const ReportView(title: title, doc: null);
    final book = c.book;
    List<DateTime> months(SideTotals s) => [for (final m in s.pastMonths.reversed) if (_period.contains(m)) m];
    double sum(SideTotals s, double Function(DateTime) of) => months(s).fold(0.0, (v, m) => v + of(m));
    return ReportView(
      title: title,
      period: ReportPeriodBar(period: _period, kinds: const [PeriodKind.yearly], onChanged: (p) => setState(() => _period = p)),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal('Due', Fmt.money(sum(book.collect, book.collect.dueInMonth))),
          ReportTotal('Received', Fmt.money(sum(book.collect, book.collect.movedInMonth)), ReportTone.good),
          ReportTotal('Still late', Fmt.money(sum(book.collect, book.collect.lateInMonth)), _bad(sum(book.collect, book.collect.lateInMonth))),
        ],
        tables: [
          for (final s in _sides(book))
            ReportTable(
              title: _title(book, s),
              columns: [
                const ReportColumn('Month'),
                const ReportColumn('Due', number: true),
                const ReportColumn('Still late', number: true),
                if (sum(s, s.backInMonth) >= 0.005) const ReportColumn('Given back', number: true),
                ReportColumn(s.side.done, number: true),
              ],
              rows: [
                for (final m in months(s))
                  [
                    ReportCell(Fmt.month(m)),
                    ReportCell(_money(s.dueInMonth(m))),
                    ReportCell(_money(s.lateInMonth(m)), ReportTone.bad),
                    if (sum(s, s.backInMonth) >= 0.005) ReportCell(_money(s.backInMonth(m))),
                    ReportCell(_money(s.movedInMonth(m)), s.side.collecting ? ReportTone.good : ReportTone.plain),
                  ],
              ],
              total: months(s).isEmpty
                  ? null
                  : [
                      const ReportCell('Total'),
                      ReportCell(Fmt.money(sum(s, s.dueInMonth))),
                      ReportCell(Fmt.money(sum(s, s.lateInMonth)), _bad(sum(s, s.lateInMonth))),
                      if (sum(s, s.backInMonth) >= 0.005) ReportCell(Fmt.money(sum(s, s.backInMonth))),
                      ReportCell(Fmt.money(sum(s, s.movedInMonth)), s.side.collecting ? ReportTone.good : ReportTone.plain),
                    ],
              empty: 'Nothing in ${_period.label}.',
            ),
        ],
      ),
    );
  }
}

class _Late extends StatelessWidget {
  const _Late();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InstalmentController>();
    const title = 'Late';
    if (c.loading) return const ReportView(title: title, doc: null);
    final book = c.book;
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: 'As of ${Fmt.dayShort(book.today)}',
        totals: [
          ReportTotal('Late', Fmt.money(book.collect.late), _bad(book.collect.late)),
          ReportTotal('Instalments', '${book.collect.lateCount}'),
          ReportTotal('Plans', '${book.collect.latePlans.length}'),
        ],
        tables: [
          for (final s in _sides(book))
            ReportTable(
              title: _title(book, s),
              columns: [
                ReportColumn(s.side.collecting ? 'Who' : 'To whom'),
                const ReportColumn('Phone'),
                const ReportColumn('Guarantor'),
                const ReportColumn('Since'),
                const ReportColumn('Instalments', number: true),
                const ReportColumn('Late', number: true),
              ],
              rows: [
                for (final p in s.latePlans)
                  [
                    ReportCell(p.plan.item.trim().isEmpty ? p.name : '${p.name}, ${p.plan.item.trim()}'),
                    ReportCell(p.other.phone),
                    ReportCell([for (final g in p.guarantors) g.phone.isEmpty ? g.name : '${g.name} ${g.phone}'].join(', ')),
                    ReportCell(Fmt.dayShort(p.lateSince!)),
                    ReportCell(p.lateCount == 0 ? '' : '${p.lateCount}'),
                    ReportCell(Fmt.money(p.lateAmount), ReportTone.bad),
                  ],
              ],
              total: s.latePlans.isEmpty
                  ? null
                  : [
                      const ReportCell('Total'),
                      ReportCell.blank,
                      ReportCell.blank,
                      ReportCell.blank,
                      ReportCell('${s.lateCount}'),
                      ReportCell(Fmt.money(s.late), ReportTone.bad),
                    ],
              empty: s.side.collecting ? 'Nobody is late.' : 'You are not late with anything.',
              onTap: (r) => openPlanPage(context, s.latePlans[r].id),
            ),
        ],
      ),
    );
  }
}

/// Each month ahead, from what is left of this one.
class _Coming extends StatelessWidget {
  const _Coming();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InstalmentController>();
    const title = 'Coming months';
    if (c.loading) return const ReportView(title: title, doc: null);
    final book = c.book;
    List<DateTime> months(SideTotals s) => [
      if (s.lastMonth case final last?)
        for (var m = monthOf(book.today); !m.isAfter(last); m = monthAfter(m, 1))
          if (s.comingInMonth(m) >= 0.005) m,
    ];
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: 'From ${Fmt.dayShort(book.today)}',
        totals: [
          ReportTotal('To me', Fmt.money(book.collect.toCome), ReportTone.good),
          if (book.pay.plans.isNotEmpty) ReportTotal('From me', Fmt.money(book.pay.toCome)),
          if (book.collect.late >= 0.005) ReportTotal('Late, not in here', Fmt.money(book.collect.late), ReportTone.bad),
        ],
        tables: [
          for (final s in _sides(book))
            ReportTable(
              title: s.side.collecting ? 'Due to me' : 'Due from me',
              columns: const [ReportColumn('Month'), ReportColumn('Due', number: true)],
              rows: [
                for (final m in months(s)) [ReportCell(Fmt.month(m)), ReportCell(_money(s.comingInMonth(m)), s.side.collecting ? ReportTone.good : ReportTone.plain)],
              ],
              total: months(s).isEmpty ? null : [const ReportCell('Total'), ReportCell(Fmt.money(s.toCome), s.side.collecting ? ReportTone.good : ReportTone.plain)],
              empty: 'Nothing is still to come.',
            ),
        ],
      ),
    );
  }
}

class _Plans extends StatelessWidget {
  const _Plans();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InstalmentController>();
    const title = 'Plans';
    if (c.loading) return const ReportView(title: title, doc: null);
    final book = c.book;
    double sum(SideTotals s, double Function(PlanState) of) => s.plans.fold(0.0, (v, p) => v + of(p));
    final profit = sum(book.collect, (p) => p.profit ?? 0);
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: 'As of ${Fmt.dayShort(book.today)}',
        totals: [
          ReportTotal('Price', Fmt.money(sum(book.collect, (p) => p.total))),
          ReportTotal('Received', Fmt.money(sum(book.collect, (p) => p.moved)), ReportTone.good),
          ReportTotal('Left', Fmt.money(book.collect.left)),
          if (book.collect.plans.any((p) => p.profit != null)) ReportTotal('Known profit', Fmt.money(profit)),
        ],
        tables: [
          for (final s in _sides(book))
            ReportTable(
              title: _title(book, s),
              columns: [
                ReportColumn(s.side.collecting ? 'Who' : 'To whom'),
                const ReportColumn('State'),
                const ReportColumn('Price', number: true),
                ReportColumn(s.side.done, number: true),
                if (s.side.collecting) const ReportColumn('Profit', number: true),
                const ReportColumn('Left', number: true),
              ],
              rows: [
                for (final p in s.plans)
                  [
                    ReportCell(p.plan.item.trim().isEmpty ? p.name : '${p.name}, ${p.plan.item.trim()}'),
                    ReportCell(p.status.label, p.status == PlanStatus.late ? ReportTone.bad : (p.finished ? ReportTone.good : ReportTone.plain)),
                    ReportCell(Fmt.money(p.total)),
                    ReportCell(_money(p.moved), s.side.collecting ? ReportTone.good : ReportTone.plain),
                    if (s.side.collecting) ReportCell(p.profit == null ? '' : Fmt.money(p.profit!)),
                    ReportCell(_money(p.left)),
                  ],
              ],
              total: s.plans.isEmpty
                  ? null
                  : [
                      const ReportCell('Total'),
                      ReportCell.blank,
                      ReportCell(Fmt.money(sum(s, (p) => p.total))),
                      ReportCell(Fmt.money(sum(s, (p) => p.moved)), s.side.collecting ? ReportTone.good : ReportTone.plain),
                      if (s.side.collecting) ReportCell(_money(profit)),
                      ReportCell(Fmt.money(s.left)),
                    ],
              empty: 'No plans yet.',
              onTap: (r) => openPlanPage(context, s.plans[r].id),
            ),
        ],
      ),
    );
  }
}
