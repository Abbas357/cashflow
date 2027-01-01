import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../l10n/savings_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/notifier.dart';
import '../../data/models/models.dart';
import '../../state/savings_controller.dart';
import '../../state/settings_controller.dart';
import '../../state/todo.dart' show todoTime;
import '../debt/debt_widgets.dart' show DebtButton;
import '../entry/calculator_sheet.dart';
import '../guide/spot.dart';
import '../widgets/common.dart';
import 'savings_widgets.dart';

Future<void> openGoalForm(BuildContext context, {SavingsGoal? goal}) {
  final savings = context.read<SavingsController>();
  return openAdaptive<void>(
    context,
    ChangeNotifierProvider.value(
      value: savings,
      child: GoalFormPage(goal: goal),
    ),
    height: 860,
  );
}

List<(String, String, int)> get _starts => [
  (savingsWords.startPhone, 'phone', 0xFF2563EB),
  (savingsWords.startHajj, 'hajj', 0xFF0F766E),
  (savingsWords.startWedding, 'wedding', 0xFFDB2777),
  (savingsWords.startEmergency, 'emergency', 0xFFDC2626),
  (savingsWords.startHome, 'home', 0xFFEA580C),
  (savingsWords.startCar, 'car', 0xFF7C3AED),
  (savingsWords.startEducation, 'education', 0xFF0891B2),
  (savingsWords.startTravel, 'travel', 0xFF65A30D),
];

class GoalFormPage extends StatefulWidget {
  final SavingsGoal? goal;

  const GoalFormPage({super.key, this.goal});

  @override
  State<GoalFormPage> createState() => _GoalFormPageState();
}

class _GoalFormPageState extends State<GoalFormPage> {
  late final SavingsGoal? _old = widget.goal;
  late final _name = TextEditingController(text: _old?.name ?? '');
  late final _target = TextEditingController(text: _old == null ? '' : _plain(_old.target));
  late DateTime? _by = _old?.targetOn;
  late String _icon = _old?.icon ?? 'savings';
  late int _color;
  late RemindEvery _remind = _old?.remind ?? RemindEvery.none;
  late int _remindDay = _old?.remindDay ?? 1;
  String? _nameError, _targetError, _dateError;
  bool _saving = false;

  bool get _editing => _old != null;

  static String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void initState() {
    super.initState();
    final count = context.read<SavingsController>().book.goals.length;
    _color = _old?.color ?? categoryColors[count % categoryColors.length];
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  void _start((String, String, int) s) {
    final (name, icon, color) = s;
    setState(() {
      _name.text = name;
      _icon = icon;
      _color = color;
      _nameError = null;
    });
  }

  DateTime _after({int months = 0}) => addMonths(dayOf(DateTime.now()), months);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      helpText: savingsWords.formReachBy,
      initialDate: _by != null && _by!.isAfter(now) ? _by! : _after(months: 6),
      firstDate: dayAfter(now, 1),
      lastDate: DateTime(now.year + 50),
    );
    if (d != null) {
      setState(() {
        _by = dayOf(d);
        _dateError = null;
      });
    }
  }

  Future<void> _calculator() async {
    final v = await showCalculator(context, initial: _target.text);
    if (v != null) {
      _target.text = _plain(double.parse(v.toStringAsFixed(2)));
      setState(() => _targetError = null);
    }
  }

  Future<void> _save() async {
    final savings = context.read<SavingsController>();
    final settings = context.read<SettingsController>();
    final name = _name.text.trim();
    final v = evaluateExpression(_target.text);
    final target = v == null ? 0.0 : double.parse(v.toStringAsFixed(2));
    final today = dayOf(DateTime.now());
    final dateMoved = _by != null && _by != _old?.targetOn;
    setState(() {
      _nameError = name.isEmpty ? texts.nameMissing : null;
      _targetError = target <= 0 ? texts.amountAboveZero : null;
      _dateError = dateMoved && !_by!.isAfter(today) ? texts.dayAfterToday : null;
    });
    if (_nameError != null || _targetError != null || _dateError != null) return;

    setState(() => _saving = true);
    try {
      final old = _old;
      if (old == null) {
        await savings.addGoal(
          SavingsGoal(
            id: '',
            accountId: savings.accountId,
            name: name,
            target: target,
            targetOn: _by,
            icon: _icon,
            color: _color,
            remind: _remind,
            remindDay: _remindDay,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
      } else {
        await savings.updateGoal(
          old.copyWith(
            name: name,
            target: target,
            targetOn: _by,
            clearTargetOn: _by == null,
            icon: _icon,
            color: _color,
            remind: _remind,
            remindDay: _remindDay,
          ),
        );
      }
      // Asked here, after a tap, which is when a browser shows its question.
      if (_remind != RemindEvery.none && settings.remindMe) unawaited(Notifier.requestPermission());
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final savings = context.read<SavingsController>();
    final n = savings.goal(_old!.id)?.entries.length ?? 0;
    final ok = await confirm(
      context,
      title: texts.deleteTitle(_old.name),
      message: n == 0
          ? savingsWords.goalDeleteText
          : savingsWords.goalDeleteLines(n),
    );
    if (!ok || !mounted) return;
    await savings.deleteGoal(_old);
    if (mounted) Navigator.pop(context);
  }

  String? _planHelp() {
    final target = evaluateExpression(_target.text);
    final by = _by;
    if (target == null || target <= 0 || by == null) return null;
    final saved = _old == null ? 0.0 : (context.read<SavingsController>().goal(_old.id)?.saved ?? 0);
    final left = target - saved;
    final months = savingMonths(DateTime.now(), by);
    if (left <= 0) return savingsWords.formAlreadyReached;
    if (months == 0) return null;
    return months == 1
        ? savingsWords.formSaveBy(Fmt.money(left), Fmt.dayShort(by))
        : savingsWords.formSaveMonthly(Fmt.money(wholeUp(left / months)), months);
  }

  @override
  Widget build(BuildContext context) {
    final savings = context.watch<SavingsController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final scheme = Theme.of(context).colorScheme;
    final side = context.isPhone ? 16.0 : 24.0;
    final target = evaluateExpression(_target.text);
    final sum = _target.text.contains(RegExp(r'[+\-*/×÷−]')) && target != null ? '= ${Fmt.number(target)}' : null;
    final plan = _planHelp();

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text, style: t.labelLarge),
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_editing ? savingsWords.goalEdit : savingsWords.goalNew),
            Text(savings.ledger.current?.name ?? '', style: t.labelSmall),
          ],
        ),
        actions: [
          if (_editing && savings.canEdit)
            IconButton(
              tooltip: savingsWords.goalDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              color: AppTheme.errorColor,
              onPressed: _delete,
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 16),
        children: [
          if (!_editing) ...[
            Text(savingsWords.formSavingFor, style: t.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in _starts)
                  ChoiceChip(
                    avatar: Icon(goalIcon(s.$2), size: 18),
                    label: Text(s.$1),
                    selected: _name.text.trim() == s.$1,
                    showCheckmark: false,
                    onSelected: (_) => _start(s),
                  ),
              ],
            ),
            const SizedBox(height: 18),
          ],
          Spot(
            'name',
            child: TextField(
              controller: _name,
              autofocus: !_editing,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 60,
              decoration: InputDecoration(
                labelText: savingsWords.formName,
                hintText: savingsWords.formNameHint,
                errorText: _nameError,
                counterText: '',
              ),
              onChanged: (_) => setState(() => _nameError = null),
            ),
          ),
          const SizedBox(height: 16),
          Spot(
            'target',
            child: TextField(
              controller: _target,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/×÷−]'))],
              style: moneyStyle(t.headlineSmall),
              onChanged: (_) => setState(() => _targetError = null),
              decoration: InputDecoration(
                labelText: savingsWords.formTarget,
                prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
                errorText: _targetError,
                helperText: sum,
                suffixIcon: IconButton(
                  tooltip: texts.calculator,
                  icon: const Icon(Icons.calculate_outlined),
                  onPressed: _calculator,
                ),
              ),
            ),
          ),
          label(savingsWords.formReachByOptional),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (text, months) in [(texts.months6, 6), (savingsWords.formOneYear, 12), (savingsWords.formTwoYears, 24)])
                ChoiceChip(
                  label: Text(text),
                  selected: _by == _after(months: months),
                  showCheckmark: false,
                  onSelected: (on) => setState(() {
                    _by = on ? _after(months: months) : null;
                    _dateError = null;
                  }),
                ),
              InputChip(
                avatar: const Icon(Icons.event_rounded, size: 18),
                label: Text(_by == null ? texts.datePick : Fmt.dayShort(_by!)),
                selected: _by != null,
                showCheckmark: false,
                onPressed: _pickDate,
                onDeleted: _by == null ? null : () => setState(() => _by = null),
                deleteButtonTooltipMessage: savingsWords.noDate,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _dateError ?? plan ?? (_by == null ? savingsWords.formNoDateText : savingsWords.formNoTargetText),
            style: t.bodySmall?.copyWith(
              color: _dateError != null ? scheme.error : (plan != null ? c.inText : null),
              fontWeight: plan != null && _dateError == null ? FontWeight.w600 : null,
            ),
          ),
          label(savingsWords.formPicture),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(key: code, value: (icon, name)) in goalIcons.entries)
                Tooltip(
                  message: name,
                  child: InkWell(
                    onTap: () => setState(() => _icon = code),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: code == _icon ? tint(context, _color) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: code == _icon ? tint(context, _color) : c.hairline),
                      ),
                      child: Icon(icon, size: 22, color: code == _icon ? Colors.white : c.muted),
                    ),
                  ),
                ),
            ],
          ),
          label(texts.colour),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final color in categoryColors)
                Semantics(
                  selected: color == _color,
                  button: true,
                  child: InkWell(
                    onTap: () => setState(() => _color = color),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: tint(context, color),
                        shape: BoxShape.circle,
                        border: Border.all(color: color == _color ? scheme.onSurface : Colors.transparent, width: 2),
                      ),
                      child: color == _color ? const Icon(Icons.check_rounded, size: 18, color: Colors.white) : null,
                    ),
                  ),
                ),
            ],
          ),
          label(savingsWords.formRemind),
          SegmentedButton<RemindEvery>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: RemindEvery.none, label: Text(savingsWords.formRemindNo)),
              ButtonSegment(value: RemindEvery.weekly, label: Text(savingsWords.formRemindWeekly)),
              ButtonSegment(value: RemindEvery.monthly, label: Text(savingsWords.formRemindMonthly)),
            ],
            selected: {_remind},
            onSelectionChanged: (s) => setState(() {
              _remind = s.first;
              if (_remind == RemindEvery.weekly && _remindDay > 7) _remindDay = 1;
            }),
          ),
          if (_remind == RemindEvery.weekly) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var d = 1; d <= 7; d++)
                  ChoiceChip(
                    label: Text(Fmt.weekdayShort(d)),
                    tooltip: Fmt.weekday(d),
                    selected: _remindDay == d,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _remindDay = d),
                  ),
              ],
            ),
          ],
          if (_remind == RemindEvery.monthly) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _remindDay.clamp(1, 31),
              decoration: InputDecoration(labelText: savingsWords.formRemindOn, prefixIcon: const Icon(Icons.event_repeat_rounded)),
              items: [
                for (var d = 1; d <= 31; d++) DropdownMenuItem(value: d, child: Text(savingsWords.formDayOfMonth('$d'))),
              ],
              onChanged: (d) => setState(() => _remindDay = d ?? 1),
            ),
          ],
          if (_remind != RemindEvery.none) ...[
            const SizedBox(height: 6),
            Text(
              [
                savingsWords.formRemindText(remindLabel(_remind, _remindDay), todoTime(context.read<SettingsController>().reminderHours.rest)),
                if (_remind == RemindEvery.monthly && _remindDay > 28) savingsWords.formRemindShort,
              ].join(' '),
              style: t.bodySmall,
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: Spot(
            'save',
            child: DebtButton(
              label: _editing ? texts.saveChanges : savingsWords.formCreate,
              icon: _editing ? Icons.check_rounded : Icons.flag_outlined,
              color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF0E8A50) : AppTheme.brandColor,
              onTap: _saving || !savings.canEdit ? null : _save,
            ),
          ),
        ),
      ),
    );
  }
}
