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

  /// A message to a customer. When is such as "5 Dec 2026 to 7 Dec 2026".
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder about your booking for {when}: {amount} is still to pay before or on the day. Thank you.'**
  String ask(String name, String when, String amount);

  /// A message to a customer whose booking is over. When is such as "5 Dec 2026 to 7 Dec 2026".
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder about your booking for {when}: {amount} is still to pay. Thank you.'**
  String askAfter(String name, String when, String amount);

  /// A message to a customer whose booking is over. When is such as "5 Dec 2026 to 7 Dec 2026".
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder about your booking with {business} for {when}: {amount} is still to pay. Thank you.'**
  String askAfterFrom(String name, String business, String when, String amount);

  /// A message to a customer. When is such as "5 Dec 2026 to 7 Dec 2026".
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder about your booking with {business} for {when}: {amount} is still to pay before or on the day. Thank you.'**
  String askFrom(String name, String business, String when, String amount);

  /// No description provided for @booking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get booking;

  /// The number is a code, such as B-12AB34.
  ///
  /// In en, this message translates to:
  /// **'Booking {number}'**
  String bookingNumber(String number);

  /// No description provided for @bookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get bookings;

  /// How many bookings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 booking} other{{count} bookings}}'**
  String bookingsCount(int count);

  /// A button: a new booking on the day that is chosen in the calendar.
  ///
  /// In en, this message translates to:
  /// **'Book this day'**
  String get bookThisDay;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// A button: the booking is called off.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @cancelFree.
  ///
  /// In en, this message translates to:
  /// **'Its dates are free again for other bookings.'**
  String get cancelFree;

  /// A choice: all that was paid on a cancelled booking goes back.
  ///
  /// In en, this message translates to:
  /// **'Give it all back'**
  String get cancelGiveBack;

  /// A choice: all that was paid on a cancelled booking is kept.
  ///
  /// In en, this message translates to:
  /// **'Keep it all'**
  String get cancelKeep;

  /// The label of a field: how much of what was paid is not given back.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get cancelKept;

  /// No description provided for @cancelKeptHelp.
  ///
  /// In en, this message translates to:
  /// **'What is kept stays as income.'**
  String get cancelKeptHelp;

  /// No description provided for @cancelKeptIncome.
  ///
  /// In en, this message translates to:
  /// **'Kept as income'**
  String get cancelKeptIncome;

  /// On a booking that is being cancelled.
  ///
  /// In en, this message translates to:
  /// **'Nothing was paid on it.'**
  String get cancelNothingPaid;

  /// No description provided for @cancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel the booking'**
  String get cancelTitle;

  /// Under a field: more was to be kept than that.
  ///
  /// In en, this message translates to:
  /// **'At most {amount} was paid'**
  String cancelTooMuch(String amount);

  /// On a booking that is being cancelled.
  ///
  /// In en, this message translates to:
  /// **'{amount} was paid. How much is kept?'**
  String cancelWasPaid(String amount);

  /// No description provided for @chargeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a charge'**
  String get chargeAdd;

  /// A choice: a thing costs the same however long it is hired.
  ///
  /// In en, this message translates to:
  /// **'Per booking'**
  String get chargeBooking;

  /// A charge after the return. What was damaged can follow it, after a colon.
  ///
  /// In en, this message translates to:
  /// **'Damage or missing'**
  String get chargeDamage;

  /// A choice: how a thing is charged for.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get chargeDay;

  /// A charge on a booking that was given no name.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get chargeExtra;

  /// A choice: how a thing is charged for.
  ///
  /// In en, this message translates to:
  /// **'Per hour'**
  String get chargeHour;

  /// A charge after the return.
  ///
  /// In en, this message translates to:
  /// **'Late return'**
  String get chargeLate;

  /// A charge after the return, such as "Damage or missing: 3 chairs broken".
  ///
  /// In en, this message translates to:
  /// **'{kind}: {what}'**
  String chargeNamed(String kind, String what);

  /// No description provided for @chargeRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this charge'**
  String get chargeRemove;

  /// No description provided for @charges.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get charges;

  /// The label of a field: what an extra charge is for.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get chargeWhat;

  /// No description provided for @chargeWhatHint.
  ///
  /// In en, this message translates to:
  /// **'Delivery or decoration'**
  String get chargeWhatHint;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @customerMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer\'s name'**
  String get customerMissing;

  /// No description provided for @damage.
  ///
  /// In en, this message translates to:
  /// **'Damage or missing things'**
  String get damage;

  /// No description provided for @damageWhat.
  ///
  /// In en, this message translates to:
  /// **'What was damaged or missing'**
  String get damageWhat;

  /// No description provided for @damageWhatHint.
  ///
  /// In en, this message translates to:
  /// **'3 chairs broken'**
  String get damageWhatHint;

  /// The title of a day with no booking.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get dayFree;

  /// A day with no booking.
  ///
  /// In en, this message translates to:
  /// **'Nothing is booked on {day}.'**
  String dayFreeText(String day);

  /// Under the name of a day, in place of how many bookings it has.
  ///
  /// In en, this message translates to:
  /// **'Nothing booked'**
  String get dayNothing;

  /// No description provided for @dayNothingLong.
  ///
  /// In en, this message translates to:
  /// **'Nothing booked on this day.'**
  String get dayNothingLong;

  /// Money held until what was hired comes back.
  ///
  /// In en, this message translates to:
  /// **'Security deposit'**
  String get deposit;

  /// The security deposit of a booking, and its amount.
  ///
  /// In en, this message translates to:
  /// **'Asked for'**
  String get depositAskedFor;

  /// No description provided for @depositBack.
  ///
  /// In en, this message translates to:
  /// **'Deposit given back'**
  String get depositBack;

  /// Money: the security deposit, or what was paid on a cancelled booking.
  ///
  /// In en, this message translates to:
  /// **'Given back'**
  String get depositGivenBack;

  /// Under the sum of a booking: it is not part of the total.
  ///
  /// In en, this message translates to:
  /// **'Security deposit, held apart'**
  String get depositHeldApart;

  /// The security deposit, and its amount.
  ///
  /// In en, this message translates to:
  /// **'Held now'**
  String get depositHeldNow;

  /// No description provided for @depositKept.
  ///
  /// In en, this message translates to:
  /// **'Deposit kept'**
  String get depositKept;

  /// The part of the security deposit that was not given back.
  ///
  /// In en, this message translates to:
  /// **'Kept towards the bill'**
  String get depositKeptForBill;

  /// No description provided for @depositReturned.
  ///
  /// In en, this message translates to:
  /// **'Security deposit given back'**
  String get depositReturned;

  /// The part of the security deposit that the customer has not given yet.
  ///
  /// In en, this message translates to:
  /// **'Still to take'**
  String get depositStillToTake;

  /// The security deposit, and its amount.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get depositTaken;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// Under a booking that is out. The day is such as "5 Dec".
  ///
  /// In en, this message translates to:
  /// **'Due back {day}'**
  String dueBack(String day);

  /// Under a booking that is out. The day is such as "5 Dec".
  ///
  /// In en, this message translates to:
  /// **'Due back {day} {time}'**
  String dueBackTime(String day, String time);

  /// No description provided for @dueBackToday.
  ///
  /// In en, this message translates to:
  /// **'Due back today'**
  String get dueBackToday;

  /// Under a booking that is out.
  ///
  /// In en, this message translates to:
  /// **'Due back today at {time}'**
  String dueBackTodayTime(String time);

  /// Under a booking that is late. The day is such as "5 Dec".
  ///
  /// In en, this message translates to:
  /// **'Was due back {day}'**
  String dueBackWas(String day);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add what you hire out'**
  String get emptyAdd;

  /// No description provided for @emptyText.
  ///
  /// In en, this message translates to:
  /// **'Add what you hire out, a hall, chairs, tents or a car, with its rate by the day, the hour or the booking. Then book it, take an advance and a deposit, and see what is out and what is owed.'**
  String get emptyText;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Hire out by date'**
  String get emptyTitle;

  /// The label of a field: a time.
  ///
  /// In en, this message translates to:
  /// **'At'**
  String get fieldAt;

  /// The label of the first day of a booking.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fieldFrom;

  /// The label of the last day of a booking.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get fieldTo;

  /// The paper, and the sum, of a booking that is over.
  ///
  /// In en, this message translates to:
  /// **'Final bill'**
  String get finalBill;

  /// The paper of a booking that is over. The number is a code, such as B-12AB34.
  ///
  /// In en, this message translates to:
  /// **'Final bill {number}'**
  String finalBillNumber(String number);

  /// No description provided for @formAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add the things you hire out first'**
  String get formAddFirst;

  /// A button: saves a new booking.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get formBook;

  /// A button: books as many as are free.
  ///
  /// In en, this message translates to:
  /// **'Book {count}'**
  String formBookFree(int count);

  /// Under the dates of a booking. The length is such as "3 days".
  ///
  /// In en, this message translates to:
  /// **'Charged for {length}.'**
  String formChargedFor(String length);

  /// No description provided for @formCharges.
  ///
  /// In en, this message translates to:
  /// **'Extra charges'**
  String get formCharges;

  /// No description provided for @formEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit booking'**
  String get formEdit;

  /// No description provided for @formEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end comes after the start'**
  String get formEndBeforeStart;

  /// No description provided for @formEndBeforeStartStop.
  ///
  /// In en, this message translates to:
  /// **'The end comes after the start.'**
  String get formEndBeforeStartStop;

  /// Of a thing that is hired out, such as "50 of 200 free".
  ///
  /// In en, this message translates to:
  /// **'{free} of {all} free'**
  String formFreeOf(String free, String all);

  /// Under a thing of which too many are booked.
  ///
  /// In en, this message translates to:
  /// **'None free on those dates.'**
  String get formNoneFree;

  /// No description provided for @formNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get formNote;

  /// No description provided for @formNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Anything to remember, or for the customer'**
  String get formNoteHint;

  /// No description provided for @formOneFewer.
  ///
  /// In en, this message translates to:
  /// **'One fewer'**
  String get formOneFewer;

  /// No description provided for @formOneMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get formOneMore;

  /// Under a thing of which too many are booked.
  ///
  /// In en, this message translates to:
  /// **'Only {count} free on those dates.'**
  String formOnlyFree(int count);

  /// No description provided for @formPlace.
  ///
  /// In en, this message translates to:
  /// **'Place of the event (optional)'**
  String get formPlace;

  /// A heading: what is hired out, such as chairs.
  ///
  /// In en, this message translates to:
  /// **'Things'**
  String get formThings;

  /// A line of the sum of a booking, before its amount. The length is such as "3 days".
  ///
  /// In en, this message translates to:
  /// **'Things, {length}'**
  String formThingsFor(String length);

  /// No description provided for @formThingsMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one thing'**
  String get formThingsMissing;

  /// Under the things of a booking. What is the name of a thing, such as "Chairs".
  ///
  /// In en, this message translates to:
  /// **'More {what} than are free on those dates'**
  String formThingsTooMany(String what);

  /// A heading, and a label on a paper: the days of a booking.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get formWhen;

  /// A choice: a booking without times.
  ///
  /// In en, this message translates to:
  /// **'Whole days'**
  String get formWholeDays;

  /// A choice: a booking from an hour to an hour.
  ///
  /// In en, this message translates to:
  /// **'With times'**
  String get formWithTimes;

  /// A heading over cash, card and the other ways to pay.
  ///
  /// In en, this message translates to:
  /// **'Given back by'**
  String get givenBackBy;

  /// No description provided for @goesOut.
  ///
  /// In en, this message translates to:
  /// **'Goes out today'**
  String get goesOut;

  /// Under a booking.
  ///
  /// In en, this message translates to:
  /// **'Goes out today at {time}'**
  String goesOutTime(String time);

  /// Under a booking that was not handed over. The day is such as "5 Dec".
  ///
  /// In en, this message translates to:
  /// **'Was to go out {day}'**
  String goesOutWas(String day);

  /// No description provided for @goneText.
  ///
  /// In en, this message translates to:
  /// **'This booking is no longer here.'**
  String get goneText;

  /// No description provided for @goneTitle.
  ///
  /// In en, this message translates to:
  /// **'Not here'**
  String get goneTitle;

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

  /// A button: what was booked goes out to the customer.
  ///
  /// In en, this message translates to:
  /// **'Hand over'**
  String get handOver;

  /// Asks before things are handed over. Things is a list, such as "100 Chairs, Hall", and the count is how many there are in all.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{things} goes out to {name} now, due back on {day}.} other{{things} go out to {name} now, due back on {day}.}}'**
  String handOverText(int count, String things, String name, String day);

  /// Asks before things are handed over. Things is a list, such as "100 Chairs, Hall", and the count is how many there are in all.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{things} goes out to {name} now, due back {day} at {time}.} other{{things} go out to {name} now, due back {day} at {time}.}}'**
  String handOverTextTime(int count, String things, String name, String day, String time);

  /// No description provided for @handOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Hand it over?'**
  String get handOverTitle;

  /// Under how many bookings come back today.
  ///
  /// In en, this message translates to:
  /// **'coming back'**
  String get homeBack;

  /// Under how many bookings come back today: how many of them are late.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{back, {count} late}}'**
  String homeBackLate(int count);

  /// No description provided for @homeCollectNone.
  ///
  /// In en, this message translates to:
  /// **'No booking has money to collect.'**
  String get homeCollectNone;

  /// A heading over bookings that come back today.
  ///
  /// In en, this message translates to:
  /// **'Coming back'**
  String get homeComing;

  /// No description provided for @homeDeposits.
  ///
  /// In en, this message translates to:
  /// **'Deposits held'**
  String get homeDeposits;

  /// Security deposits.
  ///
  /// In en, this message translates to:
  /// **'{amount} in deposits held, to give back on return.'**
  String homeDepositsText(String amount);

  /// Under how many bookings go out today.
  ///
  /// In en, this message translates to:
  /// **'going out'**
  String get homeGoing;

  /// A heading over bookings that go out today.
  ///
  /// In en, this message translates to:
  /// **'Going out'**
  String get homeGoingOut;

  /// Shown when the mouse rests on New booking. Ctrl+N is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Book something out (Ctrl+N)'**
  String get homeNewHint;

  /// No description provided for @homeNothingAhead.
  ///
  /// In en, this message translates to:
  /// **'Nothing booked ahead.'**
  String get homeNothingAhead;

  /// A heading over bookings that are with the customer.
  ///
  /// In en, this message translates to:
  /// **'Out now'**
  String get homeOut;

  /// Shown when the mouse rests on Receive payment. Ctrl+I is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Record money received (Ctrl+I)'**
  String get homeReceiveHint;

  /// Under an amount that customers still have to pay.
  ///
  /// In en, this message translates to:
  /// **'to collect'**
  String get homeToCollect;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Today, {day}'**
  String homeToday(String day);

  /// A heading over bookings of the days to come.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get homeUpcoming;

  /// Under the amount of a cancelled booking: the customer did not get it back.
  ///
  /// In en, this message translates to:
  /// **'kept'**
  String get kept;

  /// Under the amount that was kept on a cancelled booking.
  ///
  /// In en, this message translates to:
  /// **'kept of {total}'**
  String keptOf(String total);

  /// How a booking stands that is not back.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Late by 1 day} other{Late by {count} days}}'**
  String lateBy(int count);

  /// On a booking that is not back.
  ///
  /// In en, this message translates to:
  /// **'Due back {day}. Coming back now adds {amount} at the booking\'s rates.'**
  String lateNotice(String day, String amount);

  /// On a booking that is not back.
  ///
  /// In en, this message translates to:
  /// **'Due back {day} at {time}. Coming back now adds {amount} at the booking\'s rates.'**
  String lateNoticeTime(String day, String time, String amount);

  /// How long a booking is.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String lengthDays(int days);

  /// How long a booking is, in days and in all its hours, such as "2 days (30 hours)".
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}} ({hours, plural, other{{hours} hours}})'**
  String lengthDaysHours(int days, int hours);

  /// How long a booking is.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour} other{{hours} hours}}'**
  String lengthHours(int hours);

  /// How a line of a booking is worked out, such as "100 x 20 a booking".
  ///
  /// In en, this message translates to:
  /// **'{quantity} x {rate} a booking'**
  String lineBooking(String quantity, String rate);

  /// How a line of a booking is worked out, such as "100 x 20 a day x 2 days".
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{{quantity} x {rate} a day x 1 day} other{{quantity} x {rate} a day x {days} days}}'**
  String lineDay(int days, String quantity, String rate);

  /// How a line of a booking is worked out, such as "1 x 500 an hour x 4 hours".
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{{quantity} x {rate} an hour x 1 hour} other{{quantity} x {rate} an hour x {hours} hours}}'**
  String lineHour(int hours, String quantity, String rate);

  /// No description provided for @menuThings.
  ///
  /// In en, this message translates to:
  /// **'Things you hire out'**
  String get menuThings;

  /// No description provided for @monthAfter.
  ///
  /// In en, this message translates to:
  /// **'Month after'**
  String get monthAfter;

  /// No description provided for @monthBefore.
  ///
  /// In en, this message translates to:
  /// **'Month before'**
  String get monthBefore;

  /// No description provided for @newBooking.
  ///
  /// In en, this message translates to:
  /// **'New booking'**
  String get newBooking;

  /// The note of a line in a cash book. The number is a code, such as B-12AB34.
  ///
  /// In en, this message translates to:
  /// **'Booking {number}: {customer}'**
  String noteBooking(String number, String customer);

  /// The note of a line in a cash book. The number is a code, such as B-12AB34.
  ///
  /// In en, this message translates to:
  /// **'Booking {number}: {customer}, {note}'**
  String noteBookingNote(String number, String customer, String note);

  /// The note of a line in a cash book. The number is a code, such as B-12AB34.
  ///
  /// In en, this message translates to:
  /// **'Booking {number} cancelled: given back'**
  String noteCancelled(String number);

  /// How a booking stands: more of a thing is booked than there is.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Overbooked by {count}}}'**
  String overbookedBy(int count);

  /// More of a thing is booked than there is. What is its name, such as "Chairs", and when is such as "5 Dec 2026".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Overbooked by {count}: {what} for {name}, {when}.}}'**
  String overbookedLine(int count, String what, String name, String when);

  /// On a booking. What is the name of a thing, such as "Chairs".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Overbooked by {count}: more {what} are booked on these dates than you have. Two bookings were probably made at once on different devices. Change or cancel one of them.}}'**
  String overbookedNotice(int count, String what);

  /// On a booking.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} more than the total. It was probably changed after a payment; check it, or take a payment back.'**
  String overpaidNotice(String amount);

  /// A heading over cash, card and the other ways to pay.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paidBy;

  /// A heading over the payments of a booking.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get paneMoney;

  /// After how a payment was made, such as "Cash, with Rs 500 deposit".
  ///
  /// In en, this message translates to:
  /// **'with {amount} deposit'**
  String paneWithDeposit(String amount);

  /// At the top of a booking slip.
  ///
  /// In en, this message translates to:
  /// **'Date {day}'**
  String paperDate(String day);

  /// No description provided for @paperDepositHeld.
  ///
  /// In en, this message translates to:
  /// **'Security deposit held'**
  String get paperDepositHeld;

  /// No description provided for @paperDepositKept.
  ///
  /// In en, this message translates to:
  /// **'Deposit kept towards the bill'**
  String get paperDepositKept;

  /// No description provided for @paperDepositText.
  ///
  /// In en, this message translates to:
  /// **'The security deposit is not part of the bill: it is given back on return, less any charge for damage or missing things.'**
  String get paperDepositText;

  /// No description provided for @paperDepositToPay.
  ///
  /// In en, this message translates to:
  /// **'Security deposit to pay'**
  String get paperDepositToPay;

  /// A label on a booking slip, before the name of the customer.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get paperFor;

  /// The head of a column on a booking slip: how the amount is worked out.
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get paperHow;

  /// At the top of a booking slip. The number is a code, such as B-12AB34.
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String paperNumber(String number);

  /// At the foot of a booking slip.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String paperPage(String page, String pages);

  /// No description provided for @paperPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid so far'**
  String get paperPaid;

  /// A label on a booking slip: where the event is.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get paperPlace;

  /// At the foot of a final bill.
  ///
  /// In en, this message translates to:
  /// **'Thank you.'**
  String get paperThanks;

  /// The head of a column on a booking slip: the things that are hired.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get paperWhat;

  /// When a booking is and how long, such as "5 Dec 2026 to 7 Dec 2026 (3 days)".
  ///
  /// In en, this message translates to:
  /// **'{when} ({length})'**
  String paperWhen(String when, String length);

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// How a booking stands.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get pillBooked;

  /// How a booking stands.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get pillCancelled;

  /// How a booking stands: the things are with the customer.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get pillOut;

  /// How a booking stands, and the button that marks it so.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get pillReturned;

  /// The label of a field: what a thing costs a day, an hour or a booking.
  ///
  /// In en, this message translates to:
  /// **'{by, select, day{Rate a day} hour{Rate an hour} other{Rate a booking}}'**
  String rate(String by);

  /// What a thing costs, such as "Rs 20 a day".
  ///
  /// In en, this message translates to:
  /// **'{by, select, day{{rate} a day} hour{{rate} an hour} other{{rate} a booking}}'**
  String rateEach(String by, String rate);

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get receipt;

  /// On a receipt: what was paid for. The number is a code, and when is such as "5 Dec 2026".
  ///
  /// In en, this message translates to:
  /// **'Booking {number}, {when}'**
  String receiptAbout(String number, String when);

  /// A line of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Security deposit, given back on return'**
  String get receiptDeposit;

  /// On a receipt, after an amount that is still owed for it.
  ///
  /// In en, this message translates to:
  /// **'this booking'**
  String get receiptFor;

  /// Over a new receipt.
  ///
  /// In en, this message translates to:
  /// **'Received: {amount}'**
  String receiptReceived(String amount);

  /// No description provided for @receive.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get receive;

  /// A label over money that came in.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// Under the security deposit.
  ///
  /// In en, this message translates to:
  /// **'{amount} held already. Kept apart from income and given back on return.'**
  String receiveDepositHeld(String amount);

  /// No description provided for @receiveDepositHelp.
  ///
  /// In en, this message translates to:
  /// **'Kept apart from income and given back on return, less any damage.'**
  String get receiveDepositHelp;

  /// A heading over bookings: which one is paid.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get receiveFor;

  /// Under the amount of a payment: three amounts.
  ///
  /// In en, this message translates to:
  /// **'Total {total}, paid {paid}, still to pay {balance}'**
  String receiveHelp(String total, String paid, String balance);

  /// Under a receipt, with the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Also a Cash In line in {book}.'**
  String receiveLine(String book);

  /// Under a receipt, with the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash In line was deleted in {book}.'**
  String receiveLineGone(String book);

  /// No description provided for @receiveMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount received'**
  String get receiveMissing;

  /// No description provided for @receiveNoBook.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get receiveNoBook;

  /// No description provided for @receiveNotesHint.
  ///
  /// In en, this message translates to:
  /// **'A cheque number or a reference'**
  String get receiveNotesHint;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get receiveOn;

  /// Under a cash book that takes the payment too.
  ///
  /// In en, this message translates to:
  /// **'Only the payment is written there: the deposit is not income.'**
  String get receiveOnlyPayment;

  /// After why a payment was not saved, a whole sentence.
  ///
  /// In en, this message translates to:
  /// **'{reason} Check the amount and try again.'**
  String receiveRefused(String reason);

  /// Under the amount of a payment.
  ///
  /// In en, this message translates to:
  /// **'More than the booking owes: at most {amount}'**
  String receiveTooMuch(String amount);

  /// The label of a field: the part of the money that is not the security deposit.
  ///
  /// In en, this message translates to:
  /// **'Towards the booking'**
  String get receiveTowards;

  /// No description provided for @refuseCancelled.
  ///
  /// In en, this message translates to:
  /// **'A cancelled booking cannot be changed.'**
  String get refuseCancelled;

  /// No description provided for @refuseCancelledPayments.
  ///
  /// In en, this message translates to:
  /// **'This booking was cancelled and its money settled, so its payments stay.'**
  String get refuseCancelledPayments;

  /// No description provided for @refuseDeposit.
  ///
  /// In en, this message translates to:
  /// **'This booking is back: a deposit is no longer taken.'**
  String get refuseDeposit;

  /// Why a return was not saved.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} of the deposit is held, so no more can be given back.'**
  String refuseDepositBack(String amount);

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

  /// Why a booking was not saved. What is the name of a thing, such as "Chairs".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only 1 of {what} is free on those dates, not {asked}.} other{Only {count} of {what} are free on those dates, not {asked}.}}'**
  String refuseFew(int count, String what, String asked);

  /// Why a booking was not cancelled.
  ///
  /// In en, this message translates to:
  /// **'This booking has been handed over: take it back instead.'**
  String get refuseHandedOver;

  /// No description provided for @refuseHandOver.
  ///
  /// In en, this message translates to:
  /// **'This booking can no longer be handed over.'**
  String get refuseHandOver;

  /// Why it was not saved that there are fewer of a thing.
  ///
  /// In en, this message translates to:
  /// **'{most} of these are booked at one time, so you need at least {most}. Change or cancel a booking first.'**
  String refuseItemMost(String most);

  /// Why a thing was not removed.
  ///
  /// In en, this message translates to:
  /// **'A booking that is not back yet has this. Change or cancel it first.'**
  String get refuseItemUsed;

  /// Why a booking was not cancelled.
  ///
  /// In en, this message translates to:
  /// **'{amount} was paid, so no more can be kept.'**
  String refuseKeep(String amount);

  /// No description provided for @refuseNoCustomer.
  ///
  /// In en, this message translates to:
  /// **'A booking needs a customer.'**
  String get refuseNoCustomer;

  /// No description provided for @refuseNoItem.
  ///
  /// In en, this message translates to:
  /// **'A booking needs at least one thing.'**
  String get refuseNoItem;

  /// No description provided for @refuseNoItemName.
  ///
  /// In en, this message translates to:
  /// **'A thing needs a name.'**
  String get refuseNoItemName;

  /// Why a booking was not saved. What is the name of a thing; yes when it is a name for many, such as "Chairs".
  ///
  /// In en, this message translates to:
  /// **'{many, select, yes{No {what} are free on those dates.} other{No {what} is free on those dates.}}'**
  String refuseNone(String many, String what);

  /// Why a payment was not saved.
  ///
  /// In en, this message translates to:
  /// **'Nothing to receive.'**
  String get refuseNothing;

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

  /// No description provided for @refuseReturned.
  ///
  /// In en, this message translates to:
  /// **'This booking is back, so it can no longer be changed.'**
  String get refuseReturned;

  /// No description provided for @refuseThingGone.
  ///
  /// In en, this message translates to:
  /// **'A thing in this booking is no longer here.'**
  String get refuseThingGone;

  /// Why a payment was not saved.
  ///
  /// In en, this message translates to:
  /// **'More than the booking still owes.'**
  String get refuseTooMuch;

  /// A reminder. Things is a list, such as "100 Chairs, Hall".
  ///
  /// In en, this message translates to:
  /// **'Due back today: {things} from {name}'**
  String remindBack(String things, String name);

  /// A reminder. Things is a list, such as "100 Chairs, Hall".
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Not back, 1 day late: {things} from {name}} other{Not back, {days} days late: {things} from {name}}}'**
  String remindLate(int days, String things, String name);

  /// A reminder.
  ///
  /// In en, this message translates to:
  /// **'Unpaid: {name} owes {amount} for the booking of {day}'**
  String remindOwed(String name, String amount, String day);

  /// A reminder of a booking. Things is a list, such as "100 Chairs, Hall".
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {name}, {things}'**
  String remindStart(String name, String things);

  /// A reminder of a booking. Things is a list, such as "100 Chairs, Hall".
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {name}, {things} at {place}'**
  String remindStartAt(String name, String things, String place);

  /// Before the name of the thing that was hired on the most days.
  ///
  /// In en, this message translates to:
  /// **'Most booked'**
  String get reportBooked;

  /// A figure of a report: how many.
  ///
  /// In en, this message translates to:
  /// **'Customers owing'**
  String get reportCustomersOwing;

  /// No description provided for @reportDaysBooked.
  ///
  /// In en, this message translates to:
  /// **'Days booked'**
  String get reportDaysBooked;

  /// A cell under Days booked, such as "12 of 31".
  ///
  /// In en, this message translates to:
  /// **'{days} of {all}'**
  String reportDaysOf(String days, String all);

  /// No description provided for @reportDepositsNone.
  ///
  /// In en, this message translates to:
  /// **'No deposit held.'**
  String get reportDepositsNone;

  /// No description provided for @reportEach.
  ///
  /// In en, this message translates to:
  /// **'Each booking'**
  String get reportEach;

  /// No description provided for @reportEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get reportEarned;

  /// The head of a column: how many of a thing there are.
  ///
  /// In en, this message translates to:
  /// **'Have'**
  String get reportHave;

  /// The head of a column: the security deposit that is held.
  ///
  /// In en, this message translates to:
  /// **'Held'**
  String get reportHeld;

  /// A figure of a report, before how many bookings the deposits are held for.
  ///
  /// In en, this message translates to:
  /// **'Held for'**
  String get reportHeldFor;

  /// The part of security deposits that was not given back.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get reportKept;

  /// No description provided for @reportNobodyOwes.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes anything.'**
  String get reportNobodyOwes;

  /// In a table of bookings that are not paid, when it is empty.
  ///
  /// In en, this message translates to:
  /// **'None.'**
  String get reportNone;

  /// The period is such as "2026".
  ///
  /// In en, this message translates to:
  /// **'No bookings in {period}.'**
  String reportNoneIn(String period);

  /// No description provided for @reportNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to hire out yet.'**
  String get reportNothing;

  /// Before what is owed for bookings that are still to come.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get reportNotStarted;

  /// No description provided for @reportOwed.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get reportOwed;

  /// A heading over security deposits. The period is such as "2026".
  ///
  /// In en, this message translates to:
  /// **'Settled in {period}'**
  String reportSettled(String period);

  /// The period is such as "2026".
  ///
  /// In en, this message translates to:
  /// **'No deposit given back or kept in {period}.'**
  String reportSettledNone(String period);

  /// The head of a column: the day from which a customer owes.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get reportSince;

  /// Before what is owed for bookings that have begun.
  ///
  /// In en, this message translates to:
  /// **'Already started'**
  String get reportStarted;

  /// No description provided for @reportStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get reportStatus;

  /// No description provided for @reportStillToCollect.
  ///
  /// In en, this message translates to:
  /// **'Still to collect'**
  String get reportStillToCollect;

  /// The head of a column: what is hired out, such as chairs.
  ///
  /// In en, this message translates to:
  /// **'Thing'**
  String get reportThing;

  /// A figure of a report: how many kinds of things are hired out.
  ///
  /// In en, this message translates to:
  /// **'Things'**
  String get reportThings;

  /// What bookings are worth.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get reportValue;

  /// A line of a sum: what the booking came to before the return.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get returnAmountBooking;

  /// The label of a field: the time of the return.
  ///
  /// In en, this message translates to:
  /// **'At'**
  String get returnAt;

  /// Under how much of the security deposit is given back.
  ///
  /// In en, this message translates to:
  /// **'{amount} held. What is not given back is kept towards the bill.'**
  String returnDepositHelp(String amount);

  /// Under how much of the security deposit is given back.
  ///
  /// In en, this message translates to:
  /// **'At most {amount} is held'**
  String returnDepositTooMuch(String amount);

  /// A line of a sum: the charges at the return.
  ///
  /// In en, this message translates to:
  /// **'Late and damage'**
  String get returnExtra;

  /// No description provided for @returnLateCharge.
  ///
  /// In en, this message translates to:
  /// **'Late charge'**
  String get returnLateCharge;

  /// Under the day of a return.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Late by 1 day, charged at the booking\'s rates.} other{Late by {days} days, charged at the booking\'s rates.}}'**
  String returnLateDays(int days);

  /// Under the time of a return.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{Late by 1 hour, charged at the booking\'s rates.} other{Late by {hours} hours, charged at the booking\'s rates.}}'**
  String returnLateHours(int hours);

  /// No description provided for @returnMark.
  ///
  /// In en, this message translates to:
  /// **'Mark as returned'**
  String get returnMark;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Came back on'**
  String get returnOn;

  /// Under the day of a return.
  ///
  /// In en, this message translates to:
  /// **'On time: due back {day}.'**
  String returnOnTime(String day);

  /// Under the time of a return.
  ///
  /// In en, this message translates to:
  /// **'On time: due back {day} {time}.'**
  String returnOnTimeAt(String day, String time);

  /// No description provided for @returnPaidInFull.
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get returnPaidInFull;

  /// No description provided for @returnTitle.
  ///
  /// In en, this message translates to:
  /// **'Back from the hire'**
  String get returnTitle;

  /// No description provided for @returnToPay.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get returnToPay;

  /// No description provided for @sendBill.
  ///
  /// In en, this message translates to:
  /// **'Send the final bill'**
  String get sendBill;

  /// No description provided for @sendSlip.
  ///
  /// In en, this message translates to:
  /// **'Send the booking slip'**
  String get sendSlip;

  /// A paper for the customer that says what was booked.
  ///
  /// In en, this message translates to:
  /// **'Booking slip'**
  String get slip;

  /// A paper for the customer that says what was booked. The number is a code, such as B-12AB34.
  ///
  /// In en, this message translates to:
  /// **'Booking slip {number}'**
  String slipNumber(String number);

  /// A button: the booking slip as a PDF.
  ///
  /// In en, this message translates to:
  /// **'Slip'**
  String get slipShort;

  /// A button: a payment that was recorded no longer counts.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get takeBack;

  /// After what happens when a payment is taken back, with the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash In line in {book} goes too.'**
  String takeBackLine(String book);

  /// No description provided for @takeBackPayment.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment'**
  String get takeBackPayment;

  /// Asks before a payment is taken back.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {day} no longer counts.'**
  String takeBackText(String amount, String day);

  /// No description provided for @takeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment?'**
  String get takeBackTitle;

  /// No description provided for @takenBackText.
  ///
  /// In en, this message translates to:
  /// **'This payment no longer counts.'**
  String get takenBackText;

  /// No description provided for @takenBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment taken back'**
  String get takenBackTitle;

  /// No description provided for @thingAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a thing'**
  String get thingAdd;

  /// A heading over the choices per day, per hour and per booking.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get thingCharged;

  /// No description provided for @thingDeposit.
  ///
  /// In en, this message translates to:
  /// **'Security deposit (optional)'**
  String get thingDeposit;

  /// No description provided for @thingDepositHelp.
  ///
  /// In en, this message translates to:
  /// **'Asked for once per booking, given back on return'**
  String get thingDepositHelp;

  /// In the line under a thing, after its rate.
  ///
  /// In en, this message translates to:
  /// **'deposit {amount}'**
  String thingDepositOf(String amount);

  /// A title, with the name of a thing that is hired out.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String thingEdit(String name);

  /// Beside a thing: how many are free today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} free}}'**
  String thingFree(int count);

  /// No description provided for @thingHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get thingHowMany;

  /// Under how many there are of a thing.
  ///
  /// In en, this message translates to:
  /// **'You have'**
  String get thingHowManyHelp;

  /// No description provided for @thingLimit.
  ///
  /// In en, this message translates to:
  /// **'A booking can never take more than you have on the same dates.'**
  String get thingLimit;

  /// In the line under a thing, after its rate: how many there are.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} of them}}'**
  String thingMany(int count);

  /// No description provided for @thingMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter its name'**
  String get thingMissing;

  /// No description provided for @thingNameHint.
  ///
  /// In en, this message translates to:
  /// **'Hall, chairs, tent, generator or car'**
  String get thingNameHint;

  /// In the line under a thing, after its rate: how many there are.
  ///
  /// In en, this message translates to:
  /// **'one'**
  String get thingOne;

  /// In a list of what is booked, such as "100 Chairs".
  ///
  /// In en, this message translates to:
  /// **'{quantity} {name}'**
  String thingQuantity(String quantity, String name);

  /// No description provided for @thingRateMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter its rate'**
  String get thingRateMissing;

  /// Asks before a thing that is hired out is removed.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String thingRemove(String name);

  /// No description provided for @thingRemoveText.
  ///
  /// In en, this message translates to:
  /// **'It can no longer be booked. Past bookings keep it with their lines.'**
  String get thingRemoveText;

  /// No description provided for @thingsNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get thingsNone;

  /// No description provided for @thingsNoneText.
  ///
  /// In en, this message translates to:
  /// **'Add each thing you hire out: a hall, chairs, tents, a generator or a car, with its rate.'**
  String get thingsNoneText;

  /// Under the amount of a booking.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get tileCancelled;

  /// Under the amount of a booking.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get tilePaid;

  /// Money that customers still have to pay.
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get toCollect;

  /// Under the value of a booking.
  ///
  /// In en, this message translates to:
  /// **'{amount} to collect'**
  String toCollectAmount(String amount);

  /// On a booking.
  ///
  /// In en, this message translates to:
  /// **'Cancelled {day}'**
  String wasCancelled(String day);

  /// On a booking.
  ///
  /// In en, this message translates to:
  /// **'Handed over {day}'**
  String wasHandedOver(String day);

  /// On a booking.
  ///
  /// In en, this message translates to:
  /// **'Returned {day}'**
  String wasReturned(String day);

  /// The first and the last day of a booking.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String whenDays(String from, String to);

  /// A booking within one day, such as "5 Dec 2026, 10:00 AM to 02:00 PM".
  ///
  /// In en, this message translates to:
  /// **'{day}, {from} to {to}'**
  String whenHours(String day, String from, String to);

  /// A booking over more than one day, such as "5 Dec 2026 10:00 AM to 7 Dec 2026 02:00 PM".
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
