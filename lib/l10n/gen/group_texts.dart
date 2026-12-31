import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'group_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of GroupTexts
/// returned by `GroupTexts.of(context)`.
///
/// Applications need to include `GroupTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/group_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: GroupTexts.localizationsDelegates,
///   supportedLocales: GroupTexts.supportedLocales,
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
/// be consistent with the languages listed in the GroupTexts.supportedLocales
/// property.
abstract class GroupTexts {
  GroupTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static GroupTexts of(BuildContext context) {
    return Localizations.of<GroupTexts>(context, GroupTexts)!;
  }

  static const LocalizationsDelegate<GroupTexts> delegate = _GroupTextsDelegate();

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

  /// How a person stands after a payment.
  ///
  /// In en, this message translates to:
  /// **'{name} gets back {amount}'**
  String afterGets(String name, String amount);

  /// How a person stands after a payment.
  ///
  /// In en, this message translates to:
  /// **'{name} owes {amount}'**
  String afterOwes(String name, String amount);

  /// How a person stands after a payment.
  ///
  /// In en, this message translates to:
  /// **'{name} is settled up'**
  String afterSettled(String name);

  /// How the user stands after a payment.
  ///
  /// In en, this message translates to:
  /// **'You get back {amount}'**
  String afterYouGet(String amount);

  /// How the user stands after a payment.
  ///
  /// In en, this message translates to:
  /// **'You owe {amount}'**
  String afterYouOwe(String amount);

  /// How a person stands after a payment.
  ///
  /// In en, this message translates to:
  /// **'You are settled up'**
  String get afterYouSettled;

  /// Nobody owes anybody.
  ///
  /// In en, this message translates to:
  /// **'All even'**
  String get allEven;

  /// Beside an expense that is for one person.
  ///
  /// In en, this message translates to:
  /// **'All for {name}'**
  String allFor(String name);

  /// Beside an expense that is for one person whose name is not known.
  ///
  /// In en, this message translates to:
  /// **'All for someone'**
  String get allForSomeone;

  /// Beside an expense that is for the user alone.
  ///
  /// In en, this message translates to:
  /// **'All for You'**
  String get allForYou;

  /// A choice after Today: opens a calendar.
  ///
  /// In en, this message translates to:
  /// **'Another day'**
  String get anotherDay;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Everyone is settled up'**
  String get everyoneSettled;

  /// No description provided for @everyoneSettledStop.
  ///
  /// In en, this message translates to:
  /// **'Everyone is settled up.'**
  String get everyoneSettledStop;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseAdd;

  /// Under the parts of an expense.
  ///
  /// In en, this message translates to:
  /// **'Adds up to {amount}'**
  String expenseAddsUp(String amount);

  /// A button: nobody is chosen any more.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get expenseClearAll;

  /// No description provided for @expenseDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Its amount comes off everyone\'s balance. This cannot be undone.'**
  String get expenseDeleteText;

  /// No description provided for @expenseDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get expenseDeleteTitle;

  /// No description provided for @expenseEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get expenseEdit;

  /// A button: everyone is chosen.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get expenseEveryone;

  /// No description provided for @expenseNoAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount to see each part'**
  String get expenseNoAmount;

  /// No description provided for @expenseNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Anything to remember about it'**
  String get expenseNoteHint;

  /// Under the amounts of who paid: they come to the whole expense.
  ///
  /// In en, this message translates to:
  /// **'Paid in full: {amount}'**
  String expensePaidFull(String amount);

  /// No description provided for @expensePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo of the bill'**
  String get expensePhoto;

  /// How many expenses a group has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 expense} other{{count} expenses}}'**
  String expenses(int count);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save expense'**
  String get expenseSave;

  /// A choice: more than one person paid.
  ///
  /// In en, this message translates to:
  /// **'Several people'**
  String get expenseSeveral;

  /// A heading above the ways to share the cost.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get expenseSplit;

  /// The label of a field: what the money was for.
  ///
  /// In en, this message translates to:
  /// **'What was it'**
  String get expenseWhat;

  /// No description provided for @expenseWhatHint.
  ///
  /// In en, this message translates to:
  /// **'Dinner, fuel, the hotel'**
  String get expenseWhatHint;

  /// No description provided for @expenseWhatMissing.
  ///
  /// In en, this message translates to:
  /// **'Say what it was'**
  String get expenseWhatMissing;

  /// A heading above days to choose from.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get expenseWhen;

  /// Above an amount, beside a name.
  ///
  /// In en, this message translates to:
  /// **'Gets back'**
  String get getsBack;

  /// In a table, beside a name.
  ///
  /// In en, this message translates to:
  /// **'Gets back {amount}'**
  String getsBackAmount(String amount);

  /// No description provided for @guideExpense.
  ///
  /// In en, this message translates to:
  /// **'When someone pays for the group, press here. It is shared between everyone.'**
  String get guideExpense;

  /// No description provided for @guideName.
  ///
  /// In en, this message translates to:
  /// **'Type a name and press Add, once for each person. You are in the group already.'**
  String get guideName;

  /// No description provided for @guideOwes.
  ///
  /// In en, this message translates to:
  /// **'Who owes whom shows here, in as few payments as possible.'**
  String get guideOwes;

  /// No description provided for @guidePeople.
  ///
  /// In en, this message translates to:
  /// **'Press here to add the people who share the costs.'**
  String get guidePeople;

  /// No description provided for @guideStart.
  ///
  /// In en, this message translates to:
  /// **'Press to start the group.'**
  String get guideStart;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Split costs with a group'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add the people on the trip, in the flat or at the dinner, then each expense and who paid it. Everyone sees who owes whom, in as few payments as possible.'**
  String get homeEmptyText;

  /// No description provided for @homeEmptyViewer.
  ///
  /// In en, this message translates to:
  /// **'The group is not set up yet. It shows here once the owner adds the people.'**
  String get homeEmptyViewer;

  /// Shown when the mouse rests on Add expense. Ctrl+O is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'What it was, who paid and who it is for (Ctrl+O)'**
  String get homeExpenseHint;

  /// A heading above the history of the group.
  ///
  /// In en, this message translates to:
  /// **'Expenses and payments'**
  String get homeLines;

  /// Shown when the mouse rests on Settle up. Ctrl+I is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Record a payment between two people (Ctrl+I)'**
  String get homeSettleHint;

  /// A choice in a menu: others can open the account.
  ///
  /// In en, this message translates to:
  /// **'Share with the group'**
  String get homeShare;

  /// A mark on a person who is no longer in the group.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// Beside an expense: how many people share it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Split by amounts between {count}}}'**
  String lineAmounts(int count);

  /// Beside an expense that has not come in full from another device.
  ///
  /// In en, this message translates to:
  /// **'Arriving'**
  String get lineArriving;

  /// Above an amount beside an expense: the user paid less than their part.
  ///
  /// In en, this message translates to:
  /// **'You borrowed'**
  String get lineBorrowed;

  /// Beside an expense: how many people share it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Split equally between {count}}}'**
  String lineEqually(int count);

  /// Above an amount beside an expense: the user paid more than their part.
  ///
  /// In en, this message translates to:
  /// **'You lent'**
  String get lineLent;

  /// Beside an expense: the user has no part in it.
  ///
  /// In en, this message translates to:
  /// **'Not in it'**
  String get lineNotIn;

  /// Beside an expense: the user paid just their part.
  ///
  /// In en, this message translates to:
  /// **'Your part, paid'**
  String get linePaidMine;

  /// Beside an expense: how many people share it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Split by percentage between {count}}}'**
  String linePercentage(int count);

  /// No description provided for @linesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get linesEmpty;

  /// No description provided for @linesEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add the first one with Add expense: what it was, who paid and who it is for.'**
  String get linesEmptyText;

  /// No description provided for @linesEmptyViewer.
  ///
  /// In en, this message translates to:
  /// **'Expenses show here once someone adds them.'**
  String get linesEmptyViewer;

  /// Beside an expense: how many people share it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Split by shares between {count}}}'**
  String lineShares(int count);

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'{group}: settling up'**
  String mailSettle(String group);

  /// The name of the user in a group, until they type their own.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get me;

  /// No description provided for @mineNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing for you to pay or get back.'**
  String get mineNothing;

  /// No description provided for @mineSettle.
  ///
  /// In en, this message translates to:
  /// **'Settle up with the payments below.'**
  String get mineSettle;

  /// The name of the user in a list of people.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String nameYou(String name);

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @oweEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add an expense and who owes whom shows here.'**
  String get oweEmpty;

  /// No description provided for @oweNobody.
  ///
  /// In en, this message translates to:
  /// **'No one owes anyone.'**
  String get oweNobody;

  /// A button: writes down that this payment was made.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get oweRecord;

  /// Above an amount, beside a name.
  ///
  /// In en, this message translates to:
  /// **'Owes'**
  String get owes;

  /// In a table, beside a name.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}'**
  String owesAmount(String amount);

  /// A heading above the people who paid.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paidBy;

  /// Under the people who paid: the amounts are too small together.
  ///
  /// In en, this message translates to:
  /// **'{amount} not paid by anyone yet'**
  String paidLeft(String amount);

  /// Under an expense, from three people up.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} people paid {amount}}}'**
  String paidMany(int count, String amount);

  /// Under an expense.
  ///
  /// In en, this message translates to:
  /// **'You paid {amount}'**
  String paidMine(String amount);

  /// A payment between two people.
  ///
  /// In en, this message translates to:
  /// **'{from} paid {to}'**
  String paidName(String from, String to);

  /// Under an expense.
  ///
  /// In en, this message translates to:
  /// **'{name} paid {amount}'**
  String paidOne(String name, String amount);

  /// Under the people who paid: the amounts are too large together.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid more than the amount'**
  String paidOver(String amount);

  /// Under an expense.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second} paid {amount}'**
  String paidTwo(String first, String second, String amount);

  /// A payment between two people.
  ///
  /// In en, this message translates to:
  /// **'{name} paid you'**
  String paidYou(String name);

  /// No description provided for @paymentDeleteText.
  ///
  /// In en, this message translates to:
  /// **'The two go back to owing what they did before it.'**
  String get paymentDeleteText;

  /// No description provided for @paymentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment?'**
  String get paymentDeleteTitle;

  /// No description provided for @paymentEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit payment'**
  String get paymentEdit;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get paymentRecord;

  /// How many payments make everyone even.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment} other{{count} payments}}'**
  String payments(int count);

  /// A payment that makes the group even.
  ///
  /// In en, this message translates to:
  /// **'{from} pays {to}'**
  String pays(String from, String to);

  /// A payment that makes the group even.
  ///
  /// In en, this message translates to:
  /// **'{name} pays you'**
  String paysYou(String name);

  /// Under the name of the user, who cannot be removed.
  ///
  /// In en, this message translates to:
  /// **'Always in the group'**
  String get peopleAlways;

  /// A choice in a menu: a person who left is in the group again.
  ///
  /// In en, this message translates to:
  /// **'Back in the group'**
  String get peopleBack;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{name} is back in the group.'**
  String peopleBackDone(String name);

  /// How many people a group has, after the number of expenses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} people}}'**
  String peopleCount(int count);

  /// How many people a group has, after the number of expenses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} people in the group}}'**
  String peopleCountIn(int count);

  /// Under a person: they are part of an expense.
  ///
  /// In en, this message translates to:
  /// **'In expenses'**
  String get peopleInExpenses;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'People in the group'**
  String get peopleInGroup;

  /// A choice in a menu: this person is no longer in the group.
  ///
  /// In en, this message translates to:
  /// **'Mark as left'**
  String get peopleLeft;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{name} left the group. Their expenses and balance stay.'**
  String peopleLeftDone(String name);

  /// No description provided for @peopleMissing.
  ///
  /// In en, this message translates to:
  /// **'Add at least one other person'**
  String get peopleMissing;

  /// No description provided for @peopleNotYou.
  ///
  /// In en, this message translates to:
  /// **'You are not in the list yet. Pick yourself on the main screen, or add yourself there.'**
  String get peopleNotYou;

  /// Before a person is removed from the group.
  ///
  /// In en, this message translates to:
  /// **'{name} has no expenses or payments, so nothing else changes.'**
  String peopleRemoveText(String name);

  /// No description provided for @peopleSetUpElsewhere.
  ///
  /// In en, this message translates to:
  /// **'The group was set up on another device. Close this to see it.'**
  String get peopleSetUpElsewhere;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Start the group'**
  String get peopleStart;

  /// No description provided for @peopleText.
  ///
  /// In en, this message translates to:
  /// **'People can be added at any time. Someone with expenses cannot be removed: mark them as left, and they keep their expenses and balance.'**
  String get peopleText;

  /// No description provided for @peopleTextNew.
  ///
  /// In en, this message translates to:
  /// **'Add everyone who shares the costs: friends on the trip, flatmates, the people at dinner. You are in it already.'**
  String get peopleTextNew;

  /// A message to someone who owes the user money.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, for {group} you owe me {amount}. Thank you!'**
  String remindMe(String name, String group, String amount);

  /// A message to someone who owes another person money.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, for {group} you owe {other} {amount}. Thank you!'**
  String remindOther(String name, String group, String other, String amount);

  /// A heading above a table: the same names of expenses added together.
  ///
  /// In en, this message translates to:
  /// **'By title'**
  String get reportByTitle;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get reportExpenses;

  /// In a table: others paid this person back.
  ///
  /// In en, this message translates to:
  /// **'Got {amount}'**
  String reportGot(String amount);

  /// No description provided for @reportNobody.
  ///
  /// In en, this message translates to:
  /// **'No one in the group yet.'**
  String get reportNobody;

  /// No description provided for @reportNoExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this period.'**
  String get reportNoExpenses;

  /// The head of a column of percentages.
  ///
  /// In en, this message translates to:
  /// **'Of the total'**
  String get reportOfTotal;

  /// The head of a column of names: who has to pay.
  ///
  /// In en, this message translates to:
  /// **'Pays'**
  String get reportPays;

  /// The head of a column of names: who gets the money.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get reportPaysTo;

  /// In a table: this person paid others back.
  ///
  /// In en, this message translates to:
  /// **'Sent {amount}'**
  String reportSent(String amount);

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get reportSpent;

  /// The head of a column: how often.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get reportTimes;

  /// The head of a column: what the money was for.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get reportTitle;

  /// A heading above a table.
  ///
  /// In en, this message translates to:
  /// **'Who pays whom to settle'**
  String get reportToSettle;

  /// A heading above two lines: how both people stand after this payment.
  ///
  /// In en, this message translates to:
  /// **'After this'**
  String get settleAfter;

  /// On a person or a group: nobody owes anything.
  ///
  /// In en, this message translates to:
  /// **'Settled up'**
  String get settledUp;

  /// The label of a list of names.
  ///
  /// In en, this message translates to:
  /// **'Who paid'**
  String get settleFrom;

  /// No description provided for @settleNobody.
  ///
  /// In en, this message translates to:
  /// **'Add someone to the group first.'**
  String get settleNobody;

  /// No description provided for @settleNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Cash, bank transfer'**
  String get settleNoteHint;

  /// No description provided for @settleSame.
  ///
  /// In en, this message translates to:
  /// **'Choose two different people'**
  String get settleSame;

  /// Under the amount: what would make these two even.
  ///
  /// In en, this message translates to:
  /// **'Suggested: {amount}'**
  String settleSuggested(String amount);

  /// The label of a list of names: the person who was paid.
  ///
  /// In en, this message translates to:
  /// **'Who got it'**
  String get settleTo;

  /// A button and a title: records that one person paid another back.
  ///
  /// In en, this message translates to:
  /// **'Settle up'**
  String get settleUp;

  /// A small button: takes the suggested amount.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get settleUse;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Set up the group'**
  String get setUp;

  /// The head of a column: the part of the costs that is this person's.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// Under a person, after "Paid 500": the part of the costs that is theirs.
  ///
  /// In en, this message translates to:
  /// **'Share {amount}'**
  String shareLine(String amount);

  /// No description provided for @sheetArriving.
  ///
  /// In en, this message translates to:
  /// **'This expense is still arriving from another device. It counts once all of it is here.'**
  String get sheetArriving;

  /// A heading above a note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get sheetNote;

  /// In place of the name of a person who is gone.
  ///
  /// In en, this message translates to:
  /// **'Someone removed'**
  String get someoneRemoved;

  /// A choice: an amount is typed for each person.
  ///
  /// In en, this message translates to:
  /// **'Amounts'**
  String get splitAmounts;

  /// No description provided for @splitBelowZero.
  ///
  /// In en, this message translates to:
  /// **'No part can be below zero'**
  String get splitBelowZero;

  /// A way to share a cost.
  ///
  /// In en, this message translates to:
  /// **'By percentage'**
  String get splitByPercentage;

  /// A way to share a cost: a number of shares for each person.
  ///
  /// In en, this message translates to:
  /// **'By shares'**
  String get splitByShares;

  /// A choice: everyone pays the same.
  ///
  /// In en, this message translates to:
  /// **'Equally'**
  String get splitEqually;

  /// A way to share a cost: an amount for each person.
  ///
  /// In en, this message translates to:
  /// **'Exact amounts'**
  String get splitExact;

  /// Under the parts of an expense: they are too small together.
  ///
  /// In en, this message translates to:
  /// **'{amount} still to split'**
  String splitLeft(String amount);

  /// No description provided for @splitNoAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount first'**
  String get splitNoAmount;

  /// No description provided for @splitNobody.
  ///
  /// In en, this message translates to:
  /// **'Choose who it is split between'**
  String get splitNobody;

  /// No description provided for @splitNoParts.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one amount'**
  String get splitNoParts;

  /// No description provided for @splitNoShare.
  ///
  /// In en, this message translates to:
  /// **'Give at least one person a share'**
  String get splitNoShare;

  /// Under the parts of an expense: they are too large together.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than the amount'**
  String splitOver(String amount);

  /// The value is what the percentages make together.
  ///
  /// In en, this message translates to:
  /// **'The percentages add up to {percent}%, not 100%'**
  String splitPercent(String percent);

  /// A choice: a number of shares is typed for each person.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get splitShares;

  /// No description provided for @stillArriving.
  ///
  /// In en, this message translates to:
  /// **'Still arriving from another device'**
  String get stillArriving;

  /// A line of a message that says how the group stands.
  ///
  /// In en, this message translates to:
  /// **'{name}: paid {paid}, share {share}, gets back {amount}'**
  String summaryGetsBack(String name, String paid, String share, String amount);

  /// A line of a message that says how the group stands.
  ///
  /// In en, this message translates to:
  /// **'{name}: paid {paid}, share {share}, owes {amount}'**
  String summaryOwes(String name, String paid, String share, String amount);

  /// A line of a message: a payment that makes the group even.
  ///
  /// In en, this message translates to:
  /// **'{from} pays {to} {amount}'**
  String summaryPays(String from, String to, String amount);

  /// No description provided for @summarySend.
  ///
  /// In en, this message translates to:
  /// **'Send a summary'**
  String get summarySend;

  /// A line of a message that says how the group stands.
  ///
  /// In en, this message translates to:
  /// **'{name}: paid {paid}, share {share}, settled up'**
  String summarySettled(String name, String paid, String share);

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'{group}: who owes whom'**
  String summarySubject(String group);

  /// A line of a message that says how the group stands.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Total spent: {amount} (1 expense)} other{Total spent: {amount} ({count} expenses)}}'**
  String summaryTotal(int count, String amount);

  /// In place of the name of the account.
  ///
  /// In en, this message translates to:
  /// **'The group'**
  String get theGroup;

  /// Above an amount, and a heading: what people still owe each other.
  ///
  /// In en, this message translates to:
  /// **'To settle up'**
  String get toSettle;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get totalSpent;

  /// Beside a person: how many shares of an expense are theirs. The number can have a decimal, such as 1.5.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 share} other{{number} shares}}'**
  String weightShares(num count, String number);

  /// No description provided for @whichYou.
  ///
  /// In en, this message translates to:
  /// **'Which one are you?'**
  String get whichYou;

  /// A choice below the names.
  ///
  /// In en, this message translates to:
  /// **'I am not in the list'**
  String get whichYouNone;

  /// No description provided for @whichYouText.
  ///
  /// In en, this message translates to:
  /// **'Pick yourself, and the group shows what you owe and what you get back.'**
  String get whichYouText;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Who owes whom'**
  String get whoOwes;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'You are owed'**
  String get youAreOwed;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOwe;

  /// A payment between two people.
  ///
  /// In en, this message translates to:
  /// **'You paid {name}'**
  String youPaidName(String name);

  /// A payment that makes the group even.
  ///
  /// In en, this message translates to:
  /// **'You pay {name}'**
  String youPay(String name);

  /// Above an amount: the part of all costs that is the user's.
  ///
  /// In en, this message translates to:
  /// **'Your share'**
  String get yourShare;
}

class _GroupTextsDelegate extends LocalizationsDelegate<GroupTexts> {
  const _GroupTextsDelegate();

  @override
  Future<GroupTexts> load(Locale locale) {
    return SynchronousFuture<GroupTexts>(lookupGroupTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_GroupTextsDelegate old) => false;
}

GroupTexts lookupGroupTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return GroupTextsEn();
  }

  throw FlutterError(
    'GroupTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
