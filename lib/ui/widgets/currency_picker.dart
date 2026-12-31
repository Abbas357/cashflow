import 'package:flutter/material.dart';

import '../../core/utils/currencies.dart';
import '../../l10n/shared_texts.dart';

class CurrencyPicker extends StatefulWidget {
  final Currency? value;
  final ValueChanged<Currency> onPicked;
  final TextEditingController? controller;
  final String? label;

  const CurrencyPicker({
    super.key,
    required this.value,
    required this.onPicked,
    this.controller,
    this.label,
  });

  static String labelOf(Currency c) => '${c.name} (${c.code})';

  @override
  State<CurrencyPicker> createState() => _CurrencyPickerState();
}

class _CurrencyPickerState extends State<CurrencyPicker> {
  final _ownText = TextEditingController();

  TextEditingController get _text => widget.controller ?? _ownText;

  @override
  void dispose() {
    _ownText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.value;
    return Focus(
      skipTraversal: true,
      onFocusChange: (focused) {
        if (focused) _text.selection = TextSelection(baseOffset: 0, extentOffset: _text.text.length);
      },
      child: DropdownMenu<String>(
        key: ValueKey(current?.code),
        controller: _text,
        initialSelection: current?.code,
        hintText: texts.currencySearchHint,
        expandedInsets: EdgeInsets.zero,
        enableFilter: true,
        requestFocusOnTap: true,
        menuHeight: 360,
        label: widget.label == null ? null : Text(widget.label!),
        leadingIcon: SizedBox(
          width: 48,
          child: Center(child: Text(current?.symbol ?? '', style: const TextStyle(fontWeight: FontWeight.w600))),
        ),
        dropdownMenuEntries: [
          for (final c in currencies)
            DropdownMenuEntry(
              value: c.code,
              label: CurrencyPicker.labelOf(c),
              trailingIcon: Text(c.symbol),
            ),
        ],
        onSelected: (code) {
          if (Currency.byCode(code) case final picked?) widget.onPicked(picked);
          FocusScope.of(context).unfocus();
        },
      ),
    );
  }
}
