import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../state/bills_and_todo.dart';
import '../../state/bills_controller.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../../state/todo_controller.dart';
import '../reports/type_report.dart';
import '../todo/todo_pane.dart';
import 'bills_widgets.dart';

Widget billsReport(String name) => _Provide(switch (name) {
  'bills-cost-per-year' => const _CostPerYear(),
  'bills-coming' => const _Coming(),
  'bills-real' => const _Real(),
  _ => const _ThisMonth(),
});

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    final ledger = context.read<LedgerController>();
    return MultiProvider(
      key: ValueKey(id),
      providers: [
        ChangeNotifierProvider(create: (_) => BillsController(ledger)..load()),
        ChangeNotifierProvider(create: (_) => TodoController(ledger)..load()),
      ],
      child: child,
    );
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

/// Null while either is being read.
BillsAndTodo? _book(BuildContext context) {
  final bills = context.watch<BillsController>(), todo = context.watch<TodoController>();
  return bills.loading || todo.loading ? null : BillsAndTodo(bills.book, todo.book);
}

class _ThisMonth extends StatelessWidget {
  const _ThisMonth();

  static String _status(MonthLine l, DateTime today) => switch (l.mark) {
    DayMark.overdue => l.what == 'Bill' ? 'Overdue' : 'Late',
    DayMark.paid => switch (l.what) {
      'Bill' || 'Pay' => 'Paid',
      'Buy' => 'Bought',
      'Collect' => 'Collected',
      _ => 'Done',
    },
    _ => l.day == today ? 'Due today' : 'Due',
  };

  @override
  Widget build(BuildContext context) {
    const title = 'This month';
    final book = _book(context);
    if (book == null) return const ReportView(title: title, doc: null);
    final lines = book.monthLines;
    double sum(bool Function(MonthLine) test) =>
        lines.where((l) => l.counts && test(l)).fold(0, (s, l) => s + (l.amount * 100).round()) / 100;
    bool open(MonthLine l) => l.mark != DayMark.paid;
    bool owed(MonthLine l) => l.what == 'Bill' || l.what == TodoKind.pay.label;
    final overdue = sum((l) => l.mark == DayMark.overdue && owed(l));
    final buy = sum((l) => open(l) && l.what == TodoKind.buy.label);
    final collect = sum((l) => open(l) && l.comes);
    final collected = sum((l) => !open(l) && l.comes);
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: Fmt.month(book.today),
        totals: [
          ReportTotal('Overdue', Fmt.money(overdue), overdue >= 0.005 ? ReportTone.bad : ReportTone.plain),
          ReportTotal('To pay', Fmt.money(sum((l) => l.mark == DayMark.due && owed(l)))),
          if (buy > 0) ReportTotal('To buy', Fmt.money(buy)),
          if (collect > 0) ReportTotal('To collect', Fmt.money(collect), ReportTone.good),
          ReportTotal('Paid this month', Fmt.money(sum((l) => !open(l) && !l.comes)), ReportTone.good),
          if (collected > 0) ReportTotal('Collected', Fmt.money(collected), ReportTone.good),
        ],
        tables: [
          ReportTable(
            columns: const [
              ReportColumn('What'),
              ReportColumn('Kind'),
              ReportColumn('Day'),
              ReportColumn('Status'),
              ReportColumn('Amount', number: true),
            ],
            rows: [
              for (final l in lines)
                [
                  ReportCell(l.name),
                  ReportCell(l.what),
                  ReportCell(Fmt.dayShort(l.day)),
                  ReportCell(_status(l, book.today), switch (l.mark) {
                    DayMark.overdue => ReportTone.bad,
                    DayMark.paid => ReportTone.good,
                    _ => ReportTone.plain,
                  }),
                  ReportCell(
                    l.amount < 0.005 ? '' : '${l.about ? 'about ' : ''}${Fmt.money(l.amount)}',
                    !l.counts
                        ? ReportTone.muted
                        : open(l)
                        ? ReportTone.plain
                        : ReportTone.good,
                  ),
                ],
            ],
            empty: 'Nothing is due, paid or done this month.',
          ),
        ],
      ),
    );
  }
}

class _CostPerYear extends StatelessWidget {
  const _CostPerYear();

  @override
  Widget build(BuildContext context) {
    const title = 'Cost per year';
    final book = _book(context)?.bills;
    if (book == null) return const ReportView(title: title, doc: null);
    final bills = [for (final b in book.bills) if (b.perYear > 0) b]..sort((a, b) => b.perYear.compareTo(a.perYear));
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: 'Bills that repeat, as they stand today',
        totals: [
          ReportTotal('Per month', Fmt.money(book.perMonth)),
          ReportTotal('Per year', Fmt.money(book.perYear)),
          ReportTotal('Bills', '${bills.length}'),
        ],
        tables: [
          ReportTable(
            columns: const [
              ReportColumn('Bill'),
              ReportColumn('Repeats'),
              ReportColumn('Amount', number: true),
              ReportColumn('Per month', number: true),
              ReportColumn('Per year', number: true),
            ],
            rows: [
              for (final b in bills)
                [
                  ReportCell(b.bill.name),
                  ReportCell(everyShort(b.bill)),
                  ReportCell(billAmountText(b)),
                  ReportCell(Fmt.money(b.perMonth)),
                  ReportCell(Fmt.money(b.perYear)),
                ],
            ],
            total: [
              const ReportCell('Total'),
              ReportCell.blank,
              ReportCell.blank,
              ReportCell(Fmt.money(book.perMonth)),
              ReportCell(Fmt.money(book.perYear)),
            ],
            empty: 'No bills that repeat yet. Paused and ended bills cost nothing.',
          ),
        ],
      ),
    );
  }
}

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
    const title = 'Coming up';
    final book = _book(context);
    if (book == null) return const ReportView(title: title, doc: null);
    final (:after, :noDay) = book.beyond();
    double difference(ComingSums s) => s.collect - s.bills - s.buy - s.pay;
    bool any(ComingSums s) => s.bills + s.buy + s.collect + s.pay > 0;
    final rows = <(String, ComingSums, ReportTone)>[
      for (final m in book.comingUp())
        (
          m.from == null ? 'Late' : Fmt.month(m.from!),
          (bills: m.bills, buy: m.buy, collect: m.collect, pay: m.pay),
          m.from == null ? ReportTone.bad : ReportTone.plain,
        ),
      if (any(after)) ('After that', after, ReportTone.muted),
      if (any(noDay)) ('Some day', noDay, ReportTone.muted),
    ];
    double sum(double Function(ComingSums) f) => rows.fold(0, (s, r) => s + (f(r.$2) * 100).round()) / 100;
    final ComingSums all = (bills: sum((s) => s.bills), buy: sum((s) => s.buy), collect: sum((s) => s.collect), pay: sum((s) => s.pay));
    List<ReportCell> cells(String name, ComingSums s, [ReportTone tone = ReportTone.plain]) => [
      ReportCell(name, tone),
      ReportCell(_money(s.bills)),
      ReportCell(_money(s.buy)),
      ReportCell(_money(s.pay)),
      ReportCell(_money(s.collect), ReportTone.good),
      ReportCell(_money(difference(s)), _sign(difference(s))),
    ];
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: 'As of ${Fmt.dayShort(book.today)}. What repeats is counted on each of its days, for a year.',
        totals: [
          ReportTotal('Bills', Fmt.money(all.bills)),
          ReportTotal('To buy and pay', Fmt.money(sum((s) => s.buy + s.pay))),
          ReportTotal('To collect', Fmt.money(all.collect), ReportTone.good),
          ReportTotal('Difference', Fmt.money(difference(all)), _sign(difference(all))),
        ],
        tables: [
          ReportTable(
            columns: const [
              ReportColumn('Month'),
              ReportColumn('Bills', number: true),
              ReportColumn('To buy', number: true),
              ReportColumn('To pay', number: true),
              ReportColumn('To collect', number: true),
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
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  @override
  Widget build(BuildContext context) {
    const title = 'Planned and real';
    final book = _book(context)?.todo;
    if (book == null) return const ReportView(title: title, doc: null);
    final all = book.finishedIn(_period.bounds);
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
