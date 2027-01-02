// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'bookings_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class BookingsTextsEn extends BookingsTexts {
  BookingsTextsEn([String locale = 'en']) : super(locale);

  @override
  String askAfter(String from, String name, String shop, String when, String amount) {
    String _temp0 = intl.Intl.selectLogic(
      from,
      {
        'shop': 'Hello $name, a reminder about your booking with $shop for $when: $amount is still to pay. Thank you.',
        'other': 'Hello $name, a reminder about your booking for $when: $amount is still to pay. Thank you.',
      },
    );
    return '$_temp0';
  }

  @override
  String askBefore(String from, String name, String shop, String when, String amount) {
    String _temp0 = intl.Intl.selectLogic(
      from,
      {
        'shop': 'Hello $name, a reminder about your booking with $shop for $when: $amount is still to pay before or on the day. Thank you.',
        'other': 'Hello $name, a reminder about your booking for $when: $amount is still to pay before or on the day. Thank you.',
      },
    );
    return '$_temp0';
  }

  @override
  String get at => 'At';

  @override
  String get balance => 'Balance';

  @override
  String get booking => 'Booking';

  @override
  String get bookingCancel => 'Cancel booking';

  @override
  String get bookingEdit => 'Edit booking';

  @override
  String get bookingGone => 'This booking is no longer here.';

  @override
  String get bookingNew => 'New booking';

  @override
  String bookingNumbered(String number) {
    return 'Booking $number';
  }

  @override
  String get bookings => 'Bookings';

  @override
  String bookingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bookings',
      one: '1 booking',
    );
    return '$_temp0';
  }

  @override
  String get bookThisDay => 'Book this day';

  @override
  String get calendar => 'Calendar';

  @override
  String get cameBackOn => 'Came back on';

  @override
  String get cancelDepositBack => 'Security deposit given back';

  @override
  String get cancelFree => 'Its dates are free again for other bookings.';

  @override
  String get cancelGiveAll => 'Give it all back';

  @override
  String get cancelKeepAll => 'Keep it all';

  @override
  String get cancelKeptHelp => 'What is kept stays as income.';

  @override
  String get cancelKeptIncome => 'Kept as income';

  @override
  String cancelKeptOver(String amount) {
    return 'At most $amount was paid';
  }

  @override
  String get cancelNothingPaid => 'Nothing was paid on it.';

  @override
  String get cancelTitle => 'Cancel the booking';

  @override
  String cancelWasPaid(String amount) {
    return '$amount was paid. How much is kept?';
  }

  @override
  String get chargeByBooking => 'Per booking';

  @override
  String get chargeByDay => 'Per day';

  @override
  String get chargeByHour => 'Per hour';

  @override
  String get chargeDamage => 'Damage or missing';

  @override
  String get chargeExtra => 'Extra';

  @override
  String get chargeLate => 'Late return';

  @override
  String chargeOf(String kind, String what) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'late': 'Late return: $what',
        'other': 'Damage or missing: $what',
      },
    );
    return '$_temp0';
  }

  @override
  String get customer => 'Customer';

  @override
  String get dayFrom => 'From';

  @override
  String get dayTo => 'To';

  @override
  String get deposit => 'Security deposit';

  @override
  String get depositAlsoIn => 'Also record the deposit as Cash In';

  @override
  String get depositAlsoInText => 'One line in a cash book, though the deposit is not income. Taking it back here takes the line away too.';

  @override
  String get depositAlsoOut => 'Also record the deposit as Cash Out';

  @override
  String get depositAlsoOutText => 'One line in a cash book, of what is given back. A deposit that is kept writes no line.';

  @override
  String get depositBack => 'Deposit given back';

  @override
  String depositLine(String account) {
    return 'The deposit is a Cash In line in $account.';
  }

  @override
  String depositLineDeleted(String account) {
    return 'The Cash In line of the deposit was deleted in $account.';
  }

  @override
  String depositLineTaken(String account) {
    return 'The Cash In line of the deposit in $account goes too.';
  }

  @override
  String get depositsHeld => 'Deposits held';

  @override
  String get depositToPay => 'Security deposit to pay';

  @override
  String get discount => 'Discount';

  @override
  String dueBackIn(int days, String things, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due back in $days days: $things from $name',
      one: 'Due back tomorrow: $things from $name',
    );
    return '$_temp0';
  }

  @override
  String dueStart(String when, String name, String things) {
    return '$when: $name, $things';
  }

  @override
  String dueStartAt(String when, String name, String things, String place) {
    return '$when: $name, $things at $place';
  }

  @override
  String dueStartLate(int days, String things, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Not handed over, $days days late: $things for $name',
      one: 'Not handed over, 1 day late: $things for $name',
    );
    return '$_temp0';
  }

  @override
  String get endBeforeStart => 'The end comes after the start';

  @override
  String get endBeforeStartText => 'The end comes after the start.';

  @override
  String get finalBill => 'Final bill';

  @override
  String get formBook => 'Book';

  @override
  String formBookFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Book $count',
    );
    return '$_temp0';
  }

  @override
  String get formChargeAdd => 'Add a charge';

  @override
  String formChargedFor(String length) {
    return 'Charged for $length.';
  }

  @override
  String get formChargeRemove => 'Remove this charge';

  @override
  String get formCharges => 'Extra charges';

  @override
  String get formChargesSum => 'Charges';

  @override
  String get formChargeWhat => 'What';

  @override
  String get formChargeWhatHint => 'Delivery or decoration';

  @override
  String get formDepositApart => 'Security deposit, held apart';

  @override
  String get formFewer => 'One fewer';

  @override
  String formFreeOf(int free, int total) {
    return '$free of $total free';
  }

  @override
  String get formMore => 'One more';

  @override
  String get formNameMissing => 'Enter the customer\'s name';

  @override
  String get formNoneFree => 'None free on those dates.';

  @override
  String get formNote => 'Note';

  @override
  String get formNoteHint => 'Anything to remember, or for the customer';

  @override
  String formOnlyFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Only $count free on those dates.',
    );
    return '$_temp0';
  }

  @override
  String formOver(String what) {
    return 'More $what than are free on those dates';
  }

  @override
  String get formPlace => 'Place of the event (optional)';

  @override
  String get formThingMissing => 'Choose at least one thing';

  @override
  String get formThingsFirst => 'Add the things you hire out first';

  @override
  String formThingsFor(String length) {
    return 'Things, $length';
  }

  @override
  String get formWholeDays => 'Whole days';

  @override
  String get formWithTimes => 'With times';

  @override
  String get givenBack => 'Given back';

  @override
  String get givenBackBy => 'Given back by';

  @override
  String get guideAdd => 'Press here to add the first thing you hire out, such as a hall, a car or chairs.';

  @override
  String get guideBook => 'When someone wants it, press here to book it for their dates.';

  @override
  String get guideCalendar => 'The calendar shows what is booked on each day.';

  @override
  String get guideName => 'Type what it is called.';

  @override
  String get guideRate => 'Choose how you charge for it, and type the rate.';

  @override
  String get guideSave => 'Press to add it.';

  @override
  String get homeBack => 'coming back';

  @override
  String homeBackLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'back, $count late',
    );
    return '$_temp0';
  }

  @override
  String get homeBackToday => 'Due back today';

  @override
  String homeBackTodayAt(String time) {
    return 'Due back today at $time';
  }

  @override
  String homeBackWas(String day) {
    return 'Was due back $day';
  }

  @override
  String get homeBookHint => 'Book something out (Ctrl+N)';

  @override
  String homeClash(int count, String what, String name, String when) {
    return 'Overbooked by $count: $what for $name, $when.';
  }

  @override
  String get homeComingBack => 'Coming back';

  @override
  String get homeComingUp => 'Coming up';

  @override
  String get homeDayEmpty => 'Nothing booked on this day.';

  @override
  String get homeDayFree => 'Free';

  @override
  String homeDayFreeText(String day) {
    return 'Nothing is booked on $day.';
  }

  @override
  String get homeDayNone => 'Nothing booked';

  @override
  String homeDepositsHeld(String amount) {
    return '$amount in deposits held, to give back on return.';
  }

  @override
  String homeDueBack(String day) {
    return 'Due back $day';
  }

  @override
  String homeDueBackAt(String day, String time) {
    return 'Due back $day $time';
  }

  @override
  String get homeEmpty => 'Hire out by date';

  @override
  String get homeEmptyAdd => 'Add what you hire out';

  @override
  String get homeEmptyText => 'Add what you hire out, a hall, chairs, tents or a car, with its rate by the day, the hour or the booking. Then book it, take an advance and a deposit, and see what is out and what is owed.';

  @override
  String get homeGoes => 'going out';

  @override
  String get homeGoesToday => 'Goes out today';

  @override
  String homeGoesTodayAt(String time) {
    return 'Goes out today at $time';
  }

  @override
  String homeGoesWas(String day) {
    return 'Was to go out $day';
  }

  @override
  String get homeGoingOut => 'Going out';

  @override
  String get homeNothingAhead => 'Nothing booked ahead.';

  @override
  String get homeOutNow => 'Out now';

  @override
  String get homeReceiveHint => 'Record money received (Ctrl+I)';

  @override
  String homeToday(String day) {
    return 'Today, $day';
  }

  @override
  String get kept => 'Kept';

  @override
  String get keptTowardsBill => 'Kept towards the bill';

  @override
  String lengthDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String lengthDaysHours(int days, int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ($hours hours)',
    );
    return '$_temp0';
  }

  @override
  String lengthHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String lineBooking(int quantity, String rate) {
    return '$quantity x $rate a booking';
  }

  @override
  String lineDays(int days, int quantity, String rate) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$quantity x $rate a day x $days days',
      one: '$quantity x $rate a day x 1 day',
    );
    return '$_temp0';
  }

  @override
  String lineHours(int hours, int quantity, String rate) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$quantity x $rate an hour x $hours hours',
      one: '$quantity x $rate an hour x 1 hour',
    );
    return '$_temp0';
  }

  @override
  String get monthAfter => 'Month after';

  @override
  String get monthBefore => 'Month before';

  @override
  String noteCancelled(String number) {
    return 'Booking $number cancelled: given back';
  }

  @override
  String noteDeposit(String number, String name) {
    return 'Booking $number: deposit from $name';
  }

  @override
  String noteDepositBack(String number, String name) {
    return 'Booking $number: deposit given back to $name';
  }

  @override
  String notePaid(String number, String name) {
    return 'Booking $number: $name';
  }

  @override
  String notePaidWith(String number, String name, String note) {
    return 'Booking $number: $name, $note';
  }

  @override
  String get notHere => 'Not here';

  @override
  String get nothingToCollect => 'No booking has money to collect.';

  @override
  String get owed => 'Owed';

  @override
  String get paid => 'Paid';

  @override
  String get paidInFull => 'Paid in full';

  @override
  String get paneAskedFor => 'Asked for';

  @override
  String paneCancelled(String day) {
    return 'Cancelled $day';
  }

  @override
  String paneHandedOver(String day) {
    return 'Handed over $day';
  }

  @override
  String get paneHandOver => 'Hand over';

  @override
  String paneHandOverText(int count, String things, String name, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$things go out to $name now, due back on $day.',
      one: '$things goes out to $name now, due back on $day.',
    );
    return '$_temp0';
  }

  @override
  String paneHandOverTextAt(int count, String things, String name, String day, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$things go out to $name now, due back $day at $time.',
      one: '$things goes out to $name now, due back $day at $time.',
    );
    return '$_temp0';
  }

  @override
  String get paneHandOverTitle => 'Hand it over?';

  @override
  String get paneHeldNow => 'Held now';

  @override
  String paneKeptOf(String amount) {
    return 'kept of $amount';
  }

  @override
  String paneLate(String day, String amount) {
    return 'Due back $day. Coming back now adds $amount at the booking\'s rates.';
  }

  @override
  String paneLateAt(String day, String time, String amount) {
    return 'Due back $day at $time. Coming back now adds $amount at the booking\'s rates.';
  }

  @override
  String get paneMoney => 'Money';

  @override
  String paneOverbooked(int count, String what) {
    return 'Overbooked by $count: more $what are booked on these dates than you have. Two bookings were probably made at once on different devices. Change or cancel one of them.';
  }

  @override
  String paneOverpaid(String amount) {
    return 'Paid $amount more than the total. It was probably changed after a payment; check it, or take a payment back.';
  }

  @override
  String get paneReturned => 'Returned';

  @override
  String paneReturnedOn(String day) {
    return 'Returned $day';
  }

  @override
  String get paneSendBill => 'Send the final bill';

  @override
  String get paneSendSlip => 'Send the booking slip';

  @override
  String get paneSlip => 'Slip';

  @override
  String get paneStillToTake => 'Still to take';

  @override
  String get paneTaken => 'Taken';

  @override
  String paneToCollect(String amount) {
    return '$amount to collect';
  }

  @override
  String paneWithDeposit(String amount) {
    return 'with $amount deposit';
  }

  @override
  String paperDate(String date) {
    return 'Date $date';
  }

  @override
  String get paperDepositHeld => 'Security deposit held';

  @override
  String get paperDepositKept => 'Deposit kept towards the bill';

  @override
  String get paperDepositNote => 'The security deposit is not part of the bill: it is given back on return, less any charge for damage or missing things.';

  @override
  String get paperFor => 'For';

  @override
  String get paperHow => 'How';

  @override
  String paperNumber(String number) {
    return 'No. $number';
  }

  @override
  String paperPage(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get paperPaidSoFar => 'Paid so far';

  @override
  String get paperPlace => 'Place';

  @override
  String get paperSlip => 'Booking slip';

  @override
  String get paperThanks => 'Thank you.';

  @override
  String get paperWhat => 'What';

  @override
  String paperWhen(String when, String length) {
    return '$when ($length)';
  }

  @override
  String get payment => 'Payment';

  @override
  String rate(String by, String amount) {
    String _temp0 = intl.Intl.selectLogic(
      by,
      {
        'day': '$amount a day',
        'hour': '$amount an hour',
        'other': '$amount a booking',
      },
    );
    return '$_temp0';
  }

  @override
  String rateLabel(String by) {
    String _temp0 = intl.Intl.selectLogic(
      by,
      {
        'day': 'Rate a day',
        'hour': 'Rate an hour',
        'other': 'Rate a booking',
      },
    );
    return '$_temp0';
  }

  @override
  String receiptAbout(String number, String when) {
    return 'Booking $number, $when';
  }

  @override
  String get receiptDeposit => 'Security deposit, given back on return';

  @override
  String get receiptGone => 'Payment taken back';

  @override
  String get receiptGoneText => 'This payment no longer counts.';

  @override
  String receiptLine(String account) {
    return 'Also a Cash In line in $account.';
  }

  @override
  String receiptLineDeleted(String account) {
    return 'Its Cash In line was deleted in $account.';
  }

  @override
  String get receiptOutstanding => 'this booking';

  @override
  String receiptReceived(String amount) {
    return 'Received: $amount';
  }

  @override
  String get receiptTakeBack => 'Take back this payment';

  @override
  String get receiptTakeBackButton => 'Take back';

  @override
  String receiptTakeBackText(String amount, String day) {
    return '$amount on $day no longer counts.';
  }

  @override
  String receiptTakeBackTextLine(String amount, String day, String account) {
    return '$amount on $day no longer counts. Its Cash In line in $account goes too.';
  }

  @override
  String get receiptTakeBackTitle => 'Take back this payment?';

  @override
  String get receiptTitle => 'Payment receipt';

  @override
  String get receive => 'Receive payment';

  @override
  String get receiveAmount => 'Towards the booking';

  @override
  String receiveAmountHelp(String total, String paid, String left) {
    return 'Total $total, paid $paid, still to pay $left';
  }

  @override
  String get receiveAmountMissing => 'Enter the amount received';

  @override
  String get received => 'Received';

  @override
  String receiveDepositHeld(String amount) {
    return '$amount held already. Kept apart from income and given back on return.';
  }

  @override
  String get receiveDepositHelp => 'Kept apart from income and given back on return, less any damage.';

  @override
  String get receiveDepositNotIncome => 'Only the payment is written there: the deposit is not income.';

  @override
  String get receiveFor => 'For';

  @override
  String get receiveNoCashBook => 'Add an Expense Tracker or a Shop to keep this money in a cash book too.';

  @override
  String get receiveNoteHint => 'A cheque number or a reference';

  @override
  String get receiveOn => 'Received on';

  @override
  String receiveOver(String amount) {
    return 'More than the booking owes: at most $amount';
  }

  @override
  String get receivePaidBy => 'Paid by';

  @override
  String get refuseBack => 'This booking is back, so it can no longer be changed.';

  @override
  String get refuseCancelled => 'A cancelled booking cannot be changed.';

  @override
  String get refuseCustomer => 'A booking needs a customer.';

  @override
  String refuseDepositBack(String amount) {
    return 'Only $amount of the deposit is held, so no more can be given back.';
  }

  @override
  String get refuseDepositLate => 'This booking is back: a deposit is no longer taken.';

  @override
  String get refuseDepositSettled => 'The deposit on this receipt was settled when the booking closed, so it stays.';

  @override
  String get refuseEnd => 'A booking ends after it starts.';

  @override
  String refuseFull(int free, String what, int asked) {
    String _temp0 = intl.Intl.pluralLogic(
      free,
      locale: localeName,
      other: 'Only $free of $what are free on those dates, not $asked.',
      one: 'Only $free of $what is free on those dates, not $asked.',
    );
    return '$_temp0';
  }

  @override
  String refuseFullAll(String many, String what) {
    String _temp0 = intl.Intl.selectLogic(
      many,
      {
        'yes': 'No $what are free on those dates.',
        'other': 'No $what is free on those dates.',
      },
    );
    return '$_temp0';
  }

  @override
  String get refuseHandedOver => 'This booking has been handed over: take it back instead.';

  @override
  String get refuseHandOver => 'This booking can no longer be handed over.';

  @override
  String refuseKept(String amount) {
    return '$amount was paid, so no more can be kept.';
  }

  @override
  String refuseMost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of these are booked at one time, so you need at least $count. Change or cancel a booking first.',
    );
    return '$_temp0';
  }

  @override
  String get refuseNothing => 'Nothing to receive. Check the amount and try again.';

  @override
  String get refuseNoThing => 'A booking needs at least one thing.';

  @override
  String get refuseOver => 'More than the booking still owes. Check the amount and try again.';

  @override
  String get refusePayment => 'This booking can no longer take a payment.';

  @override
  String get refuseReturn => 'This booking can no longer be returned.';

  @override
  String get refuseSettled => 'This booking was cancelled and its money settled, so its payments stay.';

  @override
  String get refuseThingGone => 'A thing in this booking is no longer here.';

  @override
  String get refuseThingName => 'A thing needs a name.';

  @override
  String get refuseThingUsed => 'A booking that is not back yet has this. Change or cancel it first.';

  @override
  String remindBack(String things, String name) {
    return 'Due back today: $things from $name';
  }

  @override
  String remindBackLate(int days, String things, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Not back, $days days late: $things from $name',
      one: 'Not back, 1 day late: $things from $name',
    );
    return '$_temp0';
  }

  @override
  String remindOwed(String name, String amount, String day) {
    return 'Unpaid: $name owes $amount for the booking of $day';
  }

  @override
  String remindStart(String name, String things) {
    return 'Tomorrow: $name, $things';
  }

  @override
  String remindStartAt(String name, String things, String place) {
    return 'Tomorrow: $name, $things at $place';
  }

  @override
  String get reportDaysBooked => 'Days booked';

  @override
  String reportDaysOf(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of $days',
    );
    return '$_temp0';
  }

  @override
  String get reportDepositsNone => 'No deposit held.';

  @override
  String get reportEachBooking => 'Each booking';

  @override
  String get reportEarned => 'Earned';

  @override
  String get reportHave => 'Have';

  @override
  String get reportHeld => 'Held';

  @override
  String get reportHeldFor => 'Held for';

  @override
  String get reportMostBooked => 'Most booked';

  @override
  String get reportMostBookedNone => 'None';

  @override
  String reportNone(String period) {
    return 'No bookings in $period.';
  }

  @override
  String get reportNoThings => 'Nothing to hire out yet.';

  @override
  String get reportNotStarted => 'Not started yet';

  @override
  String get reportOwedNobody => 'Nobody owes anything.';

  @override
  String get reportOwedNone => 'None.';

  @override
  String get reportOwing => 'Customers owing';

  @override
  String reportSettledIn(String period) {
    return 'Settled in $period';
  }

  @override
  String reportSettledNone(String period) {
    return 'No deposit given back or kept in $period.';
  }

  @override
  String get reportSince => 'Since';

  @override
  String get reportStarted => 'Already started';

  @override
  String get reportStillToCollect => 'Still to collect';

  @override
  String get reportThing => 'Thing';

  @override
  String get reportValue => 'Value';

  @override
  String get returnDamage => 'Damage or missing things';

  @override
  String get returnDamageNote => 'What was damaged or missing';

  @override
  String get returnDamageNoteHint => '3 chairs broken';

  @override
  String returnDepositHelp(String amount) {
    return '$amount held. What is not given back is kept towards the bill.';
  }

  @override
  String get returnDepositKept => 'Deposit kept';

  @override
  String returnDepositOver(String amount) {
    return 'At most $amount is held';
  }

  @override
  String get returnLateCharge => 'Late charge';

  @override
  String get returnLateDamage => 'Late and damage';

  @override
  String returnLateDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Late by $days days, charged at the booking\'s rates.',
      one: 'Late by 1 day, charged at the booking\'s rates.',
    );
    return '$_temp0';
  }

  @override
  String returnLateHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Late by $hours hours, charged at the booking\'s rates.',
      one: 'Late by 1 hour, charged at the booking\'s rates.',
    );
    return '$_temp0';
  }

  @override
  String returnOnTime(String day) {
    return 'On time: due back $day.';
  }

  @override
  String returnOnTimeAt(String day, String time) {
    return 'On time: due back $day $time.';
  }

  @override
  String get returnSave => 'Mark as returned';

  @override
  String get returnStillToPay => 'Still to pay';

  @override
  String get returnTitle => 'Back from the hire';

  @override
  String status(String status) {
    String _temp0 = intl.Intl.selectLogic(
      status,
      {
        'booked': 'Booked',
        'out': 'Out',
        'returned': 'Returned',
        'other': 'Cancelled',
      },
    );
    return '$_temp0';
  }

  @override
  String get statusColumn => 'Status';

  @override
  String statusLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Late by $days days',
      one: 'Late by 1 day',
    );
    return '$_temp0';
  }

  @override
  String statusOver(int count) {
    return 'Overbooked by $count';
  }

  @override
  String get thingAdd => 'Add a thing';

  @override
  String get thingCharged => 'Charged';

  @override
  String thingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of them',
      one: 'one',
    );
    return '$_temp0';
  }

  @override
  String get thingDeposit => 'Security deposit (optional)';

  @override
  String get thingDepositHelp => 'Asked for once per booking, given back on return';

  @override
  String thingDepositIs(String amount) {
    return 'deposit $amount';
  }

  @override
  String thingEdit(String name) {
    return 'Edit $name';
  }

  @override
  String thingFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count free',
    );
    return '$_temp0';
  }

  @override
  String get thingHave => 'You have';

  @override
  String get thingLimit => 'A booking can never take more than you have on the same dates.';

  @override
  String get thingMany => 'How many';

  @override
  String get thingNameHint => 'Hall, chairs, tent, generator or car';

  @override
  String get thingNameMissing => 'Enter its name';

  @override
  String get thingRateMissing => 'Enter its rate';

  @override
  String get thingRemoveText => 'It can no longer be booked. Past bookings keep it with their lines.';

  @override
  String thingRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get things => 'Things';

  @override
  String get thingsNone => 'Nothing yet';

  @override
  String get thingsNoneText => 'Add each thing you hire out: a hall, chairs, tents, a generator or a car, with its rate.';

  @override
  String get thingsYouHire => 'Things you hire out';

  @override
  String get tileCancelled => 'cancelled';

  @override
  String get tileKept => 'kept';

  @override
  String get tilePaid => 'paid';

  @override
  String get toCollect => 'To collect';

  @override
  String get toCollectInside => 'to collect';

  @override
  String get when => 'When';

  @override
  String whenDays(String from, String to) {
    return '$from to $to';
  }

  @override
  String whenHours(String day, String from, String to) {
    return '$day, $from to $to';
  }

  @override
  String whenTimes(String fromDay, String fromTime, String toDay, String toTime) {
    return '$fromDay $fromTime to $toDay $toTime';
  }
}
