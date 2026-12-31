import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/days.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/bills_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/todo_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../dues/cash_book_choice.dart';
import '../widgets/common.dart';
import 'todo_widgets.dart';

/// One tap when it has no amount; else a small form asks what it really was.
Future<void> finishTodo(BuildContext context, TodoState s, {bool part = false, double? amount}) async {
  final c = context.read<TodoController>();
  if (s.planned != null) {
    return openAdaptive<void>(
      context,
      ChangeNotifierProvider.value(value: c, child: _FinishForm(id: s.id, part: part, amount: amount)),
      height: 640,
    );
  }
  DateTime? next;
  if (!await todoTry(context, () async => next = await c.finish(s.id)) || !context.mounted) return;
  toastUndo(context, [billsWords.finishDone(s.item.title), ?nextText(next, s.today)].join(' '), () => c.reopen(s.id));
}

class _FinishForm extends StatefulWidget {
  final String id;
  final bool part;
  final double? amount;

  const _FinishForm({required this.id, required this.part, this.amount});

  @override
  State<_FinishForm> createState() => _FinishFormState();
}

class _FinishFormState extends State<_FinishForm> {
  final _amount = TextEditingController();
  late bool _part = widget.part;
  DateTime _day = dayOf(DateTime.now());
  bool _record = false;
  Account? _book;
  String? _error;
  bool _saving = false;

  TodoController get _c => context.read<TodoController>();
  TodoState? get _state => _c.book.state(widget.id);

  @override
  void initState() {
    super.initState();
    _fill();
    if (widget.amount case final amount?) _amount.text = plainMoney(amount);
    _c.lastCashBook().then((last) {
      if (mounted) setState(() => _book = last ?? _c.cashBooks.firstOrNull);
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _fill() {
    final left = _state?.left ?? 0;
    _amount.text = _part ? '' : plainMoney(left);
    _error = null;
  }

  Future<void> _pickDay() async {
    final d = await showDatePicker(context: context, initialDate: _day, firstDate: DateTime(2000), lastDate: DateTime.now());
    if (d != null) setState(() => _day = dayOf(d));
  }

  Future<void> _save() async {
    final s = _state;
    if (_saving || s == null) return;
    final amount = typedMoney(_amount);
    setState(() {
      _error = amount == null || (_part && amount <= 0) ? (_part ? billsWords.finishPartMissing : billsWords.finishAmountMissing) : null;
    });
    if (_error != null) return;
    setState(() => _saving = true);
    final c = _c;
    final book = _record && s.kind.entry != null ? (_book ?? c.cashBooks.firstOrNull)?.id : null;
    var finished = !_part;
    DateTime? next;
    final ok = await todoTry(context, () async {
      if (_part) {
        final r = await c.payPart(s.id, amount: amount!, day: _day, cashBook: book);
        finished = r.finished;
        next = r.next;
      } else {
        next = await c.finish(s.id, amount: amount!, day: _day, cashBook: book);
      }
    });
    if (!mounted) return;
    setState(() => _saving = false);
    if (!ok) return;
    if (finished) {
      toastUndo(context, [billsWords.finishDone(s.item.title), ?nextText(next, s.today)].join(' '), () => c.reopen(s.id));
    } else {
      toast(context, billsWords.finishPartDone(Fmt.money(amount!), Fmt.money(c.book.state(s.id)?.left ?? 0)));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TodoController>();
    final s = c.book.state(widget.id);
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    if (s == null || (!s.isOpen && !_saving)) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(icon: Icons.check_circle_outline_rounded, title: billsWords.finishNothing, message: billsWords.finishNothingText),
      );
    }
    final color = kindColor(context, s.kind);
    final amount = typedMoney(_amount);
    final after = amount == null ? null : ((s.paid + amount - (s.planned ?? 0)) * 100).round() / 100;
    final collect = s.kind == TodoKind.collect;
    final result = after == null
        ? null
        : _part
        ? (after < 0 ? billsWords.finishStillLeft(Fmt.money(-after)) : billsWords.finishNothingLeft)
        : after == 0
        ? null
        : after > 0
        ? billsWords.finishMore(Fmt.money(after))
        : (collect ? billsWords.finishNotCollected : billsWords.finishLess)(Fmt.money(-after));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(_part ? billsWords.part : billsWords.finish), Text(s.item.title, style: t.labelSmall, overflow: TextOverflow.ellipsis)],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 16),
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: false, icon: const Icon(Icons.done_all_rounded, size: 18), label: Text(billsWords.finishIt)),
              ButtonSegment(value: true, icon: const Icon(Icons.timelapse_rounded, size: 18), label: Text(billsWords.part)),
            ],
            selected: {_part},
            onSelectionChanged: (v) => setState(() {
              _part = v.first;
              _fill();
            }),
          ),
          const SizedBox(height: 18),
          TodoMoneyField(
            _amount,
            switch (s.kind) {
              TodoKind.buy => _part || s.paid > 0 ? billsWords.finishPaidNow : billsWords.finishCost,
              TodoKind.collect => billsWords.finishCollectedNow,
              TodoKind.pay => billsWords.finishPaidNow,
              TodoKind.other => texts.amount,
            },
            key: ValueKey(_part),
            color: color,
            autofocus: true,
            error: _error,
            helper: [
              billsWords.finishPlanned(Fmt.money(s.planned ?? 0)),
              if (s.paid > 0)
                collect
                    ? billsWords.finishCollectedBefore(Fmt.money(s.paid), Fmt.money(s.left))
                    : billsWords.finishPaidBefore(Fmt.money(s.paid), Fmt.money(s.left)),
            ].join('. '),
            onChanged: () => setState(() => _error = null),
            onSubmitted: _save,
          ),
          if (result != null)
            Padding(
              padding: const EdgeInsets.only(top: 10, left: 12),
              child: Text(
                result,
                style: t.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: _part || after! < 0 == !collect ? (_part ? cash.muted : cash.inText) : cash.outText,
                ),
              ),
            ),
          const SizedBox(height: 18),
          InkWell(
            onTap: _pickDay,
            borderRadius: BorderRadius.circular(AppTheme.radius),
            child: InputDecorator(
              decoration: InputDecoration(labelText: texts.on, prefixIcon: const Icon(Icons.calendar_today_outlined)),
              child: Text(todoDay(_day, s.today)),
            ),
          ),
          if (s.kind.entry != null) ...[
            const SizedBox(height: 14),
            CashBookChoice(
              record: _record,
              book: _book,
              books: c.cashBooks,
              cashIn: s.kind.entry!.isIn,
              none: billsWords.finishNoCashBook,
              words: (
                billsWords.finishRecord,
                billsWords.finishRecordText(s.kind.entry!.label),
              ),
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
            label: _part ? billsWords.finishPartSave : billsWords.finish,
            icon: finishIcon,
            color: todoColors(context).finish,
            onTap: _saving || !c.canEdit ? null : _save,
          ),
        ),
      ),
    );
  }
}
