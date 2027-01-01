// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'bookings_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class BookingsTextsEn extends BookingsTexts {
  BookingsTextsEn([String locale = 'en']) : super(locale);

  @override
  String ask(String name, String when, String amount) {
    return 'Hello $name, a reminder about your booking for $when: $amount is still to pay before or on the day. Thank you.';
  }

  @override
  String askAfter(String name, String when, String amount) {
    return 'Hello $name, a reminder about your booking for $when: $amount is still to pay. Thank you.';
  }

  @override
  String askAfterFrom(String name, String business, String when, String amount) {
    return 'Hello $name, a reminder about your booking with $business for $when: $amount is still to pay. Thank you.';
  }

  @override
  String askFrom(String name, String business, String when, String amount) {
    return 'Hello $name, a reminder about your booking with $business for $when: $amount is still to pay before or on the day. Thank you.';
  }

  @override
  String get booking => 'Booking';

  @override
  String bookingNumber(String number) {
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
  String get cancelBooking => 'Cancel booking';

  @override
  String get cancelFree => 'Its dates are free again for other bookings.';

  @override
  String get cancelGiveBack => 'Give it all back';

  @override
  String get cancelKeep => 'Keep it all';

  @override
  String get cancelKept => 'Kept';

  @override
  String get cancelKeptHelp => 'What is kept stays as income.';

  @override
  String get cancelKeptIncome => 'Kept as income';

  @override
  String get cancelNothingPaid => 'Nothing was paid on it.';

  @override
  String get cancelTitle => 'Cancel the booking';

  @override
  String cancelTooMuch(String amount) {
    return 'At most $amount was paid';
  }

  @override
  String cancelWasPaid(String amount) {
    return '$amount was paid. How much is kept?';
  }

  @override
  String get chargeAdd => 'Add a charge';

  @override
  String get chargeBooking => 'Per booking';

  @override
  String get chargeDamage => 'Damage or missing';

  @override
  String get chargeDay => 'Per day';

  @override
  String get chargeExtra => 'Extra';

  @override
  String get chargeHour => 'Per hour';

  @override
  String get chargeLate => 'Late return';

  @override
  String chargeNamed(String kind, String what) {
    return '$kind: $what';
  }

  @override
  String get chargeRemove => 'Remove this charge';

  @override
  String get charges => 'Charges';

  @override
  String get chargeWhat => 'What';

  @override
  String get chargeWhatHint => 'Delivery or decoration';

  @override
  String get customer => 'Customer';

  @override
  String get customerMissing => 'Enter the customer\'s name';

  @override
  String get damage => 'Damage or missing things';

  @override
  String get damageWhat => 'What was damaged or missing';

  @override
  String get damageWhatHint => '3 chairs broken';

  @override
  String get dayFree => 'Free';

  @override
  String dayFreeText(String day) {
    return 'Nothing is booked on $day.';
  }

  @override
  String get dayNothing => 'Nothing booked';

  @override
  String get dayNothingLong => 'Nothing booked on this day.';

  @override
  String get deposit => 'Security deposit';

  @override
  String get depositAskedFor => 'Asked for';

  @override
  String get depositBack => 'Deposit given back';

  @override
  String get depositGivenBack => 'Given back';

  @override
  String get depositHeldApart => 'Security deposit, held apart';

  @override
  String get depositHeldNow => 'Held now';

  @override
  String get depositKept => 'Deposit kept';

  @override
  String get depositKeptForBill => 'Kept towards the bill';

  @override
  String get depositReturned => 'Security deposit given back';

  @override
  String get depositStillToTake => 'Still to take';

  @override
  String get depositTaken => 'Taken';

  @override
  String get discount => 'Discount';

  @override
  String dueBack(String day) {
    return 'Due back $day';
  }

  @override
  String dueBackTime(String day, String time) {
    return 'Due back $day $time';
  }

  @override
  String get dueBackToday => 'Due back today';

  @override
  String dueBackTodayTime(String time) {
    return 'Due back today at $time';
  }

  @override
  String dueBackWas(String day) {
    return 'Was due back $day';
  }

  @override
  String get emptyAdd => 'Add what you hire out';

  @override
  String get emptyText => 'Add what you hire out, a hall, chairs, tents or a car, with its rate by the day, the hour or the booking. Then book it, take an advance and a deposit, and see what is out and what is owed.';

  @override
  String get emptyTitle => 'Hire out by date';

  @override
  String get fieldAt => 'At';

  @override
  String get fieldFrom => 'From';

  @override
  String get fieldTo => 'To';

  @override
  String get finalBill => 'Final bill';

  @override
  String finalBillNumber(String number) {
    return 'Final bill $number';
  }

  @override
  String get formAddFirst => 'Add the things you hire out first';

  @override
  String get formBook => 'Book';

  @override
  String formBookFree(int count) {
    return 'Book $count';
  }

  @override
  String formChargedFor(String length) {
    return 'Charged for $length.';
  }

  @override
  String get formCharges => 'Extra charges';

  @override
  String get formEdit => 'Edit booking';

  @override
  String get formEndBeforeStart => 'The end comes after the start';

  @override
  String get formEndBeforeStartStop => 'The end comes after the start.';

  @override
  String formFreeOf(String free, String all) {
    return '$free of $all free';
  }

  @override
  String get formNoneFree => 'None free on those dates.';

  @override
  String get formNote => 'Note';

  @override
  String get formNoteHint => 'Anything to remember, or for the customer';

  @override
  String get formOneFewer => 'One fewer';

  @override
  String get formOneMore => 'One more';

  @override
  String formOnlyFree(int count) {
    return 'Only $count free on those dates.';
  }

  @override
  String get formPlace => 'Place of the event (optional)';

  @override
  String get formThings => 'Things';

  @override
  String formThingsFor(String length) {
    return 'Things, $length';
  }

  @override
  String get formThingsMissing => 'Choose at least one thing';

  @override
  String formThingsTooMany(String what) {
    return 'More $what than are free on those dates';
  }

  @override
  String get formWhen => 'When';

  @override
  String get formWholeDays => 'Whole days';

  @override
  String get formWithTimes => 'With times';

  @override
  String get givenBackBy => 'Given back by';

  @override
  String get goesOut => 'Goes out today';

  @override
  String goesOutTime(String time) {
    return 'Goes out today at $time';
  }

  @override
  String goesOutWas(String day) {
    return 'Was to go out $day';
  }

  @override
  String get goneText => 'This booking is no longer here.';

  @override
  String get goneTitle => 'Not here';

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
  String get handOver => 'Hand over';

  @override
  String handOverText(int count, String things, String name, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$things go out to $name now, due back on $day.',
      one: '$things goes out to $name now, due back on $day.',
    );
    return '$_temp0';
  }

  @override
  String handOverTextTime(int count, String things, String name, String day, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$things go out to $name now, due back $day at $time.',
      one: '$things goes out to $name now, due back $day at $time.',
    );
    return '$_temp0';
  }

  @override
  String get handOverTitle => 'Hand it over?';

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
  String get homeCollectNone => 'No booking has money to collect.';

  @override
  String get homeComing => 'Coming back';

  @override
  String get homeDeposits => 'Deposits held';

  @override
  String homeDepositsText(String amount) {
    return '$amount in deposits held, to give back on return.';
  }

  @override
  String get homeGoing => 'going out';

  @override
  String get homeGoingOut => 'Going out';

  @override
  String get homeNewHint => 'Book something out (Ctrl+N)';

  @override
  String get homeNothingAhead => 'Nothing booked ahead.';

  @override
  String get homeOut => 'Out now';

  @override
  String get homeReceiveHint => 'Record money received (Ctrl+I)';

  @override
  String get homeToCollect => 'to collect';

  @override
  String homeToday(String day) {
    return 'Today, $day';
  }

  @override
  String get homeUpcoming => 'Coming up';

  @override
  String get kept => 'kept';

  @override
  String keptOf(String total) {
    return 'kept of $total';
  }

  @override
  String lateBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Late by $count days',
      one: 'Late by 1 day',
    );
    return '$_temp0';
  }

  @override
  String lateNotice(String day, String amount) {
    return 'Due back $day. Coming back now adds $amount at the booking\'s rates.';
  }

  @override
  String lateNoticeTime(String day, String time, String amount) {
    return 'Due back $day at $time. Coming back now adds $amount at the booking\'s rates.';
  }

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
      other: '$days days',
      one: '1 day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
    );
    return '$_temp0 ($_temp1)';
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
  String lineBooking(String quantity, String rate) {
    return '$quantity x $rate a booking';
  }

  @override
  String lineDay(int days, String quantity, String rate) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$quantity x $rate a day x $days days',
      one: '$quantity x $rate a day x 1 day',
    );
    return '$_temp0';
  }

  @override
  String lineHour(int hours, String quantity, String rate) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$quantity x $rate an hour x $hours hours',
      one: '$quantity x $rate an hour x 1 hour',
    );
    return '$_temp0';
  }

  @override
  String get menuThings => 'Things you hire out';

  @override
  String get monthAfter => 'Month after';

  @override
  String get monthBefore => 'Month before';

  @override
  String get newBooking => 'New booking';

  @override
  String noteBooking(String number, String customer) {
    return 'Booking $number: $customer';
  }

  @override
  String noteBookingNote(String number, String customer, String note) {
    return 'Booking $number: $customer, $note';
  }

  @override
  String noteCancelled(String number) {
    return 'Booking $number cancelled: given back';
  }

  @override
  String overbookedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Overbooked by $count',
    );
    return '$_temp0';
  }

  @override
  String overbookedLine(int count, String what, String name, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Overbooked by $count: $what for $name, $when.',
    );
    return '$_temp0';
  }

  @override
  String overbookedNotice(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Overbooked by $count: more $what are booked on these dates than you have. Two bookings were probably made at once on different devices. Change or cancel one of them.',
    );
    return '$_temp0';
  }

  @override
  String overpaidNotice(String amount) {
    return 'Paid $amount more than the total. It was probably changed after a payment; check it, or take a payment back.';
  }

  @override
  String get paidBy => 'Paid by';

  @override
  String get paneMoney => 'Money';

  @override
  String paneWithDeposit(String amount) {
    return 'with $amount deposit';
  }

  @override
  String paperDate(String day) {
    return 'Date $day';
  }

  @override
  String get paperDepositHeld => 'Security deposit held';

  @override
  String get paperDepositKept => 'Deposit kept towards the bill';

  @override
  String get paperDepositText => 'The security deposit is not part of the bill: it is given back on return, less any charge for damage or missing things.';

  @override
  String get paperDepositToPay => 'Security deposit to pay';

  @override
  String get paperFor => 'For';

  @override
  String get paperHow => 'How';

  @override
  String paperNumber(String number) {
    return 'No. $number';
  }

  @override
  String paperPage(String page, String pages) {
    return 'Page $page of $pages';
  }

  @override
  String get paperPaid => 'Paid so far';

  @override
  String get paperPlace => 'Place';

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
  String get pillBooked => 'Booked';

  @override
  String get pillCancelled => 'Cancelled';

  @override
  String get pillOut => 'Out';

  @override
  String get pillReturned => 'Returned';

  @override
  String rate(String by) {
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
  String rateEach(String by, String rate) {
    String _temp0 = intl.Intl.selectLogic(
      by,
      {
        'day': '$rate a day',
        'hour': '$rate an hour',
        'other': '$rate a booking',
      },
    );
    return '$_temp0';
  }

  @override
  String get receipt => 'Payment receipt';

  @override
  String receiptAbout(String number, String when) {
    return 'Booking $number, $when';
  }

  @override
  String get receiptDeposit => 'Security deposit, given back on return';

  @override
  String get receiptFor => 'this booking';

  @override
  String receiptReceived(String amount) {
    return 'Received: $amount';
  }

  @override
  String get receive => 'Receive payment';

  @override
  String get received => 'Received';

  @override
  String receiveDepositHeld(String amount) {
    return '$amount held already. Kept apart from income and given back on return.';
  }

  @override
  String get receiveDepositHelp => 'Kept apart from income and given back on return, less any damage.';

  @override
  String get receiveFor => 'For';

  @override
  String receiveHelp(String total, String paid, String balance) {
    return 'Total $total, paid $paid, still to pay $balance';
  }

  @override
  String receiveLine(String book) {
    return 'Also a Cash In line in $book.';
  }

  @override
  String receiveLineGone(String book) {
    return 'Its Cash In line was deleted in $book.';
  }

  @override
  String get receiveMissing => 'Enter the amount received';

  @override
  String get receiveNoBook => 'Add an Expense Tracker or a Shop to keep this money in a cash book too.';

  @override
  String get receiveNotesHint => 'A cheque number or a reference';

  @override
  String get receiveOn => 'Received on';

  @override
  String get receiveOnlyPayment => 'Only the payment is written there: the deposit is not income.';

  @override
  String receiveRefused(String reason) {
    return '$reason Check the amount and try again.';
  }

  @override
  String receiveTooMuch(String amount) {
    return 'More than the booking owes: at most $amount';
  }

  @override
  String get receiveTowards => 'Towards the booking';

  @override
  String get refuseCancelled => 'A cancelled booking cannot be changed.';

  @override
  String get refuseCancelledPayments => 'This booking was cancelled and its money settled, so its payments stay.';

  @override
  String get refuseDeposit => 'This booking is back: a deposit is no longer taken.';

  @override
  String refuseDepositBack(String amount) {
    return 'Only $amount of the deposit is held, so no more can be given back.';
  }

  @override
  String get refuseDepositSettled => 'The deposit on this receipt was settled when the booking closed, so it stays.';

  @override
  String get refuseEnd => 'A booking ends after it starts.';

  @override
  String refuseFew(int count, String what, String asked) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Only $count of $what are free on those dates, not $asked.',
      one: 'Only 1 of $what is free on those dates, not $asked.',
    );
    return '$_temp0';
  }

  @override
  String get refuseHandedOver => 'This booking has been handed over: take it back instead.';

  @override
  String get refuseHandOver => 'This booking can no longer be handed over.';

  @override
  String refuseItemMost(String most) {
    return '$most of these are booked at one time, so you need at least $most. Change or cancel a booking first.';
  }

  @override
  String get refuseItemUsed => 'A booking that is not back yet has this. Change or cancel it first.';

  @override
  String refuseKeep(String amount) {
    return '$amount was paid, so no more can be kept.';
  }

  @override
  String get refuseNoCustomer => 'A booking needs a customer.';

  @override
  String get refuseNoItem => 'A booking needs at least one thing.';

  @override
  String get refuseNoItemName => 'A thing needs a name.';

  @override
  String refuseNone(String many, String what) {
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
  String get refuseNothing => 'Nothing to receive.';

  @override
  String get refusePayment => 'This booking can no longer take a payment.';

  @override
  String get refuseReturn => 'This booking can no longer be returned.';

  @override
  String get refuseReturned => 'This booking is back, so it can no longer be changed.';

  @override
  String get refuseThingGone => 'A thing in this booking is no longer here.';

  @override
  String get refuseTooMuch => 'More than the booking still owes.';

  @override
  String remindBack(String things, String name) {
    return 'Due back today: $things from $name';
  }

  @override
  String remindLate(int days, String things, String name) {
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
  String get reportBooked => 'Most booked';

  @override
  String get reportCustomersOwing => 'Customers owing';

  @override
  String get reportDaysBooked => 'Days booked';

  @override
  String reportDaysOf(String days, String all) {
    return '$days of $all';
  }

  @override
  String get reportDepositsNone => 'No deposit held.';

  @override
  String get reportEach => 'Each booking';

  @override
  String get reportEarned => 'Earned';

  @override
  String get reportHave => 'Have';

  @override
  String get reportHeld => 'Held';

  @override
  String get reportHeldFor => 'Held for';

  @override
  String get reportKept => 'Kept';

  @override
  String get reportNobodyOwes => 'Nobody owes anything.';

  @override
  String get reportNone => 'None.';

  @override
  String reportNoneIn(String period) {
    return 'No bookings in $period.';
  }

  @override
  String get reportNothing => 'Nothing to hire out yet.';

  @override
  String get reportNotStarted => 'Not started yet';

  @override
  String get reportOwed => 'Owed';

  @override
  String reportSettled(String period) {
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
  String get reportStatus => 'Status';

  @override
  String get reportStillToCollect => 'Still to collect';

  @override
  String get reportThing => 'Thing';

  @override
  String get reportThings => 'Things';

  @override
  String get reportValue => 'Value';

  @override
  String get returnAmountBooking => 'Booking';

  @override
  String get returnAt => 'At';

  @override
  String returnDepositHelp(String amount) {
    return '$amount held. What is not given back is kept towards the bill.';
  }

  @override
  String returnDepositTooMuch(String amount) {
    return 'At most $amount is held';
  }

  @override
  String get returnExtra => 'Late and damage';

  @override
  String get returnLateCharge => 'Late charge';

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
  String get returnMark => 'Mark as returned';

  @override
  String get returnOn => 'Came back on';

  @override
  String returnOnTime(String day) {
    return 'On time: due back $day.';
  }

  @override
  String returnOnTimeAt(String day, String time) {
    return 'On time: due back $day $time.';
  }

  @override
  String get returnPaidInFull => 'Paid in full';

  @override
  String get returnTitle => 'Back from the hire';

  @override
  String get returnToPay => 'Still to pay';

  @override
  String get sendBill => 'Send the final bill';

  @override
  String get sendSlip => 'Send the booking slip';

  @override
  String get slip => 'Booking slip';

  @override
  String slipNumber(String number) {
    return 'Booking slip $number';
  }

  @override
  String get slipShort => 'Slip';

  @override
  String get takeBack => 'Take back';

  @override
  String takeBackLine(String book) {
    return 'Its Cash In line in $book goes too.';
  }

  @override
  String get takeBackPayment => 'Take back this payment';

  @override
  String takeBackText(String amount, String day) {
    return '$amount on $day no longer counts.';
  }

  @override
  String get takeBackTitle => 'Take back this payment?';

  @override
  String get takenBackText => 'This payment no longer counts.';

  @override
  String get takenBackTitle => 'Payment taken back';

  @override
  String get thingAdd => 'Add a thing';

  @override
  String get thingCharged => 'Charged';

  @override
  String get thingDeposit => 'Security deposit (optional)';

  @override
  String get thingDepositHelp => 'Asked for once per booking, given back on return';

  @override
  String thingDepositOf(String amount) {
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
  String get thingHowMany => 'How many';

  @override
  String get thingHowManyHelp => 'You have';

  @override
  String get thingLimit => 'A booking can never take more than you have on the same dates.';

  @override
  String thingMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of them',
    );
    return '$_temp0';
  }

  @override
  String get thingMissing => 'Enter its name';

  @override
  String get thingNameHint => 'Hall, chairs, tent, generator or car';

  @override
  String get thingOne => 'one';

  @override
  String thingQuantity(String quantity, String name) {
    return '$quantity $name';
  }

  @override
  String get thingRateMissing => 'Enter its rate';

  @override
  String thingRemove(String name) {
    return 'Remove $name?';
  }

  @override
  String get thingRemoveText => 'It can no longer be booked. Past bookings keep it with their lines.';

  @override
  String get thingsNone => 'Nothing yet';

  @override
  String get thingsNoneText => 'Add each thing you hire out: a hall, chairs, tents, a generator or a car, with its rate.';

  @override
  String get tileCancelled => 'cancelled';

  @override
  String get tilePaid => 'paid';

  @override
  String get toCollect => 'To collect';

  @override
  String toCollectAmount(String amount) {
    return '$amount to collect';
  }

  @override
  String wasCancelled(String day) {
    return 'Cancelled $day';
  }

  @override
  String wasHandedOver(String day) {
    return 'Handed over $day';
  }

  @override
  String wasReturned(String day) {
    return 'Returned $day';
  }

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
