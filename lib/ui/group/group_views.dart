import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../state/group_controller.dart';
import '../entry/attachments.dart';
import '../people/send_reminder.dart';
import '../shop/shop_widgets.dart' show moneyStyle;
import '../widgets/common.dart';
import 'expense_form.dart';
import 'group_widgets.dart';
import 'settle_form.dart';

/// A section's title over its card.
class GroupSection extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const GroupSection(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: context.cash.muted)),
        ),
        ?trailing,
      ],
    ),
  );
}

/// What I owe or am owed, and what the group spent; the total alone when
/// no one in the group is me.
class YourSideCard extends StatelessWidget {
  const YourSideCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GroupController>();
    final book = c.book;
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final me = book.me;
    final mine = me == null ? null : book.balanceOf(me.id);
    final count = book.expenseCount == 1 ? '1 expense' : '${book.expenseCount} expenses';
    final people = book.members.length;

    Widget figure(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label, style: t.labelSmall?.copyWith(color: cash.muted)),
        Text(value, style: moneyStyle(t.titleSmall)),
      ],
    );

    final steps = [
      for (final s in book.suggestions)
        if (me != null && (s.from == me.id || s.to == me.id)) s,
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mine == null ? 'Total spent' : balanceLabel(me!, mine.cents),
                        style: t.labelLarge?.copyWith(color: cash.muted),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          mine == null ? money(book.spent) : money(mine.cents),
                          style: moneyStyle(
                            t.headlineMedium,
                            color: mine == null ? null : balanceColor(context, mine.cents),
                            weight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        mine == null ? '$count · $people people' : '$count · $people people in the group',
                        style: t.bodySmall?.copyWith(color: cash.muted),
                      ),
                    ],
                  ),
                ),
                if (mine != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      figure('Total spent', money(book.spent)),
                      const SizedBox(height: 8),
                      figure('Your share', money(mine.share)),
                    ],
                  ),
              ],
            ),
            if (steps.isNotEmpty) ...[
              const SizedBox(height: 12),
              Divider(height: 1, color: cash.hairline),
              const SizedBox(height: 10),
              for (final s in steps)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Icon(
                        s.from == me!.id ? Icons.north_east_rounded : Icons.south_west_rounded,
                        size: 16,
                        color: balanceColor(context, s.from == me.id ? -1 : 1),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.from == me.id
                              ? 'You pay ${book.person(s.to)!.name}'
                              : '${book.person(s.from)!.name} pays you',
                          style: t.bodyMedium,
                        ),
                      ),
                      Text(money(s.cents), style: moneyStyle(t.bodyMedium)),
                    ],
                  ),
                ),
            ] else if (mine != null && book.expenseCount > 0) ...[
              const SizedBox(height: 10),
              Text(
                mine.settled ? 'Nothing for you to pay or get back.' : 'Settle up with the payments below.',
                style: t.bodySmall?.copyWith(color: cash.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// For someone the group is shared with: which person in it they are, so
/// it shows what they owe and are owed.
class WhoAreYouCard extends StatelessWidget {
  const WhoAreYouCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GroupController>();
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final free = [
      for (final p in c.book.members)
        if (p.member!.userId == null) p,
    ];
    return Card(
      color: scheme.primary.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person_search_outlined, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text('Which one are you?', style: t.titleMedium)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Pick yourself, and the group shows what you owe and what you get back.',
              style: t.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in free)
                  ActionChip(
                    avatar: GroupAvatar(p, radius: 10),
                    label: Text(p.name),
                    onPressed: () => c.linkMe(p),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                  label: const Text('I am not in the list'),
                  onPressed: c.addMe,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The fewest payments that settle the group, each with Record and Remind.
class SettleCard extends StatelessWidget {
  const SettleCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GroupController>();
    final book = c.book;
    final t = Theme.of(context).textTheme;
    final cash = context.cash;

    if (book.settled) {
      return Card(
        child: ListTile(
          leading: Icon(Icons.check_circle_outline_rounded, color: cash.inText),
          title: const Text('Everyone is settled up'),
          subtitle: Text(
            book.expenseCount == 0 ? 'Add an expense and who owes whom shows here.' : 'No one owes anyone.',
          ),
        ),
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, s) in book.suggestions.indexed) ...[
            if (i > 0) Divider(height: 1, indent: 16, endIndent: 16, color: cash.hairline),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
              child: Row(
                children: [
                  GroupAvatar(book.person(s.from)!, radius: 15),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Icon(Icons.arrow_forward_rounded, size: 16, color: cash.muted),
                  ),
                  GroupAvatar(book.person(s.to)!, radius: 15),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${book.person(s.from)!.label} ${book.person(s.from)!.isMe ? 'pay' : 'pays'} '
                          '${book.person(s.to)!.isMe ? 'you' : book.person(s.to)!.name}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodyMedium,
                        ),
                        Text(money(s.cents), style: moneyStyle(t.titleMedium, weight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  if (!book.person(s.from)!.isMe)
                    IconButton(
                      tooltip: 'Remind ${book.person(s.from)!.name}',
                      icon: const Icon(Icons.notifications_active_outlined),
                      onPressed: () => showSendReminder(
                        context,
                        person: book.person(s.from)!.person,
                        message: settleReminder(c.title, book, s),
                        subject: '${c.title}: settling up',
                      ),
                    ),
                  if (c.canEdit)
                    TextButton(
                      onPressed: () => openSettleForm(context, from: s.from, to: s.to),
                      child: const Text('Record'),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Each person: what they paid against their share, and so what they get
/// back or owe, with a bar from the middle.
class BalanceList extends StatelessWidget {
  const BalanceList({super.key});

  @override
  Widget build(BuildContext context) {
    final book = context.watch<GroupController>().book;
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final largest = book.people.fold(0, (m, p) => book.balanceOf(p.id).cents.abs() > m ? book.balanceOf(p.id).cents.abs() : m);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, p) in book.people.indexed) ...[
            if (i > 0) Divider(height: 1, indent: 16, endIndent: 16, color: cash.hairline),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      GroupAvatar(p),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    p.isMe ? '${p.name} (you)' : p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.titleSmall,
                                  ),
                                ),
                                if (p.left) ...[const SizedBox(width: 6), const GroupTag('Left')],
                              ],
                            ),
                            Text(
                              'Paid ${money(book.balanceOf(p.id).paid)} · Share ${money(book.balanceOf(p.id).share)}',
                              style: t.bodySmall?.copyWith(color: cash.muted),
                            ),
                          ],
                        ),
                      ),
                      SignedAmount(book.balanceOf(p.id).cents, balanceLabel(p, book.balanceOf(p.id).cents)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  BalanceBar(cents: book.balanceOf(p.id).cents, largest: largest),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Every expense and payment, newest first, under the month it was in.
class ActivityList extends StatelessWidget {
  const ActivityList({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GroupController>();
    final book = c.book;
    final t = Theme.of(context).textTheme;
    if (book.lines.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(Icons.receipt_long_outlined, size: 32, color: context.cash.muted),
              const SizedBox(height: 8),
              Text('No expenses yet', style: t.titleSmall),
              const SizedBox(height: 4),
              Text(
                c.canEdit
                    ? 'Add the first one with Add expense: what it was, who paid and who it is for.'
                    : 'Expenses show here once someone adds them.',
                style: t.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    final children = <Widget>[];
    String? month;
    var run = <Widget>[];
    void close() {
      if (run.isEmpty) return;
      children.add(Card(clipBehavior: Clip.antiAlias, child: Column(children: run)));
      run = [];
    }

    for (final l in book.lines) {
      final m = Fmt.month(l.at);
      if (m != month) {
        close();
        children.add(
          Padding(
            padding: EdgeInsets.fromLTRB(4, children.isEmpty ? 0 : 14, 4, 6),
            child: Text(m, style: t.labelMedium?.copyWith(color: context.cash.muted)),
          ),
        );
        month = m;
      } else {
        run.add(Divider(height: 1, indent: 72, color: context.cash.hairline));
      }
      run.add(switch (l) {
        ExpenseLine() => _ExpenseTile(l),
        SettlementLine() => _SettlementTile(l),
      });
    }
    close();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}

class _ExpenseTile extends StatelessWidget {
  final ExpenseLine line;

  const _ExpenseTile(this.line);

  @override
  Widget build(BuildContext context) {
    final book = context.watch<GroupController>().book;
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final me = book.me;
    final e = line.expense;
    final mine = me == null ? 0 : line.paidBy(me.id) - line.partOf(me.id);
    final inIt = me != null && (line.payers.containsKey(me.id) || line.shares.containsKey(me.id));
    final side = !line.complete
        ? 'Arriving'
        : (me == null
              ? splitLine(book, line)
              : (!inIt ? 'Not in it' : (mine > 0 ? 'You lent' : (mine < 0 ? 'You borrowed' : 'Your part, paid'))));
    return InkWell(
      onTap: () => showExpenseSheet(context, line),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
        child: Row(
          children: [
            DayBlock(e.occurredAt),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(e.what, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleSmall),
                      ),
                      if (e.photo != null && Attachments.supported) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.image_outlined, size: 15, color: cash.muted),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    line.complete
                        ? '${paidByLine(book, line)} ${money(toCents(e.amount))}'
                        : 'Still arriving from another device',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall?.copyWith(color: cash.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  money(me == null || !inIt ? toCents(e.amount) : mine),
                  style: moneyStyle(
                    t.titleSmall,
                    color: me == null || !inIt || !line.complete ? null : balanceColor(context, mine),
                  ),
                ),
                Text(
                  side,
                  style: t.labelSmall?.copyWith(
                    color: me == null || !inIt ? cash.muted : balanceColor(context, mine),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SettlementTile extends StatelessWidget {
  final SettlementLine line;

  const _SettlementTile(this.line);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GroupController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final s = line.settlement;
    final color = groupColors(context).settle;
    final who = '${line.from.label} paid ${line.to.isMe ? 'you' : line.to.name}';
    return InkWell(
      onTap: c.canEdit ? () => openSettleForm(context, line: line) : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 46,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(settleUpIcon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(who, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    [Fmt.dayShort(s.occurredAt), if (s.note.isNotEmpty) s.note].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall?.copyWith(color: cash.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(money(toCents(s.amount)), style: moneyStyle(t.titleSmall, color: color)),
                Text('Settled up', style: t.labelSmall?.copyWith(color: color)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// An expense in full: who paid, each part, the note and the photo, with
/// Edit and Delete for those who can change it.
Future<void> showExpenseSheet(BuildContext context, ExpenseLine line) {
  final c = context.read<GroupController>();
  final host = context;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (sheet) => ChangeNotifierProvider.value(
      value: c,
      child: Builder(
        builder: (context) {
          final book = context.watch<GroupController>().book;
          final t = Theme.of(context).textTheme;
          final cash = context.cash;
          final e = line.expense;
          Widget row(String id, int cents, {String? note}) {
            final p = book.person(id);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  if (p != null) GroupAvatar(p, radius: 13) else const SizedBox(width: 26),
                  const SizedBox(width: 10),
                  Expanded(child: Text(p?.label ?? 'Someone', style: t.bodyMedium)),
                  if (note != null && note.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Text(note, style: t.bodySmall?.copyWith(color: cash.muted)),
                    ),
                  Text(money(cents), style: moneyStyle(t.bodyMedium)),
                ],
              ),
            );
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      DayBlock(e.occurredAt),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.what, style: t.titleLarge),
                            Text(Fmt.day(e.occurredAt), style: t.bodySmall),
                          ],
                        ),
                      ),
                      Text(money(toCents(e.amount)), style: moneyStyle(t.titleLarge, weight: FontWeight.w800)),
                    ],
                  ),
                  if (!line.complete) ...[
                    const SizedBox(height: 12),
                    Text(
                      'This expense is still arriving from another device. It counts once all of it is here.',
                      style: t.bodySmall?.copyWith(color: cash.muted),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text('Paid by', style: t.labelLarge),
                  for (final MapEntry(key: id, value: cents) in line.payers.entries) row(id, cents),
                  const SizedBox(height: 12),
                  Text(splitLine(book, line), style: t.labelLarge),
                  for (final MapEntry(key: id, value: cents) in line.shares.entries)
                    row(id, cents, note: weightLabel(e.split, line.weights[id])),
                  if (e.note.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text('Note', style: t.labelLarge),
                    const SizedBox(height: 4),
                    Text(e.note, style: t.bodyMedium),
                  ],
                  if (e.photo != null && Attachments.supported) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                      child: SizedBox(height: 180, child: Attachments.image(e.photo!)),
                    ),
                  ],
                  if (c.canEdit) ...[
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: cash.outText,
                              minimumSize: const Size.fromHeight(46),
                            ),
                            onPressed: () async {
                              final ok = await confirm(
                                context,
                                title: 'Delete this expense?',
                                message: 'Its amount comes off everyone\'s balance. This cannot be undone.',
                              );
                              if (!ok || !context.mounted) return;
                              Navigator.pop(context);
                              await c.deleteExpense(e);
                            },
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: const Text('Delete'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                            onPressed: line.complete
                                ? () {
                                    Navigator.pop(context);
                                    openExpenseForm(host, line: line);
                                  }
                                : null,
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}
