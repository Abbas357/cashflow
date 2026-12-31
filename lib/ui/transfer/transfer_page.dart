import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../state/ledger_controller.dart';
import '../accounts/new_account_page.dart';
import '../widgets/common.dart';

/// A Cash Out in one and a matching Cash In in the other, linked so they edit and delete together.
class TransferPage extends StatefulWidget {
  /// The account money leaves; the open one when not given.
  final String? from;

  const TransferPage({super.key, this.from});

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  String? _from;
  String? _to;
  final _amount = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = DateTime.now();
  String? _error;

  @override
  void initState() {
    super.initState();
    final ledger = context.read<LedgerController>();
    final editable = ledger.writableCashBooks;
    final asked = editable.where((a) => a.id == widget.from).firstOrNull?.id;
    _from = asked ?? (ledger.canEdit && ledger.current!.isCashBook ? ledger.current!.id : editable.firstOrNull?.id);
    _to = _partner(ledger, _from);
  }

  /// The two halves of a transfer have one amount, so both books are in one currency.
  static List<Account> _sameCurrency(LedgerController ledger, List<Account> books, String? from) {
    final of = books.where((a) => a.id == from).firstOrNull;
    return of == null ? books : [for (final a in books) if (ledger.sameCurrency(of, a)) a];
  }

  static String? _partner(LedgerController ledger, String? from) =>
      _sameCurrency(ledger, ledger.writableCashBooks, from).where((a) => a.id != from).firstOrNull?.id;

  void _leave(String? from) {
    final ledger = context.read<LedgerController>();
    setState(() {
      _from = from;
      if (!_sameCurrency(ledger, ledger.accounts, from).any((a) => a.id == _to)) _to = _partner(ledger, from);
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final ledger = context.read<LedgerController>();
    final v = evaluateExpression(_amount.text);
    if (_from == null || _to == null || _from == _to) {
      setState(() => _error = texts.transferSameAccount);
      return;
    }
    if (v == null || v <= 0) {
      setState(() => _error = texts.amountAboveZero);
      return;
    }
    final from = ledger.accounts.firstWhere((a) => a.id == _from);
    final to = ledger.accounts.firstWhere((a) => a.id == _to);
    if (!ledger.sameCurrency(from, to)) {
      setState(() => _error = texts.transferTwoCurrencies);
      return;
    }
    try {
      await ledger.transfer(
        from: from,
        to: to,
        amount: double.parse(v.toStringAsFixed(2)),
        at: _date,
        note: _note.text,
      );
    } on ViewOnly catch (e) {
      if (mounted) toast(context, '$e');
      return;
    }
    if (!mounted) return;
    toast(context, texts.transferDone(Fmt.money(v, symbol: ledger.symbolOf(from.id)), from.name, to.name));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final ledger = context.read<LedgerController>();
    final all = context.select((LedgerController l) => l.accounts);
    final t = Theme.of(context).textTheme;
    // Only cash books keep Cash In and Cash Out entries. The two that are picked stay when a sync makes one view only.
    final accounts = all.where((a) => a.isCashBook && (a.canEdit || a.id == _from || a.id == _to)).toList();
    final targets = _sameCurrency(ledger, accounts, _from);
    // A sync can give the picked one another currency.
    final to = targets.any((a) => a.id == _to) ? _to : null;
    final alone = !targets.any((a) => a.id != _from);
    final symbol = ledger.symbolOf(_from);

    DropdownButtonFormField<String> picker(String label, List<Account> accounts, String? value, ValueChanged<String?> on) =>
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            for (final a in accounts) DropdownMenuItem(value: a.id, child: Text(a.name)),
          ],
          onChanged: on,
        );

    return Scaffold(
      appBar: AppBar(title: Text(texts.transfer)),
      body: accounts.length < 2
          ? EmptyState(
              icon: Icons.swap_horiz_rounded,
              title: texts.transferNeedsTwo,
              message: texts.transferNeedsTwoText,
              action: FilledButton(
                onPressed: () async {
                  await addAccount(context);
                  if (mounted) setState(() {});
                },
                child: Text(texts.addAccount),
              ),
            )
          : PageBody(
              maxWidth: 560,
              children: [
                Text(
                  texts.transferText,
                  style: t.bodySmall,
                ),
                const SizedBox(height: 16),
                picker(texts.transferFrom, accounts, _from, _leave),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Center(
                    child: IconButton.filledTonal(
                      tooltip: texts.transferSwap,
                      onPressed: to == null
                          ? null
                          : () => setState(() {
                              final f = _from;
                              _from = _to;
                              _to = f;
                            }),
                      icon: const Icon(Icons.swap_vert_rounded),
                    ),
                  ),
                ),
                if (!alone) picker(texts.transferTo, targets, to, (v) => setState(() => _to = v)),
                if (targets.length < accounts.length) ...[
                  if (!alone) const SizedBox(height: 8),
                  Text(
                    alone
                        ? texts.transferNoOther(ledger.currencyOf(_from).code)
                        : texts.transferOnlySame(ledger.currencyOf(_from).code),
                    style: t.bodySmall,
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: t.headlineSmall,
                  decoration: InputDecoration(
                    labelText: texts.amount,
                    prefixText: symbol.isEmpty ? null : '$symbol  ',
                    errorText: _error,
                  ),
                  onChanged: (_) => setState(() => _error = null),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _note,
                  decoration: InputDecoration(labelText: texts.notesOptional),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    final now = DateTime.now();
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(now.year + 5),
                    );
                    if (d != null) setState(() => _date = DateTime(d.year, d.month, d.day, _date.hour, _date.minute));
                  },
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(Fmt.day(_date)),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: alone ? null : _save,
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.brandColor, foregroundColor: Colors.white),
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: Text(texts.transfer),
                ),
              ],
            ),
    );
  }
}
