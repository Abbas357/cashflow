import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'savings_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of SavingsTexts
/// returned by `SavingsTexts.of(context)`.
///
/// Applications need to include `SavingsTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/savings_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: SavingsTexts.localizationsDelegates,
///   supportedLocales: SavingsTexts.supportedLocales,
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
/// be consistent with the languages listed in the SavingsTexts.supportedLocales
/// property.
abstract class SavingsTexts {
  SavingsTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static SavingsTexts of(BuildContext context) {
    return Localizations.of<SavingsTexts>(context, SavingsTexts)!;
  }

  static const LocalizationsDelegate<SavingsTexts> delegate = _SavingsTextsDelegate();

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

  /// A button: puts money aside for a goal.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// The head of a column, and on a line of the history: money put aside.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get added;

  /// On a goal: less is saved than should be by today.
  ///
  /// In en, this message translates to:
  /// **'Behind'**
  String get behind;

  /// On a goal.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left} other{{days} days left}}'**
  String cardDaysLeft(int days);

  /// On a goal.
  ///
  /// In en, this message translates to:
  /// **'Finished on {date}'**
  String cardFinishedOn(String date);

  /// No description provided for @cardNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date set'**
  String get cardNoDate;

  /// On a goal, beside what is saved.
  ///
  /// In en, this message translates to:
  /// **'of {target}'**
  String cardOf(String target);

  /// On a goal, after "Reached": saved beyond the target.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String cardOver(String amount);

  /// On a mark in the bar of a goal: what should be saved by today.
  ///
  /// In en, this message translates to:
  /// **'Pace: {amount} by now'**
  String cardPace(String amount);

  /// On a goal that is not reached.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Date passed 1 day ago} other{Date passed {days} days ago}}'**
  String cardPassed(int days);

  /// Read aloud for the bar of a goal.
  ///
  /// In en, this message translates to:
  /// **'{percent}% saved'**
  String cardPercent(int percent);

  /// On a goal: how fast it grows.
  ///
  /// In en, this message translates to:
  /// **'About {amount} a month'**
  String cardPerMonth(String amount);

  /// On a goal.
  ///
  /// In en, this message translates to:
  /// **'Reached on {date}'**
  String cardReachedOn(String date);

  /// On a goal, after "12 days left".
  ///
  /// In en, this message translates to:
  /// **'save {amount}'**
  String cardSave(String amount);

  /// On a goal, after "120 days left".
  ///
  /// In en, this message translates to:
  /// **'save {amount} a month'**
  String cardSaveMonthly(String amount);

  /// No description provided for @cardTargetReached.
  ///
  /// In en, this message translates to:
  /// **'Target reached'**
  String get cardTargetReached;

  /// On a goal, after how fast it grows. The value is a month and a year.
  ///
  /// In en, this message translates to:
  /// **'there by {month}'**
  String cardThereBy(String month);

  /// A heading above goals that were marked as finished, and on one of them.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Add money'**
  String get formAdd;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Added on'**
  String get formAddedOn;

  /// Under the amount: how the goal stands after it.
  ///
  /// In en, this message translates to:
  /// **'{goal} will have {amount}, {percent}% of the target'**
  String formAfter(String goal, String amount, int percent);

  /// No description provided for @formAlreadyReached.
  ///
  /// In en, this message translates to:
  /// **'Already reached'**
  String get formAlreadyReached;

  /// Under the amount: a deposit cannot be made smaller than what was withdrawn since.
  ///
  /// In en, this message translates to:
  /// **'At least {amount}: the rest is already taken out'**
  String formAtLeast(String amount);

  /// No description provided for @formChooseGoal.
  ///
  /// In en, this message translates to:
  /// **'Choose a goal'**
  String get formChooseGoal;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Create goal'**
  String get formCreate;

  /// A day from 1 to 31.
  ///
  /// In en, this message translates to:
  /// **'{day, select, 1{1st} 2{2nd} 3{3rd} 21{21st} 22{22nd} 23{23rd} 31{31st} other{{day}th}} of the month'**
  String formDayOfMonth(String day);

  /// No description provided for @formDeleteText.
  ///
  /// In en, this message translates to:
  /// **'What is saved changes to match.'**
  String get formDeleteText;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Edit money added'**
  String get formEditAdded;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Edit money withdrawn'**
  String get formEditWithdrawn;

  /// In place of the name of a goal that is gone.
  ///
  /// In en, this message translates to:
  /// **'Deleted goal'**
  String get formGoalDeleted;

  /// No description provided for @formName.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get formName;

  /// No description provided for @formNameHint.
  ///
  /// In en, this message translates to:
  /// **'A new phone, Hajj, a wedding'**
  String get formNameHint;

  /// No description provided for @formNoDateText.
  ///
  /// In en, this message translates to:
  /// **'With a date you see what to save each month and whether you are on track.'**
  String get formNoDateText;

  /// No description provided for @formNoTargetText.
  ///
  /// In en, this message translates to:
  /// **'Enter the target to see what to save each month.'**
  String get formNoTargetText;

  /// A choice: the goal is reached after this long.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get formOneYear;

  /// Under the amount: more cannot be withdrawn.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} is saved in {goal}'**
  String formOnly(String amount, String goal);

  /// The label of a row of small pictures.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get formPicture;

  /// The title of a calendar: the day the goal should be reached.
  ///
  /// In en, this message translates to:
  /// **'Reach it by'**
  String get formReachBy;

  /// No description provided for @formReachByOptional.
  ///
  /// In en, this message translates to:
  /// **'Reach it by (optional)'**
  String get formReachByOptional;

  /// No description provided for @formRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind me to save'**
  String get formRemind;

  /// A choice: a reminder every month.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get formRemindMonthly;

  /// A choice: no reminder.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get formRemindNo;

  /// The label of a list of days, such as "3rd of the month".
  ///
  /// In en, this message translates to:
  /// **'On the'**
  String get formRemindOn;

  /// After "Every month on the 31st at 10 in the morning".
  ///
  /// In en, this message translates to:
  /// **'In shorter months, on the last day.'**
  String get formRemindShort;

  /// The value is a text such as "Every Monday".
  ///
  /// In en, this message translates to:
  /// **'{when} at {time}, until the goal is reached.'**
  String formRemindText(String when, String time);

  /// A choice: a reminder every week.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get formRemindWeekly;

  /// What to save when less than a month is left.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} by {date}'**
  String formSaveBy(String amount, String date);

  /// From two months up.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, other{Save {amount} a month for {months} months}}'**
  String formSaveMonthly(String amount, int months);

  /// A heading above things to save for.
  ///
  /// In en, this message translates to:
  /// **'Saving for'**
  String get formSavingFor;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Taken out on'**
  String get formTakenOn;

  /// No description provided for @formTakenOut.
  ///
  /// In en, this message translates to:
  /// **'Part of this money was taken out. Delete or lower that withdrawal first.'**
  String get formTakenOut;

  /// No description provided for @formTarget.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get formTarget;

  /// A choice: the goal is reached after this long.
  ///
  /// In en, this message translates to:
  /// **'2 years'**
  String get formTwoYears;

  /// Under the amount of a withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount} can be taken out'**
  String formUpTo(String amount);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Withdraw money'**
  String get formWithdraw;

  /// One thing to save for. A title, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// After what to save each month: how much less is saved than should be by today.
  ///
  /// In en, this message translates to:
  /// **'You are {amount} behind the pace.'**
  String goalBehind(String amount);

  /// Under the name of a goal: the day it should be reached.
  ///
  /// In en, this message translates to:
  /// **'By {date}'**
  String goalBy(String date);

  /// About a goal: what is still missing.
  ///
  /// In en, this message translates to:
  /// **'The date passed on {date} with {amount} still to go. Change the date or keep saving.'**
  String goalDatePassed(String date, String amount);

  /// Above a number of days.
  ///
  /// In en, this message translates to:
  /// **'Days late'**
  String get goalDaysLate;

  /// Above a number of days.
  ///
  /// In en, this message translates to:
  /// **'Days left'**
  String get goalDaysLeft;

  /// No description provided for @goalDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get goalDelete;

  /// Before a goal is deleted: what goes with it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The goal and its 1 line will be removed from this account.} other{The goal and its {count} lines will be removed from this account.}}'**
  String goalDeleteLines(int count);

  /// No description provided for @goalDeleteText.
  ///
  /// In en, this message translates to:
  /// **'The goal will be removed from this account.'**
  String get goalDeleteText;

  /// No description provided for @goalEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get goalEdit;

  /// No description provided for @goalEditAll.
  ///
  /// In en, this message translates to:
  /// **'Edit goal and reminder'**
  String get goalEditAll;

  /// A sentence about a goal that was marked as finished.
  ///
  /// In en, this message translates to:
  /// **'Finished on {date} with {amount} saved.'**
  String goalFinishedWith(String date, String amount);

  /// No description provided for @goalGoneText.
  ///
  /// In en, this message translates to:
  /// **'This goal was deleted from the account.'**
  String get goalGoneText;

  /// A button, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Mark finished'**
  String get goalMarkFinished;

  /// No description provided for @goalNew.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalNew;

  /// No description provided for @goalNoPace.
  ///
  /// In en, this message translates to:
  /// **'Add money to see how fast you are saving and when you will get there.'**
  String get goalNoPace;

  /// After "You reached it."
  ///
  /// In en, this message translates to:
  /// **'{amount} more than the target.'**
  String goalOver(String amount);

  /// Above an amount: saved beyond the target.
  ///
  /// In en, this message translates to:
  /// **'Over the target'**
  String get goalOverTarget;

  /// A heading above a chart.
  ///
  /// In en, this message translates to:
  /// **'Saved over time'**
  String get goalOverTime;

  /// About a goal with no date. The second value is a month and a year.
  ///
  /// In en, this message translates to:
  /// **'You save about {amount} a month. At this pace you reach it in {month}.'**
  String goalPace(String amount, String month);

  /// A button that shows the reminder of a goal. A day from 1 to 31.
  ///
  /// In en, this message translates to:
  /// **'Reminder: every month on the {day, select, 1{1st} 2{2nd} 3{3rd} 21{21st} 22{22nd} 23{23rd} 31{31st} other{{day}th}}'**
  String goalRemindMonthly(String day);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Set a reminder to save'**
  String get goalRemindSet;

  /// A button that shows the reminder of a goal. The day is a number, 1 for Monday to 7 for Sunday.
  ///
  /// In en, this message translates to:
  /// **'Reminder: every {day, select, 1{monday} 2{tuesday} 3{wednesday} 4{thursday} 5{friday} 6{saturday} other{sunday}}'**
  String goalRemindWeekly(String day);

  /// About a goal with less than a month left.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} by {date} to reach it.'**
  String goalSaveBy(String amount, String date);

  /// Beside a large amount: so much is saved, of this target.
  ///
  /// In en, this message translates to:
  /// **'saved of {target}'**
  String goalSavedOf(String target);

  /// About a goal: what to save each month.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} a month to reach it by {date}.'**
  String goalSaveMonthly(String amount, String date);

  /// Under the name of a goal, after its date.
  ///
  /// In en, this message translates to:
  /// **'started {date}'**
  String goalStarted(String date);

  /// About a goal whose date is today: what is still missing.
  ///
  /// In en, this message translates to:
  /// **'Today is the day, with {amount} still to go.'**
  String goalToday(String amount);

  /// A heading above a list of names.
  ///
  /// In en, this message translates to:
  /// **'Who added what'**
  String get goalWho;

  /// No description provided for @goalWhoNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody has added money yet.'**
  String get goalWhoNobody;

  /// No description provided for @goalYouReached.
  ///
  /// In en, this message translates to:
  /// **'You reached it.'**
  String get goalYouReached;

  /// About a goal.
  ///
  /// In en, this message translates to:
  /// **'You reached it on {date}.'**
  String goalYouReachedOn(String date);

  /// No description provided for @guideAdd.
  ///
  /// In en, this message translates to:
  /// **'Press here to add your first goal, such as a phone, a trip or a safety fund.'**
  String get guideAdd;

  /// No description provided for @guideGoal.
  ///
  /// In en, this message translates to:
  /// **'Here is your goal, with what is saved so far. Press it to see every deposit or change it.'**
  String get guideGoal;

  /// No description provided for @guideName.
  ///
  /// In en, this message translates to:
  /// **'Type what you are saving for.'**
  String get guideName;

  /// No description provided for @guidePut.
  ///
  /// In en, this message translates to:
  /// **'Each time you put money aside, press here. The goal fills up as you go.'**
  String get guidePut;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to create the goal. You will see how far you have come.'**
  String get guideSave;

  /// No description provided for @guideTarget.
  ///
  /// In en, this message translates to:
  /// **'Type how much you need in all.'**
  String get guideTarget;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add a goal'**
  String get homeAddGoal;

  /// Shown when the mouse rests on Add. Ctrl+I is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Put money towards a goal (Ctrl+I)'**
  String get homeAddHint;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Save towards something'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add a goal with a target amount and, if you like, a date. You will see how far you have come and what to put aside each month.'**
  String get homeEmptyText;

  /// No description provided for @homeNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved yet.'**
  String get homeNothingSaved;

  /// Shown when the mouse rests on Withdraw. Ctrl+O is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Take money out of a goal (Ctrl+O)'**
  String get homeWithdrawHint;

  /// Above an amount: what is still missing.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// A notice on the phone.
  ///
  /// In en, this message translates to:
  /// **'You reached {goal}: {amount} saved'**
  String markAll(String goal, String amount);

  /// A notice on the phone: half of the target is saved.
  ///
  /// In en, this message translates to:
  /// **'Halfway to {goal}: {amount} of {target} saved'**
  String markHalf(String goal, String amount, String target);

  /// A notice on the phone.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {goal} saved: {amount} of {target}'**
  String markPercent(int percent, String goal, String amount, String target);

  /// No description provided for @noDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDate;

  /// On a goal: enough is saved for today.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get onTrack;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Baby'**
  String get pictureBaby;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get pictureBusiness;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get pictureCar;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Celebration'**
  String get pictureCelebration;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get pictureEducation;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get pictureEmergency;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get pictureGift;

  /// The name of a small picture for a goal: the pilgrimages to Makkah.
  ///
  /// In en, this message translates to:
  /// **'Hajj or Umrah'**
  String get pictureHajj;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get pictureHealth;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get pictureHome;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Laptop'**
  String get pictureLaptop;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Motorbike'**
  String get pictureMotorbike;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get picturePhone;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get pictureSavings;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get pictureTravel;

  /// The name of a small picture for a goal.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get pictureWedding;

  /// On a goal, and above a number of goals: the target is saved.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get reached;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Keep saving'**
  String get reachedKeep;

  /// Under "You reached A new phone".
  ///
  /// In en, this message translates to:
  /// **'{amount} saved of {target}. Mark it finished to keep it as it is, or keep saving.'**
  String reachedText(String amount, String target);

  /// The title of a small window, with confetti.
  ///
  /// In en, this message translates to:
  /// **'You reached {goal}'**
  String reachedTitle(String goal);

  /// A day from 1 to 31.
  ///
  /// In en, this message translates to:
  /// **'Every month on the {day, select, 1{1st} 2{2nd} 3{3rd} 21{21st} 22{22nd} 23{23rd} 31{31st} other{{day}th}}'**
  String remindMonthly(String day);

  /// No description provided for @remindNone.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get remindNone;

  /// A reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Time to save for {goal}: {amount} to go.'**
  String remindSave(String goal, String amount);

  /// A reminder on the phone, for a goal with a date.
  ///
  /// In en, this message translates to:
  /// **'Time to save for {goal}: {amount} to go, {pace} a month reaches it by {date}.'**
  String remindSavePace(String goal, String amount, String pace, String date);

  /// The value is the name of a day, such as Monday.
  ///
  /// In en, this message translates to:
  /// **'Every {day}'**
  String remindWeekly(String day);

  /// In a table: the day a goal is expected to be reached.
  ///
  /// In en, this message translates to:
  /// **'About {date}'**
  String reportAbout(String date);

  /// In a table: the goal is not reached and its date is over.
  ///
  /// In en, this message translates to:
  /// **'Date passed'**
  String get reportDatePassed;

  /// The head of a column: how far a goal is, in percent.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reportDone;

  /// In a table: what to save each month.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String reportMonthly(String amount);

  /// No description provided for @reportNoGoals.
  ///
  /// In en, this message translates to:
  /// **'No goals yet.'**
  String get reportNoGoals;

  /// No description provided for @reportNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet.'**
  String get reportNothing;

  /// No description provided for @reportNothingInPeriod.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved in this period.'**
  String get reportNothingInPeriod;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Open goals'**
  String get reportOpenGoals;

  /// The head of a column: what to save each month to reach the goal in time.
  ///
  /// In en, this message translates to:
  /// **'Pace needed'**
  String get reportPace;

  /// The head of a column: a date.
  ///
  /// In en, this message translates to:
  /// **'Reach by'**
  String get reportReachBy;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Saved, all time'**
  String get reportSavedAll;

  /// Above an amount. The value is a period, such as "December 2026".
  ///
  /// In en, this message translates to:
  /// **'Saved in {period}'**
  String reportSavedIn(String period);

  /// Under a chart: the colour of money taken out.
  ///
  /// In en, this message translates to:
  /// **'Taken out'**
  String get reportTakenOut;

  /// Above an amount: the money put aside.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// How a goal stands.
  ///
  /// In en, this message translates to:
  /// **'{amount} saved of {target}'**
  String savedOf(String amount, String target);

  /// A thing to save for.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get startCar;

  /// A thing to save for.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get startEducation;

  /// A thing to save for: money kept for bad days.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get startEmergency;

  /// A thing to save for: the pilgrimage to Makkah.
  ///
  /// In en, this message translates to:
  /// **'Hajj'**
  String get startHajj;

  /// A thing to save for: a house or a flat.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get startHome;

  /// A thing to save for: one tap makes it the name of the goal.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get startPhone;

  /// A thing to save for.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get startTravel;

  /// A thing to save for.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get startWedding;

  /// Above an amount: what is missing to all targets.
  ///
  /// In en, this message translates to:
  /// **'Still to save'**
  String get stillToSave;

  /// The head of a column: the amount to reach.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Total saved'**
  String get totalSaved;

  /// A button: takes money out of a goal.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// The head of a column: money taken out.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get withdrawn;

  /// On a line of the history: money taken out.
  ///
  /// In en, this message translates to:
  /// **'Withdrew'**
  String get withdrew;
}

class _SavingsTextsDelegate extends LocalizationsDelegate<SavingsTexts> {
  const _SavingsTextsDelegate();

  @override
  Future<SavingsTexts> load(Locale locale) {
    return SynchronousFuture<SavingsTexts>(lookupSavingsTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_SavingsTextsDelegate old) => false;
}

SavingsTexts lookupSavingsTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return SavingsTextsEn();
  }

  throw FlutterError(
    'SavingsTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
