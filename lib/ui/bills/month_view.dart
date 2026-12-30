import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../state/bills_and_todo.dart';
import '../../state/bills_controller.dart';
import '../../state/todo_controller.dart';
import '../todo/todo_pane.dart';
import '../todo/todo_widgets.dart' show kindColor, kindIcon;
import '../widgets/common.dart';
import 'bill_pane.dart';
import 'bills_widgets.dart';

Color dayMarkColor(BuildContext context, DayMark mark) => switch (mark) {
  DayMark.paid => context.cash.inText,
  DayMark.skipped => context.cash.muted,
  DayMark.overdue => context.cash.outText,
  DayMark.due => warnColor(context),
};

class MonthView extends StatelessWidget {
  final BillsAndTodo book;

  final DateTime month;
  final DateTime? selected;

  final int weekStart;
  final ValueChanged<DateTime?> onDay;
  final ValueChanged<DateTime> onMonth;

  const MonthView({
    super.key,
    required this.book,
    required this.month,
    required this.selected,
    required this.weekStart,
    required this.onDay,
    required this.onMonth,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final scheme = Theme.of(context).colorScheme;
    final first = DateTime(month.year, month.month);
    final last = DateTime(month.year, month.month + 1, 0);
    final today = book.today;
    final marks = book.marks(first, last);
    final byDay = <int, List<DayMark>>{};
    for (final m in marks) {
      (byDay[m.day.day] ??= []).add(m.mark);
    }
    final (:out, :come) = BillsAndTodo.flow(marks);
    final bills = {for (final m in marks) if (m.on is ListedBill) m.on.id}.length;
    final things = {for (final m in marks) if (m.on is ListedThing) m.on.id}.length;
    final lead = (first.weekday - weekStart) % 7;
    final cells = lead + last.day;
    final thisMonth = first.year == today.year && first.month == today.month;

    Widget cell(int day) {
      final date = DateTime(first.year, first.month, day);
      final dots = byDay[day] ?? const [];
      final isToday = date.isAtSameMomentAs(today);
      final isPicked = selected != null && date.isAtSameMomentAs(selected!);
      return Semantics(
        button: dots.isNotEmpty,
        selected: isPicked,
        label:
            '${Fmt.day(date)}, ${dots.isEmpty ? 'nothing' : '${dots.length} to see'}',
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: dots.isEmpty ? null : () => onDay(isPicked ? null : date),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isPicked ? scheme.primary.withValues(alpha: 0.14) : null,
              borderRadius: BorderRadius.circular(10),
              border: isToday ? Border.all(color: scheme.primary, width: 1.5) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: t.bodyMedium?.copyWith(
                    fontWeight: dots.isEmpty ? FontWeight.w400 : FontWeight.w700,
                    color: dots.isEmpty ? c.muted : scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                SizedBox(
                  height: 7,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final m in dots.take(3))
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: m == DayMark.due ? null : dayMarkColor(context, m),
                            border: m == DayMark.due ? Border.all(color: dayMarkColor(context, m), width: 1.6) : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Month before',
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: () => onMonth(DateTime(first.year, first.month - 1)),
            ),
            Expanded(
              child: Text(Fmt.month(first), style: t.titleMedium, textAlign: TextAlign.center),
            ),
            if (!thisMonth) TextButton(onPressed: () => onMonth(today), child: const Text('Today')),
            IconButton(
              tooltip: 'Month after',
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: () => onMonth(DateTime(first.year, first.month + 1)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][(weekStart - 1 + i) % 7],
                  textAlign: TextAlign.center,
                  style: t.labelSmall?.copyWith(color: c.muted),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var row = 0; row * 7 < cells; row++)
          SizedBox(
            height: 46,
            child: Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: () {
                      final i = row * 7 + col - lead;
                      return i < 0 || i >= last.day ? const SizedBox() : cell(i + 1);
                    }(),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (mark, label) in [
              (DayMark.paid, 'Paid or done'),
              (DayMark.due, 'Due'),
              (DayMark.overdue, 'Late'),
              (DayMark.skipped, 'Skipped'),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: mark == DayMark.due ? null : dayMarkColor(context, mark),
                      border: mark == DayMark.due ? Border.all(color: dayMarkColor(context, mark), width: 1.6) : null,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(label, style: t.labelMedium),
                ],
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          marks.isEmpty
              ? 'Nothing falls in ${Fmt.month(first)}.'
              : [
                  if (out > 0) 'Out ${veiled(context, Fmt.money(out))}',
                  if (come > 0) 'In ${veiled(context, Fmt.money(come))}',
                  if (bills > 0) '$bills ${bills == 1 ? 'bill' : 'bills'}',
                  if (things > 0) '$things ${things == 1 ? 'thing' : 'things'} to do',
                ].join('  ·  '),
          style: t.bodySmall?.copyWith(color: c.muted),
        ),
      ],
    );
  }
}

class MonthPage extends StatefulWidget {
  final int weekStart;

  const MonthPage({super.key, required this.weekStart});

  @override
  State<MonthPage> createState() => _MonthPageState();
}

class _MonthPageState extends State<MonthPage> {
  DateTime _month = DateTime.now();
  DateTime? _day;

  static String _word(DayLine l) {
    final kind = switch (l.on) { ListedThing(:final thing) => thing.kind, _ => TodoKind.pay };
    return switch (l.mark) {
      DayMark.paid => switch (kind) {
        TodoKind.buy => 'Bought',
        TodoKind.collect => 'Collected',
        TodoKind.pay => 'Paid',
        TodoKind.other => 'Done',
      },
      DayMark.skipped => 'Skipped',
      DayMark.overdue => 'Late',
      DayMark.due => switch (kind) {
        TodoKind.buy => 'To buy',
        TodoKind.collect => 'To collect',
        TodoKind.pay => 'To pay',
        TodoKind.other => 'To do',
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final book = BillsAndTodo(context.watch<BillsController>().book, context.watch<TodoController>().book);
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final from = _day ?? DateTime(_month.year, _month.month);
    final to = _day ?? DateTime(_month.year, _month.month + 1, 0);
    final marks = book.marks(from, to);
    return Scaffold(
      appBar: AppBar(title: const Text('Month view')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24).clearOfSystemBars(context),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 14),
              child: MonthView(
                book: book,
                month: _month,
                selected: _day,
                weekStart: widget.weekStart,
                onDay: (d) => setState(() => _day = d),
                onMonth: (m) => setState(() {
                  _month = m;
                  _day = null;
                }),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (marks.isNotEmpty)
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, l) in marks.indexed) ...[
                    if (i > 0) Divider(height: 1, indent: 66, color: c.hairline),
                    ListTile(
                      leading: switch (l.on) {
                        ListedBill(:final bill) || ListedPayment(:final bill) => BillBadge(bill.bill, size: 36),
                        ListedThing(:final thing) => SizedBox.square(
                          dimension: 36,
                          child: Icon(kindIcon(thing.kind), color: kindColor(context, thing.kind)),
                        ),
                      },
                      title: Text(
                        switch (l.on) {
                          ListedBill(:final bill) || ListedPayment(:final bill) => bill.bill.name,
                          ListedThing(:final thing) => thing.item.title,
                        },
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text('${Fmt.day(l.day)}  ·  ${_word(l)}'),
                      trailing: Text(
                        l.mark == DayMark.skipped || l.amount < 0.005 ? '' : veiled(context, Fmt.money(l.amount)),
                        style: moneyStyle(t.titleSmall, color: dayMarkColor(context, l.mark)),
                      ),
                      onTap: () => l.on is ListedThing ? openTodoPage(context, l.on.id) : openBillPage(context, l.on.id),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
