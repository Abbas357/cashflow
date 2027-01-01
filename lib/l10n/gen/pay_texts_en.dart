// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'pay_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class PayTextsEn extends PayTexts {
  PayTextsEn([String locale = 'en']) : super(locale);

  @override
  String get changeOwner => 'Only the owner of this account can change this.';

  @override
  String get code => 'Your payment code';

  @override
  String get codeCheck => 'Scan this code once with your own bank\'s app, and see that it shows your own name. Do not rely on it before that.';

  @override
  String get codeFrom => 'Your bank or wallet gives you a code to be paid with. Show it on another phone, or take the printed card, and scan it here. Cash Flow keeps the text of the code and draws it again. It never keeps the picture.';

  @override
  String get codeNoCamera => 'No camera could be opened. Close this, and paste the text of the code instead.';

  @override
  String get codeOnPapers => 'It is printed beside your details. A message cannot hold a code.';

  @override
  String get codeOnScreen => 'This account has no papers to print it on, so show it from this page.';

  @override
  String get codePaste => 'Paste its text';

  @override
  String get codePasteText => 'Paste the whole text of the code. Not one letter or space may be missing.';

  @override
  String get codeRemove => 'Remove the code';

  @override
  String get codeScan => 'Scan my code';

  @override
  String get codeScanAgain => 'Scan another';

  @override
  String get codeScanHint => 'Point the camera at your own payment code.';

  @override
  String get codeTooLong => 'This code is too long to be kept here.';

  @override
  String get codeUse => 'Use this code';

  @override
  String get codeWarning => 'Show this code only to be paid. Scanning someone else\'s code pays money out. It never brings money in.';

  @override
  String get details => 'Your details';

  @override
  String get detailsHint => 'Bank, name on the account, account number or IBAN\nWallet and its number';

  @override
  String get detailsLatin => 'Receipts and invoices can only print Latin letters, such as A to Z. Write these details in Latin letters, or customers cannot read them there.';

  @override
  String detailsLines(int count) {
    return 'At most $count lines. Nobody checks them, so read each number twice.';
  }

  @override
  String detailsTooMany(int count) {
    return 'Use at most $count lines.';
  }

  @override
  String get goesMessages => 'These lines go at the end of your reminders.';

  @override
  String get goesPapers => 'These lines go at the end of your reminders, and on papers that still have something to pay.';

  @override
  String get never => 'Cash Flow only prints these details. It never moves money.';

  @override
  String get nothingYet => 'The owner of this account has not written here how to pay.';
}
