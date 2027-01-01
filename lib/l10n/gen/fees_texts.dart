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

  /// No description provided for @addGroup.
  ///
  /// In en, this message translates to:
  /// **'Add group'**
  String get addGroup;

  /// No description provided for @addMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get addMember;

  /// No description provided for @addMembers.
  ///
  /// In en, this message translates to:
  /// **'Add members'**
  String get addMembers;

  /// A button: saves a pasted list of members.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Add {count} members}}'**
  String addMembersCount(int count);

  /// What a member pays.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String aMonth(String amount);

  /// The label of a field: a charge that every member of a group owes.
  ///
  /// In en, this message translates to:
  /// **'Amount for each member'**
  String get amountForEach;

  /// No description provided for @amountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get amountMissing;

  /// No description provided for @amountReceived.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get amountReceived;

  /// A message to a member or a parent, after "Hello.". What is owed is such as "the fee for March 2027".
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} for {name}, {what}, is due now. Thank you.'**
  String askDueNow(String amount, String name, String what);

  /// A message to a member or a parent, after "Hello.". What is owed is such as "the fee for March 2027".
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} for {name}, {what}, is due on {day}. Thank you.'**
  String askDueOn(String amount, String name, String what, String day);

  /// The start of a message to a member or a parent.
  ///
  /// In en, this message translates to:
  /// **'Hello.'**
  String get askHello;

  /// The start of a message to a member or a parent, with the name of the academy or club.
  ///
  /// In en, this message translates to:
  /// **'Hello, this is {from}.'**
  String askHelloFrom(String from);

  /// A message to a member or a parent, after "Hello.". What is owed is such as "the fee for March 2027".
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} is overdue for {name}: {what}. Please pay it at your earliest. Thank you.'**
  String askLate(String amount, String name, String what);

  /// A message to a member or a parent, after "Hello.".
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} for {name}, the fee for {month}, is due on {day}. Thank you.'**
  String askNext(String amount, String name, String month, String day);

  /// A message to a member or a parent, after "Hello.".
  ///
  /// In en, this message translates to:
  /// **'Thank you: the fees for {name} are paid in full.'**
  String askPaid(String name);

  /// A member who had a fee of their own pays that of the group again.
  ///
  /// In en, this message translates to:
  /// **'Back to {amount} a month, the fee of {group}, and any change to it from then on.'**
  String changeBackText(String amount, String group);

  /// A member who had a fee of their own pays that of the group again.
  ///
  /// In en, this message translates to:
  /// **'Back to {amount} a month, the fee of their group, and any change to it from then on.'**
  String changeBackTextNoGroup(String amount);

  /// Under a new fee: what the months before it cost.
  ///
  /// In en, this message translates to:
  /// **'{month} and earlier stay at {amount}.'**
  String changeEarlier(String month, String amount);

  /// No description provided for @changeFee.
  ///
  /// In en, this message translates to:
  /// **'Change the fee'**
  String get changeFee;

  /// A button: saves a new fee.
  ///
  /// In en, this message translates to:
  /// **'Change fee'**
  String get changeFeeDo;

  /// A title, with the name of a group.
  ///
  /// In en, this message translates to:
  /// **'Change the fee of {name}'**
  String changeFeeOf(String name);

  /// Under a new fee: there are no months before it.
  ///
  /// In en, this message translates to:
  /// **'From the first month.'**
  String get changeFirstMonth;

  /// The label of a month: the first one with the new fee, or in the new group.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get changeFrom;

  /// The fee of a group.
  ///
  /// In en, this message translates to:
  /// **'The fee is {amount} a month now.'**
  String changeGroupNow(String amount);

  /// Members of a group whose fee changes, after how many pay the new one.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 with a fee of their own keeps it.} other{{count} with a fee of their own keep theirs.}}'**
  String changeKeepOwn(int count);

  /// What a member pays before a change.
  ///
  /// In en, this message translates to:
  /// **'{name} pays {amount} a month now, the fee of {group}.'**
  String changeMemberGroup(String name, String amount, String group);

  /// What a member pays before a change.
  ///
  /// In en, this message translates to:
  /// **'{name} pays {amount} a month now, the fee of their group.'**
  String changeMemberNoGroup(String name, String amount);

  /// What a member pays before a change.
  ///
  /// In en, this message translates to:
  /// **'{name} pays {amount} a month now, a fee of their own.'**
  String changeMemberOwn(String name, String amount);

  /// No description provided for @changeMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the new monthly fee'**
  String get changeMissing;

  /// No description provided for @changeNew.
  ///
  /// In en, this message translates to:
  /// **'New monthly fee'**
  String get changeNew;

  /// No description provided for @changePaidAhead.
  ///
  /// In en, this message translates to:
  /// **'Money already paid for those months counts towards the new fee.'**
  String get changePaidAhead;

  /// Under a new fee of a group.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member pays the new fee.} other{{count} members pay the new fee.}}'**
  String changePays(int count);

  /// A heading: the changes of a member's fee and group.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get changes;

  /// Under a change of a fee or a group.
  ///
  /// In en, this message translates to:
  /// **'From {month}'**
  String changeSince(String month);

  /// No description provided for @changeTakeBack.
  ///
  /// In en, this message translates to:
  /// **'Take back this change'**
  String get changeTakeBack;

  /// A button: removes a change of a fee or a group.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get changeTakeBackDo;

  /// Before a change of a fee or a group is removed.
  ///
  /// In en, this message translates to:
  /// **'From {month} it goes back to what it was before.'**
  String changeTakeBackText(String month);

  /// No description provided for @changeTakeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this change?'**
  String get changeTakeBackTitle;

  /// A choice: the member pays what the group pays.
  ///
  /// In en, this message translates to:
  /// **'The group\'s fee'**
  String get changeTheirGroup;

  /// No description provided for @changeTheirNew.
  ///
  /// In en, this message translates to:
  /// **'Their monthly fee'**
  String get changeTheirNew;

  /// No description provided for @changeTheirNewHelp.
  ///
  /// In en, this message translates to:
  /// **'A discount, a scholarship or a different fee. Changes to the group fee no longer count for them.'**
  String get changeTheirNewHelp;

  /// A choice: the member pays something else than the group.
  ///
  /// In en, this message translates to:
  /// **'Their own fee'**
  String get changeTheirOwn;

  /// No description provided for @changeTheirsMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter their monthly fee'**
  String get changeTheirsMissing;

  /// A charge that was deleted, so its name is not known.
  ///
  /// In en, this message translates to:
  /// **'A charge'**
  String get charge;

  /// A button: saves a charge.
  ///
  /// In en, this message translates to:
  /// **'Add charge'**
  String get chargeAdd;

  /// No description provided for @chargeAddMore.
  ///
  /// In en, this message translates to:
  /// **'Add a charge, such as admission or an exam fee'**
  String get chargeAddMore;

  /// In the menu of a member.
  ///
  /// In en, this message translates to:
  /// **'Add a charge'**
  String get chargeAddTo;

  /// A charge offered to choose, later the user's own text.
  ///
  /// In en, this message translates to:
  /// **'Admission'**
  String get chargeAdmission;

  /// A charge offered to choose, later the user's own text.
  ///
  /// In en, this message translates to:
  /// **'Annual charges'**
  String get chargeAnnual;

  /// A charge offered to choose, later the user's own text: the price of books.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get chargeBooks;

  /// No description provided for @chargeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this charge'**
  String get chargeDelete;

  /// Before a charge is deleted.
  ///
  /// In en, this message translates to:
  /// **'{what}, {amount}.'**
  String chargeDeleteText(String what, String amount);

  /// Before a charge is deleted that is paid in part or in full.
  ///
  /// In en, this message translates to:
  /// **'{what}, {amount}, and the {paid} paid towards it.'**
  String chargeDeleteTextPaid(String what, String amount, String paid);

  /// No description provided for @chargeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this charge?'**
  String get chargeDeleteTitle;

  /// Under a charge for a group.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Each of the 1 member in {group} owes it once, until it is paid.} other{Each of the {count} members in {group} owes it once, until it is paid.}}'**
  String chargeEach(int count, String group);

  /// In the menu of a group.
  ///
  /// In en, this message translates to:
  /// **'A charge for everyone'**
  String get chargeEveryone;

  /// A charge offered to choose, later the user's own text.
  ///
  /// In en, this message translates to:
  /// **'Exam fee'**
  String get chargeExam;

  /// A title, with the name of a member or a group.
  ///
  /// In en, this message translates to:
  /// **'A charge for {name}'**
  String chargeFor(String name);

  /// A charge offered to choose, later the user's own text: for paying late.
  ///
  /// In en, this message translates to:
  /// **'Late fee'**
  String get chargeLate;

  /// Beside a charge that is paid in part: what is still to pay.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String chargeLeft(String amount);

  /// Under a charge for a group.
  ///
  /// In en, this message translates to:
  /// **'Nobody is in {group} now.'**
  String chargeNobody(String group);

  /// No description provided for @chargeOnce.
  ///
  /// In en, this message translates to:
  /// **'Owed once, on top of the monthly fee, until it is paid.'**
  String get chargeOnce;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Owed from'**
  String get chargeOwedFrom;

  /// Beside a charge that is not owed yet.
  ///
  /// In en, this message translates to:
  /// **'Owed from {date}'**
  String chargeOwedFromDay(String date);

  /// A charge offered to choose, later the user's own text.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get chargeRegistration;

  /// A heading: what a member owes once, on top of the monthly fee.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get charges;

  /// No description provided for @chargesNone.
  ///
  /// In en, this message translates to:
  /// **'One-time charges, such as admission or an exam fee, are owed on top of the monthly fee.'**
  String get chargesNone;

  /// Beside the heading of the charges.
  ///
  /// In en, this message translates to:
  /// **'{amount} owed'**
  String chargesOwed(String amount);

  /// A charge offered to choose, later the user's own text: a journey of the class.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get chargeTrip;

  /// A charge offered to choose, later the user's own text.
  ///
  /// In en, this message translates to:
  /// **'Uniform'**
  String get chargeUniform;

  /// The label of a field: what a charge is for.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get chargeWhat;

  /// An example in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Admission, exam fee'**
  String get chargeWhatHint;

  /// No description provided for @chargeWhatMissing.
  ///
  /// In en, this message translates to:
  /// **'Say what it is for'**
  String get chargeWhatMissing;

  /// No description provided for @collect.
  ///
  /// In en, this message translates to:
  /// **'Collect fee'**
  String get collect;

  /// No description provided for @collectAfterNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing owed after this.'**
  String get collectAfterNothing;

  /// Under an amount that is being collected.
  ///
  /// In en, this message translates to:
  /// **'Still owed after this: {amount}'**
  String collectAfterOwed(String amount);

  /// Under an amount that is being collected.
  ///
  /// In en, this message translates to:
  /// **'Paid up to {month} after this.'**
  String collectAfterUpTo(String month);

  /// Under an amount that is being collected.
  ///
  /// In en, this message translates to:
  /// **'{amount} is more than the fees owed.'**
  String collectBeyond(String amount);

  /// Under a charge that is not owed yet.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String collectChargeDue(String date);

  /// Under a charge: what was paid of it so far.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid'**
  String collectChargePaid(String amount);

  /// In a list of what a payment pays: a part of this charge.
  ///
  /// In en, this message translates to:
  /// **'{what}, part'**
  String collectChargePart(String what);

  /// Under a charge: the day from which it is owed.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String collectChargeSince(String date);

  /// No description provided for @collectChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a member'**
  String get collectChoose;

  /// No description provided for @collectMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the fee received'**
  String get collectMissing;

  /// A heading over a choice of how many months are paid.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get collectMonths;

  /// A choice: how many months are paid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String collectMonthsCount(int count);

  /// About a member who owes nothing.
  ///
  /// In en, this message translates to:
  /// **'Paid up. {month} is due on {date}.'**
  String collectNextDue(String month, String date);

  /// No description provided for @collectNoMember.
  ///
  /// In en, this message translates to:
  /// **'Add a member first.'**
  String get collectNoMember;

  /// No description provided for @collectNotFound.
  ///
  /// In en, this message translates to:
  /// **'No member found.'**
  String get collectNotFound;

  /// No description provided for @collectNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing is owed.'**
  String get collectNothing;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get collectOn;

  /// About a member. What is owed is such as "the fee for March 2027".
  ///
  /// In en, this message translates to:
  /// **'{amount} owed for {what}.'**
  String collectOwedFor(String amount, String what);

  /// In a list of months that a payment pays: a part of this one.
  ///
  /// In en, this message translates to:
  /// **'{month}, part'**
  String collectPart(String month);

  /// A heading over the months and charges that an amount pays.
  ///
  /// In en, this message translates to:
  /// **'This pays'**
  String get collectPays;

  /// In a list of months that a payment pays: what was still owed for this one.
  ///
  /// In en, this message translates to:
  /// **'{month}, the rest'**
  String collectRest(String month);

  /// A choice in a list of the days of a month.
  ///
  /// In en, this message translates to:
  /// **'{day, select, 1{The 1st} 2{The 2nd} 3{The 3rd} 21{The 21st} 22{The 22nd} 23{The 23rd} other{The {day}th}}'**
  String dayChoice(String day);

  /// A choice beside the days of a month: when the fee is due.
  ///
  /// In en, this message translates to:
  /// **'The day each member joined'**
  String get dayChoiceJoining;

  /// A choice in a list of the days of a month.
  ///
  /// In en, this message translates to:
  /// **'The last day'**
  String get dayChoiceLast;

  /// The days a member was there.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String dayToDay(String from, String to);

  /// The label of a choice of a day.
  ///
  /// In en, this message translates to:
  /// **'Due each month on'**
  String get dueDay;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get fee;

  /// A new fee that starts later.
  ///
  /// In en, this message translates to:
  /// **'{amount} from {month}'**
  String feeFrom(String amount, String month);

  /// No description provided for @feeMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the monthly fee'**
  String get feeMissing;

  /// No description provided for @feeOfGroup.
  ///
  /// In en, this message translates to:
  /// **'Monthly fee of the group'**
  String get feeOfGroup;

  /// No description provided for @feeOfGroupMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the monthly fee of the group'**
  String get feeOfGroupMissing;

  /// About a member who does not pay what the group pays.
  ///
  /// In en, this message translates to:
  /// **'Own fee'**
  String get feeOwn;

  /// What is owed, inside a sentence such as "Rs 500 owed for the fee for March 2027.".
  ///
  /// In en, this message translates to:
  /// **'the fee for {months}'**
  String feesOf(String months);

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get group;

  /// No description provided for @groupDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get groupDelete;

  /// No description provided for @groupDeleteHasMembers.
  ///
  /// In en, this message translates to:
  /// **'Delete group (it has members)'**
  String get groupDeleteHasMembers;

  /// No description provided for @groupDeleteText.
  ///
  /// In en, this message translates to:
  /// **'The group has no members, so nothing else is removed.'**
  String get groupDeleteText;

  /// No description provided for @groupEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit group'**
  String get groupEdit;

  /// In the form of a group. "Change the fee" is in its menu.
  ///
  /// In en, this message translates to:
  /// **'The fee is {amount} a month now. To set a new fee from a month, use Change the fee.'**
  String groupFeeFixed(String amount);

  /// Examples in an empty field: names of groups.
  ///
  /// In en, this message translates to:
  /// **'Class 5, Morning batch, Gold plan'**
  String get groupHint;

  /// Under a group: how many members are late.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue'**
  String groupLate(int count);

  /// Under a group.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String groupMembers(int count);

  /// No description provided for @groupMissing.
  ///
  /// In en, this message translates to:
  /// **'Name the group, such as Class 5 or Morning batch'**
  String get groupMissing;

  /// No description provided for @groupNew.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get groupNew;

  /// No description provided for @groupOptions.
  ///
  /// In en, this message translates to:
  /// **'Group options'**
  String get groupOptions;

  /// Under a group: how many members have paid this month.
  ///
  /// In en, this message translates to:
  /// **'{count} paid'**
  String groupPaid(int count);

  /// No description provided for @groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @groupsAll.
  ///
  /// In en, this message translates to:
  /// **'All groups'**
  String get groupsAll;

  /// Under "All members".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 group} other{{count} groups}}'**
  String groupsCount(int count);

  /// No description provided for @groupsNone.
  ///
  /// In en, this message translates to:
  /// **'No groups yet.'**
  String get groupsNone;

  /// Under the name of a group or a member. The day is such as "the 3rd".
  ///
  /// In en, this message translates to:
  /// **'{fee} a month, due on {day}'**
  String groupTerms(String fee, String day);

  /// Under the name of a group.
  ///
  /// In en, this message translates to:
  /// **'{fee} a month, due on the day each joined'**
  String groupTermsJoining(String fee);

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

  /// No description provided for @guideFee.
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

  /// A change of a member's fee.
  ///
  /// In en, this message translates to:
  /// **'Back to the group\'s fee'**
  String get historyBack;

  /// About a member.
  ///
  /// In en, this message translates to:
  /// **'Joined {group} on {date}.'**
  String historyJoined(String group, String date);

  /// About a member whose first group was deleted.
  ///
  /// In en, this message translates to:
  /// **'Joined a group on {date}.'**
  String historyJoinedNoGroup(String date);

  /// About a member whose first group was deleted.
  ///
  /// In en, this message translates to:
  /// **'Joined a group on {date} with a fee of their own of {amount}.'**
  String historyJoinedNoGroupOwn(String date, String amount);

  /// About a member.
  ///
  /// In en, this message translates to:
  /// **'Joined {group} on {date} with a fee of their own of {amount}.'**
  String historyJoinedOwn(String group, String date, String amount);

  /// A change of a member's group.
  ///
  /// In en, this message translates to:
  /// **'Moved to {group}'**
  String historyMoved(String group);

  /// A change to a group that was deleted.
  ///
  /// In en, this message translates to:
  /// **'Moved to another group'**
  String get historyMovedAway;

  /// A change of a member's fee.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month, their own fee'**
  String historyOwn(String amount);

  /// No description provided for @homeAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a member'**
  String get homeAddFirst;

  /// A tip on a button.
  ///
  /// In en, this message translates to:
  /// **'Add a member or student (Ctrl+M)'**
  String get homeAddHint;

  /// A choice above the list of members, with their number.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String homeAll(int count);

  /// Under a member: the names of charges that are not paid.
  ///
  /// In en, this message translates to:
  /// **'{charges} owed'**
  String homeChargesOwed(String charges);

  /// A tip on a button.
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

  /// A choice above the list of members: those who are members no longer.
  ///
  /// In en, this message translates to:
  /// **'Left {count}'**
  String homeLeft(int count);

  /// Under the fees of this month.
  ///
  /// In en, this message translates to:
  /// **'{members, plural, =1{{paid} of 1 member has paid this month.} other{{paid} of {members} members have paid this month.}}'**
  String homeMembersPaid(int members, int paid);

  /// No description provided for @homeNobodyPays.
  ///
  /// In en, this message translates to:
  /// **'No member pays this month yet.'**
  String get homeNobodyPays;

  /// No description provided for @homeNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No members here.'**
  String get homeNoMembers;

  /// No description provided for @homeNoMembersYet.
  ///
  /// In en, this message translates to:
  /// **'No members yet. Add one, or paste a list of names.'**
  String get homeNoMembersYet;

  /// No description provided for @homeNotChosen.
  ///
  /// In en, this message translates to:
  /// **'No member chosen'**
  String get homeNotChosen;

  /// No description provided for @homeNotChosenText.
  ///
  /// In en, this message translates to:
  /// **'Choose a member on the list to see their months and payments.'**
  String get homeNotChosenText;

  /// A choice above the list of members, with their number.
  ///
  /// In en, this message translates to:
  /// **'Not paid {count}'**
  String homeNotPaid(int count);

  /// After the fees that came in this month: what is expected.
  ///
  /// In en, this message translates to:
  /// **'of {amount} in'**
  String homeOfIn(String amount);

  /// A choice above the list of members, with their number.
  ///
  /// In en, this message translates to:
  /// **'Overdue {count}'**
  String homeOverdue(int count);

  /// A choice above the list of members, with their number.
  ///
  /// In en, this message translates to:
  /// **'Paid {count}'**
  String homePaid(int count);

  /// A choice above the list of members, with their number.
  ///
  /// In en, this message translates to:
  /// **'Part paid {count}'**
  String homePartPaid(int count);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send a reminder to the 1 who owes} other{Send a reminder to all {count} who owe}}'**
  String homeRemindAll(int count);

  /// About a member who has not started yet.
  ///
  /// In en, this message translates to:
  /// **'Joins {date}'**
  String joins(String date);

  /// The label of a day: the last one of a member.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get leavingLastDay;

  /// No description provided for @leavingNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing will be owed.'**
  String get leavingNothing;

  /// About a member.
  ///
  /// In en, this message translates to:
  /// **'Leaving {date}'**
  String leavingOn(String date);

  /// When a member leaves.
  ///
  /// In en, this message translates to:
  /// **'Still owed then: {amount}.'**
  String leavingOwed(String amount);

  /// When a member leaves.
  ///
  /// In en, this message translates to:
  /// **'The fee is owed up to the end of {month} and not after. Their history stays.'**
  String leavingText(String month);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'{name} is leaving'**
  String leavingTitle(String name);

  /// About a person who is a member no longer.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member;

  /// No description provided for @memberDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete member'**
  String get memberDelete;

  /// Before a member is deleted. "Member leaving" is in the same menu.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The member and 1 receipt will be removed, as if never entered. When a member leaves, use Member leaving instead to keep the history.} other{The member and {count} receipts will be removed, as if never entered. When a member leaves, use Member leaving instead to keep the history.}}'**
  String memberDeleteReceipts(int count);

  /// Before a member is deleted. "Member leaving" is in the same menu.
  ///
  /// In en, this message translates to:
  /// **'The member will be removed, as if never entered. When a member leaves, use Member leaving instead to keep the history.'**
  String get memberDeleteText;

  /// No description provided for @memberEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit member'**
  String get memberEdit;

  /// The label of a field: the fee of every member in a list.
  ///
  /// In en, this message translates to:
  /// **'Monthly fee for each'**
  String get memberFeeEach;

  /// In the form of a member. "Change the fee" is in the menu of the member.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month, the group\'s fee. For a discount or a new fee from a month, use Change the fee.'**
  String memberFeeGroupNow(String amount);

  /// No description provided for @memberFeeGroupText.
  ///
  /// In en, this message translates to:
  /// **'The group\'s fee. When it changes, theirs changes too.'**
  String get memberFeeGroupText;

  /// In the form of a member. "Change the fee" is in the menu of the member.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month, a fee of their own. For a discount or a new fee from a month, use Change the fee.'**
  String memberFeeOwnNow(String amount);

  /// No description provided for @memberFeeOwnText.
  ///
  /// In en, this message translates to:
  /// **'A fee of their own. Changes to the group fee will not count for them.'**
  String get memberFeeOwnText;

  /// No description provided for @memberGone.
  ///
  /// In en, this message translates to:
  /// **'This member was deleted from the account.'**
  String get memberGone;

  /// Under the group of a member. "Move to another group" is in the menu of the member.
  ///
  /// In en, this message translates to:
  /// **'From the start. To move them from a month on, use Move to another group.'**
  String get memberGroupHelp;

  /// The label of a choice: the first group of a member who moved since.
  ///
  /// In en, this message translates to:
  /// **'Joined in'**
  String get memberJoinedIn;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Joined on'**
  String get memberJoinedOn;

  /// Under the day a member joined.
  ///
  /// In en, this message translates to:
  /// **'The fee is owed for every month from {month}, the first one in full, and nothing before.'**
  String memberJoinedText(String month);

  /// In the menu of a member, and a button: the member goes away.
  ///
  /// In en, this message translates to:
  /// **'Member leaving'**
  String get memberLeaving;

  /// No description provided for @memberMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the member\'s name'**
  String get memberMissing;

  /// No description provided for @memberNames.
  ///
  /// In en, this message translates to:
  /// **'Names'**
  String get memberNames;

  /// Under a pasted list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member: {names}} other{{count} members: {names}}}'**
  String memberNamesCount(int count, String names);

  /// Examples in an empty field: a name on each line, the first with a phone number.
  ///
  /// In en, this message translates to:
  /// **'Ali Raza 0300 1234567\nHina Malik\nUsman Tariq'**
  String get memberNamesHint;

  /// No description provided for @memberNamesMissing.
  ///
  /// In en, this message translates to:
  /// **'Paste or type one name on each line'**
  String get memberNamesMissing;

  /// No description provided for @memberNamesText.
  ///
  /// In en, this message translates to:
  /// **'One name on each line. A phone number after a name is kept too.'**
  String get memberNamesText;

  /// In the menu of a member.
  ///
  /// In en, this message translates to:
  /// **'Not leaving after all'**
  String get memberNotLeaving;

  /// A choice: add one member, not a list.
  ///
  /// In en, this message translates to:
  /// **'One member'**
  String get memberOne;

  /// No description provided for @memberOptions.
  ///
  /// In en, this message translates to:
  /// **'Member options'**
  String get memberOptions;

  /// A choice: add many members at once.
  ///
  /// In en, this message translates to:
  /// **'Paste a list'**
  String get memberPasteList;

  /// Under a phone number.
  ///
  /// In en, this message translates to:
  /// **'Theirs or a parent\'s, for reminders and receipts on WhatsApp or by text message'**
  String get memberPhoneText;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @membersAll.
  ///
  /// In en, this message translates to:
  /// **'All members'**
  String get membersAll;

  /// No description provided for @monthByMonth.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get monthByMonth;

  /// No description provided for @monthlyFee.
  ///
  /// In en, this message translates to:
  /// **'Monthly fee'**
  String get monthlyFee;

  /// Beside a heading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month late} other{{count} months late}}'**
  String monthsLate(int count);

  /// A button: a member goes to another group.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// When a member moves to a group.
  ///
  /// In en, this message translates to:
  /// **'Fees in {group} are due on the day each joined.'**
  String moveDueJoining(String group);

  /// When a member moves to a group. The day is such as "the 3rd".
  ///
  /// In en, this message translates to:
  /// **'Fees in {group} are due on {day}.'**
  String moveDueOn(String group, String day);

  /// When a member moves to a group.
  ///
  /// In en, this message translates to:
  /// **'They keep their own fee of {amount}.'**
  String moveKeepsOwn(String amount);

  /// A title: the member goes to another group.
  ///
  /// In en, this message translates to:
  /// **'Move {name}'**
  String moveMember(String name);

  /// No description provided for @moveNoGroup.
  ///
  /// In en, this message translates to:
  /// **'There is no other group yet. Add one first.'**
  String get moveNoGroup;

  /// Before a member moves to another group.
  ///
  /// In en, this message translates to:
  /// **'{name} is in {group} now.'**
  String moveNow(String name, String group);

  /// Before a member moves to another group.
  ///
  /// In en, this message translates to:
  /// **'{name} is in a group now.'**
  String moveNowNoGroup(String name);

  /// When a member moves to a group.
  ///
  /// In en, this message translates to:
  /// **'From {month} they pay {amount} a month, the fee of {group}. Earlier months stay as they were.'**
  String movePays(String month, String amount, String group);

  /// The label of a choice: the group a member goes to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get moveTo;

  /// No description provided for @moveToAnother.
  ///
  /// In en, this message translates to:
  /// **'Move to another group'**
  String get moveToAnother;

  /// A reminder on the day a fee is due. The month is its name only, such as March. There are always two or more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} members have not paid the {month} fee, {amount} in all}}'**
  String notPaidMany(int count, String month, String amount);

  /// A reminder on the day a fee is due. The month is its name only, such as March.
  ///
  /// In en, this message translates to:
  /// **'{name} has not paid the {month} fee, {amount}'**
  String notPaidOne(String name, String month, String amount);

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'the first fee is due on {date}'**
  String owedFirst(String date);

  /// Under an amount. What is owed is such as "the fee for March 2027".
  ///
  /// In en, this message translates to:
  /// **'owed for {what}'**
  String owedFor(String what);

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'nothing owed yet'**
  String get owedNothing;

  /// Under "Paid up".
  ///
  /// In en, this message translates to:
  /// **'to the end of {month}'**
  String owedUpTo(String month);

  /// A payment for months to come.
  ///
  /// In en, this message translates to:
  /// **'Paid ahead'**
  String get paidAhead;

  /// In place of an amount: nothing is owed.
  ///
  /// In en, this message translates to:
  /// **'Paid up'**
  String get paidUp;

  /// No description provided for @payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @paymentsNone.
  ///
  /// In en, this message translates to:
  /// **'No fee collected yet.'**
  String get paymentsNone;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Fee receipt'**
  String get receipt;

  /// After a fee was saved.
  ///
  /// In en, this message translates to:
  /// **'Fee collected: {amount}'**
  String receiptCollected(String amount);

  /// No description provided for @receiptDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete receipt'**
  String get receiptDelete;

  /// No description provided for @receiptDeletedText.
  ///
  /// In en, this message translates to:
  /// **'This payment no longer counts.'**
  String get receiptDeletedText;

  /// No description provided for @receiptDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt deleted'**
  String get receiptDeletedTitle;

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

  /// A line of a receipt.
  ///
  /// In en, this message translates to:
  /// **'More than the fees owed'**
  String get receiptMore;

  /// A line of a receipt: a part of this month or charge.
  ///
  /// In en, this message translates to:
  /// **'{what} (part)'**
  String receiptPart(String what);

  /// A line of a receipt: what was still owed for this month or charge.
  ///
  /// In en, this message translates to:
  /// **'{what} (rest)'**
  String receiptRest(String what);

  /// No description provided for @remindSubject.
  ///
  /// In en, this message translates to:
  /// **'Fee reminder'**
  String get remindSubject;

  /// The head of a column: the months and charges that are owed.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get reportFor;

  /// After the name of a group: the person is a member no longer.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get reportLeft;

  /// No description provided for @reportMembersOwing.
  ///
  /// In en, this message translates to:
  /// **'Members owing'**
  String get reportMembersOwing;

  /// No description provided for @reportNobodyOwes.
  ///
  /// In en, this message translates to:
  /// **'No member owes a fee.'**
  String get reportNobodyOwes;

  /// No description provided for @reportNoGroup.
  ///
  /// In en, this message translates to:
  /// **'No group'**
  String get reportNoGroup;

  /// No description provided for @reportNotLate.
  ///
  /// In en, this message translates to:
  /// **'Not late'**
  String get reportNotLate;

  /// No description provided for @reportOwed.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get reportOwed;

  /// No description provided for @reportOwedInAll.
  ///
  /// In en, this message translates to:
  /// **'Owed in all'**
  String get reportOwedInAll;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get searchHint;

  /// About a member.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String since(String date);

  /// Under an amount: the fee for a month.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get tileAMonth;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String tileDue(String date);

  /// Under an amount: what is still to pay.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get tileLeft;

  /// Under an amount: the fee that is late.
  ///
  /// In en, this message translates to:
  /// **'owed'**
  String get tileOwed;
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
