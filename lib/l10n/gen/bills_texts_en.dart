// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'bills_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class BillsTextsEn extends BillsTexts {
  BillsTextsEn([String locale = 'en']) : super(locale);

  @override
  String about(String amount) {
    return 'about $amount';
  }

  @override
  String get add => 'Add';

  @override
  String get addBill => 'A bill or subscription';

  @override
  String get addBillText => 'Comes again and again, with what it costs a year';

  @override
  String get addThing => 'A thing to do';

  @override
  String get addThingText => 'Buy, collect or pay, once or now and then';

  @override
  String get addTitle => 'What do you want to add?';

  @override
  String adviceEnded(String date) {
    return 'Ended on $date. It is no longer due and its history stays here.';
  }

  @override
  String adviceLate(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count due days unpaid since $date. Mark each paid or skip it.',
    );
    return '$_temp0';
  }

  @override
  String adviceLateAmount(int count, String date, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count due days unpaid since $date: $amount. Mark each paid or skip it.',
    );
    return '$_temp0';
  }

  @override
  String get adviceNothingMore => 'Nothing more is due.';

  @override
  String get advicePaid => 'Paid.';

  @override
  String advicePaidOn(String date) {
    return 'Paid on $date.';
  }

  @override
  String advicePaused(String date) {
    return 'Paused on $date. Resume it to start again from the next due day.';
  }

  @override
  String get adviceToday => 'Due today. Mark it paid once it is done.';

  @override
  String adviceUnpaid(String date) {
    return 'Unpaid since $date.';
  }

  @override
  String adviceUnpaidAmount(String date, String amount) {
    return 'Unpaid since $date: $amount.';
  }

  @override
  String get afford => 'Can I afford it?';

  @override
  String get affordBills => 'Bills due';

  @override
  String get affordChoose => 'Choose a cash book to see what is left.';

  @override
  String affordIn(String cashBook) {
    return 'In $cashBook today';
  }

  @override
  String affordLeft(String cashBook, String day) {
    return '$cashBook, left by $day';
  }

  @override
  String affordLeftBy(String day) {
    return 'Left by $day';
  }

  @override
  String get affordNextMonth => 'End of next month';

  @override
  String affordNoAmount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills have no amount yet.',
      one: '1 bill has no amount yet.',
    );
    return '$_temp0';
  }

  @override
  String get affordNoBook => 'Add an Expense Tracker or a Shop to see this.';

  @override
  String affordNoDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count with no day are not counted.',
      one: '1 with no day is not counted.',
    );
    return '$_temp0';
  }

  @override
  String get affordRepeats => 'What repeats is counted on each of its days.';

  @override
  String affordShortBy(String day) {
    return 'Short by $day';
  }

  @override
  String get affordText => 'This only reads the cash book. Nothing is written in it.';

  @override
  String get affordThisMonth => 'End of this month';

  @override
  String get affordUpTo => 'Up to';

  @override
  String get affordVaries => 'A bill that varies counts what it usually comes to.';

  @override
  String get affordWith => 'With the money in';

  @override
  String get aMonth => 'A month';

  @override
  String get anotherDay => 'Another day';

  @override
  String askHello(String line) {
    return 'Hello, a reminder: $line Thank you.';
  }

  @override
  String askHelloName(String name, String line) {
    return 'Hello $name, a reminder: $line Thank you.';
  }

  @override
  String askNoDay(String what) {
    return '$what is to be collected.';
  }

  @override
  String askOn(String what, String date) {
    return '$what is to be collected on $date.';
  }

  @override
  String askThing(String thing) {
    return '\"$thing\"';
  }

  @override
  String askToday(String what) {
    return '$what is to be collected today.';
  }

  @override
  String askTomorrow(String what) {
    return '$what is to be collected tomorrow.';
  }

  @override
  String askWas(String what, String date) {
    return '$what was to be collected on $date.';
  }

  @override
  String askWhat(String amount, String thing) {
    return '$amount for \"$thing\"';
  }

  @override
  String get asPlanned => 'As planned';

  @override
  String get aYear => 'A year';

  @override
  String get bill => 'Bill';

  @override
  String get billAbout => 'About how much (optional)';

  @override
  String get billAmountMissing => 'Enter the amount, or choose Varies';

  @override
  String get billBelowZero => 'The amount cannot be below zero';

  @override
  String get billDelete => 'Delete bill';

  @override
  String billDeleteLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The bill and its history of $count payments will be removed from this account. Cash Out lines it wrote stay in their cash books. To keep the history, end the bill instead.',
      one: 'The bill and its history of 1 payment will be removed from this account. Cash Out lines it wrote stay in their cash books. To keep the history, end the bill instead.',
    );
    return '$_temp0';
  }

  @override
  String get billDeleteText => 'The bill will be removed from this account.';

  @override
  String get billDueOn => 'Due on';

  @override
  String get billEach => 'Amount each time';

  @override
  String get billEdit => 'Edit bill';

  @override
  String get billEditHelp => 'A new amount counts from the next payment. Past payments keep theirs.';

  @override
  String get billEnd => 'End bill';

  @override
  String get billEvery => 'Every';

  @override
  String get billFirstDue => 'First due';

  @override
  String get billFixed => 'Fixed';

  @override
  String get billLastDay => 'On the last day of every month';

  @override
  String get billMoved => 'This applies from this due day on. Past payments keep theirs.';

  @override
  String get billName => 'Bill name';

  @override
  String get billNameHint => 'Electricity, Internet, Netflix';

  @override
  String get billNameMissing => 'Give the bill a name';

  @override
  String get billNew => 'New bill';

  @override
  String get billNewer => 'This bill repeats in a way only a newer Cash Flow knows. Update the app to change it.';

  @override
  String get billNextDue => 'Next due';

  @override
  String get billNoteHint => 'Customer number, how you pay it';

  @override
  String get billNotNumber => 'Enter a number';

  @override
  String get billPause => 'Pause';

  @override
  String get billRemindBefore => 'The day before the due day, then on the day, and every day while it is overdue.';

  @override
  String billRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before the due day, then on the day, and every day while it is overdue.',
    );
    return '$_temp0';
  }

  @override
  String get billRemindOn => 'On the due day, and every day while it is overdue.';

  @override
  String get billRemindWeek => 'A week before the due day, then on the day, and every day while it is overdue.';

  @override
  String get billResume => 'Resume';

  @override
  String get bills => 'Bills';

  @override
  String get billSave => 'Add bill';

  @override
  String get billShortMonths => 'In shorter months, on the last day.';

  @override
  String get billStart => 'Quick start';

  @override
  String get billStartAgain => 'Start again';

  @override
  String get billVaries => 'Varies';

  @override
  String get billVariesHelp => 'Each payment asks for what it came to. The totals use the average of the last three.';

  @override
  String get bought => 'Bought';

  @override
  String get categoryApps => 'Apps';

  @override
  String get categoryElectricity => 'Electricity';

  @override
  String get categoryGas => 'Gas';

  @override
  String get categoryGym => 'Gym';

  @override
  String get categoryInsurance => 'Insurance';

  @override
  String get categoryInternet => 'Internet';

  @override
  String get categoryLoan => 'Loan or card';

  @override
  String get categoryPhone => 'Phone';

  @override
  String get categoryRent => 'Rent';

  @override
  String get categoryRest => 'Other';

  @override
  String get categorySchool => 'School fees';

  @override
  String get categoryStreaming => 'Streaming';

  @override
  String get categoryWater => 'Water';

  @override
  String changeLess(String amount) {
    return 'The last payment was $amount less than the one before.';
  }

  @override
  String changeLessPercent(String amount, int percent) {
    return 'The last payment was $amount ($percent%) less than the one before.';
  }

  @override
  String changeMore(String amount) {
    return 'The last payment was $amount more than the one before.';
  }

  @override
  String changeMorePercent(String amount, int percent) {
    return 'The last payment was $amount ($percent%) more than the one before.';
  }

  @override
  String changeRange(String low, String high) {
    return 'Lowest $low, highest $high.';
  }

  @override
  String get changeSame => 'The last payment was the same as the one before.';

  @override
  String get costMonth => 'a month';

  @override
  String get costNoCategory => 'No category';

  @override
  String costPaused(int count) {
    return '$count paused';
  }

  @override
  String costRepeating(int count) {
    return '$count repeating';
  }

  @override
  String get costTitle => 'Your bills cost';

  @override
  String get costVaries => 'Amount varies';

  @override
  String costVariesAbout(String amount) {
    return 'Varies, about $amount';
  }

  @override
  String dayNothing(String date) {
    return '$date, nothing';
  }

  @override
  String dayThings(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date, $count to see',
    );
    return '$_temp0';
  }

  @override
  String doneMany(int count, String name, String things) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name finished $count things: $things',
    );
    return '$_temp0';
  }

  @override
  String doneMore(int count, String name, String things) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name finished $count things: $things and more',
    );
    return '$_temp0';
  }

  @override
  String doneOne(String name, String thing) {
    return '$name finished: $thing';
  }

  @override
  String get drop => 'Drop';

  @override
  String dropDone(String thing) {
    return 'Dropped: $thing.';
  }

  @override
  String get dropOne => 'Only this one';

  @override
  String get dropped => 'Dropped';

  @override
  String droppedDay(String day) {
    return 'Dropped $day';
  }

  @override
  String dropRepeats(String every) {
    String _temp0 = intl.Intl.selectLogic(
      every,
      {
        'day': 'It comes every day. Drop only this one, or stop it for good?',
        'week': 'It comes every week. Drop only this one, or stop it for good?',
        'month': 'It comes every month. Drop only this one, or stop it for good?',
        'other': 'It comes every year. Drop only this one, or stop it for good?',
      },
    );
    return '$_temp0';
  }

  @override
  String get dropStop => 'Stop it';

  @override
  String get dropText => 'It will not be done. It moves to Done, marked as dropped, and leaves the totals.';

  @override
  String get dropTitle => 'Drop this?';

  @override
  String get electricity => 'Electricity';

  @override
  String get ended => 'Ended';

  @override
  String get endText => 'It is no longer due and you are not reminded about it. Every payment stays in its history.';

  @override
  String endTitle(String bill) {
    return 'End $bill?';
  }

  @override
  String everyMonthOn(String day) {
    return 'Every month on $day';
  }

  @override
  String everyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months',
    );
    return '$_temp0';
  }

  @override
  String everyMonthsOn(int count, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months on $day',
    );
    return '$_temp0';
  }

  @override
  String everyWeekOn(String day) {
    return 'Every $day';
  }

  @override
  String get everyYearFebruary => 'Every year on the last day of February';

  @override
  String everyYearOn(String date) {
    return 'Every year on $date';
  }

  @override
  String get finish => 'Finish';

  @override
  String get finishAmountMissing => 'Enter an amount, or 0';

  @override
  String finishCollectedBefore(String amount, String left) {
    return '$amount collected before, $left left';
  }

  @override
  String get finishCollectedNow => 'Collected now';

  @override
  String get finishCost => 'What it really cost';

  @override
  String finishDone(String thing) {
    return 'Finished: $thing.';
  }

  @override
  String get finished => 'Finished';

  @override
  String finishedDay(String day) {
    return 'Finished $day';
  }

  @override
  String finishedDayBy(String day, String name) {
    return 'Finished $day by $name';
  }

  @override
  String finishedDayYou(String day) {
    return 'Finished $day by you';
  }

  @override
  String get finishIt => 'Finish it';

  @override
  String finishLess(String amount) {
    return '$amount less than planned.';
  }

  @override
  String finishMore(String amount) {
    return '$amount more than planned.';
  }

  @override
  String get finishNoCashBook => 'Add an Expense Tracker or a Shop to keep this money in a cash book too.';

  @override
  String finishNotCollected(String amount) {
    return '$amount is not collected.';
  }

  @override
  String get finishNothing => 'Nothing to finish';

  @override
  String get finishNothingLeft => 'Nothing is left after this, so it is finished.';

  @override
  String get finishNothingText => 'This was finished or removed on another device.';

  @override
  String finishPaidBefore(String amount, String left) {
    return '$amount paid before, $left left';
  }

  @override
  String get finishPaidNow => 'Paid now';

  @override
  String finishPartDone(String amount, String left) {
    return '$amount recorded. $left left.';
  }

  @override
  String get finishPartMissing => 'Enter the amount of this part';

  @override
  String get finishPartSave => 'Record this part';

  @override
  String finishPlanned(String amount) {
    return 'Planned $amount';
  }

  @override
  String get finishRecord => 'Also record in a cash book';

  @override
  String finishRecordText(String kind) {
    return 'As $kind, an ordinary line there. Undo takes the line away too.';
  }

  @override
  String finishStillLeft(String amount) {
    return '$amount is left after this.';
  }

  @override
  String get gas => 'Gas';

  @override
  String get guideAdd => 'Press here to add your first bill, such as rent, electricity or the internet.';

  @override
  String get guideAddThing => 'Now a thing to do: something to buy, collect or pay. Press Add again.';

  @override
  String get guideAfford => 'Choose a cash book here, and see what is left after all of it.';

  @override
  String get guideAmount => 'Type how much you pay each time. If that changes, such as for electricity, choose Varies.';

  @override
  String get guideBill => 'A bill comes again and again. Press it.';

  @override
  String get guideDone => 'When a bill is paid or a thing is done, press here. It can record the money in your cash book too.';

  @override
  String get guideDue => 'This is the day it is first due. Press it to choose another day, or go on.';

  @override
  String get guideHere => 'Here is your bill, with the day it is due. Press it to see its payments or change it.';

  @override
  String get guideKeep => 'Press to keep it.';

  @override
  String get guideName => 'Type what the bill is called.';

  @override
  String get guideSave => 'Press to save the bill. You are reminded before it is due.';

  @override
  String get guideThing => 'This time choose a thing to do.';

  @override
  String get guideThingAmount => 'Type what you think it will be. You can leave this out, and choose a day under it.';

  @override
  String get guideTitle => 'Type what it is, such as school shoes. Above it, choose Buy, Collect, Pay or Other.';

  @override
  String get guideTotals => 'What there is to pay, to buy and to collect, all together. Press one to see only those.';

  @override
  String get gym => 'Gym';

  @override
  String get homeAddBill => 'Add a bill or subscription';

  @override
  String get homeAddHint => 'Add a bill or a thing to do (Ctrl+I)';

  @override
  String get homeAddThing => 'Add a thing to do';

  @override
  String get homeAllDone => 'Everything here is done already.';

  @override
  String homeBillEnded(String bill) {
    return '$bill has ended.';
  }

  @override
  String homeBillPaid(String bill) {
    return '$bill is already paid.';
  }

  @override
  String homeBillPaused(String bill) {
    return '$bill is paused. Resume it first.';
  }

  @override
  String get homeDone => 'Mark done';

  @override
  String get homeDoneHint => 'A bill is paid, or a thing is done (Ctrl+O)';

  @override
  String get homeEmpty => 'Never miss a bill, or a thing to do';

  @override
  String get homeEmptyText => 'Add your bills and subscriptions, and what you plan to buy, must collect or have to pay. You are reminded before each one, see what it all comes to, and can keep the money in your cash book too.';

  @override
  String get homeGone => 'That is no longer here.';

  @override
  String get homeNothingChosen => 'Nothing chosen';

  @override
  String get homeNothingChosenText => 'Choose one from the list to see it here.';

  @override
  String get homeNothingDue => 'Nothing is due right now.';

  @override
  String homeThingDropped(String thing) {
    return '$thing is already dropped.';
  }

  @override
  String homeThingFinished(String thing) {
    return '$thing is already finished.';
  }

  @override
  String get important => 'Important';

  @override
  String get internet => 'Internet';

  @override
  String get kindBuy => 'Buy';

  @override
  String get kindCollect => 'Collect';

  @override
  String get kindOther => 'Other';

  @override
  String get kindPay => 'Pay';

  @override
  String lineAmount(String line, String amount) {
    return '$line, $amount';
  }

  @override
  String lineDeleted(String cashBook) {
    return 'Cash Out line deleted from $cashBook';
  }

  @override
  String get lineElsewhere => 'Cash Out in another cash book';

  @override
  String lineFrom(String thing, String name) {
    return '$thing from $name';
  }

  @override
  String lineIn(String cashBook) {
    return 'Cash Out in $cashBook';
  }

  @override
  String lineLate(int count, String line, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$line, $count payments, $amount in all',
    );
    return '$_temp0';
  }

  @override
  String lineTo(String thing, String name) {
    return '$thing to $name';
  }

  @override
  String lineWith(String thing, String name) {
    return '$thing, $name';
  }

  @override
  String get listAllDays => 'All days';

  @override
  String get listAllDone => 'Everything is done.';

  @override
  String get listDay => 'On this day';

  @override
  String get listDayNothing => 'Nothing falls on this day any more.';

  @override
  String get listDone => 'Done and paid';

  @override
  String get listDoneNothing => 'Nothing is done or paid yet.';

  @override
  String get listEveryone => 'Everyone';

  @override
  String get listFoundNothing => 'Nothing found here.';

  @override
  String get markPaid => 'Mark paid';

  @override
  String get mobile => 'Mobile';

  @override
  String get monthAfter => 'Month after';

  @override
  String get monthBefore => 'Month before';

  @override
  String monthBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String monthNothing(String month) {
    return 'Nothing falls in $month.';
  }

  @override
  String get monthPaid => 'Paid or done';

  @override
  String months(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
    );
    return '$_temp0';
  }

  @override
  String monthThings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things to do',
      one: '1 thing to do',
    );
    return '$_temp0';
  }

  @override
  String get monthView => 'Month view';

  @override
  String nextDue(String date) {
    return 'Next due $date.';
  }

  @override
  String nextOne(String day) {
    return 'The next one is $day.';
  }

  @override
  String get nextWeek => 'Next week';

  @override
  String get noDayNoReminder => 'With no day it does not remind.';

  @override
  String get noReminder => 'It does not remind.';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get once => 'Once';

  @override
  String onceOn(String date) {
    return 'Once, on $date';
  }

  @override
  String get onlyThisOne => 'Only this one. The ones after it keep their days.';

  @override
  String over(String amount) {
    return '$amount over';
  }

  @override
  String get overPlan => 'Over the plan';

  @override
  String paidOnDay(String date) {
    return 'Paid $date';
  }

  @override
  String get paneChanges => 'How the amount changed';

  @override
  String paneDeleteLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The bill and its history of $count payments will be removed. Cash Out lines it wrote stay in their cash books. To keep the history, end the bill instead.',
      one: 'The bill and its history of 1 payment will be removed. Cash Out lines it wrote stay in their cash books. To keep the history, end the bill instead.',
    );
    return '$_temp0';
  }

  @override
  String get paneEach => 'each time';

  @override
  String get paneGone => 'This bill was deleted from the account.';

  @override
  String get paneNothingPaid => 'Nothing paid yet.';

  @override
  String get panePaidInAll => 'Paid in all';

  @override
  String get paneRemindBefore => 'Reminds you the day before and on the day, then while overdue';

  @override
  String paneRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Reminds you $days days before and on the day, then while overdue',
    );
    return '$_temp0';
  }

  @override
  String get paneRemindOn => 'Reminds you on the day, then while overdue';

  @override
  String get paneRemindWeek => 'Reminds you a week before and on the day, then while overdue';

  @override
  String get paneVaries => 'varies, about this each time';

  @override
  String get part => 'Part of it';

  @override
  String partLineDeleted(String cashBook) {
    return 'Its line was deleted in $cashBook';
  }

  @override
  String partLineGoes(String cashBook) {
    return 'Its line in $cashBook goes too.';
  }

  @override
  String partLineIn(String cashBook) {
    return 'Also in $cashBook';
  }

  @override
  String partText(String amount, String date) {
    return '$amount on $date no longer counts.';
  }

  @override
  String get partTitle => 'Take back this part?';

  @override
  String get paused => 'Paused';

  @override
  String get payAmount => 'Amount paid';

  @override
  String get payAmountMissing => 'Enter what you paid';

  @override
  String get payChoose => 'Choose a bill';

  @override
  String payDone(String bill) {
    return 'Paid: $bill.';
  }

  @override
  String get payDoneBill => 'bill';

  @override
  String payEarly(String date) {
    return 'Paying early. The next due day becomes $date.';
  }

  @override
  String get payLast => 'This bill comes once, so nothing more is due after this.';

  @override
  String payLastTime(String amount, String date) {
    return 'Last time $amount on $date';
  }

  @override
  String get payLineText => 'An ordinary line in a cash book. Undo takes it away again.';

  @override
  String paymentDue(String bill, String date) {
    return '$bill, due $date';
  }

  @override
  String paymentPaidOn(String date) {
    return 'Paid on $date';
  }

  @override
  String paymentSkipped(String date) {
    return 'Skipped $date';
  }

  @override
  String payNext(String date) {
    return 'The next due day becomes $date.';
  }

  @override
  String get payNoCashBook => 'Add an Expense Tracker to keep bills in a cash book too.';

  @override
  String payOldest(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count due days are unpaid. This pays the oldest, from $date.',
    );
    return '$_temp0';
  }

  @override
  String get payOn => 'Paid on';

  @override
  String get payVaries => 'This bill varies: enter what this one came to';

  @override
  String perYear(String amount) {
    return '$amount a year';
  }

  @override
  String phraseBuy(String thing) {
    return 'Buy $thing';
  }

  @override
  String phraseCollect(String thing) {
    return 'Collect $thing';
  }

  @override
  String phrasePay(String thing) {
    return 'Pay $thing';
  }

  @override
  String get planned => 'Planned';

  @override
  String putOff(String thing) {
    return 'Put off: $thing';
  }

  @override
  String putOffDone(String thing, String day) {
    return '$thing: put off to $day';
  }

  @override
  String get putOffTo => 'Put off to';

  @override
  String refusedCollected(String kind) {
    return 'Money is already collected for this. Take its parts back first to make it $kind.';
  }

  @override
  String get refusedDropped => 'This was dropped. Bring it back first.';

  @override
  String get refusedFinished => 'This is already finished.';

  @override
  String get refusedGone => 'This is no longer here.';

  @override
  String get refusedOpen => 'This is already open.';

  @override
  String refusedPaid(String kind) {
    return 'Money is already paid for this. Take its parts back first to make it $kind.';
  }

  @override
  String get refusedStep => 'This step is no longer here.';

  @override
  String get remindBefore => 'The day before';

  @override
  String remindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
    );
    return '$_temp0';
  }

  @override
  String get remindMe => 'Remind me';

  @override
  String get remindOn => 'On the day';

  @override
  String remindsAt(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Reminds at $time, and $days days before.',
      one: 'Reminds at $time, and the day before.',
      zero: 'Reminds at $time.',
    );
    return '$_temp0';
  }

  @override
  String remindsMorning(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Reminds that morning, and $days days before.',
      one: 'Reminds that morning, and the day before.',
      zero: 'Reminds that morning.',
    );
    return '$_temp0';
  }

  @override
  String get remindWeek => 'A week before';

  @override
  String get rent => 'Rent';

  @override
  String get reopen => 'Open it again';

  @override
  String get reopenDone => 'Open again.';

  @override
  String reopenStays(String cashBook) {
    return 'Open again. Its line in $cashBook stays: you cannot change that cash book.';
  }

  @override
  String get reopenUndo => 'Undo, open it again';

  @override
  String get repeatDay => 'Every day';

  @override
  String get repeatMonth => 'Every month';

  @override
  String get repeatMonths => 'Every few months';

  @override
  String get repeatNever => 'Never';

  @override
  String get repeats => 'Repeats';

  @override
  String get repeatWeek => 'Every week';

  @override
  String get repeatYear => 'Every year';

  @override
  String get reportAfter => 'After that';

  @override
  String get reportBoughtPaid => 'Bought and paid';

  @override
  String get reportByKind => 'By kind';

  @override
  String get reportComingNothing => 'Nothing with an amount is coming up.';

  @override
  String reportComingText(String date) {
    return 'As of $date. What repeats is counted on each of its days, for a year.';
  }

  @override
  String get reportCostNothing => 'No bills that repeat yet. Paused and ended bills cost nothing.';

  @override
  String get reportCostText => 'Bills that repeat, as they stand today';

  @override
  String get reportDifference => 'Difference';

  @override
  String reportFinishedNothing(String period) {
    return 'Nothing with an amount was finished in $period.';
  }

  @override
  String get reportKind => 'Kind';

  @override
  String get reportMonthNothing => 'Nothing is due, paid or done this month.';

  @override
  String get reportOneByOne => 'One by one';

  @override
  String get reportOverUnder => 'Over or under';

  @override
  String get reportPerMonth => 'Per month';

  @override
  String get reportPerYear => 'Per year';

  @override
  String get reportReal => 'Real';

  @override
  String get reportStatus => 'Status';

  @override
  String get reportWhat => 'What';

  @override
  String rowDue(String date) {
    return 'due $date';
  }

  @override
  String rowFrom(String name) {
    return 'from $name';
  }

  @override
  String rowNext(String date) {
    return 'next $date';
  }

  @override
  String rowOf(String planned) {
    return 'of $planned';
  }

  @override
  String rowRepeats(String every) {
    String _temp0 = intl.Intl.selectLogic(
      every,
      {
        'day': 'every day',
        'week': 'every week',
        'month': 'every month',
        'other': 'every year',
      },
    );
    return '$_temp0';
  }

  @override
  String rowSkipped(String date) {
    return 'Skipped, was due $date';
  }

  @override
  String rowSteps(int done, int count) {
    return '$done of $count steps';
  }

  @override
  String rowTo(String name) {
    return 'to $name';
  }

  @override
  String rowUnpaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unpaid',
    );
    return '$_temp0';
  }

  @override
  String rowVaries(String every) {
    return '$every, varies';
  }

  @override
  String sayLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Late by $days days',
      one: 'Late by 1 day',
    );
    return '$_temp0';
  }

  @override
  String sayTodayAt(String time) {
    return 'Today at $time';
  }

  @override
  String sayTomorrowAt(String time) {
    return 'Tomorrow at $time';
  }

  @override
  String get schoolFees => 'School fees';

  @override
  String skipDone(String bill) {
    return 'Skipped: $bill.';
  }

  @override
  String get skipped => 'Skipped';

  @override
  String get skipText => 'It is not paid and no longer due, and you are not reminded about it. Undo brings it back.';

  @override
  String skipTitle(String bill, String date) {
    return 'Skip $bill due $date?';
  }

  @override
  String get someDay => 'Some day';

  @override
  String get steps => 'Steps';

  @override
  String get takeBack => 'Take back';

  @override
  String thingDeleteLines(String cashBooks) {
    return 'What it recorded in $cashBooks stays there.';
  }

  @override
  String get thingDeleteText => 'It goes from the list and from the reports. To keep it, drop it instead.';

  @override
  String get thingDeleteTitle => 'Delete this?';

  @override
  String thingFrom(String name) {
    return 'From $name';
  }

  @override
  String get thingGone => 'Not here';

  @override
  String get thingGoneText => 'This is no longer here.';

  @override
  String thingLate(String day) {
    return 'Late, $day';
  }

  @override
  String get thingLeft => 'Left';

  @override
  String thingTo(String name) {
    return 'To $name';
  }

  @override
  String get thisEvening => 'This evening';

  @override
  String get thisWeek => 'This week';

  @override
  String tickDone(String step) {
    return '$step: ticked';
  }

  @override
  String tickRecord(String amount) {
    return 'Record $amount';
  }

  @override
  String get toBuy => 'To buy';

  @override
  String get toBuyAndPay => 'To buy and pay';

  @override
  String get toCollect => 'To collect';

  @override
  String get toDo => 'To do';

  @override
  String get todoAmount => 'Amount (optional)';

  @override
  String get todoAmountHelp => 'What you think it will be';

  @override
  String get todoDaysLess => 'Fewer days';

  @override
  String get todoDaysMore => 'More days';

  @override
  String get todoHintBuy => 'School shoes';

  @override
  String get todoHintCollect => 'The rest of the money from Ali';

  @override
  String get todoHintOther => 'Ask about the loan';

  @override
  String get todoHintPay => 'The electrician';

  @override
  String get todoImportantText => 'Comes first on its day';

  @override
  String get todoLess => 'Less';

  @override
  String get todoMore => 'More: time, person, steps, repeat';

  @override
  String get todoNoDay => 'No day';

  @override
  String get todoNoDayText => 'With no day it waits under Some day and does not remind.';

  @override
  String get todoNotAmount => 'This is not an amount';

  @override
  String get todoNoTime => 'No time';

  @override
  String get todoOtherHelp => 'Not counted in the totals. Choose Buy, Collect or Pay for that.';

  @override
  String get todoPickDay => 'Pick a day';

  @override
  String todoRemindAt(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Reminds you at $time on that day, and $days days before.',
      one: 'Reminds you at $time on that day, and the day before.',
      zero: 'Reminds you at $time on that day.',
    );
    return '$_temp0';
  }

  @override
  String get todoRemindBefore => 'Also the day before';

  @override
  String get todoRemindDays => 'Also days before';

  @override
  String todoRemindMorning(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Reminds you on the morning of that day, and $days days before.',
      one: 'Reminds you on the morning of that day, and the day before.',
      zero: 'Reminds you on the morning of that day.',
    );
    return '$_temp0';
  }

  @override
  String get todoRemindNever => 'Not at all';

  @override
  String get todoRemindWeb => 'On the web only while this page is open.';

  @override
  String get todoRepeatHelp => 'Finishing it makes the next one.';

  @override
  String get todoSetTime => 'Set a time';

  @override
  String todoStep(int number) {
    return 'Step $number';
  }

  @override
  String get todoStepAdd => 'Add a step';

  @override
  String get todoStepNotAmount => 'Not an amount';

  @override
  String get todoStepRemove => 'Remove this step';

  @override
  String get todoStepsHelp => 'The total of the steps';

  @override
  String get todoTitle => 'What is it?';

  @override
  String get todoTitleMissing => 'Type what it is';

  @override
  String get todoWhen => 'When';

  @override
  String get todoWhoCollect => 'Who to collect from';

  @override
  String get todoWhoPay => 'Who to pay';

  @override
  String get tomorrowInside => 'tomorrow';

  @override
  String get toPay => 'To pay';

  @override
  String get totalsBills => 'Bills a month';

  @override
  String totalsDone(int count) {
    return '$count done';
  }

  @override
  String totalsLate(int count) {
    return '$count late';
  }

  @override
  String get totalsPaid => 'Paid this month';

  @override
  String under(String amount) {
    return '$amount under';
  }

  @override
  String get underPlan => 'Under the plan';

  @override
  String get undoLineElsewhere => 'Its Cash Out line stays: that cash book is not on this device.';

  @override
  String undoLineGoes(String cashBook) {
    return 'Its Cash Out line in $cashBook is removed too.';
  }

  @override
  String undoLineStays(String cashBook) {
    return 'Its Cash Out line stays: you can only view $cashBook.';
  }

  @override
  String get undoPayment => 'Undo payment';

  @override
  String get undoSkip => 'Undo skip';

  @override
  String get undoSkipText => 'Undo makes this due day due again.';

  @override
  String undoText(String date) {
    return 'Undo takes this payment back, so the bill is due again for $date.';
  }

  @override
  String get water => 'Water';
}
