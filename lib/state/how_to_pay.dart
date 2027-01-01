import '../data/models/pay_details.dart';
import '../l10n/shared_texts.dart';

export '../data/models/pay_details.dart';

/// Under a message that asks for money: how the account wants to be paid. With nothing saved the message stays as it is.
String withHowToPay(String message, PayDetails? pay, {SharedTexts? say}) =>
    pay == null || pay.details.isEmpty ? message : '$message\n\n${(say ?? sharedTexts.now).howToPayLines(pay.details)}';
