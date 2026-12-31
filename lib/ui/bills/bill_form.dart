import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/bills_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/bills_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../entry/calculator_sheet.dart';
import '../guide/spot.dart';
import '../widgets/common.dart';
import 'bills_widgets.dart';

/// Returns the id of a bill that was added.
Future<String?> openBillForm(BuildContext context, {BillState? bill}) async {
  final bills = context.read<BillsController>();
  if (bill?.bill.newerEvery != null) {
    toast(context, billsWords.billNewer);
    return null;
  }
  return openAdaptive<String>(
    context,
    ChangeNotifierProvider.value(
      value: bills,
      child: BillFormPage(billId: bill?.bill.id),
    ),
    height: 880,
  );
}

enum _Repeat {
  weekly,
  monthly,
  months,
  yearly,
  once;

  static _Repeat of(Bill b) => switch (b.every) {
    BillEvery.weekly => weekly,
    BillEvery.monthly => b.everyN == 1 ? monthly : months,
    BillEvery.yearly => yearly,
    BillEvery.once => once,
  };

  BillEvery get every => switch (this) {
    weekly => BillEvery.weekly,
    monthly || months => BillEvery.monthly,
    yearly => BillEvery.yearly,
    once => BillEvery.once,
  };

  bool get byMonth => this == monthly || this == months;

  bool get byDay => byMonth || this == yearly;

  String get label => switch (this) {
    _Repeat.weekly => texts.periodWeekly,
    _Repeat.monthly => texts.periodMonthly,
    _Repeat.months => billsWords.repeatMonths,
    _Repeat.yearly => texts.periodYearly,
    _Repeat.once => billsWords.once,
  };
}

List<(String, String, bool)> get _starts => [
  (billsWords.electricity, 'electricity', true),
  (billsWords.gas, 'gas', true),
  (billsWords.water, 'water', false),
  (billsWords.internet, 'internet', false),
  (billsWords.mobile, 'phone', false),
  (billsWords.rent, 'rent', false),
  ('Netflix', 'streaming', false),
  (billsWords.schoolFees, 'education', false),
  (billsWords.gym, 'fitness', false),
];

const _remindChoices = [0, 1, 2, 3, 5, 7];

class BillFormPage extends StatefulWidget {
  final String? billId;

  const BillFormPage({super.key, this.billId});

  @override
  State<BillFormPage> createState() => _BillFormPageState();
}

class _BillFormPageState extends State<BillFormPage> {
  late final BillState? _old = widget.billId == null ? null : context.read<BillsController>().bill(widget.billId!);
  late final _name = TextEditingController(text: _old?.bill.name ?? '');
  late final _amount = TextEditingController(
    text: _old == null || _old.bill.amount < 0.005 ? '' : _plain(_old.bill.amount),
  );
  late final _note = TextEditingController(text: _old?.bill.note ?? '');
  late bool _varies = _old?.bill.varies ?? false;
  late _Repeat _repeat = _old == null ? _Repeat.monthly : _Repeat.of(_old.bill);
  late int _everyN = _old != null && _old.bill.everyN > 1 ? _old.bill.everyN : 3;
  late DateTime _date = _old == null ? dayOf(DateTime.now()) : (_old.nextDue ?? _old.bill.startsOn);
  // The day of the month, kept apart from the date so a bill due on the 31st stays so while its next due day is the 30th.
  late int _dueDay = _old != null && _Repeat.of(_old.bill).byDay ? _old.bill.dueDay : _date.day;
  late int _remindDays = _old?.bill.remindDays ?? 3;
  late String _category = _old?.bill.category ?? '';
  String? _nameError, _amountError;
  bool _saving = false;

  bool get _editing => _old != null;

  static String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  static int _lastDay(DateTime d) => DateTime(d.year, d.month + 1, 0).day;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _start((String, String, bool) s) => setState(() {
    _name.text = s.$1;
    _category = s.$2;
    _varies = s.$3;
    _nameError = null;
  });

  Future<void> _calculator() async {
    final v = await showCalculator(context, initial: _amount.text);
    if (v != null) {
      _amount.text = _plain(double.parse(v.toStringAsFixed(2)));
      setState(() => _amountError = null);
    }
  }

  /// A new schedule can only start after what is already paid.
  DateTime get _earliest {
    final last = _old?.lastSettled;
    return last == null ? DateTime(2000) : dayAfter(last, 1);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = _earliest;
    final d = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(first) ? first : _date,
      firstDate: first,
      lastDate: DateTime([now, _date, first].reduce((a, b) => a.isAfter(b) ? a : b).year + 5),
    );
    if (d == null) return;
    setState(() {
      _date = d;
      _dueDay = d.day;
    });
  }

  Bill _draft() {
    final now = DateTime.now();
    return Bill(
      id: _old?.bill.id ?? '',
      accountId: context.read<BillsController>().accountId,
      name: _name.text,
      every: _repeat.every,
      everyN: _repeat == _Repeat.months ? _everyN : 1,
      startsOn: _date,
      dueDay: _repeat.byDay ? _dueDay : _date.day,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    final bills = context.read<BillsController>();
    final v = evaluateExpression(_amount.text);
    final amount = v == null ? 0.0 : double.parse(v.toStringAsFixed(2));
    setState(() {
      _nameError = _name.text.trim().isEmpty ? billsWords.billNameMissing : null;
      _amountError = v == null && _amount.text.trim().isNotEmpty
          ? billsWords.billNotNumber
          : amount < 0
          ? billsWords.billBelowZero
          : !_varies && amount <= 0
          ? billsWords.billAmountMissing
          : null;
    });
    if (_nameError != null || _amountError != null) return;
    setState(() => _saving = true);
    try {
      String? added;
      final draft = _draft();
      final old = _old;
      if (old == null) {
        final bill = await bills.addBill(
          Bill(
            id: '',
            accountId: draft.accountId,
            name: _name.text.trim(),
            amount: amount,
            varies: _varies,
            every: draft.every,
            everyN: draft.everyN,
            startsOn: draft.startsOn,
            dueDay: draft.dueDay,
            remindDays: _remindDays,
            category: _category,
            note: _note.text,
            createdAt: draft.createdAt,
            updatedAt: draft.updatedAt,
          ),
        );
        added = bill.id;
      } else {
        final moved = old.rescheduled(
          every: draft.every,
          everyN: draft.everyN,
          from: draft.startsOn,
          dueDay: draft.dueDay,
        );
        await bills.updateBill(
          moved.copyWith(
            name: _name.text.trim(),
            amount: amount,
            varies: _varies,
            remindDays: _remindDays,
            category: _category,
            note: _note.text,
          ),
        );
      }
      if (mounted) Navigator.pop(context, added);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final bills = context.read<BillsController>();
    final old = _old!;
    final n = old.payments.length;
    final ok = await confirm(
      context,
      title: texts.deleteTitle(old.bill.name),
      message: n == 0
          ? billsWords.billDeleteText
          : billsWords.billDeleteLines(n),
    );
    if (!ok || !mounted) return;
    await bills.deleteBill(old.bill);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bills = context.watch<BillsController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    final amount = evaluateExpression(_amount.text);
    final sum = _amount.text.contains(RegExp(r'[+\-*/×÷−]')) && amount != null ? '= ${Fmt.number(amount)}' : null;
    final draft = _draft();
    final lastDayOffer = _repeat.byMonth && _date.day == _lastDay(_date) && _date.day < 31;
    final shortMonths = _repeat.byMonth && _dueDay > 28 && _dueDay < 31;
    final moved =
        _old != null &&
        !identical(
          _old.rescheduled(every: draft.every, everyN: draft.everyN, from: draft.startsOn, dueDay: draft.dueDay),
          _old.bill,
        );

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text, style: t.labelLarge),
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_editing ? billsWords.billEdit : billsWords.billNew),
            Text(bills.ledger.current?.name ?? '', style: t.labelSmall),
          ],
        ),
        actions: [
          if (_editing && bills.canEdit)
            IconButton(
              tooltip: billsWords.billDelete,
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
            Text(billsWords.billStart, style: t.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in _starts)
                  ChoiceChip(
                    avatar: Icon(billCategory(s.$2).$1, size: 18),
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
                labelText: billsWords.billName,
                hintText: billsWords.billNameHint,
                errorText: _nameError,
                counterText: '',
              ),
              onChanged: (_) => setState(() => _nameError = null),
            ),
          ),
          label(texts.amount),
          Spot(
            'amount',
            ready: _varies || (amount ?? 0) > 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: false, label: Text(billsWords.billFixed), icon: const Icon(Icons.lock_outline_rounded, size: 18)),
                    ButtonSegment(value: true, label: Text(billsWords.billVaries), icon: const Icon(Icons.show_chart_rounded, size: 18)),
                  ],
                  selected: {_varies},
                  onSelectionChanged: (s) => setState(() {
                    _varies = s.first;
                    _amountError = null;
                  }),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/×÷−]'))],
                  style: moneyStyle(t.headlineSmall),
                  onChanged: (_) => setState(() => _amountError = null),
                  decoration: InputDecoration(
                    labelText: _varies ? billsWords.billAbout : billsWords.billEach,
                    prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
                    errorText: _amountError,
                    helperText:
                        sum ??
                        (_varies
                            ? billsWords.billVariesHelp
                            : _editing
                            ? billsWords.billEditHelp
                            : null),
                    helperMaxLines: 2,
                    suffixIcon: IconButton(
                      tooltip: texts.calculator,
                      icon: const Icon(Icons.calculate_outlined),
                      onPressed: _calculator,
                    ),
                  ),
                ),
              ],
            ),
          ),
          label(billsWords.repeats),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in _Repeat.values)
                ChoiceChip(
                  label: Text(r.label),
                  selected: r == _repeat,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    if (!_repeat.byDay) _dueDay = _date.day;
                    _repeat = r;
                  }),
                ),
            ],
          ),
          if (_repeat == _Repeat.months) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _everyN,
              decoration: InputDecoration(labelText: billsWords.billEvery, prefixIcon: const Icon(Icons.event_repeat_rounded)),
              items: [for (var n = 2; n <= 11; n++) DropdownMenuItem(value: n, child: Text(billsWords.months(n)))],
              onChanged: (n) => setState(() => _everyN = n ?? 3),
            ),
          ],
          label(_editing ? billsWords.billNextDue : (_repeat == _Repeat.once ? billsWords.billDueOn : billsWords.billFirstDue)),
          Spot(
            'due',
            child: InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(AppTheme.radius),
              child: InputDecorator(
                decoration: const InputDecoration(prefixIcon: Icon(Icons.event_rounded)),
                child: Text(Fmt.day(_date)),
              ),
            ),
          ),
          if (lastDayOffer)
            CheckboxListTile(
              value: _dueDay >= 31,
              onChanged: (v) => setState(() => _dueDay = v == true ? 31 : _date.day),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: Text(billsWords.billLastDay),
            ),
          const SizedBox(height: 6),
          Text(
            [
              '${everyLabel(draft)}.',
              if (shortMonths) billsWords.billShortMonths,
              if (moved) billsWords.billMoved,
            ].join(' '),
            style: t.bodySmall?.copyWith(color: c.inText, fontWeight: FontWeight.w600),
          ),
          label(billsWords.remindMe),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in _remindChoices)
                ChoiceChip(
                  label: Text(remindLabel(d)),
                  selected: d == _remindDays,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _remindDays = d),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            switch (_remindDays) {
              0 => billsWords.billRemindOn,
              1 => billsWords.billRemindBefore,
              7 => billsWords.billRemindWeek,
              _ => billsWords.billRemindDays(_remindDays),
            },
            style: t.bodySmall,
          ),
          label(texts.categoryOptional),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(key: code, value: (icon, name, color)) in billCategories.entries)
                ChoiceChip(
                  avatar: Icon(icon, size: 18, color: code == _category ? null : tint(context, color)),
                  label: Text(name),
                  selected: code == _category,
                  showCheckmark: false,
                  onSelected: (on) => setState(() => _category = on ? code : ''),
                ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            minLines: 1,
            decoration: InputDecoration(
              labelText: billsWords.noteOptional,
              hintText: billsWords.billNoteHint,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: Spot(
            'save',
            child: DebtButton(
              label: _editing ? texts.saveChanges : billsWords.billSave,
              icon: _editing ? Icons.check_rounded : addBillIcon,
              color: billColors(context).add,
              onTap: _saving || !bills.canEdit ? null : _save,
            ),
          ),
        ),
      ),
    );
  }
}
