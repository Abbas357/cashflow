import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../state/ledger_controller.dart';
import '../../state/todo_controller.dart';
import '../reports/type_report.dart';
import 'todo_pane.dart';

Widget todoReport(String name) => _Provide(name == 'todo-real' ? const _Real() : const _Coming());

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => TodoController(context.read<LedgerController>())..load(),
      child: child,
    );
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

String _money(double v) => v.abs() < 0.005 ? '' : Fmt.money(v);

ReportTone _sign(double v) => v.abs() < 0.005
    ? ReportTone.plain
    : v < 0
    ? ReportTone.bad
    : ReportTone.good;

/// Month by month, what is late first.
class _Coming extends StatelessWidget {
  const _Coming();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TodoController>();
    const title = 'Coming up';
    if (c.loading) return const ReportView(title: title, doc: null);
    final book = c.book;
    final months = book.comingUp();
    final (:after, :noDay) = book.beyond();
    double difference(TodoSums s) => s.collect - s.buy - s.pay;
    final rows = <(String, TodoSums, ReportTone)>[
      for (final m in months) (m.from == null ? 'Late' : Fmt.month(m.from!), (buy: m.buy, collect: m.collect, pay: m.pay), m.from == null ? ReportTone.bad : ReportTone.plain),
      if (after.buy + after.collect + after.pay > 0) ('After that', after, ReportTone.muted),
      if (noDay.buy + noDay.collect + noDay.pay > 0) ('Some day', noDay, ReportTone.muted),
    ];
    double sum(double Function(TodoSums) f) => rows.fold(0.0, (s, r) => s + f(r.$2));
    final TodoSums all = (buy: sum((s) => s.buy), collect: sum((s) => s.collect), pay: sum((s) => s.pay));
    List<ReportCell> cells(String name, TodoSums s, [ReportTone tone = ReportTone.plain]) => [
      ReportCell(name, tone),
      ReportCell(_money(s.buy)),
      ReportCell(_money(s.collect), ReportTone.good),
      ReportCell(_money(s.pay)),
      ReportCell(_money(difference(s)), _sign(difference(s))),
    ];
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: 'As of ${Fmt.dayShort(book.today)}. What repeats is counted on each of its days, for a year.',
        totals: [
          ReportTotal('To buy', Fmt.money(all.buy)),
          ReportTotal('To collect', Fmt.money(all.collect), ReportTone.good),
          ReportTotal('To pay', Fmt.money(all.pay)),
          ReportTotal('Difference', Fmt.money(difference(all)), _sign(difference(all))),
        ],
        tables: [
          ReportTable(
            columns: const [
              ReportColumn('Month'),
              ReportColumn('To buy', number: true),
              ReportColumn('To collect', number: true),
              ReportColumn('To pay', number: true),
              ReportColumn('Difference', number: true),
            ],
            rows: [for (final (name, s, tone) in rows) cells(name, s, tone)],
            total: rows.isEmpty ? null : cells('Total', all),
            empty: 'Nothing with an amount is coming up.',
          ),
        ],
      ),
    );
  }
}

/// What was finished in a period, against what was planned.
class _Real extends StatefulWidget {
  const _Real();

  @override
  State<_Real> createState() => _RealState();
}

class _RealState extends State<_Real> {
  Period _period = Period(kind: PeriodKind.monthly, anchor: DateTime.now());

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TodoController>();
    const title = 'Planned and real';
    if (c.loading) return const ReportView(title: title, doc: null);
    final all = c.book.finishedIn(_period.bounds);
    // One with no amount has nothing to compare: it is only counted.
    final states = [for (final s in all) if (s.planned != null) s];
    double sum(Iterable<TodoState> of, double Function(TodoState) f) => (of.fold(0, (s, x) => s + (f(x) * 100).round())) / 100;
    double planned(TodoState s) => s.planned!;
    double real(TodoState s) => s.paid;

    /// Spending more is bad and collecting more is good.
    ReportCell gap(double over, TodoKind kind) => over.abs() < 0.005
        ? const ReportCell('As planned', ReportTone.muted)
        : ReportCell('${Fmt.money(over.abs())} ${over > 0 ? 'over' : 'under'}', switch (kind) {
            TodoKind.other => ReportTone.plain,
            TodoKind.collect => over > 0 ? ReportTone.good : ReportTone.bad,
            _ => over > 0 ? ReportTone.bad : ReportTone.good,
          });

    final kinds = [for (final k in TodoKind.values) if (states.any((s) => s.kind == k)) k];
    final spent = [for (final s in states) if (s.kind == TodoKind.buy || s.kind == TodoKind.pay) s];
    final got = [for (final s in states) if (s.kind == TodoKind.collect) s];
    final over = sum(spent, real) - sum(spent, planned);
    return ReportView(
      title: title,
      period: ReportPeriodBar(
        period: _period,
        kinds: const [PeriodKind.monthly, PeriodKind.yearly, PeriodKind.all],
        onChanged: (p) => setState(() => _period = p),
      ),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal('Finished', '${all.length}'),
          ReportTotal('Bought and paid', Fmt.money(sum(spent, real))),
          ReportTotal(over < 0 ? 'Under the plan' : 'Over the plan', Fmt.money(over.abs()), over.abs() < 0.005 ? ReportTone.plain : (over > 0 ? ReportTone.bad : ReportTone.good)),
          ReportTotal('Collected', Fmt.money(sum(got, real)), ReportTone.good),
        ],
        tables: [
          ReportTable(
            title: 'By kind',
            columns: const [
              ReportColumn('Kind'),
              ReportColumn('Finished', number: true),
              ReportColumn('Planned', number: true),
              ReportColumn('Real', number: true),
              ReportColumn('Over or under', number: true),
            ],
            rows: [
              for (final k in kinds)
                if ([for (final s in states) if (s.kind == k) s] case final of)
                  [
                    ReportCell(k.label),
                    ReportCell('${of.length}'),
                    ReportCell(Fmt.money(sum(of, planned))),
                    ReportCell(Fmt.money(sum(of, real))),
                    gap(sum(of, real) - sum(of, planned), k),
                  ],
            ],
            empty: 'Nothing with an amount was finished in ${_period.label}.',
          ),
          if (states.isNotEmpty)
            ReportTable(
              title: 'One by one',
              columns: const [
                ReportColumn('Finished'),
                ReportColumn('Day'),
                ReportColumn('Kind'),
                ReportColumn('Planned', number: true),
                ReportColumn('Real', number: true),
                ReportColumn('Over or under', number: true),
              ],
              rows: [
                for (final s in states)
                  [
                    ReportCell(s.item.title),
                    ReportCell(Fmt.dayShort(s.item.finishedOn!)),
                    ReportCell(s.kind.label),
                    ReportCell(Fmt.money(s.planned!)),
                    ReportCell(Fmt.money(s.paid)),
                    gap(s.over!, s.kind),
                  ],
              ],
              onTap: (i) => openTodoPage(context, states[i].id),
            ),
        ],
      ),
    );
  }
}
