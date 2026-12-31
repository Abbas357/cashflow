import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/days.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/bills_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/todo_controller.dart';
import '../dues/due_widgets.dart';
import '../entry/calculator_sheet.dart';
import '../widgets/common.dart';

export '../dues/due_widgets.dart';

const finishIcon = Icons.check_rounded;
const laterIcon = Icons.snooze_rounded;

({Color finish, Color add}) todoColors(BuildContext context) {
  final c = dueColors(context);
  return (finish: c.collect, add: c.add);
}

/// The purple of what is to be bought, lighter in the dark so that it reads as text.
Color todoTone(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? const Color(0xFFD0A8F5) : const Color(0xFF6B21A8);

IconData kindIcon(TodoKind k) => switch (k) {
  TodoKind.buy => Icons.shopping_bag_outlined,
  TodoKind.collect => Icons.south_west_rounded,
  TodoKind.pay => Icons.north_east_rounded,
  TodoKind.other => Icons.push_pin_outlined,
};

Color kindColor(BuildContext context, TodoKind k) => switch (k) {
  TodoKind.buy => todoTone(context),
  TodoKind.collect => context.cash.inText,
  TodoKind.pay => context.cash.outText,
  TodoKind.other => context.cash.muted,
};

String plainMoney(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

/// Null when nothing that reads as an amount is typed.
double? typedMoney(TextEditingController c) {
  final v = evaluateExpression(c.text);
  return v == null || v < 0 ? null : double.parse(v.toStringAsFixed(2));
}

/// "Today", "Tomorrow", "Yesterday" or the day.
String todoDay(DateTime d, DateTime today) => switch (daysBetween(today, d)) {
  0 => texts.today,
  1 => texts.tomorrow,
  -1 => texts.yesterday,
  _ => d.year == today.year ? Fmt.dayNoYear(d) : Fmt.day(d),
};

/// The same, inside a sentence.
String dayWord(DateTime d, DateTime today) => switch (daysBetween(today, d)) {
  0 => texts.todayInside,
  1 => billsWords.tomorrowInside,
  -1 => texts.yesterdayInside,
  _ => todoDay(d, today),
};

String remindText(TodoItem i) {
  if (i.dueOn == null) return billsWords.noDayNoReminder;
  if (!i.remind) return billsWords.noReminder;
  final before = i.remindBefore;
  return i.dueTime == null
      ? billsWords.remindsMorning(before)
      : billsWords.remindsAt(before, todoTime(i.dueTime!));
}

/// False when it was refused, with the reason on screen.
Future<bool> todoTry(BuildContext context, Future<void> Function() work) async {
  try {
    await work();
    return true;
  } on TodoRefused catch (e) {
    if (context.mounted) toast(context, e.message);
    return false;
  } on ViewOnly {
    // The app has said it.
    return false;
  }
}

/// Says what was done, with a way back. The controller is taken now: the row may be gone when Undo is pressed.
void toastUndo(BuildContext context, String message, Future<void> Function() undo) {
  final bar = ScaffoldMessenger.of(context);
  bar
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 6),
        persist: false,
        action: SnackBarAction(
          label: texts.undo,
          onPressed: () async {
            try {
              await undo();
            } on TodoRefused catch (e) {
              bar.showSnackBar(SnackBar(content: Text(e.message)));
            }
          },
        ),
      ),
    );
}

String? nextText(DateTime? next, DateTime today) => next == null ? null : billsWords.nextOne(dayWord(next, today));

/// What an amount is typed with: a sum too, such as 200+50.
final moneyTyping = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/×÷−]'))];

/// An amount, with its sums worked out as everywhere in the app.
class TodoMoneyField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? error;
  final String? helper;
  final Color? color;
  final bool autofocus;
  final bool enabled;
  final VoidCallback onChanged;
  final VoidCallback? onSubmitted;

  const TodoMoneyField(
    this.controller,
    this.label, {
    super.key,
    required this.onChanged,
    this.error,
    this.helper,
    this.color,
    this.autofocus = false,
    this.enabled = true,
    this.onSubmitted,
  });

  Future<void> _calculator(BuildContext context) async {
    final v = await showCalculator(context, initial: controller.text);
    if (v == null || !context.mounted) return;
    controller.text = plainMoney(double.parse(v.toStringAsFixed(2)));
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final tone = color == null ? null : TextStyle(color: color, fontWeight: FontWeight.w600);
    return TextField(
      controller: controller,
      autofocus: autofocus,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: moneyTyping,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w700),
      onChanged: (_) => onChanged(),
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: tone,
        floatingLabelStyle: tone,
        prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
        errorText: error,
        errorMaxLines: 2,
        helperText: helper,
        helperMaxLines: 3,
        focusedBorder: color == null
            ? null
            : OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radius), borderSide: BorderSide(color: color!, width: 1.5)),
        suffixIcon: IconButton(
          tooltip: texts.calculator,
          icon: const Icon(Icons.calculate_outlined),
          onPressed: enabled ? () => _calculator(context) : null,
        ),
      ),
    );
  }
}

class TodoPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const TodoPill(this.label, this.color, {super.key, this.icon});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 14, color: color), const SizedBox(width: 4)],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
        ),
      ],
    ),
  );
}

class TodoSum extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;
  final Color? color;

  const TodoSum(this.label, this.value, {super.key, this.strong = false, this.color});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final style = strong ? t.titleMedium : t.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style?.copyWith(fontWeight: strong ? FontWeight.w700 : null))),
          const SizedBox(width: 10),
          Text(value, style: moneyStyle(style, weight: strong ? FontWeight.w800 : FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}

/// The circle one tap finishes; ticked when finished, crossed when dropped.
class TodoCircle extends StatelessWidget {
  final TodoState state;
  final VoidCallback? onTap;

  const TodoCircle(this.state, {super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final color = s.isLate ? context.cash.outText : kindColor(context, s.kind);
    return IconButton(
      tooltip: s.isOpen ? billsWords.finish : (s.finished ? billsWords.finished : billsWords.dropped),
      onPressed: s.isOpen ? onTap : null,
      disabledColor: s.isOpen ? color.withValues(alpha: 0.5) : (s.finished ? context.cash.inText : context.cash.muted),
      color: color,
      iconSize: 28,
      icon: Icon(
        s.isOpen
            ? Icons.radio_button_unchecked_rounded
            : s.finished
            ? Icons.check_circle_rounded
            : Icons.do_not_disturb_on_outlined,
      ),
    );
  }
}

class TodoTile extends StatelessWidget {
  final TodoState state;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onFinish;

  /// Shown on what is late or due today.
  final VoidCallback? onLater;

  const TodoTile(this.state, {super.key, required this.selected, required this.onTap, this.onFinish, this.onLater});

  @override
  Widget build(BuildContext context) {
    final s = state, i = s.item;
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final color = kindColor(context, s.kind);
    final over = s.over;
    final when = s.finished
        ? todoDay(i.finishedOn!, s.today)
        : s.dropped
        ? billsWords.droppedDay(dayWord(i.droppedOn!, s.today))
        : i.dueOn == null
        ? null
        : [todoDay(i.dueOn!, s.today), if (i.dueTime != null) todoTime(i.dueTime!)].join(texts.comma);
    final who = s.person == null ? null : switch (s.kind) { TodoKind.collect => billsWords.rowFrom(s.person!.name), TodoKind.pay => billsWords.rowTo(s.person!.name), _ => s.person!.name };
    final money = s.isOpen ? s.left : s.paid;

    return Material(
      color: selected ? color.withValues(alpha: 0.1) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 12, 6),
          child: Row(
            children: [
              TodoCircle(s, onTap: onFinish),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(kindIcon(s.kind), size: 16, color: s.isOpen ? color : cash.muted, semanticLabel: s.kind.label),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            i.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: s.dropped ? cash.muted : null,
                              decoration: s.dropped ? TextDecoration.lineThrough : null,
                            ),
                          ),
                        ),
                        if (i.important && s.isOpen) ...[
                          const SizedBox(width: 4),
                          Icon(Icons.priority_high_rounded, size: 16, color: warnColor(context), semanticLabel: billsWords.important),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        children: [
                          for (final (n, part) in [
                            if (when != null) (when, s.isLate ? cash.outText : null),
                            if (who != null) (who, null),
                            if (s.isOpen && s.steps.isNotEmpty) (billsWords.rowSteps(s.stepsDone, s.steps.length), null),
                            if (s.isOpen && i.repeats != TodoRepeat.never) (billsWords.rowRepeats(i.repeats.name), null),
                          ].indexed) ...[
                            if (n > 0) const TextSpan(text: '  ·  '),
                            TextSpan(text: part.$1, style: part.$2 == null ? null : TextStyle(color: part.$2, fontWeight: FontWeight.w600)),
                          ],
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall?.copyWith(color: cash.muted),
                    ),
                  ],
                ),
              ),
              if (money > 0 || s.planned != null) ...[
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(veiled(context, Fmt.money(s.dropped ? s.planned ?? 0 : money)), style: moneyStyle(t.titleSmall, color: s.isOpen ? color : cash.muted)),
                    if (s.isOpen && s.paid > 0)
                      Text(billsWords.rowOf(veiled(context, Fmt.money(s.planned ?? 0))), style: t.labelSmall?.copyWith(color: cash.muted))
                    else if (over != null && over != 0)
                      Text(overText(context, s), style: t.labelSmall?.copyWith(color: overColor(context, s))),
                  ],
                ),
              ],
              if (onLater != null)
                IconButton(
                  tooltip: texts.later,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(laterIcon, color: cash.muted, size: 20),
                  onPressed: onLater,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "1,200 over" or "500 under" the plan.
String overText(BuildContext context, TodoState s) {
  final over = s.over ?? 0;
  return over == 0 ? billsWords.asPlanned : (over > 0 ? billsWords.over(veiled(context, Fmt.money(over))) : billsWords.under(veiled(context, Fmt.money(-over))));
}

/// More than planned is good when it was collected, and bad when it was spent.
Color overColor(BuildContext context, TodoState s) {
  final over = s.over ?? 0;
  if (over == 0 || s.kind == TodoKind.other) return context.cash.muted;
  return (over > 0) == (s.kind == TodoKind.collect) ? context.cash.inText : context.cash.outText;
}

const _evening = 18 * 60;

/// Where "Later" can put it: the day, and the time when that changes too. Not this evening when it is set for later than that today.
List<(String, DateTime, int?)> laterChoices(TodoItem i, DateTime now) => [
  if (now.hour < 18 && !(i.dueOn == dayOf(now) && (i.dueTime ?? 0) >= _evening)) (billsWords.thisEvening, dayOf(now), _evening),
  (texts.tomorrow, dayAfter(now, 1), null),
  (billsWords.nextWeek, dayAfter(now, 7), null),
];

/// To [day], at [time] or the time it has.
Future<void> putOffTo(BuildContext context, TodoState s, DateTime day, int? time) async {
  final c = context.read<TodoController>();
  final wasDay = s.item.dueOn, wasTime = s.item.dueTime;
  final at = time ?? wasTime;
  if (!await todoTry(context, () => c.move(s.id, day, at)) || !context.mounted) return;
  toastUndo(context, billsWords.putOffDone(s.item.title, at == null ? dayWord(day, s.today) : texts.dayAndTime(dayWord(day, s.today), todoTime(at))), () => c.move(s.id, wasDay, wasTime));
}

Future<void> putOffToAnother(BuildContext context, TodoState s) async {
  final today = dayOf(DateTime.now());
  final from = s.item.dueOn;
  final d = await showDatePicker(
    context: context,
    helpText: billsWords.putOffTo,
    initialDate: from != null && from.isAfter(today) ? from : dayAfter(today, 1),
    firstDate: today,
    lastDate: DateTime(today.year + 20),
  );
  if (d != null && context.mounted) await putOffTo(context, s, d, null);
}

/// From a row of the list; the page of the thing itself has these as buttons.
Future<void> showLater(BuildContext context, TodoState s) async {
  final picked = await showModalBottomSheet<(DateTime, int?)?>(
    context: context,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 480),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(billsWords.putOff(s.item.title), maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: s.item.repeats == TodoRepeat.never ? null : Text(billsWords.onlyThisOne),
          ),
          for (final (label, day, time) in laterChoices(s.item, DateTime.now()))
            ListTile(
              leading: Icon(time == null ? Icons.event_outlined : Icons.nights_stay_outlined),
              title: Text(label),
              trailing: Text(time == null ? Fmt.day(day) : todoTime(time), style: Theme.of(ctx).textTheme.bodySmall),
              onTap: () => Navigator.pop(ctx, (day, time)),
            ),
          ListTile(
            leading: const Icon(Icons.edit_calendar_outlined),
            title: Text(billsWords.anotherDay),
            onTap: () => Navigator.pop(ctx, (DateTime(0), null)),
          ),
        ],
      ),
    ),
  );
  if (picked == null || !context.mounted) return;
  if (picked.$1.year == 0) return putOffToAnother(context, s);
  await putOffTo(context, s, picked.$1, picked.$2);
}
