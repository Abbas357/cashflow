import 'package:flutter/material.dart';

/// For people who were told only of the install record. False when they turn it off; Back counts as OK, as they have seen it.
Future<bool> showUsageNotice(BuildContext context) async {
  final on = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      constraints: const BoxConstraints(maxWidth: 440),
      title: const Text('Help find faults'),
      content: const SingleChildScrollView(
        child: Text(
          'Cash Flow now also sends a crash report when something breaks, and a few counts of how the app is used: '
          'its version, your language, whether you are signed in, which account types you opened, which walkthroughs '
          'you finished or skipped, whether you saved a backup, and whether you used a shortcut on the app\'s icon.\n\n'
          'Never your name, amounts or entries.\n\n'
          'You can see the counts, and turn this off at any time, in Settings under Usage statistics.',
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Turn off')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('OK'),
        ),
      ],
    ),
  );
  return on ?? true;
}
