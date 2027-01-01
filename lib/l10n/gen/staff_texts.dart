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

  /// Examples in the field for a reason.
  ///
  /// In en, this message translates to:
  /// **'Sick, leave without pay'**
  String get adjustAbsenceHint;

  /// A button: days not worked come off the pay.
  ///
  /// In en, this message translates to:
  /// **'Cut pay'**
  String get adjustAbsenceSave;

  /// Under a bonus.
  ///
  /// In en, this message translates to:
  /// **'Added to the pay of {month}.'**
  String adjustAdded(String month);

  /// After "Paid Rs 1,200 a day.": what the days worked come to.
  ///
  /// In en, this message translates to:
  /// **'Adds {amount}.'**
  String adjustAdds(String amount);

  /// No description provided for @adjustAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get adjustAmountMissing;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Add a bonus'**
  String get adjustBonus;

  /// Examples in the field for a reason.
  ///
  /// In en, this message translates to:
  /// **'Eid, Diwali, overtime, good work'**
  String get adjustBonusHint;

  /// Under a number of days not worked.
  ///
  /// In en, this message translates to:
  /// **'Cuts {amount} a day.'**
  String adjustCuts(String amount);

  /// Under a number of days not worked: how the pay for one day is worked out.
  ///
  /// In en, this message translates to:
  /// **'Cuts {salary} ÷ {days} days = {amount} a day.'**
  String adjustCutsPart(String salary, String days, String amount);

  /// Examples in the field for a reason.
  ///
  /// In en, this message translates to:
  /// **'Week 1, the wedding season'**
  String get adjustDaysHint;

  /// No description provided for @adjustDaysMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the number of days'**
  String get adjustDaysMissing;

  /// A button: the days someone worked.
  ///
  /// In en, this message translates to:
  /// **'Add days'**
  String get adjustDaysSave;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Add a deduction'**
  String get adjustDeduction;

  /// Examples in the field for a reason.
  ///
  /// In en, this message translates to:
  /// **'Damage, a loss, a fine'**
  String get adjustDeductionHint;

  /// The label of a month.
  ///
  /// In en, this message translates to:
  /// **'In the pay of'**
  String get adjustMonth;

  /// Under a number of days worked.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} a day.'**
  String adjustPays(String amount);

  /// After "Cuts Rs 1,000 a day.": what the days not worked come to.
  ///
  /// In en, this message translates to:
  /// **'Takes off {amount}.'**
  String adjustTakesOff(String amount);

  /// Under a number of days that is too high.
  ///
  /// In en, this message translates to:
  /// **'{month} has {days} days'**
  String adjustTooMany(String month, String days);

  /// A part of the salary given before pay day: a line of a salary slip, the label of an amount and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get advance;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Advance given'**
  String get advanceAmount;

  /// No description provided for @advanceAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the advance given'**
  String get advanceAmountMissing;

  /// A choice: the whole advance comes off one month of pay.
  ///
  /// In en, this message translates to:
  /// **'All at once'**
  String get advanceAtOnce;

  /// Under an advance: nothing of it is left to take off.
  ///
  /// In en, this message translates to:
  /// **'All taken off'**
  String get advanceDone;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Taken off each month'**
  String get advanceEach;

  /// Under the amount taken off each month, when it is too high.
  ///
  /// In en, this message translates to:
  /// **'Less than the advance, or take it all at once'**
  String get advanceEachHigh;

  /// No description provided for @advanceEachMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter what comes off each month'**
  String get advanceEachMissing;

  /// Under the employee an advance is given to.
  ///
  /// In en, this message translates to:
  /// **'{amount} of earlier advances is still to come off their pay.'**
  String advanceEarlier(String amount);

  /// The label of a month: the first one the advance comes off.
  ///
  /// In en, this message translates to:
  /// **'From the pay of'**
  String get advanceFrom;

  /// An advance in a list. The last value is what the user typed.
  ///
  /// In en, this message translates to:
  /// **'{amount} given {date}, {reason}'**
  String advanceGivenFor(String amount, String date, String reason);

  /// An advance in a list.
  ///
  /// In en, this message translates to:
  /// **'{amount} given {date}'**
  String advanceGivenOn(String amount, String date);

  /// A heading above the choices "All at once" and "Over months".
  ///
  /// In en, this message translates to:
  /// **'Take it off their pay'**
  String get advanceHow;

  /// Under an advance: the cash book that has its line.
  ///
  /// In en, this message translates to:
  /// **'Cash Out in {book}'**
  String advanceLine(String book);

  /// Under an advance: when it is taken off.
  ///
  /// In en, this message translates to:
  /// **'Off the pay of {month}'**
  String advanceOff(String month);

  /// Under an advance that is taken off over some months. The last two values are months.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month, {from} to {to}'**
  String advanceOffEach(String amount, String from, String to);

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Given on'**
  String get advanceOn;

  /// A choice: the advance comes off the pay in parts.
  ///
  /// In en, this message translates to:
  /// **'Over months'**
  String get advanceOver;

  /// Under an advance that is taken off over some months. The values from and to are months.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{amount} a month from {from} to {to}, {count} months.}}'**
  String advancePlan(int count, String amount, String from, String to);

  /// Under an advance that is taken off over some months. The values from and to are months, the last one is the amount of the last month.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{amount} a month from {from} to {to}, {count} months, the last {last}.}}'**
  String advancePlanLast(int count, String amount, String from, String to, String last);

  /// Examples in the field for a reason.
  ///
  /// In en, this message translates to:
  /// **'Medical, a wedding, school fees'**
  String get advanceReasonHint;

  /// A heading above the parts of the salary given before pay day, and the head of a column: how many there were.
  ///
  /// In en, this message translates to:
  /// **'Advances'**
  String get advances;

  /// Above an amount: advances given and not yet taken off the pay.
  ///
  /// In en, this message translates to:
  /// **'Advances out'**
  String get advancesOut;

  /// Under an advance: what is not yet taken off the pay.
  ///
  /// In en, this message translates to:
  /// **'{amount} still to come'**
  String advanceStill(String amount);

  /// Beside the heading Advances: what still comes off the pay.
  ///
  /// In en, this message translates to:
  /// **'{amount} to take off'**
  String advancesToTakeOff(String amount);

  /// Shown when the mouse rests on a cross.
  ///
  /// In en, this message translates to:
  /// **'Take back this advance'**
  String get advanceTakeBack;

  /// What is removed: days not worked, and what they took off the pay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{days} days absent in {month}, {amount} off.}}'**
  String backAbsence(num count, String days, String month, String amount);

  /// What is removed.
  ///
  /// In en, this message translates to:
  /// **'The advance of {amount} given on {date}.'**
  String backAdvance(String amount, String date);

  /// What is removed.
  ///
  /// In en, this message translates to:
  /// **'The whole advance of {amount}, every month it comes off.'**
  String backAdvanceAll(String amount);

  /// What is removed.
  ///
  /// In en, this message translates to:
  /// **'A bonus of {amount} in {month}.'**
  String backBonus(String amount, String month);

  /// What is removed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{days} days worked in {month}.}}'**
  String backDays(num count, String days, String month);

  /// What is removed.
  ///
  /// In en, this message translates to:
  /// **'A deduction of {amount} in {month}.'**
  String backDeduction(String amount, String month);

  /// Before something is removed. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash Out line in {book} stays: you cannot change that cash book.'**
  String backLineStays(String book);

  /// Before something is removed. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash Out line in {book} is taken away too.'**
  String backLineToo(String book);

  /// What is removed.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid on {date} for {month}.'**
  String backPayment(String amount, String date, String month);

  /// No description provided for @backPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment?'**
  String get backPaymentTitle;

  /// Before a bonus, a deduction, an advance or days are removed.
  ///
  /// In en, this message translates to:
  /// **'Take this back?'**
  String get backTitle;

  /// Money on top of the salary: a line of a salary slip, the label of an amount and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get bonus;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add bonus'**
  String get bonusAdd;

  /// In place of the choice of a cash book, when there is none.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep salaries in a cash book too.'**
  String get cashBookNone;

  /// Under a changed salary: the first month it is for.
  ///
  /// In en, this message translates to:
  /// **'From {month}'**
  String changeFrom(String month);

  /// Shown when the mouse rests on a cross.
  ///
  /// In en, this message translates to:
  /// **'Take back this change'**
  String get changeTakeBack;

  /// Before a change of the salary is removed.
  ///
  /// In en, this message translates to:
  /// **'From {month} the pay goes back to what it was before.'**
  String changeTakeBackText(String month);

  /// No description provided for @changeTakeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this change?'**
  String get changeTakeBackTitle;

  /// A choice beside "Monthly salary", and under the name of someone paid by the day.
  ///
  /// In en, this message translates to:
  /// **'Daily wage'**
  String get dailyWage;

  /// A button, a title and the label of a number.
  ///
  /// In en, this message translates to:
  /// **'Days absent'**
  String get daysAbsent;

  /// Behind a field for a number of days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get daysUnit;

  /// A button, a title and the label of a number.
  ///
  /// In en, this message translates to:
  /// **'Days worked'**
  String get daysWorked;

  /// Money taken off the salary, such as for damage: a line of a salary slip and the label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Deduction'**
  String get deduction;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add deduction'**
  String get deductionAdd;

  /// A person who works for the owner of the account: a heading, the head of a column, and the name of one whose name has not arrived yet.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employee;

  /// A button and a title.
  ///
  /// In en, this message translates to:
  /// **'Add employee'**
  String get employeeAdd;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Delete employee'**
  String get employeeDelete;

  /// "Employee leaving" is the choice leaving.
  ///
  /// In en, this message translates to:
  /// **'The employee, their payments, advances and changes will be removed, as if never entered. Lines already recorded in a cash book stay there. When someone leaves, use Employee leaving instead to keep the history.'**
  String get employeeDeleteAll;

  /// "Employee leaving" is the choice leaving.
  ///
  /// In en, this message translates to:
  /// **'The employee will be removed, as if never entered. Lines already recorded in a cash book stay there. When someone leaves, use Employee leaving instead to keep the history.'**
  String get employeeDeleteText;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Edit employee'**
  String get employeeEdit;

  /// About an employee: advances that still come off the pay.
  ///
  /// In en, this message translates to:
  /// **'{amount} advance to take off'**
  String factAdvance(String amount);

  /// About an employee: their last day.
  ///
  /// In en, this message translates to:
  /// **'Leaving {date}'**
  String factLeaving(String date);

  /// About an employee: the pay after the next raise, and when it starts.
  ///
  /// In en, this message translates to:
  /// **'{amount} from {month}'**
  String factRaise(String amount, String month);

  /// About an employee: the day they joined.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String factSince(String date);

  /// Between two dates: when someone worked here.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String factWorked(String from, String to);

  /// Under an amount of 0.
  ///
  /// In en, this message translates to:
  /// **'nothing for {month}: joins {date}'**
  String figureNotYet(String month, String date);

  /// Under an amount: for an employee who has left.
  ///
  /// In en, this message translates to:
  /// **'still owed to them'**
  String get figureOwed;

  /// Under "Paid" or an amount of 0.
  ///
  /// In en, this message translates to:
  /// **'for {month}'**
  String figurePaid(String month);

  /// Under an amount: the employee was paid more than was earned.
  ///
  /// In en, this message translates to:
  /// **'they owe, taken off their next pay'**
  String get figureTheyOwe;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'to pay for {month}'**
  String figureToPay(String month);

  /// Under the day someone joined.
  ///
  /// In en, this message translates to:
  /// **'Pay is counted from {month}, for the days worked.'**
  String formCountedDays(String month);

  /// Under the day someone joined.
  ///
  /// In en, this message translates to:
  /// **'Pay is counted from {month}, the whole month.'**
  String formCountedMonth(String month);

  /// Under the pay for one day.
  ///
  /// In en, this message translates to:
  /// **'Paid for the days worked. Add the days worked each month.'**
  String get formDayHelp;

  /// No description provided for @formDayMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the pay for one day'**
  String get formDayMissing;

  /// The label of a month.
  ///
  /// In en, this message translates to:
  /// **'Count pay from'**
  String get formFrom;

  /// Under "Count pay from".
  ///
  /// In en, this message translates to:
  /// **'Every month from joining is counted, and what was not paid is owed.'**
  String get formFromJoining;

  /// Under "Count pay from".
  ///
  /// In en, this message translates to:
  /// **'Months before {month} are not counted: they were settled before this account.'**
  String formFromLater(String month);

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Joined on'**
  String get formJoined;

  /// Under the monthly salary.
  ///
  /// In en, this message translates to:
  /// **'Advances, deductions, bonuses and days absent change what each month pays.'**
  String get formMonthHelp;

  /// No description provided for @formMonthMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the monthly salary'**
  String get formMonthMissing;

  /// No description provided for @formNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the employee\'s name'**
  String get formNameMissing;

  /// Under the day someone joined. The first value is the number of the day in the month.
  ///
  /// In en, this message translates to:
  /// **'Joining on the {day}: {month} pays {days} of its {all} days.'**
  String formPart(String day, String month, String days, String all);

  /// Under the day someone joined. The first value is the number of the day in the month.
  ///
  /// In en, this message translates to:
  /// **'Joining on the {day}: {month} pays {days} of its {all} days, {amount}.'**
  String formPartAmount(String day, String month, String days, String all, String amount);

  /// What someone is paid, in the form that edits them. The first value is never shown: day for a daily wage, month for a salary. "Raise salary" is the choice raise.
  ///
  /// In en, this message translates to:
  /// **'{per, select, day{{amount} a day. To change it from a month, use Raise salary.} other{{amount} a month. To change it from a month, use Raise salary.}}'**
  String formPayNow(String per, String amount);

  /// Under the field for a phone number.
  ///
  /// In en, this message translates to:
  /// **'For sending salary slips on WhatsApp or by text message'**
  String get formPhoneHelp;

  /// The label of a field: what someone does at work.
  ///
  /// In en, this message translates to:
  /// **'Role (optional)'**
  String get formRole;

  /// Examples in the field for what someone does at work.
  ///
  /// In en, this message translates to:
  /// **'Cashier, Driver, Cook, Teacher'**
  String get formRoleHint;

  /// A button and a title: a part of the salary is given before pay day.
  ///
  /// In en, this message translates to:
  /// **'Give advance'**
  String get giveAdvance;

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

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get history;

  /// Under a month, alone or in a list with commas.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{days} days absent}}'**
  String historyAbsent(num count, String days);

  /// Under a month, alone or the first in a list with commas: an advance was taken off.
  ///
  /// In en, this message translates to:
  /// **'Advance off'**
  String get historyAdvance;

  /// Under a month, in a list with commas after another word.
  ///
  /// In en, this message translates to:
  /// **'advance off'**
  String get historyAdvanceNext;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Changes to the daily wage'**
  String get historyChanges;

  /// About an employee.
  ///
  /// In en, this message translates to:
  /// **'Pay is counted from {month}.'**
  String historyCounted(String month);

  /// Under a month, alone or the first in a list with commas: something was taken off.
  ///
  /// In en, this message translates to:
  /// **'Deduction'**
  String get historyDeduction;

  /// Under a month, in a list with commas after another word.
  ///
  /// In en, this message translates to:
  /// **'deduction'**
  String get historyDeductionNext;

  /// About an employee. The first value is never shown: day for a daily wage, month for a salary.
  ///
  /// In en, this message translates to:
  /// **'{per, select, day{Joined on {date} at {amount} a day.} other{Joined on {date} at {amount} a month.}}'**
  String historyJoined(String per, String date, String amount);

  /// About an employee: their last day.
  ///
  /// In en, this message translates to:
  /// **'Leaving on {date}.'**
  String historyLeaving(String date);

  /// About an employee who no longer works here.
  ///
  /// In en, this message translates to:
  /// **'Left on {date}.'**
  String historyLeft(String date);

  /// Beside the heading "Month by month", and under a month.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid'**
  String historyPaidTotal(String amount);

  /// Under a month: the pay after everything added and taken off.
  ///
  /// In en, this message translates to:
  /// **'{amount} payable'**
  String historyPayable(String amount);

  /// A heading above the changes of a salary.
  ///
  /// In en, this message translates to:
  /// **'Raises'**
  String get historyRaises;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add an employee'**
  String get homeAddFirst;

  /// Shown when the mouse rests on a button. Ctrl+M is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Add employee (Ctrl+M)'**
  String get homeAddHint;

  /// Shown when the mouse rests on Give advance. Ctrl+G is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Money given now, taken off pay later (Ctrl+G)'**
  String get homeAdvanceHint;

  /// A choice above the list of employees, with their number.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String homeAll(int count);

  /// Under the salaries of a month.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{paid} of 1 employee is paid for {month}.} other{{paid} of {count} employees are paid for {month}.}}'**
  String homeEmployeesPaid(int count, int paid, String month);

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Salaries without the sums'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add the people who work for you, on a monthly salary or a daily wage. Give advances, add bonuses, deductions and days absent, and see what each is owed on pay day. Pay one by one or everyone at once, and give a salary slip.'**
  String get homeEmptyText;

  /// A choice above the list of employees, with their number: they no longer work here.
  ///
  /// In en, this message translates to:
  /// **'Left {count}'**
  String homeLeft(int count);

  /// No description provided for @homeNobody.
  ///
  /// In en, this message translates to:
  /// **'No employees here.'**
  String get homeNobody;

  /// No description provided for @homeNoneChosen.
  ///
  /// In en, this message translates to:
  /// **'No employee chosen'**
  String get homeNoneChosen;

  /// No description provided for @homeNoneChosenText.
  ///
  /// In en, this message translates to:
  /// **'Choose an employee on the list to see their month and history.'**
  String get homeNoneChosenText;

  /// Under the salaries of a month.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay for {month} yet.'**
  String homeNothing(String month);

  /// A choice above the list of employees, with their number: nothing is paid to them yet.
  ///
  /// In en, this message translates to:
  /// **'Not paid {count}'**
  String homeNotPaid(int count);

  /// After an amount: how much of the salaries of this month is paid, out of the value.
  ///
  /// In en, this message translates to:
  /// **'of {amount} paid'**
  String homeOfPaid(String amount);

  /// A choice above the list of employees, with their number: the salary is paid.
  ///
  /// In en, this message translates to:
  /// **'Paid {count}'**
  String homePaid(int count);

  /// A choice above the list of employees, with their number: a part of the salary is paid.
  ///
  /// In en, this message translates to:
  /// **'Part paid {count}'**
  String homePartPaid(int count);

  /// Above the salaries of a month.
  ///
  /// In en, this message translates to:
  /// **'Pay day {date}'**
  String homePayDay(String date);

  /// A button: how many employees are not paid yet, and the amount in all.
  ///
  /// In en, this message translates to:
  /// **'Pay everyone: {count}, {amount}'**
  String homePayEveryone(int count, String amount);

  /// Shown when the mouse rests on Pay salary. Ctrl+O is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Record a salary paid (Ctrl+O)'**
  String get homePayHint;

  /// Above an amount: what is still to be paid to everyone.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get homeToPay;

  /// Beside an employee who starts on a later day.
  ///
  /// In en, this message translates to:
  /// **'Joins {date}'**
  String joinsOn(String date);

  /// No description provided for @leaveDailyText.
  ///
  /// In en, this message translates to:
  /// **'Paid for the days worked up to then. Their history stays.'**
  String get leaveDailyText;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get leaveDay;

  /// Before someone leaves.
  ///
  /// In en, this message translates to:
  /// **'Nothing will be owed either way.'**
  String get leaveNothing;

  /// Before someone leaves.
  ///
  /// In en, this message translates to:
  /// **'They will owe you {amount}.'**
  String leaveOwes(String amount);

  /// No description provided for @leaveText.
  ///
  /// In en, this message translates to:
  /// **'Paid up to that day and not after. Any advance still to come off is taken from the last pay. Their history stays.'**
  String get leaveText;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'{name} is leaving'**
  String leaveTitle(String name);

  /// Before someone leaves.
  ///
  /// In en, this message translates to:
  /// **'Still to pay them then: {amount}.'**
  String leaveToPay(String amount);

  /// A choice in a menu and a button.
  ///
  /// In en, this message translates to:
  /// **'Employee leaving'**
  String get leaving;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Not leaving after all'**
  String get leavingNot;

  /// A line of a salary slip. The number can have a decimal, such as 1.5.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Absent 1 day} other{Absent {days} days}}'**
  String lineAbsent(num count, String days);

  /// A line of a salary slip: an advance that is taken off over some months, and which of them this is, such as 2 of 3.
  ///
  /// In en, this message translates to:
  /// **'Advance of {amount}, {part} of {parts}'**
  String lineAdvancePart(String amount, int part, int parts);

  /// A line of a salary slip: more was paid the month before than was earned.
  ///
  /// In en, this message translates to:
  /// **'Paid ahead in {month}'**
  String lineAhead(String month);

  /// A line of a salary slip: what was not paid the month before.
  ///
  /// In en, this message translates to:
  /// **'Still owed from {month}'**
  String lineOwedFrom(String month);

  /// A line of a salary slip: only a part of the month was worked.
  ///
  /// In en, this message translates to:
  /// **'Salary for {days} of {all} days'**
  String linePart(String days, String all);

  /// A line of a salary slip for someone paid by the day. The number can have a decimal, such as 1.5; the last value is the pay for one day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day at {rate}} other{{days} days at {rate}}}'**
  String linePayDays(num count, String days, String rate);

  /// Shown when the mouse rests on an arrow.
  ///
  /// In en, this message translates to:
  /// **'Month after'**
  String get monthAfter;

  /// A line under the pay of a month: more was paid than was earned.
  ///
  /// In en, this message translates to:
  /// **'Paid ahead, taken off {month}'**
  String monthAhead(String month);

  /// Shown when the mouse rests on an arrow.
  ///
  /// In en, this message translates to:
  /// **'Month before'**
  String get monthBefore;

  /// Shown when the mouse rests on the name of the month.
  ///
  /// In en, this message translates to:
  /// **'Choose a month'**
  String get monthChoose;

  /// A choice beside "Daily wage", and the label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Monthly salary'**
  String get monthlySalary;

  /// In place of the pay of a month before the first one.
  ///
  /// In en, this message translates to:
  /// **'Pay starts in {month}.'**
  String monthNotYet(String month);

  /// In place of the pay of a month before the first one.
  ///
  /// In en, this message translates to:
  /// **'Pay starts in {month}, when they join on {date}.'**
  String monthNotYetJoins(String month, String date);

  /// A line under the pay of the last month of someone who leaves.
  ///
  /// In en, this message translates to:
  /// **'Still owed to them'**
  String get monthOwedLast;

  /// A line under the pay of a month: a payment.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String monthPaid(String date);

  /// After a payment, in a list with commas: the cash book that has its line.
  ///
  /// In en, this message translates to:
  /// **'in {book}'**
  String monthPaidIn(String book);

  /// A line under a list of amounts: the pay of a month after everything added and taken off.
  ///
  /// In en, this message translates to:
  /// **'Net payable'**
  String get netPayable;

  /// The note of a line in a cash book.
  ///
  /// In en, this message translates to:
  /// **'Advance: {name}'**
  String noteAdvance(String name);

  /// The note of a line in a cash book. The last value is what the user typed.
  ///
  /// In en, this message translates to:
  /// **'Advance: {name}, {reason}'**
  String noteAdvanceFor(String name, String reason);

  /// The note of a line in a cash book.
  ///
  /// In en, this message translates to:
  /// **'Salary: {name}, {month}'**
  String noteSalary(String name, String month);

  /// The note of a line in a cash book. The last value is what the user typed.
  ///
  /// In en, this message translates to:
  /// **'Salary: {name}, {month}, {note}'**
  String noteSalaryWith(String name, String month, String note);

  /// Beside an employee who was paid more than was earned.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}'**
  String owesAmount(String amount);

  /// A line under the pay of a month: nothing is left to pay.
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get paidInFull;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get paidOn;

  /// No description provided for @paneGoneText.
  ///
  /// In en, this message translates to:
  /// **'This employee was deleted from the account.'**
  String get paneGoneText;

  /// Shown when the mouse rests on the three dots.
  ///
  /// In en, this message translates to:
  /// **'Employee options'**
  String get paneOptions;

  /// A heading above the salary and the day someone joined.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get pay;

  /// Above an amount: the pay of everyone for this month.
  ///
  /// In en, this message translates to:
  /// **'Payable'**
  String get payable;

  /// Under the amount that is being paid.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid ahead, taken off {month}.'**
  String payAfterAhead(String amount, String month);

  /// Under the amount that is being paid.
  ///
  /// In en, this message translates to:
  /// **'Paid in full for {month}.'**
  String payAfterFull(String month);

  /// Under the amount that is being paid.
  ///
  /// In en, this message translates to:
  /// **'{amount} still owed, carried to {month}.'**
  String payAfterLeft(String amount, String month);

  /// A button: how many employees are paid, and the amount in all.
  ///
  /// In en, this message translates to:
  /// **'Pay {count}, {amount}'**
  String payAllButton(int count, String amount);

  /// Shown for a moment after salaries were paid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Salary paid} other{Paid {count} salaries}}'**
  String payAllDone(int count);

  /// Under the choice of a cash book.
  ///
  /// In en, this message translates to:
  /// **'One Cash Out line for each salary.'**
  String get payAllLines;

  /// In place of the list of employees to pay.
  ///
  /// In en, this message translates to:
  /// **'Everyone is paid for {month}.'**
  String payAllNobody(String month);

  /// No description provided for @payAllText.
  ///
  /// In en, this message translates to:
  /// **'Each is paid what is still owed. Untick anyone to pay them on their own later.'**
  String get payAllText;

  /// A line under the pay of a month, before an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid already'**
  String get payAlready;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get payAmount;

  /// No description provided for @payAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the salary paid'**
  String get payAmountMissing;

  /// A title: the day of the month salaries are paid.
  ///
  /// In en, this message translates to:
  /// **'Pay day'**
  String get payDay;

  /// A choice in a list of days: when the salary of a month is paid. 0 is the last day of that month.
  ///
  /// In en, this message translates to:
  /// **'{day, select, 0{The last day of the month} 1{The 1st of the next month} 2{The 2nd of the next month} 3{The 3rd of the next month} 21{The 21st of the next month} 22{The 22nd of the next month} 23{The 23rd of the next month} other{The {day}th of the next month}}'**
  String payDayChoice(String day);

  /// The label of a list of days: "The last day of the month", "The 1st of the next month" and so on.
  ///
  /// In en, this message translates to:
  /// **'A month\'s salary is paid on'**
  String get payDayLabel;

  /// No description provided for @payDayText.
  ///
  /// In en, this message translates to:
  /// **'Until then the main screen shows the month being paid, and a reminder comes on the day for anyone not paid.'**
  String get payDayText;

  /// Shown when the mouse rests on the calendar button. 0 is the last day of the month.
  ///
  /// In en, this message translates to:
  /// **'{day, select, 0{Pay day: the last day of the month} 1{Pay day: the 1st of the next month} 2{Pay day: the 2nd of the next month} 3{Pay day: the 3rd of the next month} 21{Pay day: the 21st of the next month} 22{Pay day: the 22nd of the next month} 23{Pay day: the 23rd of the next month} other{Pay day: the {day}th of the next month}}'**
  String payDayTip(String day);

  /// A button and a title.
  ///
  /// In en, this message translates to:
  /// **'Pay everyone'**
  String get payEveryone;

  /// The label of a month.
  ///
  /// In en, this message translates to:
  /// **'Salary for'**
  String get payFor;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Pay for one day'**
  String get payForDay;

  /// Examples in the field for a note on a payment.
  ///
  /// In en, this message translates to:
  /// **'Cash, bank transfer'**
  String get payNoteHint;

  /// What someone is paid. The first value is never shown: day for a daily wage, month for a salary.
  ///
  /// In en, this message translates to:
  /// **'{per, select, day{{amount} a day} other{{amount} a month}}'**
  String payOf(String per, String amount);

  /// A button and a title.
  ///
  /// In en, this message translates to:
  /// **'Pay salary'**
  String get paySalary;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Raise salary'**
  String get raise;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Change the daily wage'**
  String get raiseDaily;

  /// No description provided for @raiseDayMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the new pay for one day'**
  String get raiseDayMissing;

  /// Under the month the new pay starts from. The first value is never shown: day for a daily wage, month for a salary.
  ///
  /// In en, this message translates to:
  /// **'{per, select, day{{month} and earlier stay at {amount} a day.} other{{month} and earlier stay at {amount} a month.}}'**
  String raiseEarlier(String per, String month, String amount);

  /// The label of a month: the first one with the new pay.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get raiseFrom;

  /// Under the month the new pay starts from: no month keeps the old pay.
  ///
  /// In en, this message translates to:
  /// **'From the first month.'**
  String get raiseFromFirst;

  /// No description provided for @raiseMonthMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the new monthly salary'**
  String get raiseMonthMissing;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'New pay for one day'**
  String get raiseNewDay;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'New monthly salary'**
  String get raiseNewMonth;

  /// The first value is never shown: day for a daily wage, month for a salary.
  ///
  /// In en, this message translates to:
  /// **'{per, select, day{{name} is paid {amount} a day now.} other{{name} is paid {amount} a month now.}}'**
  String raiseNow(String per, String name, String amount);

  /// No description provided for @raisePaid.
  ///
  /// In en, this message translates to:
  /// **'Salary already paid for those months counts towards the new amount.'**
  String get raisePaid;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get reasonOptional;

  /// A reminder on the phone when more than one employee is not paid yet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Pay day: {count} staff to pay for {month}, {amount} in all}}'**
  String remindMany(int count, String month, String amount);

  /// A reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Pay day: {name}\'s salary for {month}, {amount} to pay'**
  String remindOne(String name, String month, String amount);

  /// The head of a column in a report. It is for what the month before left over, still to pay or paid too much.
  ///
  /// In en, this message translates to:
  /// **'Brought'**
  String get reportBrought;

  /// The head of a column in a report.
  ///
  /// In en, this message translates to:
  /// **'Deducted'**
  String get reportDeducted;

  /// The head of a column in a report. It is for all advances of an employee.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get reportGiven;

  /// Above an amount: all advances.
  ///
  /// In en, this message translates to:
  /// **'Given in all'**
  String get reportGivenInAll;

  /// The head of a column in a report. It is for what is still to pay.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get reportLeft;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Left to pay'**
  String get reportLeftToPay;

  /// In a report, someone who starts on a later day.
  ///
  /// In en, this message translates to:
  /// **'{name}, joins {date}'**
  String reportNameJoins(String name, String date);

  /// In a report, someone who no longer works here, with their last day.
  ///
  /// In en, this message translates to:
  /// **'{name}, left {date}'**
  String reportNameLeft(String name, String date);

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

  /// Above an amount: advances not yet taken off the pay.
  ///
  /// In en, this message translates to:
  /// **'Still owed back'**
  String get reportOwedBack;

  /// Above a number: how many employees have an advance that is not yet taken off.
  ///
  /// In en, this message translates to:
  /// **'Employees owing'**
  String get reportOwing;

  /// Above an amount, the head of a column and in place of an amount: advances already taken off the pay.
  ///
  /// In en, this message translates to:
  /// **'Paid back'**
  String get reportPaidBack;

  /// No description provided for @reportTap.
  ///
  /// In en, this message translates to:
  /// **'Tap an employee to see their salary slip.'**
  String get reportTap;

  /// A line of a salary slip and the head of a column: the pay for the whole month.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salary;

  /// A button, and the title of the paper that shows how the pay of a month is made up.
  ///
  /// In en, this message translates to:
  /// **'Salary slip'**
  String get salarySlip;

  /// In an empty search field.
  ///
  /// In en, this message translates to:
  /// **'Search by name, role or phone'**
  String get searchHint;

  /// No description provided for @searchNone.
  ///
  /// In en, this message translates to:
  /// **'No employee found.'**
  String get searchNone;

  /// The last line of a salary slip, before an amount.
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

  /// On a salary slip: the employee was paid more than was earned.
  ///
  /// In en, this message translates to:
  /// **'Owed by {name}, taken off {month}'**
  String slipOwedBy(String name, String month);

  /// On a salary slip and under the pay of a month: what is left is paid with the next month.
  ///
  /// In en, this message translates to:
  /// **'Still owed, carried to {month}'**
  String slipOwedCarried(String month);

  /// A title, after a salary was paid.
  ///
  /// In en, this message translates to:
  /// **'Salary paid: {amount}'**
  String slipPaid(String amount);

  /// On a salary slip that was paid in parts. The value is a list such as "Rs 5,000 on 3 Jan 2027, Rs 8,000 on 9 Jan 2027".
  ///
  /// In en, this message translates to:
  /// **'Paid {payments}'**
  String slipPaidEach(String payments);

  /// One payment in the list of slipPaidEach.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date}'**
  String slipPaidOn(String amount, String date);

  /// On a salary slip, before the name of the employee.
  ///
  /// In en, this message translates to:
  /// **'Paid to'**
  String get slipPaidTo;

  /// Beside an employee, after pay day.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Not paid, 1 day late} other{Not paid, {days} days late}}'**
  String statusLate(int days);

  /// Beside an employee who no longer works here.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get statusLeft;

  /// Beside an employee who is owed nothing this month.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay'**
  String get statusNothing;

  /// A button, and shown when the mouse rests on a cross: the line was a mistake.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get takeBack;

  /// Under an amount: when it comes off.
  ///
  /// In en, this message translates to:
  /// **'Taken off the pay of {month}.'**
  String takenOffPay(String month);

  /// A line under the pay of the last month: the employee was paid more than was earned.
  ///
  /// In en, this message translates to:
  /// **'They owe'**
  String get theyOwe;

  /// Under an amount: the daily wage.
  ///
  /// In en, this message translates to:
  /// **'a day'**
  String get underDay;

  /// Under an amount: still to pay, after a part was paid.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get underLeft;

  /// Under an amount: the salary.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get underMonth;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get underPaid;

  /// Under an amount: the employee was paid more than was earned.
  ///
  /// In en, this message translates to:
  /// **'they owe'**
  String get underTheyOwe;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'to pay'**
  String get underToPay;

  /// No description provided for @whoMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose an employee'**
  String get whoMissing;

  /// No description provided for @whoNobody.
  ///
  /// In en, this message translates to:
  /// **'Add an employee first.'**
  String get whoNobody;

  /// A line of a salary slip. The first value is such as "Bonus", the second what the user typed.
  ///
  /// In en, this message translates to:
  /// **'{what}: {reason}'**
  String withReason(String what, String reason);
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
