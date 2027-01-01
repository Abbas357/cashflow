import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/fees_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/contact_picker.dart';
import '../../state/fee_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../guide/spot.dart';
import '../people/person_fields.dart';
import '../widgets/common.dart';
import 'fee_dialogs.dart';
import 'fee_widgets.dart';

Future<List<FeeMember>?> openMemberForm(BuildContext context, {String? groupId, String? memberId}) {
  final fees = context.read<FeeController>();
  return openAdaptive<List<FeeMember>>(
    context,
    ChangeNotifierProvider.value(
      value: fees,
      child: MemberFormPage(groupId: groupId, memberId: memberId),
    ),
    height: 860,
  );
}

class MemberFormPage extends StatefulWidget {
  final String? groupId;
  final String? memberId;

  final bool list;

  const MemberFormPage({super.key, this.groupId, this.memberId, this.list = false});

  @override
  State<MemberFormPage> createState() => _MemberFormPageState();
}

class _MemberFormPageState extends State<MemberFormPage> {
  FeeController get _fees => context.read<FeeController>();

  late final MemberState? _editing = widget.memberId == null ? null : _fees.member(widget.memberId!);
  late bool _list = widget.list && _editing == null;

  late String? _groupId = _editing?.member.groupId ?? widget.groupId ?? _fees.book.groups.firstOrNull?.id;
  late Person? _person = _editing?.person;

  final _groupName = TextEditingController();
  final _groupFee = TextEditingController();
  int _dueDay = 10;
  late final _name = TextEditingController(text: _person?.name ?? '');
  late final _phone = TextEditingController(text: _person?.phone ?? '');
  final _names = TextEditingController();
  final _fee = TextEditingController();
  late final _note = TextEditingController(text: _editing?.member.note ?? '');
  final _nameFocus = FocusNode();
  late DateTime _joined = _editing?.member.joinedOn ?? _fees.book.today;
  bool _joinedSet = false;
  String? _groupError, _nameError, _feeError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _fillFee();
    if (_list) _joined = monthOf(_joined);
  }

  @override
  void dispose() {
    for (final c in [_groupName, _groupFee, _name, _phone, _names, _fee, _note]) {
      c.dispose();
    }
    _nameFocus.dispose();
    super.dispose();
  }

  double? get _groupFeeNow => _groupId == null ? feeMoney(_groupFee.text) : _fees.book.feeNow(_groupId!);

  void _fillFee() {
    final v = _groupFeeNow;
    _fee.text = v == null ? '' : plainMoney(v);
  }

  void _pickGroup(String? id) => setState(() {
    final was = _groupFeeNow;
    _groupId = id;
    _groupError = null;
    if (feeMoney(_fee.text) == was || _fee.text.trim().isEmpty) _fillFee();
  });

  void _setList(bool list) => setState(() {
    _list = list;
    if (!_joinedSet) _joined = list ? monthOf(_fees.book.today) : _fees.book.today;
  });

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

  Future<void> _pickJoined() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _joined,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 366)),
      helpText: feesWords.memberJoinedOn,
    );
    if (d != null) {
      setState(() {
        _joined = d;
        _joinedSet = true;
      });
    }
  }

  List<MemberPerson> get _people {
    final free = _fees.free;
    Person? known(String name) => free.where((p) => p.name.toLowerCase() == name.toLowerCase()).firstOrNull;
    if (!_list) {
      final name = _name.text.trim();
      final p = _person ?? known(name);
      return [(personId: p?.id, name: name, phone: _phone.text.trim())];
    }
    final seen = <String>{};
    return [
      for (final x in parseMemberList(_names.text))
        if (seen.add(x.name.toLowerCase()))
          if (known(x.name) case final p?) (personId: p.id, name: p.name, phone: x.phone) else (personId: null, name: x.name, phone: x.phone),
    ];
  }

  Future<void> _save() async {
    if (_saving) return;
    final editing = _editing;
    final newGroup = editing == null && _groupId == null;
    final groupFee = feeMoney(_groupFee.text);
    final fee = feeMoney(_fee.text);
    final people = editing == null ? _people : const <MemberPerson>[];
    setState(() {
      _groupError = newGroup && _groupName.text.trim().isEmpty
          ? feesWords.groupMissing
          : newGroup && (groupFee == null || groupFee < 0)
          ? feesWords.feeOfGroupMissing
          : null;
      _nameError = editing != null
          ? (_name.text.trim().isEmpty ? feesWords.memberMissing : null)
          : people.isEmpty || people.any((p) => p.name.isEmpty)
          ? (_list ? feesWords.memberNamesMissing : feesWords.memberMissing)
          : null;
      _feeError = editing == null && (fee == null || fee < 0) ? feesWords.feeMissing : null;
    });
    if (_groupError != null || _nameError != null || _feeError != null) return;
    setState(() => _saving = true);
    try {
      if (editing != null) {
        final m = editing.member.copyWith(
          groupId: _groupId,
          joinedOn: DateTime(_joined.year, _joined.month, _joined.day),
          note: _note.text,
        );
        await _fees.updateMember(m);
        final p = editing.person;
        final name = _name.text.trim();
        if (p != null && (p.name != name || p.phone != _phone.text.trim())) {
          await _fees.updatePerson(p.copyWith(name: name, phone: _phone.text.trim()));
        }
        if (mounted) Navigator.pop(context, [m]);
        return;
      }
      for (final who in people) {
        final p = who.personId == null ? null : _fees.people.where((x) => x.id == who.personId).firstOrNull;
        if (p != null && who.phone.isNotEmpty && who.phone != p.phone) await _fees.updatePerson(p.copyWith(phone: who.phone));
      }
      final groupNow = _groupFeeNow;
      final added = await _fees.addMembers(
        groupId: _groupId,
        newGroup: newGroup ? (name: _groupName.text.trim(), fee: groupFee!, dueDay: _dueDay) : null,
        people: people,
        fee: groupNow != null && (fee! - groupNow).abs() < 0.005 ? null : fee,
        joinedOn: _joined,
        note: _note.text,
      );
      if (mounted) Navigator.pop(context, added);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fees = context.watch<FeeController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    final editing = _editing;
    final groups = fees.book.groups;
    final group = _groupId == null ? null : fees.book.group(_groupId!);
    final listed = _list ? _people : const <MemberPerson>[];
    final moved = editing != null && editing.changes.any((x) => x.groupId != null);

    final first = listed.take(6).map((p) => p.phone.isEmpty ? p.name : '${p.name} (${p.phone})').join(texts.comma);
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(title, style: t.titleSmall?.copyWith(color: c.muted)),
    );

    return Scaffold(
      appBar: AppBar(title: Text(editing == null ? (_list ? feesWords.addMembers : feesWords.addMember) : feesWords.memberEdit)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 8, side, 16),
        children: [
          if (editing == null)
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(feesWords.memberOne), icon: const Icon(Icons.person_outline)),
                ButtonSegment(value: true, label: Text(feesWords.memberPasteList), icon: const Icon(Icons.format_list_bulleted_rounded)),
              ],
              selected: {_list},
              onSelectionChanged: (v) => _setList(v.first),
            ),
          section(feesWords.group),
          if (editing != null)
            DropdownButtonFormField<String>(
              initialValue: _groupId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: moved ? feesWords.memberJoinedIn : feesWords.group,
                prefixIcon: const Icon(groupIcon),
                helperText: feesWords.memberGroupHelp,
                helperMaxLines: 2,
              ),
              items: [for (final g in groups) DropdownMenuItem(value: g.id, child: Text(g.name))],
              onChanged: (v) => setState(() => _groupId = v ?? _groupId),
            )
          else ...[
            if (groups.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final g in groups)
                    ChoiceChip(
                      label: Text(g.name),
                      selected: _groupId == g.id,
                      showCheckmark: false,
                      onSelected: (_) => _pickGroup(g.id),
                    ),
                  ChoiceChip(
                    avatar: const Icon(Icons.add_rounded, size: 18),
                    label: Text(feesWords.groupNew),
                    selected: _groupId == null,
                    showCheckmark: false,
                    onSelected: (_) => _pickGroup(null),
                  ),
                ],
              ),
            if (group != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(groupTerms(context, group, fees.book.feeNow(group.id)), style: t.bodySmall?.copyWith(color: c.muted)),
              ),
            if (_groupId == null) ...[
              if (groups.isNotEmpty) const SizedBox(height: 14),
              Spot(
                'group',
                child: TextField(
                  controller: _groupName,
                  autofocus: groups.isEmpty,
                  maxLength: 80,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() => _groupError = null),
                  decoration: InputDecoration(
                    labelText: feesWords.group,
                    hintText: feesWords.groupHint,
                    counterText: '',
                    errorText: _groupError,
                    prefixIcon: const Icon(groupIcon),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Spot(
                'fee',
                child: feeAmountField(
                  _groupFee,
                  label: feesWords.feeOfGroup,
                  onChanged: (_) => setState(() {
                    _groupError = null;
                    _feeError = null;
                    _fillFee();
                  }),
                ),
              ),
              const SizedBox(height: 14),
              DueDayField(value: _dueDay, onChanged: (v) => setState(() => _dueDay = v)),
            ],
          ],
          section(_list ? feesWords.members : feesWords.member),
          if (_list) ...[
            TextField(
              controller: _names,
              autofocus: groups.isNotEmpty,
              minLines: 6,
              maxLines: 14,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() => _nameError = null),
              decoration: InputDecoration(
                labelText: feesWords.memberNames,
                hintText: feesWords.memberNamesHint,
                alignLabelWithHint: true,
                helperText: feesWords.memberNamesText,
                helperMaxLines: 2,
                errorText: _nameError,
              ),
            ),
            if (listed.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
                child: Text(
                  feesWords.memberNamesCount(listed.length, listed.length > 6 ? texts.listMore(first, listed.length - 6) : first),
                  style: t.bodySmall?.copyWith(color: c.inText, fontWeight: FontWeight.w600),
                ),
              ),
          ] else ...[
            Spot(
              'name',
              child: PersonNameField(
                controller: _name,
                focusNode: _nameFocus,
                people: editing == null ? fees.free : const [],
                autofocus: editing == null && groups.isNotEmpty,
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
                helperText: feesWords.memberPhoneText,
                helperMaxLines: 2,
                counterText: '',
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
          ],
          section(feesWords.fee),
          if (editing == null)
            feeAmountField(
              _fee,
              label: _list ? feesWords.memberFeeEach : feesWords.monthlyFee,
              error: _feeError,
              helper: _groupFeeNow != null && (feeMoney(_fee.text) ?? -1) != _groupFeeNow
                  ? feesWords.memberFeeOwnText
                  : feesWords.memberFeeGroupText,
              onChanged: (_) => setState(() => _feeError = null),
            )
          else
            Text(
              editing.onGroupFeeNow ? feesWords.memberFeeGroupNow(Fmt.money(editing.feeNow)) : feesWords.memberFeeOwnNow(Fmt.money(editing.feeNow)),
              style: t.bodySmall?.copyWith(color: c.muted),
            ),
          const SizedBox(height: 14),
          InkWell(
            onTap: _pickJoined,
            borderRadius: BorderRadius.circular(AppTheme.radius),
            child: InputDecorator(
              decoration: InputDecoration(labelText: feesWords.memberJoinedOn, prefixIcon: const Icon(Icons.how_to_reg_outlined)),
              child: Text(Fmt.day(_joined)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
            child: Text(
              feesWords.memberJoinedText(Fmt.month(_joined)),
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
              label: editing != null
                  ? texts.save
                  : _list
                  ? (listed.length > 1 ? feesWords.addMembersCount(listed.length) : feesWords.addMembers)
                  : feesWords.addMember,
              icon: editing == null ? addMemberIcon : Icons.check_rounded,
              color: dueColors(context).add,
              onTap: _saving || !fees.canEdit ? null : _save,
            ),
          ),
        ),
      ),
    );
  }
}
