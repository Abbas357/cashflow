import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/instalments_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/contact_picker.dart';
import '../../state/instalment_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../dues/cash_book_choice.dart';
import '../guide/spot.dart';
import '../people/id_card_field.dart';
import '../people/person_fields.dart';
import '../widgets/common.dart';
import 'instalment_widgets.dart';
import 'schedule_editor.dart';

/// A new plan, perhaps with [person], or [planId] changed. Gives back the plan's id once it is saved.
Future<String?> openPlanForm(BuildContext context, {String? planId, Person? person}) {
  final c = context.read<InstalmentController>();
  return openAdaptive<String>(
    context,
    ChangeNotifierProvider.value(value: c, child: _PlanForm(planId: planId, person: person)),
    width: 620,
    height: 900,
  );
}

/// The fields of one person: only the name is needed.
class _Party {
  Person? person;
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final card = TextEditingController();
  final address = TextEditingController();
  final focus = FocusNode();
  bool more = false;

  /// The one picked before another name was typed, with what was written for them.
  (Person, List<String>)? before;
  String? nameError;
  String? emailError;

  _Party([PartyState? from]) {
    if (from == null) return;
    person = from.person;
    name.text = from.person?.name ?? '';
    phone.text = from.phone;
    email.text = from.email;
    card.text = from.card;
    address.text = from.address;
    more = [from.email, from.card, from.address].any((v) => v.isNotEmpty);
  }

  List<TextEditingController> get _details => [phone, email, card, address];

  void pick(Person p, InstalmentBook book) {
    drop();
    before = null;
    person = p;
    name.text = p.name;
    phone.text = p.phone;
    email.text = p.email;
    if (book.lastDetails(p.id) case final d?) {
      card.text = d.card;
      address.text = d.address;
      more = true;
    }
    nameError = null;
  }

  /// Someone else from here on: one person's identity card must never be saved under another's name.
  void drop() {
    final p = person;
    if (p == null) return;
    before = (p, [for (final c in _details) c.text]);
    person = null;
    for (final c in _details) {
      c.clear();
    }
  }

  /// Only the spelling of the name was changed.
  void restore() {
    final (p, written) = before!;
    before = null;
    person = p;
    for (final (i, c) in _details.indexed) {
      c.text = written[i];
    }
  }

  /// Picking [p] would bring something the form does not have yet.
  bool adds(Person p, InstalmentBook book) =>
      p.phone.trim() != phone.text.trim() || (p.email.isNotEmpty && email.text.trim().isEmpty) || (book.lastDetails(p.id) != null && card.text.trim().isEmpty && address.text.trim().isEmpty);

  bool check() {
    nameError = name.text.trim().isEmpty ? texts.nameMissing : null;
    final e = email.text.trim();
    emailError = e.isNotEmpty && !looksLikeEmail(e) ? texts.emailWrong : null;
    if (emailError != null) more = true;
    return nameError == null && emailError == null;
  }

  PartyDraft draft(List<Person> people) {
    // The same name typed again is the same person, unless a different number says otherwise.
    final same = person == null ? people.where(_same).firstOrNull : null;
    final typed = email.text.trim().toLowerCase();
    return (
      personId: person?.id ?? same?.id,
      name: name.text.trim(),
      phone: phone.text.trim(),
      email: typed.isEmpty && same != null ? same.email : typed,
      card: card.text.trim(),
      address: address.text.trim(),
    );
  }

  bool _same(Person p) =>
      p.name.trim().toLowerCase() == name.text.trim().toLowerCase() && (phone.text.trim().isEmpty ? p.phone.trim().isEmpty : p.phone.trim() == phone.text.trim());

  void dispose() {
    for (final c in [name, phone, email, card, address]) {
      c.dispose();
    }
    focus.dispose();
  }
}

class _PlanForm extends StatefulWidget {
  final String? planId;
  final Person? person;

  const _PlanForm({this.planId, this.person});

  @override
  State<_PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<_PlanForm> {
  InstalmentController get _c => context.read<InstalmentController>();

  late final PlanState? _old = widget.planId == null ? null : _c.book.plan(widget.planId!);

  /// With a payment written the price and the days stay as they are.
  late final bool _fixed = _old?.payments.any((p) => p.kind != PlanMoneyKind.advance) ?? false;

  late PlanSide _side = _old?.side ?? PlanSide.collect;
  late final _Party _other = _Party(_old?.other);
  late final List<_Party> _guarantors = [for (final g in _old?.guarantors ?? const <PartyState>[]) _Party(g)];
  late final _item = TextEditingController(text: _old?.plan.item ?? '');
  late final _serial = TextEditingController(text: _old?.plan.serial ?? '');
  late final _cash = TextEditingController(text: _old?.plan.cashPrice == null ? '' : plainMoney(_old!.plan.cashPrice!));
  late final _price = TextEditingController(text: _old == null ? '' : plainMoney(_old.plan.price));
  late final _advance = TextEditingController(text: (_old?.plan.advance ?? 0) < 0.005 ? '' : plainMoney(_old!.plan.advance));
  late final _note = TextEditingController(text: _old?.plan.note ?? '');
  late final Schedule _schedule;
  late DateTime _start = _old?.plan.startOn ?? dayOf(DateTime.now());
  late int _remind = _old?.plan.remindDays ?? 1;
  PayMethod _method = PayMethod.cash;
  bool _record = false;
  Account? _book;
  String? _priceError, _advanceError;
  bool _tried = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.person case final person?) _other.pick(person, _c.book);
    final p = _old?.plan;
    _schedule = Schedule(
      total: p == null ? 0 : (planCents(p.price) - planCents(p.advance)) / 100,
      first: instalmentDay(_start, PlanEvery.month, 1),
      every: p?.every ?? PlanEvery.month,
      lines: _old == null ? null : [for (final d in _old.dues) (day: d.day, amount: d.amount)],
    );
    final paid = _old?.payments.where((x) => x.kind == PlanMoneyKind.advance).firstOrNull;
    if (paid != null) _method = paid.method;
    final line = paid?.entryId == null ? null : _c.lines[paid!.entryId];
    _c.lastCashBook().then((last) {
      if (!mounted) return;
      setState(() {
        final written = _c.cashBooks.where((a) => a.id == line?.$3).firstOrNull;
        _book = written ?? last ?? _c.cashBooks.firstOrNull;
        _record = paid == null ? last != null : written != null && !line!.$2;
      });
    });
  }

  @override
  void dispose() {
    _other.dispose();
    for (final g in _guarantors) {
      g.dispose();
    }
    for (final c in [_item, _serial, _cash, _price, _advance, _note]) {
      c.dispose();
    }
    _schedule.dispose();
    super.dispose();
  }

  void _priced() => setState(() {
    _priceError = _advanceError = null;
    _schedule.total = (planCents(typedMoney(_price)) - planCents(typedMoney(_advance))) / 100;
  });

  Future<void> _contacts(_Party p) async {
    final picked = await ContactPicker.pick();
    if (picked == null || !mounted) return;
    setState(() {
      if (_old == null || p != _other) p.drop();
      p.before = null;
      if (picked.name.isNotEmpty) p.name.text = picked.name;
      if (picked.phone.isNotEmpty) p.phone.text = picked.phone;
      p.nameError = null;
    });
  }

  bool get _advanceChanged => _old == null || _old.side != _side || planCents(_old.plan.advance) != planCents(typedMoney(_advance));

  Future<void> _save() async {
    if (_saving) return;
    final price = typedMoney(_price), advance = typedMoney(_advance);
    final people = [_other, ..._guarantors];
    setState(() {
      _tried = true;
      final ok = [for (final p in people) p.check()];
      _priceError = price <= 0 ? instalmentsWords.formEnterPrice : null;
      _advanceError = price > 0 && planCents(advance) >= planCents(price) ? instalmentsWords.formNothingLeft : null;
      if (ok.contains(false)) people[ok.indexOf(false)].focus.requestFocus();
    });
    if (people.any((p) => p.nameError != null || p.emailError != null) || _priceError != null || _advanceError != null) {
      toast(context, people.any((p) => p.nameError != null) ? instalmentsWords.formNameNeeded : instalmentsWords.formLookRed);
      return;
    }
    if (_schedule.problem case final problem?) {
      toast(context, problem);
      return;
    }
    setState(() => _saving = true);
    final known = _c.book.people;
    final cash = typedMoney(_cash);
    final now = DateTime.now();
    String? id;
    final ok = await planTry(
      context,
      () async => id = await _c.savePlan(
        (
          side: _side,
          person: _other.draft(known),
          guarantors: [for (final g in _guarantors) g.draft(known)],
          item: _item.text,
          serial: _serial.text,
          cashPrice: cash > 0 ? cash : null,
          price: price,
          advance: advance,
          startOn: _start,
          every: _schedule.every,
          lines: _schedule.lines,
          remindDays: _remind,
          note: _note.text,
        ),
        id: widget.planId,
        money: (
          at: DateTime(_start.year, _start.month, _start.day, now.hour, now.minute),
          method: _method,
          note: '',
          cashBook: _record ? (_book ?? _c.cashBooks.firstOrNull)?.id : null,
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InstalmentController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    final collecting = _side.collecting;
    final price = typedMoney(_price), known = typedMoney(_cash), advance = typedMoney(_advance);
    final profit = known > 0 && price > 0 ? (planCents(price) - planCents(known)) / 100 : null;
    const gap = SizedBox(height: 14);

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(title, style: t.titleSmall?.copyWith(color: cash.muted)),
    );

    return Scaffold(
      appBar: AppBar(title: Text(_old == null ? instalmentsWords.newPlan : instalmentsWords.editPlan)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 24),
        children: [
          if (!_fixed)
            SegmentedButton<PlanSide>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: PlanSide.collect, icon: const Icon(collectIcon, size: 18), label: Text(PlanSide.collect.label)),
                ButtonSegment(value: PlanSide.pay, icon: const Icon(payIcon, size: 18), label: Text(PlanSide.pay.label)),
              ],
              selected: {_side},
              onSelectionChanged: (s) => setState(() => _side = s.first),
            ),
          if (!_fixed)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                collecting ? instalmentsWords.formCollectText : instalmentsWords.formPayText,
                style: t.bodySmall?.copyWith(color: cash.muted),
              ),
            ),
          section(collecting ? instalmentsWords.formWhoPaysMe : instalmentsWords.formWhoIPay),
          _party(c, _other, first: true),
          for (final (i, g) in _guarantors.indexed) ...[
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 4),
              child: Row(
                children: [
                  Expanded(child: Text(_guarantors.length == 1 ? instalmentsWords.guarantor : instalmentsWords.formGuarantorNumber(i + 1), style: t.titleSmall?.copyWith(color: cash.muted))),
                  IconButton(
                    tooltip: instalmentsWords.formGuarantorRemove,
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => setState(() => _guarantors.removeAt(i).dispose()),
                  ),
                ],
              ),
            ),
            _party(c, g),
          ],
          if (_guarantors.length < 2)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _guarantors.add(_Party()..more = true)),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: Text(_guarantors.isEmpty ? instalmentsWords.formGuarantorAdd : instalmentsWords.formGuarantorAddAnother),
              ),
            ),
          section(instalmentsWords.formWhatFor),
          TextField(
            controller: _item,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: instalmentsWords.formThing, hintText: instalmentsWords.formThingHint, counterText: '', prefixIcon: const Icon(Icons.sell_outlined)),
          ),
          gap,
          TextField(
            controller: _serial,
            maxLength: 60,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: instalmentsWords.formSerial, hintText: instalmentsWords.formSerialHint, counterText: '', prefixIcon: const Icon(Icons.qr_code_2_rounded)),
          ),
          section(instalmentsWords.price),
          if (_fixed)
            PlanNotice(
              instalmentsWords.formPriceFixed(Fmt.money(_old!.plan.price)),
              icon: Icons.lock_outline_rounded,
            )
          else ...[
            Spot(
              'price',
              child: PlanMoneyField(_price, instalmentsWords.instalmentPrice, error: _priceError, helper: instalmentsWords.formPriceHelp, onChanged: (_) => _priced()),
            ),
            gap,
            PlanMoneyField(_advance, instalmentsWords.formAdvance, error: _advanceError, onChanged: (_) => _priced()),
          ],
          gap,
          PlanMoneyField(
            _cash,
            instalmentsWords.formCashPrice,
            onChanged: (_) => setState(() {}),
            helper: profit == null
                ? instalmentsWords.formCashPriceHelp
                : collecting
                ? instalmentsWords.formProfit(Fmt.money(profit))
                : instalmentsWords.formMoreThanCash(Fmt.money(profit)),
          ),
          if (!_fixed) ...[
            section(instalmentsWords.instalments),
            if (price > 0 && advance > 0 && _schedule.total > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PlanSum(instalmentsWords.formLeftForInstalments, Fmt.money(_schedule.total), strong: true),
              ),
            ScheduleEditor(_schedule, showProblem: _tried),
            if (advance > 0 && _advanceChanged) ...[
              section(collecting ? instalmentsWords.formAdvanceReceived : instalmentsWords.formAdvancePaid),
              MethodChips(_method, (m) => setState(() => _method = m)),
              gap,
              CashBookChoice(
                record: _record,
                book: _book,
                books: c.cashBooks,
                cashIn: collecting,
                none: instalmentsWords.noCashBook,
                onRecord: (v) => setState(() => _record = v),
                onBook: (a) => setState(() => _book = a),
              ),
            ],
          ],
          section(instalmentsWords.formMore),
          DayField(instalmentsWords.agreedOn, _start, (d) => setState(() => _start = d)),
          if (!collecting) ...[
            gap,
            Text(instalmentsWords.formRemindMe, style: t.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in const [1, 3, 7])
                  ChoiceChip(
                    label: Text(instalmentsWords.formRemindBefore(d)),
                    selected: _remind == d,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _remind = d),
                  ),
              ],
            ),
          ],
          gap,
          TextField(
            controller: _note,
            minLines: 1,
            maxLines: 5,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: instalmentsWords.formTerms,
              helperText: instalmentsWords.formTermsHelp,
              counterText: '',
              prefixIcon: const Icon(Icons.notes_rounded),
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
              label: _old == null ? instalmentsWords.savePlan : texts.save,
              icon: Icons.check_rounded,
              color: planColors(context).add,
              onTap: _saving || !c.canEdit ? null : _save,
            ),
          ),
        ),
      ),
    );
  }

  Widget _party(InstalmentController c, _Party p, {bool first = false}) {
    const gap = SizedBox(height: 14);
    final name = PersonNameField(
      controller: p.name,
      focusNode: p.focus,
      people: _old == null || !first ? c.book.people : const [],
      autofocus: first && _old == null && widget.person == null,
      error: p.nameError,
      onChanged: (_) => setState(() {
        p.nameError = null;
        if (_old == null || !first) p.drop();
      }),
      onPicked: (x) => setState(() => p.pick(x, c.book)),
      onContacts: () => _contacts(p),
    );
    final typed = p.name.text.trim().toLowerCase();
    final same = p.person != null || typed.isEmpty ? null : c.book.people.where((x) => x.name.trim().toLowerCase() == typed && p.adds(x, c.book)).firstOrNull;
    final before = p.before;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (first) Spot('name', child: name) else name,
        if (same != null) ...[
          const SizedBox(height: 10),
          PlanNotice(
            same.phone.isEmpty ? instalmentsWords.formSamePerson(same.name) : instalmentsWords.formSamePersonPhone(same.name, same.phone),
            action: TextButton(onPressed: () => setState(() => p.pick(same, c.book)), child: Text(instalmentsWords.formItIsThem)),
          ),
        ] else if (before != null && typed.isNotEmpty) ...[
          const SizedBox(height: 10),
          PlanNotice(
            instalmentsWords.formNotThem(before.$1.name),
            action: TextButton(onPressed: () => setState(p.restore), child: Text(instalmentsWords.formStillThem)),
          ),
        ],
        gap,
        TextField(
          controller: p.phone,
          keyboardType: TextInputType.phone,
          maxLength: 30,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: texts.phoneOptional, counterText: '', prefixIcon: const Icon(Icons.phone_outlined)),
        ),
        if (!p.more)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => p.more = true),
              icon: const Icon(Icons.badge_outlined, size: 18),
              label: Text(instalmentsWords.formMoreAbout),
            ),
          )
        else ...[
          gap,
          IdCardField(controller: p.card, helper: instalmentsWords.formCardHelp),
          gap,
          TextField(
            controller: p.address,
            maxLength: 200,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: instalmentsWords.addressOptional, counterText: '', prefixIcon: const Icon(Icons.place_outlined)),
          ),
          gap,
          TextField(
            controller: p.email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            maxLength: 200,
            onChanged: (_) => p.emailError == null ? null : setState(() => p.emailError = null),
            decoration: InputDecoration(labelText: texts.emailOptional, counterText: '', errorText: p.emailError, prefixIcon: const Icon(Icons.mail_outline_rounded)),
          ),
        ],
      ],
    );
  }
}
