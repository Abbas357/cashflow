import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'bookings_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of BookingsTexts
/// returned by `BookingsTexts.of(context)`.
///
/// Applications need to include `BookingsTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/bookings_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: BookingsTexts.localizationsDelegates,
///   supportedLocales: BookingsTexts.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the BookingsTexts.supportedLocales
/// property.
abstract class BookingsTexts {
  BookingsTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static BookingsTexts of(BuildContext context) {
    return Localizations.of<BookingsTexts>(context, BookingsTexts)!;
  }

  static const LocalizationsDelegate<BookingsTexts> delegate = _BookingsTextsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en')
  ];

  /// A message to a customer whose booking is over. The choice says whether the name of the business is known.
  ///
  /// In en, this message translates to:
  /// **'{from, select, shop{Hello {name}, a reminder about your booking with {shop} for {when}: {amount} is still to pay. Thank you.} other{Hello {name}, a reminder about your booking for {when}: {amount} is still to pay. Thank you.}}'**
  String askAfter(String from, String name, String shop, String when, String amount);

  /// A message to a customer. The choice says whether the name of the business is known.
  ///
  /// In en, this message translates to:
  /// **'{from, select, shop{Hello {name}, a reminder about your booking with {shop} for {when}: {amount} is still to pay before or on the day. Thank you.} other{Hello {name}, a reminder about your booking for {when}: {amount} is still to pay before or on the day. Thank you.}}'**
  String askBefore(String from, String name, String shop, String when, String amount);

  /// The label of a field: the time of day.
  ///
  /// In en, this message translates to:
  /// **'At'**
  String get at;

  /// Beside an amount, and on a paper: what is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// A title, and beside an amount: the hire itself.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get booking;

  /// A button: the hire does not happen.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get bookingCancel;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Edit booking'**
  String get bookingEdit;

  /// No description provided for @bookingGone.
  ///
  /// In en, this message translates to:
  /// **'This booking is no longer here.'**
  String get bookingGone;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'New booking'**
  String get bookingNew;

  /// A title, and the subject of a message. The number is such as "B-12AB34".
  ///
  /// In en, this message translates to:
  /// **'Booking {number}'**
  String bookingNumbered(String number);

  /// Beside a number, the head of a column, and in place of the name of the account.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get bookings;

  /// How many hires there are.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 booking} other{{count} bookings}}'**
  String bookingsCount(int count);

  /// A button: a new hire from the day that is shown.
  ///
  /// In en, this message translates to:
  /// **'Book this day'**
  String get bookThisDay;

  /// A title, a choice in a menu, and shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// The title of a calendar, and the label of a date: the things are back.
  ///
  /// In en, this message translates to:
  /// **'Came back on'**
  String get cameBackOn;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Security deposit given back'**
  String get cancelDepositBack;

  /// No description provided for @cancelFree.
  ///
  /// In en, this message translates to:
  /// **'Its dates are free again for other bookings.'**
  String get cancelFree;

  /// A choice: the customer gets back all that was paid.
  ///
  /// In en, this message translates to:
  /// **'Give it all back'**
  String get cancelGiveAll;

  /// A choice: nothing that was paid is given back.
  ///
  /// In en, this message translates to:
  /// **'Keep it all'**
  String get cancelKeepAll;

  /// No description provided for @cancelKeptHelp.
  ///
  /// In en, this message translates to:
  /// **'What is kept stays as income.'**
  String get cancelKeptHelp;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Kept as income'**
  String get cancelKeptIncome;

  /// Under an amount that is too large: what is kept of it.
  ///
  /// In en, this message translates to:
  /// **'At most {amount} was paid'**
  String cancelKeptOver(String amount);

  /// On the page that cancels a booking.
  ///
  /// In en, this message translates to:
  /// **'Nothing was paid on it.'**
  String get cancelNothingPaid;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Cancel the booking'**
  String get cancelTitle;

  /// A question above the choices.
  ///
  /// In en, this message translates to:
  /// **'{amount} was paid. How much is kept?'**
  String cancelWasPaid(String amount);

  /// A choice: the thing costs the same however long the hire is.
  ///
  /// In en, this message translates to:
  /// **'Per booking'**
  String get chargeByBooking;

  /// A choice: how the thing is charged.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get chargeByDay;

  /// A choice: how the thing is charged.
  ///
  /// In en, this message translates to:
  /// **'Per hour'**
  String get chargeByHour;

  /// A charge on a bill: a thing came back broken, or did not come back.
  ///
  /// In en, this message translates to:
  /// **'Damage or missing'**
  String get chargeDamage;

  /// A charge on a bill that has no name of its own.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get chargeExtra;

  /// A charge on a bill: the things came back late.
  ///
  /// In en, this message translates to:
  /// **'Late return'**
  String get chargeLate;

  /// A charge on a bill, and what was written about it, such as "3 chairs broken".
  ///
  /// In en, this message translates to:
  /// **'{kind, select, late{Late return: {what}} other{Damage or missing: {what}}}'**
  String chargeOf(String kind, String what);

  /// A heading, the head of a column, on a paper, and in place of a name that is not here.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// The title of a calendar, and the label of a date: the first day of a hire.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get dayFrom;

  /// The title of a calendar, and the label of a date: the last day of a hire.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get dayTo;

  /// The label of an amount, a heading, and on a paper: money that is given back when the things are back.
  ///
  /// In en, this message translates to:
  /// **'Security deposit'**
  String get deposit;

  /// A switch: the deposit taken is written in a cash book too.
  ///
  /// In en, this message translates to:
  /// **'Also record the deposit as Cash In'**
  String get depositAlsoIn;

  /// Under the switch that writes a deposit taken in a cash book.
  ///
  /// In en, this message translates to:
  /// **'One line in a cash book, though the deposit is not income. Taking it back here takes the line away too.'**
  String get depositAlsoInText;

  /// A switch: the deposit given back is written in a cash book too.
  ///
  /// In en, this message translates to:
  /// **'Also record the deposit as Cash Out'**
  String get depositAlsoOut;

  /// Under the switch that writes a deposit given back in a cash book.
  ///
  /// In en, this message translates to:
  /// **'One line in a cash book, of what is given back. A deposit that is kept writes no line.'**
  String get depositAlsoOutText;

  /// The label of an amount, on a paper, and in a list of payments.
  ///
  /// In en, this message translates to:
  /// **'Deposit given back'**
  String get depositBack;

  /// On a receipt: the deposit was also written in a cash book.
  ///
  /// In en, this message translates to:
  /// **'The deposit is a Cash In line in {account}.'**
  String depositLine(String account);

  /// On a receipt: the line of the deposit was deleted in the cash book.
  ///
  /// In en, this message translates to:
  /// **'The Cash In line of the deposit was deleted in {account}.'**
  String depositLineDeleted(String account);

  /// After the question whether to take back a payment: the line of its deposit is deleted with it.
  ///
  /// In en, this message translates to:
  /// **'The Cash In line of the deposit in {account} goes too.'**
  String depositLineTaken(String account);

  /// Beside an amount: security deposits that are not given back yet.
  ///
  /// In en, this message translates to:
  /// **'Deposits held'**
  String get depositsHeld;

  /// On a paper, beside an amount: it was asked for and not taken yet.
  ///
  /// In en, this message translates to:
  /// **'Security deposit to pay'**
  String get depositToPay;

  /// The label of an amount, and on a paper.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// A line of the page Today.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Due back tomorrow: {things} from {name}} other{Due back in {days} days: {things} from {name}}}'**
  String dueBackIn(int days, String things, String name);

  /// A line of the page Today. The first value is "Today", "Tomorrow" or "In 5 days".
  ///
  /// In en, this message translates to:
  /// **'{when}: {name}, {things}'**
  String dueStart(String when, String name, String things);

  /// A line of the page Today. The first value is "Today", "Tomorrow" or "In 5 days".
  ///
  /// In en, this message translates to:
  /// **'{when}: {name}, {things} at {place}'**
  String dueStartAt(String when, String name, String things, String place);

  /// A line of the page Today: the booking has started and was not marked as handed over.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Not handed over, 1 day late: {things} for {name}} other{Not handed over, {days} days late: {things} for {name}}}'**
  String dueStartLate(int days, String things, String name);

  /// Under a field: the end that was chosen is before the start.
  ///
  /// In en, this message translates to:
  /// **'The end comes after the start'**
  String get endBeforeStart;

  /// Under the days and times: the end that was chosen is before the start.
  ///
  /// In en, this message translates to:
  /// **'The end comes after the start.'**
  String get endBeforeStartText;

  /// A paper after the return, the button for it, and beside an amount: with late and damage charges.
  ///
  /// In en, this message translates to:
  /// **'Final bill'**
  String get finalBill;

  /// A button: saves the new hire.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get formBook;

  /// A button: takes as many as are free.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Book {count}}}'**
  String formBookFree(int count);

  /// A button: one more line on the bill.
  ///
  /// In en, this message translates to:
  /// **'Add a charge'**
  String get formChargeAdd;

  /// Under the days and times. The length is such as "2 days".
  ///
  /// In en, this message translates to:
  /// **'Charged for {length}.'**
  String formChargedFor(String length);

  /// Shown when the mouse rests on a cross.
  ///
  /// In en, this message translates to:
  /// **'Remove this charge'**
  String get formChargeRemove;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Extra charges'**
  String get formCharges;

  /// Beside an amount: all extra charges.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get formChargesSum;

  /// The label of a field: what an extra charge is for.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get formChargeWhat;

  /// An example, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Delivery or decoration'**
  String get formChargeWhatHint;

  /// Beside an amount: it is not part of the bill.
  ///
  /// In en, this message translates to:
  /// **'Security deposit, held apart'**
  String get formDepositApart;

  /// Shown when the mouse rests on a minus.
  ///
  /// In en, this message translates to:
  /// **'One fewer'**
  String get formFewer;

  /// Beside the rate of a thing: how many can be booked on these days, and how many there are.
  ///
  /// In en, this message translates to:
  /// **'{free} of {total} free'**
  String formFreeOf(int free, int total);

  /// Shown when the mouse rests on a plus.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get formMore;

  /// Under an empty field.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer\'s name'**
  String get formNameMissing;

  /// Under a thing that was chosen.
  ///
  /// In en, this message translates to:
  /// **'None free on those dates.'**
  String get formNoneFree;

  /// A heading above a field.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get formNote;

  /// Shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Anything to remember, or for the customer'**
  String get formNoteHint;

  /// Under a thing: more were chosen than are free.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Only {count} free on those dates.}}'**
  String formOnlyFree(int count);

  /// Under the things: the value is the name of one, such as "Chairs".
  ///
  /// In en, this message translates to:
  /// **'More {what} than are free on those dates'**
  String formOver(String what);

  /// The label of a field: where the things are wanted.
  ///
  /// In en, this message translates to:
  /// **'Place of the event (optional)'**
  String get formPlace;

  /// Under the things.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one thing'**
  String get formThingMissing;

  /// A button, when there is nothing to book yet.
  ///
  /// In en, this message translates to:
  /// **'Add the things you hire out first'**
  String get formThingsFirst;

  /// Beside an amount: what the things cost for the whole hire. The length is such as "2 days".
  ///
  /// In en, this message translates to:
  /// **'Things, {length}'**
  String formThingsFor(String length);

  /// A choice: the hire is by the day.
  ///
  /// In en, this message translates to:
  /// **'Whole days'**
  String get formWholeDays;

  /// A choice: the hire has a time it starts and a time it ends.
  ///
  /// In en, this message translates to:
  /// **'With times'**
  String get formWithTimes;

  /// Beside an amount, the head of a column, and in a list of payments: money that went back to the customer.
  ///
  /// In en, this message translates to:
  /// **'Given back'**
  String get givenBack;

  /// Above the ways to pay, such as Cash.
  ///
  /// In en, this message translates to:
  /// **'Given back by'**
  String get givenBackBy;

  /// No description provided for @guideAdd.
  ///
  /// In en, this message translates to:
  /// **'Press here to add the first thing you hire out, such as a hall, a car or chairs.'**
  String get guideAdd;

  /// No description provided for @guideBook.
  ///
  /// In en, this message translates to:
  /// **'When someone wants it, press here to book it for their dates.'**
  String get guideBook;

  /// No description provided for @guideCalendar.
  ///
  /// In en, this message translates to:
  /// **'The calendar shows what is booked on each day.'**
  String get guideCalendar;

  /// No description provided for @guideName.
  ///
  /// In en, this message translates to:
  /// **'Type what it is called.'**
  String get guideName;

  /// No description provided for @guideRate.
  ///
  /// In en, this message translates to:
  /// **'Choose how you charge for it, and type the rate.'**
  String get guideRate;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to add it.'**
  String get guideSave;

  /// Under a number: bookings whose things are due back today.
  ///
  /// In en, this message translates to:
  /// **'coming back'**
  String get homeBack;

  /// Under the number of bookings whose things are due back: how many of them are late.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{back, {count} late}}'**
  String homeBackLate(int count);

  /// Under a booking that is out.
  ///
  /// In en, this message translates to:
  /// **'Due back today'**
  String get homeBackToday;

  /// Under a booking that is out.
  ///
  /// In en, this message translates to:
  /// **'Due back today at {time}'**
  String homeBackTodayAt(String time);

  /// Under a booking that is late. The day is such as "5 Jan".
  ///
  /// In en, this message translates to:
  /// **'Was due back {day}'**
  String homeBackWas(String day);

  /// Shown when the mouse rests on the button "New booking". Ctrl+N are keys of the keyboard.
  ///
  /// In en, this message translates to:
  /// **'Book something out (Ctrl+N)'**
  String get homeBookHint;

  /// A notice: so many more of a thing are booked than there are. Then the customer and the days of the booking.
  ///
  /// In en, this message translates to:
  /// **'Overbooked by {count}: {what} for {name}, {when}.'**
  String homeClash(int count, String what, String name, String when);

  /// A heading above bookings whose things are due back today or late.
  ///
  /// In en, this message translates to:
  /// **'Coming back'**
  String get homeComingBack;

  /// A heading above bookings that start later.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get homeComingUp;

  /// No description provided for @homeDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing booked on this day.'**
  String get homeDayEmpty;

  /// A title: nothing is booked on the day.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get homeDayFree;

  /// Under the title "Free".
  ///
  /// In en, this message translates to:
  /// **'Nothing is booked on {day}.'**
  String homeDayFreeText(String day);

  /// Under a day, in place of how many bookings it has.
  ///
  /// In en, this message translates to:
  /// **'Nothing booked'**
  String get homeDayNone;

  /// Under the figures of today.
  ///
  /// In en, this message translates to:
  /// **'{amount} in deposits held, to give back on return.'**
  String homeDepositsHeld(String amount);

  /// Under a booking that is out.
  ///
  /// In en, this message translates to:
  /// **'Due back {day}'**
  String homeDueBack(String day);

  /// Under a booking that is out.
  ///
  /// In en, this message translates to:
  /// **'Due back {day} {time}'**
  String homeDueBackAt(String day, String time);

  /// The title of a new account.
  ///
  /// In en, this message translates to:
  /// **'Hire out by date'**
  String get homeEmpty;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add what you hire out'**
  String get homeEmptyAdd;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add what you hire out, a hall, chairs, tents or a car, with its rate by the day, the hour or the booking. Then book it, take an advance and a deposit, and see what is out and what is owed.'**
  String get homeEmptyText;

  /// Under a number: bookings that start today.
  ///
  /// In en, this message translates to:
  /// **'going out'**
  String get homeGoes;

  /// Under a booking that starts today.
  ///
  /// In en, this message translates to:
  /// **'Goes out today'**
  String get homeGoesToday;

  /// Under a booking that starts today.
  ///
  /// In en, this message translates to:
  /// **'Goes out today at {time}'**
  String homeGoesTodayAt(String time);

  /// Under a booking that has started, and its things were not handed over. The day is such as "5 Jan".
  ///
  /// In en, this message translates to:
  /// **'Was to go out {day}'**
  String homeGoesWas(String day);

  /// A heading above bookings that start today.
  ///
  /// In en, this message translates to:
  /// **'Going out'**
  String get homeGoingOut;

  /// No description provided for @homeNothingAhead.
  ///
  /// In en, this message translates to:
  /// **'Nothing booked ahead.'**
  String get homeNothingAhead;

  /// A heading above bookings whose things the customer has.
  ///
  /// In en, this message translates to:
  /// **'Out now'**
  String get homeOutNow;

  /// Shown when the mouse rests on the button "Receive payment". Ctrl+I are keys of the keyboard.
  ///
  /// In en, this message translates to:
  /// **'Record money received (Ctrl+I)'**
  String get homeReceiveHint;

  /// A heading above the figures of today.
  ///
  /// In en, this message translates to:
  /// **'Today, {day}'**
  String homeToday(String day);

  /// The label of an amount, and the head of a column: money that is not given back to the customer.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get kept;

  /// Beside an amount: the part of the security deposit that pays the bill.
  ///
  /// In en, this message translates to:
  /// **'Kept towards the bill'**
  String get keptTowardsBill;

  /// How long a hire is.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String lengthDays(int days);

  /// How long a hire is, when it is not in whole days: the days that are charged, and the hours.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{{days} days ({hours} hours)}}'**
  String lengthDaysHours(int days, int hours);

  /// How long a hire is.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour} other{{hours} hours}}'**
  String lengthHours(int hours);

  /// How a line of a bill is worked out: how many things, and what one costs for the whole hire.
  ///
  /// In en, this message translates to:
  /// **'{quantity} x {rate} a booking'**
  String lineBooking(int quantity, String rate);

  /// How a line of a bill is worked out: how many things, what one costs a day, and for how long.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{{quantity} x {rate} a day x 1 day} other{{quantity} x {rate} a day x {days} days}}'**
  String lineDays(int days, int quantity, String rate);

  /// How a line of a bill is worked out: how many things, what one costs an hour, and for how long.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{{quantity} x {rate} an hour x 1 hour} other{{quantity} x {rate} an hour x {hours} hours}}'**
  String lineHours(int hours, int quantity, String rate);

  /// Shown when the mouse rests on an arrow.
  ///
  /// In en, this message translates to:
  /// **'Month after'**
  String get monthAfter;

  /// Shown when the mouse rests on an arrow.
  ///
  /// In en, this message translates to:
  /// **'Month before'**
  String get monthBefore;

  /// The note of a line in a cash book: money that went back to the customer.
  ///
  /// In en, this message translates to:
  /// **'Booking {number} cancelled: given back'**
  String noteCancelled(String number);

  /// The note of a line in a cash book: a deposit was taken.
  ///
  /// In en, this message translates to:
  /// **'Booking {number}: deposit from {name}'**
  String noteDeposit(String number, String name);

  /// The note of a line in a cash book: a deposit went back to the customer.
  ///
  /// In en, this message translates to:
  /// **'Booking {number}: deposit given back to {name}'**
  String noteDepositBack(String number, String name);

  /// The note of a line in a cash book: the number of the booking, and who paid.
  ///
  /// In en, this message translates to:
  /// **'Booking {number}: {name}'**
  String notePaid(String number, String name);

  /// The note of a line in a cash book: the number of the booking, who paid, and what was written.
  ///
  /// In en, this message translates to:
  /// **'Booking {number}: {name}, {note}'**
  String notePaidWith(String number, String name, String note);

  /// A title: the booking was removed meanwhile.
  ///
  /// In en, this message translates to:
  /// **'Not here'**
  String get notHere;

  /// No description provided for @nothingToCollect.
  ///
  /// In en, this message translates to:
  /// **'No booking has money to collect.'**
  String get nothingToCollect;

  /// Beside an amount, and the head of a column: what customers still have to pay.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get owed;

  /// Beside an amount, and on a paper: what was paid so far.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// Under or beside an amount: nothing is owed on the booking.
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get paidInFull;

  /// Beside an amount: the security deposit that was asked for.
  ///
  /// In en, this message translates to:
  /// **'Asked for'**
  String get paneAskedFor;

  /// About a booking.
  ///
  /// In en, this message translates to:
  /// **'Cancelled {day}'**
  String paneCancelled(String day);

  /// About a booking: the customer has the things since then.
  ///
  /// In en, this message translates to:
  /// **'Handed over {day}'**
  String paneHandedOver(String day);

  /// A button: the customer takes the things.
  ///
  /// In en, this message translates to:
  /// **'Hand over'**
  String get paneHandOver;

  /// Under the question "Hand it over?". The things are such as "100 Chairs, Hall", and the count is how many they are.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{things} goes out to {name} now, due back on {day}.} other{{things} go out to {name} now, due back on {day}.}}'**
  String paneHandOverText(int count, String things, String name, String day);

  /// Under the question "Hand it over?". The things are such as "100 Chairs, Hall", and the count is how many they are.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{things} goes out to {name} now, due back {day} at {time}.} other{{things} go out to {name} now, due back {day} at {time}.}}'**
  String paneHandOverTextAt(int count, String things, String name, String day, String time);

  /// A question: the customer takes the things now.
  ///
  /// In en, this message translates to:
  /// **'Hand it over?'**
  String get paneHandOverTitle;

  /// Beside an amount, and a heading: security deposits that are not given back yet.
  ///
  /// In en, this message translates to:
  /// **'Held now'**
  String get paneHeldNow;

  /// Under what a cancelled booking brought in: the whole price.
  ///
  /// In en, this message translates to:
  /// **'kept of {amount}'**
  String paneKeptOf(String amount);

  /// A notice on a booking that is late.
  ///
  /// In en, this message translates to:
  /// **'Due back {day}. Coming back now adds {amount} at the booking\'s rates.'**
  String paneLate(String day, String amount);

  /// A notice on a booking that is late.
  ///
  /// In en, this message translates to:
  /// **'Due back {day} at {time}. Coming back now adds {amount} at the booking\'s rates.'**
  String paneLateAt(String day, String time, String amount);

  /// A heading above the payments of a booking.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get paneMoney;

  /// A notice on a booking. What is the name of a thing, such as "Chairs".
  ///
  /// In en, this message translates to:
  /// **'Overbooked by {count}: more {what} are booked on these dates than you have. Two bookings were probably made at once on different devices. Change or cancel one of them.'**
  String paneOverbooked(int count, String what);

  /// A notice on a booking.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} more than the total. It was probably changed after a payment; check it, or take a payment back.'**
  String paneOverpaid(String amount);

  /// A button: the things are back.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get paneReturned;

  /// About a booking: the things are back since then.
  ///
  /// In en, this message translates to:
  /// **'Returned {day}'**
  String paneReturnedOn(String day);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Send the final bill'**
  String get paneSendBill;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Send the booking slip'**
  String get paneSendSlip;

  /// A button: the paper of a booking.
  ///
  /// In en, this message translates to:
  /// **'Slip'**
  String get paneSlip;

  /// Beside an amount: the security deposit that was asked for and did not come yet.
  ///
  /// In en, this message translates to:
  /// **'Still to take'**
  String get paneStillToTake;

  /// Beside an amount, and the head of a column: the security deposit that was paid.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get paneTaken;

  /// Under the price of a booking.
  ///
  /// In en, this message translates to:
  /// **'{amount} to collect'**
  String paneToCollect(String amount);

  /// In a list of facts about a payment: part of it is the security deposit.
  ///
  /// In en, this message translates to:
  /// **'with {amount} deposit'**
  String paneWithDeposit(String amount);

  /// On a paper.
  ///
  /// In en, this message translates to:
  /// **'Date {date}'**
  String paperDate(String date);

  /// On a paper, beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Security deposit held'**
  String get paperDepositHeld;

  /// On a paper, beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Deposit kept towards the bill'**
  String get paperDepositKept;

  /// At the end of a booking slip.
  ///
  /// In en, this message translates to:
  /// **'The security deposit is not part of the bill: it is given back on return, less any charge for damage or missing things.'**
  String get paperDepositNote;

  /// On a paper, before the name of the customer.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get paperFor;

  /// On a paper, the head of a column: how the amount is worked out.
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get paperHow;

  /// On a paper.
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String paperNumber(String number);

  /// At the bottom of a paper.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String paperPage(int page, int pages);

  /// On a paper, beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid so far'**
  String get paperPaidSoFar;

  /// On a paper: where the things are wanted.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get paperPlace;

  /// The title of a paper: what was booked, for when and for how much.
  ///
  /// In en, this message translates to:
  /// **'Booking slip'**
  String get paperSlip;

  /// At the end of a final bill.
  ///
  /// In en, this message translates to:
  /// **'Thank you.'**
  String get paperThanks;

  /// On a paper, the head of a column: the things.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get paperWhat;

  /// On a paper: the days of the hire, and how long it is, such as "2 days".
  ///
  /// In en, this message translates to:
  /// **'{when} ({length})'**
  String paperWhen(String when, String length);

  /// In a list of payments, and on a receipt: money towards the booking, not the deposit.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// What one thing costs. The last one is for the whole hire.
  ///
  /// In en, this message translates to:
  /// **'{by, select, day{{amount} a day} hour{{amount} an hour} other{{amount} a booking}}'**
  String rate(String by, String amount);

  /// The label of an amount: what one thing costs. The last one is for the whole hire.
  ///
  /// In en, this message translates to:
  /// **'{by, select, day{Rate a day} hour{Rate an hour} other{Rate a booking}}'**
  String rateLabel(String by);

  /// On a receipt: what the money is for. The last value is the days of the hire.
  ///
  /// In en, this message translates to:
  /// **'Booking {number}, {when}'**
  String receiptAbout(String number, String when);

  /// On a receipt, beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Security deposit, given back on return'**
  String get receiptDeposit;

  /// A title in place of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Payment taken back'**
  String get receiptGone;

  /// No description provided for @receiptGoneText.
  ///
  /// In en, this message translates to:
  /// **'This payment no longer counts.'**
  String get receiptGoneText;

  /// Under a receipt: the cash book that the payment was written in.
  ///
  /// In en, this message translates to:
  /// **'Also a Cash In line in {account}.'**
  String receiptLine(String account);

  /// Under a receipt: the cash book that the payment was written in.
  ///
  /// In en, this message translates to:
  /// **'Its Cash In line was deleted in {account}.'**
  String receiptLineDeleted(String account);

  /// On a receipt, after the amount that is still to be paid: "Rs 500 for this booking".
  ///
  /// In en, this message translates to:
  /// **'this booking'**
  String get receiptOutstanding;

  /// Above a new receipt.
  ///
  /// In en, this message translates to:
  /// **'Received: {amount}'**
  String receiptReceived(String amount);

  /// A button: it was a mistake.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment'**
  String get receiptTakeBack;

  /// A button under the question "Take back this payment?".
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get receiptTakeBackButton;

  /// Under the question "Take back this payment?".
  ///
  /// In en, this message translates to:
  /// **'{amount} on {day} no longer counts.'**
  String receiptTakeBackText(String amount, String day);

  /// Under the question "Take back this payment?". The account is the cash book that the payment was written in.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {day} no longer counts. Its Cash In line in {account} goes too.'**
  String receiptTakeBackTextLine(String amount, String day, String account);

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment?'**
  String get receiptTakeBackTitle;

  /// The title of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get receiptTitle;

  /// A title and a button: money from a customer.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get receive;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Towards the booking'**
  String get receiveAmount;

  /// Under the amount: what the booking comes to.
  ///
  /// In en, this message translates to:
  /// **'Total {total}, paid {paid}, still to pay {left}'**
  String receiveAmountHelp(String total, String paid, String left);

  /// Under an empty amount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount received'**
  String get receiveAmountMissing;

  /// Beside an amount, and the head of a column: the money that came in.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// Under the amount of the security deposit.
  ///
  /// In en, this message translates to:
  /// **'{amount} held already. Kept apart from income and given back on return.'**
  String receiveDepositHeld(String amount);

  /// Under the amount of the security deposit.
  ///
  /// In en, this message translates to:
  /// **'Kept apart from income and given back on return, less any damage.'**
  String get receiveDepositHelp;

  /// Under the cash book that the payment is written in.
  ///
  /// In en, this message translates to:
  /// **'Only the payment is written there: the deposit is not income.'**
  String get receiveDepositNotIncome;

  /// A heading above bookings to choose from: which one is paid.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get receiveFor;

  /// No description provided for @receiveNoCashBook.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get receiveNoCashBook;

  /// Shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'A cheque number or a reference'**
  String get receiveNoteHint;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get receiveOn;

  /// Under an amount that is too large.
  ///
  /// In en, this message translates to:
  /// **'More than the booking owes: at most {amount}'**
  String receiveOver(String amount);

  /// Above the ways to pay, such as Cash.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get receivePaidBy;

  /// No description provided for @refuseBack.
  ///
  /// In en, this message translates to:
  /// **'This booking is back, so it can no longer be changed.'**
  String get refuseBack;

  /// No description provided for @refuseCancelled.
  ///
  /// In en, this message translates to:
  /// **'A cancelled booking cannot be changed.'**
  String get refuseCancelled;

  /// No description provided for @refuseCustomer.
  ///
  /// In en, this message translates to:
  /// **'A booking needs a customer.'**
  String get refuseCustomer;

  /// Shown when more is given back than there is.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} of the deposit is held, so no more can be given back.'**
  String refuseDepositBack(String amount);

  /// No description provided for @refuseDepositLate.
  ///
  /// In en, this message translates to:
  /// **'This booking is back: a deposit is no longer taken.'**
  String get refuseDepositLate;

  /// No description provided for @refuseDepositSettled.
  ///
  /// In en, this message translates to:
  /// **'The deposit on this receipt was settled when the booking closed, so it stays.'**
  String get refuseDepositSettled;

  /// No description provided for @refuseEnd.
  ///
  /// In en, this message translates to:
  /// **'A booking ends after it starts.'**
  String get refuseEnd;

  /// Shown when more of a thing is booked than is free. What is its name, such as "Chairs".
  ///
  /// In en, this message translates to:
  /// **'{free, plural, =1{Only {free} of {what} is free on those dates, not {asked}.} other{Only {free} of {what} are free on those dates, not {asked}.}}'**
  String refuseFull(int free, String what, int asked);

  /// Shown when none of a thing is free. What is its name, such as "Chairs". English only: many is "yes" when the name ends in s. Another language needs one sentence.
  ///
  /// In en, this message translates to:
  /// **'{many, select, yes{No {what} are free on those dates.} other{No {what} is free on those dates.}}'**
  String refuseFullAll(String many, String what);

  /// No description provided for @refuseHandedOver.
  ///
  /// In en, this message translates to:
  /// **'This booking has been handed over: take it back instead.'**
  String get refuseHandedOver;

  /// No description provided for @refuseHandOver.
  ///
  /// In en, this message translates to:
  /// **'This booking can no longer be handed over.'**
  String get refuseHandOver;

  /// Shown when more is kept than was paid.
  ///
  /// In en, this message translates to:
  /// **'{amount} was paid, so no more can be kept.'**
  String refuseKept(String amount);

  /// Shown when a thing gets a smaller number than is booked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} of these are booked at one time, so you need at least {count}. Change or cancel a booking first.}}'**
  String refuseMost(int count);

  /// No description provided for @refuseNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to receive. Check the amount and try again.'**
  String get refuseNothing;

  /// No description provided for @refuseNoThing.
  ///
  /// In en, this message translates to:
  /// **'A booking needs at least one thing.'**
  String get refuseNoThing;

  /// No description provided for @refuseOver.
  ///
  /// In en, this message translates to:
  /// **'More than the booking still owes. Check the amount and try again.'**
  String get refuseOver;

  /// No description provided for @refusePayment.
  ///
  /// In en, this message translates to:
  /// **'This booking can no longer take a payment.'**
  String get refusePayment;

  /// No description provided for @refuseReturn.
  ///
  /// In en, this message translates to:
  /// **'This booking can no longer be returned.'**
  String get refuseReturn;

  /// No description provided for @refuseSettled.
  ///
  /// In en, this message translates to:
  /// **'This booking was cancelled and its money settled, so its payments stay.'**
  String get refuseSettled;

  /// No description provided for @refuseThingGone.
  ///
  /// In en, this message translates to:
  /// **'A thing in this booking is no longer here.'**
  String get refuseThingGone;

  /// No description provided for @refuseThingName.
  ///
  /// In en, this message translates to:
  /// **'A thing needs a name.'**
  String get refuseThingName;

  /// No description provided for @refuseThingUsed.
  ///
  /// In en, this message translates to:
  /// **'A booking that is not back yet has this. Change or cancel it first.'**
  String get refuseThingUsed;

  /// A reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Due back today: {things} from {name}'**
  String remindBack(String things, String name);

  /// A reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Not back, 1 day late: {things} from {name}} other{Not back, {days} days late: {things} from {name}}}'**
  String remindBackLate(int days, String things, String name);

  /// A reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Unpaid: {name} owes {amount} for the booking of {day}'**
  String remindOwed(String name, String amount, String day);

  /// A reminder on the phone, the day before a booking.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {name}, {things}'**
  String remindStart(String name, String things);

  /// A reminder on the phone, the day before a booking.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {name}, {things} at {place}'**
  String remindStartAt(String name, String things, String place);

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Days booked'**
  String get reportDaysBooked;

  /// In the column "Days booked": how many days of the month or year a thing was booked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} of {days}}}'**
  String reportDaysOf(int count, int days);

  /// In place of a table.
  ///
  /// In en, this message translates to:
  /// **'No deposit held.'**
  String get reportDepositsNone;

  /// A heading above a table.
  ///
  /// In en, this message translates to:
  /// **'Each booking'**
  String get reportEachBooking;

  /// Beside an amount, and the head of a column: what a thing brought in.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get reportEarned;

  /// The head of a column: how many of a thing there are.
  ///
  /// In en, this message translates to:
  /// **'Have'**
  String get reportHave;

  /// The head of a column: the security deposit that is not given back yet.
  ///
  /// In en, this message translates to:
  /// **'Held'**
  String get reportHeld;

  /// Beside how many bookings there are with a security deposit.
  ///
  /// In en, this message translates to:
  /// **'Held for'**
  String get reportHeldFor;

  /// Beside the name of the thing that was booked on the most days.
  ///
  /// In en, this message translates to:
  /// **'Most booked'**
  String get reportMostBooked;

  /// Beside "Most booked": nothing was booked.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get reportMostBookedNone;

  /// In place of a table. The period is such as "2026".
  ///
  /// In en, this message translates to:
  /// **'No bookings in {period}.'**
  String reportNone(String period);

  /// In place of a table.
  ///
  /// In en, this message translates to:
  /// **'Nothing to hire out yet.'**
  String get reportNoThings;

  /// Beside an amount: what is owed for hires to come.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get reportNotStarted;

  /// In place of a table.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes anything.'**
  String get reportOwedNobody;

  /// In place of a table of bookings that are owed.
  ///
  /// In en, this message translates to:
  /// **'None.'**
  String get reportOwedNone;

  /// Beside a number.
  ///
  /// In en, this message translates to:
  /// **'Customers owing'**
  String get reportOwing;

  /// A heading above a table of security deposits that were given back or kept. The period is such as "January 2027".
  ///
  /// In en, this message translates to:
  /// **'Settled in {period}'**
  String reportSettledIn(String period);

  /// In place of a table. The period is such as "January 2027".
  ///
  /// In en, this message translates to:
  /// **'No deposit given back or kept in {period}.'**
  String reportSettledNone(String period);

  /// The head of a column: the first day of the oldest booking that is owed.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get reportSince;

  /// Beside an amount: what is owed for hires that have begun.
  ///
  /// In en, this message translates to:
  /// **'Already started'**
  String get reportStarted;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Still to collect'**
  String get reportStillToCollect;

  /// The head of a column: what is hired out, such as chairs.
  ///
  /// In en, this message translates to:
  /// **'Thing'**
  String get reportThing;

  /// Beside an amount, and the head of a column: what the bookings come to.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get reportValue;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Damage or missing things'**
  String get returnDamage;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'What was damaged or missing'**
  String get returnDamageNote;

  /// An example, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'3 chairs broken'**
  String get returnDamageNoteHint;

  /// Under the amount of the security deposit that is given back.
  ///
  /// In en, this message translates to:
  /// **'{amount} held. What is not given back is kept towards the bill.'**
  String returnDepositHelp(String amount);

  /// Beside an amount: it pays a part of the bill.
  ///
  /// In en, this message translates to:
  /// **'Deposit kept'**
  String get returnDepositKept;

  /// Under an amount that is too large: the security deposit that is given back.
  ///
  /// In en, this message translates to:
  /// **'At most {amount} is held'**
  String returnDepositOver(String amount);

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Late charge'**
  String get returnLateCharge;

  /// Beside an amount: both charges together.
  ///
  /// In en, this message translates to:
  /// **'Late and damage'**
  String get returnLateDamage;

  /// Under the day the things came back.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Late by 1 day, charged at the booking\'s rates.} other{Late by {days} days, charged at the booking\'s rates.}}'**
  String returnLateDays(int days);

  /// Under the day the things came back.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{Late by 1 hour, charged at the booking\'s rates.} other{Late by {hours} hours, charged at the booking\'s rates.}}'**
  String returnLateHours(int hours);

  /// Under the day the things came back.
  ///
  /// In en, this message translates to:
  /// **'On time: due back {day}.'**
  String returnOnTime(String day);

  /// Under the day the things came back.
  ///
  /// In en, this message translates to:
  /// **'On time: due back {day} {time}.'**
  String returnOnTimeAt(String day, String time);

  /// A button: the things are back.
  ///
  /// In en, this message translates to:
  /// **'Mark as returned'**
  String get returnSave;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get returnStillToPay;

  /// A title: the things are back.
  ///
  /// In en, this message translates to:
  /// **'Back from the hire'**
  String get returnTitle;

  /// A mark on a booking, and on a paper: it is to come, the customer has the things, they are back, or it does not happen.
  ///
  /// In en, this message translates to:
  /// **'{status, select, booked{Booked} out{Out} returned{Returned} other{Cancelled}}'**
  String status(String status);

  /// The head of a column: whether a booking is out, late or back.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusColumn;

  /// A mark on a booking, and on a paper: the things are not back yet.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Late by 1 day} other{Late by {days} days}}'**
  String statusLate(int days);

  /// A mark on a booking: so many more are booked than there are.
  ///
  /// In en, this message translates to:
  /// **'Overbooked by {count}'**
  String statusOver(int count);

  /// A title and a button: a new thing to hire out.
  ///
  /// In en, this message translates to:
  /// **'Add a thing'**
  String get thingAdd;

  /// A heading above the ways to charge: per day, per hour, per booking.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get thingCharged;

  /// In a list of facts about a thing: how many there are.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{one} other{{count} of them}}'**
  String thingCount(int count);

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Security deposit (optional)'**
  String get thingDeposit;

  /// Under the amount of the security deposit.
  ///
  /// In en, this message translates to:
  /// **'Asked for once per booking, given back on return'**
  String get thingDepositHelp;

  /// In a list of facts about a thing.
  ///
  /// In en, this message translates to:
  /// **'deposit {amount}'**
  String thingDepositIs(String amount);

  /// A title: the name of a thing, such as "Chairs".
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String thingEdit(String name);

  /// Above the word "today": how many of a thing can be booked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} free}}'**
  String thingFree(int count);

  /// Under the number of things.
  ///
  /// In en, this message translates to:
  /// **'You have'**
  String get thingHave;

  /// No description provided for @thingLimit.
  ///
  /// In en, this message translates to:
  /// **'A booking can never take more than you have on the same dates.'**
  String get thingLimit;

  /// The label of a number: how many of a thing there are.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get thingMany;

  /// Examples, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Hall, chairs, tent, generator or car'**
  String get thingNameHint;

  /// Under an empty field: the name of a thing.
  ///
  /// In en, this message translates to:
  /// **'Enter its name'**
  String get thingNameMissing;

  /// Under an empty amount: what a thing costs.
  ///
  /// In en, this message translates to:
  /// **'Enter its rate'**
  String get thingRateMissing;

  /// No description provided for @thingRemoveText.
  ///
  /// In en, this message translates to:
  /// **'It can no longer be booked. Past bookings keep it with their lines.'**
  String get thingRemoveText;

  /// A question: the name of a thing, such as "Chairs".
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String thingRemoveTitle(String name);

  /// A heading, and beside a number: what is hired out, such as chairs.
  ///
  /// In en, this message translates to:
  /// **'Things'**
  String get things;

  /// A title: nothing to hire out was added.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get thingsNone;

  /// No description provided for @thingsNoneText.
  ///
  /// In en, this message translates to:
  /// **'Add each thing you hire out: a hall, chairs, tents, a generator or a car, with its rate.'**
  String get thingsNoneText;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Things you hire out'**
  String get thingsYouHire;

  /// Under an amount: the booking does not happen.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get tileCancelled;

  /// Under an amount: the booking was cancelled, and this much was not given back.
  ///
  /// In en, this message translates to:
  /// **'kept'**
  String get tileKept;

  /// Under an amount: nothing is owed on the booking.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get tilePaid;

  /// A heading, beside an amount, and the head of a column: money that customers still have to pay.
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get toCollect;

  /// Under an amount: the customer still has to pay it.
  ///
  /// In en, this message translates to:
  /// **'to collect'**
  String get toCollectInside;

  /// A heading, the head of a column, and on a paper: the days of a hire.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get when;

  /// The first and the last day of a hire, such as "5 Jan 2027 to 6 Jan 2027".
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String whenDays(String from, String to);

  /// A hire on one day: the day, and the times it starts and ends.
  ///
  /// In en, this message translates to:
  /// **'{day}, {from} to {to}'**
  String whenHours(String day, String from, String to);

  /// A hire over some days: the day and time it starts, and the day and time it ends.
  ///
  /// In en, this message translates to:
  /// **'{fromDay} {fromTime} to {toDay} {toTime}'**
  String whenTimes(String fromDay, String fromTime, String toDay, String toTime);
}

class _BookingsTextsDelegate extends LocalizationsDelegate<BookingsTexts> {
  const _BookingsTextsDelegate();

  @override
  Future<BookingsTexts> load(Locale locale) {
    return SynchronousFuture<BookingsTexts>(lookupBookingsTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_BookingsTextsDelegate old) => false;
}

BookingsTexts lookupBookingsTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return BookingsTextsEn();
  }

  throw FlutterError(
    'BookingsTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
