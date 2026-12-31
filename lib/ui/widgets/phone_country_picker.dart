import 'package:flutter/material.dart';

import '../../core/utils/phone_countries.dart';
import '../../l10n/shared_texts.dart';
import '../../state/settings_controller.dart';

class PhoneCountryPicker extends StatefulWidget {
  final SettingsController settings;

  const PhoneCountryPicker({super.key, required this.settings});

  @override
  State<PhoneCountryPicker> createState() => _PhoneCountryPickerState();
}

class _PhoneCountryPickerState extends State<PhoneCountryPicker> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = PhoneCountry.byCode(widget.settings.phoneCountry);
    return Focus(
      skipTraversal: true,
      onFocusChange: (focused) {
        if (focused) _text.selection = TextSelection(baseOffset: 0, extentOffset: _text.text.length);
      },
      child: DropdownMenu<String>(
        key: ValueKey(current?.code),
        controller: _text,
        initialSelection: current?.code,
        hintText: texts.countrySearchHint,
        expandedInsets: EdgeInsets.zero,
        enableFilter: true,
        requestFocusOnTap: true,
        menuHeight: 360,
        dropdownMenuEntries: [
          for (final c in phoneCountries) DropdownMenuEntry(value: c.code, label: c.label),
        ],
        onSelected: (code) {
          if (code != null) widget.settings.setPhoneCountry(code);
          FocusScope.of(context).unfocus();
        },
      ),
    );
  }
}
