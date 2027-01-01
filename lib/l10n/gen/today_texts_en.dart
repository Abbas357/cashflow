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
  String affordAdd(String type) {
    return 'Add an account of $type to see it';
  }

  @override
  String get affordChoose => 'Choose the account to see it in';

  @override
  String affordOpen(String account) {
    return 'See it in $account';
  }

  @override
  String get cash => 'Cash in hand';

  @override
  String collectByThen(String amount) {
    return 'To collect by then: $amount';
  }

  @override
  String get groupLate => 'Late';

  @override
  String get groupMonth => 'Next 30 days';

  @override
  String get groupWeek => 'Next 7 days';

  @override
  String get inToday => 'In today';

  @override
  String leftOut(String amounts) {
    return 'Not counted, as no cash book is in that currency: $amounts to pay.';
  }

  @override
  String get none => 'Nothing is due in the next 30 days';

  @override
  String get noneText => 'What you have to pay or collect shows here, from all your accounts.';

  @override
  String get note => 'A note at the end of the day';

  @override
  String noteMore(String first, String cashIn, String cashOut) {
    return '$first; in $cashIn, out $cashOut';
  }

  @override
  String get noteNothing => 'Nothing was written today';

  @override
  String get noteReady => 'Your totals for today are ready';

  @override
  String get noteText => 'What came in and went out that day, over all your cash books';

  @override
  String get noteTextWeb => 'What came in and went out that day, over all your cash books, while this page is open';

  @override
  String get noteTime => 'Time of the note';

  @override
  String noteToday(String cashIn, String cashOut) {
    return 'Today: in $cashIn, out $cashOut';
  }

  @override
  String get outToday => 'Out today';

  @override
  String short(String pay, String cash, String short) {
    return 'To pay in the next 7 days: $pay. Cash in hand: $cash. Short by $short.';
  }

  @override
  String get times => 'Reminder times';

  @override
  String get timesDay => 'On the day itself';

  @override
  String get timesEvening => 'Evening';

  @override
  String get timesMidday => 'Midday';

  @override
  String get timesMorning => 'Morning';

  @override
  String get timesRest => 'Other days';

  @override
  String get timesRestText => 'The day before, the days it is late, and what is said only once';

  @override
  String timesTodo(String time) {
    return 'A thing to do keeps its own time. One without a time reminds at $time.';
  }

  @override
  String toCollect(String amount) {
    return 'To collect $amount';
  }

  @override
  String toPay(String amount) {
    return 'To pay $amount';
  }

  @override
  String unread(String types) {
    return 'What is due in $types could not be read, so it is not here.';
  }
}
