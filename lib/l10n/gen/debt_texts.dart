import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'debt_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of DebtTexts
/// returned by `DebtTexts.of(context)`.
///
/// Applications need to include `DebtTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/debt_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: DebtTexts.localizationsDelegates,
///   supportedLocales: DebtTexts.supportedLocales,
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
/// be consistent with the languages listed in the DebtTexts.supportedLocales
/// property.
abstract class DebtTexts {
  DebtTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static DebtTexts of(BuildContext context) {
    return Localizations.of<DebtTexts>(context, DebtTexts)!;
  }

  static const LocalizationsDelegate<DebtTexts> delegate = _DebtTextsDelegate();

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

  /// A heading above a list of debts.
  ///
  /// In en, this message translates to:
  /// **'Due later'**
  String get dueLater;

  /// A heading above a list of debts.
  ///
  /// In en, this message translates to:
  /// **'Due this week'**
  String get dueThisWeek;

  /// A choice above a list of people.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get filterDueSoon;

  /// A choice above a list of people: those with something still to pay.
  ///
  /// In en, this message translates to:
  /// **'Owing'**
  String get filterOwing;

  /// No description provided for @formDeleteText.
  ///
  /// In en, this message translates to:
  /// **'What is owed changes to match.'**
  String get formDeleteText;

  /// No description provided for @formDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this line?'**
  String get formDeleteTitle;

  /// The title of a calendar, and the label of a date: the day the money comes back.
  ///
  /// In en, this message translates to:
  /// **'Due back on'**
  String get formDueBackOn;

  /// A title: money the person lent.
  ///
  /// In en, this message translates to:
  /// **'Edit money given'**
  String get formEditGiven;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Edit payment'**
  String get formEditPayment;

  /// A title: money the person borrowed.
  ///
  /// In en, this message translates to:
  /// **'Edit money taken'**
  String get formEditTaken;

  /// A title: money the person lends.
  ///
  /// In en, this message translates to:
  /// **'Give money'**
  String get formGive;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Given on'**
  String get formGivenOn;

  /// A choice: this person lent the money.
  ///
  /// In en, this message translates to:
  /// **'I gave'**
  String get formIGave;

  /// A choice: this person borrowed the money.
  ///
  /// In en, this message translates to:
  /// **'I took'**
  String get formITook;

  /// Under the amount: by how much it is too large.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than is owed'**
  String formMoreThanOwed(String amount);

  /// No description provided for @formNothingOwedYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing owed yet.'**
  String get formNothingOwedYet;

  /// A choice: the money is due back after this long.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get formOneMonth;

  /// A choice: the money is due back after this long.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get formOneWeek;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get formPaidOn;

  /// In place of the name of a person who was removed.
  ///
  /// In en, this message translates to:
  /// **'Removed person'**
  String get formPersonRemoved;

  /// No description provided for @formRemindIfDate.
  ///
  /// In en, this message translates to:
  /// **'With a date you are reminded the day before, on the day, and while it is overdue.'**
  String get formRemindIfDate;

  /// The value is a text such as "Due in 5 days".
  ///
  /// In en, this message translates to:
  /// **'{when}. You will be reminded the day before, on the day, and while it is overdue.'**
  String formRemindWhen(String when);

  /// No description provided for @formReturnBy.
  ///
  /// In en, this message translates to:
  /// **'You will return it by'**
  String get formReturnBy;

  /// Under the amount: it pays back all that is owed.
  ///
  /// In en, this message translates to:
  /// **'Settles it in full'**
  String get formSettlesInFull;

  /// Under the amount: what is left to pay after it.
  ///
  /// In en, this message translates to:
  /// **'{amount} will still be owed'**
  String formStillOwed(String amount);

  /// A title: money the person borrows.
  ///
  /// In en, this message translates to:
  /// **'Take money'**
  String get formTake;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Taken on'**
  String get formTakenOn;

  /// A choice: the money is due back after this long.
  ///
  /// In en, this message translates to:
  /// **'2 weeks'**
  String get formTwoWeeks;

  /// The label of a list of people.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get formWho;

  /// Under the field Who, when nobody was chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose who'**
  String get formWhoMissing;

  /// In a list of people to choose from.
  ///
  /// In en, this message translates to:
  /// **'{person}: owes you {amount}'**
  String formWhoOwesYou(String person, String amount);

  /// In a list of people to choose from.
  ///
  /// In en, this message translates to:
  /// **'{person}: you owe {amount}'**
  String formWhoYouOwe(String person, String amount);

  /// On a line of the history: this person lent the money.
  ///
  /// In en, this message translates to:
  /// **'Gave'**
  String get gave;

  /// A button, and the title of a form: this person lends money.
  ///
  /// In en, this message translates to:
  /// **'Give'**
  String get give;

  /// On a line of the history: the other person paid back.
  ///
  /// In en, this message translates to:
  /// **'Got back'**
  String get gotBack;

  /// No description provided for @guideAmount.
  ///
  /// In en, this message translates to:
  /// **'Type how much you gave.'**
  String get guideAmount;

  /// No description provided for @guideGive.
  ///
  /// In en, this message translates to:
  /// **'Press here when you lend someone money.'**
  String get guideGive;

  /// No description provided for @guideName.
  ///
  /// In en, this message translates to:
  /// **'Type the name of the person.'**
  String get guideName;

  /// No description provided for @guidePerson.
  ///
  /// In en, this message translates to:
  /// **'Here is the person, with what they owe. Press to see every line or remind them.'**
  String get guidePerson;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to save it. Now you will not forget who owes you.'**
  String get guideSave;

  /// No description provided for @guideSettle.
  ///
  /// In en, this message translates to:
  /// **'When money is paid back, all of it or a part, press here.'**
  String get guideSettle;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Who owes what'**
  String get homeEmpty;

  /// "Give" and "Take" are the buttons give and take.
  ///
  /// In en, this message translates to:
  /// **'Use Give when you lend money and Take when you borrow it. Add the day it is due back and you will be reminded.'**
  String get homeEmptyText;

  /// Shown when the mouse rests on Give. Ctrl+G is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'I lent money (Ctrl+G)'**
  String get homeGiveHint;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'I gave money'**
  String get homeIGave;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'I took money'**
  String get homeITook;

  /// No description provided for @homeNoOne.
  ///
  /// In en, this message translates to:
  /// **'No one here'**
  String get homeNoOne;

  /// The value is one of the choices above the list, such as "Overdue".
  ///
  /// In en, this message translates to:
  /// **'No one is in \"{filter}\" right now.'**
  String homeNoOneIn(String filter);

  /// No description provided for @homeNoOneText.
  ///
  /// In en, this message translates to:
  /// **'Try another name.'**
  String get homeNoOneText;

  /// No description provided for @homePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a person'**
  String get homePick;

  /// No description provided for @homePickText.
  ///
  /// In en, this message translates to:
  /// **'What they owe, when it is due and every line show here.'**
  String get homePickText;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search people'**
  String get homeSearchHint;

  /// Shown when the mouse rests on Settle.
  ///
  /// In en, this message translates to:
  /// **'Money came back'**
  String get homeSettleHint;

  /// Shown when the mouse rests on Take. Ctrl+T is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'I borrowed money (Ctrl+T)'**
  String get homeTakeHint;

  /// Under one debt: all of it was paid back.
  ///
  /// In en, this message translates to:
  /// **'Paid off'**
  String get lineDone;

  /// Under one debt.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String lineDue(String date);

  /// Under one debt.
  ///
  /// In en, this message translates to:
  /// **'Was due {date}'**
  String lineWasDue(String date);

  /// Between this person and another, after all was paid back.
  ///
  /// In en, this message translates to:
  /// **'Nothing is owed either way.'**
  String get nothingOwed;

  /// "Ali owes you Rs 4,500".
  ///
  /// In en, this message translates to:
  /// **'{person} owes you {amount}'**
  String owesYou(String person, String amount);

  /// On a line of the history: this person paid back.
  ///
  /// In en, this message translates to:
  /// **'Paid back'**
  String get paidBack;

  /// No description provided for @personEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit name, phone and email'**
  String get personEdit;

  /// Under the field Email of a person.
  ///
  /// In en, this message translates to:
  /// **'If they use Cash Flow with this email, they get a notification of what is owed and when.'**
  String get personEmailHelp;

  /// No description provided for @personGoneText.
  ///
  /// In en, this message translates to:
  /// **'This person was removed from the account.'**
  String get personGoneText;

  /// The first day on which something is due.
  ///
  /// In en, this message translates to:
  /// **'Next due {date}'**
  String personNextDue(String date);

  /// No description provided for @personRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove person'**
  String get personRemove;

  /// Before a person is removed: what goes with them.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{They and their 1 line will be removed from this account.} other{They and their {count} lines will be removed from this account.}}'**
  String personRemoveLines(int count);

  /// No description provided for @personRemoveText.
  ///
  /// In en, this message translates to:
  /// **'They will be removed from this account.'**
  String get personRemoveText;

  /// A reminder on the phone, two days before or more.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{Collect {amount} from {person} in {days} days}}'**
  String remindCollect(String amount, String person, int days);

  /// A reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Due today: collect {amount} from {person}'**
  String remindCollectToday(String amount, String person);

  /// A reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Collect {amount} from {person} tomorrow'**
  String remindCollectTomorrow(String amount, String person);

  /// A message to someone who owes money.
  ///
  /// In en, this message translates to:
  /// **'Hi {person}, a friendly reminder that {amount} is due on {date}. Thank you.'**
  String reminderIsDue(String person, String amount, String date);

  /// A message to someone who owes money.
  ///
  /// In en, this message translates to:
  /// **'Hi {person}, a friendly reminder that {amount} is still to be returned. Thank you.'**
  String reminderNoDate(String person, String amount);

  /// A message to someone who owes money.
  ///
  /// In en, this message translates to:
  /// **'Hi {person}, a friendly reminder that {amount} was due on {date}. Thank you.'**
  String reminderWasDue(String person, String amount, String date);

  /// A reminder on the phone. The first value is a text such as "Overdue by 3 days".
  ///
  /// In en, this message translates to:
  /// **'{late}: {person} owes you {amount}'**
  String remindOwesYou(String late, String person, String amount);

  /// A reminder on the phone, two days before or more.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{Return {amount} to {person} in {days} days}}'**
  String remindReturn(String amount, String person, int days);

  /// A reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Due today: return {amount} to {person}'**
  String remindReturnToday(String amount, String person);

  /// A reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Return {amount} to {person} tomorrow'**
  String remindReturnTomorrow(String amount, String person);

  /// A reminder on the phone. The first value is a text such as "Overdue by 3 days".
  ///
  /// In en, this message translates to:
  /// **'{late}: you owe {person} {amount}'**
  String remindYouOwe(String late, String person, String amount);

  /// Under a column: the part others owe this person.
  ///
  /// In en, this message translates to:
  /// **'Get {amount}'**
  String reportGet(String amount);

  /// Under a column: the part this person owes.
  ///
  /// In en, this message translates to:
  /// **'Give {amount}'**
  String reportGive(String amount);

  /// The head of a column: the money lent.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get reportGiven;

  /// Under a column: what is to come less what is to be paid.
  ///
  /// In en, this message translates to:
  /// **'Net {amount}'**
  String reportNet(String amount);

  /// No description provided for @reportNoPeople.
  ///
  /// In en, this message translates to:
  /// **'No people yet. Give or take money to start.'**
  String get reportNoPeople;

  /// No description provided for @reportNothingLater.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due later.'**
  String get reportNothingLater;

  /// No description provided for @reportNothingOverdue.
  ///
  /// In en, this message translates to:
  /// **'Nothing is overdue.'**
  String get reportNothingOverdue;

  /// No description provided for @reportNothingThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due in the next seven days.'**
  String get reportNothingThisWeek;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Overdue to get'**
  String get reportOverdueToGet;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Overdue to give'**
  String get reportOverdueToGive;

  /// The head of a column: the money paid back.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get reportSettled;

  /// The head of a column: the money borrowed.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get reportTaken;

  /// In a table: others owe this person the amount.
  ///
  /// In en, this message translates to:
  /// **'To get {amount}'**
  String reportToGet(String amount);

  /// In a table: this person owes the amount.
  ///
  /// In en, this message translates to:
  /// **'To give {amount}'**
  String reportToGive(String amount);

  /// A button, and the title of a form: money is paid back.
  ///
  /// In en, this message translates to:
  /// **'Settle'**
  String get settle;

  /// On a line of the history: money was paid back.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settledPast;

  /// A button: this person borrows money.
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get take;

  /// On a line of the history: this person borrowed the money.
  ///
  /// In en, this message translates to:
  /// **'Took'**
  String get took;

  /// Above an amount: what others owe this person.
  ///
  /// In en, this message translates to:
  /// **'You will get'**
  String get willGet;

  /// Above an amount: what this person owes others.
  ///
  /// In en, this message translates to:
  /// **'You will give'**
  String get willGive;

  /// "You owe Ali Rs 4,500".
  ///
  /// In en, this message translates to:
  /// **'You owe {person} {amount}'**
  String youOwe(String person, String amount);
}

class _DebtTextsDelegate extends LocalizationsDelegate<DebtTexts> {
  const _DebtTextsDelegate();

  @override
  Future<DebtTexts> load(Locale locale) {
    return SynchronousFuture<DebtTexts>(lookupDebtTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_DebtTextsDelegate old) => false;
}

DebtTexts lookupDebtTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return DebtTextsEn();
  }

  throw FlutterError(
    'DebtTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
