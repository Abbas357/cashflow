import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'fees_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of FeesTexts
/// returned by `FeesTexts.of(context)`.
///
/// Applications need to include `FeesTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/fees_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: FeesTexts.localizationsDelegates,
///   supportedLocales: FeesTexts.supportedLocales,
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
/// be consistent with the languages listed in the FeesTexts.supportedLocales
/// property.
abstract class FeesTexts {
  FeesTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static FeesTexts of(BuildContext context) {
    return Localizations.of<FeesTexts>(context, FeesTexts)!;
  }

  static const LocalizationsDelegate<FeesTexts> delegate = _FeesTextsDelegate();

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

  /// In place of the name of a charge that is not here any more.
  ///
  /// In en, this message translates to:
  /// **'A charge'**
  String get aCharge;

  /// In place of the name of a group, inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'a group'**
  String get aGroup;

  /// The fee of a member.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String aMonthAmount(String amount);

  /// A message to a member or a parent, after "Hello.". The value "what" is a list such as "the fee for November 2026 and Exam fee".
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} for {name}, {what}, is due on {date}. Thank you.'**
  String askDue(String amount, String name, String what, String date);

  /// A message to a member or a parent, after "Hello.". The value "what" is a list such as "the fee for November 2026 and Exam fee".
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} for {name}, {what}, is due now. Thank you.'**
  String askDueNow(String amount, String name, String what);

  /// The start of a message to a member or a parent.
  ///
  /// In en, this message translates to:
  /// **'Hello.'**
  String get askHello;

  /// The start of a message to a member or a parent. The value is the name of the academy or gym.
  ///
  /// In en, this message translates to:
  /// **'Hello, this is {account}.'**
  String askHelloFrom(String account);

  /// A message to a member or a parent, after "Hello.". The value "what" is a list such as "the fee for November 2026 and Exam fee".
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} is overdue for {name}: {what}. Please pay it at your earliest. Thank you.'**
  String askLate(String amount, String name, String what);

  /// A message to a member or a parent before the fee is due, after "Hello.".
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} for {name}, the fee for {month}, is due on {date}. Thank you.'**
  String askNext(String amount, String name, String month, String date);

  /// A message about a member who owes nothing, after "Hello.".
  ///
  /// In en, this message translates to:
  /// **'Thank you: the fees for {name} are paid in full.'**
  String askPaid(String name);

  /// In place of a choice of cash books.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get cashBookNone;

  /// In the list of changes.
  ///
  /// In en, this message translates to:
  /// **'Back to the group\'s fee'**
  String get changeBack;

  /// In the list of changes.
  ///
  /// In en, this message translates to:
  /// **'Moved to {group}'**
  String changeMoved(String group);

  /// In the list of changes: the group is not here any more.
  ///
  /// In en, this message translates to:
  /// **'Moved to another group'**
  String get changeMovedOther;

  /// In the list of changes.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month, their own fee'**
  String changeOwn(String amount);

  /// A heading: when the fee or the group of a member changed.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get changes;

  /// Under a change: the first month it is for.
  ///
  /// In en, this message translates to:
  /// **'From {month}'**
  String changeSince(String month);

  /// Shown when the mouse rests on a cross.
  ///
  /// In en, this message translates to:
  /// **'Take back this change'**
  String get changeTakeBack;

  /// A button: the change was a mistake.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get changeTakeBackDo;

  /// Before a change of the fee or the group is taken back.
  ///
  /// In en, this message translates to:
  /// **'From {month} it goes back to what it was before.'**
  String changeTakeBackText(String month);

  /// No description provided for @changeTakeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this change?'**
  String get changeTakeBackTitle;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add charge'**
  String get chargeAdd;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add a charge, such as admission or an exam fee'**
  String get chargeAddFirst;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Add a charge'**
  String get chargeAddOne;

  /// No description provided for @chargeAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get chargeAmountMissing;

  /// Shown when the mouse rests on a cross.
  ///
  /// In en, this message translates to:
  /// **'Delete this charge'**
  String get chargeDelete;

  /// After the question whether to delete a charge that was paid, when its receipt was also written in a cash book.
  ///
  /// In en, this message translates to:
  /// **'The Cash In line of that receipt is changed or removed too.'**
  String get chargeDeleteLine;

  /// Before a charge that is paid in part or in full is deleted. The first value is such as "Exam fee".
  ///
  /// In en, this message translates to:
  /// **'{what}, {amount}, and the {paid} paid towards it.'**
  String chargeDeletePaid(String what, String amount, String paid);

  /// Before a charge is deleted. The first value is such as "Exam fee".
  ///
  /// In en, this message translates to:
  /// **'{what}, {amount}.'**
  String chargeDeleteText(String what, String amount);

  /// No description provided for @chargeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this charge?'**
  String get chargeDeleteTitle;

  /// Under a charge for a whole group.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Each of the 1 member in {group} owes it once, until it is paid.} other{Each of the {count} members in {group} owes it once, until it is paid.}}'**
  String chargeEach(int count, String group);

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount for each member'**
  String get chargeEachAmount;

  /// A title. The value is the name of a member or a group.
  ///
  /// In en, this message translates to:
  /// **'A charge for {name}'**
  String chargeFor(String name);

  /// A charge for a whole group: it has no members.
  ///
  /// In en, this message translates to:
  /// **'Nobody is in {group} now.'**
  String chargeNobody(String group);

  /// No description provided for @chargeOnce.
  ///
  /// In en, this message translates to:
  /// **'Owed once, on top of the monthly fee, until it is paid.'**
  String get chargeOnce;

  /// The title of a calendar, and the label of a date: the day a charge is to be paid from.
  ///
  /// In en, this message translates to:
  /// **'Owed from'**
  String get chargeOwedFrom;

  /// Under a charge that is not owed yet.
  ///
  /// In en, this message translates to:
  /// **'Owed from {date}'**
  String chargeOwedFromDay(String date);

  /// Under a charge: a part of it is paid.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid'**
  String chargePaid(String amount);

  /// A heading: money asked once, on top of the monthly fee, such as admission.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get charges;

  /// Under a charge: the day it was owed from.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String chargeSince(String date);

  /// Beside the heading Charges.
  ///
  /// In en, this message translates to:
  /// **'{amount} owed'**
  String chargesOwed(String amount);

  /// No description provided for @chargesText.
  ///
  /// In en, this message translates to:
  /// **'One-time charges, such as admission or an exam fee, are owed on top of the monthly fee.'**
  String get chargesText;

  /// The label of a field: what a charge is for.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get chargeWhat;

  /// No description provided for @chargeWhatHint.
  ///
  /// In en, this message translates to:
  /// **'Admission, exam fee'**
  String get chargeWhatHint;

  /// No description provided for @chargeWhatMissing.
  ///
  /// In en, this message translates to:
  /// **'Say what it is for'**
  String get chargeWhatMissing;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Collect fee'**
  String get collect;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get collectAmount;

  /// No description provided for @collectAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the fee received'**
  String get collectAmountMissing;

  /// A choice: how many months are paid now.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String collectMonths(int count);

  /// A heading above "1 month", "2 months" and so on: how many are paid now.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get collectMonthsTitle;

  /// No description provided for @collectNobodyFound.
  ///
  /// In en, this message translates to:
  /// **'No member found.'**
  String get collectNobodyFound;

  /// No description provided for @collectNoMember.
  ///
  /// In en, this message translates to:
  /// **'Add a member first.'**
  String get collectNoMember;

  /// Under the months that a payment pays.
  ///
  /// In en, this message translates to:
  /// **'Nothing owed after this.'**
  String get collectNothingAfter;

  /// No description provided for @collectNothingOwed.
  ///
  /// In en, this message translates to:
  /// **'Nothing is owed.'**
  String get collectNothingOwed;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get collectOn;

  /// About a member, before money is taken. The value "what" is a list such as "the fee for November 2026 and Exam fee".
  ///
  /// In en, this message translates to:
  /// **'{amount} owed for {what}.'**
  String collectOwedFor(String amount, String what);

  /// About a member who owes nothing: the next month to pay, and its day.
  ///
  /// In en, this message translates to:
  /// **'Paid up. {month} is due on {date}.'**
  String collectPaidUp(String month, String date);

  /// Under the months that a payment pays.
  ///
  /// In en, this message translates to:
  /// **'Paid up to {month} after this.'**
  String collectPaidUpTo(String month);

  /// In a list of what a payment pays: only a part of this month or charge.
  ///
  /// In en, this message translates to:
  /// **'{what}, part'**
  String collectPart(String what);

  /// A heading above the months and charges that the amount pays.
  ///
  /// In en, this message translates to:
  /// **'This pays'**
  String get collectPays;

  /// In a list of what a payment pays: what was still owed for this month.
  ///
  /// In en, this message translates to:
  /// **'{month}, the rest'**
  String collectRest(String month);

  /// Under the months that a payment pays.
  ///
  /// In en, this message translates to:
  /// **'Still owed after this: {amount}'**
  String collectStillOwed(String amount);

  /// Under the months that a payment pays.
  ///
  /// In en, this message translates to:
  /// **'{amount} is more than the fees owed.'**
  String collectTooMuch(String amount);

  /// No description provided for @collectWhoMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose a member'**
  String get collectWhoMissing;

  /// Between two dates.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String dayToDay(String from, String to);

  /// Under an amount or a charge: the day it is to be paid.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String dueDate(String date);

  /// The label of a day of the month. Choices: "The 1st", "The last day".
  ///
  /// In en, this message translates to:
  /// **'Due each month on'**
  String get dueEachMonth;

  /// A choice in a list of the days of a month.
  ///
  /// In en, this message translates to:
  /// **'The day each member joined'**
  String get dueJoiningDay;

  /// A choice in a list of the days of a month.
  ///
  /// In en, this message translates to:
  /// **'{day, select, 1{The 1st} 2{The 2nd} 3{The 3rd} 21{The 21st} 22{The 22nd} 23{The 23rd} 31{The last day} other{The {day}th}}'**
  String dueOnDay(String day);

  /// About a member: they do not pay the fee of the group.
  ///
  /// In en, this message translates to:
  /// **'Own fee'**
  String get factOwnFee;

  /// A heading: what a member pays each month.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get fee;

  /// A member with a fee of their own pays the fee of the group again.
  ///
  /// In en, this message translates to:
  /// **'Back to {amount} a month, the fee of {group}, and any change to it from then on.'**
  String feeBack(String amount, String group);

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Change the fee'**
  String get feeChange;

  /// Under the month the new fee starts from.
  ///
  /// In en, this message translates to:
  /// **'{month} and earlier stay at {amount}.'**
  String feeEarlier(String month, String amount);

  /// What a member pays today. "Change the fee" is the choice feeChange.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month, the group\'s fee. For a discount or a new fee from a month, use Change the fee.'**
  String feeEditGroup(String amount);

  /// What a member pays today. "Change the fee" is the choice feeChange.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month, a fee of their own. For a discount or a new fee from a month, use Change the fee.'**
  String feeEditOwn(String amount);

  /// The label of an amount, when several members are added at once.
  ///
  /// In en, this message translates to:
  /// **'Monthly fee for each'**
  String get feeForEach;

  /// The label of a month: the first one it counts for.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get feeFrom;

  /// Under the month the new fee starts from: no month keeps the old fee.
  ///
  /// In en, this message translates to:
  /// **'From the first month.'**
  String get feeFromFirst;

  /// No description provided for @feeGroupHelp.
  ///
  /// In en, this message translates to:
  /// **'The group\'s fee. When it changes, theirs changes too.'**
  String get feeGroupHelp;

  /// No description provided for @feeMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the monthly fee'**
  String get feeMissing;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Monthly fee'**
  String get feeMonthly;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'New monthly fee'**
  String get feeNew;

  /// No description provided for @feeNewMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the new monthly fee'**
  String get feeNewMissing;

  /// What a member pays today.
  ///
  /// In en, this message translates to:
  /// **'{name} pays {amount} a month now, the fee of {group}.'**
  String feeNowGroup(String name, String amount, String group);

  /// What a member pays today: not the fee of the group.
  ///
  /// In en, this message translates to:
  /// **'{name} pays {amount} a month now, a fee of their own.'**
  String feeNowOwn(String name, String amount);

  /// A choice beside "Their own fee".
  ///
  /// In en, this message translates to:
  /// **'The group\'s fee'**
  String get feeOfGroup;

  /// A choice beside "The group's fee".
  ///
  /// In en, this message translates to:
  /// **'Their own fee'**
  String get feeOwn;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Their monthly fee'**
  String get feeOwnAmount;

  /// No description provided for @feeOwnHelp.
  ///
  /// In en, this message translates to:
  /// **'A fee of their own. Changes to the group fee will not count for them.'**
  String get feeOwnHelp;

  /// No description provided for @feeOwnMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter their monthly fee'**
  String get feeOwnMissing;

  /// No description provided for @feeOwnText.
  ///
  /// In en, this message translates to:
  /// **'A discount, a scholarship or a different fee. Changes to the group fee no longer count for them.'**
  String get feeOwnText;

  /// No description provided for @feePaidAhead.
  ///
  /// In en, this message translates to:
  /// **'Money already paid for those months counts towards the new fee.'**
  String get feePaidAhead;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Change fee'**
  String get feeSave;

  /// Under an amount of zero: the member has not come yet.
  ///
  /// In en, this message translates to:
  /// **'the first fee is due on {date}'**
  String firstFeeDue(String date);

  /// A class, a batch or a plan with one monthly fee. A heading, the label of a name, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get group;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add group'**
  String get groupAdd;

  /// The first line of the list of groups.
  ///
  /// In en, this message translates to:
  /// **'All members'**
  String get groupAllMembers;

  /// A choice in the menu of a group: an amount each member owes once.
  ///
  /// In en, this message translates to:
  /// **'A charge for everyone'**
  String get groupCharge;

  /// Under "All members".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 group} other{{count} groups}}'**
  String groupCount(int count);

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get groupDelete;

  /// No description provided for @groupDeleteText.
  ///
  /// In en, this message translates to:
  /// **'The group has no members, so nothing else is removed.'**
  String get groupDeleteText;

  /// A choice in a menu that cannot be pressed.
  ///
  /// In en, this message translates to:
  /// **'Delete group (it has members)'**
  String get groupDeleteUsed;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Edit group'**
  String get groupEdit;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Monthly fee of the group'**
  String get groupFee;

  /// In place of the fee of a group that has members. "Change the fee" is the choice feeChange.
  ///
  /// In en, this message translates to:
  /// **'The fee is {amount} a month now. To set a new fee from a month, use Change the fee.'**
  String groupFeeFixed(String amount);

  /// No description provided for @groupFeeMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the monthly fee of the group'**
  String get groupFeeMissing;

  /// What each member of a group pays today.
  ///
  /// In en, this message translates to:
  /// **'The fee is {amount} a month now.'**
  String groupFeeNow(String amount);

  /// After "5 members pay the new fee.".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 with a fee of their own keeps it.} other{{count} with a fee of their own keep theirs.}}'**
  String groupFeeOwn(int count);

  /// Under the new fee of a group.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member pays the new fee.} other{{count} members pay the new fee.}}'**
  String groupFeePay(int count);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Change the fee of {group}'**
  String groupFeeTitle(String group);

  /// No description provided for @groupHint.
  ///
  /// In en, this message translates to:
  /// **'Class 5, Morning batch, Gold plan'**
  String get groupHint;

  /// Under a group.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String groupMembers(int count);

  /// No description provided for @groupNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Name the group, such as Class 5 or Morning batch'**
  String get groupNameMissing;

  /// A title, a button and a choice.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get groupNew;

  /// Shown when the mouse rests on a menu.
  ///
  /// In en, this message translates to:
  /// **'Group options'**
  String get groupOptions;

  /// Under a group: how many of its members are late.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue'**
  String groupOverdue(int count);

  /// Under a group: how many of its members have paid this month.
  ///
  /// In en, this message translates to:
  /// **'{count} paid'**
  String groupPaid(int count);

  /// Classes, batches or plans. A title, a heading, and above their number.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @groupsNone.
  ///
  /// In en, this message translates to:
  /// **'No groups yet.'**
  String get groupsNone;

  /// No description provided for @guideAdd.
  ///
  /// In en, this message translates to:
  /// **'Press here to add your first member or student.'**
  String get guideAdd;

  /// No description provided for @guideCollect.
  ///
  /// In en, this message translates to:
  /// **'When someone pays, press here. You can take one month or several.'**
  String get guideCollect;

  /// "It" is the group: a class, batch or plan.
  ///
  /// In en, this message translates to:
  /// **'Type what each member of it pays a month.'**
  String get guideFee;

  /// No description provided for @guideGroup.
  ///
  /// In en, this message translates to:
  /// **'Type the class, batch or plan they are in, such as Class 5 or Morning.'**
  String get guideGroup;

  /// No description provided for @guideMonth.
  ///
  /// In en, this message translates to:
  /// **'This month at a glance: how much came in, and who has not paid yet.'**
  String get guideMonth;

  /// No description provided for @guideName.
  ///
  /// In en, this message translates to:
  /// **'Type the name of the member.'**
  String get guideName;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to save the member.'**
  String get guideSave;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add a member'**
  String get homeAddFirst;

  /// Shown when the mouse rests on Add member. Ctrl+M is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Add a member or student (Ctrl+M)'**
  String get homeAddHint;

  /// A choice above the list of members, with their number.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String homeAll(int count);

  /// A choice above the list of members, beside the names of the groups.
  ///
  /// In en, this message translates to:
  /// **'All groups'**
  String get homeAllGroups;

  /// Shown when the mouse rests on Collect fee. Ctrl+I is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Record a fee received (Ctrl+I)'**
  String get homeCollectHint;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Every fee, month by month'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add your classes, batches or plans and the members in each. See at a glance who has paid this month and who has not, collect one month or several, give a receipt, and remind everyone who is late in a few taps.'**
  String get homeEmptyText;

  /// A choice above the list of members, with their number: they do not come any more.
  ///
  /// In en, this message translates to:
  /// **'Left {count}'**
  String homeLeft(int count);

  /// Under the fees of this month.
  ///
  /// In en, this message translates to:
  /// **'{members, plural, =1{{paid} of 1 member has paid this month.} other{{paid} of {members} members have paid this month.}}'**
  String homeMembersPaid(int members, int paid);

  /// In place of a list: no member fits what was chosen or searched for.
  ///
  /// In en, this message translates to:
  /// **'No members here.'**
  String get homeNobodyHere;

  /// No description provided for @homeNobodyPays.
  ///
  /// In en, this message translates to:
  /// **'No member pays this month yet.'**
  String get homeNobodyPays;

  /// No description provided for @homeNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No members yet. Add one, or paste a list of names.'**
  String get homeNoMembers;

  /// No description provided for @homeNoneChosen.
  ///
  /// In en, this message translates to:
  /// **'No member chosen'**
  String get homeNoneChosen;

  /// No description provided for @homeNoneChosenText.
  ///
  /// In en, this message translates to:
  /// **'Choose a member on the list to see their months and payments.'**
  String get homeNoneChosenText;

  /// A choice above the list of members, with their number: the fee is not paid yet.
  ///
  /// In en, this message translates to:
  /// **'Not paid {count}'**
  String homeNotPaid(int count);

  /// After an amount: how much of the fees of this month has come in, out of the value.
  ///
  /// In en, this message translates to:
  /// **'of {amount} in'**
  String homeOfIn(String amount);

  /// A choice above the list of members, with their number: the fee is late.
  ///
  /// In en, this message translates to:
  /// **'Overdue {count}'**
  String homeOverdue(int count);

  /// A choice above the list of members, with their number: the fee is paid.
  ///
  /// In en, this message translates to:
  /// **'Paid {count}'**
  String homePaid(int count);

  /// A choice above the list of members, with their number: a part of the fee is paid.
  ///
  /// In en, this message translates to:
  /// **'Part paid {count}'**
  String homePartPaid(int count);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send a reminder to the 1 who owes} other{Send a reminder to all {count} who owe}}'**
  String homeRemind(int count);

  /// Under the changes of a member: how it was at the start.
  ///
  /// In en, this message translates to:
  /// **'Joined {group} on {date}.'**
  String joined(String group, String date);

  /// Under the changes of a member: how it was at the start.
  ///
  /// In en, this message translates to:
  /// **'Joined {group} on {date} with a fee of their own of {amount}.'**
  String joinedOwnFee(String group, String date, String amount);

  /// About a member who has not come yet.
  ///
  /// In en, this message translates to:
  /// **'Joins {date}'**
  String joinsOn(String date);

  /// The title of a calendar, and the label of a date: the last day a member comes.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get leaveLastDay;

  /// About a member who leaves.
  ///
  /// In en, this message translates to:
  /// **'Nothing will be owed.'**
  String get leaveNothingOwed;

  /// What a member who leaves still has to pay.
  ///
  /// In en, this message translates to:
  /// **'Still owed then: {amount}.'**
  String leaveOwed(String amount);

  /// Under the last day of a member.
  ///
  /// In en, this message translates to:
  /// **'The fee is owed up to the end of {month} and not after. Their history stays.'**
  String leaveOwedUpTo(String month);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'{name} is leaving'**
  String leaveTitle(String name);

  /// About a member: the last day they come.
  ///
  /// In en, this message translates to:
  /// **'Leaving {date}'**
  String leavingOn(String date);

  /// One who pays a monthly fee: a student, a gym member. A heading, the head of a column, and in place of a name that is not here.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get memberAdd;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Delete member'**
  String get memberDelete;

  /// "Member leaving" is the choice memberLeaving.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The member and 1 receipt will be removed, as if never entered. When a member leaves, use Member leaving instead to keep the history.} other{The member and {count} receipts will be removed, as if never entered. When a member leaves, use Member leaving instead to keep the history.}}'**
  String memberDeleteReceipts(int count);

  /// "Member leaving" is the choice memberLeaving.
  ///
  /// In en, this message translates to:
  /// **'The member will be removed, as if never entered. When a member leaves, use Member leaving instead to keep the history.'**
  String get memberDeleteText;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Edit member'**
  String get memberEdit;

  /// No description provided for @memberGoneText.
  ///
  /// In en, this message translates to:
  /// **'This member was deleted from the account.'**
  String get memberGoneText;

  /// Under the group of a member. "Move to another group" is the choice moveToOther.
  ///
  /// In en, this message translates to:
  /// **'From the start. To move them from a month on, use Move to another group.'**
  String get memberGroupHelp;

  /// The label of a group: the one a member was in at the start.
  ///
  /// In en, this message translates to:
  /// **'Joined in'**
  String get memberJoinedIn;

  /// The title of a calendar, and the label of a date.
  ///
  /// In en, this message translates to:
  /// **'Joined on'**
  String get memberJoinedOn;

  /// A button, and a choice in a menu: the member does not come any more.
  ///
  /// In en, this message translates to:
  /// **'Member leaving'**
  String get memberLeaving;

  /// No description provided for @memberNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the member\'s name'**
  String get memberNameMissing;

  /// A choice in a menu: the member stays, and the last day is taken back.
  ///
  /// In en, this message translates to:
  /// **'Not leaving after all'**
  String get memberNotLeaving;

  /// A choice beside "Paste a list".
  ///
  /// In en, this message translates to:
  /// **'One member'**
  String get memberOne;

  /// Shown when the mouse rests on a menu.
  ///
  /// In en, this message translates to:
  /// **'Member options'**
  String get memberOptions;

  /// Under the day a member joined.
  ///
  /// In en, this message translates to:
  /// **'The fee is owed for every month from {month}, the first one in full, and nothing before.'**
  String memberOwedFrom(String month);

  /// Under a phone number.
  ///
  /// In en, this message translates to:
  /// **'Theirs or a parent\'s, for reminders and receipts on WhatsApp or by text message'**
  String get memberPhoneHelp;

  /// A heading, and the head of a column with a number.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// A title, a button, and a choice in the menu of a group.
  ///
  /// In en, this message translates to:
  /// **'Add members'**
  String get membersAdd;

  /// A button, from two members up.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Add {count} members}}'**
  String membersAddCount(int count);

  /// What was read from a pasted list. The names are a list such as "Ali Raza, Hina Malik and 3 more".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member: {names}} other{{count} members: {names}}}'**
  String membersListed(int count, String names);

  /// No description provided for @membersMissing.
  ///
  /// In en, this message translates to:
  /// **'Paste or type one name on each line'**
  String get membersMissing;

  /// The label of a field: one name on each line.
  ///
  /// In en, this message translates to:
  /// **'Names'**
  String get membersNames;

  /// No description provided for @membersNamesHelp.
  ///
  /// In en, this message translates to:
  /// **'One name on each line. A phone number after a name is kept too.'**
  String get membersNamesHelp;

  /// Shown in an empty field: three names, one with a phone number.
  ///
  /// In en, this message translates to:
  /// **'Ali Raza 0300 1234567\nHina Malik\nUsman Tariq'**
  String get membersNamesHint;

  /// A choice beside "One member": many names at once.
  ///
  /// In en, this message translates to:
  /// **'Paste a list'**
  String get membersPaste;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get monthByMonth;

  /// Beside a heading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month late} other{{count} months late}}'**
  String monthsLate(int count);

  /// A button: the member goes to another group.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// Each member pays on the day of the month they joined on.
  ///
  /// In en, this message translates to:
  /// **'Fees in {group} are due on the day each joined.'**
  String moveDueJoined(String group);

  /// The last value is such as "the 1st" or "the last day".
  ///
  /// In en, this message translates to:
  /// **'Fees in {group} are due on {day}.'**
  String moveDueOn(String group, String day);

  /// No description provided for @moveNoGroup.
  ///
  /// In en, this message translates to:
  /// **'There is no other group yet. Add one first.'**
  String get moveNoGroup;

  /// The group of a member today.
  ///
  /// In en, this message translates to:
  /// **'{name} is in {group} now.'**
  String moveNow(String name, String group);

  /// About a member who goes to another group.
  ///
  /// In en, this message translates to:
  /// **'They keep their own fee of {amount}.'**
  String moveOwnFee(String amount);

  /// About a member who goes to another group.
  ///
  /// In en, this message translates to:
  /// **'From {month} they pay {amount} a month, the fee of {group}. Earlier months stay as they were.'**
  String moveText(String month, String amount, String group);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Move {name}'**
  String moveTitle(String name);

  /// The label of a group: where the member goes.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get moveTo;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Move to another group'**
  String get moveToOther;

  /// About a group or a member: the fee changes.
  ///
  /// In en, this message translates to:
  /// **'{amount} from {month}'**
  String nextFee(String amount, String month);

  /// The note of a line in a cash book: the member, the months and charges paid for and what was written, with commas between.
  ///
  /// In en, this message translates to:
  /// **'Fee: {about}'**
  String noteFee(String about);

  /// Under an amount of zero.
  ///
  /// In en, this message translates to:
  /// **'nothing owed yet'**
  String get nothingOwedYet;

  /// Inside a sentence, as what is owed: "owed for the fee for November 2026 and Exam fee". The months are written like "November 2026" or "October to December 2026".
  ///
  /// In en, this message translates to:
  /// **'the fee for {months}'**
  String owedFee(String months);

  /// Under an amount. The value "what" is a list such as "the fee for November 2026 and Exam fee".
  ///
  /// In en, this message translates to:
  /// **'owed for {what}'**
  String owedFor(String what);

  /// A payment that pays for months to come.
  ///
  /// In en, this message translates to:
  /// **'Paid ahead'**
  String get paidAhead;

  /// Under "Paid up".
  ///
  /// In en, this message translates to:
  /// **'to the end of {month}'**
  String paidToEndOf(String month);

  /// In place of an amount: the member owes nothing.
  ///
  /// In en, this message translates to:
  /// **'Paid up'**
  String get paidUp;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @paymentsNone.
  ///
  /// In en, this message translates to:
  /// **'No fee collected yet.'**
  String get paymentsNone;

  /// The title of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Fee receipt'**
  String get receipt;

  /// A line of a receipt: only a part of a charge such as "Exam fee".
  ///
  /// In en, this message translates to:
  /// **'{what} (part)'**
  String receiptChargePart(String what);

  /// A line of a receipt: what was still owed of a charge such as "Exam fee".
  ///
  /// In en, this message translates to:
  /// **'{what} (rest)'**
  String receiptChargeRest(String what);

  /// A title, after money was taken.
  ///
  /// In en, this message translates to:
  /// **'Fee collected: {amount}'**
  String receiptCollected(String amount);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Delete receipt'**
  String get receiptDelete;

  /// No description provided for @receiptDeleted.
  ///
  /// In en, this message translates to:
  /// **'Receipt deleted'**
  String get receiptDeleted;

  /// No description provided for @receiptDeletedText.
  ///
  /// In en, this message translates to:
  /// **'This payment no longer counts.'**
  String get receiptDeletedText;

  /// Before a receipt is deleted.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date} no longer counts, and the months and charges it paid are owed again.'**
  String receiptDeleteText(String amount, String date);

  /// No description provided for @receiptDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this receipt?'**
  String get receiptDeleteTitle;

  /// A line of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Fee for {month}'**
  String receiptMonth(String month);

  /// A line of a receipt: only a part of this month.
  ///
  /// In en, this message translates to:
  /// **'Fee for {month} (part)'**
  String receiptMonthPart(String month);

  /// A line of a receipt: what was still owed for this month.
  ///
  /// In en, this message translates to:
  /// **'Fee for {month} (rest)'**
  String receiptMonthRest(String month);

  /// A line of a receipt: the part that pays no month.
  ///
  /// In en, this message translates to:
  /// **'More than the fees owed'**
  String get receiptMore;

  /// A reminder on the phone, from two members up. The month is a name such as "November".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} members have not paid the {month} fee, {amount} in all}}'**
  String remindMany(int count, String month, String amount);

  /// A reminder on the phone. The month is a name such as "November".
  ///
  /// In en, this message translates to:
  /// **'{name} has not paid the {month} fee, {amount}'**
  String remindOne(String name, String month, String amount);

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'Fee reminder'**
  String get remindSubject;

  /// Above an amount, and the head of a column: what was to be paid in this month.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get reportDue;

  /// The head of a column: the months and charges that are owed.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get reportFor;

  /// After the name of a group: this member does not come any more.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get reportLeft;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Members owing'**
  String get reportMembersOwing;

  /// No description provided for @reportNobodyOwes.
  ///
  /// In en, this message translates to:
  /// **'No member owes a fee.'**
  String get reportNobodyOwes;

  /// In place of the name of a group: it is not here any more.
  ///
  /// In en, this message translates to:
  /// **'No group'**
  String get reportNoGroup;

  /// In the column Late.
  ///
  /// In en, this message translates to:
  /// **'Not late'**
  String get reportNotLate;

  /// The head of a column: an amount.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get reportOwed;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Owed in all'**
  String get reportOwedInAll;

  /// Above an amount, and the head of a column: what came in during this month.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get reportPaid;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get searchHint;

  /// About a member: the day they joined.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String since(String date);

  /// On a member: they do not come any more.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get statusLeft;

  /// About a group or a member. The second value is such as "the 1st" or "the last day".
  ///
  /// In en, this message translates to:
  /// **'{fee} a month, due on {day}'**
  String terms(String fee, String day);

  /// About a group: each member pays on the day of the month they joined on.
  ///
  /// In en, this message translates to:
  /// **'{fee} a month, due on the day each joined'**
  String termsJoined(String fee);

  /// In place of the name of a group, inside a sentence: "the fee of their group".
  ///
  /// In en, this message translates to:
  /// **'their group'**
  String get theirGroup;

  /// Under an amount: the fee for a month.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get tileAMonth;

  /// Under a member: charges that are not paid. The value is a list such as "Exam fee, Books".
  ///
  /// In en, this message translates to:
  /// **'{charges} owed'**
  String tileChargesOwed(String charges);

  /// Under an amount: what is still to be paid of the fee.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get tileLeft;

  /// Under an amount: the fee that is late.
  ///
  /// In en, this message translates to:
  /// **'owed'**
  String get tileOwed;

  /// What a charge can be for. Offered in a list, and then saved as it is written here.
  ///
  /// In en, this message translates to:
  /// **'Admission'**
  String get usualAdmission;

  /// What a charge can be for. Offered in a list, and then saved as it is written here.
  ///
  /// In en, this message translates to:
  /// **'Annual charges'**
  String get usualAnnual;

  /// What a charge can be for. Offered in a list, and then saved as it is written here.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get usualBooks;

  /// What a charge can be for. Offered in a list, and then saved as it is written here.
  ///
  /// In en, this message translates to:
  /// **'Exam fee'**
  String get usualExam;

  /// What a charge can be for. Offered in a list, and then saved as it is written here.
  ///
  /// In en, this message translates to:
  /// **'Late fee'**
  String get usualLate;

  /// What a charge can be for. Offered in a list, and then saved as it is written here.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get usualRegistration;

  /// What a charge can be for. Offered in a list, and then saved as it is written here.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get usualTrip;

  /// What a charge can be for. Offered in a list, and then saved as it is written here.
  ///
  /// In en, this message translates to:
  /// **'Uniform'**
  String get usualUniform;
}

class _FeesTextsDelegate extends LocalizationsDelegate<FeesTexts> {
  const _FeesTextsDelegate();

  @override
  Future<FeesTexts> load(Locale locale) {
    return SynchronousFuture<FeesTexts>(lookupFeesTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_FeesTextsDelegate old) => false;
}

FeesTexts lookupFeesTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return FeesTextsEn();
  }

  throw FlutterError(
    'FeesTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
