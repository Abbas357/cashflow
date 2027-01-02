import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/clinic_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/clinic_controller.dart';
import '../../state/settings_controller.dart';
import '../dues/cash_book_choice.dart';
import '../people/send_reminder.dart';
import '../reports/type_report.dart';
import '../widgets/common.dart';
import 'clinic_widgets.dart';
import 'receive_form.dart';
import 'setup_forms.dart';
import 'visit_pane.dart';

void _push(BuildContext context, Widget page) {
  final c = context.read<ClinicController>();
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ChangeNotifierProvider.value(value: c, child: page)));
}

double _num(TextEditingController c) => evaluateExpression(c.text) ?? 0;

String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

class _DateBox extends StatelessWidget {
  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onDate;

  const _DateBox({required this.label, required this.date, required this.onDate});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () async {
      final now = DateTime.now();
      final d = await showDatePicker(context: context, initialDate: date.isAfter(now) ? now : date, firstDate: DateTime(2000), lastDate: now);
      if (d != null) onDate(DateTime(d.year, d.month, d.day, now.hour, now.minute));
    },
    borderRadius: BorderRadius.circular(AppTheme.radius),
    child: InputDecorator(
      decoration: InputDecoration(labelText: label, prefixIcon: const Icon(Icons.calendar_today_outlined)),
      child: Text(Fmt.day(date)),
    ),
  );
}

Widget _figure(BuildContext context, String value, String label, {Color? color}) {
  final t = Theme.of(context).textTheme;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: moneyStyle(t.titleMedium, weight: FontWeight.w800, color: color)),
      Text(label, style: t.labelSmall?.copyWith(color: context.cash.muted)),
    ],
  );
}

// Doctors and their shares

void openDoctorsPage(BuildContext context) => _push(context, const DoctorsPage());

class DoctorsPage extends StatefulWidget {
  const DoctorsPage({super.key});

  @override
  State<DoctorsPage> createState() => _DoctorsPageState();
}

class _DoctorsPageState extends State<DoctorsPage> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  Future<void> _takeBack(ClinicPayout p, String name) async {
    final c = context.read<ClinicController>();
    final ok = await confirm(
      context,
      title: clinicWords.takeBackTitle,
      message: takingBack(
        clinicWords.payTakeText(Fmt.money(p.amount), name, Fmt.dayShort(p.occurredAt)),
        c.linked[p.id],
        canTake: c.canTakeLinked(p.id),
      ),
      confirmLabel: clinicWords.takeBack,
    );
    if (ok) await c.deletePayout(p);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClinicController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final (from, to) = _period.bounds!;
    final shares = [
      for (final s in c.book.shares(from, to))
        if (s.doctor.active || s.patients > 0 || s.owed.abs() >= 0.005) s,
    ];
    final paid = [for (final p in c.book.payouts) if (!p.occurredAt.isBefore(from) && p.occurredAt.isBefore(to)) p];
    return Scaffold(
      appBar: AppBar(title: Text(clinicWords.doctorsAndShares)),
      floatingActionButton: c.canEdit
          ? FloatingActionButton.extended(
              onPressed: () => openDoctorForm(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(clinicWords.doctorAdd),
            )
          : null,
      body: PageBody(
        maxWidth: 760,
        children: [
          ReportPeriodBar(
            period: _period,
            kinds: const [PeriodKind.monthly, PeriodKind.yearly],
            onChanged: (p) => setState(() => _period = p),
          ),
          const SizedBox(height: 8),
          if (shares.isEmpty)
            EmptyState(icon: Icons.medical_services_outlined, title: clinicWords.doctorsNone, message: clinicWords.doctorsNoneText),
          for (final s in shares)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.doctor.active ? s.doctor.name : clinicWords.doctorLeft(s.doctor.name),
                                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(shareText(s.doctor.rule), style: t.bodySmall?.copyWith(color: cash.muted)),
                            ],
                          ),
                        ),
                        if (c.canEdit)
                          IconButton(tooltip: texts.edit, icon: const Icon(Icons.edit_outlined), onPressed: () => openDoctorForm(context, doctor: s.doctor)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 22,
                      runSpacing: 10,
                      children: [
                        _figure(context, '${s.patients}', clinicWords.doctorPatients(s.patients)),
                        _figure(context, Fmt.money(s.charged), clinicWords.doctorCharged),
                        _figure(context, Fmt.money(s.share), clinicWords.doctorShare),
                        _figure(context, Fmt.money(s.paidInPeriod), clinicWords.doctorPaid, color: cash.inText),
                      ],
                    ),
                    Divider(height: 22, color: cash.hairline),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.owed >= 0.005
                                ? clinicWords.doctorOwed(Fmt.money(s.owed))
                                : s.owed <= -0.005
                                ? clinicWords.doctorAhead(Fmt.money(-s.owed))
                                : clinicWords.doctorOwedNothing,
                            style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: s.owed >= 0.005 ? cash.outText : null),
                          ),
                        ),
                        if (s.doctor.rule.kind != ShareKind.none || s.owed >= 0.005)
                          FilledButton.icon(
                            onPressed: c.canEdit ? () => openPayDoctor(context, s.doctor, owed: s.owed) : null,
                            style: FilledButton.styleFrom(backgroundColor: cash.outButton),
                            icon: const Icon(Icons.payments_outlined, size: 18),
                            label: Text(clinicWords.doctorPay),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          if (paid.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
              child: Text(clinicWords.doctorsPaidIn(_period.label), style: t.titleSmall?.copyWith(color: cash.muted)),
            ),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final p in paid)
                    ListTile(
                      title: Text(c.book.doctor(p.doctorId)?.name ?? clinicWords.doctor),
                      subtitle: Text(
                        [
                          Fmt.dayShort(p.occurredAt),
                          if (p.fromCash) clinicWords.fromCash,
                          if (c.linked[p.id] case final line?) cashBookRowText(line),
                          if (p.note.isNotEmpty) p.note,
                        ].join(texts.comma),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(Fmt.money(p.amount), style: moneyStyle(t.titleSmall, color: cash.outText)),
                          if (c.canEdit)
                            IconButton(
                              tooltip: clinicWords.takeBack,
                              icon: const Icon(Icons.undo_rounded),
                              onPressed: () => _takeBack(p, c.book.doctor(p.doctorId)?.name ?? clinicWords.doctorInside),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

Future<void> openPayDoctor(BuildContext context, ClinicDoctor doctor, {double owed = 0}) {
  final c = context.read<ClinicController>();
  return openAdaptive<void>(context, ChangeNotifierProvider.value(value: c, child: _PayForm(doctor: doctor, owed: owed)), height: 680);
}

class _PayForm extends StatefulWidget {
  final ClinicDoctor doctor;
  final double owed;

  const _PayForm({required this.doctor, required this.owed});

  @override
  State<_PayForm> createState() => _PayFormState();
}

class _PayFormState extends State<_PayForm> {
  late final _amount = TextEditingController(text: widget.owed >= 0.005 ? _plain(widget.owed) : '');
  final _note = TextEditingController();
  DateTime _date = DateTime.now();
  bool _fromCash = true;
  final _cashBook = CashBookPick();
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final c = context.read<ClinicController>();
    c.lastPayoutBook().then((last) {
      if (mounted) setState(() => _cashBook.start(last, c.cashBooks));
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final amount = _num(_amount);
    setState(() => _error = amount <= 0 ? clinicWords.payAmountMissing : null);
    if (_error != null) return;
    setState(() => _saving = true);
    try {
      final c = context.read<ClinicController>();
      await c.payDoctor(
        doctorId: widget.doctor.id,
        amount: amount,
        at: _date,
        fromCash: _fromCash,
        note: _note.text.trim(),
        cashBook: _cashBook.chosen(c.cashBooks),
      );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final side = context.isPhone ? 16.0 : 24.0;
    final over = _num(_amount) - widget.owed;
    return Scaffold(
      appBar: AppBar(title: Text(clinicWords.payTitle(widget.doctor.name))),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 24),
        children: [
          Text(
            widget.owed >= 0.005 ? clinicWords.doctorOwed(Fmt.money(widget.owed)) : clinicWords.payOwedNothing,
            style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: clinicMoneyInput,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              labelText: clinicWords.payAmount,
              prefixText: clinicMoneyPrefix,
              errorText: _error,
              helperText: over >= 0.005 && widget.owed > -0.005 ? clinicWords.payAhead(Fmt.money(over)) : null,
            ),
          ),
          const SizedBox(height: 14),
          _DateBox(label: clinicWords.paidOn, date: _date, onDate: (d) => setState(() => _date = d)),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _fromCash,
            onChanged: (v) => setState(() => _fromCash = v),
            title: Text(clinicWords.paidFromCash),
            subtitle: Text(clinicWords.paidFromCashText),
          ),
          TextField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: clinicWords.noteOptional, hintText: clinicWords.payNoteHint),
          ),
          const SizedBox(height: 14),
          _cashBook.choice(context.watch<ClinicController>().cashBooks, none: clinicWords.cashBookNone, setState: setState),
        ],
      ),
      bottomNavigationBar: clinicSaveBar(context, label: clinicWords.pay, icon: Icons.payments_outlined, onTap: _saving ? null : _save),
    );
  }
}

// Costs

void openCostsPage(BuildContext context) => _push(context, const CostsPage());

class CostsPage extends StatefulWidget {
  const CostsPage({super.key});

  @override
  State<CostsPage> createState() => _CostsPageState();
}

class _CostsPageState extends State<CostsPage> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClinicController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final (from, to) = _period.bounds!;
    final book = c.book;
    final costs = [for (final x in book.costs) if (!x.occurredAt.isBefore(from) && x.occurredAt.isBefore(to)) x];
    final collected = book.collectedIn(from, to), spent = book.costsIn(from, to), doctors = book.payoutsIn(from, to);
    final left = collected - spent - doctors;
    return Scaffold(
      appBar: AppBar(title: Text(clinicWords.costs)),
      floatingActionButton: c.canEdit
          ? FloatingActionButton.extended(
              onPressed: () => openCostForm(context),
              backgroundColor: cash.outButton,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.remove_rounded),
              label: Text(clinicWords.costAdd),
            )
          : null,
      body: PageBody(
        maxWidth: 720,
        children: [
          ReportPeriodBar(
            period: _period,
            kinds: const [PeriodKind.monthly, PeriodKind.yearly],
            onChanged: (p) => setState(() => _period = p),
          ),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  ClinicSum(clinicWords.costsCollected, Fmt.money(collected), color: cash.inText),
                  ClinicSum(clinicWords.costs, '-${Fmt.money(spent)}', color: cash.outText),
                  ClinicSum(clinicWords.costsDoctors, '-${Fmt.money(doctors)}', color: cash.outText),
                  Divider(height: 18, color: cash.hairline),
                  ClinicSum(
                    left < 0 ? clinicWords.costsShort : clinicWords.costsLeft,
                    Fmt.money(left.abs()),
                    strong: true,
                    color: left < 0 ? cash.outText : null,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
            child: Text(
              costs.isEmpty ? clinicWords.costsNone(_period.label) : clinicWords.costsCount(costs.length),
              style: t.titleSmall?.copyWith(color: cash.muted),
            ),
          ),
          if (costs.isNotEmpty)
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final x in costs)
                    ListTile(
                      title: Text(x.what),
                      subtitle: Text(
                        [
                          Fmt.dayShort(x.occurredAt),
                          if (x.fromCash) clinicWords.fromCash,
                          if (c.linked[x.id] case final line?) cashBookRowText(line),
                        ].join(texts.comma),
                      ),
                      trailing: Text(Fmt.money(x.amount), style: moneyStyle(t.titleSmall, color: cash.outText)),
                      onTap: c.canEdit ? () => openCostForm(context, cost: x) : null,
                    ),
                ],
              ),
            ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

Future<void> openCostForm(BuildContext context, {ClinicCost? cost}) {
  final c = context.read<ClinicController>();
  return openAdaptive<void>(context, ChangeNotifierProvider.value(value: c, child: _CostForm(cost: cost)), height: 640);
}

class _CostForm extends StatefulWidget {
  final ClinicCost? cost;

  const _CostForm({this.cost});

  @override
  State<_CostForm> createState() => _CostFormState();
}

class _CostFormState extends State<_CostForm> {
  late final _what = TextEditingController(text: widget.cost?.what ?? '');
  late final _amount = TextEditingController(text: widget.cost == null ? '' : _plain(widget.cost!.amount));
  late DateTime _date = widget.cost?.occurredAt ?? DateTime.now();
  late bool _fromCash = widget.cost?.fromCash ?? true;
  List<String> _names = [clinicWords.costRent, clinicWords.costStaff, clinicWords.costSupplies, clinicWords.costPower];
  final _cashBook = CashBookPick();
  String? _whatError, _amountError;
  bool _saving = false;

  /// The line this cost has in a cash book now.
  (String, bool, String)? _line(ClinicController c) => widget.cost == null ? null : c.linked[widget.cost!.id];

  /// One in a cash book that cannot be chosen here is left alone.
  bool _leave(ClinicController c) {
    if (c.linkedElsewhere.contains(widget.cost?.id)) return true;
    final line = _line(c);
    return line != null && !line.$2 && c.cashBook(line.$3) == null;
  }

  @override
  void initState() {
    super.initState();
    final c = context.read<ClinicController>();
    c.costNames().then((n) {
      if (mounted && n.isNotEmpty) setState(() => _names = {...n, ..._names}.toList());
    });
    if (widget.cost == null) {
      c.lastCostBook().then((last) {
        if (mounted) setState(() => _cashBook.start(last, c.cashBooks));
      });
    } else {
      final line = _line(c);
      _cashBook.start(line == null || line.$2 ? null : c.cashBook(line.$3), c.cashBooks);
    }
  }

  @override
  void dispose() {
    _what.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final amount = _num(_amount);
    setState(() {
      _whatError = _what.text.trim().isEmpty ? clinicWords.costWhatMissing : null;
      _amountError = amount <= 0 ? clinicWords.amountMissing : null;
    });
    if (_whatError != null || _amountError != null) return;
    setState(() => _saving = true);
    try {
      final c = context.read<ClinicController>();
      await c.addCost(
        id: widget.cost?.id,
        what: _what.text.trim(),
        amount: amount,
        at: _date,
        fromCash: _fromCash,
        cashBook: _leave(c) ? null : _cashBook.chosen(c.cashBooks),
      );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final c = context.read<ClinicController>();
    final x = widget.cost!;
    final ok = await confirm(
      context,
      title: clinicWords.costDeleteTitle,
      message: takingBack(
        clinicWords.costDeleteText(x.what, Fmt.money(x.amount), Fmt.dayShort(x.occurredAt)),
        _line(c),
        canTake: c.canTakeLinked(x.id),
      ),
    );
    if (!ok) return;
    await c.deleteCost(x);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClinicController>();
    final side = context.isPhone ? 16.0 : 24.0;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cost == null ? clinicWords.costAdd : clinicWords.costEdit),
        actions: [if (widget.cost != null) IconButton(tooltip: texts.delete, icon: const Icon(Icons.delete_outline_rounded), onPressed: _delete)],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 24),
        children: [
          TextField(
            controller: _what,
            autofocus: widget.cost == null,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() => _whatError = null),
            decoration: InputDecoration(labelText: clinicWords.costWhat, hintText: clinicWords.costRent, errorText: _whatError),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final n in _names.take(8))
                ActionChip(
                  label: Text(n),
                  onPressed: () => setState(() {
                    _what.text = n;
                    _whatError = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: clinicMoneyInput,
            onChanged: (_) => setState(() => _amountError = null),
            decoration: InputDecoration(labelText: texts.amount, prefixText: clinicMoneyPrefix, errorText: _amountError),
          ),
          const SizedBox(height: 14),
          _DateBox(label: clinicWords.paidOn, date: _date, onDate: (d) => setState(() => _date = d)),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _fromCash,
            onChanged: (v) => setState(() => _fromCash = v),
            title: Text(clinicWords.paidFromCash),
            subtitle: Text(clinicWords.paidFromCashText),
          ),
          const SizedBox(height: 8),
          if (!_leave(c)) _cashBook.choice(c.cashBooks, none: clinicWords.cashBookNone, setState: setState),
          if (_line(c) case final line? when line.$2 || _leave(c)) CashBookLineText(line),
          if (c.linkedElsewhere.contains(widget.cost?.id)) Text(clinicWords.costLineElsewhere, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      bottomNavigationBar: clinicSaveBar(context, label: texts.save, onTap: _saving ? null : _save),
    );
  }
}

// Closing the day

Future<void> showCloseDay(BuildContext context, DateTime day) {
  final c = context.read<ClinicController>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => ChangeNotifierProvider.value(value: c, child: _CloseDay(day: day)),
  );
}

class _CloseDay extends StatefulWidget {
  final DateTime day;

  const _CloseDay({required this.day});

  @override
  State<_CloseDay> createState() => _CloseDayState();
}

class _CloseDayState extends State<_CloseDay> {
  final _counted = TextEditingController();

  @override
  void dispose() {
    _counted.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClinicController>();
    final d = c.book.day(widget.day);
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final counted = _counted.text.trim().isEmpty ? null : _num(_counted);
    final diff = counted == null ? 0.0 : counted - d.drawer;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(clinicWords.close, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            Text(
              '${Fmt.day(widget.day)}  ·  ${clinicWords.patientsCount(d.patients)}',
              style: t.bodySmall?.copyWith(color: cash.muted),
            ),
            const SizedBox(height: 16),
            Text(texts.collected, style: t.labelLarge?.copyWith(color: cash.muted)),
            const SizedBox(height: 4),
            if (d.byMethod.isEmpty) ClinicSum(clinicWords.closeNothing, Fmt.money(0)),
            for (final MapEntry(key: m, value: v) in d.byMethod.entries) ClinicSum(m.label, Fmt.money(v)),
            if (d.byMethod.length > 1) ClinicSum(clinicWords.closeAll, Fmt.money(d.collected), strong: true),
            Divider(height: 24, color: cash.hairline),
            ClinicSum(clinicWords.closeCash, Fmt.money(d.cashIn), color: cash.inText),
            ClinicSum(clinicWords.closeCosts, '-${Fmt.money(d.cashCosts)}', color: cash.outText),
            if (d.cashPayouts >= 0.005) ClinicSum(clinicWords.closeDoctors, '-${Fmt.money(d.cashPayouts)}', color: cash.outText),
            Divider(height: 18, color: cash.hairline),
            ClinicSum(clinicWords.closeDrawer, Fmt.money(d.drawer), strong: true),
            const SizedBox(height: 18),
            TextField(
              controller: _counted,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/×÷−]'))],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: clinicWords.closeCounted,
                prefixText: clinicMoneyPrefix,
                helperText: counted == null
                    ? clinicWords.closeCountedHelp
                    : diff.abs() < 0.005
                    ? clinicWords.closeMatches
                    : diff > 0
                    ? clinicWords.closeMore(Fmt.money(diff))
                    : clinicWords.closeShort(Fmt.money(-diff)),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              clinicWords.closeOwed(Fmt.money(d.owed), Fmt.money(d.discounts)),
              style: t.bodySmall?.copyWith(color: cash.muted),
            ),
          ],
        ),
      ),
    );
  }
}

// Patients who owe

void openDuesPage(BuildContext context) => _push(context, const DuesPage());

class DuesPage extends StatelessWidget {
  const DuesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClinicController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final dues = c.book.dues;
    return Scaffold(
      appBar: AppBar(title: Text(clinicWords.owing)),
      body: dues.isEmpty
          ? EmptyState(icon: Icons.check_circle_outline_rounded, title: clinicWords.owingNone, message: clinicWords.owingNoneText)
          : PageBody(
              maxWidth: 720,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                  child: Text(
                    clinicWords.owingSum(dues.length, Fmt.money(c.book.owedTotal)),
                    style: t.bodyMedium?.copyWith(color: cash.muted),
                  ),
                ),
                for (final d in dues)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          InkWell(
                            onTap: () => openVisitPage(context, d.visits.first.id),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(d.person.name, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                                      Text(
                                        [
                                          if (d.person.phone.isNotEmpty) d.person.phone,
                                          clinicWords.visitsCount(d.visits.length),
                                          clinicWords.owingSince(Fmt.dayShort(d.since)),
                                        ].join('  ·  '),
                                        style: t.bodySmall?.copyWith(color: cash.muted),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Text(Fmt.money(d.owed), style: moneyStyle(t.titleMedium, weight: FontWeight.w800, color: cash.outText)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 4,
                            children: [
                              TextButton.icon(
                                onPressed: () => showSendReminder(
                                  context,
                                  person: d.person,
                                  message: duesAskText(d, c.issuer, pay: c.ledger.payOf(c.accountId)),
                                ),
                                icon: const Icon(Icons.notifications_active_outlined, size: 18),
                                label: Text(texts.reminderSend),
                              ),
                              if (c.canEdit)
                                TextButton.icon(
                                  onPressed: () => openReceiveForm(context, personId: d.person.id),
                                  icon: const Icon(collectIcon, size: 18),
                                  label: Text(clinicWords.receive),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
