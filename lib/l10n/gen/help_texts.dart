import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'help_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of HelpTexts
/// returned by `HelpTexts.of(context)`.
///
/// Applications need to include `HelpTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/help_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: HelpTexts.localizationsDelegates,
///   supportedLocales: HelpTexts.supportedLocales,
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
/// be consistent with the languages listed in the HelpTexts.supportedLocales
/// property.
abstract class HelpTexts {
  HelpTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static HelpTexts of(BuildContext context) {
    return Localizations.of<HelpTexts>(context, HelpTexts)!;
  }

  static const LocalizationsDelegate<HelpTexts> delegate = _HelpTextsDelegate();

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

  /// No description provided for @accountsEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap Edit in that list to rename, share or delete an account.'**
  String get accountsEdit;

  /// No description provided for @accountsOrder.
  ///
  /// In en, this message translates to:
  /// **'Open Accounts from the menu to reorder them by dragging.'**
  String get accountsOrder;

  /// No description provided for @accountsSwitch.
  ///
  /// In en, this message translates to:
  /// **'Tap the account name at the top of the main screen to switch, search or add accounts.'**
  String get accountsSwitch;

  /// No description provided for @accountsWhat.
  ///
  /// In en, this message translates to:
  /// **'An account is a separate book, such as Home Expenses or Construction.'**
  String get accountsWhat;

  /// No description provided for @answerAccount.
  ///
  /// In en, this message translates to:
  /// **'While signed in, open Settings and choose Delete account, or tap your name at the bottom of the menu. Your account, books and the Google details Cash Flow holds are removed from the cloud and this device for good.'**
  String get answerAccount;

  /// No description provided for @answerBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Cash In minus Total Cash Out for the period you are looking at. Each entry also shows the account balance just after it.'**
  String get answerBalance;

  /// The value is a whole sentence about what the app counts.
  ///
  /// In en, this message translates to:
  /// **'On this device, in a private database. Your entries are not sent anywhere until you sign in with Google. {usage}'**
  String answerData(String usage);

  /// No description provided for @answerDeleted.
  ///
  /// In en, this message translates to:
  /// **'Tap Undo on the bar that shows right after. Later, tap the three dots at the top of the cash book and choose Recently deleted: an entry stays there for 30 days, and Put back returns it just as it was.'**
  String get answerDeleted;

  /// No description provided for @answerTwo.
  ///
  /// In en, this message translates to:
  /// **'Yes, once cloud sync is on. Share the account by their Gmail address or a QR code and choose whether they can edit or only view. They accept the invitation, then see every entry and change.'**
  String get answerTwo;

  /// A choice: arrows on the screen lead through a first entry.
  ///
  /// In en, this message translates to:
  /// **'Show me around'**
  String get around;

  /// No description provided for @aroundFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open it. Check the connection and try again.'**
  String get aroundFailed;

  /// Under "Show me around". The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'Leads you through a first entry in {account}'**
  String aroundText(String account);

  /// No description provided for @askAccount.
  ///
  /// In en, this message translates to:
  /// **'How do I delete my account?'**
  String get askAccount;

  /// No description provided for @askBalance.
  ///
  /// In en, this message translates to:
  /// **'What does the balance at the bottom mean?'**
  String get askBalance;

  /// No description provided for @askData.
  ///
  /// In en, this message translates to:
  /// **'Where is my data stored?'**
  String get askData;

  /// No description provided for @askDeleted.
  ///
  /// In en, this message translates to:
  /// **'I deleted an entry by mistake.'**
  String get askDeleted;

  /// No description provided for @askTwo.
  ///
  /// In en, this message translates to:
  /// **'Can two people use the same account?'**
  String get askTwo;

  /// No description provided for @backupBack.
  ///
  /// In en, this message translates to:
  /// **'An account that was changed since goes back to the backup. A copy of everything is kept first, under Automatic backups, and Undo is there for a few seconds.'**
  String get backupBack;

  /// No description provided for @backupCopy.
  ///
  /// In en, this message translates to:
  /// **'Those copies are lost with the device, so keep one outside it: Send a backup to myself passes everything as one file to another app, and Export backup saves it where you choose.'**
  String get backupCopy;

  /// No description provided for @backupDaily.
  ///
  /// In en, this message translates to:
  /// **'The app makes a backup by itself, once a day when something has changed, and keeps the newest 7. Backup and restore in the menu lists them.'**
  String get backupDaily;

  /// No description provided for @backupPhone.
  ///
  /// In en, this message translates to:
  /// **'On a new phone, sign in with Google and your books come by themselves. Without that, open Backup and restore there, Restore from file. Anyone who has the file can read your books.'**
  String get backupPhone;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore shows each account in the backup beside the one you have now, and you choose which to put back. The others stay as they are.'**
  String get backupRestore;

  /// A topic of the guide.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// No description provided for @billsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add asks which one. A bill takes a name, the amount (fixed, or Varies for bills like electricity), how often it repeats (weekly, monthly, every few months, yearly or once) and the day it is due. A thing to do takes what it is, its kind and, if you know it, the amount and the day. More has the person, the time, steps, Repeat, Important, the reminder and a note.'**
  String get billsAdd;

  /// No description provided for @billsAfford.
  ///
  /// In en, this message translates to:
  /// **'Can I afford it takes what is in a cash book you choose, adds what is to collect, and takes away what is to buy and pay and the bills that fall due up to the day you choose. It only reads the cash book.'**
  String get billsAfford;

  /// No description provided for @billsDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done is for the chosen one, on a phone the first that is due. For a bill it records a payment and moves the due day on by one. For a thing to do it asks what it really came to. The circle beside a thing to do does the same.'**
  String get billsDone;

  /// No description provided for @billsEarly.
  ///
  /// In en, this message translates to:
  /// **'A bill can be paid early, or one time skipped without paying. Tap any payment in its history to undo it. Pause a bill to stop it for a while, or End it when it is over. Both keep its history, and Start again picks it up from today.'**
  String get billsEarly;

  /// No description provided for @billsLastDay.
  ///
  /// In en, this message translates to:
  /// **'A bill due on the 31st falls on the last day of shorter months. Changing the amount or the day applies from the next due day; past payments keep theirs. A bill that varies counts the average of its last three payments.'**
  String get billsLastDay;

  /// No description provided for @billsLater.
  ///
  /// In en, this message translates to:
  /// **'Later puts a thing to do off to this evening, tomorrow, next week or another day in one tap. Drop it is for something that will not be done: it leaves the totals and stays under Done and paid. Other is for something that is not money of yours; it is in no total.'**
  String get billsLater;

  /// No description provided for @billsList.
  ///
  /// In en, this message translates to:
  /// **'The list goes by day: Late, Today, This week, Later and Some day, bills and things to do together. The chips show only one kind or one person, Search finds a word, and Done and paid shows what is over, month by month.'**
  String get billsList;

  /// No description provided for @billsMonth.
  ///
  /// In en, this message translates to:
  /// **'The month view shows the days of both: beside the list on a computer, under the calendar button on a phone. Tap a day to see only what falls on it.'**
  String get billsMonth;

  /// No description provided for @billsRecord.
  ///
  /// In en, this message translates to:
  /// **'Tick Also record to write it in a cash book too, as an ordinary line: Cash Out for a bill, Buy and Pay, Cash In for Collect. Undo takes that line away again.'**
  String get billsRecord;

  /// No description provided for @billsRemind.
  ///
  /// In en, this message translates to:
  /// **'Send a reminder writes the person of a Collect what is to be collected and when, for WhatsApp, a text or email. Cash Flow sends nothing itself. Share the account to keep one list together: when someone else finishes something, the app tells you the next time it syncs.'**
  String get billsRemind;

  /// No description provided for @billsReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has This month, what is due, paid and done; Cost per year, what each bill costs in a year; Coming up, month by month; and Planned and real, what each finished thing cost against the plan.'**
  String get billsReports;

  /// No description provided for @billsSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps break a thing to do up, such as clothes and shoes for Eid shopping. Each has its own tick, and when steps have amounts, their total is the amount. Part of it is for money that comes or goes in parts; it finishes by itself when nothing is left.'**
  String get billsSteps;

  /// No description provided for @billsTotals.
  ///
  /// In en, this message translates to:
  /// **'At the top is what there is to pay (bills due this month and things to pay), to buy and to collect. What is late to be paid is under Overdue and not counted twice. Then what was paid this month, and what your bills cost a month and a year.'**
  String get billsTotals;

  /// No description provided for @billsWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Bills, To-do and Subscriptions, keeps two kinds of thing in one list: bills that come again and again, such as electricity, rent, school fees or apps, and things to do, which is what you plan to buy, must collect or have to pay. For something you save for use a Savings Goal, for money lent or borrowed a Debt Tracker, and for the monthly shopping Grocery and Ration.'**
  String get billsWhat;

  /// No description provided for @bookingsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking frees the dates. Give the advance back, or keep all or part of it; what is kept counts as income.'**
  String get bookingsCancel;

  /// A step of the help topic of Bookings and Rentals, about the tick for the security deposit.
  ///
  /// In en, this message translates to:
  /// **'A security deposit has a tick of its own in Receive payment. It is written as a Cash In line and, when it is given back, as a Cash Out line, so that the cash book agrees with the cash in hand. It is still not counted as income in the reports of the account.'**
  String get bookingsDeposit;

  /// No description provided for @bookingsFree.
  ///
  /// In en, this message translates to:
  /// **'You can never book more than is free on those dates: the form says how many are free and offers to book those. If two phones book the last ones while offline, both bookings stay and both are marked Overbooked until one is changed or cancelled.'**
  String get bookingsFree;

  /// No description provided for @bookingsNew.
  ///
  /// In en, this message translates to:
  /// **'New booking takes the customer, the dates (with times when it is by the hour), the place, the things and how many of each, extra charges such as transport, and a discount. The rate on a booking can be changed for that booking only.'**
  String get bookingsNew;

  /// No description provided for @bookingsPapers.
  ///
  /// In en, this message translates to:
  /// **'Every booking has a booking slip, and once returned a final bill, to print, open as a PDF or send. Send a reminder writes the customer a message with what is owed.'**
  String get bookingsPapers;

  /// No description provided for @bookingsPay.
  ///
  /// In en, this message translates to:
  /// **'Receive payment takes an advance, more later, or the balance, and a security deposit apart from it. Each gets a receipt to print, open as a PDF or send. Tick Also record as Cash In to write the payment in a cash book too.'**
  String get bookingsPay;

  /// No description provided for @bookingsRemind.
  ///
  /// In en, this message translates to:
  /// **'You are reminded the day before a booking starts, on the day things are due back and while they are not, and while a balance is unpaid after the return.'**
  String get bookingsRemind;

  /// No description provided for @bookingsReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Bookings, month by month, Use, how much each thing was booked, Dues, the customers who owe and since when, and Deposits, held now and given back or kept.'**
  String get bookingsReports;

  /// No description provided for @bookingsReturn.
  ///
  /// In en, this message translates to:
  /// **'Hand over marks the things as out. Returned asks when they came back: a late return is charged at the booking\'s rate, damage or missing things can be charged, and the deposit is given back less what is still owed. A deposit is never counted as income unless it is kept.'**
  String get bookingsReturn;

  /// No description provided for @bookingsScreen.
  ///
  /// In en, this message translates to:
  /// **'The main screen shows today: what goes out, what comes back and what is still to collect, then the bookings coming up. The calendar shows booked days and red days where something is overbooked. On a wide screen the calendar is on the left and the chosen day and booking on the right.'**
  String get bookingsScreen;

  /// No description provided for @bookingsThings.
  ///
  /// In en, this message translates to:
  /// **'Things you hire out, in the three dot menu, takes each thing: its name, how it is charged (per day, per hour or a fixed price per booking), the rate, how many you have and a security deposit if you take one.'**
  String get bookingsThings;

  /// No description provided for @bookingsWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Bookings and Rentals, keeps what you hire out by date, such as a hall, tents, chairs, a generator or a car, and who has it when. A tenant who stays and pays every month belongs in Rent and Tenants instead. A bus hired out whole for a day belongs here; to sell its seats one by one, use Bus Fare.'**
  String get bookingsWhat;

  /// No description provided for @busChange.
  ///
  /// In en, this message translates to:
  /// **'Tap a red seat for its ticket: receive a payment, change the seat, move it to another trip, mark the passenger boarded, or cancel it and give the money back in whole or in part. What is kept is income. If two phones sell the same seat while offline, it shows Booked twice until one passenger is moved.'**
  String get busChange;

  /// No description provided for @busCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs and close keeps the diesel, toll, driver, food and other costs of a trip, and shows what it collected, what is left and the cash that should be in hand. Tick Also record in a cash book when closing to write one Cash In and one Cash Out line. Passenger list is for the driver, with each name and identity card.'**
  String get busCosts;

  /// No description provided for @busDays.
  ///
  /// In en, this message translates to:
  /// **'Today and any day to come can be booked. A day that is over is final: it can be seen and printed, and nobody can change it. A night bus stays open until the end of the day it arrives. A balance still owed can be received later, on the day it comes.'**
  String get busDays;

  /// No description provided for @busIssue.
  ///
  /// In en, this message translates to:
  /// **'Tap one green seat or several, then Issue ticket. Give the passenger\'s name; the mobile number, identity card and email are optional. Each seat has its own from, to and fare. Take the money in full, in part or not at all.'**
  String get busIssue;

  /// No description provided for @busRemind.
  ///
  /// In en, this message translates to:
  /// **'You are reminded on the day of a trip that has seats reserved and not paid. Send a reminder writes the passenger their seat, the day, the time and what is still to pay.'**
  String get busRemind;

  /// No description provided for @busReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Day, Destinations, By month, Routes and buses, Coming days and Dues.'**
  String get busReports;

  /// No description provided for @busReserve.
  ///
  /// In en, this message translates to:
  /// **'Reserve holds the seats until 30 minutes before the trip leaves; Company and ticket changes the minutes. A reservation takes no money: Confirm issues the ticket. When its time runs out the seat is free again.'**
  String get busReserve;

  /// No description provided for @busRoutes.
  ///
  /// In en, this message translates to:
  /// **'Routes and fares takes where a bus goes, its stops, how long it takes, the usual fare, and a fare for a part of the way. Timetable takes the trips that run by themselves, and each day then offers them with one tap.'**
  String get busRoutes;

  /// No description provided for @busScan.
  ///
  /// In en, this message translates to:
  /// **'Scan tickets on a trip reads the code on a ticket with the camera and marks its passengers boarded. A ticket of another trip is refused, and the app says which one it is for.'**
  String get busScan;

  /// No description provided for @busSeats.
  ///
  /// In en, this message translates to:
  /// **'On the bus a green seat is free, an orange one is chosen or reserved, and a red one is booked. A clock marks a reserved seat, and a tick a passenger who is on the bus. Touch and hold a seat, or point at it, to see who has it.'**
  String get busSeats;

  /// No description provided for @busStart.
  ///
  /// In en, this message translates to:
  /// **'Set up a bus and a route once. Buses and seats, in the three dot menu, takes each bus: its name, number plate, class, what is on board, a photo if you wish, and its number of seats with how they stand. Tap a seat to rename it or take it out, or an empty place to put one in. Trips already made keep the seats they have.'**
  String get busStart;

  /// No description provided for @busTicket.
  ///
  /// In en, this message translates to:
  /// **'The ticket opens as soon as it is issued. Send it as a picture or a PDF, print it on A5 or an 80 mm roll, save it, or send it as text to the passenger\'s number.'**
  String get busTicket;

  /// No description provided for @busWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Bus Fare, sells the seats of your buses one by one: each day\'s trips, a picture of every bus with its free and booked seats, and a ticket for each passenger. A bus hired out whole for a day belongs in Bookings and Rentals. A driver\'s monthly pay belongs in Staff and Salary; what the driver is given for one trip is a cost of that trip, here.'**
  String get busWhat;

  /// No description provided for @clinicCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs keeps rent, staff and supplies. Close the day adds up what was collected by cash, card, bank and wallet, takes off costs and doctor payments paid from the cash, and gives the cash that should be in the drawer.'**
  String get clinicCosts;

  /// No description provided for @clinicDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors and shares, in the three dot menu, shows each doctor\'s patients, what they were charged after discount, their share, what was paid to them and what is still owed to them. Pay doctor records a payment.'**
  String get clinicDoctors;

  /// No description provided for @clinicPay.
  ///
  /// In en, this message translates to:
  /// **'Receive payment takes money from a patient who owes and pays the oldest visit first. Every visit and every payment has a receipt to print, open as a PDF or send. Tick Also record in a cash book to write the money as Cash In.'**
  String get clinicPay;

  /// A step of the help topic of Clinic. The quoted tick is cashBookAlsoOut of the shared texts.
  ///
  /// In en, this message translates to:
  /// **'A cost and a payment to a doctor can be written as Cash Out too: tick Also record as Cash Out. Deleting them takes that line away again.'**
  String get clinicRecord;

  /// No description provided for @clinicRemind.
  ///
  /// In en, this message translates to:
  /// **'Set a next visit date and you are reminded on that day. Send a reminder writes the patient a message about the visit or what they owe.'**
  String get clinicRemind;

  /// No description provided for @clinicReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Daily summary, each day of a month, By doctor, By service and Patient dues.'**
  String get clinicReports;

  /// No description provided for @clinicScreen.
  ///
  /// In en, this message translates to:
  /// **'The main screen shows the day: patients, money collected, discounts and what is owed, then the tokens. On a wide screen the tokens are on the left and the chosen visit and the patient\'s earlier visits on the right. Use the arrows or tap the date to open another day.'**
  String get clinicScreen;

  /// No description provided for @clinicStart.
  ///
  /// In en, this message translates to:
  /// **'Set up the clinic once: its name, address and phone for receipts, each doctor with their share (a percent of what their patients are charged, a fixed amount per patient, or no share for the owner), and each service with its fee and whether the doctor\'s share applies to it.'**
  String get clinicStart;

  /// No description provided for @clinicTokens.
  ///
  /// In en, this message translates to:
  /// **'Each patient gets a token. Tokens start at 1 each day for each doctor, in the order patients came. Tap the tick on a token to mark the patient seen.'**
  String get clinicTokens;

  /// No description provided for @clinicVisit.
  ///
  /// In en, this message translates to:
  /// **'New visit takes the patient, found by name or phone, the doctor, the services with their fees (which can be changed for that visit), a discount or a free visit with its reason, and what is paid now: all of it, part, or nothing. A patient seen within the follow up days is offered the follow up fee in place of the consultation.'**
  String get clinicVisit;

  /// No description provided for @clinicWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Clinic, keeps the money side of a clinic: patients by day, the fees collected, what is still owed and each doctor\'s share. It keeps no diagnosis, prescription or test result, only names, phone numbers, an optional age and money.'**
  String get clinicWhat;

  /// No description provided for @committeeCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect records what each member paid, part payments too, and shows what is still missing. Pay out records the pot going to whoever takes it.'**
  String get committeeCollect;

  /// No description provided for @committeeFamily.
  ///
  /// In en, this message translates to:
  /// **'Shared with family, everyone sees the rounds and can watch the wheel spin. Only the owner and editors collect, pay out and spin.'**
  String get committeeFamily;

  /// No description provided for @committeeMembers.
  ///
  /// In en, this message translates to:
  /// **'Add the members from the account, your contacts or by name. A member can hold more than one share: they pay for each share and take the pot once for each.'**
  String get committeeMembers;

  /// No description provided for @committeeOrder.
  ///
  /// In en, this message translates to:
  /// **'Choose who takes the pot when: set the order by hand, draw it all now, or draw each round on the day. The order of rounds not yet paid out can be changed later.'**
  String get committeeOrder;

  /// No description provided for @committeeRemind.
  ///
  /// In en, this message translates to:
  /// **'Send a reminder writes a message to a member who has not paid, or tells the member whose turn it is. Cash Flow sends nothing itself.'**
  String get committeeRemind;

  /// No description provided for @committeeReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Rounds, who took the pot each round, and Payments, who paid in each round.'**
  String get committeeReports;

  /// No description provided for @committeeRounds.
  ///
  /// In en, this message translates to:
  /// **'Set the amount each share pays a round, how often rounds come (every week, every month or every few days) and the first collection day.'**
  String get committeeRounds;

  /// No description provided for @committeeScreen.
  ///
  /// In en, this message translates to:
  /// **'The main screen shows the current round, every round on a timeline and each member\'s payments. On a computer the grid shows every member in every round.'**
  String get committeeScreen;

  /// No description provided for @committeeWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Committee, runs a group savings committee (a BC): everyone pays each round and one share takes the whole pot.'**
  String get committeeWhat;

  /// No description provided for @committeeWheel.
  ///
  /// In en, this message translates to:
  /// **'Spin the wheel to draw. The pick is made and saved the moment you press Start, so closing the app mid-spin changes nothing. Drawing again asks first and the round keeps a record of it.'**
  String get committeeWheel;

  /// No description provided for @debtDue.
  ///
  /// In en, this message translates to:
  /// **'Choose when the money is due back: 1 week, 2 weeks, 1 month or any date.'**
  String get debtDue;

  /// No description provided for @debtKinds.
  ///
  /// In en, this message translates to:
  /// **'Give is money you lent, Take is money you borrowed, Settle is money coming back either way.'**
  String get debtKinds;

  /// No description provided for @debtList.
  ///
  /// In en, this message translates to:
  /// **'The list puts overdue people first. Tap someone to see their history, edit a line or send a reminder.'**
  String get debtList;

  /// No description provided for @debtOldest.
  ///
  /// In en, this message translates to:
  /// **'Money that comes back pays off the oldest debt first, so each debt keeps its own due date.'**
  String get debtOldest;

  /// No description provided for @debtPerson.
  ///
  /// In en, this message translates to:
  /// **'Pick someone already in the account, from your phone\'s contacts, or type a new name. Their phone and email are optional.'**
  String get debtPerson;

  /// No description provided for @debtRemind.
  ///
  /// In en, this message translates to:
  /// **'Send a reminder writes the message for WhatsApp, a text or your email app, or copies it. Cash Flow sends nothing itself.'**
  String get debtRemind;

  /// No description provided for @debtReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Balances, what each person owes or is owed, and Due dates, the debts grouped by when they fall due.'**
  String get debtReports;

  /// No description provided for @debtTold.
  ///
  /// In en, this message translates to:
  /// **'If their email belongs to a Cash Flow user and you are signed in, they get a notification of the debt and its due date. Turn this off in Settings.'**
  String get debtTold;

  /// No description provided for @debtWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Debt Tracker, keeps money lent and borrowed, person by person.'**
  String get debtWhat;

  /// No description provided for @editingEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit or delete it from there. The old value is always kept in the history.'**
  String get editingEdit;

  /// No description provided for @editingLog.
  ///
  /// In en, this message translates to:
  /// **'Activity log in the menu lists every change across your accounts.'**
  String get editingLog;

  /// No description provided for @editingOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap any entry to see its details, the balance after it, and its full history.'**
  String get editingOpen;

  /// No description provided for @editingRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat there starts a new entry with the same amount, note and category, dated now.'**
  String get editingRepeat;

  /// A topic of the guide.
  ///
  /// In en, this message translates to:
  /// **'Editing and history'**
  String get editingTitle;

  /// No description provided for @entriesAmount.
  ///
  /// In en, this message translates to:
  /// **'Type the amount. You can type sums like 250+120 or open the calculator. 12,5 is 12.5 and 1,500 is 1500: the line under the amount shows how it was read.'**
  String get entriesAmount;

  /// No description provided for @entriesButtons.
  ///
  /// In en, this message translates to:
  /// **'Tap the green Cash In button for money received, or the red Cash Out button for money spent.'**
  String get entriesButtons;

  /// No description provided for @entriesCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category under the note if you like, such as Food. The next entry with the same note has it already, and the cross takes it off. The same list has New category and Edit the list: an entry whose category is removed stays, with none.'**
  String get entriesCategory;

  /// No description provided for @entriesDate.
  ///
  /// In en, this message translates to:
  /// **'Use the arrows beside the date to move a day back or forward, or tap it to pick any date.'**
  String get entriesDate;

  /// No description provided for @entriesIcon.
  ///
  /// In en, this message translates to:
  /// **'Press and hold the icon of the app for Cash In and Cash Out. It works on Android, also for the web app installed from Chrome.'**
  String get entriesIcon;

  /// No description provided for @entriesKeys.
  ///
  /// In en, this message translates to:
  /// **'On a computer: Ctrl+I opens Cash In, Ctrl+O opens Cash Out, Ctrl+Enter saves.'**
  String get entriesKeys;

  /// No description provided for @entriesLine.
  ///
  /// In en, this message translates to:
  /// **'The keyboard button beside Cash Out takes an entry in one line, like 500 petrol, in 2000 salary or 5 hazar kiraya. It shows how the line was read before you save.'**
  String get entriesLine;

  /// No description provided for @entriesNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note. Notes you used before are suggested as you type. One you pick changes the form to Cash In or Cash Out when it always was that before; Change back undoes it.'**
  String get entriesNote;

  /// No description provided for @entriesOften.
  ///
  /// In en, this message translates to:
  /// **'Entries you make often are in a row above the amount, and the usual amount of a note is there to tap while the amount is empty. A tap only fills the form.'**
  String get entriesOften;

  /// No description provided for @entriesSame.
  ///
  /// In en, this message translates to:
  /// **'The app asks first when the same entry is already there on that day, or when the amount is five times what the note usually costs or more.'**
  String get entriesSame;

  /// No description provided for @entriesSave.
  ///
  /// In en, this message translates to:
  /// **'Save & continue keeps the form open for the next entry. Save & exit goes back.'**
  String get entriesSave;

  /// A topic of the guide.
  ///
  /// In en, this message translates to:
  /// **'Adding entries'**
  String get entriesTitle;

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedback;

  /// A short notice. The value is an email address.
  ///
  /// In en, this message translates to:
  /// **'Could not open an email app. Write to {address}.'**
  String feedbackFailed(String address);

  /// The subject of an email. Cash Flow is the name of the app.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow feedback'**
  String get feedbackSubject;

  /// No description provided for @feedbackText.
  ///
  /// In en, this message translates to:
  /// **'Opens your own email app'**
  String get feedbackText;

  /// No description provided for @feesChange.
  ///
  /// In en, this message translates to:
  /// **'Change the fee gives one member a discount or a fee of their own from a chosen month. Changing a group\'s fee from a month changes it for everyone on the group\'s fee; the months before keep theirs.'**
  String get feesChange;

  /// No description provided for @feesCharge.
  ///
  /// In en, this message translates to:
  /// **'Add a charge for one-time fees such as admission, an exam fee or a uniform, for one member or a whole group. It stays owed until it is paid.'**
  String get feesCharge;

  /// No description provided for @feesCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect fee starts from what is owed. Choose one month or several; the oldest month not paid is paid first. Tick a charge to include it. The screen shows what it pays before you save, and the receipt can be printed, opened as a PDF or sent.'**
  String get feesCollect;

  /// No description provided for @feesGroup.
  ///
  /// In en, this message translates to:
  /// **'A group has a monthly fee and a due day: a day of the month, or the day each member joined.'**
  String get feesGroup;

  /// No description provided for @feesList.
  ///
  /// In en, this message translates to:
  /// **'The list shows this month for each member: Paid, Part paid, Not paid or Overdue. Narrow it by group and status, or search by name or phone. The bottom shows what is expected this month, collected, outstanding and the arrears from earlier months.'**
  String get feesList;

  /// No description provided for @feesMember.
  ///
  /// In en, this message translates to:
  /// **'Add member takes the name, a phone (theirs or a parent\'s), the group, the fee and the day they joined. Paste a list adds a whole class at once: one name on each line, with a phone after it if you have one.'**
  String get feesMember;

  /// No description provided for @feesMove.
  ///
  /// In en, this message translates to:
  /// **'Move a member to another group from a month. Member leaving keeps their history, and they owe nothing after that month.'**
  String get feesMove;

  /// No description provided for @feesOwes.
  ///
  /// In en, this message translates to:
  /// **'A member owes every month from the one they joined, the first in full, and nothing before it.'**
  String get feesOwes;

  /// A step of the help topic of Fee Collection. The quoted tick is cashBookAlsoIn of the shared texts.
  ///
  /// In en, this message translates to:
  /// **'Tick Also record as Cash In when you collect a fee to write it in a cash book too. Deleting the receipt takes that line away again. The tick stays as you left it the last time.'**
  String get feesRecord;

  /// No description provided for @feesRemind.
  ///
  /// In en, this message translates to:
  /// **'Send a reminder to all who owe walks through each one in turn, with their name and amount written in, for WhatsApp, a text or email. Cash Flow sends nothing itself.'**
  String get feesRemind;

  /// No description provided for @feesReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Collection, month by month what was due, collected and still owed, Unpaid, the members who owe, and By group, each group\'s fees due and paid in a month.'**
  String get feesReports;

  /// No description provided for @feesWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Fee Collection, keeps the monthly fees of an academy, tuition centre or gym: the groups (classes, batches or plans) and the members in each.'**
  String get feesWhat;

  /// A step of the help topics Accounts and Finding entries: the search of the menu. Search is the field at the top of the menu.
  ///
  /// In en, this message translates to:
  /// **'To look in every account at once, use Search at the top of the menu. From two letters on it finds entries of every cash book by notes or amount, people by name or phone, and invoices by number or customer. Tap one to open it, or the account it is in.'**
  String get findingEverywhere;

  /// No description provided for @findingJump.
  ///
  /// In en, this message translates to:
  /// **'Tap the period name to jump to a date. The three dot menu has Select date range.'**
  String get findingJump;

  /// No description provided for @findingNarrow.
  ///
  /// In en, this message translates to:
  /// **'It can show only Cash In or only Cash Out, or an amount range. A line under the period names what is on, with a cross to clear it.'**
  String get findingNarrow;

  /// No description provided for @findingPeriod.
  ///
  /// In en, this message translates to:
  /// **'Use All, Daily, Weekly, Monthly or Yearly under the title, then the arrows to move between periods.'**
  String get findingPeriod;

  /// No description provided for @findingSearch.
  ///
  /// In en, this message translates to:
  /// **'Search with the magnifier icon. It matches notes and amounts.'**
  String get findingSearch;

  /// No description provided for @findingSort.
  ///
  /// In en, this message translates to:
  /// **'The three dot menu also sorts by notes or date, oldest or newest first.'**
  String get findingSort;

  /// A topic of the guide.
  ///
  /// In en, this message translates to:
  /// **'Finding entries'**
  String get findingTitle;

  /// No description provided for @groceryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add item puts something on this month\'s list only, or keeps it on the household list for every month. A line\'s quantity can be changed for this month only.'**
  String get groceryAdd;

  /// No description provided for @groceryBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy opens the shopping view: still to buy first, by category, with this trip, the month and what is left of the budget at the bottom. Tap a thing to enter how much you bought and the price you paid. Something not on the list is added as extra.'**
  String get groceryBuy;

  /// No description provided for @groceryFamily.
  ///
  /// In en, this message translates to:
  /// **'Share the account so one person can tick at the shop while another sees it at home. If two of you buy the same thing while offline, both purchases stay and it shows as bought over the plan.'**
  String get groceryFamily;

  /// No description provided for @groceryMonth.
  ///
  /// In en, this message translates to:
  /// **'Each month starts from the usual quantities and the latest prices, with a budget. Nothing is ticked: last month stays as it was, and can be opened and read.'**
  String get groceryMonth;

  /// No description provided for @groceryParts.
  ///
  /// In en, this message translates to:
  /// **'A thing can be bought in parts over several trips. It is done once the planned quantity is reached.'**
  String get groceryParts;

  /// No description provided for @groceryPrice.
  ///
  /// In en, this message translates to:
  /// **'Every purchase keeps its price. An item\'s page shows its price over time, how it moved since last month and since three months ago, and the shop it was cheapest at.'**
  String get groceryPrice;

  /// No description provided for @groceryRecord.
  ///
  /// In en, this message translates to:
  /// **'Turn on Also record as Cash Out to write the trip\'s total as one line in an Expense Tracker or Shop. Taking a purchase back writes that line again without it.'**
  String get groceryRecord;

  /// No description provided for @groceryReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has This month, planned and bought by category, Price changes, and By month, the budget and spending of each month of a year.'**
  String get groceryReports;

  /// No description provided for @grocerySend.
  ///
  /// In en, this message translates to:
  /// **'Send the list in the three dot menu sends what is still to buy through WhatsApp or a text message.'**
  String get grocerySend;

  /// No description provided for @groceryStart.
  ///
  /// In en, this message translates to:
  /// **'Set up the list from the common items offered: change any of them, remove what you do not buy, or skip it and add your own. Each item has a unit, a usual quantity for a month and a category.'**
  String get groceryStart;

  /// No description provided for @groceryWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Grocery and Ration, keeps the month\'s ration list and what it cost against a budget.'**
  String get groceryWhat;

  /// No description provided for @groupAdd.
  ///
  /// In en, this message translates to:
  /// **'Add expense takes what it was, the amount, the day and who paid. Several people can pay one bill: give each what they paid.'**
  String get groupAdd;

  /// No description provided for @groupCent.
  ///
  /// In en, this message translates to:
  /// **'A split that does not divide evenly gives the extra cent to the first people in the list, so the parts always add up to the amount.'**
  String get groupCent;

  /// No description provided for @groupFamily.
  ///
  /// In en, this message translates to:
  /// **'Shared with the group as editors, everyone adds expenses and sees their own side. Pick which one you are the first time you open it.'**
  String get groupFamily;

  /// No description provided for @groupOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap an expense to see who paid and each part, then edit or delete it. Someone with expenses cannot be removed; mark them as left and they keep their balance.'**
  String get groupOpen;

  /// No description provided for @groupPeople.
  ///
  /// In en, this message translates to:
  /// **'Set up the group with the people in it, typed in or picked from your contacts. You are always one of them. People can be added later.'**
  String get groupPeople;

  /// No description provided for @groupReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Balances, who owes whom and how to settle, and Spending, who paid and what the money went on.'**
  String get groupReports;

  /// No description provided for @groupScreen.
  ///
  /// In en, this message translates to:
  /// **'The main screen shows the total spent, what each person paid against their share, and who owes whom in as few payments as possible.'**
  String get groupScreen;

  /// No description provided for @groupSend.
  ///
  /// In en, this message translates to:
  /// **'Send a summary writes the balances in a message for WhatsApp, a text or email. Remind writes to one person what they owe. Cash Flow sends nothing itself.'**
  String get groupSend;

  /// No description provided for @groupSettle.
  ///
  /// In en, this message translates to:
  /// **'Settle up records a payment between two people, starting from the suggested amount. Record on a suggestion does the same in one step.'**
  String get groupSettle;

  /// No description provided for @groupSplit.
  ///
  /// In en, this message translates to:
  /// **'Split it equally, by exact amounts, by shares (2 shares pays twice as much as 1) or by percent. Each person\'s part shows as you type, and a split that does not add up cannot be saved.'**
  String get groupSplit;

  /// No description provided for @groupWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Group Expenses, splits costs with friends on a trip, flatmates or the people at a dinner.'**
  String get groupWhat;

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'Every topic in the guide'**
  String get guideAll;

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'How to use the app'**
  String get guideApp;

  /// No description provided for @howToText.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow is an all in one finance and expense management solution. Everything is saved on this device and works without internet.'**
  String get howToText;

  /// Cash Flow is the name of the app.
  ///
  /// In en, this message translates to:
  /// **'How to use Cash Flow'**
  String get howToTitle;

  /// A title, and under one. The value is the name of an account type, or of the app.
  ///
  /// In en, this message translates to:
  /// **'How to use {name}'**
  String howToUse(String name);

  /// No description provided for @instalmentsAgreement.
  ///
  /// In en, this message translates to:
  /// **'Agreement is a page to sign, with both of you, the guarantors, the price and every due day. It is the only paper with identity card numbers. Each payment has a receipt, for A5 or an 80 mm roll, and Statement lists every due day and payment.'**
  String get instalmentsAgreement;

  /// No description provided for @instalmentsChange.
  ///
  /// In en, this message translates to:
  /// **'Change, on a plan, has Finish early, with a discount if you agreed one, Add a late charge, which is only ever the amount you type, Move the days, and Stop the plan. What was agreed before stays in the history.'**
  String get instalmentsChange;

  /// No description provided for @instalmentsCount.
  ///
  /// In en, this message translates to:
  /// **'Type how many instalments and the amount of each is worked out, or type the amount and the number is. Amounts are whole, and the last one takes the rest. They can be every month, every week or every two weeks, from the first due day you choose.'**
  String get instalmentsCount;

  /// No description provided for @instalmentsDays.
  ///
  /// In en, this message translates to:
  /// **'Every due day and its amount is shown before you save. Press a line to change it. If they no longer add up, Fix the last one puts the difference on the last one.'**
  String get instalmentsDays;

  /// No description provided for @instalmentsLate.
  ///
  /// In en, this message translates to:
  /// **'A plan is Running, Late, Finished or Stopped. A late one shows how many instalments, how much and for how many days.'**
  String get instalmentsLate;

  /// No description provided for @instalmentsNew.
  ///
  /// In en, this message translates to:
  /// **'New plan needs a name, a price and how many instalments. A phone number, an identity card, an address, a guarantor or two, what it is for and its serial number are there when you want them.'**
  String get instalmentsNew;

  /// No description provided for @instalmentsPay.
  ///
  /// In en, this message translates to:
  /// **'Receive payment starts with what is due and pays the oldest instalment first. A part payment is fine, and it never takes more than what is left. Tick Also record in a cash book to write it there too.'**
  String get instalmentsPay;

  /// No description provided for @instalmentsPerson.
  ///
  /// In en, this message translates to:
  /// **'Press a name to see all the plans of that person together. My details for papers, in the three dot menu, is what is printed about you.'**
  String get instalmentsPerson;

  /// No description provided for @instalmentsPrice.
  ///
  /// In en, this message translates to:
  /// **'You type the instalment price yourself. Cash Flow works out no interest and no percent. Write the cash price too and the difference is shown as the profit of the plan.'**
  String get instalmentsPrice;

  /// No description provided for @instalmentsRemind.
  ///
  /// In en, this message translates to:
  /// **'Send a reminder writes the customer the amount, the day and what is left. Remind due today and Remind late take everyone one after another. A late one can go to the guarantor too.'**
  String get instalmentsRemind;

  /// No description provided for @instalmentsReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Collection, month by month, Late, Coming months and Plans.'**
  String get instalmentsReports;

  /// No description provided for @instalmentsWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Instalment Plans, keeps what you sold and collect by instalments, and what you bought and pay by instalments. The two are never added together. For money lent with no fixed days use a Debt Tracker.'**
  String get instalmentsWhat;

  /// No description provided for @invoicesChange.
  ///
  /// In en, this message translates to:
  /// **'An invoice can be changed until money is received on it. Cancel keeps its number and takes it out of every total; that number is never given again.'**
  String get invoicesChange;

  /// No description provided for @invoicesDetails.
  ///
  /// In en, this message translates to:
  /// **'Business details in the three dot menu sets what is printed at the top of every invoice, the prefix and next number, the days until an invoice is due and a tax percent for new ones.'**
  String get invoicesDetails;

  /// No description provided for @invoicesEstimate.
  ///
  /// In en, this message translates to:
  /// **'Save as estimate keeps it without a number, out of every total, free to change. Issue gives it the next number and makes it an invoice.'**
  String get invoicesEstimate;

  /// No description provided for @invoicesNew.
  ///
  /// In en, this message translates to:
  /// **'New invoice takes the customer, the date and due date, and the lines: what, quantity and unit price. Saved items and anything billed before are offered as you type.'**
  String get invoicesNew;

  /// No description provided for @invoicesPay.
  ///
  /// In en, this message translates to:
  /// **'Receive payment on an invoice, or from a customer: money from a customer pays their oldest invoice first, and is never more than they owe. Each payment has a receipt to print or send.'**
  String get invoicesPay;

  /// No description provided for @invoicesRecord.
  ///
  /// In en, this message translates to:
  /// **'Turn on Also record as Cash In to write the payment in an Expense Tracker or Shop too. Taking the payment back takes that line away again.'**
  String get invoicesRecord;

  /// No description provided for @invoicesRemind.
  ///
  /// In en, this message translates to:
  /// **'Send a reminder writes the message for WhatsApp, a text or your email app. You are reminded when an invoice is due and while it is overdue.'**
  String get invoicesRemind;

  /// No description provided for @invoicesReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Sales, month by month, Outstanding, the unpaid invoices by how late they are, By customer, and Tax.'**
  String get invoicesReports;

  /// No description provided for @invoicesSame.
  ///
  /// In en, this message translates to:
  /// **'If two phones issued an invoice while offline and gave it the same number, the later one is marked; one tap gives it the next number.'**
  String get invoicesSame;

  /// No description provided for @invoicesSend.
  ///
  /// In en, this message translates to:
  /// **'PDF, Print and Send are on every invoice. A customer\'s page has what they owe, their invoices and payments, and a statement as PDF.'**
  String get invoicesSend;

  /// No description provided for @invoicesTax.
  ///
  /// In en, this message translates to:
  /// **'A discount is an amount or a percent. Tax is worked out on what is left after the discount.'**
  String get invoicesTax;

  /// No description provided for @invoicesWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Invoices, bills customers for work or goods and shows who has paid and who is late.'**
  String get invoicesWhat;

  /// No description provided for @lockAway.
  ///
  /// In en, this message translates to:
  /// **'Taking a photo, choosing a file or sending a paper does not lock it, unless you stay away longer than a minute.'**
  String get lockAway;

  /// No description provided for @lockDevice.
  ///
  /// In en, this message translates to:
  /// **'It belongs to this device: it does not sync, and a backup file does not hold it.'**
  String get lockDevice;

  /// No description provided for @lockEye.
  ///
  /// In en, this message translates to:
  /// **'Tap the eye at the top of an account, or of the page Today, to put dots in place of its amounts, and once more to show them. A page you open from there, a report and a paper still show them.'**
  String get lockEye;

  /// No description provided for @lockFinger.
  ///
  /// In en, this message translates to:
  /// **'On Android your fingerprint, face or the lock of the phone opens it too.'**
  String get lockFinger;

  /// No description provided for @lockForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot the PIN? Open it with the lock of the phone, or press Forgot PIN and sign in with the same Google account. Nothing is ever erased.'**
  String get lockForgot;

  /// No description provided for @lockGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google may not ask for its password again on a device where that account is signed in. Someone who holds such a device unlocked could use Forgot PIN too, so lock the device itself as well.'**
  String get lockGoogle;

  /// No description provided for @lockNames.
  ///
  /// In en, this message translates to:
  /// **'While it is on, reminders do not name a person or an amount. It closes the screen to others, but it does not encrypt your books.'**
  String get lockNames;

  /// No description provided for @lockPin.
  ///
  /// In en, this message translates to:
  /// **'App lock, in Settings, asks for a PIN of 4 to 8 digits when Cash Flow starts, and when it comes back after the time you choose under Lock after.'**
  String get lockPin;

  /// A topic of the guide.
  ///
  /// In en, this message translates to:
  /// **'App lock and hidden amounts'**
  String get lockTitle;

  /// No description provided for @numbersAccount.
  ///
  /// In en, this message translates to:
  /// **'An account can have a currency of its own: Accounts, the three dots beside it, Currency. Everyone who opens that account sees it, and only its owner can change it. No amount is converted: 500 stays 500.'**
  String get numbersAccount;

  /// No description provided for @numbersClock.
  ///
  /// In en, this message translates to:
  /// **'24 hour clock writes 15:05 in place of 03:05 PM, on the screen, in papers and in files.'**
  String get numbersClock;

  /// No description provided for @numbersDevice.
  ///
  /// In en, this message translates to:
  /// **'These belong to this device. They change how amounts and times are shown, not what is saved.'**
  String get numbersDevice;

  /// No description provided for @numbersPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers are from is the country of the numbers you save without a code. Its code is added when WhatsApp opens. A number saved with + is used as it is.'**
  String get numbersPhone;

  /// No description provided for @numbersSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings, under Numbers, has the currency, how numbers are grouped, and whether the symbol stands before or after the amount: Rs 1,500 or 1,500 Rs.'**
  String get numbersSettings;

  /// A topic of the guide.
  ///
  /// In en, this message translates to:
  /// **'Currency, clock, week and year'**
  String get numbersTitle;

  /// No description provided for @numbersTotals.
  ///
  /// In en, this message translates to:
  /// **'Amounts in two currencies are never added together. Account summary and the PDF have a total for each, and Insights and Transactions add up the currency of the open account and say what they leave out.'**
  String get numbersTotals;

  /// No description provided for @numbersTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer money and Also record in a cash book list only accounts in the same currency. To exchange money, write a Cash Out in one account and a Cash In in the other, each with its own amount.'**
  String get numbersTransfer;

  /// No description provided for @numbersYear.
  ///
  /// In en, this message translates to:
  /// **'Year starts in is for a year that does not start in January. With July, Yearly shows Jul 2026 to Jun 2027, and so do the yearly reports.'**
  String get numbersYear;

  /// No description provided for @payCheck.
  ///
  /// In en, this message translates to:
  /// **'Scan the drawn code once with your own bank\'s app and see your own name, before you give it to anyone.'**
  String get payCheck;

  /// No description provided for @payCode.
  ///
  /// In en, this message translates to:
  /// **'Scan my code reads the payment code your bank or wallet gives you, from another phone or a printed card. Its text is kept to the letter and drawn again. Without a camera, paste its text.'**
  String get payCode;

  /// No description provided for @payLines.
  ///
  /// In en, this message translates to:
  /// **'Write up to six lines, such as your bank, the name on the account and its number, or a wallet and its number. Nobody checks them, so read each number twice.'**
  String get payLines;

  /// No description provided for @payMessage.
  ///
  /// In en, this message translates to:
  /// **'A reminder ends with How to pay and your lines. You can change it before you send it. A code cannot go into a message.'**
  String get payMessage;

  /// No description provided for @payOpen.
  ///
  /// In en, this message translates to:
  /// **'How to pay me, in the three dot menu of the account, keeps how you want to be paid. Each account has its own. In a Shop the menu is on the Sell tab.'**
  String get payOpen;

  /// No description provided for @payOwner.
  ///
  /// In en, this message translates to:
  /// **'Everyone who shares the account sees these details. Only its owner can change them.'**
  String get payOwner;

  /// No description provided for @payWarning.
  ///
  /// In en, this message translates to:
  /// **'Show your code only to be paid. Scanning someone else\'s code pays money out. It never brings money in. Cash Flow prints your details and never moves money.'**
  String get payWarning;

  /// No description provided for @payWhere.
  ///
  /// In en, this message translates to:
  /// **'They are printed on an invoice, a receipt or a statement only while something is left to pay, and never on an estimate, a ticket or a report.'**
  String get payWhere;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get questions;

  /// No description provided for @remindersAndroid.
  ///
  /// In en, this message translates to:
  /// **'On Android they are set on the phone, so they arrive with the app closed and offline.'**
  String get remindersAndroid;

  /// No description provided for @remindersBills.
  ///
  /// In en, this message translates to:
  /// **'A bill reminds you the days before you choose, on its due day and while it is overdue.'**
  String get remindersBills;

  /// No description provided for @remindersBus.
  ///
  /// In en, this message translates to:
  /// **'Bus Fare reminds you on the day of a trip that has seats reserved and not paid.'**
  String get remindersBus;

  /// No description provided for @remindersChange.
  ///
  /// In en, this message translates to:
  /// **'Settling a debt or changing its date updates its reminders, and so does finishing or putting off a thing to do. Turn them all off in Settings.'**
  String get remindersChange;

  /// No description provided for @remindersClinic.
  ///
  /// In en, this message translates to:
  /// **'A clinic reminds you on the day of a patient\'s next visit.'**
  String get remindersClinic;

  /// No description provided for @remindersCommittee.
  ///
  /// In en, this message translates to:
  /// **'A committee reminds you around each collection day while anyone has not paid.'**
  String get remindersCommittee;

  /// No description provided for @remindersDue.
  ///
  /// In en, this message translates to:
  /// **'With a due date you are reminded the day before, up to three times on the day, and while it is overdue.'**
  String get remindersDue;

  /// No description provided for @remindersFees.
  ///
  /// In en, this message translates to:
  /// **'Fee Collection reminds you on each due day how many members have not paid.'**
  String get remindersFees;

  /// No description provided for @remindersInstalments.
  ///
  /// In en, this message translates to:
  /// **'Instalment Plans tells you once on each due day how many instalments are due to you and what is late. What you pay reminds you before its day, on the day and while it is late.'**
  String get remindersInstalments;

  /// No description provided for @remindersNight.
  ///
  /// In en, this message translates to:
  /// **'A note at the end of the day, in Settings, tells you what came in and went out today. It is off until you turn it on.'**
  String get remindersNight;

  /// No description provided for @remindersRent.
  ///
  /// In en, this message translates to:
  /// **'Rent reminds you three days before each due day, on the day and while it is overdue.'**
  String get remindersRent;

  /// No description provided for @remindersSavings.
  ///
  /// In en, this message translates to:
  /// **'A savings goal can remind you to save every week or every month, on the day you choose.'**
  String get remindersSavings;

  /// No description provided for @remindersStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff and Salary reminds you on pay day who is still to be paid, and what it comes to.'**
  String get remindersStaff;

  /// No description provided for @remindersTailor.
  ///
  /// In en, this message translates to:
  /// **'A tailor is reminded the day before a delivery or a trial, on the day, and while an order is late.'**
  String get remindersTailor;

  /// No description provided for @remindersThings.
  ///
  /// In en, this message translates to:
  /// **'A thing to do reminds you at the time you set, or that morning, and the days before if you choose. Tap the reminder to open it. Android can show it a few minutes after its time.'**
  String get remindersThings;

  /// No description provided for @remindersTimes.
  ///
  /// In en, this message translates to:
  /// **'Choose the times under Reminder times in Settings. Midday and evening can be turned off. A thing to do keeps its own time.'**
  String get remindersTimes;

  /// No description provided for @remindersTrack.
  ///
  /// In en, this message translates to:
  /// **'On Android the app reminds you to track your expenses when you have not opened it for three days. You can turn that off in Settings.'**
  String get remindersTrack;

  /// No description provided for @remindersWeb.
  ///
  /// In en, this message translates to:
  /// **'On the web they show while the app is open, once a day for each.'**
  String get remindersWeb;

  /// No description provided for @rentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add tenant takes the unit (one you have, or a new one), the tenant\'s name and phone, the monthly rent, the day it is due, the day they moved in and any advance or security held.'**
  String get rentAdd;

  /// No description provided for @rentChange.
  ///
  /// In en, this message translates to:
  /// **'Change the rent from a chosen month. The months before it keep the old amount.'**
  String get rentChange;

  /// No description provided for @rentCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect rent starts from what is owed. A part payment leaves the rest outstanding, and a payment always pays the oldest unpaid month first, so the screen shows which months it covers before you save.'**
  String get rentCollect;

  /// No description provided for @rentCost.
  ///
  /// In en, this message translates to:
  /// **'Add a cost to a unit, such as repairs or tax. What it earns shows a year\'s rent collected less its costs.'**
  String get rentCost;

  /// No description provided for @rentFirst.
  ///
  /// In en, this message translates to:
  /// **'The first month is owed in full. When the tenant moves in after the due day, that month is due on the day they move in.'**
  String get rentFirst;

  /// No description provided for @rentLeave.
  ///
  /// In en, this message translates to:
  /// **'Tenant leaving closes the tenancy on the last day, with the advance returned or kept, or used for rent still owed. They owe nothing after that month, their history stays, and the unit can take a new tenant.'**
  String get rentLeave;

  /// No description provided for @rentList.
  ///
  /// In en, this message translates to:
  /// **'The list shows this month for each unit: Paid, Part paid, Not paid or Overdue by 5 days, and an Empty unit. The bottom shows what is expected this month, collected, outstanding and the arrears from earlier months.'**
  String get rentList;

  /// No description provided for @rentMonths.
  ///
  /// In en, this message translates to:
  /// **'A unit shows its tenant\'s months in a grid, a year to a row: paid in green, late in red, part paid partly filled. Tap a month for what was due and paid.'**
  String get rentMonths;

  /// No description provided for @rentReceipt.
  ///
  /// In en, this message translates to:
  /// **'Each payment gets a receipt with the tenant, the unit, the months paid and what is still outstanding. Print it, open it as a PDF, or send it on WhatsApp or by text.'**
  String get rentReceipt;

  /// A step of the help topic of Rent and Tenants. The quoted ticks are cashBookAlsoIn and cashBookAlsoOut of the shared texts.
  ///
  /// In en, this message translates to:
  /// **'Tick Also record as Cash In when you collect rent, or Also record as Cash Out on a cost, to write it in a cash book too. Deleting the payment or the cost takes that line away again. The tick stays as you left it the last time.'**
  String get rentRecord;

  /// No description provided for @rentRemind.
  ///
  /// In en, this message translates to:
  /// **'Send a reminder writes the tenant a message with what is owed, for WhatsApp, a text or email. Cash Flow sends nothing itself.'**
  String get rentRemind;

  /// No description provided for @rentReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Collection, month by month what was due, collected and still owed, Arrears, the tenants who owe, and Units, which are let or empty and their rent.'**
  String get rentReports;

  /// No description provided for @rentWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Rent and Tenants, keeps the houses, flats and shops you rent out and the rent from each, month by month. For a hall, tents or a car hired out for a few days, use Bookings and Rentals.'**
  String get rentWhat;

  /// No description provided for @reportsAddress.
  ///
  /// In en, this message translates to:
  /// **'Set your name and address in Settings so they appear on printed reports.'**
  String get reportsAddress;

  /// No description provided for @reportsCategory.
  ///
  /// In en, this message translates to:
  /// **'Entries of one category are one line there, whatever their notes say. The PDF and the CSV have a column for it once an entry has one.'**
  String get reportsCategory;

  /// No description provided for @reportsInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights starts with the month in a few sentences: what came in and went out, where most of it went, and whether you spent more or less than by this day last month. Under them are monthly charts, your balance, where the money went and the biggest expenses.'**
  String get reportsInsights;

  /// No description provided for @reportsLimit.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly limit at the top of Insights to see what is left to spend, there and under the period on the main screen. A new month starts from zero. Transfers to your other books are not counted.'**
  String get reportsLimit;

  /// No description provided for @reportsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Comes back every month in Insights lists what you wrote once in each of the last three months, such as rent. For a reminder, keep it in a Bills, To-do and Subscriptions account.'**
  String get reportsMonthly;

  /// No description provided for @reportsPages.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu opens these pages. PDF and CSV builds a PDF or CSV for any dates, and Print sends the current view to a printer.'**
  String get reportsPages;

  /// No description provided for @reportsSummary.
  ///
  /// In en, this message translates to:
  /// **'Account summary compares all accounts at a glance.'**
  String get reportsSummary;

  /// No description provided for @savingsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add puts money towards a goal, Withdraw takes it out. Tap any line in its history to change or delete it.'**
  String get savingsAdd;

  /// No description provided for @savingsCard.
  ///
  /// In en, this message translates to:
  /// **'Each card shows what is saved, what is left and the days left. With a date it says what to save each month; with no date, what you save on average and when you get there at that pace.'**
  String get savingsCard;

  /// No description provided for @savingsFamily.
  ///
  /// In en, this message translates to:
  /// **'Shared with family, each goal shows who added what.'**
  String get savingsFamily;

  /// No description provided for @savingsGoal.
  ///
  /// In en, this message translates to:
  /// **'A goal has a name, a target amount and, if you like, a date, a picture and a colour.'**
  String get savingsGoal;

  /// No description provided for @savingsNotice.
  ///
  /// In en, this message translates to:
  /// **'You get a notice at 25%, 50%, 75% and when a goal is reached. Mark it finished to keep it as it is.'**
  String get savingsNotice;

  /// No description provided for @savingsReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Progress, how far the goal has come, and Saved by month, what was put in and taken out each month.'**
  String get savingsReports;

  /// No description provided for @savingsTrack.
  ///
  /// In en, this message translates to:
  /// **'On track, Behind or Reached says how a goal is doing. The mark on the bar is where you should be by now to make the date.'**
  String get savingsTrack;

  /// No description provided for @savingsWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Savings Goal, keeps money put aside for things you want, goal by goal.'**
  String get savingsWhat;

  /// No description provided for @sharingInvite.
  ///
  /// In en, this message translates to:
  /// **'Type their Gmail address, or show them a QR code to scan, and choose Can edit or View only.'**
  String get sharingInvite;

  /// No description provided for @sharingOpen.
  ///
  /// In en, this message translates to:
  /// **'Open an account in Accounts and choose Share.'**
  String get sharingOpen;

  /// No description provided for @sharingSend.
  ///
  /// In en, this message translates to:
  /// **'Invites are kept on this device and sent once cloud sync is turned on. The person signs in with that Gmail address, or scans the code, and accepts the invitation; then they see the account and every change.'**
  String get sharingSend;

  /// No description provided for @sharingViewers.
  ///
  /// In en, this message translates to:
  /// **'Viewers see every entry, total and change, but cannot change anything.'**
  String get sharingViewers;

  /// No description provided for @shopCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers: who owes the shop and whom it owes. Got paid and Paid them record money, and Send a reminder writes the message.'**
  String get shopCustomers;

  /// No description provided for @shopInstant.
  ///
  /// In en, this message translates to:
  /// **'Instant sale records each scan as a sale at once. Quick sale sells an amount with no product, and loose goods sold by weight can be sold by amount, like Rs 200 of sugar.'**
  String get shopInstant;

  /// No description provided for @shopKeys.
  ///
  /// In en, this message translates to:
  /// **'On a computer: / searches, + and - change the last line, F4 holds the ticket, F9 charges.'**
  String get shopKeys;

  /// No description provided for @shopLines.
  ///
  /// In en, this message translates to:
  /// **'Every sale, payment and restock also writes a line in the Cash book tab, where rent and other costs go too.'**
  String get shopLines;

  /// No description provided for @shopOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview: sales, profit, best sellers, payment methods, low stock and what is expiring. Open and close the till from the Sell menu to count the cash.'**
  String get shopOverview;

  /// No description provided for @shopPay.
  ///
  /// In en, this message translates to:
  /// **'Pay by cash, card, bank transfer or mobile wallet, or choose a customer and sell on credit with a due date.'**
  String get shopPay;

  /// No description provided for @shopProducts.
  ///
  /// In en, this message translates to:
  /// **'Products: prices, cost, wholesale price, stock, minimum stock and expiry dates. Restock adds stock from a supplier, paid now or owed. Count stock corrects it, with a reason.'**
  String get shopProducts;

  /// No description provided for @shopReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Sales, by day or by month with the profit, Stock, what is low or out and what the stock is worth, and Customer dues, who owes the shop and since when. The cash book reports are there too.'**
  String get shopReports;

  /// No description provided for @shopSales.
  ///
  /// In en, this message translates to:
  /// **'Sales: every receipt, to print, save as PDF or send. Return items, or undo a sale to put its stock back.'**
  String get shopSales;

  /// No description provided for @shopScan.
  ///
  /// In en, this message translates to:
  /// **'Scan with the camera, or plug in a USB or Bluetooth barcode scanner on a computer: it works wherever the cursor is.'**
  String get shopScan;

  /// No description provided for @shopSell.
  ///
  /// In en, this message translates to:
  /// **'Sell: tap products or scan their barcodes to fill the ticket, then press Charge. Type the cash received to see the change.'**
  String get shopSell;

  /// No description provided for @shopUnknown.
  ///
  /// In en, this message translates to:
  /// **'A barcode the shop does not know offers to add it as a new product, with the code filled in.'**
  String get shopUnknown;

  /// No description provided for @shopWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Shop, is a point of sale with stock, receipts and customers on credit.'**
  String get shopWhat;

  /// No description provided for @staffAdd.
  ///
  /// In en, this message translates to:
  /// **'Add employee takes the name, a phone, the role, the salary or the pay for one day, and the day they joined. Someone who has worked for you for a while can have their pay counted from this month, so earlier months are not owed.'**
  String get staffAdd;

  /// No description provided for @staffAdvance.
  ///
  /// In en, this message translates to:
  /// **'Give advance records money given now. It comes off one month\'s pay, or a fixed amount each month until it is all taken off.'**
  String get staffAdvance;

  /// No description provided for @staffDay.
  ///
  /// In en, this message translates to:
  /// **'The pay day icon at the top sets when a month is paid: the last day of the month, or a day early in the next.'**
  String get staffDay;

  /// No description provided for @staffExtra.
  ///
  /// In en, this message translates to:
  /// **'Add bonus, Add deduction and Days absent change the month shown, each with a reason. For a daily wage, add the days worked.'**
  String get staffExtra;

  /// No description provided for @staffMonth.
  ///
  /// In en, this message translates to:
  /// **'A month\'s pay is the salary less advances, deductions and days absent, plus bonuses. Joining or leaving in the middle of a month pays for the days worked in it.'**
  String get staffMonth;

  /// No description provided for @staffPay.
  ///
  /// In en, this message translates to:
  /// **'Pay salary starts from what is owed. Pay less and the rest is carried to the next month; pay more and it comes off the next month. Pay everyone pays all still owed at once.'**
  String get staffPay;

  /// No description provided for @staffRaise.
  ///
  /// In en, this message translates to:
  /// **'Raise salary changes the pay from a chosen month; earlier months keep the old amount. Employee leaving keeps their history and shows what is owed either way.'**
  String get staffRaise;

  /// No description provided for @staffRecord.
  ///
  /// In en, this message translates to:
  /// **'Each payment and advance can also be a Cash Out line in an Expense Tracker or Shop. Taking it back here takes the line away too.'**
  String get staffRecord;

  /// No description provided for @staffReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Payroll, a month of each employee\'s salary, bonus, deductions, advance, paid and left (tap a name for the salary slip), and Advances, what each employee still owes back.'**
  String get staffReports;

  /// No description provided for @staffSlip.
  ///
  /// In en, this message translates to:
  /// **'The salary slip shows the salary, each addition and deduction, the net payable and what was paid. Print it, open it as a PDF or send it.'**
  String get staffSlip;

  /// No description provided for @staffWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Staff and Salary, keeps what you pay the people who work for you: on a monthly salary, or a daily wage for the days worked.'**
  String get staffWhat;

  /// No description provided for @tailorCustomer.
  ///
  /// In en, this message translates to:
  /// **'A customer needs only a name. Each gets a number to write on the cloth and in your paper book. Man, woman or child chooses the figure in the pictures. If two phones give the same number while offline, the later one is marked, and one tap gives it the next number.'**
  String get tailorCustomer;

  /// No description provided for @tailorKept.
  ///
  /// In en, this message translates to:
  /// **'An order keeps the measurements it was made with, also when you take new ones later.'**
  String get tailorKept;

  /// No description provided for @tailorMeasure.
  ///
  /// In en, this message translates to:
  /// **'Take measurements goes through a garment one measurement at a time. The picture shows where the tape goes, with a line on how to take it. The keys ¼, ½ and ¾ add a part of an inch, and the other unit is shown beside the number. On a wide screen the whole list is on the left, and Enter goes to the next.'**
  String get tailorMeasure;

  /// No description provided for @tailorMove.
  ///
  /// In en, this message translates to:
  /// **'Move each garment on with one tap: Cutting, Stitching, Ready. Deliver shows what is still to pay and can receive it in the same step. Clothes can be given with a balance left; it stays owed.'**
  String get tailorMove;

  /// No description provided for @tailorOld.
  ///
  /// In en, this message translates to:
  /// **'New measurements start from the last ones and never replace them. Each set stays with its date, and what changed is shown. Any measurement can be left empty.'**
  String get tailorOld;

  /// No description provided for @tailorOrder.
  ///
  /// In en, this message translates to:
  /// **'New order takes the customer, the garments with how many and the price, whose measurements, the style and the cloth, then the delivery day. Each day shows how many pieces are already promised for it. Add a trial day, Urgent, a discount and the advance if there are any.'**
  String get tailorOrder;

  /// No description provided for @tailorPapers.
  ///
  /// In en, this message translates to:
  /// **'The receipt has the garments, prices, balance and delivery day, and no measurements. The work slip is for the one who cuts and sews: large measurements, style and note, with no price and no phone number. Measurement card is for a customer who asks for their own numbers. Send each as a picture or a PDF, print it on A5 or an 80 mm roll, or save it.'**
  String get tailorPapers;

  /// No description provided for @tailorPay.
  ///
  /// In en, this message translates to:
  /// **'Receive payment takes money for one order, or from a customer with several: the oldest is paid first. Tick Also record in a cash book to write it as Cash In.'**
  String get tailorPay;

  /// No description provided for @tailorRemind.
  ///
  /// In en, this message translates to:
  /// **'Send a reminder writes the customer that their clothes are ready with the balance, that the trial is near, or what they owe.'**
  String get tailorRemind;

  /// No description provided for @tailorReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in the menu has Orders, month by month, Work, the pieces to make by day, Garments and Dues.'**
  String get tailorReports;

  /// No description provided for @tailorScreen.
  ///
  /// In en, this message translates to:
  /// **'The main screen shows what is to deliver today, late, on trial and ready, then the orders by delivery day. Search finds a customer by name, phone or number.'**
  String get tailorScreen;

  /// No description provided for @tailorStart.
  ///
  /// In en, this message translates to:
  /// **'Set up the shop once: its name for the receipts, inches or centimetres, and which garments you make with your usual price for each. Garments and measurements, in the three dot menu, changes them later: add, rename, switch off or drag to another place.'**
  String get tailorStart;

  /// No description provided for @tailorWhat.
  ///
  /// In en, this message translates to:
  /// **'Add account, then Tailor, keeps your customers\' measurements, the orders with their delivery days, and who still owes. Cloth you sell from stock belongs in a Shop account beside it, the pay of helpers in Staff and Salary, and a formal invoice for other work in Invoices.'**
  String get tailorWhat;

  /// No description provided for @todayAfford.
  ///
  /// In en, this message translates to:
  /// **'Can I afford it opens your Bills, To-do and Subscriptions account, where the answer is.'**
  String get todayAfford;

  /// No description provided for @todayCash.
  ///
  /// In en, this message translates to:
  /// **'Cash in hand is the balance of all your cash books, with what came in and went out today. Each currency has its own sum.'**
  String get todayCash;

  /// No description provided for @todayDue.
  ///
  /// In en, this message translates to:
  /// **'Under it is what is due in every account: late, today, in the next 7 days and in the next 30 days. Tap a row to open it.'**
  String get todayDue;

  /// No description provided for @todayShort.
  ///
  /// In en, this message translates to:
  /// **'When you have less cash than there is to pay, late and in the next 7 days, a line says how much you are short. Money to collect is shown apart, because it may not come.'**
  String get todayShort;

  /// No description provided for @todayView.
  ///
  /// In en, this message translates to:
  /// **'It also lists accounts that you can only view. Nothing is written on this page.'**
  String get todayView;

  /// No description provided for @todayWhere.
  ///
  /// In en, this message translates to:
  /// **'Today is the first row of the menu, in every account. It shows all your accounts on one page.'**
  String get todayWhere;

  /// No description provided for @transfersBoth.
  ///
  /// In en, this message translates to:
  /// **'It writes a Cash Out and a matching Cash In. Changing one side changes both.'**
  String get transfersBoth;

  /// No description provided for @transfersOpen.
  ///
  /// In en, this message translates to:
  /// **'Transfer money, in the More menu of a cash book or in its Options in Accounts, moves money from one cash book to another.'**
  String get transfersOpen;

  /// A topic of the guide.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get transfersTitle;

  /// A heading above topics. The value is the name of an account type.
  ///
  /// In en, this message translates to:
  /// **'Using {type}'**
  String using(String type);

  /// The version of the app, such as "Version 2.4.0".
  ///
  /// In en, this message translates to:
  /// **'Version {number}'**
  String version(String number);

  /// A choice that opens a list.
  ///
  /// In en, this message translates to:
  /// **'All videos'**
  String get videoAll;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'General video'**
  String get videoGeneral;

  /// No description provided for @videoGeneralText.
  ///
  /// In en, this message translates to:
  /// **'The whole app and its account types'**
  String get videoGeneralText;

  /// No description provided for @videoMissing.
  ///
  /// In en, this message translates to:
  /// **'There is no video here yet.'**
  String get videoMissing;

  /// No description provided for @videoOffline.
  ///
  /// In en, this message translates to:
  /// **'The video needs internet.'**
  String get videoOffline;

  /// No description provided for @videoVoice.
  ///
  /// In en, this message translates to:
  /// **'The voice in this video is made by a computer.'**
  String get videoVoice;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Open in YouTube'**
  String get videoYouTube;
}

class _HelpTextsDelegate extends LocalizationsDelegate<HelpTexts> {
  const _HelpTextsDelegate();

  @override
  Future<HelpTexts> load(Locale locale) {
    return SynchronousFuture<HelpTexts>(lookupHelpTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_HelpTextsDelegate old) => false;
}

HelpTexts lookupHelpTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return HelpTextsEn();
  }

  throw FlutterError(
    'HelpTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
