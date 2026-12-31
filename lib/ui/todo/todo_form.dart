import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/days.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/bills_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/contact_picker.dart';
import '../../services/notifier.dart';
import '../../state/settings_controller.dart';
import '../../state/todo_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../guide/spot.dart';
import '../people/person_fields.dart';
import '../widgets/common.dart';
import 'todo_widgets.dart';

/// Returns the id of what was saved.
Future<String?> openTodoForm(BuildContext context, {TodoState? edit, TodoKind kind = TodoKind.buy}) {
  final c = context.read<TodoController>();
  return openAdaptive<String>(
    context,
    ChangeNotifierProvider.value(value: c, child: _TodoForm(edit: edit, kind: kind)),
    height: 780,
  );
}

class _StepRow {
  final String? id;
  final TextEditingController title;
  final TextEditingController amount;
  final focus = FocusNode();
  String? titleError, amountError;

  _StepRow({this.id, String title = '', double? amount})
    : title = TextEditingController(text: title),
      amount = TextEditingController(text: amount == null ? '' : plainMoney(amount));

  void dispose() {
    title.dispose();
    amount.dispose();
    focus.dispose();
  }
}

class _TodoForm extends StatefulWidget {
  final TodoState? edit;
  final TodoKind kind;

  const _TodoForm({this.edit, required this.kind});

  @override
  State<_TodoForm> createState() => _TodoFormState();
}

class _TodoFormState extends State<_TodoForm> {
  late final TodoItem? _old = widget.edit?.item;
  late TodoKind _kind = _old?.kind ?? widget.kind;
  late final _title = TextEditingController(text: _old?.title ?? '');
  late final _amount = TextEditingController(text: _old?.amount == null ? '' : plainMoney(_old!.amount!));
  late final _name = TextEditingController(text: widget.edit?.person?.name ?? '');
  late final _phone = TextEditingController(text: widget.edit?.person?.phone ?? '');
  late final _note = TextEditingController(text: _old?.note ?? '');
  late Person? _person = widget.edit?.person;
  late DateTime? _due = _old?.dueOn;
  late int? _time = _old?.dueTime;
  late bool _important = _old?.important ?? false;
  late TodoRepeat _repeats = _old?.repeats ?? TodoRepeat.never;
  late bool _remind = _old?.remind ?? true;
  late int _before = _old?.remindBefore ?? 0;
  late final List<_StepRow> _steps = [
    for (final s in widget.edit?.steps ?? const <TodoStep>[]) _StepRow(id: s.id, title: s.title, amount: s.amount),
  ];
  final _nameFocus = FocusNode();
  String? _titleError, _amountError;
  bool _saving = false;

  /// Open at once when something under it is already filled in.
  late bool _more =
      _old != null &&
      (_steps.isNotEmpty ||
          _time != null ||
          _person != null ||
          _important ||
          _repeats != TodoRepeat.never ||
          !_remind ||
          _before > 0 ||
          _old.note.trim().isNotEmpty);

  TodoController get _c => context.read<TodoController>();

  @override
  void dispose() {
    for (final c in [_title, _amount, _name, _phone, _note]) {
      c.dispose();
    }
    for (final s in _steps) {
      s.dispose();
    }
    _nameFocus.dispose();
    super.dispose();
  }

  /// The steps' total, when any has an amount: it stands in place of the amount.
  double? get _stepsTotal {
    final amounts = [for (final s in _steps) if (s.title.text.trim().isNotEmpty) typedMoney(s.amount) ?? 0];
    final cents = amounts.fold(0, (sum, a) => sum + (a * 100).round());
    return cents > 0 ? cents / 100 : null;
  }

  Person? _known(String name) {
    final q = name.trim().toLowerCase();
    return q.isEmpty ? null : _c.book.people.where((p) => p.name.trim().toLowerCase() == q).firstOrNull;
  }

  void _choose(Person p) => setState(() {
    _person = p;
    _name.text = p.name;
    _phone.text = p.phone;
  });

  void _typed(String name) {
    final known = _known(name);
    setState(() {
      if (known != null && known.id != _person?.id) {
        _person = known;
        _phone.text = known.phone;
      } else if (known == null && _person != null) {
        // The phone was theirs, not that of someone new.
        _person = null;
        _phone.clear();
      }
    });
  }

  Future<void> _contact() async {
    final picked = await ContactPicker.pick();
    if (picked == null || !mounted || picked.name.isEmpty) return;
    final name = picked.name.length > 100 ? picked.name.substring(0, 100) : picked.name;
    final known = _known(name);
    if (known != null) return _choose(known);
    setState(() {
      _person = null;
      _name.text = name;
      _phone.text = picked.phone;
    });
  }

  Future<void> _pickDay() async {
    final today = dayOf(DateTime.now());
    final d = await showDatePicker(
      context: context,
      initialDate: _due ?? today,
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year + 20),
    );
    if (d != null) setState(() => _due = dayOf(d));
  }

  Future<void> _pickTime() async {
    final now = TimeOfDay.now();
    final t = await showTimePicker(
      context: context,
      initialTime: _time == null ? TimeOfDay(hour: (now.hour + 1) % 24, minute: 0) : TimeOfDay(hour: _time! ~/ 60, minute: _time! % 60),
    );
    if (t == null) return;
    setState(() {
      _time = t.hour * 60 + t.minute;
      _due ??= dayOf(DateTime.now());
    });
  }

  void _addStep() {
    final row = _StepRow();
    setState(() => _steps.add(row));
    WidgetsBinding.instance.addPostFrameCallback((_) => row.focus.requestFocus());
  }

  bool get _badStep => _steps.any((s) => s.titleError != null || s.amountError != null);

  Future<void> _save() async {
    if (_saving) return;
    final total = _stepsTotal;
    final amount = typedMoney(_amount);
    setState(() {
      _titleError = _title.text.trim().isEmpty ? billsWords.todoTitleMissing : null;
      _amountError = total == null && _amount.text.trim().isNotEmpty && amount == null ? billsWords.todoNotAmount : null;
      for (final s in _steps) {
        final typed = s.amount.text.trim().isNotEmpty;
        s.titleError = typed && s.title.text.trim().isEmpty ? billsWords.todoTitleMissing : null;
        s.amountError = typed && typedMoney(s.amount) == null ? billsWords.todoStepNotAmount : null;
      }
      if (_badStep) _more = true;
    });
    if (_titleError != null || _amountError != null || _badStep) return;
    setState(() => _saving = true);
    String? id;
    await todoTry(context, () async {
      id = await _c.save(
        _old?.id,
        (
          kind: _kind,
          title: _title.text,
          amount: amount,
          personId: _person?.id,
          dueOn: _due,
          dueTime: _time,
          important: _important,
          note: _note.text,
          repeats: _repeats,
          remind: _remind,
          remindBefore: _before,
          steps: [for (final s in _steps) (id: s.id, title: s.title.text, amount: typedMoney(s.amount))],
          removed: {
            for (final was in widget.edit?.steps ?? const <TodoStep>[])
              if (!_steps.any((s) => s.id == was.id && s.title.text.trim().isNotEmpty)) was.id,
          },
        ),
        person: _person,
        name: _name.text,
        phone: _phone.text,
      );
    });
    if (!mounted) return;
    setState(() => _saving = false);
    if (id == null) return;
    // Asked here, after a tap, which is when a browser shows its question.
    if (_due != null && _remind && context.read<SettingsController>().remindMe) unawaited(Notifier.requestPermission());
    Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TodoController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    final color = kindColor(context, _kind);
    final today = dayOf(DateTime.now());
    final total = _stepsTotal;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text, style: t.labelLarge),
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(_old == null ? texts.add : texts.edit), Text(c.account?.name ?? '', style: t.labelSmall)],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in TodoKind.values)
                ChoiceChip(
                  avatar: Icon(kindIcon(k), size: 18, color: kindColor(context, k)),
                  label: Text(k.label),
                  selected: k == _kind,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _kind = k),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Spot(
            'title',
            child: TextField(
              controller: _title,
              autofocus: _old == null,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _titleError == null ? null : setState(() => _titleError = null),
              decoration: InputDecoration(
                labelText: billsWords.todoTitle,
                hintText: switch (_kind) {
                  TodoKind.buy => billsWords.todoHintBuy,
                  TodoKind.collect => billsWords.todoHintCollect,
                  TodoKind.pay => billsWords.todoHintPay,
                  TodoKind.other => billsWords.todoHintOther,
                },
                counterText: '',
                errorText: _titleError,
                prefixIcon: Icon(kindIcon(_kind), color: color),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (total == null)
            Spot(
              'amount',
              child: TodoMoneyField(
                _amount,
                billsWords.todoAmount,
                color: color,
                error: _amountError,
                helper: _kind == TodoKind.other ? billsWords.todoOtherHelp : billsWords.todoAmountHelp,
                onChanged: () => setState(() => _amountError = null),
                onSubmitted: () => Spot.guiding ? null : _save(),
              ),
            )
          else
            InputDecorator(
              decoration: InputDecoration(labelText: texts.amount, helperText: billsWords.todoStepsHelp),
              child: Text(Fmt.money(total), style: moneyStyle(t.titleLarge, color: color)),
            ),
          heading(billsWords.todoWhen),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, day) in [(texts.today, today), (texts.tomorrow, dayAfter(today, 1)), (billsWords.nextWeek, dayAfter(today, 7))])
                ChoiceChip(
                  label: Text(label),
                  selected: _due == day,
                  showCheckmark: false,
                  onSelected: (on) => setState(() => _setDay(on ? day : null)),
                ),
              InputChip(
                avatar: const Icon(Icons.event_rounded, size: 18),
                label: Text(_due == null ? billsWords.todoPickDay : Fmt.day(_due!)),
                selected: _due != null,
                showCheckmark: false,
                onPressed: _pickDay,
                onDeleted: _due == null ? null : () => setState(() => _setDay(null)),
                deleteButtonTooltipMessage: billsWords.todoNoDay,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(_reminderText, style: t.bodySmall?.copyWith(color: cash.muted)),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _more = !_more),
              icon: Icon(_more ? Icons.expand_less_rounded : Icons.expand_more_rounded),
              label: Text(_more ? billsWords.todoLess : billsWords.todoMore),
            ),
          ),
          if (_more) ...[
            heading(texts.time),
            Align(
              alignment: Alignment.centerLeft,
              child: InputChip(
                avatar: const Icon(Icons.schedule_rounded, size: 18),
                label: Text(_time == null ? billsWords.todoSetTime : todoTime(_time!)),
                selected: _time != null,
                showCheckmark: false,
                onPressed: _pickTime,
                onDeleted: _time == null ? null : () => setState(() => _time = null),
                deleteButtonTooltipMessage: billsWords.todoNoTime,
              ),
            ),
            heading(billsWords.remindMe),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, on, pick) in [
                  (billsWords.todoRemindNever, !_remind, () => _remind = false),
                  (billsWords.remindOn, _remind && _before == 0, () => _setBefore(0)),
                  (billsWords.todoRemindBefore, _remind && _before == 1, () => _setBefore(1)),
                  (billsWords.todoRemindDays, _remind && _before > 1, () => _setBefore(_before > 1 ? _before : 3)),
                ])
                  ChoiceChip(label: Text(label), selected: on, showCheckmark: false, onSelected: (_) => setState(pick)),
              ],
            ),
            if (_remind && _before > 1)
              Row(
                children: [
                  IconButton(
                    tooltip: billsWords.todoDaysLess,
                    onPressed: _before > 2 ? () => setState(() => _before--) : null,
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  Text(billsWords.remindDays(_before), style: t.titleSmall),
                  IconButton(
                    tooltip: billsWords.todoDaysMore,
                    onPressed: _before < 90 ? () => setState(() => _before++) : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
            heading(switch (_kind) {
              TodoKind.collect => billsWords.todoWhoCollect,
              TodoKind.pay => billsWords.todoWhoPay,
              _ => texts.person,
            }),
            PersonNameField(
              controller: _name,
              focusNode: _nameFocus,
              people: c.book.people,
              onPicked: _choose,
              onChanged: _typed,
              onContacts: _contact,
            ),
            if (_name.text.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                maxLength: 30,
                decoration: InputDecoration(labelText: texts.phoneOptional, counterText: '', prefixIcon: const Icon(Icons.phone_outlined)),
              ),
            ],
            heading(billsWords.steps),
            for (final (i, s) in _steps.indexed)
              Padding(
                key: ObjectKey(s),
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: s.title,
                        focusNode: s.focus,
                        maxLength: 120,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() => s.titleError = null),
                        decoration: InputDecoration(labelText: billsWords.todoStep(i + 1), counterText: '', errorText: s.titleError, isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: s.amount,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: moneyTyping,
                        onChanged: (_) => setState(() => s.amountError = null),
                        onSubmitted: (_) => _addStep(),
                        decoration: InputDecoration(labelText: texts.amount, errorText: s.amountError, isDense: true),
                      ),
                    ),
                    IconButton(
                      tooltip: billsWords.todoStepRemove,
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () {
                        setState(() => _steps.remove(s));
                        WidgetsBinding.instance.addPostFrameCallback((_) => s.dispose());
                      },
                    ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(onPressed: _addStep, icon: const Icon(Icons.add_rounded, size: 18), label: Text(billsWords.todoStepAdd)),
            ),
            heading(texts.repeat),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in TodoRepeat.values)
                  ChoiceChip(
                    label: Text(r.label),
                    selected: r == _repeats,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _repeats = r;
                      if (r != TodoRepeat.never) _due ??= today;
                    }),
                  ),
              ],
            ),
            if (_repeats != TodoRepeat.never)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(billsWords.todoRepeatHelp, style: t.bodySmall?.copyWith(color: cash.muted)),
              ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(Icons.priority_high_rounded, color: _important ? warnColor(context) : cash.muted),
              title: Text(billsWords.important),
              subtitle: Text(billsWords.todoImportantText),
              value: _important,
              onChanged: (v) => setState(() => _important = v),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              minLines: 1,
              maxLines: 5,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: billsWords.noteOptional, counterText: '', prefixIcon: const Icon(Icons.notes_rounded)),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: Spot(
            'save',
            child: DebtButton(label: texts.save, icon: finishIcon, color: todoColors(context).add, onTap: _saving ? null : _save),
          ),
        ),
      ),
    );
  }

  void _setDay(DateTime? day) {
    _due = day;
    if (day == null) {
      _time = null;
      _repeats = TodoRepeat.never;
    }
  }

  void _setBefore(int days) {
    _remind = true;
    _before = days;
  }

  String get _reminderText {
    if (_due == null) return billsWords.todoNoDayText;
    if (!_remind) return billsWords.noReminder;
    return [
      _time == null
          ? billsWords.todoRemindMorning(_before)
          : billsWords.todoRemindAt(_before, todoTime(_time!)),
      if (kIsWeb) billsWords.todoRemindWeb,
    ].join(' ');
  }
}
