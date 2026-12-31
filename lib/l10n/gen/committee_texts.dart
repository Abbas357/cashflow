import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'committee_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of CommitteeTexts
/// returned by `CommitteeTexts.of(context)`.
///
/// Applications need to include `CommitteeTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/committee_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: CommitteeTexts.localizationsDelegates,
///   supportedLocales: CommitteeTexts.supportedLocales,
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
/// be consistent with the languages listed in the CommitteeTexts.supportedLocales
/// property.
abstract class CommitteeTexts {
  CommitteeTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static CommitteeTexts of(BuildContext context) {
    return Localizations.of<CommitteeTexts>(context, CommitteeTexts)!;
  }

  static const LocalizationsDelegate<CommitteeTexts> delegate = _CommitteeTextsDelegate();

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

  /// On a cell of a table. The third value is Part paid, Not paid or Late.
  ///
  /// In en, this message translates to:
  /// **'{name}, round {round}: {state}, {amount} to pay'**
  String cellMissing(String name, int round, String state, String amount);

  /// On a cell of a table. The last value is Paid, Part paid, Not paid or Late.
  ///
  /// In en, this message translates to:
  /// **'{name}, round {round}: {state}'**
  String cellPaid(String name, int round, String state);

  /// On a cell of a table, after "Ali, round 3: Paid".
  ///
  /// In en, this message translates to:
  /// **'{line}. Takes the pot.'**
  String cellTakes(String line);

  /// A button and a title: takes the money of a member for a round.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get collect;

  /// In place of the names of members.
  ///
  /// In en, this message translates to:
  /// **'Everyone has paid round {round}.'**
  String collectAllPaid(int round);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Collect {amount}'**
  String collectAmount(String amount);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{name} has paid round {round}'**
  String collectDone(String name, int round);

  /// A heading above the members to take money from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get collectFrom;

  /// Under the amount.
  ///
  /// In en, this message translates to:
  /// **'Pays round {round} in full'**
  String collectFull(int round);

  /// On a round: its money is coming in.
  ///
  /// In en, this message translates to:
  /// **'Collecting'**
  String get collecting;

  /// A short notice: a part of a round was paid.
  ///
  /// In en, this message translates to:
  /// **'{name} paid {amount}. {left} still to pay.'**
  String collectPart(String name, String amount, String left);

  /// Under the amount.
  ///
  /// In en, this message translates to:
  /// **'A part payment: {amount} will still be missing'**
  String collectPartHelp(String amount);

  /// Under the amount.
  ///
  /// In en, this message translates to:
  /// **'More than the {amount} still to pay'**
  String collectTooMuch(String amount);

  /// No description provided for @committeeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit the committee'**
  String get committeeEdit;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Set up the committee'**
  String get committeeSetUp;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Draw again'**
  String get drawAgain;

  /// In a list of draws: this one was a second try.
  ///
  /// In en, this message translates to:
  /// **'{name}, drawn again'**
  String drawAgainLine(String name);

  /// No description provided for @drawAgainText.
  ///
  /// In en, this message translates to:
  /// **'The result stays unless you draw again. The history will show that this round was redrawn, and by whom.'**
  String get drawAgainText;

  /// The title of a question.
  ///
  /// In en, this message translates to:
  /// **'Draw round {round} again?'**
  String drawAgainTitle(int round);

  /// Under a draw: who spun the wheel, and when.
  ///
  /// In en, this message translates to:
  /// **'By {name}, {date}'**
  String drawBy(String name, String date);

  /// No description provided for @drawFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not draw this round.'**
  String get drawFailed;

  /// In place of the wheel, when one share is left.
  ///
  /// In en, this message translates to:
  /// **'Round {round} goes to {name}, the last share left, with no spin.'**
  String drawLastOne(int round, String name);

  /// In place of a name.
  ///
  /// In en, this message translates to:
  /// **'A member removed'**
  String get drawMemberRemoved;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Next: round {round}'**
  String drawNext(int round);

  /// No description provided for @drawOneLeft.
  ///
  /// In en, this message translates to:
  /// **'One share left: it takes this round with no spin.'**
  String get drawOneLeft;

  /// A heading above the times the wheel was spun for a round.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get draws;

  /// Under the wheel, from two shares up.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} shares on the wheel, each with the same chance}}'**
  String drawShares(int count);

  /// On a button while the wheel turns.
  ///
  /// In en, this message translates to:
  /// **'Spinning…'**
  String get drawSpinning;

  /// A button: the wheel begins to spin.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get drawStart;

  /// Under the large name of the member the wheel picked.
  ///
  /// In en, this message translates to:
  /// **'takes the pot of {amount} in round {round}, {date}'**
  String drawTakes(String amount, int round, String date);

  /// No description provided for @drawWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the draw'**
  String get drawWaiting;

  /// How often a round comes.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Every day} other{Every {days} days}}'**
  String everyDays(int days);

  /// A choice. N stands for a number that is typed below it.
  ///
  /// In en, this message translates to:
  /// **'Every N days'**
  String get everyNDays;

  /// A heading: the committee is over.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// The value is a list, such as "Ali 500, Sara 200".
  ///
  /// In en, this message translates to:
  /// **'Still owed: {names}'**
  String finishedOwed(String names);

  /// On a committee that is over.
  ///
  /// In en, this message translates to:
  /// **'Every share has taken the pot once. The last pot was paid out on {date}.'**
  String finishedText(String date);

  /// About the whole committee.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{collected} collected and {paidOut} paid out over {count} rounds.}}'**
  String finishedTotals(String collected, String paidOut, int count);

  /// No description provided for @formChanged.
  ///
  /// In en, this message translates to:
  /// **'The committee changed while this was open. Close it and open it again to see it.'**
  String get formChanged;

  /// The label of a number.
  ///
  /// In en, this message translates to:
  /// **'Days between rounds'**
  String get formDays;

  /// No description provided for @formDaysMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the days between rounds'**
  String get formDaysMissing;

  /// The title of a calendar and the label of a date.
  ///
  /// In en, this message translates to:
  /// **'First collection day'**
  String get formFirstDay;

  /// Under a field that cannot be changed any more.
  ///
  /// In en, this message translates to:
  /// **'Fixed once money has been collected'**
  String get formFixed;

  /// No description provided for @formHowOften.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get formHowOften;

  /// No description provided for @formMembersFixed.
  ///
  /// In en, this message translates to:
  /// **'Members are fixed once money has been collected. Tap a name to change it or the phone.'**
  String get formMembersFixed;

  /// No description provided for @formMembersHelp.
  ///
  /// In en, this message translates to:
  /// **'A member can hold more than one share: they pay and take the pot once for each.'**
  String get formMembersHelp;

  /// No description provided for @formMembersMissing.
  ///
  /// In en, this message translates to:
  /// **'Add at least two members'**
  String get formMembersMissing;

  /// No description provided for @formOrder.
  ///
  /// In en, this message translates to:
  /// **'Who takes the pot when'**
  String get formOrder;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Each share pays a round'**
  String get formShare;

  /// On a minus button.
  ///
  /// In en, this message translates to:
  /// **'One share less'**
  String get formShareLess;

  /// On a plus button.
  ///
  /// In en, this message translates to:
  /// **'One share more'**
  String get formShareMore;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Start the committee'**
  String get formStart;

  /// The committee in one sentence. Amounts and dates are values.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 share of {share} every {days} days: a pot of {pot} each round, 1 round from {from} to {to}.} other{{count} shares of {share} every {days} days: a pot of {pot} each round, {count} rounds from {from} to {to}.}}'**
  String formSummaryDays(int count, String share, String days, String pot, String from, String to);

  /// No description provided for @formSummaryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount and add the members to see the pot and the rounds.'**
  String get formSummaryEmpty;

  /// The committee in one sentence. Amounts and dates are values.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 share of {share} monthly: a pot of {pot} each round, 1 round from {from} to {to}.} other{{count} shares of {share} monthly: a pot of {pot} each round, {count} rounds from {from} to {to}.}}'**
  String formSummaryMonthly(int count, String share, String pot, String from, String to);

  /// The committee in one sentence. Amounts and dates are values.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 share of {share} weekly: a pot of {pot} each round, 1 round from {from} to {to}.} other{{count} shares of {share} weekly: a pot of {pot} each round, {count} rounds from {from} to {to}.}}'**
  String formSummaryWeekly(int count, String share, String pot, String from, String to);

  /// No description provided for @guideAmount.
  ///
  /// In en, this message translates to:
  /// **'Type what each share pays every round.'**
  String get guideAmount;

  /// No description provided for @guideCollect.
  ///
  /// In en, this message translates to:
  /// **'When a member pays, press here.'**
  String get guideCollect;

  /// No description provided for @guideMembers.
  ///
  /// In en, this message translates to:
  /// **'Type a name and press Add, once for each member. You need two or more.'**
  String get guideMembers;

  /// No description provided for @guideRound.
  ///
  /// In en, this message translates to:
  /// **'This round at a glance: who has paid, and who takes the pot.'**
  String get guideRound;

  /// No description provided for @guideSetUp.
  ///
  /// In en, this message translates to:
  /// **'Press here to set up your committee.'**
  String get guideSetUp;

  /// No description provided for @guideStart.
  ///
  /// In en, this message translates to:
  /// **'Press to start the committee.'**
  String get guideStart;

  /// No description provided for @homeAllTaken.
  ///
  /// In en, this message translates to:
  /// **'Finished: every share has taken the pot'**
  String get homeAllTaken;

  /// Shown when the mouse rests on Collect. Ctrl+I is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Mark a member paid for round {round} (Ctrl+I)'**
  String homeCollectHint(int round);

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Run a committee'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Everyone pays each round and one member takes the pot. Set the amount, add the members, and decide who takes it when: by hand, or by spinning the wheel.'**
  String get homeEmptyText;

  /// No description provided for @homeEmptyViewer.
  ///
  /// In en, this message translates to:
  /// **'The committee is not set up yet. It shows here once the owner sets it up.'**
  String get homeEmptyViewer;

  /// No description provided for @homeFinished.
  ///
  /// In en, this message translates to:
  /// **'The committee is finished.'**
  String get homeFinished;

  /// No description provided for @homeNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'The committee is not set up yet.'**
  String get homeNotSetUp;

  /// Shown when the mouse rests on Pay out. Ctrl+O is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Hand over the pot of round {round} (Ctrl+O)'**
  String homePayOutHint(int round);

  /// On a round that is over, after "Ali took 5,000".
  ///
  /// In en, this message translates to:
  /// **'{amount} still owed'**
  String lineOwed(String amount);

  /// On a round: the shares that are paid, of all shares.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {count} paid'**
  String linePaid(int paid, int count);

  /// On a round.
  ///
  /// In en, this message translates to:
  /// **'{name} takes the pot'**
  String lineTakes(String name);

  /// On a round to come: the wheel picks who takes it when it comes.
  ///
  /// In en, this message translates to:
  /// **'Drawn at its round'**
  String get lineToDraw;

  /// On a round that is over.
  ///
  /// In en, this message translates to:
  /// **'{name} took {amount}'**
  String lineTook(String name, String amount);

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'{committee}: round {round}'**
  String mailRound(String committee, int round);

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'{committee}: your turn'**
  String mailTurn(String committee);

  /// After "5,000 paid": this member has nothing left to pay.
  ///
  /// In en, this message translates to:
  /// **'all paid'**
  String get memberAllPaid;

  /// A choice under a member.
  ///
  /// In en, this message translates to:
  /// **'Collect {amount} for round {round}'**
  String memberCollect(String amount, int round);

  /// No description provided for @memberEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit name and phone'**
  String get memberEdit;

  /// About a member: this money should have been paid.
  ///
  /// In en, this message translates to:
  /// **'{amount} late'**
  String memberLate(String amount);

  /// Under a member: what they paid.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid'**
  String memberPaid(String amount);

  /// About a member.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid in all'**
  String memberPaidInAll(String amount);

  /// Under a member: what they pay each round.
  ///
  /// In en, this message translates to:
  /// **'pays {amount} a round'**
  String memberPays(String amount);

  /// After "5,000 paid": what this member still has to pay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round left} other{{count} rounds left}}'**
  String memberRoundsLeft(int count);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// A member who holds two or more shares.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{name} ({count} shares)}}'**
  String memberShares(String name, int count);

  /// Under a member.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Takes the pot in round {rounds}} other{Takes the pot in rounds {rounds}}}'**
  String memberTakesIn(int count, String rounds);

  /// Under a member with two or more shares: one share has no round yet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Takes the pot in round {rounds}, and one to draw} other{Takes the pot in rounds {rounds}, and one to draw}}'**
  String memberTakesInMore(int count, String rounds);

  /// Under a member: the pot was handed to them.
  ///
  /// In en, this message translates to:
  /// **'Took the pot'**
  String get memberTook;

  /// Under a member. The value is a number, or a list such as "1, 2 and 3".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Took the pot in round {rounds}} other{Took the pot in rounds {rounds}}}'**
  String memberTookIn(int count, String rounds);

  /// Under a member with two or more shares.
  ///
  /// In en, this message translates to:
  /// **'{taken, plural, =1{Took one pot; more to draw} other{Took {taken} pots; more to draw}}'**
  String memberTookMore(int taken);

  /// Under a member with two or more shares. The last value is a list, such as "1, 2 and 3".
  ///
  /// In en, this message translates to:
  /// **'{taken, plural, =1{Took one pot; pots in rounds {rounds}} other{Took {taken} pots; pots in rounds {rounds}}}'**
  String memberTookOf(int taken, String rounds);

  /// A message to a member before a round is due.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, a reminder from {committee}: your payment of {amount} for round {round} is due on {date}. Thank you.'**
  String messageDue(String name, String committee, String amount, int round, String date);

  /// A message to a member who is late.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, a reminder from {committee}: your payment of {amount} for round {round} was due on {date}. Thank you.'**
  String messageLate(String name, String committee, String amount, int round, String date);

  /// A message to a member who paid a part of a round.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, a reminder from {committee}: {amount} is still to pay for round {round} due on {date}. Thank you.'**
  String messagePartDue(String name, String committee, String amount, int round, String date);

  /// A message to a member who paid a part of a round that is late.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, a reminder from {committee}: {amount} is still to pay for round {round} was due on {date}. Thank you.'**
  String messagePartLate(String name, String committee, String amount, int round, String date);

  /// A message to all members.
  ///
  /// In en, this message translates to:
  /// **'{committee}, round {round} of {count}: {name} takes the pot of {amount} on {date}.'**
  String messageResult(String committee, int round, int count, String name, String amount, String date);

  /// A message about a round without a member yet.
  ///
  /// In en, this message translates to:
  /// **'{committee}, round {round} of {count}: no one yet takes the pot of {amount} on {date}.'**
  String messageResultNobody(String committee, int round, int count, String amount, String date);

  /// A message to the member who takes the pot.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, good news from {committee}: round {round} is your turn. You take the pot of {amount} on {date}.'**
  String messageTurn(String name, String committee, int round, String amount, String date);

  /// In place of a name: the wheel has not picked who takes this round.
  ///
  /// In en, this message translates to:
  /// **'Not drawn yet'**
  String get notDrawnYet;

  /// No description provided for @orderChanged.
  ///
  /// In en, this message translates to:
  /// **'The rounds changed while this was open. Close it and open it again to see them.'**
  String get orderChanged;

  /// A choice: how the order of taking the pot is made.
  ///
  /// In en, this message translates to:
  /// **'Draw it all now'**
  String get orderDrawAll;

  /// No description provided for @orderDrawAllText.
  ///
  /// In en, this message translates to:
  /// **'Spin the wheel for every round now, one after another'**
  String get orderDrawAllText;

  /// A choice: how the order of taking the pot is made.
  ///
  /// In en, this message translates to:
  /// **'Draw each round'**
  String get orderDrawEach;

  /// No description provided for @orderDrawEachText.
  ///
  /// In en, this message translates to:
  /// **'Spin the wheel at each round to pick who takes it'**
  String get orderDrawEachText;

  /// A choice: how the order of taking the pot is made.
  ///
  /// In en, this message translates to:
  /// **'By hand'**
  String get orderHand;

  /// No description provided for @orderHandText.
  ///
  /// In en, this message translates to:
  /// **'Put the members in order yourself'**
  String get orderHandText;

  /// No description provided for @orderHelp.
  ///
  /// In en, this message translates to:
  /// **'Drag a member to another round. Rounds already paid out stay where they are.'**
  String get orderHelp;

  /// No description provided for @orderOfPot.
  ///
  /// In en, this message translates to:
  /// **'Order of taking the pot'**
  String get orderOfPot;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save the order'**
  String get orderSave;

  /// No description provided for @orderSend.
  ///
  /// In en, this message translates to:
  /// **'Send the order'**
  String get orderSend;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Set the order'**
  String get orderSet;

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'{committee}: the order'**
  String orderSubject(String committee);

  /// The first line of a message with the order. The names follow, one on each line.
  ///
  /// In en, this message translates to:
  /// **'{committee}: who takes the pot of {amount}'**
  String orderTitle(String committee, String amount);

  /// The label of a date, and the head of a column: the day the pot was handed over or a member paid.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get paidOn;

  /// On a round, above an amount and at the head of a column: the pot was handed over.
  ///
  /// In en, this message translates to:
  /// **'Paid out'**
  String get paidOut;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Paid out on'**
  String get paidOutOn;

  /// Before a payment is deleted.
  ///
  /// In en, this message translates to:
  /// **'{amount} will no longer count as paid for round {round}.'**
  String paymentDeleteText(String amount, int round);

  /// No description provided for @paymentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment?'**
  String get paymentDeleteTitle;

  /// A button: hands the pot to a member.
  ///
  /// In en, this message translates to:
  /// **'Pay out'**
  String get payOut;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Pay out {amount}'**
  String payOutAmount(String amount);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Round {round} paid out'**
  String payOutDone(int round);

  /// Under the amount.
  ///
  /// In en, this message translates to:
  /// **'The full pot is {amount}'**
  String payOutFull(String amount);

  /// The label of an amount: what the member was given.
  ///
  /// In en, this message translates to:
  /// **'Handed over'**
  String get payOutHanded;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'The last pot is paid out: the committee is finished'**
  String get payOutLast;

  /// A warning before the pot is handed over.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member has not paid all of this round ({amount} missing). You can still pay out; what they owe stays on the list.} other{{count} members have not paid all of this round ({amount} missing). You can still pay out; what they owe stays on the list.}}'**
  String payOutMissing(int count, String amount);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Pay out round {round}'**
  String payOutRound(int round);

  /// Under the name of a member.
  ///
  /// In en, this message translates to:
  /// **'takes the pot of round {round}'**
  String payOutTakes(int round);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Undo the payout'**
  String get payOutUndo;

  /// Before a pay out is taken back.
  ///
  /// In en, this message translates to:
  /// **'Round {round} will show as not paid out yet.'**
  String payOutUndoText(int round);

  /// No description provided for @payOutUndoTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo the payout?'**
  String get payOutUndoTitle;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Pot each round'**
  String get potEachRound;

  /// A reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Round {round} was due 1 day ago. Not paid yet: {names} ({amount}).} other{Round {round} was due {days} days ago. Not paid yet: {names} ({amount}).}}'**
  String remindLate(int days, String round, String names, String amount);

  /// A reminder on the phone. The amount is what is still missing.
  ///
  /// In en, this message translates to:
  /// **'Round {round} is collected on {date}. {amount} to come in.'**
  String remindOn(int round, String date, String amount);

  /// A reminder on the phone. The names are the members who have not paid.
  ///
  /// In en, this message translates to:
  /// **'Round {round} is collected today. Not paid yet: {names} ({amount}).'**
  String remindToday(int round, String names, String amount);

  /// A reminder on the phone. The amount is what is still missing.
  ///
  /// In en, this message translates to:
  /// **'Round {round} is collected tomorrow. {amount} to come in.'**
  String remindTomorrow(int round, String amount);

  /// Above an amount, and the head of a column: what is late.
  ///
  /// In en, this message translates to:
  /// **'Behind'**
  String get reportBehind;

  /// The head of a column of dates.
  ///
  /// In en, this message translates to:
  /// **'Collect on'**
  String get reportCollectOn;

  /// The head of a column of names.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get reportMember;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Members behind'**
  String get reportMembersBehind;

  /// No description provided for @reportNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No members yet.'**
  String get reportNoMembers;

  /// In a small cell of a table: a part of the round is paid.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get reportPart;

  /// Above a table: the numbers of the first and the last round in it.
  ///
  /// In en, this message translates to:
  /// **'Rounds {from} to {to}'**
  String reportRoundsSpan(int from, int to);

  /// The head of a column of names: who took the pot.
  ///
  /// In en, this message translates to:
  /// **'Taken by'**
  String get reportTakenBy;

  /// In a table: this member will take the pot.
  ///
  /// In en, this message translates to:
  /// **'{name}, to take'**
  String reportToTake(String name);

  /// In a table: this member is not late with anything.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get reportUpToDate;

  /// No description provided for @resultSend.
  ///
  /// In en, this message translates to:
  /// **'Send the result'**
  String get resultSend;

  /// The label of a list of rounds, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get round;

  /// No description provided for @roundAllPaid.
  ///
  /// In en, this message translates to:
  /// **'Everyone has paid this round.'**
  String get roundAllPaid;

  /// Beside a large amount: so much is collected, of this pot.
  ///
  /// In en, this message translates to:
  /// **'of {pot} collected'**
  String roundCollected(String pot);

  /// About a round.
  ///
  /// In en, this message translates to:
  /// **'{amount} of {pot} collected'**
  String roundCollectedOf(String amount, String pot);

  /// Under the title of a round.
  ///
  /// In en, this message translates to:
  /// **'Collection day {date}'**
  String roundDay(String date);

  /// Under the member who takes the pot: who spun the wheel, and when.
  ///
  /// In en, this message translates to:
  /// **'Drawn by {name}, {date}'**
  String roundDrawnBy(String name, String date);

  /// On a round.
  ///
  /// In en, this message translates to:
  /// **'Everyone has paid'**
  String get roundEveryonePaid;

  /// No description provided for @roundGone.
  ///
  /// In en, this message translates to:
  /// **'This round is gone.'**
  String get roundGone;

  /// Under the member who took the pot.
  ///
  /// In en, this message translates to:
  /// **'{amount} handed over on {date}'**
  String roundHanded(String amount, String date);

  /// Under the member who takes the pot: there was no one else to draw.
  ///
  /// In en, this message translates to:
  /// **'The last share left, with no spin'**
  String get roundLastShare;

  /// No description provided for @roundNoDraw.
  ///
  /// In en, this message translates to:
  /// **'Not drawn yet: the wheel picks who takes this round.'**
  String get roundNoDraw;

  /// No description provided for @roundNoTaker.
  ///
  /// In en, this message translates to:
  /// **'No one is set for this round yet.'**
  String get roundNoTaker;

  /// A heading above names.
  ///
  /// In en, this message translates to:
  /// **'Not paid yet'**
  String get roundNotPaid;

  /// In place of a name.
  ///
  /// In en, this message translates to:
  /// **'Not set yet'**
  String get roundNotSetYet;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Round {number} of {count}'**
  String roundOf(int number, int count);

  /// A round and its day, such as "Round 3, 5 Jan 2027".
  ///
  /// In en, this message translates to:
  /// **'Round {number}, {date}'**
  String roundOn(int number, String date);

  /// On a round.
  ///
  /// In en, this message translates to:
  /// **'Paid out on {date}'**
  String roundPaidOutOn(String date);

  /// Under a member who paid a part of the round.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {owed}, {missing} missing'**
  String roundPartLine(String paid, String owed, String missing);

  /// On a round.
  ///
  /// In en, this message translates to:
  /// **'Ready to pay out'**
  String get roundReady;

  /// No description provided for @roundRedrawn.
  ///
  /// In en, this message translates to:
  /// **'This round was drawn more than once; every draw is listed below.'**
  String get roundRedrawn;

  /// Under the member who takes the pot: the order was made by hand.
  ///
  /// In en, this message translates to:
  /// **'Set in the order'**
  String get roundSetInOrder;

  /// About a round, after what is collected.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {count} shares paid'**
  String roundSharesPaid(int paid, int count);

  /// A very short "Round 3" at the head of a narrow column.
  ///
  /// In en, this message translates to:
  /// **'R{number}'**
  String roundShort(int number);

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Rounds paid out'**
  String get roundsPaidOut;

  /// A round by its number.
  ///
  /// In en, this message translates to:
  /// **'Round {number}'**
  String roundTitle(int number);

  /// How many shares a member holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 share} other{{count} shares}}'**
  String shares(int count);

  /// In place of the name of a member who is no longer there.
  ///
  /// In en, this message translates to:
  /// **'Someone removed'**
  String get someoneRemoved;

  /// A button: a wheel picks who takes the pot.
  ///
  /// In en, this message translates to:
  /// **'Spin the wheel'**
  String get spinWheel;

  /// Above the name of a member, and on a mark in a table.
  ///
  /// In en, this message translates to:
  /// **'Takes the pot'**
  String get takesPot;

  /// The title of a small window that sends a message.
  ///
  /// In en, this message translates to:
  /// **'Tell {name}'**
  String tellTitle(String name);

  /// A choice: sends a member a message that they take the pot.
  ///
  /// In en, this message translates to:
  /// **'Tell them it is their turn'**
  String get tellTurn;

  /// In place of the name of the account.
  ///
  /// In en, this message translates to:
  /// **'The committee'**
  String get theCommittee;

  /// In a message with the order, after a date: nobody has this round yet.
  ///
  /// In en, this message translates to:
  /// **'to be drawn'**
  String get toBeDrawn;

  /// Under a member.
  ///
  /// In en, this message translates to:
  /// **'{amount} to pay'**
  String toPay(String amount);

  /// Under a member who holds two or more shares.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{amount} to pay for {count} shares}}'**
  String toPayShares(int count, String amount);
}

class _CommitteeTextsDelegate extends LocalizationsDelegate<CommitteeTexts> {
  const _CommitteeTextsDelegate();

  @override
  Future<CommitteeTexts> load(Locale locale) {
    return SynchronousFuture<CommitteeTexts>(lookupCommitteeTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_CommitteeTextsDelegate old) => false;
}

CommitteeTexts lookupCommitteeTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return CommitteeTextsEn();
  }

  throw FlutterError(
    'CommitteeTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
