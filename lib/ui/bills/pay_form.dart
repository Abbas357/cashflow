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
import '../dues/cash_book_choice.dart' show noCashBook;
import '../entry/calculator_sheet.dart';
import '../widgets/common.dart';
import '../widgets/note_field.dart';
import 'bills_widgets.dart';

/// With [choose], another bill that is due can be chosen in its place.
Future<void> openPayForm(BuildContext context, BillState bill, {bool choose = false}) async {
  final bills = context.read<BillsController>();
  final messenger = ScaffoldMessenger.of(context);
  final done = await openAdaptive<BillPayment>(
    context,
    ChangeNotifierProvider.value(
      value: bills,
      child: PayFormPage(billId: bill.bill.id, choose: choose),
    ),
    height: 800,
  );
  if (done == null) return;
  final s = bills.bill(done.billId);
  final next = s?.payable ?? false ? s!.nextDue : null;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          [
            (done.skipped ? billsWords.skipDone : billsWords.payDone)(s?.bill.name ?? billsWords.payDoneBill),
            if (next != null) billsWords.nextDue(Fmt.dayShort(next)),
          ].join(' '),
        ),
        // Gone by itself; the bill's history can still take it back.
        persist: false,
        duration: const Duration(seconds: 6),
        action: SnackBarAction(label: texts.undo, onPressed: () => bills.undo(done)),
      ),
    );
}

class PayFormPage extends StatefulWidget {
  final String billId;
  final bool choose;

  const PayFormPage({super.key, required this.billId, this.choose = false});

  @override
  State<PayFormPage> createState() => _PayFormPageState();
}

class _PayFormPageState extends State<PayFormPage> {
  late String _billId = widget.billId;
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _noteFocus = FocusNode();
  DateTime _date = DateTime.now();
  List<String> _notes = const [];
  bool _record = false;
  Account? _cashBook;
  String? _billError, _amountError;
  bool _saving = false;

  BillsController get _bills => context.read<BillsController>();

  static String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void initState() {
    super.initState();
    _choose(_billId);
    _bills.noteSuggestions().then((n) {
      if (mounted) setState(() => _notes = n);
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  /// A sync can settle the chosen bill meanwhile.
  BillState? get _bill {
    final s = _bills.bill(_billId);
    return s != null && s.payable ? s : null;
  }

  Account? get _book {
    final books = _bills.cashBooks;
    return books.where((a) => a.id == _cashBook?.id).firstOrNull ?? books.firstOrNull;
  }

  void _choose(String id) {
    _billId = id;
    _billError = null;
    _amountError = null;
    final s = _bill;
    _amount.text = s == null || s.bill.varies || s.expected < 0.005 ? '' : _plain(s.expected);
    if (s == null) return;
    final books = _bills.cashBooks;
    _cashBook ??= books.firstOrNull;
    _bills.lastCashBook(s.bill.id).then((last) {
      if (!mounted || _billId != id) return;
      setState(() {
        if (last != null) _cashBook = last;
        _record = last != null;
      });
    });
  }

  Future<void> _calculator() async {
    final v = await showCalculator(context, initial: _amount.text);
    if (v != null) {
      _amount.text = _plain(double.parse(v.toStringAsFixed(2)));
      setState(() => _amountError = null);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: now);
    if (d != null) setState(() => _date = DateTime(d.year, d.month, d.day, now.hour, now.minute));
  }

  Future<void> _save() async {
    if (_saving) return;
    final s = _bill;
    final v = evaluateExpression(_amount.text);
    final amount = v == null ? 0.0 : double.parse(v.toStringAsFixed(2));
    setState(() {
      _billError = s == null ? billsWords.payChoose : null;
      _amountError = amount <= 0 ? billsWords.payAmountMissing : null;
    });
    if (s == null || _amountError != null) return;
    setState(() => _saving = true);
    try {
      final paid = await _bills.pay(
        bill: s.bill,
        period: s.nextDue!,
        amount: amount,
        at: _date,
        note: _note.text,
        cashBook: _record ? _book : null,
      );
      if (mounted) Navigator.pop(context, paid);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _skip() async {
    final s = _bill;
    if (s == null || _saving) return;
    final ok = await confirm(
      context,
      title: billsWords.skipTitle(s.bill.name, Fmt.dayShort(s.nextDue!)),
      message: billsWords.skipText,
      confirmLabel: texts.skip,
      destructive: false,
    );
    if (!ok || !mounted || _saving || _bill?.nextDue != s.nextDue) return;
    setState(() => _saving = true);
    try {
      final skipped = await _bills.skip(bill: s.bill, period: s.nextDue!);
      if (mounted) Navigator.pop(context, skipped);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bills = context.watch<BillsController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final scheme = Theme.of(context).colorScheme;
    final colors = billColors(context);
    final side = context.isPhone ? 16.0 : 24.0;
    final s = _bill;
    final payable = bills.book.payable.toList();
    final amount = evaluateExpression(_amount.text);
    final books = bills.cashBooks;
    final last = s?.lastPaid;

    String? helper() {
      if (_amount.text.contains(RegExp(r'[+\-*/×÷−]')) && amount != null) return '= ${Fmt.number(amount)}';
      if (last == null) return s != null && s.bill.varies ? billsWords.payVaries : null;
      return billsWords.payLastTime(Fmt.money(last.amount), Fmt.dayShort(last.occurredAt));
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(billsWords.markPaid),
            Text(bills.ledger.current?.name ?? '', style: t.labelSmall),
          ],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 16),
        children: [
          if (widget.choose && payable.length > 1) ...[
            Text(billsWords.bill, style: t.labelLarge),
            const SizedBox(height: 8),
            Builder(
              builder: (context) {
                final chips = [
                  for (final b in payable)
                    ChoiceChip(
                      avatar: Icon(
                        billCategory(b.bill.category).$1,
                        size: 18,
                        color: b.bill.id == _billId ? null : tint(context, billCategory(b.bill.category).$3),
                      ),
                      label: Text(b.bill.name),
                      selected: b.bill.id == _billId,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _choose(b.bill.id)),
                    ),
                ];
                if (!context.isPhone) return Wrap(spacing: 8, runSpacing: 8, children: chips);
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      for (final (i, c) in chips.indexed) ...[if (i > 0) const SizedBox(width: 8), c],
                    ],
                  ),
                );
              },
            ),
            if (_billError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 12),
                child: Text(_billError!, style: t.bodySmall?.copyWith(color: scheme.error)),
              ),
            const SizedBox(height: 16),
          ],
          if (s == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(billsWords.homeNothingDue, style: t.bodyMedium, textAlign: TextAlign.center),
            )
          else ...[
            _DueLine(bill: s),
            const SizedBox(height: 18),
            TextField(
              controller: _amount,
              autofocus: s.bill.varies,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/×÷−]'))],
              style: t.headlineMedium?.copyWith(color: c.outText),
              onChanged: (_) => setState(() => _amountError = null),
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: billsWords.payAmount,
                labelStyle: TextStyle(color: c.outText, fontWeight: FontWeight.w600),
                floatingLabelStyle: TextStyle(color: c.outText, fontWeight: FontWeight.w600),
                prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
                errorText: _amountError,
                helperText: helper(),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  borderSide: BorderSide(color: c.outText, width: 1.5),
                ),
                suffixIcon: IconButton(
                  tooltip: texts.calculator,
                  icon: const Icon(Icons.calculate_outlined),
                  onPressed: _calculator,
                ),
              ),
            ),
            const SizedBox(height: 18),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(AppTheme.radius),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: billsWords.payOn,
                  prefixIcon: const Icon(Icons.calendar_today_outlined),
                ),
                child: Text(Fmt.day(_date)),
              ),
            ),
            const SizedBox(height: 14),
            NoteField(controller: _note, focusNode: _noteFocus, notes: _notes, label: texts.notesOptional),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: _record ? c.outText.withValues(alpha: 0.5) : c.hairline),
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    value: _record && books.isNotEmpty,
                    onChanged: books.isEmpty ? null : (v) => setState(() => _record = v),
                    secondary: Icon(Icons.menu_book_outlined, color: _record ? c.outText : c.muted),
                    title: Text(texts.cashBookAlsoOut),
                    subtitle: Text(
                      books.isEmpty
                          ? noCashBook(context, billsWords.payNoCashBook, shops: false)
                          : billsWords.payLineText,
                      style: t.bodySmall,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius)),
                  ),
                  if (_record && books.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: DropdownButtonFormField<String>(
                        key: ValueKey(_book?.id),
                        initialValue: _book?.id,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: texts.cashBookIn),
                        items: [
                          for (final a in books)
                            DropdownMenuItem(
                              value: a.id,
                              child: Text(a.name, overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: (id) => setState(() => _cashBook = books.firstWhere((a) => a.id == id)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: Row(
            children: [
              if (s != null && s.bill.every != BillEvery.once) ...[
                OutlinedButton.icon(
                  onPressed: _saving || !bills.canEdit ? null : _skip,
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 50)),
                  icon: const Icon(skipIcon, size: 18),
                  label: Text(texts.skip),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: DebtButton(
                  label: billsWords.markPaid,
                  icon: markPaidIcon,
                  color: colors.pay,
                  onTap: _saving || s == null || !bills.canEdit ? null : _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DueLine extends StatelessWidget {
  final BillState bill;

  const _DueLine({required this.bill});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final s = bill;
    final due = s.nextDue!;
    final days = s.daysLeft!;
    final late = s.overdueDays.length;
    final after = BillState.of(s.bill, [...s.payments, _pending(s)], now: s.today).nextDue;
    final next = after == null
        ? billsWords.payLast
        : days > 0
        ? billsWords.payEarly(Fmt.dayShort(after))
        : billsWords.payNext(Fmt.dayShort(after));
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: billStatusColor(context, s).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BillBadge(s.bill, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.bill.name, style: t.titleMedium, overflow: TextOverflow.ellipsis),
                    Text(texts.chartDue(Fmt.day(due)), style: t.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              BillStatusPill(s),
            ],
          ),
          const SizedBox(height: 10),
          Text(next, style: t.bodySmall?.copyWith(color: c.muted)),
          if (late > 1)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                billsWords.payOldest(late, Fmt.dayShort(due)),
                style: t.bodySmall?.copyWith(color: c.outText, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

  static BillPayment _pending(BillState s) => BillPayment(
    id: '',
    accountId: s.bill.accountId,
    billId: s.bill.id,
    period: s.nextDue!,
    occurredAt: s.today,
    createdBy: '',
    createdAt: s.today,
    updatedAt: s.today,
  );
}
