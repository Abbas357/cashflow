// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'today_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TodayTextsEn extends TodayTexts {
  TodayTextsEn([String locale = 'en']) : super(locale);

  @override
  String get afford => 'Can I afford it?';

  @override
  String get affordAdd => 'Add the account';

  @override
  String affordIn(String account) {
    return 'In $account';
  }

  @override
  String get affordNone => 'This is answered in an account of the type Bills, To-do and Subscriptions. Add one?';

  @override
  String get affordNoneShort => 'Add a Bills, To-do and Subscriptions account to see it';

  @override
  String get affordWhich => 'Choose an account';

  @override
  String get cashInHand => 'Cash in hand';

  @override
  String get empty => 'Nothing is due in the next 30 days';

  @override
  String get emptyText => 'What is due in any of your accounts shows here.';

  @override
  String failed(String types) {
    return 'Left out, because it could not be read: $types';
  }

  @override
  String get inToday => 'In today';

  @override
  String get late => 'Late';

  @override
  String get month => 'Next 30 days';

  @override
  String get noteNone => 'Nothing was written today';

  @override
  String noteTotals(String cashIn, String cashOut) {
    return 'Today: in $cashIn, out $cashOut';
  }

  @override
  String noteTotalsIn(String code, String cashIn, String cashOut) {
    return 'Today in $code: in $cashIn, out $cashOut';
  }

  @override
  String get outToday => 'Out today';

  @override
  String row(String account, String day) {
    return '$account, $day';
  }

  @override
  String short(String pay, String cash, String short) {
    return 'To pay in the next 7 days: $pay. Cash in hand: $cash. Short by $short.';
  }

  @override
  String shortCollect(String amount) {
    return 'To collect by then: $amount';
  }

  @override
  String shortOthers(String codes) {
    return 'Not counted: what is to pay in $codes, because you have no cash book in it.';
  }

  @override
  String get toCollect => 'To collect';

  @override
  String get toPay => 'To pay';

  @override
  String get week => 'Next 7 days';
}
