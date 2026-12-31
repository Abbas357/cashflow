import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../l10n/committee_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/committee_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../entry/calculator_sheet.dart';
import '../shop/shop_widgets.dart' show moneyStyle, warnColor;
import '../widgets/common.dart';
import 'committee_widgets.dart';

Future<void> openCollect(BuildContext context, {int? round, CommitteeMember? member}) {
  final committee = context.read<CommitteeController>();
  return openAdaptive<void>(
    context,
    ChangeNotifierProvider.value(
      value: committee,
      child: CollectPage(round: round ?? committee.book.current?.number ?? 1, member: member?.id),
    ),
    height: 760,
  );
}

Future<void> openPayOut(BuildContext context, int round) {
  final committee = context.read<CommitteeController>();
  return openAdaptive<void>(
    context,
    ChangeNotifierProvider.value(
      value: committee,
      child: PayOutPage(round: round),
    ),
    height: 600,
  );
}

String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

class _DayChip extends StatelessWidget {
  final DateTime day;
  final ValueChanged<DateTime> onChanged;

  const _DayChip({required this.day, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final today = dayOf(DateTime.now());
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: Text(texts.today),
          selected: day == today,
          showCheckmark: false,
          onSelected: (_) => onChanged(today),
        ),
        InputChip(
          avatar: const Icon(Icons.event_rounded, size: 18),
          label: Text(Fmt.day(day)),
          selected: day != today,
          showCheckmark: false,
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: day,
              firstDate: DateTime(2000),
              lastDate: DateTime(today.year + 5),
            );
            if (d != null) onChanged(dayOf(d));
          },
        ),
      ],
    );
  }
}

/// Now when it is today, else midday.
DateTime _at(DateTime day) {
  final now = DateTime.now();
  return day == dayOf(now) ? now : DateTime(day.year, day.month, day.day, 12);
}

class CollectPage extends StatefulWidget {
  final int round;
  final String? member;

  const CollectPage({super.key, required this.round, this.member});

  @override
  State<CollectPage> createState() => _CollectPageState();
}

class _CollectPageState extends State<CollectPage> {
  late int _round = widget.round;
  String? _member;
  final _amount = TextEditingController();
  DateTime _day = dayOf(DateTime.now());
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final book = context.read<CommitteeController>().book;
    final unpaid = book.unpaidIn(_round);
    _choose(unpaid.where((m) => m.id == widget.member).firstOrNull ?? unpaid.firstOrNull, book);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _choose(CommitteeMember? m, CommitteeBook book) {
    _member = m?.id;
    _amount.text = m == null ? '' : _plain(book.missingIn(m, _round));
    _error = null;
  }

  Future<void> _calculator() async {
    final v = await showCalculator(context, initial: _amount.text);
    if (v != null) setState(() => _amount.text = _plain(double.parse(v.toStringAsFixed(2))));
  }

  Future<void> _save() async {
    final c = context.read<CommitteeController>();
    final m = _member == null ? null : c.book.member(_member!);
    if (m == null) return;
    final v = evaluateExpression(_amount.text);
    final amount = v == null ? 0.0 : double.parse(v.toStringAsFixed(2));
    final missing = c.book.missingIn(m, _round);
    setState(() {
      _error = amount <= 0
          ? texts.amountAboveZero
          : (amount > missing + 0.005 ? committeeWords.collectTooMuch(Fmt.money(missing)) : null);
    });
    if (_error != null) return;
    setState(() => _saving = true);
    try {
      await c.collect(m, _round, amount, _at(_day));
      if (!mounted) return;
      final left = c.book.missingIn(c.book.member(m.id)!, _round);
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            left < 0.005
                ? committeeWords.collectDone(m.person.name, _round)
                : committeeWords.collectPart(m.person.name, Fmt.money(amount), Fmt.money(left)),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CommitteeController>();
    final book = c.book;
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    final round = book.round(_round);
    final unpaid = book.unpaidIn(_round);
    final rounds = [
      for (final r in book.rounds)
        if (!r.allPaid || r.number == _round) r,
    ];
    final m = _member == null ? null : book.member(_member!);
    final missing = m == null ? 0.0 : book.missingIn(m, _round);
    final typed = evaluateExpression(_amount.text) ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(committeeWords.collect),
            Text(c.title, style: t.labelSmall),
          ],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 16),
        children: [
          DropdownButtonFormField<int>(
            initialValue: _round,
            decoration: InputDecoration(labelText: committeeWords.round, prefixIcon: const Icon(Icons.event_note_rounded)),
            items: [
              for (final r in rounds)
                DropdownMenuItem(value: r.number, child: Text(committeeWords.roundOn(r.number, Fmt.dayShort(r.day)))),
            ],
            onChanged: (v) => setState(() {
              _round = v ?? _round;
              _choose(book.unpaidIn(_round).firstOrNull, book);
            }),
          ),
          const SizedBox(height: 16),
          if (unpaid.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                committeeWords.collectAllPaid(round.number),
                textAlign: TextAlign.center,
                style: t.titleMedium?.copyWith(color: cash.inText),
              ),
            )
          else ...[
            Text(committeeWords.collectFrom, style: t.labelLarge),
            const SizedBox(height: 6),
            RadioGroup<String>(
              groupValue: _member,
              onChanged: (id) => setState(() => _choose(book.member(id!), book)),
              child: Column(
                children: [
                  for (final u in unpaid)
                    RadioListTile<String>(
                      value: u.id,
                      contentPadding: EdgeInsets.zero,
                      secondary: MemberAvatar(u),
                      title: Text(u.person.name),
                      subtitle: Text(
                        u.shares.length > 1
                            ? committeeWords.toPayShares(u.shares.length, Fmt.money(book.missingIn(u, _round)))
                            : committeeWords.toPay(Fmt.money(book.missingIn(u, _round))),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/×÷−]'))],
              style: moneyStyle(t.headlineSmall),
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: texts.amount,
                prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
                errorText: _error,
                helperText: m == null
                    ? null
                    : (typed > 0.005 && typed < missing - 0.005
                          ? committeeWords.collectPartHelp(Fmt.money(missing - typed))
                          : committeeWords.collectFull(_round)),
                helperStyle: TextStyle(
                  color: typed > 0.005 && typed < missing - 0.005 ? warnColor(context) : cash.inText,
                ),
                suffixIcon: IconButton(
                  tooltip: texts.calculator,
                  icon: const Icon(Icons.calculate_outlined),
                  onPressed: _calculator,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(committeeWords.paidOn, style: t.labelLarge),
            const SizedBox(height: 8),
            _DayChip(day: _day, onChanged: (d) => setState(() => _day = d)),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: DebtButton(
            label: typed > 0 ? committeeWords.collectAmount(Fmt.money(typed)) : committeeWords.collect,
            icon: collectIcon,
            color: committeeColors(context).collect,
            onTap: _saving || m == null || !c.canEdit ? null : _save,
          ),
        ),
      ),
    );
  }
}

class PayOutPage extends StatefulWidget {
  final int round;

  const PayOutPage({super.key, required this.round});

  @override
  State<PayOutPage> createState() => _PayOutPageState();
}

class _PayOutPageState extends State<PayOutPage> {
  late final _amount = TextEditingController(text: _plain(context.read<CommitteeController>().book.pot));
  DateTime _day = dayOf(DateTime.now());
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final c = context.read<CommitteeController>();
    final v = evaluateExpression(_amount.text);
    final amount = v == null ? 0.0 : double.parse(v.toStringAsFixed(2));
    setState(() => _error = amount <= 0 ? texts.amountAboveZero : null);
    if (_error != null) return;
    setState(() => _saving = true);
    try {
      await c.payOut(widget.round, amount, _at(_day));
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final finished = c.book.finished;
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            finished ? committeeWords.payOutLast : committeeWords.payOutDone(widget.round),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CommitteeController>();
    final book = c.book;
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    final round = book.round(widget.round);
    final taker = round.taker == null ? null : book.memberOf(round.taker!);
    final unpaid = book.unpaidIn(widget.round);
    final typed = evaluateExpression(_amount.text) ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(committeeWords.payOutRound(widget.round)),
            Text(c.title, style: t.labelSmall),
          ],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 16),
        children: [
          if (taker != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: MemberAvatar(taker, radius: 24),
              title: Text(taker.person.name, style: t.titleLarge),
              subtitle: Text(committeeWords.payOutTakes(widget.round)),
            ),
          const SizedBox(height: 12),
          if (unpaid.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: warnColor(context).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: Text(
                committeeWords.payOutMissing(unpaid.length, Fmt.money(round.missing)),
                style: t.bodyMedium?.copyWith(color: warnColor(context)),
              ),
            )
          else
            Text(committeeWords.roundAllPaid, style: t.bodyMedium?.copyWith(color: cash.inText)),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/×÷−]'))],
            style: moneyStyle(t.headlineSmall),
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              labelText: committeeWords.payOutHanded,
              prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
              errorText: _error,
              helperText: committeeWords.payOutFull(Fmt.money(book.pot)),
            ),
          ),
          const SizedBox(height: 16),
          Text(committeeWords.paidOutOn, style: t.labelLarge),
          const SizedBox(height: 8),
          _DayChip(day: _day, onChanged: (d) => setState(() => _day = d)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: DebtButton(
            label: typed > 0 ? committeeWords.payOutAmount(Fmt.money(typed)) : committeeWords.payOut,
            icon: payOutIcon,
            color: committeeColors(context).payOut,
            onTap: _saving || taker == null || !c.canEdit ? null : _save,
          ),
        ),
      ),
    );
  }
}
