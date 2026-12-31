import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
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
          title: Text(texts.limitSet),
          subtitle: Text(texts.limitSetText),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _open(context),
        ),
      );
    }
    return SectionCard(
      title: texts.limitMonthly,
      trailing: canEdit ? TextButton(onPressed: () => _open(context), child: Text(texts.change)) : null,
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
    final error = v <= 0 ? texts.amountAboveZero : (v < 1e14 ? null : texts.amountTooLarge);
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
    title: Text(texts.limitMonthly),
    content: SizedBox(
      width: 340,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            texts.limitText(widget.book.name),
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
              labelText: texts.amount,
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
          child: Text(texts.remove),
        ),
      TextButton(onPressed: () => Navigator.pop(context), child: Text(texts.cancel)),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
        onPressed: _save,
        child: Text(texts.save),
      ),
    ],
  );
}
