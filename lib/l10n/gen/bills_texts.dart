import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'bills_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of BillsTexts
/// returned by `BillsTexts.of(context)`.
///
/// Applications need to include `BillsTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/bills_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: BillsTexts.localizationsDelegates,
///   supportedLocales: BillsTexts.supportedLocales,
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
/// be consistent with the languages listed in the BillsTexts.supportedLocales
/// property.
abstract class BillsTexts {
  BillsTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static BillsTexts of(BuildContext context) {
    return Localizations.of<BillsTexts>(context, BillsTexts)!;
  }

  static const LocalizationsDelegate<BillsTexts> delegate = _BillsTextsDelegate();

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

  /// An amount that is not known for sure.
  ///
  /// In en, this message translates to:
  /// **'about {amount}'**
  String about(String amount);

  /// A button: adds a bill or a thing to do.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'A bill or subscription'**
  String get addBill;

  /// No description provided for @addBillText.
  ///
  /// In en, this message translates to:
  /// **'Comes again and again, with what it costs a year'**
  String get addBillText;

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'A thing to do'**
  String get addThing;

  /// No description provided for @addThingText.
  ///
  /// In en, this message translates to:
  /// **'Buy, collect or pay, once or now and then'**
  String get addThingText;

  /// No description provided for @addTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want to add?'**
  String get addTitle;

  /// About a bill.
  ///
  /// In en, this message translates to:
  /// **'Ended on {date}. It is no longer due and its history stays here.'**
  String adviceEnded(String date);

  /// About a bill, from two days up.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} due days unpaid since {date}. Mark each paid or skip it.}}'**
  String adviceLate(int count, String date);

  /// About a bill, from two days up.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} due days unpaid since {date}: {amount}. Mark each paid or skip it.}}'**
  String adviceLateAmount(int count, String date, String amount);

  /// About a bill that is paid.
  ///
  /// In en, this message translates to:
  /// **'Nothing more is due.'**
  String get adviceNothingMore;

  /// About a bill: it is paid.
  ///
  /// In en, this message translates to:
  /// **'Paid.'**
  String get advicePaid;

  /// About a bill: it is paid.
  ///
  /// In en, this message translates to:
  /// **'Paid on {date}.'**
  String advicePaidOn(String date);

  /// About a bill.
  ///
  /// In en, this message translates to:
  /// **'Paused on {date}. Resume it to start again from the next due day.'**
  String advicePaused(String date);

  /// No description provided for @adviceToday.
  ///
  /// In en, this message translates to:
  /// **'Due today. Mark it paid once it is done.'**
  String get adviceToday;

  /// About a bill.
  ///
  /// In en, this message translates to:
  /// **'Unpaid since {date}.'**
  String adviceUnpaid(String date);

  /// About a bill.
  ///
  /// In en, this message translates to:
  /// **'Unpaid since {date}: {amount}.'**
  String adviceUnpaidAmount(String date, String amount);

  /// A title, a line in the list and a choice in a menu: whether the money is enough.
  ///
  /// In en, this message translates to:
  /// **'Can I afford it?'**
  String get afford;

  /// Beside an amount: the bills until that day.
  ///
  /// In en, this message translates to:
  /// **'Bills due'**
  String get affordBills;

  /// No description provided for @affordChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a cash book to see what is left.'**
  String get affordChoose;

  /// Beside an amount: what is in a cash book now.
  ///
  /// In en, this message translates to:
  /// **'In {cashBook} today'**
  String affordIn(String cashBook);

  /// Beside an amount. The last value is a day, such as "31 Dec" or "today".
  ///
  /// In en, this message translates to:
  /// **'{cashBook}, left by {day}'**
  String affordLeft(String cashBook, String day);

  /// Beside an amount. The value is a day, such as "31 Dec" or "today".
  ///
  /// In en, this message translates to:
  /// **'Left by {day}'**
  String affordLeftBy(String day);

  /// A choice: until when it is counted.
  ///
  /// In en, this message translates to:
  /// **'End of next month'**
  String get affordNextMonth;

  /// Under the sum.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill has no amount yet.} other{{count} bills have no amount yet.}}'**
  String affordNoAmount(int count);

  /// No description provided for @affordNoBook.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to see this.'**
  String get affordNoBook;

  /// Under the sum: things to buy, collect or pay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 with no day is not counted.} other{{count} with no day are not counted.}}'**
  String affordNoDay(int count);

  /// No description provided for @affordRepeats.
  ///
  /// In en, this message translates to:
  /// **'What repeats is counted on each of its days.'**
  String get affordRepeats;

  /// Beside an amount that is missing. The value is a day, such as "31 Dec" or "today".
  ///
  /// In en, this message translates to:
  /// **'Short by {day}'**
  String affordShortBy(String day);

  /// No description provided for @affordText.
  ///
  /// In en, this message translates to:
  /// **'This only reads the cash book. Nothing is written in it.'**
  String get affordText;

  /// A choice: until when it is counted.
  ///
  /// In en, this message translates to:
  /// **'End of this month'**
  String get affordThisMonth;

  /// The title of a calendar.
  ///
  /// In en, this message translates to:
  /// **'Up to'**
  String get affordUpTo;

  /// No description provided for @affordVaries.
  ///
  /// In en, this message translates to:
  /// **'A bill that varies counts what it usually comes to.'**
  String get affordVaries;

  /// The label of a list of cash books.
  ///
  /// In en, this message translates to:
  /// **'With the money in'**
  String get affordWith;

  /// Above an amount: what a bill costs in a month.
  ///
  /// In en, this message translates to:
  /// **'A month'**
  String get aMonth;

  /// A choice: opens a calendar.
  ///
  /// In en, this message translates to:
  /// **'Another day'**
  String get anotherDay;

  /// A message to someone who owes money. The value is a sentence.
  ///
  /// In en, this message translates to:
  /// **'Hello, a reminder: {line} Thank you.'**
  String askHello(String line);

  /// A message to someone who owes money. The last value is a sentence.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder: {line} Thank you.'**
  String askHelloName(String name, String line);

  /// A sentence of a message to someone who owes money. The value is such as: 500 for "Books".
  ///
  /// In en, this message translates to:
  /// **'{what} is to be collected.'**
  String askNoDay(String what);

  /// A sentence of a message to someone who owes money. The first value is such as: 500 for "Books".
  ///
  /// In en, this message translates to:
  /// **'{what} is to be collected on {date}.'**
  String askOn(String what, String date);

  /// The first part of a sentence such as: "Books" is to be collected today.
  ///
  /// In en, this message translates to:
  /// **'\"{thing}\"'**
  String askThing(String thing);

  /// A sentence of a message to someone who owes money. The value is such as: 500 for "Books".
  ///
  /// In en, this message translates to:
  /// **'{what} is to be collected today.'**
  String askToday(String what);

  /// A sentence of a message to someone who owes money. The value is such as: 500 for "Books".
  ///
  /// In en, this message translates to:
  /// **'{what} is to be collected tomorrow.'**
  String askTomorrow(String what);

  /// A sentence of a message to someone who owes money. The first value is such as: 500 for "Books".
  ///
  /// In en, this message translates to:
  /// **'{what} was to be collected on {date}.'**
  String askWas(String what, String date);

  /// The first part of a sentence such as: 500 for "Books" is to be collected today.
  ///
  /// In en, this message translates to:
  /// **'{amount} for \"{thing}\"'**
  String askWhat(String amount, String thing);

  /// It cost just what was planned.
  ///
  /// In en, this message translates to:
  /// **'As planned'**
  String get asPlanned;

  /// Above an amount: what a bill costs in a year.
  ///
  /// In en, this message translates to:
  /// **'A year'**
  String get aYear;

  /// Something that is paid again and again. A title, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get bill;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'About how much (optional)'**
  String get billAbout;

  /// No description provided for @billAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount, or choose Varies'**
  String get billAmountMissing;

  /// No description provided for @billBelowZero.
  ///
  /// In en, this message translates to:
  /// **'The amount cannot be below zero'**
  String get billBelowZero;

  /// No description provided for @billDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete bill'**
  String get billDelete;

  /// Before a bill is deleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The bill and its history of 1 payment will be removed from this account. Cash Out lines it wrote stay in their cash books. To keep the history, end the bill instead.} other{The bill and its history of {count} payments will be removed from this account. Cash Out lines it wrote stay in their cash books. To keep the history, end the bill instead.}}'**
  String billDeleteLines(int count);

  /// No description provided for @billDeleteText.
  ///
  /// In en, this message translates to:
  /// **'The bill will be removed from this account.'**
  String get billDeleteText;

  /// A heading above a date.
  ///
  /// In en, this message translates to:
  /// **'Due on'**
  String get billDueOn;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount each time'**
  String get billEach;

  /// No description provided for @billEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit bill'**
  String get billEdit;

  /// No description provided for @billEditHelp.
  ///
  /// In en, this message translates to:
  /// **'A new amount counts from the next payment. Past payments keep theirs.'**
  String get billEditHelp;

  /// A button, and a choice in a menu: the bill does not come any more.
  ///
  /// In en, this message translates to:
  /// **'End bill'**
  String get billEnd;

  /// The label of a list of numbers of months, such as "3 months".
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get billEvery;

  /// A heading above a date.
  ///
  /// In en, this message translates to:
  /// **'First due'**
  String get billFirstDue;

  /// A choice: the amount is the same each time.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get billFixed;

  /// No description provided for @billLastDay.
  ///
  /// In en, this message translates to:
  /// **'On the last day of every month'**
  String get billLastDay;

  /// After "Every month on the 3rd."
  ///
  /// In en, this message translates to:
  /// **'This applies from this due day on. Past payments keep theirs.'**
  String get billMoved;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Bill name'**
  String get billName;

  /// No description provided for @billNameHint.
  ///
  /// In en, this message translates to:
  /// **'Electricity, Internet, Netflix'**
  String get billNameHint;

  /// No description provided for @billNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give the bill a name'**
  String get billNameMissing;

  /// No description provided for @billNew.
  ///
  /// In en, this message translates to:
  /// **'New bill'**
  String get billNew;

  /// No description provided for @billNewer.
  ///
  /// In en, this message translates to:
  /// **'This bill repeats in a way only a newer Cash Flow knows. Update the app to change it.'**
  String get billNewer;

  /// A heading above a date.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get billNextDue;

  /// No description provided for @billNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Customer number, how you pay it'**
  String get billNoteHint;

  /// No description provided for @billNotNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get billNotNumber;

  /// A choice in a menu: the bill does not come for a while.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get billPause;

  /// When the reminders of a bill come.
  ///
  /// In en, this message translates to:
  /// **'The day before the due day, then on the day, and every day while it is overdue.'**
  String get billRemindBefore;

  /// When the reminders of a bill come, from two days up.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{{days} days before the due day, then on the day, and every day while it is overdue.}}'**
  String billRemindDays(int days);

  /// When the reminders of a bill come.
  ///
  /// In en, this message translates to:
  /// **'On the due day, and every day while it is overdue.'**
  String get billRemindOn;

  /// When the reminders of a bill come.
  ///
  /// In en, this message translates to:
  /// **'A week before the due day, then on the day, and every day while it is overdue.'**
  String get billRemindWeek;

  /// A button, and a choice in a menu: a paused bill goes on.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get billResume;

  /// Above a number or an amount, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get bills;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add bill'**
  String get billSave;

  /// After "Every month on the 31st."
  ///
  /// In en, this message translates to:
  /// **'In shorter months, on the last day.'**
  String get billShortMonths;

  /// A heading above bills to choose from.
  ///
  /// In en, this message translates to:
  /// **'Quick start'**
  String get billStart;

  /// A button, and a choice in a menu: a bill that has ended goes on.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get billStartAgain;

  /// A choice, and in place of an amount: the amount is not the same each time.
  ///
  /// In en, this message translates to:
  /// **'Varies'**
  String get billVaries;

  /// No description provided for @billVariesHelp.
  ///
  /// In en, this message translates to:
  /// **'Each payment asks for what it came to. The totals use the average of the last three.'**
  String get billVariesHelp;

  /// On a thing that is done.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get bought;

  /// A category of bills.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get categoryApps;

  /// A category of bills.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get categoryElectricity;

  /// A category of bills.
  ///
  /// In en, this message translates to:
  /// **'Gas'**
  String get categoryGas;

  /// A category of bills.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get categoryGym;

  /// A category of bills.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get categoryInsurance;

  /// A category of bills.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get categoryInternet;

  /// A category of bills.
  ///
  /// In en, this message translates to:
  /// **'Loan or card'**
  String get categoryLoan;

  /// A category of bills.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get categoryPhone;

  /// A category of bills.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get categoryRent;

  /// A category of bills: all that fits no other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryRest;

  /// A category of bills.
  ///
  /// In en, this message translates to:
  /// **'School fees'**
  String get categorySchool;

  /// A category of bills: films and music.
  ///
  /// In en, this message translates to:
  /// **'Streaming'**
  String get categoryStreaming;

  /// A category of bills.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get categoryWater;

  /// About the payments of a bill.
  ///
  /// In en, this message translates to:
  /// **'The last payment was {amount} less than the one before.'**
  String changeLess(String amount);

  /// About the payments of a bill.
  ///
  /// In en, this message translates to:
  /// **'The last payment was {amount} ({percent}%) less than the one before.'**
  String changeLessPercent(String amount, int percent);

  /// About the payments of a bill.
  ///
  /// In en, this message translates to:
  /// **'The last payment was {amount} more than the one before.'**
  String changeMore(String amount);

  /// About the payments of a bill.
  ///
  /// In en, this message translates to:
  /// **'The last payment was {amount} ({percent}%) more than the one before.'**
  String changeMorePercent(String amount, int percent);

  /// About the payments of a bill: two amounts.
  ///
  /// In en, this message translates to:
  /// **'Lowest {low}, highest {high}.'**
  String changeRange(String low, String high);

  /// No description provided for @changeSame.
  ///
  /// In en, this message translates to:
  /// **'The last payment was the same as the one before.'**
  String get changeSame;

  /// Beside an amount: what all bills cost in a month.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get costMonth;

  /// Beside a bar: bills without a category.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get costNoCategory;

  /// Under what all bills cost: how many of them are paused.
  ///
  /// In en, this message translates to:
  /// **'{count} paused'**
  String costPaused(int count);

  /// Under what all bills cost: how many of them come again.
  ///
  /// In en, this message translates to:
  /// **'{count} repeating'**
  String costRepeating(int count);

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Your bills cost'**
  String get costTitle;

  /// In place of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount varies'**
  String get costVaries;

  /// An amount that is not the same each time.
  ///
  /// In en, this message translates to:
  /// **'Varies, about {amount}'**
  String costVariesAbout(String amount);

  /// Read aloud for a day of the calendar.
  ///
  /// In en, this message translates to:
  /// **'{date}, nothing'**
  String dayNothing(String date);

  /// Read aloud for a day of the calendar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{date}, {count} to see}}'**
  String dayThings(int count, String date);

  /// A notice on the phone: another member did these.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{name} finished {count} things: {things}}}'**
  String doneMany(int count, String name, String things);

  /// A notice on the phone, from four things up.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{name} finished {count} things: {things} and more}}'**
  String doneMore(int count, String name, String things);

  /// A notice on the phone: another member did this.
  ///
  /// In en, this message translates to:
  /// **'{name} finished: {thing}'**
  String doneOne(String name, String thing);

  /// A button: the thing will not be done.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get drop;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Dropped: {thing}.'**
  String dropDone(String thing);

  /// A button: it still comes again.
  ///
  /// In en, this message translates to:
  /// **'Only this one'**
  String get dropOne;

  /// On a thing that will not be done.
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get dropped;

  /// On a thing. The value is such as "today" or "3 Jan".
  ///
  /// In en, this message translates to:
  /// **'Dropped {day}'**
  String droppedDay(String day);

  /// The value is day, week, month or year: a code.
  ///
  /// In en, this message translates to:
  /// **'{every, select, day{It comes every day. Drop only this one, or stop it for good?} week{It comes every week. Drop only this one, or stop it for good?} month{It comes every month. Drop only this one, or stop it for good?} other{It comes every year. Drop only this one, or stop it for good?}}'**
  String dropRepeats(String every);

  /// A button: it does not come again.
  ///
  /// In en, this message translates to:
  /// **'Stop it'**
  String get dropStop;

  /// No description provided for @dropText.
  ///
  /// In en, this message translates to:
  /// **'It will not be done. It moves to Done, marked as dropped, and leaves the totals.'**
  String get dropText;

  /// No description provided for @dropTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop this?'**
  String get dropTitle;

  /// A bill for a home. It can become the name of one.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get electricity;

  /// On a bill, and a heading above such bills: it does not come any more.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get ended;

  /// No description provided for @endText.
  ///
  /// In en, this message translates to:
  /// **'It is no longer due and you are not reminded about it. Every payment stays in its history.'**
  String get endText;

  /// The title of a question.
  ///
  /// In en, this message translates to:
  /// **'End {bill}?'**
  String endTitle(String bill);

  /// When a bill comes. The value is such as "the 3rd" or "the last day".
  ///
  /// In en, this message translates to:
  /// **'Every month on {day}'**
  String everyMonthOn(String day);

  /// How often a bill comes, from two months up.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Every {count} months}}'**
  String everyMonths(int count);

  /// When a bill comes, from two months up. The last value is such as "the 3rd" or "the last day".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Every {count} months on {day}}}'**
  String everyMonthsOn(int count, String day);

  /// When a bill comes. The value is the name of a day, such as Monday.
  ///
  /// In en, this message translates to:
  /// **'Every {day}'**
  String everyWeekOn(String day);

  /// When a bill comes.
  ///
  /// In en, this message translates to:
  /// **'Every year on the last day of February'**
  String get everyYearFebruary;

  /// When a bill comes. The value is a day and a month.
  ///
  /// In en, this message translates to:
  /// **'Every year on {date}'**
  String everyYearOn(String date);

  /// A title and a button: the thing is done.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @finishAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount, or 0'**
  String get finishAmountMissing;

  /// Under the amount: two amounts.
  ///
  /// In en, this message translates to:
  /// **'{amount} collected before, {left} left'**
  String finishCollectedBefore(String amount, String left);

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Collected now'**
  String get finishCollectedNow;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'What it really cost'**
  String get finishCost;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Finished: {thing}.'**
  String finishDone(String thing);

  /// On a thing that is done, above a number, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// On a thing that is done. The value is such as "today" or "3 Jan".
  ///
  /// In en, this message translates to:
  /// **'Finished {day}'**
  String finishedDay(String day);

  /// On a thing that is done. The first value is such as "today" or "3 Jan".
  ///
  /// In en, this message translates to:
  /// **'Finished {day} by {name}'**
  String finishedDayBy(String day, String name);

  /// On a thing that is done. The value is such as "today" or "3 Jan".
  ///
  /// In en, this message translates to:
  /// **'Finished {day} by you'**
  String finishedDayYou(String day);

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'Finish it'**
  String get finishIt;

  /// Under the amount.
  ///
  /// In en, this message translates to:
  /// **'{amount} less than planned.'**
  String finishLess(String amount);

  /// Under the amount.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than planned.'**
  String finishMore(String amount);

  /// No description provided for @finishNoCashBook.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get finishNoCashBook;

  /// Under the amount.
  ///
  /// In en, this message translates to:
  /// **'{amount} is not collected.'**
  String finishNotCollected(String amount);

  /// No description provided for @finishNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to finish'**
  String get finishNothing;

  /// No description provided for @finishNothingLeft.
  ///
  /// In en, this message translates to:
  /// **'Nothing is left after this, so it is finished.'**
  String get finishNothingLeft;

  /// No description provided for @finishNothingText.
  ///
  /// In en, this message translates to:
  /// **'This was finished or removed on another device.'**
  String get finishNothingText;

  /// Under the amount: two amounts.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid before, {left} left'**
  String finishPaidBefore(String amount, String left);

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get finishPaidNow;

  /// A short notice: two amounts.
  ///
  /// In en, this message translates to:
  /// **'{amount} recorded. {left} left.'**
  String finishPartDone(String amount, String left);

  /// No description provided for @finishPartMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount of this part'**
  String get finishPartMissing;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Record this part'**
  String get finishPartSave;

  /// Under the amount.
  ///
  /// In en, this message translates to:
  /// **'Planned {amount}'**
  String finishPlanned(String amount);

  /// No description provided for @finishRecord.
  ///
  /// In en, this message translates to:
  /// **'Also record in a cash book'**
  String get finishRecord;

  /// The value is Cash In or Cash Out.
  ///
  /// In en, this message translates to:
  /// **'As {kind}, an ordinary line there. Undo takes the line away too.'**
  String finishRecordText(String kind);

  /// Under the amount of a part.
  ///
  /// In en, this message translates to:
  /// **'{amount} is left after this.'**
  String finishStillLeft(String amount);

  /// A bill for a home. It can become the name of one.
  ///
  /// In en, this message translates to:
  /// **'Gas'**
  String get gas;

  /// No description provided for @guideAdd.
  ///
  /// In en, this message translates to:
  /// **'Press here to add your first bill, such as rent, electricity or the internet.'**
  String get guideAdd;

  /// No description provided for @guideAddThing.
  ///
  /// In en, this message translates to:
  /// **'Now a thing to do: something to buy, collect or pay. Press Add again.'**
  String get guideAddThing;

  /// No description provided for @guideAfford.
  ///
  /// In en, this message translates to:
  /// **'Choose a cash book here, and see what is left after all of it.'**
  String get guideAfford;

  /// No description provided for @guideAmount.
  ///
  /// In en, this message translates to:
  /// **'Type how much you pay each time. If that changes, such as for electricity, choose Varies.'**
  String get guideAmount;

  /// No description provided for @guideBill.
  ///
  /// In en, this message translates to:
  /// **'A bill comes again and again. Press it.'**
  String get guideBill;

  /// No description provided for @guideDone.
  ///
  /// In en, this message translates to:
  /// **'When a bill is paid or a thing is done, press here. It can record the money in your cash book too.'**
  String get guideDone;

  /// No description provided for @guideDue.
  ///
  /// In en, this message translates to:
  /// **'This is the day it is first due. Press it to choose another day, or go on.'**
  String get guideDue;

  /// No description provided for @guideHere.
  ///
  /// In en, this message translates to:
  /// **'Here is your bill, with the day it is due. Press it to see its payments or change it.'**
  String get guideHere;

  /// No description provided for @guideKeep.
  ///
  /// In en, this message translates to:
  /// **'Press to keep it.'**
  String get guideKeep;

  /// No description provided for @guideName.
  ///
  /// In en, this message translates to:
  /// **'Type what the bill is called.'**
  String get guideName;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to save the bill. You are reminded before it is due.'**
  String get guideSave;

  /// No description provided for @guideThing.
  ///
  /// In en, this message translates to:
  /// **'This time choose a thing to do.'**
  String get guideThing;

  /// No description provided for @guideThingAmount.
  ///
  /// In en, this message translates to:
  /// **'Type what you think it will be. You can leave this out, and choose a day under it.'**
  String get guideThingAmount;

  /// No description provided for @guideTitle.
  ///
  /// In en, this message translates to:
  /// **'Type what it is, such as school shoes. Above it, choose Buy, Collect, Pay or Other.'**
  String get guideTitle;

  /// No description provided for @guideTotals.
  ///
  /// In en, this message translates to:
  /// **'What there is to pay, to buy and to collect, all together. Press one to see only those.'**
  String get guideTotals;

  /// A bill for a home. It can become the name of one.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get gym;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Add a bill or subscription'**
  String get homeAddBill;

  /// Shown when the mouse rests on Add. Ctrl+I is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Add a bill or a thing to do (Ctrl+I)'**
  String get homeAddHint;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Add a thing to do'**
  String get homeAddThing;

  /// No description provided for @homeAllDone.
  ///
  /// In en, this message translates to:
  /// **'Everything here is done already.'**
  String get homeAllDone;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{bill} has ended.'**
  String homeBillEnded(String bill);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{bill} is already paid.'**
  String homeBillPaid(String bill);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{bill} is paused. Resume it first.'**
  String homeBillPaused(String bill);

  /// A button: a bill is paid, or a thing is done.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get homeDone;

  /// Shown when the mouse rests on Mark done. Ctrl+O is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'A bill is paid, or a thing is done (Ctrl+O)'**
  String get homeDoneHint;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Never miss a bill, or a thing to do'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add your bills and subscriptions, and what you plan to buy, must collect or have to pay. You are reminded before each one, see what it all comes to, and can keep the money in your cash book too.'**
  String get homeEmptyText;

  /// No description provided for @homeGone.
  ///
  /// In en, this message translates to:
  /// **'That is no longer here.'**
  String get homeGone;

  /// No description provided for @homeNothingChosen.
  ///
  /// In en, this message translates to:
  /// **'Nothing chosen'**
  String get homeNothingChosen;

  /// No description provided for @homeNothingChosenText.
  ///
  /// In en, this message translates to:
  /// **'Choose one from the list to see it here.'**
  String get homeNothingChosenText;

  /// No description provided for @homeNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due right now.'**
  String get homeNothingDue;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{thing} is already dropped.'**
  String homeThingDropped(String thing);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{thing} is already finished.'**
  String homeThingFinished(String thing);

  /// A mark on a thing to do, and a switch.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get important;

  /// A bill for a home. It can become the name of one.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get internet;

  /// A kind of thing to do.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get kindBuy;

  /// A kind of thing to do: money from someone.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get kindCollect;

  /// A kind of thing to do: none of buy, collect and pay.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get kindOther;

  /// A kind of thing to do.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get kindPay;

  /// A reminder with its amount at the end, such as "Due today: Internet, 2,500".
  ///
  /// In en, this message translates to:
  /// **'{line}, {amount}'**
  String lineAmount(String line, String amount);

  /// Under a payment. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Cash Out line deleted from {cashBook}'**
  String lineDeleted(String cashBook);

  /// Under a payment: it is a line in a cash book that is not on this device.
  ///
  /// In en, this message translates to:
  /// **'Cash Out in another cash book'**
  String get lineElsewhere;

  /// A thing to do with its person, such as "Collect the deposit from Ali".
  ///
  /// In en, this message translates to:
  /// **'{thing} from {name}'**
  String lineFrom(String thing, String name);

  /// Under a payment. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Cash Out in {cashBook}'**
  String lineIn(String cashBook);

  /// A line of the page Today, for a bill with several due days unpaid. The first value is such as "Overdue by 63 days: Internet".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{line}, {count} payments, {amount} in all}}'**
  String lineLate(int count, String line, String amount);

  /// A thing to do with its person, such as "Pay the repair to Ali".
  ///
  /// In en, this message translates to:
  /// **'{thing} to {name}'**
  String lineTo(String thing, String name);

  /// A thing to do with its person, such as "Buy school shoes, Sara".
  ///
  /// In en, this message translates to:
  /// **'{thing}, {name}'**
  String lineWith(String thing, String name);

  /// A button: no longer shows a single day.
  ///
  /// In en, this message translates to:
  /// **'All days'**
  String get listAllDays;

  /// No description provided for @listAllDone.
  ///
  /// In en, this message translates to:
  /// **'Everything is done.'**
  String get listAllDone;

  /// A heading above what falls on a day of the calendar.
  ///
  /// In en, this message translates to:
  /// **'On this day'**
  String get listDay;

  /// No description provided for @listDayNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing falls on this day any more.'**
  String get listDayNothing;

  /// A choice: shows what is over.
  ///
  /// In en, this message translates to:
  /// **'Done and paid'**
  String get listDone;

  /// No description provided for @listDoneNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing is done or paid yet.'**
  String get listDoneNothing;

  /// A choice in a list of people.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get listEveryone;

  /// No description provided for @listFoundNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing found here.'**
  String get listFoundNothing;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get markPaid;

  /// A bill for a home: a mobile phone. It can become the name of one.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// On an arrow.
  ///
  /// In en, this message translates to:
  /// **'Month after'**
  String get monthAfter;

  /// On an arrow.
  ///
  /// In en, this message translates to:
  /// **'Month before'**
  String get monthBefore;

  /// Under the calendar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}}'**
  String monthBills(int count);

  /// Under the calendar. The value is a month and a year.
  ///
  /// In en, this message translates to:
  /// **'Nothing falls in {month}.'**
  String monthNothing(String month);

  /// Beside a colour of the calendar.
  ///
  /// In en, this message translates to:
  /// **'Paid or done'**
  String get monthPaid;

  /// From two months up.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} months}}'**
  String months(int count);

  /// Under the calendar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing to do} other{{count} things to do}}'**
  String monthThings(int count);

  /// A title and a button: a calendar with what is due.
  ///
  /// In en, this message translates to:
  /// **'Month view'**
  String get monthView;

  /// About a bill.
  ///
  /// In en, this message translates to:
  /// **'Next due {date}.'**
  String nextDue(String date);

  /// After "Finished: Water the plants." The value is such as "tomorrow" or "3 Jan".
  ///
  /// In en, this message translates to:
  /// **'The next one is {day}.'**
  String nextOne(String day);

  /// A choice of a day.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @noDayNoReminder.
  ///
  /// In en, this message translates to:
  /// **'With no day it does not remind.'**
  String get noDayNoReminder;

  /// No description provided for @noReminder.
  ///
  /// In en, this message translates to:
  /// **'It does not remind.'**
  String get noReminder;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// A choice: a bill that comes a single time.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get once;

  /// When a bill comes.
  ///
  /// In en, this message translates to:
  /// **'Once, on {date}'**
  String onceOn(String date);

  /// No description provided for @onlyThisOne.
  ///
  /// In en, this message translates to:
  /// **'Only this one. The ones after it keep their days.'**
  String get onlyThisOne;

  /// More than was planned.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String over(String amount);

  /// Above an amount: more than was planned.
  ///
  /// In en, this message translates to:
  /// **'Over the plan'**
  String get overPlan;

  /// Under a payment: the day it was paid.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String paidOnDay(String date);

  /// A heading above a chart.
  ///
  /// In en, this message translates to:
  /// **'How the amount changed'**
  String get paneChanges;

  /// Before a bill is deleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The bill and its history of 1 payment will be removed. Cash Out lines it wrote stay in their cash books. To keep the history, end the bill instead.} other{The bill and its history of {count} payments will be removed. Cash Out lines it wrote stay in their cash books. To keep the history, end the bill instead.}}'**
  String paneDeleteLines(int count);

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'each time'**
  String get paneEach;

  /// No description provided for @paneGone.
  ///
  /// In en, this message translates to:
  /// **'This bill was deleted from the account.'**
  String get paneGone;

  /// No description provided for @paneNothingPaid.
  ///
  /// In en, this message translates to:
  /// **'Nothing paid yet.'**
  String get paneNothingPaid;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid in all'**
  String get panePaidInAll;

  /// A button that shows when the reminders of a bill come.
  ///
  /// In en, this message translates to:
  /// **'Reminds you the day before and on the day, then while overdue'**
  String get paneRemindBefore;

  /// A button that shows when the reminders of a bill come, from two days up.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{Reminds you {days} days before and on the day, then while overdue}}'**
  String paneRemindDays(int days);

  /// A button that shows when the reminders of a bill come.
  ///
  /// In en, this message translates to:
  /// **'Reminds you on the day, then while overdue'**
  String get paneRemindOn;

  /// A button that shows when the reminders of a bill come.
  ///
  /// In en, this message translates to:
  /// **'Reminds you a week before and on the day, then while overdue'**
  String get paneRemindWeek;

  /// Under an amount that is not the same each time.
  ///
  /// In en, this message translates to:
  /// **'varies, about this each time'**
  String get paneVaries;

  /// A title and a button: a part of the money is paid or collected now.
  ///
  /// In en, this message translates to:
  /// **'Part of it'**
  String get part;

  /// Under a part. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its line was deleted in {cashBook}'**
  String partLineDeleted(String cashBook);

  /// Before a part is taken back. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its line in {cashBook} goes too.'**
  String partLineGoes(String cashBook);

  /// Under a part. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Also in {cashBook}'**
  String partLineIn(String cashBook);

  /// Before a part is taken back.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date} no longer counts.'**
  String partText(String amount, String date);

  /// No description provided for @partTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this part?'**
  String get partTitle;

  /// On a bill, and a heading above such bills: it does not come for a while.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get payAmount;

  /// No description provided for @payAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter what you paid'**
  String get payAmountMissing;

  /// No description provided for @payChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a bill'**
  String get payChoose;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Paid: {bill}.'**
  String payDone(String bill);

  /// In a short notice, in place of the name of a bill that is gone, such as "Paid: bill."
  ///
  /// In en, this message translates to:
  /// **'bill'**
  String get payDoneBill;

  /// Before a bill is marked as paid.
  ///
  /// In en, this message translates to:
  /// **'Paying early. The next due day becomes {date}.'**
  String payEarly(String date);

  /// No description provided for @payLast.
  ///
  /// In en, this message translates to:
  /// **'This bill comes once, so nothing more is due after this.'**
  String get payLast;

  /// Under the amount.
  ///
  /// In en, this message translates to:
  /// **'Last time {amount} on {date}'**
  String payLastTime(String amount, String date);

  /// No description provided for @payLineText.
  ///
  /// In en, this message translates to:
  /// **'An ordinary line in a cash book. Undo takes it away again.'**
  String get payLineText;

  /// Under the title of a payment.
  ///
  /// In en, this message translates to:
  /// **'{bill}, due {date}'**
  String paymentDue(String bill, String date);

  /// Under the title of a payment.
  ///
  /// In en, this message translates to:
  /// **'Paid on {date}'**
  String paymentPaidOn(String date);

  /// A bill was skipped on this due day.
  ///
  /// In en, this message translates to:
  /// **'Skipped {date}'**
  String paymentSkipped(String date);

  /// Before a bill is marked as paid.
  ///
  /// In en, this message translates to:
  /// **'The next due day becomes {date}.'**
  String payNext(String date);

  /// No description provided for @payNoCashBook.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker to keep bills in a cash book too.'**
  String get payNoCashBook;

  /// Before a bill is marked as paid, from two days up.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} due days are unpaid. This pays the oldest, from {date}.}}'**
  String payOldest(int count, String date);

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get payOn;

  /// No description provided for @payVaries.
  ///
  /// In en, this message translates to:
  /// **'This bill varies: enter what this one came to'**
  String get payVaries;

  /// Under what all bills cost in a month.
  ///
  /// In en, this message translates to:
  /// **'{amount} a year'**
  String perYear(String amount);

  /// A thing to do, such as "Buy school shoes".
  ///
  /// In en, this message translates to:
  /// **'Buy {thing}'**
  String phraseBuy(String thing);

  /// A thing to do, such as "Collect the deposit".
  ///
  /// In en, this message translates to:
  /// **'Collect {thing}'**
  String phraseCollect(String thing);

  /// A thing to do, such as "Pay the electrician".
  ///
  /// In en, this message translates to:
  /// **'Pay {thing}'**
  String phrasePay(String thing);

  /// Above an amount, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get planned;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Put off: {thing}'**
  String putOff(String thing);

  /// A short notice. The last value is such as "tomorrow" or "tomorrow, 06:00 PM".
  ///
  /// In en, this message translates to:
  /// **'{thing}: put off to {day}'**
  String putOffDone(String thing, String day);

  /// The title of a calendar.
  ///
  /// In en, this message translates to:
  /// **'Put off to'**
  String get putOffTo;

  /// The value is Buy, Collect, Pay or Other.
  ///
  /// In en, this message translates to:
  /// **'Money is already collected for this. Take its parts back first to make it {kind}.'**
  String refusedCollected(String kind);

  /// No description provided for @refusedDropped.
  ///
  /// In en, this message translates to:
  /// **'This was dropped. Bring it back first.'**
  String get refusedDropped;

  /// No description provided for @refusedFinished.
  ///
  /// In en, this message translates to:
  /// **'This is already finished.'**
  String get refusedFinished;

  /// No description provided for @refusedGone.
  ///
  /// In en, this message translates to:
  /// **'This is no longer here.'**
  String get refusedGone;

  /// No description provided for @refusedOpen.
  ///
  /// In en, this message translates to:
  /// **'This is already open.'**
  String get refusedOpen;

  /// The value is Buy, Collect, Pay or Other.
  ///
  /// In en, this message translates to:
  /// **'Money is already paid for this. Take its parts back first to make it {kind}.'**
  String refusedPaid(String kind);

  /// No description provided for @refusedStep.
  ///
  /// In en, this message translates to:
  /// **'This step is no longer here.'**
  String get refusedStep;

  /// A choice: a reminder one day before something is due.
  ///
  /// In en, this message translates to:
  /// **'The day before'**
  String get remindBefore;

  /// A choice: a reminder some days before something is due.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{{days} days before}}'**
  String remindDays(int days);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get remindMe;

  /// A choice: a reminder on the day something is due.
  ///
  /// In en, this message translates to:
  /// **'On the day'**
  String get remindOn;

  /// When a reminder comes.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Reminds at {time}.} =1{Reminds at {time}, and the day before.} other{Reminds at {time}, and {days} days before.}}'**
  String remindsAt(int days, String time);

  /// When a reminder comes.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Reminds that morning.} =1{Reminds that morning, and the day before.} other{Reminds that morning, and {days} days before.}}'**
  String remindsMorning(int days);

  /// A choice: a reminder a week before something is due.
  ///
  /// In en, this message translates to:
  /// **'A week before'**
  String get remindWeek;

  /// A bill for a home. It can become the name of one.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get rent;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Open it again'**
  String get reopen;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Open again.'**
  String get reopenDone;

  /// A short notice. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Open again. Its line in {cashBook} stays: you cannot change that cash book.'**
  String reopenStays(String cashBook);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Undo, open it again'**
  String get reopenUndo;

  /// A choice: how often a thing comes.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get repeatDay;

  /// A choice: how often a thing comes.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get repeatMonth;

  /// A choice: a bill that comes every two months or more.
  ///
  /// In en, this message translates to:
  /// **'Every few months'**
  String get repeatMonths;

  /// A choice: it does not come again.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get repeatNever;

  /// A heading, and the head of a column: how often a bill comes.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get repeats;

  /// A choice: how often a thing comes.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get repeatWeek;

  /// A choice: how often a thing comes.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get repeatYear;

  /// In a column of months: everything later than the last one.
  ///
  /// In en, this message translates to:
  /// **'After that'**
  String get reportAfter;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Bought and paid'**
  String get reportBoughtPaid;

  /// A heading above a table.
  ///
  /// In en, this message translates to:
  /// **'By kind'**
  String get reportByKind;

  /// No description provided for @reportComingNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing with an amount is coming up.'**
  String get reportComingNothing;

  /// Under the title of a report.
  ///
  /// In en, this message translates to:
  /// **'As of {date}. What repeats is counted on each of its days, for a year.'**
  String reportComingText(String date);

  /// No description provided for @reportCostNothing.
  ///
  /// In en, this message translates to:
  /// **'No bills that repeat yet. Paused and ended bills cost nothing.'**
  String get reportCostNothing;

  /// No description provided for @reportCostText.
  ///
  /// In en, this message translates to:
  /// **'Bills that repeat, as they stand today'**
  String get reportCostText;

  /// Above an amount, and the head of a column: what comes in less what goes out.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get reportDifference;

  /// The value is a period, such as "December 2026".
  ///
  /// In en, this message translates to:
  /// **'Nothing with an amount was finished in {period}.'**
  String reportFinishedNothing(String period);

  /// The head of a column: bill, buy, collect or pay.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get reportKind;

  /// No description provided for @reportMonthNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due, paid or done this month.'**
  String get reportMonthNothing;

  /// A heading above a table.
  ///
  /// In en, this message translates to:
  /// **'One by one'**
  String get reportOneByOne;

  /// The head of a column: how far it was from the plan.
  ///
  /// In en, this message translates to:
  /// **'Over or under'**
  String get reportOverUnder;

  /// Above an amount, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Per month'**
  String get reportPerMonth;

  /// Above an amount, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Per year'**
  String get reportPerYear;

  /// The head of a column: what it came to in the end.
  ///
  /// In en, this message translates to:
  /// **'Real'**
  String get reportReal;

  /// The head of a column: paid, due or late.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get reportStatus;

  /// The head of a column: the name of a bill or a thing.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get reportWhat;

  /// On a payment, after the day it was made.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String rowDue(String date);

  /// Under a thing, after its day: who has to pay it.
  ///
  /// In en, this message translates to:
  /// **'from {name}'**
  String rowFrom(String name);

  /// On a bill that is paid: the day it is due again.
  ///
  /// In en, this message translates to:
  /// **'next {date}'**
  String rowNext(String date);

  /// Beside what is left: the whole amount.
  ///
  /// In en, this message translates to:
  /// **'of {planned}'**
  String rowOf(String planned);

  /// Under a thing, after its day: how often it comes. The value is day, week, month or year: a code.
  ///
  /// In en, this message translates to:
  /// **'{every, select, day{every day} week{every week} month{every month} other{every year}}'**
  String rowRepeats(String every);

  /// On a bill that was skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped, was due {date}'**
  String rowSkipped(String date);

  /// Under a thing: how many of its smaller parts are done.
  ///
  /// In en, this message translates to:
  /// **'{done} of {count} steps'**
  String rowSteps(int done, int count);

  /// Under a thing, after its day: who gets the money.
  ///
  /// In en, this message translates to:
  /// **'to {name}'**
  String rowTo(String name);

  /// On a bill: how many of its due days are not paid, from two up.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} unpaid}}'**
  String rowUnpaid(int count);

  /// On a bill whose amount is not the same each time. The value is such as Monthly.
  ///
  /// In en, this message translates to:
  /// **'{every}, varies'**
  String rowVaries(String every);

  /// The beginning of a reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Late by 1 day} other{Late by {days} days}}'**
  String sayLate(int days);

  /// The beginning of a reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Today at {time}'**
  String sayTodayAt(String time);

  /// The beginning of a reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow at {time}'**
  String sayTomorrowAt(String time);

  /// A bill for a home. It can become the name of one.
  ///
  /// In en, this message translates to:
  /// **'School fees'**
  String get schoolFees;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Skipped: {bill}.'**
  String skipDone(String bill);

  /// On a bill: this due day was not paid and does not count.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @skipText.
  ///
  /// In en, this message translates to:
  /// **'It is not paid and no longer due, and you are not reminded about it. Undo brings it back.'**
  String get skipText;

  /// The title of a question.
  ///
  /// In en, this message translates to:
  /// **'Skip {bill} due {date}?'**
  String skipTitle(String bill, String date);

  /// On things without a day, and above them.
  ///
  /// In en, this message translates to:
  /// **'Some day'**
  String get someDay;

  /// A heading: the smaller parts of a thing to do.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get steps;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get takeBack;

  /// Before a thing is deleted. The value is one cash book or more.
  ///
  /// In en, this message translates to:
  /// **'What it recorded in {cashBooks} stays there.'**
  String thingDeleteLines(String cashBooks);

  /// No description provided for @thingDeleteText.
  ///
  /// In en, this message translates to:
  /// **'It goes from the list and from the reports. To keep it, drop it instead.'**
  String get thingDeleteText;

  /// No description provided for @thingDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this?'**
  String get thingDeleteTitle;

  /// Under a thing: who has to pay it.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String thingFrom(String name);

  /// No description provided for @thingGone.
  ///
  /// In en, this message translates to:
  /// **'Not here'**
  String get thingGone;

  /// No description provided for @thingGoneText.
  ///
  /// In en, this message translates to:
  /// **'This is no longer here.'**
  String get thingGoneText;

  /// On a thing that is late: the day it was due.
  ///
  /// In en, this message translates to:
  /// **'Late, {day}'**
  String thingLate(String day);

  /// Beside an amount: what is still to pay or to collect.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get thingLeft;

  /// Under a thing: who gets the money.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String thingTo(String name);

  /// A choice of a time.
  ///
  /// In en, this message translates to:
  /// **'This evening'**
  String get thisEvening;

  /// A heading above what is due.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// A short notice: a smaller part is done.
  ///
  /// In en, this message translates to:
  /// **'{step}: ticked'**
  String tickDone(String step);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Record {amount}'**
  String tickRecord(String amount);

  /// Above an amount or things: what is planned to be bought.
  ///
  /// In en, this message translates to:
  /// **'To buy'**
  String get toBuy;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'To buy and pay'**
  String get toBuyAndPay;

  /// Above an amount or things: money that others have to pay.
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get toCollect;

  /// On a thing that is still open.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get toDo;

  /// No description provided for @todoAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (optional)'**
  String get todoAmount;

  /// No description provided for @todoAmountHelp.
  ///
  /// In en, this message translates to:
  /// **'What you think it will be'**
  String get todoAmountHelp;

  /// On a minus button.
  ///
  /// In en, this message translates to:
  /// **'Fewer days'**
  String get todoDaysLess;

  /// On a plus button.
  ///
  /// In en, this message translates to:
  /// **'More days'**
  String get todoDaysMore;

  /// No description provided for @todoHintBuy.
  ///
  /// In en, this message translates to:
  /// **'School shoes'**
  String get todoHintBuy;

  /// An example. Ali is a name.
  ///
  /// In en, this message translates to:
  /// **'The rest of the money from Ali'**
  String get todoHintCollect;

  /// No description provided for @todoHintOther.
  ///
  /// In en, this message translates to:
  /// **'Ask about the loan'**
  String get todoHintOther;

  /// No description provided for @todoHintPay.
  ///
  /// In en, this message translates to:
  /// **'The electrician'**
  String get todoHintPay;

  /// No description provided for @todoImportantText.
  ///
  /// In en, this message translates to:
  /// **'Comes first on its day'**
  String get todoImportantText;

  /// A button: shows fewer fields.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get todoLess;

  /// A button: shows more fields.
  ///
  /// In en, this message translates to:
  /// **'More: time, person, steps, repeat'**
  String get todoMore;

  /// On a small cross: takes the day away.
  ///
  /// In en, this message translates to:
  /// **'No day'**
  String get todoNoDay;

  /// No description provided for @todoNoDayText.
  ///
  /// In en, this message translates to:
  /// **'With no day it waits under Some day and does not remind.'**
  String get todoNoDayText;

  /// No description provided for @todoNotAmount.
  ///
  /// In en, this message translates to:
  /// **'This is not an amount'**
  String get todoNotAmount;

  /// On a small cross: takes the time away.
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get todoNoTime;

  /// No description provided for @todoOtherHelp.
  ///
  /// In en, this message translates to:
  /// **'Not counted in the totals. Choose Buy, Collect or Pay for that.'**
  String get todoOtherHelp;

  /// A button: opens a calendar.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get todoPickDay;

  /// When a reminder comes.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Reminds you at {time} on that day.} =1{Reminds you at {time} on that day, and the day before.} other{Reminds you at {time} on that day, and {days} days before.}}'**
  String todoRemindAt(int days, String time);

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'Also the day before'**
  String get todoRemindBefore;

  /// A choice: the number of days is set below it.
  ///
  /// In en, this message translates to:
  /// **'Also days before'**
  String get todoRemindDays;

  /// When a reminder comes.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Reminds you on the morning of that day.} =1{Reminds you on the morning of that day, and the day before.} other{Reminds you on the morning of that day, and {days} days before.}}'**
  String todoRemindMorning(int days);

  /// A choice: no reminder.
  ///
  /// In en, this message translates to:
  /// **'Not at all'**
  String get todoRemindNever;

  /// No description provided for @todoRemindWeb.
  ///
  /// In en, this message translates to:
  /// **'On the web only while this page is open.'**
  String get todoRemindWeb;

  /// No description provided for @todoRepeatHelp.
  ///
  /// In en, this message translates to:
  /// **'Finishing it makes the next one.'**
  String get todoRepeatHelp;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Set a time'**
  String get todoSetTime;

  /// The label of a field: a smaller part of a thing to do.
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String todoStep(int number);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add a step'**
  String get todoStepAdd;

  /// No description provided for @todoStepNotAmount.
  ///
  /// In en, this message translates to:
  /// **'Not an amount'**
  String get todoStepNotAmount;

  /// No description provided for @todoStepRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this step'**
  String get todoStepRemove;

  /// No description provided for @todoStepsHelp.
  ///
  /// In en, this message translates to:
  /// **'The total of the steps'**
  String get todoStepsHelp;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'What is it?'**
  String get todoTitle;

  /// No description provided for @todoTitleMissing.
  ///
  /// In en, this message translates to:
  /// **'Type what it is'**
  String get todoTitleMissing;

  /// A heading above days to choose from.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get todoWhen;

  /// A heading above people.
  ///
  /// In en, this message translates to:
  /// **'Who to collect from'**
  String get todoWhoCollect;

  /// A heading above people.
  ///
  /// In en, this message translates to:
  /// **'Who to pay'**
  String get todoWhoPay;

  /// Inside a sentence, such as "The next one is tomorrow."
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get tomorrowInside;

  /// Above an amount or things: money that has to be paid.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get toPay;

  /// Above an amount: what all bills cost in a month.
  ///
  /// In en, this message translates to:
  /// **'Bills a month'**
  String get totalsBills;

  /// Under an amount: how many bills and things are done this month.
  ///
  /// In en, this message translates to:
  /// **'{count} done'**
  String totalsDone(int count);

  /// Under an amount: how many bills and things are late.
  ///
  /// In en, this message translates to:
  /// **'{count} late'**
  String totalsLate(int count);

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid this month'**
  String get totalsPaid;

  /// Less than was planned.
  ///
  /// In en, this message translates to:
  /// **'{amount} under'**
  String under(String amount);

  /// Above an amount: less than was planned.
  ///
  /// In en, this message translates to:
  /// **'Under the plan'**
  String get underPlan;

  /// Before a payment is taken back.
  ///
  /// In en, this message translates to:
  /// **'Its Cash Out line stays: that cash book is not on this device.'**
  String get undoLineElsewhere;

  /// Before a payment is taken back. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash Out line in {cashBook} is removed too.'**
  String undoLineGoes(String cashBook);

  /// Before a payment is taken back. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash Out line stays: you can only view {cashBook}.'**
  String undoLineStays(String cashBook);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Undo payment'**
  String get undoPayment;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Undo skip'**
  String get undoSkip;

  /// No description provided for @undoSkipText.
  ///
  /// In en, this message translates to:
  /// **'Undo makes this due day due again.'**
  String get undoSkipText;

  /// Before a payment is taken back.
  ///
  /// In en, this message translates to:
  /// **'Undo takes this payment back, so the bill is due again for {date}.'**
  String undoText(String date);

  /// A bill for a home. It can become the name of one.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;
}

class _BillsTextsDelegate extends LocalizationsDelegate<BillsTexts> {
  const _BillsTextsDelegate();

  @override
  Future<BillsTexts> load(Locale locale) {
    return SynchronousFuture<BillsTexts>(lookupBillsTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_BillsTextsDelegate old) => false;
}

BillsTexts lookupBillsTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return BillsTextsEn();
  }

  throw FlutterError(
    'BillsTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
