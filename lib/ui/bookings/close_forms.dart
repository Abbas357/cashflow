import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/bookings_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/booking_controller.dart';
import '../dues/cash_book_choice.dart';
import '../widgets/common.dart';
import 'booking_widgets.dart';

/// Back: late and damage charges, and the deposit given back. True when saved.
Future<bool> openReturnForm(BuildContext context, String bookingId) async {
  final c = context.read<BookingController>();
  final done = await openAdaptive<bool>(
    context,
    ChangeNotifierProvider.value(value: c, child: _ReturnForm(bookingId: bookingId)),
    height: 820,
  );
  return done ?? false;
}

/// Cancelled: what of the money paid is kept. True when saved.
Future<bool> openCancelForm(BuildContext context, String bookingId) async {
  final c = context.read<BookingController>();
  final done = await openAdaptive<bool>(
    context,
    ChangeNotifierProvider.value(value: c, child: _CancelForm(bookingId: bookingId)),
    height: 640,
  );
  return done ?? false;
}

String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

double _value(TextEditingController c) {
  final v = evaluateExpression(c.text);
  return v == null ? 0 : double.parse(v.toStringAsFixed(2));
}

Widget _moneyField(TextEditingController c, String label, {String? helper, VoidCallback? onChanged, IconData? icon}) => TextField(
  controller: c,
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/×÷−]'))],
  onChanged: (_) => onChanged?.call(),
  decoration: InputDecoration(
    labelText: label,
    prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
    prefixIcon: icon == null ? null : Icon(icon),
    helperText: helper,
    helperMaxLines: 2,
  ),
);

Widget _methods(BuildContext context, PayMethod method, ValueChanged<PayMethod> onChanged) => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
    for (final m in PayMethod.values)
      ChoiceChip(label: Text(m.label), selected: method == m, showCheckmark: false, onSelected: (_) => onChanged(m)),
  ],
);

/// It starts on in the cash book the deposit went into, so that it comes out of there again.
Widget _depositChoice(BookingController c, CashBookPick pick, StateSetter setState) => pick.choice(
  c.cashBooks,
  none: bookingsWords.receiveNoCashBook,
  words: (bookingsWords.depositAlsoOut, bookingsWords.depositAlsoOutText),
  setState: setState,
);

class _ReturnForm extends StatefulWidget {
  final String bookingId;

  const _ReturnForm({required this.bookingId});

  @override
  State<_ReturnForm> createState() => _ReturnFormState();
}

class _ReturnFormState extends State<_ReturnForm> {
  final _late = TextEditingController();
  final _damage = TextEditingController();
  final _damageNote = TextEditingController();
  final _back = TextEditingController();
  late DateTime _at;
  bool _lateTyped = false, _backTyped = false;
  PayMethod _method = PayMethod.cash;
  final _depositBook = CashBookPick();
  String? _error;
  bool _saving = false;

  BookingController get _c => context.read<BookingController>();

  BookingState? get _b => _c.booking(widget.bookingId);

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final b = _b;
    _at = b != null && !b.timed ? DateTime(now.year, now.month, now.day, now.hour, now.minute) : now;
    if (b != null) _depositBook.start(_c.depositBook(b), _c.cashBooks);
    _suggest();
  }

  @override
  void dispose() {
    for (final c in [_late, _damage, _damageNote, _back]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The late charge from the day it came back; the deposit back is what is held less what is still owed.
  void _suggest() {
    final b = _b;
    if (b == null) return;
    if (!_lateTyped) {
      final late = b.lateChargeAt(_at);
      _late.text = late < 0.005 ? '' : _plain(late);
    }
    if (!_backTyped) {
      final owed = math.max(0.0, b.total + _value(_late) + _value(_damage) - b.paymentsIn);
      final back = math.max(0.0, b.depositHeld - owed);
      _back.text = b.depositHeld < 0.005 ? '' : _plain(back);
    }
  }

  Future<void> _pickDay() async {
    final b = _b;
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _at,
      // Handed over early, it can come back before the booking's first day.
      firstDate: b == null ? DateTime(2000) : [dayOf(b.starts), dayOf(b.booking.outAt ?? b.starts), dayOf(_at)].reduce((x, y) => x.isBefore(y) ? x : y),
      lastDate: now,
      helpText: bookingsWords.cameBackOn,
    );
    if (d == null || !mounted) return;
    setState(() {
      _at = DateTime(d.year, d.month, d.day, _at.hour, _at.minute);
      _suggest();
    });
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_at));
    if (t == null || !mounted) return;
    setState(() {
      _at = DateTime(_at.year, _at.month, _at.day, t.hour, t.minute);
      _suggest();
    });
  }

  Future<void> _save() async {
    final b = _b;
    if (_saving || b == null) return;
    final back = _value(_back);
    setState(() => _error = (back * 100).round() > (b.depositHeld * 100).round() ? bookingsWords.returnDepositOver(Fmt.money(b.depositHeld)) : null);
    if (_error != null) return;
    setState(() => _saving = true);
    try {
      await _c.returned(
        b.booking,
        at: _at,
        late: _value(_late),
        damage: _value(_damage),
        damageNote: _damageNote.text,
        depositBack: back,
        method: _method,
        depositBook: _depositBook.chosen(_c.cashBooks),
      );
      if (mounted) Navigator.pop(context, true);
    } on BookingLocked catch (e) {
      if (mounted) toast(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bc = context.watch<BookingController>();
    final b = bc.booking(widget.bookingId);
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    if (b == null) return Scaffold(body: EmptyState(icon: Icons.event_busy_outlined, title: bookingsWords.notHere, message: bookingsWords.bookingGone));
    final late = lateLength(b.ends, _at, timed: b.timed);
    final charges = _value(_late) + _value(_damage);
    final total = b.total + charges;
    final kept = math.max(0.0, b.depositHeld - _value(_back));
    final owed = math.max(0.0, total - b.paymentsIn - kept);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(bookingsWords.returnTitle), Text('${b.name}${texts.comma}${b.things}', style: t.labelSmall)],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 16),
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _pickDay,
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  child: InputDecorator(
                    decoration: InputDecoration(labelText: bookingsWords.cameBackOn, prefixIcon: const Icon(Icons.event_available_outlined)),
                    child: Text(Fmt.dayShort(_at)),
                  ),
                ),
              ),
              if (b.timed) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 120,
                  child: InkWell(
                    onTap: _pickTime,
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                    child: InputDecorator(decoration: InputDecoration(labelText: bookingsWords.at), child: Text(Fmt.time(_at))),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            late.hours == 0
                ? (b.timed ? bookingsWords.returnOnTimeAt(Fmt.dayShort(b.ends), Fmt.time(b.ends)) : bookingsWords.returnOnTime(Fmt.dayShort(b.ends)))
                : b.timed && late.hours < 24
                ? bookingsWords.returnLateHours(late.hours)
                : bookingsWords.returnLateDays(late.days),
            style: t.bodySmall?.copyWith(color: late.hours == 0 ? c.muted : c.outText),
          ),
          const SizedBox(height: 16),
          _moneyField(
            _late,
            bookingsWords.returnLateCharge,
            icon: Icons.alarm_rounded,
            onChanged: () => setState(() {
              _lateTyped = true;
              _suggest();
            }),
          ),
          const SizedBox(height: 14),
          _moneyField(
            _damage,
            bookingsWords.returnDamage,
            icon: Icons.build_outlined,
            onChanged: () => setState(_suggest),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _damageNote,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: bookingsWords.returnDamageNote, hintText: bookingsWords.returnDamageNoteHint, isDense: true),
          ),
          if (b.depositHeld >= 0.005) ...[
            const SizedBox(height: 18),
            _moneyField(
              _back,
              bookingsWords.depositBack,
              icon: Icons.lock_open_rounded,
              helper: bookingsWords.returnDepositHelp(Fmt.money(b.depositHeld)),
              onChanged: () => setState(() {
                _backTyped = true;
                _error = null;
              }),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(_error!, style: t.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
              ),
            const SizedBox(height: 12),
            Text(bookingsWords.givenBackBy, style: t.labelLarge),
            const SizedBox(height: 8),
            _methods(context, _method, (m) => setState(() => _method = m)),
            if (_value(_back) >= 0.005 && bc.cashBooks.isNotEmpty) ...[
              const SizedBox(height: 14),
              _depositChoice(bc, _depositBook, setState),
            ],
          ],
          const SizedBox(height: 18),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  BookingSum(bookingsWords.booking, Fmt.money(b.total)),
                  if (charges >= 0.005) BookingSum(bookingsWords.returnLateDamage, Fmt.money(charges)),
                  BookingSum(bookingsWords.finalBill, Fmt.money(total), strong: true),
                  BookingSum(bookingsWords.paid, '-${Fmt.money(b.paymentsIn)}', color: c.inText),
                  if (kept >= 0.005) BookingSum(bookingsWords.returnDepositKept, '-${Fmt.money(kept)}', color: c.inText),
                  BookingSum(owed >= 0.005 ? bookingsWords.returnStillToPay : bookingsWords.paidInFull, Fmt.money(owed), strong: true, color: owed >= 0.005 ? c.outText : c.inText),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52), backgroundColor: bookingColors(context).add),
            onPressed: _saving || !bc.canEdit ? null : _save,
            icon: const Icon(Icons.assignment_turned_in_outlined),
            label: Text(bookingsWords.returnSave),
          ),
        ),
      ),
    );
  }
}

class _CancelForm extends StatefulWidget {
  final String bookingId;

  const _CancelForm({required this.bookingId});

  @override
  State<_CancelForm> createState() => _CancelFormState();
}

class _CancelFormState extends State<_CancelForm> {
  final _keep = TextEditingController();
  PayMethod _method = PayMethod.cash;
  final _depositBook = CashBookPick();
  String? _error;
  bool _saving = false;

  BookingController get _c => context.read<BookingController>();

  double get _paid {
    final b = _c.booking(widget.bookingId);
    return b == null ? 0 : b.paymentsIn - b.refunded;
  }

  @override
  void initState() {
    super.initState();
    final b = _c.booking(widget.bookingId);
    if (b != null) _depositBook.start(_c.depositBook(b), _c.cashBooks);
  }

  @override
  void dispose() {
    _keep.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final b = _c.booking(widget.bookingId);
    if (_saving || b == null) return;
    final keep = _value(_keep);
    setState(() => _error = (keep * 100).round() > (_paid * 100).round() ? bookingsWords.cancelKeptOver(Fmt.money(_paid)) : null);
    if (_error != null) return;
    setState(() => _saving = true);
    try {
      await _c.cancel(
        b.booking,
        at: DateTime.now(),
        keep: keep,
        method: _method,
        depositBook: _depositBook.chosen(_c.cashBooks),
      );
      if (mounted) Navigator.pop(context, true);
    } on BookingLocked catch (e) {
      if (mounted) toast(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bc = context.watch<BookingController>();
    final b = bc.booking(widget.bookingId);
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    if (b == null) return Scaffold(body: EmptyState(icon: Icons.event_busy_outlined, title: bookingsWords.notHere, message: bookingsWords.bookingGone));
    final paid = _paid;
    final keep = math.min(_value(_keep), paid);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(bookingsWords.cancelTitle), Text('${b.name}${texts.comma}${b.when}', style: t.labelSmall)],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 16),
        children: [
          Text(bookingsWords.cancelFree, style: t.bodyMedium),
          const SizedBox(height: 16),
          if (paid >= 0.005) ...[
            Text(bookingsWords.cancelWasPaid(Fmt.money(paid)), style: t.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(bookingsWords.cancelGiveAll),
                  selected: keep < 0.005,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _keep.text = ''),
                ),
                ChoiceChip(
                  label: Text(bookingsWords.cancelKeepAll),
                  selected: (keep - paid).abs() < 0.005,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _keep.text = _plain(paid)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _moneyField(_keep, bookingsWords.kept, helper: bookingsWords.cancelKeptHelp, onChanged: () => setState(() => _error = null)),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(_error!, style: t.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
              ),
            const SizedBox(height: 12),
            BookingSum(bookingsWords.givenBack, Fmt.money(paid - keep), color: c.outText),
            BookingSum(bookingsWords.cancelKeptIncome, Fmt.money(keep), color: c.inText),
          ] else
            Text(bookingsWords.cancelNothingPaid, style: t.bodyMedium?.copyWith(color: c.muted)),
          if (b.depositHeld >= 0.005) ...[
            const SizedBox(height: 12),
            BookingSum(bookingsWords.cancelDepositBack, Fmt.money(b.depositHeld), color: c.outText),
          ],
          if (paid - keep >= 0.005 || b.depositHeld >= 0.005) ...[
            const SizedBox(height: 16),
            Text(bookingsWords.givenBackBy, style: t.labelLarge),
            const SizedBox(height: 8),
            _methods(context, _method, (m) => setState(() => _method = m)),
            if (b.depositHeld >= 0.005 && bc.cashBooks.isNotEmpty) ...[
              const SizedBox(height: 14),
              _depositChoice(bc, _depositBook, setState),
            ],
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52), backgroundColor: AppTheme.errorColor),
            onPressed: _saving || !bc.canEdit ? null : _save,
            icon: const Icon(Icons.event_busy_outlined),
            label: Text(bookingsWords.bookingCancel),
          ),
        ),
      ),
    );
  }
}
