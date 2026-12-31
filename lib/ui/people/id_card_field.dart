import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/id_card.dart';
import '../../l10n/shared_texts.dart';
import '../../state/settings_controller.dart';

/// The number of an identity card, always optional and from any country (decision 22).
class IdCardField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final String? label;
  final String? helper;
  final bool dense;

  const IdCardField({
    super.key,
    required this.controller,
    this.onChanged,
    this.label,
    this.helper,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    autocorrect: false,
    enableSuggestions: false,
    textCapitalization: TextCapitalization.characters,
    inputFormatters: [IdCardFormatter(context.select<SettingsController, String?>((s) => s.country))],
    decoration: InputDecoration(
      labelText: label ?? texts.idCard,
      helperText: helper,
      helperMaxLines: 2,
      isDense: dense,
      prefixIcon: dense ? null : const Icon(Icons.badge_outlined),
    ),
  );
}
