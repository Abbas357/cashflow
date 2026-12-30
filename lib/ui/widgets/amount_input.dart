import 'package:flutter/services.dart';

import '../../core/utils/calculator.dart';

/// For a field that [readAmount] reads: commas, and the digits of other keyboards, which turn into 0 to 9.
final amountInput = [
  TextInputFormatter.withFunction((_, now) => now.copyWith(text: latinDigits(now.text))),
  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,+\-*/×÷−]')),
];
