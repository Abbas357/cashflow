import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/calculator.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../l10n/shared_texts.dart';
import '../../../state/ledger_controller.dart';
import '../../widgets/amount_input.dart';

/// Names the filter that is on, or the entries it leaves out would seem lost.
class FilterLine extends StatelessWidget {
  const FilterLine({super.key});

  @override
  Widget build(BuildContext context) {
    final (type, amounts) = context.select<LedgerController, (String?, String?)>(
      (l) => (l.typeFilterLabel, l.amountFilterLabel),
    );
    if (type == null && amounts == null) return const SizedBox.shrink();
    final ledger = context.read<LedgerController>();
    final scheme = Theme.of(context).colorScheme;
    Widget chip(String label, VoidCallback onClear, {VoidCallback? onTap}) => InputChip(
      label: Text(label),
      labelStyle: TextStyle(fontWeight: FontWeight.w600, color: scheme.primary),
      backgroundColor: scheme.primary.withValues(alpha: 0.1),
      side: BorderSide(color: scheme.primary.withValues(alpha: 0.4)),
      deleteIcon: const Icon(Icons.close_rounded, size: 18),
      deleteIconColor: scheme.primary,
      deleteButtonTooltipMessage: texts.clear,
      onDeleted: onClear,
      onPressed: onTap,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(context.isPhone ? 12 : 20, 0, context.isPhone ? 12 : 20, 6),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          if (type != null) chip(type, () => ledger.setOnlyType(null)),
          if (amounts != null)
            chip(amounts, () => ledger.setAmountRange(null, null), onTap: () => pickAmountRange(context)),
        ],
      ),
    );
  }
}

Future<void> pickAmountRange(BuildContext context) async {
  final ledger = context.read<LedgerController>();
  final range = await showDialog<(double?, double?)>(
    context: context,
    builder: (_) => _AmountRange(ledger.minAmount, ledger.maxAmount),
  );
  if (range != null) ledger.setAmountRange(range.$1, range.$2);
}

class _AmountRange extends StatefulWidget {
  final double? from;
  final double? to;

  const _AmountRange(this.from, this.to);

  @override
  State<_AmountRange> createState() => _AmountRangeState();
}

class _AmountRangeState extends State<_AmountRange> {
  late final _from = TextEditingController(text: _text(widget.from));
  late final _to = TextEditingController(text: _text(widget.to));
  final _toFocus = FocusNode();
  String? _error;

  static String _text(double? v) => v == null ? '' : amountText(v);

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    _toFocus.dispose();
    super.dispose();
  }

  void _show() {
    double? read(TextEditingController c) {
      final v = readAmount(c.text);
      return v == null || v <= 0 ? null : double.parse(v.toStringAsFixed(2));
    }

    final (from, to) = (read(_from), read(_to));
    if (from != null && to != null && to < from) {
      setState(() => _error = texts.amountLessThanFrom);
      return;
    }
    Navigator.pop(context, (from, to));
  }

  @override
  Widget build(BuildContext context) {
    Widget field(
      String label,
      TextEditingController c, {
      FocusNode? focus,
      String? error,
      required VoidCallback onEnter,
    }) => TextField(
      controller: c,
      focusNode: focus,
      autofocus: focus == null,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: amountInput,
      onChanged: (_) {
        if (_error != null) setState(() => _error = null);
      },
      onSubmitted: (_) => onEnter(),
      decoration: InputDecoration(
        labelText: label,
        errorText: error,
        prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
      ),
    );
    return AlertDialog(
      // The keyboard is always open here.
      scrollable: true,
      title: Text(texts.amountRange),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(texts.amountRangeText),
            const SizedBox(height: 16),
            field(texts.amountFrom, _from, onEnter: _toFocus.requestFocus),
            const SizedBox(height: 12),
            field(texts.amountTo, _to, focus: _toFocus, error: _error, onEnter: _show),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(texts.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: _show,
          child: Text(texts.amountRangeShow),
        ),
      ],
    );
  }
}
