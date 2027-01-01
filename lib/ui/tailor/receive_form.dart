import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/tailor_texts.dart';
import '../../state/settings_controller.dart';
import '../../state/tailor_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../dues/cash_book_choice.dart';
import '../dues/receipt_card.dart';
import '../entry/calculator_sheet.dart';
import '../widgets/common.dart';
import '../widgets/note_field.dart';
import 'tailor_widgets.dart';

/// Money on [orderId], or from [personId] with their oldest order paid first. Then its receipt.
Future<void> openReceiveForm(BuildContext context, {String? personId, String? orderId}) async {
  final c = context.read<TailorController>();
  final receipt = await openAdaptive<String>(
    context,
    ChangeNotifierProvider.value(value: c, child: _ReceiveForm(personId: personId, orderId: orderId)),
    height: 840,
  );
  if (receipt != null && context.mounted) await showTailorReceipt(context, receipt, fresh: true);
}

class _ReceiveForm extends StatefulWidget {
  final String? personId;
  final String? orderId;

  const _ReceiveForm({this.personId, this.orderId});

  @override
  State<_ReceiveForm> createState() => _ReceiveFormState();
}

class _ReceiveFormState extends State<_ReceiveForm> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _noteFocus = FocusNode();
  final _search = TextEditingController();
  String? _personId;

  /// The one order it is for, or null for the oldest first.
  String? _orderId;
  DateTime _date = DateTime.now();
  PayMethod _method = PayMethod.cash;
  bool _record = false;
  Account? _book;
  List<String> _notes = const [];
  String? _error;
  bool _saving = false;

  TailorController get _c => context.read<TailorController>();

  ClientState? get _due {
    final d = _personId == null ? null : _c.book.customer(_personId!);
    return d == null || !d.owing ? null : d;
  }

  OrderState? get _order => _orderId == null ? null : _c.book.order(_orderId!);

  double get _owed => _order?.balance ?? _due?.owed ?? 0;

  @override
  void initState() {
    super.initState();
    final dues = _c.book.dues;
    final order = widget.orderId == null ? null : _c.book.order(widget.orderId!);
    _orderId = order != null && order.owing ? order.id : null;
    final asked = order?.order.personId ?? widget.personId;
    // An order may outlive its customer, deleted on another device: it is still paid as itself.
    _personId = dues.any((d) => d.id == asked) ? asked : (asked == null && dues.length == 1 ? dues.first.id : null);
    _fill();
    _c.lastCashBook().then((last) {
      if (!mounted) return;
      setState(() {
        _book = last ?? _c.cashBooks.firstOrNull;
        _record = last != null;
      });
    });
    _c.notes().then((n) {
      if (mounted) setState(() => _notes = n);
    });
  }

  void _fill() {
    _error = null;
    _amount.text = _owed < 0.005 ? '' : plainMoney(_owed);
  }

  @override
  void dispose() {
    for (final c in [_amount, _note, _search]) {
      c.dispose();
    }
    _noteFocus.dispose();
    super.dispose();
  }

  Future<void> _calculator() async {
    final v = await showCalculator(context, initial: _amount.text);
    if (v == null || !mounted) return;
    setState(() {
      _amount.text = plainMoney(double.parse(v.toStringAsFixed(2)));
      _error = null;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: now);
    if (d != null) setState(() => _date = DateTime(d.year, d.month, d.day, now.hour, now.minute));
  }

  Future<void> _save() async {
    final person = _order?.order.personId ?? _due?.id;
    if (_saving || person == null) return;
    final amount = typedMoney(_amount);
    setState(() {
      _error = amount <= 0
          ? tailorWords.amountReceivedMissing
          : (amount * 100).round() > (_owed * 100).round()
          ? tailorWords.payOver(Fmt.money(_owed))
          : null;
    });
    if (_error != null) return;
    setState(() => _saving = true);
    String? receipt;
    await tailorTry(
      context,
      () async => receipt = await _c.receive(
        orderId: _orderId,
        personId: person,
        amount: amount,
        money: (at: _date, method: _method, note: _note.text, cashBook: _record ? (_book ?? _c.cashBooks.firstOrNull)?.id : null),
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (receipt != null) Navigator.pop(context, receipt);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    final dues = c.book.dues;
    final d = _due;
    final owing = d == null ? const <OrderState>[] : [for (final o in d.orders.reversed) if (o.owing) o];
    final q = _search.text;
    final found = q.trim().isEmpty ? dues : [for (final x in c.book.find(q)) if (x.owing) x];
    final amount = typedMoney(_amount);
    final fits = amount > 0 && (amount * 100).round() <= (_owed * 100).round();
    final order = _order;
    final payable = d != null || order != null;
    final owed = d?.owed ?? order?.balance ?? 0;
    final split = !payable || !fits ? const <(OrderState, double)>[] : (order != null ? [(order, amount)] : c.book.allocate(d!.id, amount));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tailorWords.receive),
            Text(d?.name ?? order?.name ?? c.shop, style: t.labelSmall),
          ],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 16),
        children: [
          if (dues.isEmpty && !payable)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(tailorWords.owedNobody, style: t.bodyMedium, textAlign: TextAlign.center),
            ),
          if (dues.isNotEmpty && (!payable || (widget.personId == null && widget.orderId == null))) ...[
            Text(tailorWords.receiveFrom, style: t.labelLarge),
            const SizedBox(height: 8),
            if (dues.length > 6) ...[
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(hintText: tailorWords.searchHint, prefixIcon: const Icon(Icons.search_rounded), isDense: true),
              ),
              const SizedBox(height: 8),
            ],
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in found.take(24))
                  ChoiceChip(
                    label: Text('${o.name}  ${Fmt.money(o.owed)}'),
                    selected: o.id == _personId,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _personId = o.id;
                      _orderId = null;
                      _fill();
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 18),
          ],
          if (payable) ...[
            if (d != null && owing.length > 1) ...[
              Text(tailorWords.receiveFor, style: t.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (id, label) in [
                    (null, tailorWords.receiveAllOrders(Fmt.money(d.owed))),
                    for (final o in owing) (o.id, tailorWords.receiveOrder(o.number, Fmt.money(o.balance))),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _orderId == id,
                      showCheckmark: false,
                      onSelected: (_) => setState(() {
                        _orderId = id;
                        _fill();
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 18),
            ],
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/×÷−]'))],
              style: t.headlineMedium?.copyWith(color: cash.inText),
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: tailorWords.amountReceived,
                labelStyle: TextStyle(color: cash.inText, fontWeight: FontWeight.w600),
                floatingLabelStyle: TextStyle(color: cash.inText, fontWeight: FontWeight.w600),
                prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
                errorText: _error,
                errorMaxLines: 2,
                helperText: _order != null
                    ? tailorWords.receiveOwesOrder(_order!.number, Fmt.money(_owed))
                    : owing.length == 1
                    ? tailorWords.receiveOwesOne(Fmt.money(_owed), owing.first.number, Fmt.dayShort(d!.owingSince!))
                    : tailorWords.receiveOwesMany(owing.length, Fmt.money(_owed), Fmt.dayShort(d!.owingSince!)),
                helperMaxLines: 2,
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  borderSide: BorderSide(color: cash.inText, width: 1.5),
                ),
                suffixIcon: IconButton(tooltip: texts.calculator, icon: const Icon(Icons.calculate_outlined), onPressed: _calculator),
              ),
            ),
            if (split.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_order == null && owing.length > 1) ...[
                        Text(tailorWords.receiveOldest, style: t.labelMedium?.copyWith(color: cash.muted)),
                        const SizedBox(height: 4),
                      ],
                      for (final (o, part) in split)
                        TailorSum(
                          ((part * 100).round() < (o.balance * 100).round() ? tailorWords.receivePart : tailorWords.orderAndDay)(
                            o.number,
                            Fmt.dayShort(o.order.takenOn),
                          ),
                          Fmt.money(part),
                        ),
                      if (owed - amount >= 0.005) TailorSum(tailorWords.receiveStill, Fmt.money(owed - amount), color: cash.outText),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            MethodChips(_method, (m) => setState(() => _method = m)),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(AppTheme.radius),
              child: InputDecorator(
                decoration: InputDecoration(labelText: tailorWords.receivedOn, prefixIcon: const Icon(Icons.calendar_today_outlined)),
                child: Text(Fmt.day(_date)),
              ),
            ),
            const SizedBox(height: 14),
            NoteField(controller: _note, focusNode: _noteFocus, notes: _notes, label: tailorWords.noteOptional, hint: tailorWords.receiveNoteHint),
            const SizedBox(height: 14),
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
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: DebtButton(
            label: tailorWords.receive,
            icon: collectIcon,
            color: tailorColors(context).collect,
            onTap: _saving || !payable || !c.canEdit ? null : _save,
          ),
        ),
      ),
    );
  }
}

class MethodChips extends StatelessWidget {
  final PayMethod method;
  final ValueChanged<PayMethod> onMethod;

  const MethodChips(this.method, this.onMethod, {super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(tailorWords.paidBy, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final m in PayMethod.values) ChoiceChip(label: Text(m.label), selected: method == m, showCheckmark: false, onSelected: (_) => onMethod(m)),
        ],
      ),
    ],
  );
}

/// Payments in a card, each opening its receipt. On an order's page only what it got is shown.
class ReceiptRows extends StatelessWidget {
  final List<TailorReceipt> receipts;
  final String? orderId;

  const ReceiptRows(this.receipts, {super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final r in receipts)
            ListTile(
              leading: Icon(collectIcon, color: cash.inText),
              title: Text(Fmt.dayShort(r.at)),
              subtitle: Text(
                [
                  r.method.label,
                  if (orderId == null)
                    tailorWords.receiptOrdersInside([for (final (o, _) in r.rows) o.number].join(texts.comma))
                  else if (r.rows.length > 1)
                    tailorWords.receiptPartOf(Fmt.money(r.amount)),
                  if (r.note.trim().isNotEmpty) r.note.trim(),
                ].join(texts.comma),
              ),
              trailing: Text(
                Fmt.money(orderId == null ? r.amount : r.rows.firstWhere((x) => x.$1.id == orderId).$2.amount),
                style: moneyStyle(t.titleSmall, color: cash.inText),
              ),
              onTap: () => showTailorReceipt(context, r.id),
            ),
        ],
      ),
    );
  }
}

Future<void> showTailorReceipt(BuildContext context, String receiptId, {bool fresh = false}) {
  final c = context.read<TailorController>();
  final settings = context.read<SettingsController>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: c),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: _ReceiptSheet(receiptId: receiptId, fresh: fresh),
    ),
  );
}

class _ReceiptSheet extends StatelessWidget {
  final String receiptId;
  final bool fresh;

  const _ReceiptSheet({required this.receiptId, required this.fresh});

  Future<void> _delete(BuildContext context, TailorReceipt r) async {
    final c = context.read<TailorController>();

    final ok = await confirm(
      context,
      title: tailorWords.receiptTakeTitle,
      message: [
        tailorWords.receiptTakeText(Fmt.money(r.amount), Fmt.dayShort(r.at), r.rows.first.$1.name),
        if (c.canTakeLine(r.entryId)) tailorWords.receiptTakeLine(c.lines[r.entryId]!.$1),
      ].join(' '),
      confirmLabel: tailorWords.receiptTake,
    );
    if (!ok || !context.mounted) return;
    await c.deleteReceipt(receiptId);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final r = c.book.receipt(receiptId);
    if (r == null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: EmptyState(icon: Icons.receipt_outlined, title: tailorWords.receiptTaken, message: tailorWords.receiptTakenText),
      );
    }
    final receipt = tailorPayment(r, c.book, shop: c.shop, pay: c.ledger.payOf(c.accountId));
    final line = r.entryId == null ? null : c.lines[r.entryId];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (fresh)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: cash.inText),
                    const SizedBox(width: 8),
                    Expanded(child: Text(tailorWords.receiptReceived(Fmt.money(r.amount)), style: t.titleMedium)),
                  ],
                ),
              ),
            ReceiptCard(receipt: receipt),
            if (line != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  line.$2 ? tailorWords.receiptLineGone(line.$1) : tailorWords.receiptLineIn(line.$1),
                  style: t.bodySmall?.copyWith(color: cash.muted),
                ),
              ),
            const SizedBox(height: 14),
            ReceiptButtons(
              receipt: receipt,
              person: r.rows.first.$1.person,
              color: tailorColors(context).add,
            ),
            if (c.canEdit && !fresh)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _delete(context, r),
                  style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
                  icon: const Icon(Icons.undo_rounded, size: 18),
                  label: Text(tailorWords.receiptTakeBack),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
