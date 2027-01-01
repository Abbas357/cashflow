import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'bus_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of BusTexts
/// returned by `BusTexts.of(context)`.
///
/// Applications need to include `BusTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/bus_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: BusTexts.localizationsDelegates,
///   supportedLocales: BusTexts.supportedLocales,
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
/// be consistent with the languages listed in the BusTexts.supportedLocales
/// property.
abstract class BusTexts {
  BusTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static BusTexts of(BuildContext context) {
    return Localizations.of<BusTexts>(context, BusTexts)!;
  }

  static const LocalizationsDelegate<BusTexts> delegate = _BusTextsDelegate();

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

  /// In place of a list.
  ///
  /// In en, this message translates to:
  /// **'Every ticket is paid in full.'**
  String get allPaid;

  /// Under an empty amount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get amountMissing;

  /// Beside a number, and a mark on a seat: it can be booked.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Delete this money given back?'**
  String get backDeleteTitle;

  /// Beside an amount: what is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// Shown when the mouse rests on a button: the passenger is on the bus.
  ///
  /// In en, this message translates to:
  /// **'Boarded'**
  String get boarded;

  /// Shown when the mouse rests on a button: the passenger is on the bus.
  ///
  /// In en, this message translates to:
  /// **'Mark boarded'**
  String get boardedMark;

  /// Shown when the mouse rests on a button: the passenger is on the bus.
  ///
  /// In en, this message translates to:
  /// **'Boarded. Tap to undo'**
  String get boardedUndo;

  /// A button: gives every seat the places and the fare of this one.
  ///
  /// In en, this message translates to:
  /// **'All like seat {seat}'**
  String bookAllLike(String seat);

  /// Under a seat that is being sold to a man.
  ///
  /// In en, this message translates to:
  /// **'Seat {seats} beside it is a woman\'s: {names}. Sell it as you see fit.'**
  String bookBeside(String seats, String names);

  /// Under the number of an identity card.
  ///
  /// In en, this message translates to:
  /// **'From any country. Kept on this ticket only.'**
  String get bookCardHelp;

  /// Under the seats of a bus: how many are chosen, and their fares.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat, {amount}} other{{count} seats, {amount}}}'**
  String bookChosen(int count, String amount);

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Discount on the ticket (optional)'**
  String get bookDiscount;

  /// The head of a column, beside a number, and a mark on a ticket.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get booked;

  /// On a trip or a seat: two tickets have the same seat.
  ///
  /// In en, this message translates to:
  /// **'Booked twice'**
  String get bookedTwice;

  /// A button: shows two more fields.
  ///
  /// In en, this message translates to:
  /// **'Email and note'**
  String get bookEmailNote;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Seat {seats} held until {time}} other{Seats {seats} held until {time}}}'**
  String bookHeld(int count, String seats, String time);

  /// Shown when the mouse rests on a button. Ctrl+I are keys and stay.
  ///
  /// In en, this message translates to:
  /// **'Book the chosen seats (Ctrl+I)'**
  String get bookIssueHelp;

  /// Shown when the mouse rests on a cross: takes the seat off this ticket.
  ///
  /// In en, this message translates to:
  /// **'Let seat {seat} go'**
  String bookLetGo(String seat);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Tap a green seat first.'**
  String get bookNoSeat;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Note on the ticket (optional)'**
  String get bookNoteOptional;

  /// A button: the seat gets a name of its own.
  ///
  /// In en, this message translates to:
  /// **'Own name'**
  String get bookOwnName;

  /// Above the ways to pay, such as Cash.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get bookPaidBy;

  /// The label of a name.
  ///
  /// In en, this message translates to:
  /// **'Passenger in seat {seat}'**
  String bookPassengerIn(String seat);

  /// A button: the whole amount is paid now.
  ///
  /// In en, this message translates to:
  /// **'All of it'**
  String get bookPayAll;

  /// A button: nothing is paid now.
  ///
  /// In en, this message translates to:
  /// **'Pays later'**
  String get bookPayLater;

  /// Shown when the mouse rests on a button. Ctrl+O are keys and stay.
  ///
  /// In en, this message translates to:
  /// **'Hold the chosen seats (Ctrl+O)'**
  String get bookReserveHelp;

  /// A button: the seat goes under the name the ticket is for.
  ///
  /// In en, this message translates to:
  /// **'Under the ticket\'s name'**
  String get bookSameName;

  /// No description provided for @bookTapSeat.
  ///
  /// In en, this message translates to:
  /// **'Tap a green seat to book it'**
  String get bookTapSeat;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, other{It is too late to reserve: seats are held until {minutes} minutes before the trip leaves.}}'**
  String bookTooLate(int minutes);

  /// Under the amount paid.
  ///
  /// In en, this message translates to:
  /// **'More than the ticket: at most {amount}'**
  String bookTooMuch(String amount);

  /// A heading, the head of a column, and on a paper.
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get bus;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Add a bus'**
  String get busAdd;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Change the bus'**
  String get busChange;

  /// The label of a field. AC is air conditioning.
  ///
  /// In en, this message translates to:
  /// **'Class, such as AC'**
  String get busClass;

  /// No description provided for @busDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Its times are taken out of the timetable. Trips already made keep their bus and seats.'**
  String get busDeleteText;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Buses'**
  String get buses;

  /// In place of a list.
  ///
  /// In en, this message translates to:
  /// **'No bus yet. Add one with its seats.'**
  String get busesEmpty;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Name or number of the bus'**
  String get busName;

  /// No description provided for @busNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a name or number'**
  String get busNameMissing;

  /// The label of a field: what the bus offers.
  ///
  /// In en, this message translates to:
  /// **'On board'**
  String get busOnBoard;

  /// Under the fields about the bus.
  ///
  /// In en, this message translates to:
  /// **'All but the name can be left out. What is typed prints on the ticket.'**
  String get busOnBoardHelp;

  /// An example, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi, charging, meals'**
  String get busOnBoardHint;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Change the photo'**
  String get busPhotoChange;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get busPhotoChoose;

  /// A button: the bus has no photo then.
  ///
  /// In en, this message translates to:
  /// **'Take it away'**
  String get busPhotoRemove;

  /// A button, beside "Choose a photo": takes one with the camera.
  ///
  /// In en, this message translates to:
  /// **'Take one'**
  String get busPhotoTake;

  /// Under the heading "Photo".
  ///
  /// In en, this message translates to:
  /// **'Optional. A small copy is kept in the account and shown on the tickets.'**
  String get busPhotoText;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Number plate'**
  String get busPlate;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save the bus, {count} seats'**
  String busSave(int count);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save with {count}'**
  String busSaveWith(int count);

  /// Under the question whether to save.
  ///
  /// In en, this message translates to:
  /// **'You typed {typed}, and the drawing has {count}.'**
  String busSaveWithText(String typed, int count);

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Save with {count} seats?'**
  String busSaveWithTitle(int count);

  /// Under a bus: how many seats, and how many stand on each side of the aisle. The last one is a van.
  ///
  /// In en, this message translates to:
  /// **'{stand, select, twoTwo{{count} seats, 2 and 2} twoOne{{count} seats, 2 and 1} oneOne{{count} seats, 1 and 1} other{{count} seats, van}}'**
  String busSeats(String stand, int count);

  /// Under the drawing of a bus.
  ///
  /// In en, this message translates to:
  /// **'Trips already made keep the seats they have.'**
  String get busSeatsText;

  /// Under the day, and shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// Read aloud for a day in a calendar. The last value is such as 80%.
  ///
  /// In en, this message translates to:
  /// **'{date}, {trips} trips, {full} booked'**
  String calendarDay(String date, int trips, String full);

  /// Under a calendar.
  ///
  /// In en, this message translates to:
  /// **'The bar shows how full each day is: booked, reserved, available.'**
  String get calendarHelp;

  /// No description provided for @cancelledSettled.
  ///
  /// In en, this message translates to:
  /// **'This trip is cancelled. Nothing is left to settle.'**
  String get cancelledSettled;

  /// On a ticket of a trip that is cancelled.
  ///
  /// In en, this message translates to:
  /// **'{amount} to give back'**
  String cancelledToGiveBack(String amount);

  /// No description provided for @cancelledToSettle.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. Move each passenger, or cancel the ticket and give the money back.'**
  String get cancelledToSettle;

  /// On a ticket of a trip that is cancelled.
  ///
  /// In en, this message translates to:
  /// **'nothing paid'**
  String get cancelledUnpaid;

  /// On a ticket, beside "Identity card": its last digits.
  ///
  /// In en, this message translates to:
  /// **'ends in {digits}'**
  String cardEnds(String digits);

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Cash that should be in hand'**
  String get cashInHand;

  /// A switch.
  ///
  /// In en, this message translates to:
  /// **'Also record in a cash book'**
  String get closeBook;

  /// No description provided for @closedFinal.
  ///
  /// In en, this message translates to:
  /// **'Closed. Its day is over, so it stays closed.'**
  String get closedFinal;

  /// About a trip whose money changed after it was closed.
  ///
  /// In en, this message translates to:
  /// **'When it was closed: collected {collected}, costs {costs}. Something from another device arrived after.'**
  String closedThen(String collected, String costs);

  /// After "Something from another device arrived after.".
  ///
  /// In en, this message translates to:
  /// **'Reopen it and close it again.'**
  String get closedThenReopen;

  /// No description provided for @closeFinal.
  ///
  /// In en, this message translates to:
  /// **'Its day is over, so it cannot be reopened.'**
  String get closeFinal;

  /// No description provided for @closeNoBook.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get closeNoBook;

  /// No description provided for @closeNothing.
  ///
  /// In en, this message translates to:
  /// **'There is no money on this trip, so nothing is written.'**
  String get closeNothing;

  /// Before a trip is closed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat is still reserved and not confirmed.} other{{count} seats are still reserved and not confirmed.}}'**
  String closeReserved(int count);

  /// Before a trip is closed.
  ///
  /// In en, this message translates to:
  /// **'A closed trip cannot be changed. It can be reopened until {date} is over.'**
  String closeUntil(String date);

  /// Beside an amount, and the head of a column: the money that came in.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collected;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Address of the office or stand'**
  String get companyAddress;

  /// A choice in a menu, and a title.
  ///
  /// In en, this message translates to:
  /// **'Company and ticket'**
  String get companyAndTicket;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Name of the company'**
  String get companyName;

  /// Under the name of the company.
  ///
  /// In en, this message translates to:
  /// **'Without one, the name of this account is used.'**
  String get companyNameHelp;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Name of the company (optional)'**
  String get companyOptional;

  /// Under the heading "Company".
  ///
  /// In en, this message translates to:
  /// **'It stands at the top of every ticket.'**
  String get companyText;

  /// The label of a name, and on a paper.
  ///
  /// In en, this message translates to:
  /// **'Conductor'**
  String get conductor;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Cost of the trip'**
  String get cost;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add a cost'**
  String get costAdd;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Change the cost'**
  String get costChange;

  /// A kind of cost: what the bus stand takes.
  ///
  /// In en, this message translates to:
  /// **'Stand\'s commission'**
  String get costCommission;

  /// A kind of cost.
  ///
  /// In en, this message translates to:
  /// **'Diesel'**
  String get costDiesel;

  /// A kind of cost.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get costFood;

  /// A switch.
  ///
  /// In en, this message translates to:
  /// **'Paid from the trip\'s cash'**
  String get costFromCash;

  /// Under the switch "Paid from the trip's cash".
  ///
  /// In en, this message translates to:
  /// **'Comes off the cash that should be in hand'**
  String get costFromCashHelp;

  /// After a cost: it was not paid with the money of this trip.
  ///
  /// In en, this message translates to:
  /// **'not from the trip\'s cash'**
  String get costNotCash;

  /// A kind of cost.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get costOther;

  /// A kind of cost.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get costRepairs;

  /// Beside an amount, a heading, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get costs;

  /// A choice in a menu, and a title.
  ///
  /// In en, this message translates to:
  /// **'Costs and close'**
  String get costsAndClose;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save the cost'**
  String get costSave;

  /// No description provided for @costsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Diesel, toll, food and what the driver was given for this trip.'**
  String get costsEmpty;

  /// No description provided for @costsNone.
  ///
  /// In en, this message translates to:
  /// **'No costs were written.'**
  String get costsNone;

  /// A kind of cost: for the road.
  ///
  /// In en, this message translates to:
  /// **'Toll'**
  String get costToll;

  /// A heading, and a kind of cost.
  ///
  /// In en, this message translates to:
  /// **'Driver and conductor'**
  String get crew;

  /// Under a trip.
  ///
  /// In en, this message translates to:
  /// **'Driver {driver}, conductor {conductor}'**
  String crewBoth(String driver, String conductor);

  /// Under a trip, often after "Driver Ali, ".
  ///
  /// In en, this message translates to:
  /// **'conductor {name}'**
  String crewConductor(String name);

  /// Under a trip.
  ///
  /// In en, this message translates to:
  /// **'Driver {name}'**
  String crewDriver(String name);

  /// Under the heading "Driver and conductor".
  ///
  /// In en, this message translates to:
  /// **'Optional. They print on the passenger list.'**
  String get crewText;

  /// Shown when the mouse rests on an arrow.
  ///
  /// In en, this message translates to:
  /// **'Day after'**
  String get dayAfterTip;

  /// Shown when the mouse rests on an arrow.
  ///
  /// In en, this message translates to:
  /// **'Day before'**
  String get dayBefore;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'This day is over, so it is final.'**
  String get dayFinal;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'This day is over, so it is final.'**
  String get dayFinalOver;

  /// No description provided for @dayFinalText.
  ///
  /// In en, this message translates to:
  /// **'This day is over. Nothing in it can be changed.'**
  String get dayFinalText;

  /// Under the trips of a day. The date is the day of the trip.
  ///
  /// In en, this message translates to:
  /// **'{amount} given back to {name} for {date}'**
  String dayLaterBack(String amount, String name, String date);

  /// Under the trips of a day. The date is the day of the trip.
  ///
  /// In en, this message translates to:
  /// **'{amount} received from {name} for {date}'**
  String dayLaterIn(String amount, String name, String date);

  /// No description provided for @dayNone.
  ///
  /// In en, this message translates to:
  /// **'No bus ran on this day.'**
  String get dayNone;

  /// No description provided for @dayNoneOffered.
  ///
  /// In en, this message translates to:
  /// **'The timetable has no trip on this day. One can be added by hand.'**
  String get dayNoneOffered;

  /// No description provided for @dayNoneTimetable.
  ///
  /// In en, this message translates to:
  /// **'Add a trip by hand, or keep a timetable from the menu and each day offers its trips.'**
  String get dayNoneTimetable;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get dayNoTrips;

  /// A heading above trips of a day before that are not closed yet.
  ///
  /// In en, this message translates to:
  /// **'Still on the road'**
  String get dayStillOut;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 trip} other{{count} trips}}'**
  String dayTrips(int count);

  /// A question, before a bus or a route is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteTitle(String name);

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// The label of a name, and on a paper.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driver;

  /// A reminder on the phone. The first value names the route.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{trip}, today at {time}: 1 seat is reserved and not paid} other{{trip}, today at {time}: {count} seats are reserved and not paid}}'**
  String dueToday(String trip, String time, int count);

  /// A reminder on the phone. The first value names the route.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{trip}, tomorrow at {time}: 1 seat is reserved and not paid} other{{trip}, tomorrow at {time}: {count} seats are reserved and not paid}}'**
  String dueTomorrow(String trip, String time, int count);

  /// On the page Today. The first value names the route; the day is such as "Mon, 4 Jan".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{trip}, {day} at {time}: 1 seat is reserved and not paid} other{{trip}, {day} at {time}: {count} seats are reserved and not paid}}'**
  String dueOn(String trip, String day, String time, int count);

  /// A bus that leaves every day of the week.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// The label of an amount, the head of a column, and beside a sum: what one seat costs.
  ///
  /// In en, this message translates to:
  /// **'Fare'**
  String get fare;

  /// Beside a sum, and the head of a column: what the seats cost together.
  ///
  /// In en, this message translates to:
  /// **'Fares'**
  String get fares;

  /// Under a number such as "12/45".
  ///
  /// In en, this message translates to:
  /// **'seats booked'**
  String get figureBooked;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'collected'**
  String get figureCollected;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'costs'**
  String get figureCosts;

  /// Under an amount: what remains after the costs.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get figureLeft;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'to collect'**
  String get figureToCollect;

  /// Under the number of trips of a day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{trip} other{trips}}'**
  String figureTrips(int count);

  /// A mark on a day that is over: nothing in it can be changed.
  ///
  /// In en, this message translates to:
  /// **'Final'**
  String get finalMark;

  /// Under an empty field for a place.
  ///
  /// In en, this message translates to:
  /// **'Where from?'**
  String get fromMissing;

  /// From one place to another, such as "Lahore to Karachi".
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String fromTo(String from, String to);

  /// Read aloud for a bar that shows how full a trip is.
  ///
  /// In en, this message translates to:
  /// **'{booked} booked, {reserved} reserved, {free} available'**
  String fullSaid(int booked, int reserved, int free);

  /// Beside an amount, the label of an amount, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Given back'**
  String get givenBack;

  /// No description provided for @guideBus.
  ///
  /// In en, this message translates to:
  /// **'Type a name or number for the bus.'**
  String get guideBus;

  /// No description provided for @guideDay.
  ///
  /// In en, this message translates to:
  /// **'The day at a glance: seats booked, money collected and what is left after costs.'**
  String get guideDay;

  /// No description provided for @guideRoute.
  ///
  /// In en, this message translates to:
  /// **'Type where the bus goes from and to, and the usual fare for one seat.'**
  String get guideRoute;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to save the bus and its route.'**
  String get guideSave;

  /// No description provided for @guideSeats.
  ///
  /// In en, this message translates to:
  /// **'Type how many seats it has. They are drawn below by themselves.'**
  String get guideSeats;

  /// No description provided for @guideSell.
  ///
  /// In en, this message translates to:
  /// **'Press here to sell seats: add a trip, tap its green seats, and give the passenger a ticket.'**
  String get guideSell;

  /// No description provided for @guideSetup.
  ///
  /// In en, this message translates to:
  /// **'Press here to set up your buses.'**
  String get guideSetup;

  /// The label of a number of minutes.
  ///
  /// In en, this message translates to:
  /// **'Hold a reserved seat until'**
  String get holdUntil;

  /// After a number: completes "Hold a reserved seat until 30 minutes before the trip leaves".
  ///
  /// In en, this message translates to:
  /// **'minutes before the trip leaves'**
  String get holdUntilAfter;

  /// Under the number of minutes.
  ///
  /// In en, this message translates to:
  /// **'Then it is free again. Seats already reserved keep the time they were given.'**
  String get holdUntilHelp;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Sell the seats of your buses'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add a bus with its seats and a route with its fare. Then tap a seat on the bus, give the passenger a ticket, and see what each trip earned.'**
  String get homeEmptyText;

  /// Shown when the mouse rests on a button. Ctrl+I are keys and stay.
  ///
  /// In en, this message translates to:
  /// **'Choose seats and issue a ticket (Ctrl+I)'**
  String get homeIssueHelp;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'No trip on this day'**
  String get homeNoTrip;

  /// No description provided for @homeNoTripText.
  ///
  /// In en, this message translates to:
  /// **'Choose another day to see its buses.'**
  String get homeNoTripText;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'No trip on this day yet'**
  String get homeNoTripYet;

  /// No description provided for @homeNoTripYetText.
  ///
  /// In en, this message translates to:
  /// **'Add one, and its bus stands here with its seats.'**
  String get homeNoTripYetText;

  /// Shown when the mouse rests on a button. Ctrl+O are keys and stay.
  ///
  /// In en, this message translates to:
  /// **'Choose seats and hold them (Ctrl+O)'**
  String get homeReserveHelp;

  /// On a ticket, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Identity card'**
  String get identityCard;

  /// A heading and the label of a time.
  ///
  /// In en, this message translates to:
  /// **'Leaves at'**
  String get leavesAt;

  /// Beside an amount, and the head of a column: what remains after the costs.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// A choice: the lower beds of a sleeper bus.
  ///
  /// In en, this message translates to:
  /// **'Lower level'**
  String get levelLower;

  /// A choice: the upper beds of a sleeper bus.
  ///
  /// In en, this message translates to:
  /// **'Upper level'**
  String get levelUpper;

  /// Read aloud for a seat, after its number.
  ///
  /// In en, this message translates to:
  /// **'{look, select, free{available} reserved{reserved} other{booked}}'**
  String look(String look);

  /// Read aloud for a seat: its passenger is on the bus.
  ///
  /// In en, this message translates to:
  /// **'boarded'**
  String get lookBoarded;

  /// Read aloud for a seat, after its number.
  ///
  /// In en, this message translates to:
  /// **'chosen'**
  String get lookChosen;

  /// Read aloud for a seat, after its number.
  ///
  /// In en, this message translates to:
  /// **'booked twice'**
  String get lookTwice;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Buses and seats'**
  String get menuBuses;

  /// The head of a column, and on a ticket: a phone number.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// The label of a phone number.
  ///
  /// In en, this message translates to:
  /// **'Mobile (optional)'**
  String get mobileOptional;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'At most {amount}'**
  String moneyAtMost(String amount);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Give back'**
  String get moneyBack;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{amount} given back'**
  String moneyBackDone(String amount);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Give money back to {name}'**
  String moneyBackTo(String name);

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Fares, 1 seat} other{Fares, {count} seats}}'**
  String moneyFares(int count);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Give money back'**
  String get moneyGiveBack;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get moneyInFull;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get moneyReceive;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get moneyReceived;

  /// Beside an amount. The last one is a mobile wallet.
  ///
  /// In en, this message translates to:
  /// **'{method, select, cash{Received, cash} card{Received, card} bank{Received, bank transfer} other{Received, mobile wallet}}'**
  String moneyReceivedBy(String method);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{amount} received'**
  String moneyReceivedDone(String amount);

  /// Under an amount that is being received.
  ///
  /// In en, this message translates to:
  /// **'{name} has then paid in full'**
  String moneyThenPaid(String name);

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

  /// On a trip: how many seats can be booked.
  ///
  /// In en, this message translates to:
  /// **'{count} free'**
  String moveFree(int count);

  /// In place of a list of trips.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{No other trip on this day has a free seat.} other{No other trip on this day has {count} free seats.}}'**
  String moveNone(int count);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Move the ticket'**
  String get moveSave;

  /// Under the heading "Seats".
  ///
  /// In en, this message translates to:
  /// **'The same seats are kept where they are free. Tap a seat to change it.'**
  String get moveSeatsText;

  /// A choice, when a ticket moves to another trip: the seat now and the new one.
  ///
  /// In en, this message translates to:
  /// **'{seat} to {newSeat}'**
  String moveSeatTo(String seat, String newSeat);

  /// A choice, when a ticket moves to another trip: the new seat is not chosen yet.
  ///
  /// In en, this message translates to:
  /// **'{seat} to which seat?'**
  String moveSeatWhich(String seat);

  /// No description provided for @nameOrNumberMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a number or a name'**
  String get nameOrNumberMissing;

  /// A choice: how the seats are named.
  ///
  /// In en, this message translates to:
  /// **'1A, 1B'**
  String get namingLetters;

  /// A choice: how the seats are named.
  ///
  /// In en, this message translates to:
  /// **'1, 2, 3'**
  String get namingNumbers;

  /// On a ticket: what was written on it.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// The note of a line in a cash book: what a trip collected. The value names the trip, its time and its bus.
  ///
  /// In en, this message translates to:
  /// **'Bus Fare: {trip}'**
  String noteCollected(String trip);

  /// The note of a line in a cash book. The value names the trip, its time and its bus.
  ///
  /// In en, this message translates to:
  /// **'Bus Fare costs: {trip}'**
  String noteCosts(String trip);

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add this trip} other{Add these {count} trips}}'**
  String offeredAdd(int count);

  /// A heading above trips of the timetable that can be added to this day.
  ///
  /// In en, this message translates to:
  /// **'On the timetable'**
  String get offeredTitle;

  /// A choice in a menu, and a title.
  ///
  /// In en, this message translates to:
  /// **'Passengers who owe'**
  String get owing;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes'**
  String get owingNobody;

  /// Under a heading: how many tickets, and what they come to.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ticket, {amount}} other{{count} tickets, {amount}}}'**
  String owingUnder(int count, String amount);

  /// Beside an amount, and the head of a column: what was paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// A heading and the label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get paidNow;

  /// On a ticket, under the place where the bus arrives.
  ///
  /// In en, this message translates to:
  /// **'about {time}'**
  String paperAbout(String time);

  /// On a ticket.
  ///
  /// In en, this message translates to:
  /// **'Arrives about {time}'**
  String paperArrives(String time);

  /// On a passenger list.
  ///
  /// In en, this message translates to:
  /// **'{count} of {all} seats booked'**
  String paperCount(int count, int all);

  /// On a paper about a reservation.
  ///
  /// In en, this message translates to:
  /// **'Held until {time}. Pay before then to confirm it.'**
  String paperHeld(String time);

  /// At the top of a ticket.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, ticket{Ticket} reservation{Reservation, not confirmed} other{Cancelled ticket}}'**
  String paperKind(String kind);

  /// On a passenger list, beside the day and the time.
  ///
  /// In en, this message translates to:
  /// **'Leaves'**
  String get paperLeaves;

  /// The title of a paper.
  ///
  /// In en, this message translates to:
  /// **'Passenger list, {from} to {to}'**
  String paperList(String from, String to);

  /// The name of the file of a paper.
  ///
  /// In en, this message translates to:
  /// **'Passenger list {from} to {to} {date}'**
  String paperListFile(String from, String to, String date);

  /// At the top of each page of a paper after the first.
  ///
  /// In en, this message translates to:
  /// **'Passenger list, {from} to {to}, {time}'**
  String paperListPage(String from, String to, String time);

  /// The head of a column on a passenger list.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get paperName;

  /// A line of a ticket that is sent as a message.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat}: {from} to {to}, {fare}'**
  String paperSeat(String seat, String from, String to, String fare);

  /// A line of a ticket that is sent as a message. The last value is the passenger in this seat.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat}: {from} to {to}, {fare} ({name})'**
  String paperSeatNamed(String seat, String from, String to, String fare, String name);

  /// The title of a ticket and the name of its file. The value is the number of the ticket.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, ticket{Ticket {number}} reservation{Reservation, not confirmed {number}} other{Cancelled ticket {number}}}'**
  String paperTitle(String kind, String number);

  /// A heading, the label of a name, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Passenger'**
  String get passenger;

  /// A choice in a menu, and the title of a paper.
  ///
  /// In en, this message translates to:
  /// **'Passenger list'**
  String get passengerList;

  /// No description provided for @passengerMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the name of the passenger'**
  String get passengerMissing;

  /// Before a payment is deleted. The last one is a mobile wallet.
  ///
  /// In en, this message translates to:
  /// **'{method, select, cash{{amount} by cash on {date}. Only for one written by mistake.} card{{amount} by card on {date}. Only for one written by mistake.} bank{{amount} by bank transfer on {date}. Only for one written by mistake.} other{{amount} by mobile wallet on {date}. Only for one written by mistake.}}'**
  String paymentDeleteText(String method, String amount, String date);

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment?'**
  String get paymentDeleteTitle;

  /// On a ticket. The last one is a ticket that is not paid.
  ///
  /// In en, this message translates to:
  /// **'{pay, select, cancelled{Cancelled} reserved{Reserved} ranOut{Reservation ran out} paid{Paid} other{Not paid}}'**
  String payWord(String pay);

  /// At the end of a line about a ticket. The last one is a ticket that is not paid.
  ///
  /// In en, this message translates to:
  /// **'{pay, select, cancelled{cancelled} reserved{reserved} ranOut{reservation ran out} paid{paid} other{not paid}}'**
  String payWordInside(String pay);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// A short notice. The value is what the phone says, or nothing.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be opened. {why}'**
  String photoFailed(String why);

  /// A short notice. JPG and PNG are kinds of files and stay.
  ///
  /// In en, this message translates to:
  /// **'This picture cannot be read. Try a JPG or a PNG.'**
  String get photoUnreadable;

  /// Where a seat is, after its number.
  ///
  /// In en, this message translates to:
  /// **'aisle'**
  String get placeAisle;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Choose a seat'**
  String get placeChoose;

  /// The label of a place, and the head of a column: where a passenger gets on, or where a route starts.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get placeFrom;

  /// Where a seat is, after its number.
  ///
  /// In en, this message translates to:
  /// **'middle'**
  String get placeMiddle;

  /// A button: gives this passenger another seat.
  ///
  /// In en, this message translates to:
  /// **'Move {name}'**
  String placeMove(String name);

  /// Above the seats of a bus.
  ///
  /// In en, this message translates to:
  /// **'{name} had seat {seat}, which this bus does not have.'**
  String placeNoSeat(String name, String seat);

  /// A button: the passenger keeps the seat they have.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get placeStop;

  /// Above the seats of a bus.
  ///
  /// In en, this message translates to:
  /// **'Tap the new seat for {name}, now in seat {seat}.'**
  String placeTapSeat(String name, String seat);

  /// The label of a place, and the head of a column: where a passenger gets off, or where a route ends.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get placeTo;

  /// Where a seat is, after its number.
  ///
  /// In en, this message translates to:
  /// **'window'**
  String get placeWindow;

  /// The label of a number.
  ///
  /// In en, this message translates to:
  /// **'Number of seats'**
  String get planCount;

  /// Under the number of seats.
  ///
  /// In en, this message translates to:
  /// **'At most {count}. Typing a number lays the seats out afresh.'**
  String planCountHelp(int count);

  /// No description provided for @planCountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the number of seats'**
  String get planCountMissing;

  /// Above the choices Left and Right.
  ///
  /// In en, this message translates to:
  /// **'Door\'s side'**
  String get planDoorSide;

  /// Above the choices Left and Right.
  ///
  /// In en, this message translates to:
  /// **'Driver\'s side'**
  String get planDriverSide;

  /// No description provided for @planLater.
  ///
  /// In en, this message translates to:
  /// **'Seats can be renamed, taken out or put in later.'**
  String get planLater;

  /// Above choices such as "1A, 1B": how the seats are named.
  ///
  /// In en, this message translates to:
  /// **'Numbered'**
  String get planNaming;

  /// In place of a drawing of a bus.
  ///
  /// In en, this message translates to:
  /// **'No seats yet'**
  String get planNone;

  /// Under the drawing of a bus. The second value is such as "10 rows of 4 and a back row of 5".
  ///
  /// In en, this message translates to:
  /// **'{count} seats: {rows}'**
  String planSeats(int count, String rows);

  /// Above choices such as "2 and 2": how many seats are on each side of the aisle.
  ///
  /// In en, this message translates to:
  /// **'How they stand'**
  String get planStand;

  /// Above choices such as Sleeper: the kind of seats.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get planStyle;

  /// No description provided for @planTapSeat.
  ///
  /// In en, this message translates to:
  /// **'Tap a seat to rename it or take it out, or an empty place to put one in.'**
  String get planTapSeat;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A bus has at most {count} seats here.'**
  String planTooMany(int count);

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} is due back on this ticket.'**
  String refuseBack(String amount);

  /// No description provided for @refuseBoard.
  ///
  /// In en, this message translates to:
  /// **'Only a passenger with a ticket can be marked as boarded.'**
  String get refuseBoard;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat} is already booked for {name}.'**
  String refuseBooked(String seat, String name);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A bus needs a name or a number.'**
  String get refuseBusName;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A bus needs seats.'**
  String get refuseBusSeats;

  /// No description provided for @refuseClosed.
  ///
  /// In en, this message translates to:
  /// **'This trip is already closed.'**
  String get refuseClosed;

  /// No description provided for @refuseCloseEarly.
  ///
  /// In en, this message translates to:
  /// **'A trip can be closed from the day it leaves.'**
  String get refuseCloseEarly;

  /// No description provided for @refuseCostGone.
  ///
  /// In en, this message translates to:
  /// **'This cost is no longer here.'**
  String get refuseCostGone;

  /// No description provided for @refuseDayOver.
  ///
  /// In en, this message translates to:
  /// **'A trip can only be added for today or a day to come.'**
  String get refuseDayOver;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day.'**
  String get refuseDays;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{date} is over, so it is final. Nothing in it can be changed.'**
  String refuseFinal(String date);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, other{Seats are held until {minutes} minutes before the trip leaves, and that time has come. Issue the ticket instead.}}'**
  String refuseHoldLate(int minutes);

  /// No description provided for @refuseHoldMoney.
  ///
  /// In en, this message translates to:
  /// **'A reservation takes no money. Issue the ticket instead.'**
  String get refuseHoldMoney;

  /// No description provided for @refuseMoveLate.
  ///
  /// In en, this message translates to:
  /// **'That trip leaves too soon to hold a seat on it. Confirm the reservation first.'**
  String get refuseMoveLate;

  /// No description provided for @refuseNoAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount.'**
  String get refuseNoAmount;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Choose a bus.'**
  String get refuseNoBus;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Type the name of the passenger.'**
  String get refuseNoName;

  /// No description provided for @refuseNoSeat.
  ///
  /// In en, this message translates to:
  /// **'Choose a seat first.'**
  String get refuseNoSeat;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'This bus has no seat {name}.'**
  String refuseNoSuchSeat(String name);

  /// No description provided for @refuseNotYours.
  ///
  /// In en, this message translates to:
  /// **'Its lines are in a cash book you cannot change. The person who closed the trip can reopen it.'**
  String get refuseNotYours;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} is still to pay on this ticket.'**
  String refuseOwed(String amount);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} was paid on this ticket.'**
  String refusePaid(String amount);

  /// No description provided for @refusePaymentUsed.
  ///
  /// In en, this message translates to:
  /// **'Money was given back from this payment. Delete the money given back first.'**
  String get refusePaymentUsed;

  /// No description provided for @refuseReservationOff.
  ///
  /// In en, this message translates to:
  /// **'This reservation is cancelled.'**
  String get refuseReservationOff;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat} is already reserved for {name}.'**
  String refuseReserved(String seat, String name);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A route needs a from and a to.'**
  String get refuseRoutePlaces;

  /// No description provided for @refuseSameTrip.
  ///
  /// In en, this message translates to:
  /// **'The ticket is on this trip already.'**
  String get refuseSameTrip;

  /// No description provided for @refuseSeatEach.
  ///
  /// In en, this message translates to:
  /// **'Choose a seat for each passenger.'**
  String get refuseSeatEach;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat} is on this ticket already.'**
  String refuseSeatHere(String seat);

  /// No description provided for @refuseSeatTwice.
  ///
  /// In en, this message translates to:
  /// **'The same seat is chosen twice.'**
  String get refuseSeatTwice;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{date} is over, so it is final. The trip stays closed.'**
  String refuseStaysClosed(String date);

  /// No description provided for @refuseTicketCancelled.
  ///
  /// In en, this message translates to:
  /// **'This ticket is cancelled.'**
  String get refuseTicketCancelled;

  /// No description provided for @refuseTicketOff.
  ///
  /// In en, this message translates to:
  /// **'This ticket is already cancelled.'**
  String get refuseTicketOff;

  /// No description provided for @refuseTimeOver.
  ///
  /// In en, this message translates to:
  /// **'With this time the trip would already be over.'**
  String get refuseTimeOver;

  /// No description provided for @refuseTooMuch.
  ///
  /// In en, this message translates to:
  /// **'That is more than the ticket costs.'**
  String get refuseTooMuch;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A trip takes at most two days.'**
  String get refuseTripLong;

  /// No description provided for @refuseTripUsed.
  ///
  /// In en, this message translates to:
  /// **'This trip has tickets or costs. Cancel it instead.'**
  String get refuseTripUsed;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'The bus does not go from {from} to {to}.'**
  String refuseWay(String from, String to);

  /// A message to a passenger.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Hello {name}, a reminder from {company}: your seat {seats} is booked on the bus from {from} to {to}, {date}.} other{Hello {name}, a reminder from {company}: your seats {seats} are booked on the bus from {from} to {to}, {date}.}}'**
  String remindBooked(int count, String name, String company, String seats, String from, String to, String date);

  /// A message to a passenger: the bus.
  ///
  /// In en, this message translates to:
  /// **'It leaves {place} at {time}.'**
  String remindLeaves(String place, String time);

  /// A message to a passenger.
  ///
  /// In en, this message translates to:
  /// **'Still to pay: {amount}.'**
  String remindPay(String amount);

  /// A message to a passenger with a reservation.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Still to pay: {amount}, before {time} to keep the seat.} other{Still to pay: {amount}, before {time} to keep the seats.}}'**
  String remindPayBefore(int count, String amount, String time);

  /// A message to a passenger.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Hello {name}, a reminder from {company}: your seat {seats} is reserved on the bus from {from} to {to}, {date}.} other{Hello {name}, a reminder from {company}: your seats {seats} are reserved on the bus from {from} to {to}, {date}.}}'**
  String remindReserved(int count, String name, String company, String seats, String from, String to, String date);

  /// The subject of an email to a passenger.
  ///
  /// In en, this message translates to:
  /// **'Your bus on {date}'**
  String remindSubject(String date);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopen;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Trip reopened'**
  String get reopened;

  /// No description provided for @reopenText.
  ///
  /// In en, this message translates to:
  /// **'Its seats, money and costs can then be changed again.'**
  String get reopenText;

  /// No description provided for @reopenTextBook.
  ///
  /// In en, this message translates to:
  /// **'Its lines in the cash book are taken away. Closing it again writes them again.'**
  String get reopenTextBook;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Reopen this trip?'**
  String get reopenTitle;

  /// Above a table.
  ///
  /// In en, this message translates to:
  /// **'Fares after any discount'**
  String get reportAfterDiscount;

  /// Beside an amount, and the head of a column: money that came in before the day of the trip.
  ///
  /// In en, this message translates to:
  /// **'Collected ahead'**
  String get reportAhead;

  /// Above a table.
  ///
  /// In en, this message translates to:
  /// **'By bus'**
  String get reportByBus;

  /// Above a table.
  ///
  /// In en, this message translates to:
  /// **'By route'**
  String get reportByRoute;

  /// In a table. The value is the time and the route of a trip.
  ///
  /// In en, this message translates to:
  /// **'{trip} (cancelled)'**
  String reportCancelled(String trip);

  /// Beside a number.
  ///
  /// In en, this message translates to:
  /// **'Days with trips'**
  String get reportDays;

  /// The days a report is about: this one and all after it.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String reportFrom(String date);

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'From and to'**
  String get reportFromAndTo;

  /// The head of a column: how full the buses were, such as 80%.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get reportFull;

  /// Above a table.
  ///
  /// In en, this message translates to:
  /// **'Money on this day for a trip of another day, counted above'**
  String get reportLater;

  /// Beside the name of a place.
  ///
  /// In en, this message translates to:
  /// **'Most fares'**
  String get reportMostFares;

  /// No description provided for @reportNonePlanned.
  ///
  /// In en, this message translates to:
  /// **'No trips are planned after today.'**
  String get reportNonePlanned;

  /// No description provided for @reportNoSeat.
  ///
  /// In en, this message translates to:
  /// **'No seat is booked on this trip.'**
  String get reportNoSeat;

  /// The value is a period, such as "December 2026".
  ///
  /// In en, this message translates to:
  /// **'No seats booked in {period}.'**
  String reportNoSeatsIn(String period);

  /// The value is a period, such as "December 2026".
  ///
  /// In en, this message translates to:
  /// **'No trips in {period}.'**
  String reportNoTripsIn(String period);

  /// In place of a table.
  ///
  /// In en, this message translates to:
  /// **'No trips on {date}.'**
  String reportNoTripsOn(String date);

  /// Beside an amount: what is owed on tickets of days that are over.
  ///
  /// In en, this message translates to:
  /// **'Of days that are over'**
  String get reportOver;

  /// Beside a number: how many places passengers go to.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get reportPlaces;

  /// The head of a column: the part of all fares, such as 20%.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get reportShare;

  /// Beside a number.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get reportTickets;

  /// The head of a column: what a passenger still has to pay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get reportToPay;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Seats of a trip'**
  String get reportTripSeats;

  /// The days a report is about: all up to this one.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String reportUntil(String date);

  /// A button: cancels the reservation.
  ///
  /// In en, this message translates to:
  /// **'Cancel it'**
  String get reservationCancel;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Cancel this reservation?'**
  String get reservationCancelTitle;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservations;

  /// A button: shows the reservation as a paper.
  ///
  /// In en, this message translates to:
  /// **'Show, send or print it'**
  String get reservationShow;

  /// A title and a button: holds seats that are not paid yet.
  ///
  /// In en, this message translates to:
  /// **'Reserve'**
  String get reserve;

  /// The head of a column, beside a number, and a mark on a seat: held and not paid yet.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get reserved;

  /// A heading, the head of a column, and on a paper.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get route;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Add a route'**
  String get routeAdd;

  /// The stops on the way.
  ///
  /// In en, this message translates to:
  /// **'by {places}'**
  String routeBy(String places);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Change the route'**
  String get routeChange;

  /// No description provided for @routeDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Its times are taken out of the timetable. Trips already made keep their route and fares.'**
  String get routeDeleteText;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Usual fare for one seat, the whole way'**
  String get routeFare;

  /// The label of a number: how many hours the way takes.
  ///
  /// In en, this message translates to:
  /// **'Takes, hours'**
  String get routeHours;

  /// The label of a number, after "Takes, hours".
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get routeMinutes;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Fares for a part of the way'**
  String get routeParts;

  /// Under the heading "Fares for a part of the way".
  ///
  /// In en, this message translates to:
  /// **'Leave one empty and it is typed when the seat is booked.'**
  String get routePartsText;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'The same place is on this route twice.'**
  String get routePlaceTwice;

  /// A choice in a menu, and a title.
  ///
  /// In en, this message translates to:
  /// **'Routes and fares'**
  String get routesAndFares;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save the route'**
  String get routeSave;

  /// In place of a list.
  ///
  /// In en, this message translates to:
  /// **'No route yet. Add where a bus goes and its fare.'**
  String get routesEmpty;

  /// The label of a place on the way.
  ///
  /// In en, this message translates to:
  /// **'Stop {number}'**
  String routeStop(int number);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add a stop'**
  String get routeStopAdd;

  /// Shown when the mouse rests on an arrow: moves the stop up.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get routeStopEarlier;

  /// Shown when the mouse rests on a cross.
  ///
  /// In en, this message translates to:
  /// **'Take the stop out'**
  String get routeStopRemove;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Stops on the way'**
  String get routeStops;

  /// Under the heading "Stops on the way".
  ///
  /// In en, this message translates to:
  /// **'In the order the bus reaches them.'**
  String get routeStopsOrder;

  /// Under the heading "Stops on the way".
  ///
  /// In en, this message translates to:
  /// **'Optional. In the order the bus reaches them.'**
  String get routeStopsText;

  /// No description provided for @routeTakesHelp.
  ///
  /// In en, this message translates to:
  /// **'With the time it takes, a night bus stays open until the end of the day it arrives.'**
  String get routeTakesHelp;

  /// Part of a list, such as "10 rows of 4 and a back row of 5".
  ///
  /// In en, this message translates to:
  /// **'a back row of {count}'**
  String rowsBack(int count);

  /// The rows of a bus with two levels. The values are such as "10 rows of 3".
  ///
  /// In en, this message translates to:
  /// **'Lower: {lower}. Upper: {upper}'**
  String rowsLevels(String lower, String upper);

  /// Part of a list, such as "10 rows of 4 and a back row of 5".
  ///
  /// In en, this message translates to:
  /// **'{rows} rows of {count}'**
  String rowsMany(int rows, int count);

  /// About a level of a bus, such as "Lower: no seats".
  ///
  /// In en, this message translates to:
  /// **'no seats'**
  String get rowsNone;

  /// Part of a list, such as "a row of 2 and 10 rows of 4".
  ///
  /// In en, this message translates to:
  /// **'a row of {count}'**
  String rowsOne(int count);

  /// After a ticket was scanned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name} is already on the bus: seat {seats}.} other{{name} is already on the bus: seats {seats}.}}'**
  String scanAlready(int count, String name, String seats);

  /// After a ticket was scanned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Boarded: {name}, seat {seats}.} other{Boarded: {name}, seats {seats}.}}'**
  String scanBoarded(int count, String name, String seats);

  /// After a ticket was scanned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Boarded: {name}, seat {seats}. {amount} is still to pay.} other{Boarded: {name}, seats {seats}. {amount} is still to pay.}}'**
  String scanBoardedOwing(int count, String name, String seats, String amount);

  /// After a ticket was scanned. The first value is the number of the ticket.
  ///
  /// In en, this message translates to:
  /// **'{number} of {name} is cancelled.'**
  String scanCancelled(String number, String name);

  /// On the picture of the camera.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code of a ticket.'**
  String get scanHint;

  /// After a ticket was scanned. The first value is the number of the ticket.
  ///
  /// In en, this message translates to:
  /// **'Not for this trip. {number} of {name} is for {route}, {date} at {time}.'**
  String scanOther(String number, String name, String route, String date, String time);

  /// After a ticket was scanned.
  ///
  /// In en, this message translates to:
  /// **'{name} only has a reservation. Confirm it first.'**
  String scanReserved(String name);

  /// A title, and shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Scan tickets'**
  String get scanTickets;

  /// After a ticket was scanned.
  ///
  /// In en, this message translates to:
  /// **'No ticket of this account has the code {code}.'**
  String scanUnknown(String code);

  /// The head of a column: the number or name of a seat.
  ///
  /// In en, this message translates to:
  /// **'Seat'**
  String get seat;

  /// Shown when the mouse rests on a seat. The second value is such as "window".
  ///
  /// In en, this message translates to:
  /// **'Seat {seat}, {place}'**
  String seatAndPlace(String seat, String place);

  /// Shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Change seat'**
  String get seatChange;

  /// The value is the number or name of a seat.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat}'**
  String seatNamed(String seat);

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Number or name of the seat'**
  String get seatNameLabel;

  /// Under the name of a seat.
  ///
  /// In en, this message translates to:
  /// **'Another seat is called {name}'**
  String seatNameTaken(String name);

  /// No description provided for @seatNoneBooked.
  ///
  /// In en, this message translates to:
  /// **'No seat is booked yet.'**
  String get seatNoneBooked;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{name} now has seat {seat}'**
  String seatNowWith(String name, String seat);

  /// Read aloud for an empty place in the drawing of a bus.
  ///
  /// In en, this message translates to:
  /// **'Empty place, put a seat in'**
  String get seatPutIn;

  /// A heading, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Seats'**
  String get seats;

  /// Read aloud for a seat. The second value is such as "window", the last such as "available".
  ///
  /// In en, this message translates to:
  /// **'Seat {seat}, {place}, {look}'**
  String seatSaid(String seat, String place, String look);

  /// Read aloud for a seat, after its number. The value is the passenger who had it.
  ///
  /// In en, this message translates to:
  /// **'available, the reservation of {name} ran out'**
  String seatSaidRanOut(String name);

  /// Beside a number, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Seats booked'**
  String get seatsBooked;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat} other{{count} seats}}'**
  String seatsCount(int count);

  /// A short notice: another device has booked what was chosen here.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Seat {seats} was just taken.} other{Seats {seats} was just taken.}}'**
  String seatsJustTaken(int count, String seats);

  /// The seats of a ticket, such as "Seats 1, 2".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Seat {seats}} other{Seats {seats}}}'**
  String seatsNamed(int count, String seats);

  /// Under a title: the passenger and the seats of a ticket.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name}, seat {seats}} other{{name}, seats {seats}}}'**
  String seatsNamedInside(int count, String name, String seats);

  /// How many seats are booked, of all there are.
  ///
  /// In en, this message translates to:
  /// **'{count} of {all}'**
  String seatsOf(int count, int all);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat} is taken.'**
  String seatTaken(String seat);

  /// A button: the bus does not have this seat.
  ///
  /// In en, this message translates to:
  /// **'Take it out'**
  String get seatTakeOut;

  /// Shown when the mouse rests on a seat: its passenger.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat}, {name}'**
  String seatTip(String seat, String name);

  /// Shown when the mouse rests on a seat: its passenger, who is on the bus.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat}, {name}, boarded'**
  String seatTipBoarded(String seat, String name);

  /// Shown when the mouse rests on a seat. The second value is the passenger who had it.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat}, available\nReservation ran out: {name}'**
  String seatTipRanOut(String seat, String name);

  /// Shown when the mouse rests on a seat that is booked.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}, {fare}'**
  String seatTipWay(String from, String to, String fare);

  /// Above the seats of a bus.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat} is booked twice: {names}. Give one of them another seat, or cancel one.'**
  String seatTwiceText(String seat, String names);

  /// A title above the passengers who have it.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat} is booked twice'**
  String seatTwiceTitle(String seat);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'First bus'**
  String get setupBus;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Usual fare for one seat'**
  String get setupFare;

  /// Under the usual fare.
  ///
  /// In en, this message translates to:
  /// **'Stops on the way and their fares can be added later.'**
  String get setupFareHelp;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Fill in what is marked in red.'**
  String get setupIncomplete;

  /// A heading: the time of day.
  ///
  /// In en, this message translates to:
  /// **'It leaves at'**
  String get setupLeaves;

  /// Under the heading "It leaves at".
  ///
  /// In en, this message translates to:
  /// **'Optional. With a time, its trips are offered on each of these days.'**
  String get setupLeavesText;

  /// Shown when the mouse rests on a cross.
  ///
  /// In en, this message translates to:
  /// **'No fixed time'**
  String get setupNoTime;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'First route'**
  String get setupRoute;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save and start'**
  String get setupSave;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Choose the time'**
  String get setupTime;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Set up the buses'**
  String get setupTitle;

  /// At the end of a line about a seat: who sits in it.
  ///
  /// In en, this message translates to:
  /// **'{sex, select, man{man} other{woman}}'**
  String sexInside(String sex);

  /// A choice: who sits in a seat.
  ///
  /// In en, this message translates to:
  /// **'Man'**
  String get sexMan;

  /// A choice: who sits in a seat.
  ///
  /// In en, this message translates to:
  /// **'Woman'**
  String get sexWoman;

  /// A choice: the side of the bus.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get sideLeft;

  /// A choice: the side of the bus.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get sideRight;

  /// A choice: how many seats are on each side of the aisle.
  ///
  /// In en, this message translates to:
  /// **'1 and 1'**
  String get standOneOne;

  /// A choice: how many seats are on each side of the aisle.
  ///
  /// In en, this message translates to:
  /// **'2 and 1'**
  String get standTwoOne;

  /// A choice: how many seats are on each side of the aisle.
  ///
  /// In en, this message translates to:
  /// **'2 and 2'**
  String get standTwoTwo;

  /// A choice: the seats stand as in a van.
  ///
  /// In en, this message translates to:
  /// **'Van'**
  String get standVan;

  /// On a ticket that is cancelled: this much was not given back.
  ///
  /// In en, this message translates to:
  /// **'{amount} kept'**
  String statusKept(String amount);

  /// On a ticket: this much is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String statusLeft(String amount);

  /// A mark on a ticket: its seats were not paid in time and are free again.
  ///
  /// In en, this message translates to:
  /// **'Reservation ran out'**
  String get statusRanOut;

  /// A mark on a ticket: its seats are held until then.
  ///
  /// In en, this message translates to:
  /// **'Reserved until {time}'**
  String statusReservedUntil(String time);

  /// Under the amount paid: what is still owed after it.
  ///
  /// In en, this message translates to:
  /// **'{amount} stays to pay'**
  String staysToPay(String amount);

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Still to collect'**
  String get stillToCollect;

  /// Beside an amount, and a heading.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get stillToPay;

  /// A choice: the kind of seats, wider ones.
  ///
  /// In en, this message translates to:
  /// **'Executive'**
  String get styleExecutive;

  /// A choice: the kind of seats, which are beds.
  ///
  /// In en, this message translates to:
  /// **'Sleeper'**
  String get styleSleeper;

  /// A choice: the kind of seats.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get styleStandard;

  /// How long the way takes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String takesBoth(int hours, int minutes);

  /// How long the way takes: hours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String takesHours(int count);

  /// How long the way takes: minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String takesMinutes(int count);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get ticket;

  /// Beside an amount on a ticket. The last one is a mobile wallet.
  ///
  /// In en, this message translates to:
  /// **'{method, select, cash{Given back {date}, cash} card{Given back {date}, card} bank{Given back {date}, bank transfer} other{Given back {date}, mobile wallet}}'**
  String ticketBackOn(String method, String date);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Cancel the ticket'**
  String get ticketCancel;

  /// Under the amount given back.
  ///
  /// In en, this message translates to:
  /// **'All of what was paid'**
  String get ticketCancelAll;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Money given back'**
  String get ticketCancelBack;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Cancelled. Seat {seats} can be booked again.} other{Cancelled. Seats {seats} can be booked again.}}'**
  String ticketCancelDone(int count, String seats);

  /// Under the amount given back.
  ///
  /// In en, this message translates to:
  /// **'{kept} of {paid} is kept, as income'**
  String ticketCancelKept(String kept, String paid);

  /// A mark on a ticket, and a short notice.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get ticketCancelled;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Cancel the ticket of {name}'**
  String ticketCancelOf(String name);

  /// Before a ticket is cancelled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Seat {seats} can then be booked by someone else.} other{Seats {seats} can then be booked by someone else.}}'**
  String ticketCancelText(int count, String seats);

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Cancel this ticket?'**
  String get ticketCancelTitle;

  /// On a ticket: the last digits of the identity card.
  ///
  /// In en, this message translates to:
  /// **'card ends in {digits}'**
  String ticketCard(String digits);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Change the ticket'**
  String get ticketChange;

  /// A button: a reservation becomes a ticket.
  ///
  /// In en, this message translates to:
  /// **'Confirm and issue'**
  String get ticketConfirm;

  /// A title: a reservation becomes a ticket.
  ///
  /// In en, this message translates to:
  /// **'Confirm and issue the ticket'**
  String get ticketConfirmTitle;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'At the foot of a ticket'**
  String get ticketFoot;

  /// An example, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Be at the stand 30 minutes before'**
  String get ticketFootHint;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'A line for every passenger'**
  String get ticketFootLine;

  /// No description provided for @ticketGone.
  ///
  /// In en, this message translates to:
  /// **'This ticket is no longer here.'**
  String get ticketGone;

  /// A title and a button: sells the chosen seats.
  ///
  /// In en, this message translates to:
  /// **'Issue ticket'**
  String get ticketIssue;

  /// Beside an amount, on a ticket that is cancelled.
  ///
  /// In en, this message translates to:
  /// **'Kept, as income'**
  String get ticketKept;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Move to another trip'**
  String get ticketMove;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Moved to {date}, {time}'**
  String ticketMoved(String date, String time);

  /// Beside an amount on a ticket. The last one is a mobile wallet.
  ///
  /// In en, this message translates to:
  /// **'{method, select, cash{Paid {date}, cash} card{Paid {date}, card} bank{Paid {date}, bank transfer} other{Paid {date}, mobile wallet}}'**
  String ticketPaidOn(String method, String date);

  /// A button: sends a reminder.
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get ticketRemind;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save the ticket'**
  String get ticketSave;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Show, send or print the ticket'**
  String get ticketShow;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'At the top of a ticket'**
  String get ticketTop;

  /// A title and a button: a trip that runs by itself.
  ///
  /// In en, this message translates to:
  /// **'Add a time'**
  String get timeAdd;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Change the time'**
  String get timeChange;

  /// A heading above the days of the week.
  ///
  /// In en, this message translates to:
  /// **'On these days'**
  String get timeDays;

  /// No description provided for @timeKept.
  ///
  /// In en, this message translates to:
  /// **'Trips already added keep the time and the bus they have.'**
  String get timeKept;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save the time'**
  String get timeSave;

  /// In place of a list.
  ///
  /// In en, this message translates to:
  /// **'No times yet. Add the trips that run by themselves, and each day offers them with one tap.'**
  String get timesEmpty;

  /// A choice in a menu, and a title: the trips that run by themselves.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get timetable;

  /// Beside an amount, and the head of a column: the money that is still to come in.
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get toCollect;

  /// Beside an amount, and a heading: money that the passenger should get back.
  ///
  /// In en, this message translates to:
  /// **'To give back'**
  String get toGiveBack;

  /// Under an empty field for a place.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get toMissing;

  /// A title, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get trip;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Add a trip'**
  String get tripAdd;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add the trip'**
  String get tripAddSave;

  /// No description provided for @tripBusChanged.
  ///
  /// In en, this message translates to:
  /// **'Passengers keep the seats that this bus has too. The others are listed on the trip, to be placed by hand.'**
  String get tripBusChanged;

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{bus}, {count} seats}}'**
  String tripBusSeats(String bus, int count);

  /// A button, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Cancel the trip'**
  String get tripCancel;

  /// A mark on a trip.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tripCancelled;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'This trip is cancelled.'**
  String get tripCancelledNotice;

  /// No description provided for @tripCancelNobody.
  ///
  /// In en, this message translates to:
  /// **'No seat on it can be booked then.'**
  String get tripCancelNobody;

  /// Before a trip is cancelled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its ticket is listed then, each to be moved to another trip or given the money back.} other{Its {count} tickets are listed then, each to be moved to another trip or given the money back.}}'**
  String tripCancelText(int count);

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Cancel this trip?'**
  String get tripCancelTitle;

  /// A choice in a menu, and a title.
  ///
  /// In en, this message translates to:
  /// **'Change the trip'**
  String get tripChange;

  /// A title and a button: the money of the trip is counted and ready.
  ///
  /// In en, this message translates to:
  /// **'Close the trip'**
  String get tripClose;

  /// A mark on a trip: its money is counted and ready.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get tripClosed;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Trip closed'**
  String get tripClosedDone;

  /// A short notice. "Reopen" is the button tripReopen.
  ///
  /// In en, this message translates to:
  /// **'This trip is closed. Reopen it first.'**
  String get tripClosedNotice;

  /// On a button that does nothing yet: the trip can be closed on that day.
  ///
  /// In en, this message translates to:
  /// **'Close it from {date}'**
  String tripCloseFrom(String date);

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Delete the trip'**
  String get tripDelete;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Trip deleted'**
  String get tripDeleted;

  /// No description provided for @tripDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Nothing was written on it, so nothing else is lost.'**
  String get tripDeleteText;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Delete this trip?'**
  String get tripDeleteTitle;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Fares of this trip'**
  String get tripFares;

  /// Under the heading "Fares of this trip".
  ///
  /// In en, this message translates to:
  /// **'A new fare never changes a seat already booked.'**
  String get tripFaresText;

  /// No description provided for @tripGone.
  ///
  /// In en, this message translates to:
  /// **'This trip is no longer here.'**
  String get tripGone;

  /// No description provided for @tripGoneText.
  ///
  /// In en, this message translates to:
  /// **'It was deleted.'**
  String get tripGoneText;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'This trip is no longer here'**
  String get tripGoneTitle;

  /// A mark on a trip: the bus has gone.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get tripLeft;

  /// A choice in a menu: the bus has gone.
  ///
  /// In en, this message translates to:
  /// **'Mark as left'**
  String get tripMarkLeft;

  /// A choice in a menu: the bus has not gone yet.
  ///
  /// In en, this message translates to:
  /// **'Mark as not left'**
  String get tripMarkNotLeft;

  /// Shown when the mouse rests on a button with a menu.
  ///
  /// In en, this message translates to:
  /// **'This trip'**
  String get tripMenu;

  /// A choice in a menu, a title and a button.
  ///
  /// In en, this message translates to:
  /// **'Money of the trip'**
  String get tripMoney;

  /// A mark on a trip: its seats can be booked.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tripOpen;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Reopen the trip'**
  String get tripReopen;

  /// After a text such as "12 of 45": how many seats are held and not paid.
  ///
  /// In en, this message translates to:
  /// **'{count} reserved'**
  String tripReserved(int count);

  /// A choice in a menu: the trip is not cancelled any more.
  ///
  /// In en, this message translates to:
  /// **'Run it after all'**
  String get tripRunAgain;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'The trip runs again'**
  String get tripRunsAgain;

  /// Above a table, beside a number, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get trips;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save the trip'**
  String get tripSave;

  /// Under a trip. The second value is what remains after the costs.
  ///
  /// In en, this message translates to:
  /// **'{collected} collected, {left} left'**
  String tripSums(String collected, String left);

  /// The first value is such as "5 h 30 min", the second a time of day.
  ///
  /// In en, this message translates to:
  /// **'Takes {time}, arrives about {clock}.'**
  String tripTakes(String time, String clock);

  /// On a trip: this many passengers have no seat on its bus.
  ///
  /// In en, this message translates to:
  /// **'{count} to be placed'**
  String tripToPlace(int count);

  /// On a trip that is cancelled: this many tickets are not moved or paid back yet.
  ///
  /// In en, this message translates to:
  /// **'{count} to settle'**
  String tripToSettle(int count);

  /// A heading above a day and a time.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get tripWhen;

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Usual fare'**
  String get usualFare;

  /// Before a trip is closed: what goes into the cash book.
  ///
  /// In en, this message translates to:
  /// **'Writes a Cash In line of {collected} and a Cash Out line of {costs}.'**
  String writesBoth(String collected, String costs);

  /// Before a trip is closed: what goes into the cash book.
  ///
  /// In en, this message translates to:
  /// **'Writes a Cash In line of {amount}.'**
  String writesIn(String amount);

  /// Before a trip is closed: what goes into the cash book.
  ///
  /// In en, this message translates to:
  /// **'Writes a Cash Out line of {amount}.'**
  String writesOut(String amount);

  /// After "Writes a Cash In line of ... and a Cash Out line of ...": the two lines.
  ///
  /// In en, this message translates to:
  /// **'Reopening the trip takes them away.'**
  String get writesUndoBoth;

  /// After "Writes a Cash In line of ...": the one line.
  ///
  /// In en, this message translates to:
  /// **'Reopening the trip takes it away.'**
  String get writesUndoOne;
}

class _BusTextsDelegate extends LocalizationsDelegate<BusTexts> {
  const _BusTextsDelegate();

  @override
  Future<BusTexts> load(Locale locale) {
    return SynchronousFuture<BusTexts>(lookupBusTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_BusTextsDelegate old) => false;
}

BusTexts lookupBusTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return BusTextsEn();
  }

  throw FlutterError(
    'BusTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
