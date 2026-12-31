import 'package:flutter/material.dart';

import '../../l10n/shared_texts.dart';

/// For people who were told only of the install record. False when they turn it off; Back counts as OK, as they have seen it.
Future<bool> showUsageNotice(BuildContext context) async {
  final on = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      constraints: const BoxConstraints(maxWidth: 440),
      title: Text(texts.usageNoticeTitle),
      content: SingleChildScrollView(
        child: Text(
          texts.usageNoticeText,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(texts.turnOff)),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(texts.ok),
        ),
      ],
    ),
  );
  return on ?? true;
}
