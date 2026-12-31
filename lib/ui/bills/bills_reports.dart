import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/bills_texts.dart';
import '../../l10n/shared_texts.dart';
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
    DayMark.overdue => l.kind == null ? texts.overdue : texts.late,
    DayMark.paid => switch (l.kind) {
      null || TodoKind.pay => texts.paid,
      TodoKind.buy => billsWords.bought,
      TodoKind.collect => texts.collected,
      TodoKind.other => texts.done,
    },
    _ => l.day == today ? texts.dueToday : texts.due,
  };

  @override
  Widget build(BuildContext context) {
    final title = texts.thisMonth;
    final book = _book(context);
    if (book == null) return ReportView(title: title, doc: null);
    final lines = book.monthLines;
    double sum(bool Function(MonthLine) test) =>
        lines.where((l) => l.counts && test(l)).fold(0, (s, l) => s + (l.amount * 100).round()) / 100;
    bool open(MonthLine l) => l.mark != DayMark.paid;
    bool owed(MonthLine l) => l.kind == null || l.kind == TodoKind.pay;
    final overdue = sum((l) => l.mark == DayMark.overdue && owed(l));
    final buy = sum((l) => open(l) && l.kind == TodoKind.buy);
    final collect = sum((l) => open(l) && l.comes);
    final collected = sum((l) => !open(l) && l.comes);
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: Fmt.month(book.today),
        totals: [
          ReportTotal(texts.overdue, Fmt.money(overdue), overdue >= 0.005 ? ReportTone.bad : ReportTone.plain),
          ReportTotal(billsWords.toPay, Fmt.money(sum((l) => l.mark == DayMark.due && owed(l)))),
          if (buy > 0) ReportTotal(billsWords.toBuy, Fmt.money(buy)),
          if (collect > 0) ReportTotal(billsWords.toCollect, Fmt.money(collect), ReportTone.good),
          ReportTotal(billsWords.totalsPaid, Fmt.money(sum((l) => !open(l) && !l.comes)), ReportTone.good),
          if (collected > 0) ReportTotal(texts.collected, Fmt.money(collected), ReportTone.good),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(billsWords.reportWhat),
              ReportColumn(billsWords.reportKind),
              ReportColumn(texts.reportDay),
              ReportColumn(billsWords.reportStatus),
              ReportColumn(texts.amount, number: true),
            ],
            rows: [
              for (final l in lines)
                [
                  ReportCell(l.name),
                  ReportCell(l.kind?.label ?? billsWords.bill),
                  ReportCell(Fmt.dayShort(l.day)),
                  ReportCell(_status(l, book.today), switch (l.mark) {
                    DayMark.overdue => ReportTone.bad,
                    DayMark.paid => ReportTone.good,
                    _ => ReportTone.plain,
                  }),
                  ReportCell(
                    l.amount < 0.005 ? '' : (l.about ? billsWords.about(Fmt.money(l.amount)) : Fmt.money(l.amount)),
                    !l.counts
                        ? ReportTone.muted
                        : open(l)
                        ? ReportTone.plain
                        : ReportTone.good,
                  ),
                ],
            ],
            empty: billsWords.reportMonthNothing,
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
    final title = texts.reportCostPerYear;
    final book = _book(context)?.bills;
    if (book == null) return ReportView(title: title, doc: null);
    final bills = [for (final b in book.bills) if (b.perYear > 0) b]..sort((a, b) => b.perYear.compareTo(a.perYear));
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: billsWords.reportCostText,
        totals: [
          ReportTotal(billsWords.reportPerMonth, Fmt.money(book.perMonth)),
          ReportTotal(billsWords.reportPerYear, Fmt.money(book.perYear)),
          ReportTotal(billsWords.bills, '${bills.length}'),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(billsWords.bill),
              ReportColumn(billsWords.repeats),
              ReportColumn(texts.amount, number: true),
              ReportColumn(billsWords.reportPerMonth, number: true),
              ReportColumn(billsWords.reportPerYear, number: true),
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
              ReportCell(texts.total),
              ReportCell.blank,
              ReportCell.blank,
              ReportCell(Fmt.money(book.perMonth)),
              ReportCell(Fmt.money(book.perYear)),
            ],
            empty: billsWords.reportCostNothing,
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
    final title = texts.reportComingUp;
    final book = _book(context);
    if (book == null) return ReportView(title: title, doc: null);
    final (:after, :noDay) = book.beyond();
    double difference(ComingSums s) => s.collect - s.bills - s.buy - s.pay;
    bool any(ComingSums s) => s.bills + s.buy + s.collect + s.pay > 0;
    final rows = <(String, ComingSums, ReportTone)>[
      for (final m in book.comingUp())
        (
          m.from == null ? texts.late : Fmt.month(m.from!),
          (bills: m.bills, buy: m.buy, collect: m.collect, pay: m.pay),
          m.from == null ? ReportTone.bad : ReportTone.plain,
        ),
      if (any(after)) (billsWords.reportAfter, after, ReportTone.muted),
      if (any(noDay)) (billsWords.someDay, noDay, ReportTone.muted),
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
        period: billsWords.reportComingText(Fmt.dayShort(book.today)),
        totals: [
          ReportTotal(billsWords.bills, Fmt.money(all.bills)),
          ReportTotal(billsWords.toBuyAndPay, Fmt.money(sum((s) => s.buy + s.pay))),
          ReportTotal(billsWords.toCollect, Fmt.money(all.collect), ReportTone.good),
          ReportTotal(billsWords.reportDifference, Fmt.money(difference(all)), _sign(difference(all))),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(texts.month),
              ReportColumn(billsWords.bills, number: true),
              ReportColumn(billsWords.toBuy, number: true),
              ReportColumn(billsWords.toPay, number: true),
              ReportColumn(billsWords.toCollect, number: true),
              ReportColumn(billsWords.reportDifference, number: true),
            ],
            rows: [for (final (name, s, tone) in rows) cells(name, s, tone)],
            total: rows.isEmpty ? null : cells(texts.total, all),
            empty: billsWords.reportComingNothing,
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
    final title = texts.reportPlannedAndReal;
    final book = _book(context)?.todo;
    if (book == null) return ReportView(title: title, doc: null);
    final all = book.finishedIn(_period.bounds);
    // One with no amount has nothing to compare: it is only counted.
    final states = [for (final s in all) if (s.planned != null) s];
    double sum(Iterable<TodoState> of, double Function(TodoState) f) => (of.fold(0, (s, x) => s + (f(x) * 100).round())) / 100;
    double planned(TodoState s) => s.planned!;
    double real(TodoState s) => s.paid;

    /// Spending more is bad and collecting more is good.
    ReportCell gap(double over, TodoKind kind) => over.abs() < 0.005
        ? ReportCell(billsWords.asPlanned, ReportTone.muted)
        : ReportCell(over > 0 ? billsWords.over(Fmt.money(over)) : billsWords.under(Fmt.money(-over)), switch (kind) {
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
          ReportTotal(billsWords.finished, '${all.length}'),
          ReportTotal(billsWords.reportBoughtPaid, Fmt.money(sum(spent, real))),
          ReportTotal(over < 0 ? billsWords.underPlan : billsWords.overPlan, Fmt.money(over.abs()), over.abs() < 0.005 ? ReportTone.plain : (over > 0 ? ReportTone.bad : ReportTone.good)),
          ReportTotal(texts.collected, Fmt.money(sum(got, real)), ReportTone.good),
        ],
        tables: [
          ReportTable(
            title: billsWords.reportByKind,
            columns: [
              ReportColumn(billsWords.reportKind),
              ReportColumn(billsWords.finished, number: true),
              ReportColumn(billsWords.planned, number: true),
              ReportColumn(billsWords.reportReal, number: true),
              ReportColumn(billsWords.reportOverUnder, number: true),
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
            empty: billsWords.reportFinishedNothing(_period.label),
          ),
          if (states.isNotEmpty)
            ReportTable(
              title: billsWords.reportOneByOne,
              columns: [
                ReportColumn(billsWords.finished),
                ReportColumn(texts.reportDay),
                ReportColumn(billsWords.reportKind),
                ReportColumn(billsWords.planned, number: true),
                ReportColumn(billsWords.reportReal, number: true),
                ReportColumn(billsWords.reportOverUnder, number: true),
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
