import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/tailor_texts.dart';
import '../../state/tailor_controller.dart';
import '../dues/cash_book_choice.dart';
import '../entry/attachments.dart';
import '../widgets/common.dart';
import 'customers.dart';
import 'measure_page.dart';
import 'order_pane.dart';
import 'receive_form.dart' show MethodChips;
import 'tailor_widgets.dart';

/// Who it is for first, then the order. The saved one is opened with [onSaved], else as a page.
Future<void> openNewOrder(BuildContext context, {String? personId, ValueChanged<String>? onSaved}) async {
  final who = personId ?? await chooseCustomer(context, title: tailorWords.orderWho);
  if (who == null || !context.mounted) return;
  final saved = await openOrderForm(context, personId: who);
  if (saved == null || !context.mounted) return;
  toast(context, tailorWords.orderSaved('${saved.number}'));
  onSaved == null ? openOrderPage(context, saved.id) : onSaved(saved.id);
}

/// A new order for [personId], or [orderId] changed.
Future<TailorOrder?> openOrderForm(BuildContext context, {String? personId, String? orderId}) {
  final c = context.read<TailorController>();
  return openAdaptive<TailorOrder>(
    context,
    ChangeNotifierProvider.value(value: c, child: OrderForm(personId: personId, orderId: orderId)),
    width: 720,
    height: 940,
  );
}

/// A photo from the camera or the gallery, kept on this device. Null when none was taken.
Future<String?> _takePhoto(BuildContext context) async {
  ImageSource? source = ImageSource.gallery;
  if (Attachments.hasCamera) {
    source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.photo_camera_outlined), title: Text(texts.photoTake), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(texts.photoChoose),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }
  if (source == null) return null;
  try {
    return await Attachments.pick(source);
  } on Object {
    if (context.mounted) toast(context, texts.photoFailed);
    return null;
  }
}

/// One garment being ordered.
class _Line {
  final TailorItem? old;
  final String garmentId;
  final String name;
  final price = TextEditingController();
  final note = TextEditingController();
  final cloth = TextEditingController();
  final colour = TextEditingController();
  int quantity = 1;
  String? setId;
  List<String> style = const [];

  /// Chosen here, and not come with the measurements.
  bool styled = false;
  ClothFrom from = ClothFrom.customer;
  String? photo;
  bool open = false;

  _Line(TailorGarment g) : old = null, garmentId = g.id, name = g.name {
    price.text = g.price < 0.005 ? '' : plainMoney(g.price);
  }

  _Line.of(TailorItem i, TailorSet? set) : old = i, garmentId = i.garmentId, name = i.name {
    price.text = plainMoney(i.price);
    note.text = i.note;
    cloth.text = i.clothAmount;
    colour.text = i.colour;
    quantity = i.quantity;
    setId = i.setId;
    style = i.style;
    styled = i.style.isNotEmpty && !listEquals(i.style, set?.style);
    from = i.clothFrom;
    photo = i.photo;
  }

  /// The style comes with the measurements until it is chosen here.
  void measured(TailorSet? s) {
    setId = s?.id;
    if (!styled) style = s?.style ?? const [];
  }

  int get cents => (typedMoney(price) * 100).round() * quantity;

  TailorItemDraft get draft => (
    id: old?.id,
    garmentId: garmentId,
    quantity: quantity,
    price: typedMoney(price),
    setId: setId,
    style: style,
    note: note.text,
    clothFrom: from,
    clothAmount: cloth.text,
    colour: colour.text,
    photo: photo,
  );

  void dispose() {
    for (final c in [price, note, cloth, colour]) {
      c.dispose();
    }
  }
}

class OrderForm extends StatefulWidget {
  final String? personId;
  final String? orderId;

  const OrderForm({super.key, this.personId, this.orderId});

  @override
  State<OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends State<OrderForm> {
  final _lines = <_Line>[];
  final _discount = TextEditingController();
  final _advance = TextEditingController();
  final _note = TextEditingController();
  late String _personId;
  late DateTime _taken;
  DateTime? _trial;
  late DateTime _delivery;
  bool _urgent = false;
  PayMethod _method = PayMethod.cash;
  bool _record = false;
  Account? _book;
  String? _linesError, _discountError, _advanceError, _trialError;
  bool _saving = false;

  TailorController get _c => context.read<TailorController>();

  OrderState? get _old => widget.orderId == null ? null : _c.book.order(widget.orderId!);

  @override
  void initState() {
    super.initState();
    final today = dayOf(DateTime.now());
    final old = _old;
    _personId = old?.order.personId ?? widget.personId!;
    _taken = old?.order.takenOn ?? today;
    _trial = old?.order.trialOn;
    _delivery = old?.order.deliveryOn ?? dayAfter(today, 7);
    if (old != null) {
      _urgent = old.order.urgent;
      _note.text = old.order.note;
      if (old.order.discount >= 0.005) _discount.text = plainMoney(old.order.discount);
      _lines.addAll([for (final i in old.items) _Line.of(i, _c.book.sets[i.setId])]);
    }
    _c.lastCashBook().then((last) {
      if (!mounted) return;
      setState(() {
        _book = last ?? _c.cashBooks.firstOrNull;
        _record = last != null;
      });
    });
  }

  @override
  void dispose() {
    for (final l in _lines) {
      l.dispose();
    }
    for (final c in [_discount, _advance, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _subtotal => _lines.fold(0, (s, l) => s + l.cents);

  int get _total => _subtotal - (typedMoney(_discount) * 100).round();

  void _add(TailorGarment g) => setState(() {
    _lines.add(_Line(g)..measured(_c.book.customer(_personId)?.latest(g.id)));
    _linesError = null;
  });

  Future<void> _customer() async {
    final id = await chooseCustomer(context, title: tailorWords.orderWhoFor);
    if (id == null || !mounted || id == _personId) return;
    final before = _personId;
    setState(() {
      _personId = id;
      for (final l in _lines) {
        // What is being made, or was measured on someone else on purpose, keeps its measurements.
        final begun = l.old != null && l.old!.stage != TailorStage.taken;
        final theirs = l.setId == null || _c.book.sets[l.setId]?.personId == before;
        if (theirs && !begun) l.measured(_c.book.customer(id)?.latest(l.garmentId));
      }
    });
  }

  Future<void> _measure(_Line l) async {
    final set = await openMeasure(context, personId: _personId, garmentId: l.garmentId);
    if (set != null && mounted) setState(() => l.measured(set));
  }

  /// Whose measurements, and which of them.
  Future<void> _which(_Line l) async {
    final sets = _c.book.customer(_personId)?.setsFor(l.garmentId).toList() ?? const <TailorSet>[];
    final pick = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: 520, maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(tailorWords.orderMeasurementsFor(l.name), style: Theme.of(ctx).textTheme.titleMedium),
            ),
            for (final (i, s) in sets.indexed)
              ListTile(
                leading: Icon(l.setId == s.id ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded),
                title: Text(Fmt.day(s.day)),
                subtitle: Text(i == 0 ? tailorWords.setLatest : tailorWords.setEarlierOne),
                onTap: () => Navigator.pop(ctx, s.id),
              ),
            ListTile(leading: const Icon(measureIcon), title: Text(tailorWords.measureTakeNew), onTap: () => Navigator.pop(ctx, 'new')),
            ListTile(
              leading: const Icon(Icons.people_outline_rounded),
              title: Text(tailorWords.setOther),
              subtitle: Text(tailorWords.setOtherHelp),
              onTap: () => Navigator.pop(ctx, 'other'),
            ),
            if (l.setId != null)
              ListTile(leading: const Icon(Icons.block_rounded), title: Text(texts.none), onTap: () => Navigator.pop(ctx, 'none')),
          ],
        ),
      ),
    );
    if (pick == null || !mounted) return;
    switch (pick) {
      case 'new':
        await _measure(l);
      case 'none':
        setState(() => l.measured(null));
      case 'other':
        final id = await chooseCustomer(context, title: tailorWords.setWhose);
        if (id == null || !mounted) return;
        final set = _c.book.customer(id)?.latest(l.garmentId);
        if (set == null) {
          toast(context, switch (_c.book.customer(id)?.name) { final name? => tailorWords.setNobodyFor(name, l.name), null => tailorWords.setNoneFor(l.name) });
        } else {
          setState(() => l.measured(set));
        }
      default:
        setState(() => l.measured(_c.book.sets[pick]));
    }
  }

  Future<DateTime?> _pick(DateTime initial, {DateTime? first, DateTime? last, required String help}) {
    final from = first ?? DateTime(2000), to = last ?? DateTime(DateTime.now().year + 5);
    return showDatePicker(
      context: context,
      initialDate: initial.isBefore(from) ? from : (initial.isAfter(to) ? to : initial),
      firstDate: from,
      lastDate: to,
      helpText: help,
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    final paid = ((_old?.paid ?? 0) * 100).round();
    final advance = (typedMoney(_advance) * 100).round();
    setState(() {
      _linesError = _lines.isEmpty ? tailorWords.orderGarmentMissing : null;
      _discountError = _total < 0
          ? tailorWords.orderDiscountOver
          : _total < paid
          ? tailorWords.orderPaidOver(Fmt.money(paid / 100))
          : null;
      _advanceError = advance > _total && _total >= 0 ? tailorWords.orderAdvanceOver(Fmt.money(_total / 100)) : null;
      _trialError = _trial != null && _trial!.isAfter(_delivery) ? tailorWords.orderTrialLate : null;
    });
    if ([_linesError, _discountError, _advanceError, _trialError].any((e) => e != null)) {
      toast(context, [_linesError, _trialError, _discountError, _advanceError].nonNulls.first);
      return;
    }
    setState(() => _saving = true);
    TailorOrder? saved;
    await tailorTry(
      context,
      () async => saved = await _c.saveOrder(
        id: widget.orderId,
        personId: _personId,
        takenOn: _taken,
        trialOn: _trial,
        deliveryOn: _delivery,
        urgent: _urgent,
        discount: typedMoney(_discount),
        note: _note.text,
        items: [for (final l in _lines) l.draft],
        advance: advance / 100,
        money: (at: DateTime.now(), method: _method, note: tailorWords.advance, cashBook: _record ? (_book ?? _c.cashBooks.firstOrNull)?.id : null),
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved != null) Navigator.pop(context, saved);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 14.0 : 24.0;
    final old = _old;
    final client = c.book.customer(_personId);
    final advance = old == null ? typedMoney(_advance) : 0.0;
    final paid = old?.paid ?? 0;
    final left = (_total - (advance * 100).round() - (paid * 100).round()) / 100;
    final pieces = _lines.fold(0, (n, l) => n + l.quantity);

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(title, style: t.titleSmall?.copyWith(color: cash.muted)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(old == null ? tailorWords.orderNew : tailorWords.orderEdit(old.number)),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 8, side, 24),
        children: [
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: NumberBadge(tailorWords.numberShort, client == null || client.number.isEmpty ? '-' : client.number, tailorTone(context)),
              title: Text(client?.name ?? tailorWords.customer, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              subtitle: client == null || (client.person.phone.isEmpty && !client.owing)
                  ? null
                  : Text([if (client.person.phone.isNotEmpty) client.person.phone, if (client.owing) tailorWords.customerOwes(Fmt.money(client.owed))].join('  ·  ')),
              trailing: TextButton(onPressed: _customer, child: Text(texts.change)),
            ),
          ),
          section(texts.reportGarments),
          for (final l in _lines) _lineCard(c, l),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in c.book.made)
                ActionChip(avatar: const Icon(Icons.add_rounded, size: 18), label: Text(g.name), onPressed: () => _add(g)),
            ],
          ),
          if (_linesError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(_linesError!, style: t.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
            ),
          section(tailorWords.deliveryDay),
          _deliveryStrip(c.book),
          const SizedBox(height: 10),
          _promised(c.book, pieces),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _dayBox(
                  tailorWords.trialOptional,
                  _trial,
                  error: _trialError,
                  onTap: () async {
                    final d = await _pick(_trial ?? dayAfter(_delivery, -2), first: _taken, last: _delivery, help: tailorWords.trialDay);
                    if (d != null) setState(() => _trial = dayOf(d));
                  },
                  onClear: _trial == null ? null : () => setState(() => _trial = null),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _dayBox(
                  tailorWords.takenOn,
                  _taken,
                  onTap: () async {
                    final d = await _pick(_taken, last: DateTime.now(), help: tailorWords.takenDay);
                    if (d == null) return;
                    setState(() {
                      _taken = dayOf(d);
                      if (_delivery.isBefore(_taken)) _delivery = _taken;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _urgent,
            onChanged: (v) => setState(() => _urgent = v),
            title: Text(tailorWords.urgent),
            subtitle: Text(tailorWords.urgentHelp),
          ),
          TextField(
            controller: _note,
            minLines: 1,
            maxLines: 3,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: tailorWords.noteOptional, helperText: tailorWords.orderNoteHelp, counterText: ''),
          ),
          section(tailorWords.money),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TailorMoneyField(_discount, tailorWords.discountOptional, error: _discountError, onChanged: (_) => setState(() => _discountError = null)),
              ),
              if (old == null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: TailorMoneyField(_advance, tailorWords.advanceNow, error: _advanceError, onChanged: (_) => setState(() => _advanceError = null)),
                ),
              ],
            ],
          ),
          if (advance >= 0.005) ...[
            const SizedBox(height: 14),
            MethodChips(_method, (m) => setState(() => _method = m)),
            const SizedBox(height: 12),
            CashBookChoice(
              record: _record,
              book: _book,
              books: c.cashBooks,
              cashIn: true,
              none: tailorWords.cashBookNone,
              onRecord: (v) => setState(() => _record = v),
              onBook: (a) => setState(() => _book = a),
            ),
          ],
          const SizedBox(height: 14),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  TailorSum(pieces == 0 ? texts.reportGarments : piecesText(pieces), Fmt.money(_subtotal / 100)),
                  if (typedMoney(_discount) >= 0.005) TailorSum(tailorWords.discount, '-${Fmt.money(typedMoney(_discount))}'),
                  TailorSum(texts.total, Fmt.money(_total < 0 ? 0 : _total / 100), strong: true),
                  if (paid >= 0.005) TailorSum(tailorWords.orderPaidBefore, '-${Fmt.money(paid)}', color: cash.inText),
                  if (advance >= 0.005) TailorSum(tailorWords.advance, '-${Fmt.money(advance)}', color: cash.inText),
                  TailorSum(tailorWords.balance, Fmt.money(left < 0 ? 0 : left), strong: true, color: left >= 0.005 ? cash.outText : null),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: tailorColors(context).add, foregroundColor: Colors.white),
            onPressed: _saving || !c.canEdit ? null : _save,
            child: Text(old == null ? tailorWords.orderSave : texts.saveChanges),
          ),
        ),
      ),
    );
  }

  Widget _dayBox(String label, DateTime? day, {required VoidCallback onTap, VoidCallback? onClear, String? error}) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppTheme.radius),
    child: InputDecorator(
      isEmpty: day == null,
      decoration: InputDecoration(
        labelText: label,
        errorText: error,
        errorMaxLines: 2,
        suffixIcon: onClear == null
            ? const Icon(Icons.event_outlined, size: 20)
            : IconButton(tooltip: tailorWords.trialNone, icon: const Icon(Icons.close_rounded, size: 20), onPressed: onClear),
      ),
      child: Text(day == null ? '' : Fmt.dayShort(day), maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );

  /// The coming days, each with the pieces already promised for it.
  Widget _deliveryStrip(TailorBook book) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final tone = tailorTone(context);
    final today = dayOf(DateTime.now());
    final first = _taken.isAfter(today) ? _taken : today;
    final days = [for (var i = 0; i < 21; i++) dayAfter(first, i)];
    final other = !days.contains(_delivery);
    Widget box({required bool on, required Widget child, required VoidCallback onTap, double width = 62}) => Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Material(
        color: on ? tone.withValues(alpha: 0.18) : Colors.transparent,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: on ? tone : cash.hairline, width: on ? 1.6 : 1),
          borderRadius: BorderRadius.circular(11),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: SizedBox(width: width, child: child)),
      ),
    );
    return SizedBox(
      height: 72,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          box(
            on: other,
            width: 84,
            onTap: () async {
              final d = await _pick(_delivery, first: _taken, help: tailorWords.deliveryDay);
              if (d != null) setState(() => _delivery = dayOf(d));
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_outlined, size: 20, color: other ? tone : null),
                const SizedBox(height: 3),
                Text(other ? Fmt.dayShort(_delivery) : tailorWords.dayOther, style: t.labelSmall?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          for (final d in days)
            box(
              on: d == _delivery,
              onTap: () => setState(() => _delivery = d),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(d == today ? texts.today : Fmt.weekdayShort(d.weekday), style: t.labelSmall?.copyWith(color: cash.muted)),
                  Text(dayMonth(d), style: t.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                  Text(
                    switch (book.promisedOn(d, except: widget.orderId)) {
                      0 => tailorWords.dayFree,
                      final n => piecesText(n),
                    },
                    style: t.labelSmall?.copyWith(color: book.promisedOn(d, except: widget.orderId) == 0 ? cash.muted : tone),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _promised(TailorBook book, int pieces) {
    final n = book.promisedOn(_delivery, except: widget.orderId);
    return Text(
      n == 0
          ? tailorWords.promisedNone(Fmt.day(_delivery))
          : pieces > 0 ? tailorWords.promisedWith(n, Fmt.day(_delivery), n + pieces) : tailorWords.promised(n, Fmt.day(_delivery)),
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
    );
  }

  Widget _lineCard(TailorController c, _Line l) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final book = c.book;
    final g = book.garment(l.garmentId);
    final set = l.setId == null ? null : book.sets[l.setId];
    final given = l.old?.stage == TailorStage.delivered;
    final whose = set == null || set.personId == _personId ? null : book.customer(set.personId)?.name ?? tailorWords.customerAnother;
    final about = [
      if (l.style.isNotEmpty) l.style.join(texts.comma),
      [l.from.label, l.cloth.text.trim(), l.colour.text.trim()].where((s) => s.isNotEmpty).join(texts.comma),
      if (l.note.text.trim().isNotEmpty) l.note.text.trim(),
      if (l.photo != null) tailorWords.photoInside,
    ].join('  ·  ');

    return Card(
      key: ObjectKey(l),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l.name, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                if (given)
                  Padding(padding: const EdgeInsets.all(8), child: TailorPill(tailorWords.delivered, cash.muted, icon: Icons.done_all_rounded))
                else
                  IconButton(
                    tooltip: texts.remove,
                    onPressed: () => setState(() {
                      _lines.remove(l);
                      WidgetsBinding.instance.addPostFrameCallback((_) => l.dispose());
                    }),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
              ],
            ),
            Row(
              children: [
                IconButton.outlined(
                  tooltip: tailorWords.fewer,
                  onPressed: l.quantity <= 1 ? null : () => setState(() => l.quantity--),
                  icon: const Icon(Icons.remove_rounded, size: 20),
                ),
                SizedBox(
                  width: 44,
                  child: Text('${l.quantity}', textAlign: TextAlign.center, style: moneyStyle(t.titleLarge, weight: FontWeight.w800)),
                ),
                IconButton.outlined(
                  tooltip: tailorWords.another,
                  onPressed: l.quantity >= 999 ? null : () => setState(() => l.quantity++),
                  icon: const Icon(Icons.add_rounded, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(child: TailorMoneyField(l.price, l.quantity == 1 ? tailorWords.price : tailorWords.priceOne, dense: true, onChanged: (_) => setState(() {}))),
                const SizedBox(width: 6),
              ],
            ),
            const SizedBox(height: 8),
            _strip(
              icon: measureIcon,
              tone: set == null ? warnColor(context) : null,
              text: set == null
                  ? tailorWords.setNone
                  : whose == null ? tailorWords.measuredOn(Fmt.dayShort(set.day)) : tailorWords.measuredOnOf(Fmt.dayShort(set.day), whose),
              onTap: () => _which(l),
              action: TextButton(onPressed: () => _measure(l), child: Text(set == null ? tailorWords.measureNow : tailorWords.measureNew)),
            ),
            _strip(
              icon: Icons.checkroom_rounded,
              text: about,
              onTap: () => setState(() => l.open = !l.open),
              action: Padding(
                padding: const EdgeInsets.all(10),
                child: Icon(l.open ? Icons.expand_less_rounded : Icons.expand_more_rounded, semanticLabel: l.open ? texts.close : tailorWords.orderDetails),
              ),
            ),
            if (l.open) ..._details(l, g),
          ],
        ),
      ),
    );
  }

  Widget _strip({required IconData icon, required String text, required VoidCallback onTap, required Widget action, Color? tone}) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Row(
      children: [
        const SizedBox(width: 4),
        Icon(icon, size: 19, color: tone ?? context.cash.muted),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: tone)),
        ),
        action,
      ],
    ),
  );

  List<Widget> _details(_Line l, TailorGarment? g) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Text(text, style: t.labelLarge),
    );
    return [
      if ((g?.styles.isNotEmpty ?? false) || l.style.isNotEmpty) ...[
        label(tailorWords.style),
        StyleChips(
          offered: g?.styles ?? const [],
          chosen: l.style,
          onChanged: (s) => setState(() {
            l.style = s;
            l.styled = true;
          }),
        ),
      ],
      label(tailorWords.cloth),
      Wrap(
        spacing: 8,
        children: [
          for (final f in ClothFrom.values)
            ChoiceChip(label: Text(f.label), selected: l.from == f, showCheckmark: false, onSelected: (_) => setState(() => l.from = f)),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: l.cloth,
              maxLength: 60,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: tailorWords.clothAmount, hintText: tailorWords.clothAmountHint, counterText: '', isDense: true),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: l.colour,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: tailorWords.clothColour, counterText: '', isDense: true),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      const SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.only(right: 6),
        child: TextField(
          controller: l.note,
          minLines: 1,
          maxLines: 3,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: tailorWords.orderGarmentNote, counterText: '', isDense: true),
        ),
      ),
      if (Attachments.supported) ...[
        const SizedBox(height: 6),
        if (l.photo == null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () async {
                final path = await _takePhoto(context);
                if (path != null && mounted) setState(() => l.photo = path);
              },
              icon: const Icon(Icons.photo_camera_outlined, size: 18),
              label: Text(tailorWords.clothPhoto),
            ),
          )
        else
          ClothPhoto(l.photo!, onRemove: () => setState(() => l.photo = null)),
      ] else
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4),
          child: Text(tailorWords.clothPhotoWeb, style: t.bodySmall?.copyWith(color: cash.muted)),
        ),
    ];
  }
}
