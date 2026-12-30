import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../state/analytics.dart';
import '../../state/ledger_controller.dart';
import '../widgets/amount_input.dart';
import '../widgets/common.dart';
import '../widgets/limit_line.dart';

/// The monthly limit of the open cash book. Without one it is only a way to set it, for who may.
class LimitCard extends StatelessWidget {
  final MonthlyLimit? limit;
  final bool canEdit;

  const LimitCard({super.key, required this.limit, required this.canEdit});

  void _open(BuildContext context) {
    final book = context.read<LedgerController>().current!;
    showDialog<void>(context: context, builder: (_) => _LimitDialog(book, limit?.monthly ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    final of = limit;
    if (of == null) {
      return SectionCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(Icons.flag_outlined),
          title: const Text('Set a monthly limit'),
          subtitle: const Text('See what is left to spend this month.'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _open(context),
        ),
      );
    }
    return SectionCard(
      title: 'Monthly limit',
      trailing: canEdit ? TextButton(onPressed: () => _open(context), child: const Text('Change')) : null,
      child: LimitLine(of, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _LimitDialog extends StatefulWidget {
  final Account book;
  final double monthly;

  const _LimitDialog(this.book, this.monthly);

  @override
  State<_LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<_LimitDialog> {
  late final _amount = TextEditingController(text: widget.monthly > 0 ? amountText(widget.monthly) : '');
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final v = double.parse((readAmount(_amount.text) ?? 0).toStringAsFixed(2));
    // The cloud keeps 14 digits before the point.
    final error = v <= 0 ? 'Enter an amount greater than zero' : (v < 1e14 ? null : 'This amount is too large');
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    await _write(v);
  }

  Future<void> _write(double monthly) async {
    if (_saving) return;
    _saving = true;
    try {
      await context.read<LedgerController>().setMonthlyLimit(widget.book.id, monthly);
    } on ViewOnly {
      // Said by the app.
    }
    if (mounted) closeDialog(context);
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
            'What you mean to spend in a month from ${widget.book.name}. A new month starts from zero, and transfers to your other books are not counted.',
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
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: 'Amount',
              errorText: _error,
              prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
            ),
          ),
        ],
      ),
    ),
    actions: [
      if (widget.monthly > 0)
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => _write(0),
          child: const Text('Remove'),
        ),
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
        onPressed: _save,
        child: const Text('Save'),
      ),
    ],
  );
}
