import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../state/analytics.dart';
import '../../state/ledger_controller.dart';
import '../widgets/amount_input.dart';
import '../widgets/common.dart';
import '../widgets/limit_words.dart';

/// The monthly limit of the open cash book, which has one.
class LimitCard extends StatelessWidget {
  final MonthlyLimit limit;
  final bool canEdit;

  const LimitCard(this.limit, {super.key, required this.canEdit});

  @override
  Widget build(BuildContext context) => SectionCard(
    title: 'Monthly limit',
    trailing: canEdit ? TextButton(onPressed: () => editMonthlyLimit(context), child: const Text('Change')) : null,
    child: LimitWords(limit, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// Sets, changes or removes the limit of the open cash book.
Future<void> editMonthlyLimit(BuildContext context) {
  final ledger = context.read<LedgerController>();
  return showDialog<void>(context: context, builder: (_) => _LimitDialog(ledger.current!, ledger.monthlyLimit));
}

class _LimitDialog extends StatefulWidget {
  final Account account;
  final double limit;

  const _LimitDialog(this.account, this.limit);

  @override
  State<_LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<_LimitDialog> {
  late final _amount = TextEditingController(text: widget.limit == 0 ? '' : amountText(widget.limit));
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(double monthly) async {
    if (_saving) return;
    _saving = true;
    try {
      await context.read<LedgerController>().setMonthlyLimit(widget.account.id, monthly);
    } on ViewOnly {
      // Said by the app.
    }
    if (mounted) closeDialog(context);
  }

  void _submit() {
    final v = readAmount(_amount.text);
    // Less than the smallest coin would be saved as no limit.
    if (v == null || !v.isFinite || v < 0.005) {
      setState(() => _error = 'Enter an amount greater than zero');
      return;
    }
    _save(v);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    // The keyboard is always open here.
    scrollable: true,
    title: const Text('Monthly limit'),
    content: SizedBox(
      width: 340,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How much do you mean to spend in a month in ${widget.account.name}? '
            'Each month starts again from zero. Money moved to another account does not count.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: amountInput,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Limit for a month',
              errorText: _error,
              prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
            ),
          ),
        ],
      ),
    ),
    actions: [
      if (widget.limit > 0) TextButton(onPressed: () => _save(0), child: const Text('Remove')),
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
        onPressed: _submit,
        child: const Text('Save'),
      ),
    ],
  );
}
