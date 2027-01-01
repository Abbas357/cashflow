import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'staff_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of StaffTexts
/// returned by `StaffTexts.of(context)`.
///
/// Applications need to include `StaffTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/staff_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: StaffTexts.localizationsDelegates,
///   supportedLocales: StaffTexts.supportedLocales,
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
/// be consistent with the languages listed in the StaffTexts.supportedLocales
/// property.
abstract class StaffTexts {
  StaffTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static StaffTexts of(BuildContext context) {
    return Localizations.of<StaffTexts>(context, StaffTexts)!;
  }

  static const LocalizationsDelegate<StaffTexts> delegate = _StaffTextsDelegate();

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

  /// What an employee earns.
  ///
  /// In en, this message translates to:
  /// **'{amount} a day'**
  String aDay(String amount);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add bonus'**
  String get addBonus;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add deduction'**
  String get addDeduction;

  /// Under a bonus that is being added.
  ///
  /// In en, this message translates to:
  /// **'Added to the pay of {month}.'**
  String addedTo(String month);

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Add employee'**
  String get addEmployee;

  /// No description provided for @addEmployeeFirst.
  ///
  /// In en, this message translates to:
  /// **'Add an employee first.'**
  String get addEmployeeFirst;

  /// A tip on a button.
  ///
  /// In en, this message translates to:
  /// **'Add employee (Ctrl+M)'**
  String get addEmployeeHint;

  /// Under days worked that are being added, after "Paid Rs 1,200 a day.".
  ///
  /// In en, this message translates to:
  /// **'Adds {amount}.'**
  String addsToPay(String amount);

  /// A line of a salary slip, the head of a column and the label of a field: money given before pay day.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get advance;

  /// Under an advance: it came off the pay in full.
  ///
  /// In en, this message translates to:
  /// **'All taken off'**
  String get advanceAllOff;

  /// A choice: the whole advance comes off one month.
  ///
  /// In en, this message translates to:
  /// **'All at once'**
  String get advanceAtOnce;

  /// Before an advance is taken back.
  ///
  /// In en, this message translates to:
  /// **'The advance of {amount} given on {date}.'**
  String advanceDelete(String amount, String date);

  /// Before an advance is taken back from the page of one month.
  ///
  /// In en, this message translates to:
  /// **'The whole advance of {amount}, every month it comes off.'**
  String advanceDeleteWhole(String amount);

  /// The label of a field: an amount.
  ///
  /// In en, this message translates to:
  /// **'Taken off each month'**
  String get advanceEach;

  /// No description provided for @advanceEachMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter what comes off each month'**
  String get advanceEachMissing;

  /// Under the amount that comes off each month, when it is too large.
  ///
  /// In en, this message translates to:
  /// **'Less than the advance, or take it all at once'**
  String get advanceEachTooMuch;

  /// Under an employee who is being given an advance.
  ///
  /// In en, this message translates to:
  /// **'{amount} of earlier advances is still to come off their pay.'**
  String advanceEarlier(String amount);

  /// The label of a month: the first one the advance comes off.
  ///
  /// In en, this message translates to:
  /// **'From the pay of'**
  String get advanceFrom;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Give advance'**
  String get advanceGive;

  /// A tip on a button.
  ///
  /// In en, this message translates to:
  /// **'Money given now, taken off pay later (Ctrl+G)'**
  String get advanceGiveHint;

  /// The label of a field: an amount.
  ///
  /// In en, this message translates to:
  /// **'Advance given'**
  String get advanceGiven;

  /// An advance in a list.
  ///
  /// In en, this message translates to:
  /// **'{amount} given {date}'**
  String advanceGivenOn(String amount, String date);

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Given on'**
  String get advanceGivenOnDay;

  /// An advance in a list, with what it was for.
  ///
  /// In en, this message translates to:
  /// **'{amount} given {date}, {reason}'**
  String advanceGivenReason(String amount, String date, String reason);

  /// No description provided for @advanceMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the advance given'**
  String get advanceMissing;

  /// Under an advance: how it comes off the pay, and the first and last month.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month, {from} to {to}'**
  String advanceMonths(String amount, String from, String to);

  /// Under an advance: the one month it comes off.
  ///
  /// In en, this message translates to:
  /// **'Off the pay of {month}'**
  String advanceOff(String month);

  /// A choice: the advance comes off several months, a part each.
  ///
  /// In en, this message translates to:
  /// **'Over months'**
  String get advanceOverMonths;

  /// A line of a salary slip: the part of an advance that comes off this month, such as "2 of 3".
  ///
  /// In en, this message translates to:
  /// **'Advance of {amount}, {part} of {parts}'**
  String advancePart(String amount, int part, int parts);

  /// Examples in an empty field: what an advance is for.
  ///
  /// In en, this message translates to:
  /// **'Medical, a wedding, school fees'**
  String get advanceReasonHint;

  /// A heading, and the head of a column: money given before pay day.
  ///
  /// In en, this message translates to:
  /// **'Advances'**
  String get advances;

  /// Before a sum: advances that did not come off the pay yet.
  ///
  /// In en, this message translates to:
  /// **'Advances out'**
  String get advancesOut;

  /// Under an advance that is being given: how it comes off the pay. There are always two months or more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{amount} a month from {from} to {to}, {count} months.}}'**
  String advanceSpread(int count, String amount, String from, String to);

  /// Under an advance that is being given: how it comes off the pay. The last month takes another amount. There are always two months or more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{amount} a month from {from} to {to}, {count} months, the last {last}.}}'**
  String advanceSpreadLast(int count, String amount, String from, String to, String last);

  /// Under an advance: what did not come off the pay yet.
  ///
  /// In en, this message translates to:
  /// **'{amount} still to come'**
  String advanceStill(String amount);

  /// Beside the heading of the advances.
  ///
  /// In en, this message translates to:
  /// **'{amount} to take off'**
  String advancesToTakeOff(String amount);

  /// A heading over the ways an advance comes off the pay.
  ///
  /// In en, this message translates to:
  /// **'Take it off their pay'**
  String get advanceTake;

  /// No description provided for @advanceTakeBack.
  ///
  /// In en, this message translates to:
  /// **'Take back this advance'**
  String get advanceTakeBack;

  /// About an employee.
  ///
  /// In en, this message translates to:
  /// **'{amount} advance to take off'**
  String advanceToTakeOff(String amount);

  /// What an employee earns.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String aMonth(String amount);

  /// No description provided for @amountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get amountMissing;

  /// About an employee or a month.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid'**
  String amountPaid(String amount);

  /// About a month: what is to be paid for it.
  ///
  /// In en, this message translates to:
  /// **'{amount} payable'**
  String amountPayable(String amount);

  /// A line of a salary slip, the head of a column and the label of a field.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get bonus;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Add a bonus'**
  String get bonusAdd;

  /// Before a bonus is taken back.
  ///
  /// In en, this message translates to:
  /// **'A bonus of {amount} in {month}.'**
  String bonusDelete(String amount, String month);

  /// Examples in an empty field: what a bonus is for.
  ///
  /// In en, this message translates to:
  /// **'Eid, Diwali, overtime, good work'**
  String get bonusHint;

  /// Before an amount that is added to the pay of the next month.
  ///
  /// In en, this message translates to:
  /// **'Still owed, carried to {month}'**
  String carriedTo(String month);

  /// No description provided for @cashBookNone.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep salaries in a cash book too.'**
  String get cashBookNone;

  /// Under an advance: the cash book that has a line for it.
  ///
  /// In en, this message translates to:
  /// **'Cash Out in {account}'**
  String cashOutIn(String account);

  /// Before a payment or an advance is taken back.
  ///
  /// In en, this message translates to:
  /// **'Its Cash Out line in {account} stays: you cannot change that cash book.'**
  String cashOutStays(String account);

  /// Before a payment or an advance is taken back.
  ///
  /// In en, this message translates to:
  /// **'Its Cash Out line in {account} is taken away too.'**
  String cashOutTaken(String account);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Changes to the daily wage'**
  String get changesDaily;

  /// A tip on a button: a raise goes away.
  ///
  /// In en, this message translates to:
  /// **'Take back this change'**
  String get changeTakeBack;

  /// Before a raise is taken back.
  ///
  /// In en, this message translates to:
  /// **'From {month} the pay goes back to what it was before.'**
  String changeTakeBackText(String month);

  /// No description provided for @changeTakeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this change?'**
  String get changeTakeBackTitle;

  /// No description provided for @choose.
  ///
  /// In en, this message translates to:
  /// **'Choose an employee'**
  String get choose;

  /// Under days absent that are being added, for a daily wage.
  ///
  /// In en, this message translates to:
  /// **'Cuts {amount} a day.'**
  String cutsDaily(String amount);

  /// Under days absent that are being added: the monthly salary shared out over the days of the month.
  ///
  /// In en, this message translates to:
  /// **'Cuts {salary} ÷ {days} days = {amount} a day.'**
  String cutsMonthly(String salary, int days, String amount);

  /// A choice, and about an employee who is paid for the days worked.
  ///
  /// In en, this message translates to:
  /// **'Daily wage'**
  String get dailyWage;

  /// A title, a button and the label of a field.
  ///
  /// In en, this message translates to:
  /// **'Days absent'**
  String get daysAbsent;

  /// Before days absent are taken back. The days are a number that may have a fraction.
  ///
  /// In en, this message translates to:
  /// **'{days} days absent in {month}, {amount} off.'**
  String daysAbsentDelete(String days, String month, String amount);

  /// A button: saves days absent.
  ///
  /// In en, this message translates to:
  /// **'Cut pay'**
  String get daysAbsentDo;

  /// Examples in an empty field: why someone was absent.
  ///
  /// In en, this message translates to:
  /// **'Sick, leave without pay'**
  String get daysAbsentHint;

  /// After the number in a field.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get daysAfter;

  /// No description provided for @daysMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the number of days'**
  String get daysMissing;

  /// Under a number of days that is more than the month has.
  ///
  /// In en, this message translates to:
  /// **'{month} has {days} days'**
  String daysTooMany(String month, int days);

  /// A title, a button and the label of a field.
  ///
  /// In en, this message translates to:
  /// **'Days worked'**
  String get daysWorked;

  /// Before days worked are taken back. The days are a number that may have a fraction.
  ///
  /// In en, this message translates to:
  /// **'{days} days worked in {month}.'**
  String daysWorkedDelete(String days, String month);

  /// A button: saves days worked.
  ///
  /// In en, this message translates to:
  /// **'Add days'**
  String get daysWorkedDo;

  /// Examples in an empty field: what the days were for.
  ///
  /// In en, this message translates to:
  /// **'Week 1, the wedding season'**
  String get daysWorkedHint;

  /// A line of a salary slip and the label of a field: an amount taken off the pay.
  ///
  /// In en, this message translates to:
  /// **'Deduction'**
  String get deduction;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Add a deduction'**
  String get deductionAdd;

  /// Before a deduction is taken back.
  ///
  /// In en, this message translates to:
  /// **'A deduction of {amount} in {month}.'**
  String deductionDelete(String amount, String month);

  /// Examples in an empty field: what a deduction is for.
  ///
  /// In en, this message translates to:
  /// **'Damage, a loss, a fine'**
  String get deductionHint;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete employee'**
  String get delete;

  /// Before an employee is deleted. "Employee leaving" is in the same menu.
  ///
  /// In en, this message translates to:
  /// **'The employee will be removed, as if never entered. Lines already recorded in a cash book stay there. When someone leaves, use Employee leaving instead to keep the history.'**
  String get deleteText;

  /// Before an employee is deleted who was paid. "Employee leaving" is in the same menu.
  ///
  /// In en, this message translates to:
  /// **'The employee, their payments, advances and changes will be removed, as if never entered. Lines already recorded in a cash book stay there. When someone leaves, use Employee leaving instead to keep the history.'**
  String get deleteTextAll;

  /// A title, with the name of an employee.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteTitle(String name);

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit employee'**
  String get edit;

  /// A heading and the head of a column: a person who works for the user. Also in place of a name that is not known.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employee;

  /// No description provided for @formDailyMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the pay for one day'**
  String get formDailyMissing;

  /// Under the pay for one day.
  ///
  /// In en, this message translates to:
  /// **'Paid for the days worked. Add the days worked each month.'**
  String get formDailyText;

  /// The label of a month: the first one that is paid.
  ///
  /// In en, this message translates to:
  /// **'Count pay from'**
  String get formFrom;

  /// In the form of an employee with a daily wage.
  ///
  /// In en, this message translates to:
  /// **'Pay is counted from {month}, for the days worked.'**
  String formFromDaily(String month);

  /// Under the first month that is paid.
  ///
  /// In en, this message translates to:
  /// **'Every month from joining is counted, and what was not paid is owed.'**
  String get formFromFirst;

  /// Under the first month that is paid.
  ///
  /// In en, this message translates to:
  /// **'Months before {month} are not counted: they were settled before this account.'**
  String formFromLater(String month);

  /// In the form of an employee with a monthly salary.
  ///
  /// In en, this message translates to:
  /// **'Pay is counted from {month}, the whole month.'**
  String formFromWhole(String month);

  /// In the form of an employee who joins after the first day of a month. The day is a number, such as 12.
  ///
  /// In en, this message translates to:
  /// **'Joining on the {day}: {month} pays {days} of its {all} days.'**
  String formJoining(int day, String month, int days, int all);

  /// In the form of an employee who joins after the first day of a month. The day is a number, such as 12.
  ///
  /// In en, this message translates to:
  /// **'Joining on the {day}: {month} pays {days} of its {all} days, {amount}.'**
  String formJoiningAmount(int day, String month, int days, int all, String amount);

  /// No description provided for @formMonthlyMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the monthly salary'**
  String get formMonthlyMissing;

  /// Under the monthly salary.
  ///
  /// In en, this message translates to:
  /// **'Advances, deductions, bonuses and days absent change what each month pays.'**
  String get formMonthlyText;

  /// No description provided for @formNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the employee\'s name'**
  String get formNameMissing;

  /// Under an amount, or under "Paid".
  ///
  /// In en, this message translates to:
  /// **'for {month}'**
  String forMonth(String month);

  /// A heading: what an employee earns.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get formPay;

  /// In the form of an employee: what they earn. "Raise salary" is in the menu of the employee.
  ///
  /// In en, this message translates to:
  /// **'{per, select, day{{amount} a day. To change it from a month, use Raise salary.} other{{amount} a month. To change it from a month, use Raise salary.}}'**
  String formPayNow(String per, String amount);

  /// The label of a field: an amount.
  ///
  /// In en, this message translates to:
  /// **'Pay for one day'**
  String get formPerDay;

  /// Under a phone number.
  ///
  /// In en, this message translates to:
  /// **'For sending salary slips on WhatsApp or by text message'**
  String get formPhoneText;

  /// The label of a field: the work an employee does.
  ///
  /// In en, this message translates to:
  /// **'Role (optional)'**
  String get formRole;

  /// Examples in an empty field: the work an employee does.
  ///
  /// In en, this message translates to:
  /// **'Cashier, Driver, Cook, Teacher'**
  String get formRoleHint;

  /// Under a raise: the first month with the new pay.
  ///
  /// In en, this message translates to:
  /// **'From {month}'**
  String fromMonth(String month);

  /// No description provided for @gone.
  ///
  /// In en, this message translates to:
  /// **'This employee was deleted from the account.'**
  String get gone;

  /// No description provided for @guideAdd.
  ///
  /// In en, this message translates to:
  /// **'Press here to add the first person who works for you.'**
  String get guideAdd;

  /// No description provided for @guideAdvance.
  ///
  /// In en, this message translates to:
  /// **'If you give some of the salary early, press here. It is taken off on pay day.'**
  String get guideAdvance;

  /// No description provided for @guideEmployee.
  ///
  /// In en, this message translates to:
  /// **'Here they are, with what is still to be paid. Press to add days absent, a bonus or a deduction.'**
  String get guideEmployee;

  /// No description provided for @guideName.
  ///
  /// In en, this message translates to:
  /// **'Type their name.'**
  String get guideName;

  /// No description provided for @guidePay.
  ///
  /// In en, this message translates to:
  /// **'On pay day, press here. You can give a salary slip too.'**
  String get guidePay;

  /// No description provided for @guideSalary.
  ///
  /// In en, this message translates to:
  /// **'Choose a monthly salary or a daily wage, and type how much it is.'**
  String get guideSalary;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to save. Their pay is worked out for you every month.'**
  String get guideSave;

  /// About an employee, after the day they joined.
  ///
  /// In en, this message translates to:
  /// **'Pay is counted from {month}.'**
  String historyCounted(String month);

  /// About an employee: the first pay.
  ///
  /// In en, this message translates to:
  /// **'{per, select, day{Joined on {date} at {amount} a day.} other{Joined on {date} at {amount} a month.}}'**
  String historyJoined(String per, String date, String amount);

  /// About an employee, after the day they joined.
  ///
  /// In en, this message translates to:
  /// **'Leaving on {date}.'**
  String historyLeaving(String date);

  /// About an employee, after the day they joined.
  ///
  /// In en, this message translates to:
  /// **'Left on {date}.'**
  String historyLeft(String date);

  /// A button in an empty account.
  ///
  /// In en, this message translates to:
  /// **'Add an employee'**
  String get homeAddFirst;

  /// A choice above the list of employees, with their number.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String homeAll(int count);

  /// The title of an empty account: the app works out the salaries.
  ///
  /// In en, this message translates to:
  /// **'Salaries without the sums'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add the people who work for you, on a monthly salary or a daily wage. Give advances, add bonuses, deductions and days absent, and see what each is owed on pay day. Pay one by one or everyone at once, and give a salary slip.'**
  String get homeEmptyText;

  /// A choice above the list of employees: those who work here no longer.
  ///
  /// In en, this message translates to:
  /// **'Left {count}'**
  String homeLeft(int count);

  /// No description provided for @homeNone.
  ///
  /// In en, this message translates to:
  /// **'No employees here.'**
  String get homeNone;

  /// No description provided for @homeNotChosen.
  ///
  /// In en, this message translates to:
  /// **'No employee chosen'**
  String get homeNotChosen;

  /// No description provided for @homeNotChosenText.
  ///
  /// In en, this message translates to:
  /// **'Choose an employee on the list to see their month and history.'**
  String get homeNotChosenText;

  /// Under the salaries of a month.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay for {month} yet.'**
  String homeNothingYet(String month);

  /// A choice above the list of employees, with their number.
  ///
  /// In en, this message translates to:
  /// **'Not paid {count}'**
  String homeNotPaid(int count);

  /// After what was paid this month: what is to be paid in all.
  ///
  /// In en, this message translates to:
  /// **'of {amount} paid'**
  String homeOfPaid(String amount);

  /// A choice above the list of employees, with their number.
  ///
  /// In en, this message translates to:
  /// **'Paid {count}'**
  String homePaid(int count);

  /// Under the salaries of a month.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{paid} of 1 employee is paid for {month}.} other{{paid} of {count} employees are paid for {month}.}}'**
  String homePaidOf(int count, int paid, String month);

  /// A choice above the list of employees, with their number.
  ///
  /// In en, this message translates to:
  /// **'Part paid {count}'**
  String homePartPaid(int count);

  /// A heading over the salaries of a month.
  ///
  /// In en, this message translates to:
  /// **'Pay day {date}'**
  String homePayDay(String date);

  /// The label of a month: the one a bonus or a deduction counts in.
  ///
  /// In en, this message translates to:
  /// **'In the pay of'**
  String get inPayOf;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Joined on'**
  String get joinedOn;

  /// About an employee who has not started yet.
  ///
  /// In en, this message translates to:
  /// **'Joins {date}'**
  String joins(String date);

  /// In the menu of an employee, and a button: the employee goes away.
  ///
  /// In en, this message translates to:
  /// **'Employee leaving'**
  String get leaving;

  /// When an employee with a daily wage leaves.
  ///
  /// In en, this message translates to:
  /// **'Paid for the days worked up to then. Their history stays.'**
  String get leavingDaily;

  /// The label of a day: the last one of an employee.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get leavingLastDay;

  /// When an employee with a monthly salary leaves.
  ///
  /// In en, this message translates to:
  /// **'Paid up to that day and not after. Any advance still to come off is taken from the last pay. Their history stays.'**
  String get leavingMonthly;

  /// In the menu of an employee.
  ///
  /// In en, this message translates to:
  /// **'Not leaving after all'**
  String get leavingNot;

  /// No description provided for @leavingNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing will be owed either way.'**
  String get leavingNothing;

  /// About an employee.
  ///
  /// In en, this message translates to:
  /// **'Leaving {date}'**
  String leavingOn(String date);

  /// When an employee leaves.
  ///
  /// In en, this message translates to:
  /// **'Still to pay them then: {amount}.'**
  String leavingOwed(String amount);

  /// When an employee leaves.
  ///
  /// In en, this message translates to:
  /// **'They will owe you {amount}.'**
  String leavingOwes(String amount);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'{name} is leaving'**
  String leavingTitle(String name);

  /// About a person who works here no longer.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// A line of a salary slip. The days are a number that may have a fraction; the count only chooses between one and many.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Absent {days} day} other{Absent {days} days}}'**
  String lineAbsent(int count, String days);

  /// A line of a salary slip: days worked, and the pay for one. The days are a number that may have a fraction; the count only chooses between one and many.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{days} day at {amount}} other{{days} days at {amount}}}'**
  String lineDays(int count, String days, String amount);

  /// A line of a salary slip: what was not paid the month before.
  ///
  /// In en, this message translates to:
  /// **'Still owed from {month}'**
  String lineOwedFrom(String month);

  /// A line of a salary slip: what was paid too much the month before.
  ///
  /// In en, this message translates to:
  /// **'Paid ahead in {month}'**
  String linePaidAhead(String month);

  /// A line of a salary slip: an employee who joined or left during the month.
  ///
  /// In en, this message translates to:
  /// **'Salary for {days} of {all} days'**
  String lineSalaryPart(String days, int all);

  /// Under a month, in a list of what changed the pay: an advance came off. Only the first one in the list starts with a capital.
  ///
  /// In en, this message translates to:
  /// **'{place, select, first{Advance off} other{advance off}}'**
  String monthAdvance(String place);

  /// Under a month, in a list of what changed the pay. Only the first one in the list starts with a capital.
  ///
  /// In en, this message translates to:
  /// **'{place, select, first{Bonus} other{bonus}}'**
  String monthBonus(String place);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get monthByMonth;

  /// No description provided for @monthChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a month'**
  String get monthChoose;

  /// Under a month, in a list of what changed the pay. The days are a number that may have a fraction.
  ///
  /// In en, this message translates to:
  /// **'{days} days absent'**
  String monthDaysAbsent(String days);

  /// Under a month, in a list of what changed the pay. Only the first one in the list starts with a capital.
  ///
  /// In en, this message translates to:
  /// **'{place, select, first{Deduction} other{deduction}}'**
  String monthDeduction(String place);

  /// A choice and the label of a field.
  ///
  /// In en, this message translates to:
  /// **'Monthly salary'**
  String get monthlySalary;

  /// A tip on a button: the month after this one.
  ///
  /// In en, this message translates to:
  /// **'Month after'**
  String get monthNext;

  /// A tip on a button: the month before this one.
  ///
  /// In en, this message translates to:
  /// **'Month before'**
  String get monthPrevious;

  /// Before an amount: the salary of a month after all that was added and taken off.
  ///
  /// In en, this message translates to:
  /// **'Net payable'**
  String get netPayable;

  /// The note of a line in a cash book.
  ///
  /// In en, this message translates to:
  /// **'Advance: {name}'**
  String noteAdvance(String name);

  /// The note of a line in a cash book.
  ///
  /// In en, this message translates to:
  /// **'Advance: {name}, {reason}'**
  String noteAdvanceReason(String name, String reason);

  /// The note of a line in a cash book.
  ///
  /// In en, this message translates to:
  /// **'Salary: {name}, {month}'**
  String noteSalary(String name, String month);

  /// The note of a line in a cash book, with what the user wrote.
  ///
  /// In en, this message translates to:
  /// **'Salary: {name}, {month}, {note}'**
  String noteSalaryWith(String name, String month, String note);

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'No employee found.'**
  String get notFound;

  /// Under an amount: an employee who has not started yet.
  ///
  /// In en, this message translates to:
  /// **'nothing for {month}: joins {date}'**
  String nothingFor(String month, String date);

  /// No description provided for @nothingToPay.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay'**
  String get nothingToPay;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Employee options'**
  String get options;

  /// About an employee who was paid ahead.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}'**
  String owes(String amount);

  /// Under days worked that are being added.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} a day.'**
  String paidADay(String amount);

  /// Before an amount that comes off the pay of the next month.
  ///
  /// In en, this message translates to:
  /// **'Paid ahead, taken off {month}'**
  String paidAheadOff(String month);

  /// Before an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid already'**
  String get paidAlready;

  /// A payment in a list.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String paidDate(String date);

  /// After "Paid 3 Mar 2027": the cash book that has a line for it.
  ///
  /// In en, this message translates to:
  /// **'in {account}'**
  String paidIn(String account);

  /// No description provided for @paidInFull.
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get paidInFull;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get paidOn;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Pay salary'**
  String get pay;

  /// Before a sum: all salaries of a month.
  ///
  /// In en, this message translates to:
  /// **'Payable'**
  String get payableTotal;

  /// Under an amount that is being paid.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid ahead, taken off {month}.'**
  String payAfterAhead(String amount, String month);

  /// Under an amount that is being paid.
  ///
  /// In en, this message translates to:
  /// **'Paid in full for {month}.'**
  String payAfterFull(String month);

  /// Under an amount that is being paid.
  ///
  /// In en, this message translates to:
  /// **'{amount} still owed, carried to {month}.'**
  String payAfterOwed(String amount, String month);

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Pay everyone'**
  String get payAll;

  /// A button: pays the salaries of so many employees.
  ///
  /// In en, this message translates to:
  /// **'Pay {count}, {amount}'**
  String payAllChosen(int count, String amount);

  /// A button: the number of employees and the sum of their salaries.
  ///
  /// In en, this message translates to:
  /// **'Pay everyone: {count}, {amount}'**
  String payAllCount(int count, String amount);

  /// In place of the list of employees to pay.
  ///
  /// In en, this message translates to:
  /// **'Everyone is paid for {month}.'**
  String payAllDone(String month);

  /// Under the choice of a cash book.
  ///
  /// In en, this message translates to:
  /// **'One Cash Out line for each salary.'**
  String get payAllLines;

  /// No description provided for @payAllText.
  ///
  /// In en, this message translates to:
  /// **'Each is paid what is still owed. Untick anyone to pay them on their own later.'**
  String get payAllText;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get payAmount;

  /// A title: the day salaries are paid.
  ///
  /// In en, this message translates to:
  /// **'Pay day'**
  String get payDay;

  /// A choice in a list of days: when salaries are paid.
  ///
  /// In en, this message translates to:
  /// **'{day, select, 1{The 1st of the next month} 2{The 2nd of the next month} 3{The 3rd of the next month} 21{The 21st of the next month} 22{The 22nd of the next month} 23{The 23rd of the next month} other{The {day}th of the next month}}'**
  String payDayChoice(String day);

  /// A choice in a list of days: when salaries are paid.
  ///
  /// In en, this message translates to:
  /// **'The last day of the month'**
  String get payDayChoiceLast;

  /// The label of a choice of a day.
  ///
  /// In en, this message translates to:
  /// **'A month\'s salary is paid on'**
  String get payDayLabel;

  /// A reminder on pay day. The month is its name only, such as March. There are always two employees or more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Pay day: {count} staff to pay for {month}, {amount} in all}}'**
  String payDayMany(int count, String month, String amount);

  /// A reminder on pay day. The month is its name only, such as March.
  ///
  /// In en, this message translates to:
  /// **'Pay day: {name}\'s salary for {month}, {amount} to pay'**
  String payDayOne(String name, String month, String amount);

  /// No description provided for @payDayText.
  ///
  /// In en, this message translates to:
  /// **'Until then the main screen shows the month being paid, and a reminder comes on the day for anyone not paid.'**
  String get payDayText;

  /// A tip on a button. The day is such as "the 3rd".
  ///
  /// In en, this message translates to:
  /// **'Pay day: {day} of the next month'**
  String payDayTip(String day);

  /// A tip on a button.
  ///
  /// In en, this message translates to:
  /// **'Pay day: the last day of the month'**
  String get payDayTipLast;

  /// The label of a month.
  ///
  /// In en, this message translates to:
  /// **'Salary for'**
  String get payFor;

  /// A tip on a button.
  ///
  /// In en, this message translates to:
  /// **'Record a salary paid (Ctrl+O)'**
  String get payHint;

  /// Before a payment is taken back.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid on {date} for {month}.'**
  String paymentDelete(String amount, String date, String month);

  /// No description provided for @paymentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment?'**
  String get paymentDeleteTitle;

  /// No description provided for @payMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the salary paid'**
  String get payMissing;

  /// Examples in an empty field: how a salary was paid.
  ///
  /// In en, this message translates to:
  /// **'Cash, bank transfer'**
  String get payNoteHint;

  /// In place of a month before the first one that is paid.
  ///
  /// In en, this message translates to:
  /// **'Pay starts in {month}.'**
  String payStarts(String month);

  /// About an employee who has not started yet.
  ///
  /// In en, this message translates to:
  /// **'Pay starts in {month}, when they join on {date}.'**
  String payStartsJoining(String month, String date);

  /// A title, and in the menu of an employee.
  ///
  /// In en, this message translates to:
  /// **'Raise salary'**
  String get raise;

  /// No description provided for @raiseAlreadyPaid.
  ///
  /// In en, this message translates to:
  /// **'Salary already paid for those months counts towards the new amount.'**
  String get raiseAlreadyPaid;

  /// A title, and in the menu of an employee.
  ///
  /// In en, this message translates to:
  /// **'Change the daily wage'**
  String get raiseDaily;

  /// No description provided for @raiseDailyMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the new pay for one day'**
  String get raiseDailyMissing;

  /// The label of a field: an amount.
  ///
  /// In en, this message translates to:
  /// **'New pay for one day'**
  String get raiseDailyNew;

  /// Under a raise: what the months before it pay.
  ///
  /// In en, this message translates to:
  /// **'{per, select, day{{month} and earlier stay at {amount} a day.} other{{month} and earlier stay at {amount} a month.}}'**
  String raiseEarlier(String per, String month, String amount);

  /// Under a raise: there are no months before it.
  ///
  /// In en, this message translates to:
  /// **'From the first month.'**
  String get raiseFirstMonth;

  /// The label of a month: the first one with the new pay.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get raiseFrom;

  /// No description provided for @raiseMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the new monthly salary'**
  String get raiseMissing;

  /// The label of a field: an amount.
  ///
  /// In en, this message translates to:
  /// **'New monthly salary'**
  String get raiseNew;

  /// What an employee earns before a raise.
  ///
  /// In en, this message translates to:
  /// **'{per, select, day{{name} is paid {amount} a day now.} other{{name} is paid {amount} a month now.}}'**
  String raiseNow(String per, String name, String amount);

  /// A heading: changes of the monthly salary.
  ///
  /// In en, this message translates to:
  /// **'Raises'**
  String get raises;

  /// The label of a field: why an advance, a bonus or a deduction was given.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get reason;

  /// The head of a column: what was still owed or paid ahead from the month before.
  ///
  /// In en, this message translates to:
  /// **'Brought'**
  String get reportBrought;

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Deducted'**
  String get reportDeducted;

  /// The head of a column: advances.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get reportGiven;

  /// Before a sum: advances.
  ///
  /// In en, this message translates to:
  /// **'Given in all'**
  String get reportGivenInAll;

  /// In a report: an employee who has not started yet.
  ///
  /// In en, this message translates to:
  /// **'{name}, joins {date}'**
  String reportJoins(String name, String date);

  /// The head of a column: what is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get reportLeft;

  /// In a report: a person who works here no longer.
  ///
  /// In en, this message translates to:
  /// **'{name}, left {date}'**
  String reportLeftOn(String name, String date);

  /// Before a sum.
  ///
  /// In en, this message translates to:
  /// **'Left to pay'**
  String get reportLeftToPay;

  /// No description provided for @reportNoAdvances.
  ///
  /// In en, this message translates to:
  /// **'No advances given.'**
  String get reportNoAdvances;

  /// In place of an empty report.
  ///
  /// In en, this message translates to:
  /// **'No one is on the payroll in {month}.'**
  String reportNobody(String month);

  /// Before a sum: advances that did not come off the pay yet.
  ///
  /// In en, this message translates to:
  /// **'Still owed back'**
  String get reportOwedBack;

  /// Before a number: employees with an advance that did not come off the pay yet.
  ///
  /// In en, this message translates to:
  /// **'Employees owing'**
  String get reportOwing;

  /// The head of a column, and about an advance that came off the pay in full.
  ///
  /// In en, this message translates to:
  /// **'Paid back'**
  String get reportPaidBack;

  /// No description provided for @reportTap.
  ///
  /// In en, this message translates to:
  /// **'Tap an employee to see their salary slip.'**
  String get reportTap;

  /// A line of a salary slip and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salary;

  /// A new salary that starts later.
  ///
  /// In en, this message translates to:
  /// **'{amount} from {month}'**
  String salaryFrom(String amount, String month);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, role or phone'**
  String get searchHint;

  /// About an employee.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String since(String date);

  /// No description provided for @slip.
  ///
  /// In en, this message translates to:
  /// **'Salary slip'**
  String get slip;

  /// Before an amount on a salary slip: what was paid for the month.
  ///
  /// In en, this message translates to:
  /// **'Net paid'**
  String get slipNetPaid;

  /// No description provided for @slipNone.
  ///
  /// In en, this message translates to:
  /// **'No slip'**
  String get slipNone;

  /// No description provided for @slipNoneText.
  ///
  /// In en, this message translates to:
  /// **'This employee is no longer in the account.'**
  String get slipNoneText;

  /// Before an amount on a salary slip: paid ahead, so it comes off the next month.
  ///
  /// In en, this message translates to:
  /// **'Owed by {name}, taken off {month}'**
  String slipOwedBy(String name, String month);

  /// On a salary slip that was paid in parts. The payments are such as "Rs 5,000 on 3 Mar 2027, Rs 2,000 on 9 Mar 2027".
  ///
  /// In en, this message translates to:
  /// **'Paid {payments}'**
  String slipPaid(String payments);

  /// One payment of a salary, in a list.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date}'**
  String slipPaidPart(String amount, String date);

  /// After a salary was saved.
  ///
  /// In en, this message translates to:
  /// **'Salary paid: {amount}'**
  String slipPaidTitle(String amount);

  /// On a salary slip, before the name of the employee.
  ///
  /// In en, this message translates to:
  /// **'Paid to'**
  String get slipPaidTo;

  /// About the salary of a month.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Not paid, 1 day late} other{Not paid, {days} days late}}'**
  String statusLate(int days);

  /// Before an amount: someone who works here no longer is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'Still owed to them'**
  String get stillOwedThem;

  /// Under an amount: someone who works here no longer is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'still owed to them'**
  String get stillOwedThemUnder;

  /// A button: what was added goes away.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get takeBack;

  /// No description provided for @takeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Take this back?'**
  String get takeBackTitle;

  /// Under an advance or a deduction that is being added.
  ///
  /// In en, this message translates to:
  /// **'Taken off the pay of {month}.'**
  String takenOff(String month);

  /// Under days absent that are being added, after "Cuts Rs 500 a day.".
  ///
  /// In en, this message translates to:
  /// **'Takes off {amount}.'**
  String takesOff(String amount);

  /// Before an amount: a person who works here no longer was paid too much.
  ///
  /// In en, this message translates to:
  /// **'They owe'**
  String get theyOwe;

  /// Under an amount: an employee was paid ahead.
  ///
  /// In en, this message translates to:
  /// **'they owe, taken off their next pay'**
  String get theyOweNext;

  /// Under an amount: the pay for a day.
  ///
  /// In en, this message translates to:
  /// **'a day'**
  String get tileADay;

  /// Under an amount: the salary for a month.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get tileAMonth;

  /// Under an amount: what is still to pay.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get tileLeft;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get tilePaid;

  /// Under an amount: an employee was paid ahead.
  ///
  /// In en, this message translates to:
  /// **'they owe'**
  String get tileTheyOwe;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'to pay'**
  String get tileToPay;

  /// A short notice after salaries were saved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Salary paid} other{Paid {count} salaries}}'**
  String toastPaid(int count);

  /// Before a sum: what is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get toPay;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'to pay for {month}'**
  String toPayFor(String month);

  /// The days a person worked here.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String worked(String from, String to);
}

class _StaffTextsDelegate extends LocalizationsDelegate<StaffTexts> {
  const _StaffTextsDelegate();

  @override
  Future<StaffTexts> load(Locale locale) {
    return SynchronousFuture<StaffTexts>(lookupStaffTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_StaffTextsDelegate old) => false;
}

StaffTexts lookupStaffTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return StaffTextsEn();
  }

  throw FlutterError(
    'StaffTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
