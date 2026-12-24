import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/days.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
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
      _titleError = _title.text.trim().isEmpty ? 'Type what it is' : null;
      _amountError = total == null && _amount.text.trim().isNotEmpty && amount == null ? 'This is not an amount' : null;
      for (final s in _steps) {
        final typed = s.amount.text.trim().isNotEmpty;
        s.titleError = typed && s.title.text.trim().isEmpty ? 'Type what it is' : null;
        s.amountError = typed && typedMoney(s.amount) == null ? 'Not an amount' : null;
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
          children: [Text(_old == null ? 'Add' : 'Edit'), Text(c.account?.name ?? '', style: t.labelSmall)],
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
                labelText: 'What is it?',
                hintText: switch (_kind) {
                  TodoKind.buy => 'School shoes',
                  TodoKind.collect => 'The rest of the money from Ali',
                  TodoKind.pay => 'The electrician',
                  TodoKind.other => 'Ask about the loan',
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
                'Amount (optional)',
                color: color,
                error: _amountError,
                helper: _kind == TodoKind.other ? 'Not counted in the totals. Choose Buy, Collect or Pay for that.' : 'What you think it will be',
                onChanged: () => setState(() => _amountError = null),
                onSubmitted: () => Spot.guiding ? null : _save(),
              ),
            )
          else
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Amount', helperText: 'The total of the steps'),
              child: Text(Fmt.money(total), style: moneyStyle(t.titleLarge, color: color)),
            ),
          heading('When'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, day) in [('Today', today), ('Tomorrow', dayAfter(today, 1)), ('Next week', dayAfter(today, 7))])
                ChoiceChip(
                  label: Text(label),
                  selected: _due == day,
                  showCheckmark: false,
                  onSelected: (on) => setState(() => _setDay(on ? day : null)),
                ),
              InputChip(
                avatar: const Icon(Icons.event_rounded, size: 18),
                label: Text(_due == null ? 'Pick a day' : Fmt.day(_due!)),
                selected: _due != null,
                showCheckmark: false,
                onPressed: _pickDay,
                onDeleted: _due == null ? null : () => setState(() => _setDay(null)),
                deleteButtonTooltipMessage: 'No day',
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
              label: Text(_more ? 'Less' : 'More: time, person, steps, repeat'),
            ),
          ),
          if (_more) ...[
            heading('Time'),
            Align(
              alignment: Alignment.centerLeft,
              child: InputChip(
                avatar: const Icon(Icons.schedule_rounded, size: 18),
                label: Text(_time == null ? 'Set a time' : todoTime(_time!)),
                selected: _time != null,
                showCheckmark: false,
                onPressed: _pickTime,
                onDeleted: _time == null ? null : () => setState(() => _time = null),
                deleteButtonTooltipMessage: 'No time',
              ),
            ),
            heading('Remind me'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, on, pick) in [
                  ('Not at all', !_remind, () => _remind = false),
                  ('On the day', _remind && _before == 0, () => _setBefore(0)),
                  ('Also the day before', _remind && _before == 1, () => _setBefore(1)),
                  ('Also days before', _remind && _before > 1, () => _setBefore(_before > 1 ? _before : 3)),
                ])
                  ChoiceChip(label: Text(label), selected: on, showCheckmark: false, onSelected: (_) => setState(pick)),
              ],
            ),
            if (_remind && _before > 1)
              Row(
                children: [
                  IconButton(
                    tooltip: 'Fewer days',
                    onPressed: _before > 2 ? () => setState(() => _before--) : null,
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  Text('$_before days before', style: t.titleSmall),
                  IconButton(
                    tooltip: 'More days',
                    onPressed: _before < 90 ? () => setState(() => _before++) : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
            heading(switch (_kind) {
              TodoKind.collect => 'Who to collect from',
              TodoKind.pay => 'Who to pay',
              _ => 'Person',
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
                decoration: const InputDecoration(labelText: 'Phone (optional)', counterText: '', prefixIcon: Icon(Icons.phone_outlined)),
              ),
            ],
            heading('Steps'),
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
                        decoration: InputDecoration(labelText: 'Step ${i + 1}', counterText: '', errorText: s.titleError, isDense: true),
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
                        decoration: InputDecoration(labelText: 'Amount', errorText: s.amountError, isDense: true),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove this step',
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
              child: OutlinedButton.icon(onPressed: _addStep, icon: const Icon(Icons.add_rounded, size: 18), label: const Text('Add a step')),
            ),
            heading('Repeat'),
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
                child: Text('Finishing it makes the next one.', style: t.bodySmall?.copyWith(color: cash.muted)),
              ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(Icons.priority_high_rounded, color: _important ? warnColor(context) : cash.muted),
              title: const Text('Important'),
              subtitle: const Text('Comes first on its day'),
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
              decoration: const InputDecoration(labelText: 'Note (optional)', counterText: '', prefixIcon: Icon(Icons.notes_rounded)),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: Spot(
            'save',
            child: DebtButton(label: 'Save', icon: finishIcon, color: todoColors(context).add, onTap: _saving ? null : _save),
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
    if (_due == null) return 'With no day it waits under Some day and does not remind.';
    if (!_remind) return 'It does not remind.';
    final at = _time == null ? 'on the morning of that day' : 'at ${todoTime(_time!)} on that day';
    final before = switch (_before) { 0 => '', 1 => ', and the day before', final n => ', and $n days before' };
    return 'Reminds you $at$before.${kIsWeb ? ' On the web only while this page is open.' : ''}';
  }
}
