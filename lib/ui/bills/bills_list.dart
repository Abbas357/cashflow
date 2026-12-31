import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/bills_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/bills_and_todo.dart';
import '../../state/bills_controller.dart';
import '../../state/todo_controller.dart';
import '../guide/spot.dart';
import '../reports/charts.dart' show RankBar;
import '../todo/finish_form.dart';
import '../todo/todo_widgets.dart';
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';
import 'bills_widgets.dart';

/// What the list shows: the chips, the search, and the day pressed in the month view, which shows that day alone.
class Showing {
  ListFilter? filter;
  String? person;
  bool closed = false;
  DateTime? day;
  final search = TextEditingController();

  bool get narrowed => filter != null || person != null || search.text.trim().isNotEmpty;

  void clear() {
    filter = person = day = null;
    search.clear();
  }

  List<Listed> rows(BillsAndTodo book) {
    if (day case final day?) {
      final seen = <String>{};
      return [for (final m in book.marks(day, day)) if (seen.add(m.on.id)) m.on];
    }
    return closed
        ? book.closed(filter: filter, personId: person, search: search.text)
        : book.open(filter: filter, personId: person, search: search.text);
  }

  void dispose() => search.dispose();
}

/// A heading with what its group comes to, or a row and its place in the card under that heading.
typedef _Row = ({String head, List<Listed> group, Listed? row, int index});

class BillsList extends StatelessWidget {
  final BillsAndTodo book;
  final List<Listed> rows;
  final Showing showing;
  final String? selected;

  /// Above the search, scrolling with the list.
  final List<Widget> head;
  final ValueChanged<Listed> onOpen;
  final ValueChanged<VoidCallback> onChange;

  const BillsList({
    super.key,
    required this.book,
    required this.rows,
    required this.showing,
    required this.selected,
    required this.onOpen,
    required this.onChange,
    this.head = const [],
  });

  List<_Row> get _lines {
    final groups = <String, List<Listed>>{};
    for (final r in rows) {
      final head = showing.day != null
          ? billsWords.listDay
          : showing.closed
          ? Fmt.month(BillsAndTodo.closedOn(r))
          : BillsAndTodo.groupOf(r).label;
      (groups[head] ??= []).add(r);
    }
    return [
      for (final MapEntry(key: head, value: group) in groups.entries) ...[
        (head: head, group: group, row: null, index: 0),
        for (final (i, r) in group.indexed) (head: head, group: group, row: r, index: i),
      ],
    ];
  }

  String get _nothing => showing.day != null
      ? billsWords.listDayNothing
      : showing.narrowed
      ? billsWords.listFoundNothing
      : showing.closed
      ? billsWords.listDoneNothing
      : billsWords.listAllDone;

  @override
  Widget build(BuildContext context) {
    final canEdit = context.watch<TodoController>().canEdit;
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 12.0 : 16.0;
    final lines = _lines;

    return LazyList(
      padding: EdgeInsets.fromLTRB(side, 10, side, 16).clearOfSystemBars(context),
      head: [
        ...head,
        if (showing.day case final day?)
          Row(
            children: [
              Expanded(child: Text(Fmt.day(day), style: t.titleMedium)),
              TextButton.icon(
                onPressed: () => onChange(() => showing.day = null),
                icon: const Icon(Icons.close_rounded, size: 18),
                label: Text(billsWords.listAllDays),
              ),
            ],
          )
        else
          _Filters(people: book.todo.named, showing: showing, onChange: onChange),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Text(_nothing, style: t.bodyMedium?.copyWith(color: cash.muted), textAlign: TextAlign.center),
          ),
      ],
      count: lines.length,
      row: (context, i) {
        final (:head, :group, :row, :index) = lines[i];
        if (row == null) {
          return _Heading(head, group.length, switch (showing.day) {
            null => BillsAndTodo.owed(group),
            // Of that day alone: a bill can be late since before it, or paid.
            final day => BillsAndTodo.flow(book.marks(day, day)),
          });
        }
        final picked = row.id == selected;
        void open() => onOpen(row);
        return CardRow(
          index: index,
          count: group.length,
          divider: Divider(height: 1, indent: 56, color: cash.hairline),
          child: switch (row) {
            ListedBill(:final bill) => Spot('bill', of: row.id, child: _BillTile(bill, selected: picked, onTap: open)),
            ListedPayment(:final bill, :final payment) => _PaymentTile(bill, payment, selected: picked, onTap: open),
            ListedThing(:final thing) => Spot(
              'thing',
              of: row.id,
              child: TodoTile(
                thing,
                selected: picked,
                onTap: open,
                onFinish: canEdit ? () => finishTodo(context, thing) : null,
                onLater: canEdit && thing.isOpen && (thing.days ?? 1) <= 0 ? () => showLater(context, thing) : null,
              ),
            ),
          },
        );
      },
    );
  }
}

class _Filters extends StatelessWidget {
  final List<Person> people;
  final Showing showing;
  final ValueChanged<VoidCallback> onChange;

  const _Filters({required this.people, required this.showing, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final typed = showing.search.text.isNotEmpty;
    final chips = [
      for (final f in [null, ...ListFilter.values])
        FilterChip(
          label: Text(f?.label ?? texts.all),
          selected: showing.filter == f,
          showCheckmark: false,
          onSelected: (on) => onChange(() => showing.filter = on ? f : null),
        ),
      if (people.isNotEmpty)
        MenuAnchor(
          menuChildren: [
            MenuItemButton(onPressed: () => onChange(() => showing.person = null), child: Text(billsWords.listEveryone)),
            for (final p in people)
              MenuItemButton(onPressed: () => onChange(() => showing.person = p.id), child: Text(p.name)),
          ],
          builder: (context, menu, _) => FilterChip(
            avatar: const Icon(Icons.person_outline_rounded, size: 16),
            showCheckmark: false,
            label: Text(people.where((p) => p.id == showing.person).firstOrNull?.name ?? texts.person),
            selected: showing.person != null,
            onSelected: (_) => menu.isOpen ? menu.close() : menu.open(),
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: TextField(
                controller: showing.search,
                onChanged: (_) => onChange(() {}),
                decoration: InputDecoration(
                  hintText: texts.search,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: !typed
                      ? null
                      : IconButton(
                          tooltip: texts.clear,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => onChange(showing.search.clear),
                        ),
                  isDense: true,
                ),
              ),
            ),
            FilterChip(
              avatar: showing.closed ? null : const Icon(Icons.done_all_rounded, size: 16),
              label: Text(billsWords.listDone),
              selected: showing.closed,
              onSelected: (on) => onChange(() => showing.closed = on),
            ),
          ],
        ),
        // One line of them on a phone, or they would push the list off the screen.
        if (context.isPhone)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(spacing: 8, children: chips),
          )
        else
          Wrap(spacing: 8, runSpacing: 8, children: chips),
      ],
    );
  }
}

/// The name of a group, how many are in it and what they come to.
class _Heading extends StatelessWidget {
  final String text;
  final int count;
  final OutIn sums;

  const _Heading(this.text, this.count, this.sums);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final (:out, :come) = sums;
    final late = text == ListGroup.late.label;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text('$text  $count', style: t.titleSmall?.copyWith(color: late ? cash.outText : cash.muted)),
          ),
          if (come > 0) Text(veiled(context, '+${Fmt.money(come)}'), style: moneyStyle(t.labelLarge, color: cash.inText)),
          if (come > 0 && out > 0) const SizedBox(width: 10),
          if (out > 0) Text(veiled(context, '-${Fmt.money(out)}'), style: moneyStyle(t.labelLarge, color: cash.outText)),
        ],
      ),
    );
  }
}

/// A bill's row: its badge, name and one line under it, with an amount at the end.
class _Tile extends StatelessWidget {
  final BillState bill;
  final Widget under;
  final String amount;
  final String below;
  final Color? tone;
  final bool selected;
  final VoidCallback onTap;

  const _Tile({
    required this.bill,
    required this.under,
    required this.amount,
    required this.below,
    required this.selected,
    required this.onTap,
    this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Material(
      color: selected ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.08) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(9, 10, 12, 10),
          child: Row(
            children: [
              BillBadge(bill.bill, size: 38),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bill.bill.name,
                      style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    under,
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(amount, style: moneyStyle(t.titleSmall, color: tone)),
                  Text(below, style: t.labelSmall?.copyWith(color: context.cash.muted)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BillTile extends StatelessWidget {
  final BillState bill;
  final bool selected;
  final VoidCallback onTap;

  const _BillTile(this.bill, {required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final s = bill;
    final due = s.nextDue;
    final when = switch (s.status) {
      BillStatus.overdue || BillStatus.dueToday => '',
      BillStatus.due => Fmt.dayShort(due!),
      BillStatus.paid => due == null ? texts.done : billsWords.rowNext(Fmt.dayShort(due)),
      BillStatus.paused || BillStatus.ended => everyShort(s.bill),
    };
    final late = s.overdueDays.length;
    return _Tile(
      bill: s,
      selected: selected,
      onTap: onTap,
      amount: s.bill.varies && s.expected < 0.005 ? billsWords.billVaries : veiled(context, Fmt.money(s.expected)),
      below: s.bill.varies ? billsWords.rowVaries(everyShort(s.bill)) : everyShort(s.bill),
      tone: s.bill.active ? null : c.muted,
      under: Row(
        children: [
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 180), child: BillStatusPill(s)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              late > 1 ? billsWords.rowUnpaid(late) : when,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.bodySmall?.copyWith(
                color: late > 1 ? c.outText : c.muted,
                fontWeight: late > 1 ? FontWeight.w600 : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final BillState bill;
  final BillPayment payment;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentTile(this.bill, this.payment, {required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.cash;
    final p = payment;
    return _Tile(
      bill: bill,
      selected: selected,
      onTap: onTap,
      amount: p.skipped ? '' : veiled(context, Fmt.money(p.amount)),
      below: p.skipped ? '' : everyShort(bill.bill),
      tone: c.muted,
      under: Text(
        p.skipped
            ? billsWords.rowSkipped(Fmt.dayShort(p.period))
            : [todoDay(dayOf(p.occurredAt), bill.today), billsWords.rowDue(Fmt.dayShort(p.period))].join('  ·  '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c.muted),
      ),
    );
  }
}

/// What there is to pay, buy and collect, what is overdue, what was paid this month and what the bills cost.
/// A tap on one of the first three shows only those.
class BillsTotals extends StatelessWidget {
  final BillsAndTodo book;
  final ListFilter? filter;
  final ValueChanged<ListFilter?> onFilter;

  /// All six in one line.
  final bool wide;

  const BillsTotals({super.key, required this.book, required this.filter, required this.onFilter, this.wide = false});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final totals = book.totals;

    Widget cell(String label, double amount, Color color, {IconData? icon, ListFilter? on, String under = ''}) {
      final text = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Smaller on a narrow phone, never cut: these are the numbers the screen is for.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  if (icon != null) ...[Icon(icon, size: 15, color: color), const SizedBox(width: 5)],
                  Text(label, style: t.labelMedium?.copyWith(color: cash.muted)),
                ],
              ),
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                veiled(context, Fmt.money(amount)),
                style: moneyStyle(t.titleMedium, weight: FontWeight.w800, color: amount >= 0.005 ? color : cash.muted),
              ),
            ),
            if (under.isNotEmpty)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(under, style: t.labelSmall?.copyWith(color: cash.muted)),
              ),
          ],
        ),
      );
      if (on == null) return Expanded(child: text);
      return Expanded(
        child: Material(
          color: filter == on ? color.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => onFilter(filter == on ? null : on),
            child: text,
          ),
        ),
      );
    }

    final open = [
      for (final (f, amount) in [
        (ListFilter.pay, totals.toPay),
        (ListFilter.buy, totals.toBuy),
        (ListFilter.collect, totals.toCollect),
      ])
        cell(f.label, amount, kindColor(context, f.kind!), icon: kindIcon(f.kind!), on: f),
    ];
    final rest = [
      cell(texts.overdue, totals.overdue, cash.outText, under: billsWords.totalsLate(totals.late)),
      cell(billsWords.totalsPaid, totals.paidThisMonth, cash.inText, under: billsWords.totalsDone(totals.done)),
      cell(
        billsWords.totalsBills,
        book.bills.perMonth,
        Theme.of(context).colorScheme.onSurface,
        under: billsWords.perYear(veiled(context, Fmt.money(book.bills.perYear))),
      ),
    ];
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: wide
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [...open, ...rest])
            : Column(
                children: [
                  Row(children: open),
                  Divider(height: 7, color: cash.hairline),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: rest),
                ],
              ),
      ),
    );
  }
}

/// What the bills cost by category, beside the list on a wide screen.
class BillsCost extends StatelessWidget {
  final BillsBook book;

  const BillsCost(this.book, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final running = book.current.where((b) => b.bill.every != BillEvery.once).length;
    final paused = book.paused.length;
    final split = book.perMonthByCategory;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(billsWords.costTitle, style: t.labelLarge?.copyWith(color: c.muted)),
            const SizedBox(height: 6),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 6,
              children: [
                Text(veiled(context, Fmt.money(book.perMonth)), style: moneyStyle(t.headlineSmall, weight: FontWeight.w800)),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(billsWords.costMonth, style: t.bodyMedium?.copyWith(color: c.muted)),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              [billsWords.perYear(veiled(context, Fmt.money(book.perYear))), billsWords.costRepeating(running), if (paused > 0) billsWords.costPaused(paused)].join('  ·  '),
              style: t.bodySmall,
            ),
            if (split.isNotEmpty) const SizedBox(height: 12),
            for (final (code, amount) in split.take(5))
              RankBar(
                label: code.isEmpty ? billsWords.costNoCategory : billCategory(code).$2,
                value: amount,
                max: split.first.$2,
                trailing: veiled(context, Fmt.money(amount)),
                color: tint(context, billCategory(code).$3),
              ),
          ],
        ),
      ),
    );
  }
}
