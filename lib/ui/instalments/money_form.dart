import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/instalments_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/instalment_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../dues/cash_book_choice.dart';
import '../entry/calculator_sheet.dart';
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';
import '../widgets/note_field.dart';
import 'instalment_widgets.dart';
import 'plan_receipt.dart';

enum _Act { pay, finish, charge, stop }

/// Money on [planId], or on the plan chosen first. Then its receipt.
Future<void> openPayForm(BuildContext context, {String? planId}) => _open(context, _Act.pay, planId);

Future<void> openFinishEarly(BuildContext context, String planId) => _open(context, _Act.finish, planId);

Future<void> openLateCharge(BuildContext context, String planId) => _open(context, _Act.charge, planId);

Future<void> openStopPlan(BuildContext context, String planId) => _open(context, _Act.stop, planId);

Future<void> _open(BuildContext context, _Act act, String? planId) async {
  final c = context.read<InstalmentController>();
  final done = await openAdaptive<(String, String?)>(
    context,
    ChangeNotifierProvider.value(value: c, child: _MoneyForm(act: act, planId: planId)),
    height: act == _Act.charge ? 620 : 840,
  );
  if (done == null || !context.mounted) return;
  if (done case (final plan, final receipt?)) return showPlanReceipt(context, plan, receipt, fresh: true);
  toast(context, act == _Act.charge ? instalmentsWords.chargeAdded : instalmentsWords.stopDone);
}

class _MoneyForm extends StatefulWidget {
  final _Act act;
  final String? planId;

  const _MoneyForm({required this.act, this.planId});

  @override
  State<_MoneyForm> createState() => _MoneyFormState();
}

class _MoneyFormState extends State<_MoneyForm> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _noteFocus = FocusNode();
  final _search = TextEditingController();
  late String? _planId = widget.planId ?? _only;
  DateTime _date = DateTime.now();
  PayMethod _method = PayMethod.cash;
  bool _record = false;
  Account? _book;
  List<String> _notes = const [];
  String? _error;
  bool _saving = false;

  InstalmentController get _c => context.read<InstalmentController>();
  _Act get _act => widget.act;

  String? get _only {
    final open = _c.book.open.toList();
    return open.length == 1 ? open.first.id : null;
  }

  PlanState? get _plan {
    final p = _planId == null ? null : _c.book.plan(_planId!);
    return p == null || !p.open ? null : p;
  }

  @override
  void initState() {
    super.initState();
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
    final p = _plan;
    _amount.text = _act != _Act.pay || p == null || p.suggested < 0.005 ? '' : plainMoney(p.suggested);
  }

  void _choose(String? id) => setState(() {
    _planId = id;
    _fill();
  });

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

  double _back(PlanState p) => p.payments.where((x) => x.kind == PlanMoneyKind.payment || x.kind == PlanMoneyKind.advance).fold(0.0, (s, x) => s + x.amount);

  String? _wrong(PlanState p, double amount) {
    final cents = planCents(amount);
    return switch (_act) {
      _Act.pay when cents <= 0 => p.collecting ? instalmentsWords.payEnterReceived : instalmentsWords.payEnterPaid,
      _Act.pay when cents > planCents(p.left) => instalmentsWords.payTooMuch(Fmt.money(p.left)),
      _Act.finish when cents > planCents(p.left) => instalmentsWords.payTooMuch(Fmt.money(p.left)),
      _Act.charge when cents <= 0 => instalmentsWords.chargeEnter,
      _Act.stop when cents > planCents(_back(p)) => p.collecting ? instalmentsWords.stopOnlyReceived(Fmt.money(_back(p))) : instalmentsWords.stopOnlyPaid(Fmt.money(_back(p))),
      _ => null,
    };
  }

  Future<void> _save() async {
    final p = _plan;
    if (_saving || p == null) return;
    final amount = typedMoney(_amount);
    setState(() => _error = _wrong(p, amount));
    if (_error != null) return;
    setState(() => _saving = true);
    final moves = _act == _Act.pay || (_act == _Act.finish ? p.left - amount >= 0.005 : _act == _Act.stop && amount > 0);
    final PlanMoney money = (at: _date, method: _method, note: _note.text, cashBook: moves && _record ? (_book ?? _c.cashBooks.firstOrNull)?.id : null);
    String? receipt;
    final ok = await planTry(context, () async {
      switch (_act) {
        case _Act.pay:
          receipt = await _c.pay(p.id, amount, money);
        case _Act.finish:
          receipt = await _c.finish(p.id, amount, money);
        case _Act.charge:
          await _c.charge(p.id, amount, money);
        case _Act.stop:
          await _c.stop(p.id, day: dayOf(_date), givenBack: amount, money: money);
      }
    });
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context, (p.id, receipt));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InstalmentController>();
    final t = Theme.of(context).textTheme;
    final side = context.isPhone ? 16.0 : 24.0;
    final p = _plan;
    final collecting = p?.collecting ?? c.book.collect.plans.any((x) => x.open);
    final title = switch (_act) {
      _Act.pay => collecting ? instalmentsWords.receivePayment : instalmentsWords.payInstalment,
      _Act.finish => instalmentsWords.finishEarly,
      _Act.charge => instalmentsWords.chargeTitle,
      _Act.stop => instalmentsWords.stopTitle,
    };
    final colors = planColors(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(title), Text(p == null ? c.shop : [p.name, p.title].join(texts.comma), maxLines: 1, overflow: TextOverflow.ellipsis, style: t.labelSmall)],
        ),
      ),
      body: p == null ? _chooser(c, side) : _fields(c, p, side),
      bottomNavigationBar: p == null
          ? null
          : SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
                child: DebtButton(
                  label: title,
                  icon: switch (_act) {
                    _Act.pay => moneyIcon(p.side),
                    _Act.finish => Icons.done_all_rounded,
                    _Act.charge => Icons.add_rounded,
                    _Act.stop => Icons.block_rounded,
                  },
                  color: switch (_act) {
                    _Act.pay || _Act.finish => collecting ? colors.collect : colors.pay,
                    _Act.charge => colors.add,
                    _Act.stop => AppTheme.errorColor,
                  },
                  onTap: _saving || !c.canEdit ? null : _save,
                ),
              ),
            ),
    );
  }

  Widget _chooser(InstalmentController c, double side) {
    final cash = context.cash;
    final found = [for (final p in c.book.shown(PlanFilter.all, _search.text)) if (p.open) p];
    final both = c.book.collect.plans.isNotEmpty && c.book.pay.plans.isNotEmpty;
    return LazyList(
      padding: EdgeInsets.fromLTRB(side, 12, side, 24).clearOfSystemBars(context),
      head: [
        TextField(
          controller: _search,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(hintText: instalmentsWords.searchHint, prefixIcon: const Icon(Icons.search_rounded), isDense: true),
        ),
        const SizedBox(height: 12),
        if (found.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(instalmentsWords.payNoneFound, textAlign: TextAlign.center, style: TextStyle(color: cash.muted)),
          ),
      ],
      count: found.length,
      row: (_, i) => CardRow(
        index: i,
        count: found.length,
        divider: Divider(height: 1, indent: 64, color: cash.hairline),
        child: PlanTile(found[i], sided: both, onTap: () => _choose(found[i].id)),
      ),
    );
  }

  /// What [amount] would pay, the oldest first.
  List<(PlanLine, double)> _pays(PlanState p, double amount) {
    var rest = planCents(amount);
    final out = <(PlanLine, double)>[];
    for (final l in p.unpaid) {
      if (rest <= 0) break;
      final part = rest < planCents(l.left) ? rest : planCents(l.left);
      out.add((l, part / 100));
      rest -= part;
    }
    return out;
  }

  Widget _fields(InstalmentController c, PlanState p, double side) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final amount = typedMoney(_amount);
    final collecting = p.collecting;
    // Money given back goes the other way.
    final cashIn = collecting != (_act == _Act.stop);
    final tone = switch (_act) {
      _Act.pay => cashIn ? cash.inText : cash.outText,
      _ => Theme.of(context).colorScheme.onSurface,
    };
    final fits = _wrong(p, amount) == null;
    final pays = _act == _Act.pay && fits ? _pays(p, amount) : const <(PlanLine, double)>[];
    final toPay = _act == _Act.finish ? (planCents(p.left) - planCents(amount)) / 100 : 0.0;
    final moves = _act == _Act.pay || _act == _Act.finish && toPay >= 0.005 || _act == _Act.stop && amount > 0;
    final now = DateTime.now();
    const gap = SizedBox(height: 14);

    return ListView(
      padding: EdgeInsets.fromLTRB(side, 12, side, 16),
      children: [
        if (_act == _Act.pay && widget.planId == null && c.book.open.length > 1)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(onPressed: () => _choose(null), icon: const Icon(Icons.arrow_back_rounded, size: 18), label: Text(instalmentsWords.payAnother)),
          ),
        if (_act != _Act.pay) ...[
          PlanNotice(switch (_act) {
            _Act.finish => instalmentsWords.finishText,
            _Act.charge => instalmentsWords.chargeText,
            _ => instalmentsWords.stopText,
          }),
          const SizedBox(height: 18),
        ],
        TextField(
          controller: _amount,
          autofocus: _act != _Act.pay && !context.isPhone,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [moneyLetters],
          style: _act == _Act.pay ? t.headlineMedium?.copyWith(color: tone) : t.titleLarge,
          onChanged: (_) => setState(() => _error = null),
          onSubmitted: (_) => _save(),
          decoration: InputDecoration(
            labelText: switch (_act) {
              _Act.pay => collecting ? instalmentsWords.payAmountReceived : instalmentsWords.payAmountPaid,
              _Act.finish => instalmentsWords.finishDiscount,
              _Act.charge => instalmentsWords.lateCharge,
              _Act.stop => instalmentsWords.stopBack,
            },
            labelStyle: _act == _Act.pay ? TextStyle(color: tone, fontWeight: FontWeight.w600) : null,
            floatingLabelStyle: _act == _Act.pay ? TextStyle(color: tone, fontWeight: FontWeight.w600) : null,
            prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
            errorText: _error,
            errorMaxLines: 2,
            helperText: _act == _Act.pay
                ? (p.dueNow >= 0.005 ? instalmentsWords.payDueAndLeft(Fmt.money(p.dueNow), Fmt.money(p.left)) : instalmentsWords.payLeft(Fmt.money(p.left)))
                : _act == _Act.stop
                ? (collecting ? instalmentsWords.stopReceived(Fmt.money(_back(p))) : instalmentsWords.stopPaid(Fmt.money(_back(p))))
                : null,
            helperMaxLines: 2,
            focusedBorder: _act == _Act.pay
                ? OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radius), borderSide: BorderSide(color: tone, width: 1.5))
                : null,
            suffixIcon: IconButton(tooltip: texts.calculator, icon: const Icon(Icons.calculate_outlined), onPressed: _calculator),
          ),
        ),
        if (_act == _Act.pay && planCents(p.left) != planCents(p.suggested)) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, v) in [
                if (p.next case final l? when planCents(l.left) != planCents(p.suggested)) (instalmentsWords.payOne, l.left),
                (p.dueNow >= 0.005 ? instalmentsWords.payAllDue : instalmentsWords.payNext, p.suggested),
                (instalmentsWords.payEverything, p.left),
              ])
                ActionChip(
                  label: Text('$label  ${Fmt.money(v)}'),
                  onPressed: () => setState(() {
                    _amount.text = plainMoney(v);
                    _error = null;
                  }),
                ),
            ],
          ),
        ],
        if (pays.isNotEmpty) ...[
          gap,
          _sums([
            Text(instalmentsWords.payOldestFirst, style: t.labelMedium?.copyWith(color: cash.muted)),
            const SizedBox(height: 4),
            for (final (l, part) in pays.take(6))
              PlanSum(
                planCents(part) < planCents(l.left) ? instalmentsWords.payPart(l.name, Fmt.dayShort(l.day)) : [l.name, Fmt.dayShort(l.day)].join(texts.comma),
                Fmt.money(part),
              ),
            if (pays.length > 6) PlanSum(instalmentsWords.payMore(pays.length - 6), Fmt.money(pays.skip(6).fold(0.0, (s, x) => s + x.$2))),
            const Divider(height: 14),
            PlanSum(instalmentsWords.leftAfter, Fmt.money((planCents(p.left) - planCents(amount)) / 100), strong: true),
          ]),
        ],
        if (_act == _Act.finish && fits) ...[
          gap,
          _sums([
            PlanSum(instalmentsWords.left, Fmt.money(p.left)),
            if (amount > 0) PlanSum(instalmentsWords.discount, '-${Fmt.money(amount)}'),
            PlanSum(collecting ? instalmentsWords.finishReceive : instalmentsWords.finishPay, Fmt.money(toPay), strong: true, color: collecting ? cash.inText : cash.outText),
          ]),
        ],
        if (_act == _Act.stop && fits) ...[
          gap,
          _sums([
            PlanSum(collecting ? instalmentsWords.stopKeep : instalmentsWords.stopHavePaid, Fmt.money((planCents(_back(p)) - planCents(amount)) / 100)),
            PlanSum(instalmentsWords.stopNotOwed, Fmt.money(p.left), strong: true),
          ]),
        ],
        const SizedBox(height: 16),
        if (moves) ...[
          MethodChips(_method, (m) => setState(() => _method = m)),
          const SizedBox(height: 16),
        ],
        DayField(
          switch (_act) {
            _Act.charge => instalmentsWords.chargeDueOn,
            _Act.stop => instalmentsWords.stopOn,
            _ => collecting ? instalmentsWords.payReceivedOn : instalmentsWords.payPaidOn,
          },
          _date,
          (d) => setState(() => _date = DateTime(d.year, d.month, d.day, now.hour, now.minute)),
          last: now,
        ),
        gap,
        NoteField(
          controller: _note,
          focusNode: _noteFocus,
          notes: _notes,
          label: _act == _Act.stop ? instalmentsWords.whyOptional : instalmentsWords.noteOptional,
          hint: _act == _Act.stop ? instalmentsWords.stopHint : instalmentsWords.noteHint,
        ),
        if (moves) ...[
          gap,
          CashBookChoice(
            record: _record,
            book: _book,
            books: c.cashBooks,
            cashIn: cashIn,
            none: instalmentsWords.noCashBook,
            onRecord: (v) => setState(() => _record = v),
            onBook: (a) => setState(() => _book = a),
          ),
        ],
      ],
    );
  }

  Widget _sums(List<Widget> rows) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
    ),
  );
}
