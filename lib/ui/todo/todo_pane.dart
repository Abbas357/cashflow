import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../state/settings_controller.dart';
import '../../state/todo_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../people/send_reminder.dart';
import '../widgets/common.dart';
import 'finish_form.dart';
import 'todo_form.dart';
import 'todo_widgets.dart';

/// The name of the route a thing opens in on a phone.
const todoPageRoute = 'todo-page';

void openTodoPage(BuildContext context, String id) {
  final c = context.read<TodoController>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: todoPageRoute),
      builder: (_) => ChangeNotifierProvider.value(value: c, child: _TodoPage(id: id)),
    ),
  );
}

class _TodoPage extends StatelessWidget {
  final String id;

  const _TodoPage({required this.id});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.watch<TodoController>().book.state(id)?.kind.label ?? 'To do')),
    body: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: TodoPane(id: id)),
    ),
  );
}

/// One thing to do: what it comes to, its steps and its parts.
class TodoPane extends StatelessWidget {
  final String id;

  const TodoPane({super.key, required this.id});

  Future<void> _drop(BuildContext context, TodoState s) async {
    final c = context.read<TodoController>();
    var goOn = false;
    if (s.item.repeats == TodoRepeat.never) {
      final ok = await confirm(
        context,
        title: 'Drop this?',
        message: 'It will not be done. It moves to Done, marked as dropped, and leaves the totals.',
        confirmLabel: 'Drop',
        destructive: false,
      );
      if (!ok) return;
    } else {
      final picked = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Drop this?'),
          content: Text('It comes ${s.item.repeats.label.toLowerCase()}. Drop only this one, or stop it for good?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Stop it')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Only this one')),
          ],
        ),
      );
      if (picked == null) return;
      goOn = picked;
    }
    if (!context.mounted) return;
    DateTime? next;
    if (!await todoTry(context, () async => next = await c.drop(s.id, goOn: goOn)) || !context.mounted) return;
    toastUndo(context, 'Dropped: ${s.item.title}.${nextText(next, s.today)}', () => c.reopen(s.id));
  }

  Future<void> _delete(BuildContext context, TodoState s) async {
    final c = context.read<TodoController>();
    final lines = [for (final p in s.payments) if (c.lines[p.entryId] case final l? when !l.$2) l.$1];
    final ok = await confirm(
      context,
      title: 'Delete this?',
      message:
          'It goes from the list and from the reports. To keep it, drop it instead.'
          '${lines.isEmpty ? '' : ' What it recorded in ${lines.toSet().join(' and ')} stays there.'}',
    );
    if (ok && context.mounted) await c.delete(s.id);
  }

  Future<void> _reopen(BuildContext context, TodoState s) async {
    final c = context.read<TodoController>();
    final entry = s.payments.where((p) => p.finishes).firstOrNull?.entryId;
    final line = c.lines[entry];
    final stays = line != null && !line.$2 && !c.canTakeLine(entry);
    if (!await todoTry(context, () => c.reopen(s.id)) || !context.mounted) return;
    toast(context, stays ? 'Open again. Its line in ${line.$1} stays: you cannot change that cash book.' : 'Open again.');
  }

  /// A step with an amount was done: offers to record its money as a part.
  Future<void> _tick(BuildContext context, TodoState s, TodoStep step, bool done) async {
    final c = context.read<TodoController>();
    if (!await todoTry(context, () => c.tick(step.id, done)) || !context.mounted) return;
    final amount = step.amount;
    if (!done || amount == null || s.left <= 0) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${step.title}: ticked'),
          persist: false,
          action: SnackBarAction(
            label: 'Record ${Fmt.money(amount)}',
            onPressed: () {
              final now = c.book.state(s.id);
              if (now != null && now.isOpen && context.mounted) finishTodo(context, now, part: true, amount: amount);
            },
          ),
        ),
      );
  }

  Future<void> _takeBack(BuildContext context, TodoState s, TodoPayment p) async {
    final c = context.read<TodoController>();
    final line = c.canTakeLine(p.entryId) ? ' Its line in ${c.lines[p.entryId]!.$1} goes too.' : '';
    final ok = await confirm(
      context,
      title: 'Take back this part?',
      message: '${Fmt.money(p.amount)} on ${Fmt.dayShort(p.day)} no longer counts.$line',
      confirmLabel: 'Take back',
    );
    if (ok && context.mounted) await todoTry(context, () => c.takeBackPart(p));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TodoController>();
    final s = c.book.state(id);
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    if (s == null) {
      return const EmptyState(icon: Icons.checklist_rounded, title: 'Not here', message: 'This is no longer here.');
    }
    final i = s.item;
    final color = kindColor(context, s.kind);
    final edit = c.canEdit;
    final colors = todoColors(context);
    final planned = s.planned;
    final phone = s.person?.phone.trim() ?? '';
    final who = s.item.finishedBy == null || !c.shared ? '' : ' by ${c.nameOf(s.item.finishedBy) == 'You' ? 'you' : c.nameOf(s.item.finishedBy)}';

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 22, 0, 8),
      child: Text(text, style: t.titleSmall?.copyWith(color: cash.muted)),
    );

    Widget action(IconData icon, String label, VoidCallback onTap, {Color? color}) => OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        minimumSize: const Size(0, 42),
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32).clearOfSystemBars(context),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(13)),
              child: Icon(kindIcon(s.kind), color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(i.title, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  if (s.person != null)
                    Text(
                      [
                        switch (s.kind) { TodoKind.collect => 'From ${s.person!.name}', TodoKind.pay => 'To ${s.person!.name}', _ => s.person!.name },
                        if (phone.isNotEmpty) phone,
                      ].join('  ·  '),
                      style: t.bodyMedium?.copyWith(color: cash.muted),
                    ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      TodoPill(s.kind.label, color, icon: kindIcon(s.kind)),
                      if (s.finished)
                        TodoPill('Finished ${dayWord(i.finishedOn!, s.today)}$who', cash.inText, icon: Icons.check_circle_outline_rounded)
                      else if (s.dropped)
                        TodoPill('Dropped', cash.muted, icon: Icons.do_not_disturb_on_outlined)
                      else ...[
                        if (i.dueOn == null)
                          TodoPill('Some day', cash.muted, icon: Icons.event_outlined)
                        else
                          TodoPill(
                            [
                              s.isLate ? 'Late, ${todoDay(i.dueOn!, s.today)}' : todoDay(i.dueOn!, s.today),
                              if (i.dueTime != null) todoTime(i.dueTime!),
                            ].join(', '),
                            s.isLate ? cash.outText : todoTone(context),
                            icon: s.isLate ? Icons.error_outline_rounded : Icons.event_outlined,
                          ),
                        if (i.important) TodoPill('Important', warnColor(context), icon: Icons.priority_high_rounded),
                      ],
                      if (i.repeats != TodoRepeat.never) TodoPill(i.repeats.label, cash.muted, icon: Icons.repeat_rounded),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (planned != null || s.paid > 0) ...[
          const SizedBox(height: 14),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  if (planned != null) TodoSum('Planned', Fmt.money(planned), strong: s.isOpen && s.paid <= 0),
                  if (s.finished || s.paid > 0)
                    TodoSum(s.kind == TodoKind.collect ? 'Collected' : 'Paid', Fmt.money(s.paid), strong: s.finished),
                  if (s.isOpen && s.paid > 0) TodoSum('Left', Fmt.money(s.left), strong: true, color: color),
                  if (s.over != null && s.over != 0) TodoSum(s.over! > 0 ? 'Over the plan' : 'Under the plan', Fmt.money(s.over!.abs()), color: overColor(context, s)),
                ],
              ),
            ),
          ),
        ],
        if (i.note.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.notes_rounded, size: 18, color: cash.muted),
              const SizedBox(width: 8),
              Expanded(child: SelectableText(i.note.trim(), style: t.bodyMedium)),
            ],
          ),
        ],
        if (s.isOpen) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(i.dueOn == null || !i.remind ? Icons.notifications_off_outlined : Icons.notifications_active_outlined, size: 18, color: cash.muted),
              const SizedBox(width: 8),
              Expanded(child: Text(remindText(i), style: t.bodySmall?.copyWith(color: cash.muted))),
            ],
          ),
        ],
        if (edit) ...[
          const SizedBox(height: 14),
          if (s.isOpen)
            Row(
              children: [
                Expanded(
                  child: DebtButton(label: 'Finish', icon: finishIcon, color: colors.finish, height: 46, onTap: () => finishTodo(context, s)),
                ),
                if (planned != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: DebtButton(
                      label: 'Part of it',
                      icon: Icons.timelapse_rounded,
                      color: colors.add,
                      height: 46,
                      onTap: () => finishTodo(context, s, part: true),
                    ),
                  ),
                ],
              ],
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: action(Icons.undo_rounded, s.finished ? 'Undo, open it again' : 'Open it again', () => _reopen(context, s)),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (s.isOpen) ...[
                action(Icons.edit_outlined, 'Edit', () => openTodoForm(context, edit: s)),
                if (s.kind == TodoKind.collect)
                  action(
                    Icons.notifications_active_outlined,
                    'Send a reminder',
                    () => showSendReminder(
                      context,
                      person: s.person,
                      message: todoAskText(s),
                      subject: i.title,
                      country: context.read<SettingsController>().country,
                    ),
                  ),
                action(Icons.do_not_disturb_on_outlined, 'Drop', () => _drop(context, s)),
              ],
              action(Icons.delete_outline_rounded, 'Delete', () => _delete(context, s), color: AppTheme.errorColor),
            ],
          ),
        ],
        if (edit && s.isOpen) ...[
          heading('Later'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, day, time) in laterChoices(i, DateTime.now()))
                ActionChip(
                  avatar: Icon(time == null ? Icons.event_outlined : Icons.nights_stay_outlined, size: 18),
                  label: Text(label),
                  onPressed: () => putOffTo(context, s, day, time),
                ),
              ActionChip(
                avatar: const Icon(Icons.edit_calendar_outlined, size: 18),
                label: const Text('Another day'),
                onPressed: () => putOffToAnother(context, s),
              ),
            ],
          ),
          if (i.repeats != TodoRepeat.never)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Only this one. The ones after it keep their days.', style: t.bodySmall?.copyWith(color: cash.muted)),
            ),
        ],
        if (s.steps.isNotEmpty) ...[
          heading('Steps  ${s.stepsDone} of ${s.steps.length}'),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final step in s.steps)
                  CheckboxListTile(
                    controlAffinity: ListTileControlAffinity.leading,
                    value: step.done,
                    onChanged: edit && s.isOpen ? (v) => _tick(context, s, step, v ?? false) : null,
                    title: Text(
                      step.title,
                      style: step.done ? TextStyle(color: cash.muted, decoration: TextDecoration.lineThrough) : null,
                    ),
                    secondary: step.amount == null ? null : Text(Fmt.money(step.amount!), style: moneyStyle(t.titleSmall, color: step.done ? cash.muted : null)),
                  ),
              ],
            ),
          ),
        ],
        if (s.payments.isNotEmpty) ...[
          heading(s.kind == TodoKind.collect ? 'Collected' : 'Paid'),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final p in s.payments)
                  ListTile(
                    title: Text(todoDay(p.day, s.today)),
                    subtitle: switch ([
                      if (c.shared) c.nameOf(p.createdBy),
                      if (c.lines[p.entryId] case final l?) l.$2 ? 'Its line was deleted in ${l.$1}' : 'Also in ${l.$1}',
                    ].join(', ')) {
                      '' => null,
                      final text => Text(text),
                    },
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(Fmt.money(p.amount), style: moneyStyle(t.titleSmall, color: color)),
                        if (edit && s.isOpen)
                          IconButton(tooltip: 'Take back', icon: const Icon(Icons.undo_rounded, size: 20), onPressed: () => _takeBack(context, s, p)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
