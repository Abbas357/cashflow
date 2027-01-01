import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/staff_texts.dart';
import '../../services/contact_picker.dart';
import '../../state/staff_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../guide/spot.dart';
import '../people/person_fields.dart';
import '../widgets/common.dart';
import 'staff_widgets.dart';

Future<StaffMember?> openEmployeeForm(BuildContext context, {String? memberId}) {
  final staff = context.read<StaffController>();
  return openAdaptive<StaffMember>(
    context,
    ChangeNotifierProvider.value(
      value: staff,
      child: EmployeeFormPage(memberId: memberId),
    ),
    height: 860,
  );
}

class EmployeeFormPage extends StatefulWidget {
  final String? memberId;

  const EmployeeFormPage({super.key, this.memberId});

  @override
  State<EmployeeFormPage> createState() => _EmployeeFormPageState();
}

class _EmployeeFormPageState extends State<EmployeeFormPage> {
  StaffController get _staff => context.read<StaffController>();

  late final StaffState? _editing = widget.memberId == null ? null : _staff.member(widget.memberId!);
  late Person? _person = _editing?.person;
  late final _name = TextEditingController(text: _person?.name ?? '');
  late final _phone = TextEditingController(text: _person?.phone ?? '');
  late final _role = TextEditingController(text: _editing?.member.role ?? '');
  final _salary = TextEditingController();
  late final _note = TextEditingController(text: _editing?.member.note ?? '');
  final _nameFocus = FocusNode();
  late bool _daily = _editing?.daily ?? false;
  late DateTime _joined = _editing?.member.joinedOn ?? _staff.book.today;

  late DateTime? _from = _editing?.member.payFrom;
  bool _fromSet = false;
  List<String> _roles = const [];
  String? _nameError, _salaryError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _staff.roleSuggestions().then((r) {
      if (mounted) setState(() => _roles = r);
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _role, _salary, _note]) {
      c.dispose();
    }
    _nameFocus.dispose();
    super.dispose();
  }

  DateTime get _joinMonth => monthOf(_joined);

  List<DateTime> get _fromMonths {
    final last = _staff.book.payMonth;
    if (!_joinMonth.isBefore(last)) return [_joinMonth];
    return [for (var m = _joinMonth; !m.isAfter(last); m = monthAfter(m, 1)) m];
  }

  DateTime get _firstPay {
    final months = _fromMonths;
    final from = _from;
    if (from != null && months.contains(from)) return from;
    return months.length > 1 && _editing == null && !_fromSet ? months.last : months.first;
  }

  Future<void> _contacts() async {
    final picked = await ContactPicker.pick();
    if (picked == null || !mounted) return;
    setState(() {
      if (_editing == null) _person = null;
      if (picked.name.isNotEmpty) _name.text = picked.name;
      if (picked.phone.isNotEmpty) _phone.text = picked.phone;
      _nameError = null;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final editing = _editing;
    final name = _name.text.trim();
    final salary = feeMoney(_salary.text);
    setState(() {
      _nameError = name.isEmpty ? staffWords.formNameMissing : null;
      _salaryError = editing == null && (salary == null || salary <= 0)
          ? (_daily ? staffWords.formDailyMissing : staffWords.formMonthlyMissing)
          : null;
    });
    if (_nameError != null || _salaryError != null) return;
    final first = _firstPay;
    final payFrom = first.isAfter(_joinMonth) ? first : null;
    setState(() => _saving = true);
    try {
      if (editing != null) {
        final m = editing.member.copyWith(
          role: _role.text,
          joinedOn: DateTime(_joined.year, _joined.month, _joined.day),
          payFrom: payFrom,
          fromJoining: payFrom == null,
          note: _note.text,
        );
        await _staff.updateMember(m);
        final p = editing.person;
        if (p != null && (p.name != name || p.phone != _phone.text.trim())) {
          await _staff.updatePerson(p.copyWith(name: name, phone: _phone.text.trim()));
        }
        if (mounted) Navigator.pop(context, m);
        return;
      }
      final known = _person;
      if (known != null && _phone.text.trim().isNotEmpty && known.phone != _phone.text.trim()) {
        await _staff.updatePerson(known.copyWith(phone: _phone.text.trim()));
      }
      final added = await _staff.addMember(
        personId: known?.id,
        name: name,
        phone: _phone.text,
        role: _role.text,
        daily: _daily,
        salary: salary!,
        joinedOn: _joined,
        payFrom: payFrom,
        note: _note.text,
      );
      if (mounted) Navigator.pop(context, added);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final staff = context.watch<StaffController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    final editing = _editing;
    final months = _fromMonths;
    final first = _firstPay;
    final salary = feeMoney(_salary.text);
    final dim = DateTime(_joined.year, _joined.month + 1, 0).day;
    final paidDays = dim - _joined.day + 1;
    final partFirst = !_daily && first == _joinMonth && _joined.day > 1;

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(title, style: t.titleSmall?.copyWith(color: c.muted)),
    );

    final roles = [for (final r in _roles) if (r.toLowerCase() != _role.text.trim().toLowerCase()) r].take(6).toList();

    return Scaffold(
      appBar: AppBar(title: Text(editing == null ? staffWords.addEmployee : staffWords.edit)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 8, side, 16),
        children: [
          section(staffWords.employee),
          Spot(
            'name',
            child: PersonNameField(
              controller: _name,
              focusNode: _nameFocus,
              people: editing == null ? staff.free : const [],
              autofocus: editing == null,
              error: _nameError,
              onChanged: (_) => setState(() {
                _nameError = null;
                if (editing == null) _person = null;
              }),
              onPicked: (p) => setState(() {
                _person = p;
                _phone.text = p.phone;
                _nameError = null;
              }),
              onContacts: _contacts,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            maxLength: 30,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: texts.phoneOptional,
              helperText: staffWords.formPhoneText,
              counterText: '',
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _role,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: staffWords.formRole,
              hintText: staffWords.formRoleHint,
              counterText: '',
              prefixIcon: const Icon(Icons.badge_outlined),
            ),
          ),
          if (roles.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final r in roles)
                    ActionChip(label: Text(r), onPressed: () => setState(() => _role.text = r)),
                ],
              ),
            ),
          section(staffWords.formPay),
          if (editing == null) ...[
            Spot(
              'salary',
              ready: (feeMoney(_salary.text) ?? 0) > 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: false, label: Text(staffWords.monthlySalary), icon: const Icon(Icons.calendar_month_outlined)),
                      ButtonSegment(value: true, label: Text(staffWords.dailyWage), icon: const Icon(Icons.today_outlined)),
                    ],
                    selected: {_daily},
                    onSelectionChanged: (v) => setState(() {
                      _daily = v.first;
                      _salaryError = null;
                    }),
                  ),
                  const SizedBox(height: 14),
                  feeAmountField(
                    _salary,
                    label: _daily ? staffWords.formPerDay : staffWords.monthlySalary,
                    error: _salaryError,
                    helper: _daily
                        ? staffWords.formDailyText
                        : staffWords.formMonthlyText,
                    onChanged: (_) => setState(() => _salaryError = null),
                  ),
                ],
              ),
            ),
          ] else
            Text(
              staffWords.formPayNow(editing.member.per, Fmt.money(editing.salaryNow)),
              style: t.bodySmall?.copyWith(color: c.muted),
            ),
          const SizedBox(height: 14),
          DayField(
            label: staffWords.joinedOn,
            value: _joined,
            icon: Icons.how_to_reg_outlined,
            last: DateTime.now().add(const Duration(days: 366)),
            onChanged: (d) => setState(() {
              _joined = DateTime(d.year, d.month, d.day);
              if (_from != null && !_fromMonths.contains(_from)) _from = null;
            }),
          ),
          if (months.length > 1) ...[
            const SizedBox(height: 14),
            MonthField(
              label: staffWords.formFrom,
              value: first,
              months: months,
              helper: first == months.first
                  ? staffWords.formFromFirst
                  : staffWords.formFromLater(Fmt.month(first)),
              onChanged: (m) => setState(() {
                _from = m;
                _fromSet = true;
              }),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Text(
              !partFirst
                  ? (_daily ? staffWords.formFromDaily(Fmt.month(first)) : staffWords.formFromWhole(Fmt.month(first)))
                  : salary == null || salary <= 0
                  ? staffWords.formJoining(_joined.day, Fmt.month(_joined), paidDays, dim)
                  : staffWords.formJoiningAmount(
                      _joined.day,
                      Fmt.month(_joined),
                      paidDays,
                      dim,
                      Fmt.money((salary * paidDays / dim * 100).round() / 100),
                    ),
              style: t.bodySmall?.copyWith(color: c.muted),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _note,
            maxLength: 300,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: texts.notesOptional, counterText: ''),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: Spot(
            'save',
            child: DebtButton(
              label: editing == null ? staffWords.addEmployee : texts.save,
              icon: editing == null ? addStaffIcon : Icons.check_rounded,
              color: staffColors(context).advance,
              onTap: _saving || !staff.canEdit ? null : _save,
            ),
          ),
        ),
      ),
    );
  }
}
