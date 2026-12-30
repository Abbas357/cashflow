import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/currencies.dart';
import '../../data/models/models.dart';
import '../../state/ledger_controller.dart';
import '../widgets/common.dart';
import '../widgets/currency_picker.dart';

/// The currency of one account, for its owner.
Future<void> showBookCurrency(BuildContext context, Account a) =>
    showDialog<void>(context: context, builder: (_) => _BookCurrencyDialog(a));

class _BookCurrencyDialog extends StatefulWidget {
  final Account account;

  const _BookCurrencyDialog(this.account);

  @override
  State<_BookCurrencyDialog> createState() => _BookCurrencyDialogState();
}

class _BookCurrencyDialogState extends State<_BookCurrencyDialog> {
  late final _ledger = context.read<LedgerController>();
  late bool _own = widget.account.currency != null;
  late Currency? _picked = Currency.byCode(widget.account.currency?.code);
  bool _saving = false;

  /// One that only a newer app knows stays as it is.
  bool get _unknown => _own && _picked == null && widget.account.currency != null;

  Future<void> _save() async {
    final to = _own ? _picked : null;
    if (_unknown || to?.code == widget.account.currency?.code) return Navigator.pop(context);
    setState(() => _saving = true);
    try {
      await _ledger.setCurrency(widget.account, to);
    } on ViewOnly {
      // Said by the app.
      if (mounted) Navigator.pop(context);
      return;
    }
    if (!mounted) return;
    toast(context, to == null ? '${widget.account.name} shows the currency of each device' : '${widget.account.name} is in ${to.code} now');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final device = _ledger.settings.currency;
    return AlertDialog(
      title: Text('Currency of ${widget.account.name}'),
      contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: RadioGroup<bool>(
            groupValue: _own,
            onChanged: (v) => setState(() => _own = v ?? _own),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RadioListTile<bool>(
                  value: false,
                  title: Text('Same as this device${device.isEmpty ? '' : ' ($device)'}'),
                  subtitle: const Text('Each person sees the currency of their own Settings.'),
                ),
                const RadioListTile<bool>(
                  value: true,
                  title: Text('Its own currency'),
                  subtitle: Text('The same for everyone who opens this account.'),
                ),
                if (_own)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    child: CurrencyPicker(
                      value: _picked,
                      label: 'Currency',
                      onPicked: (v) => setState(() => _picked = v),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: Text(
                    'Only the symbol changes. No amount is converted: 500 stays 500.',
                    style: t.bodySmall?.copyWith(color: c.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: _saving || _own && _picked == null && !_unknown ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
