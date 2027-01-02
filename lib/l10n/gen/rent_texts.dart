import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'rent_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of RentTexts
/// returned by `RentTexts.of(context)`.
///
/// Applications need to include `RentTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/rent_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: RentTexts.localizationsDelegates,
///   supportedLocales: RentTexts.supportedLocales,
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
/// be consistent with the languages listed in the RentTexts.supportedLocales
/// property.
abstract class RentTexts {
  RentTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static RentTexts of(BuildContext context) {
    return Localizations.of<RentTexts>(context, RentTexts)!;
  }

  static const LocalizationsDelegate<RentTexts> delegate = _RentTextsDelegate();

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

  /// No description provided for @addressOptional.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get addressOptional;

  /// About a tenant: the owner has the advance.
  ///
  /// In en, this message translates to:
  /// **'Advance {amount} held'**
  String advanceHeld(String amount);

  /// About a tenant: the advance was not given back.
  ///
  /// In en, this message translates to:
  /// **'Advance {amount}, kept'**
  String advanceKept(String amount);

  /// About a tenant: the advance was given back.
  ///
  /// In en, this message translates to:
  /// **'Advance {amount}, returned'**
  String advanceReturned(String amount);

  /// The rent of a tenant.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String aMonthAmount(String amount);

  /// A message to a tenant.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder that the rent for {unit}, {amount} for {months}, is due on {date}. Thank you.'**
  String askDue(String name, String unit, String amount, String months, String date);

  /// A message to a tenant who has paid a part.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder that the rest of the rent for {unit}, {amount} for {months}, is due on {date}. Thank you.'**
  String askDueRest(String name, String unit, String amount, String months, String date);

  /// A message to a tenant.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, this is a reminder that the rent for {unit} is overdue: {amount} for {months}. Please pay it at your earliest. Thank you.'**
  String askLate(String name, String unit, String amount, String months);

  /// A message to a tenant who has paid a part.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, this is a reminder that the rest of the rent for {unit} is overdue: {amount} for {months}. Please pay it at your earliest. Thank you.'**
  String askLateRest(String name, String unit, String amount, String months);

  /// A message to a tenant before the rent is due.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder that the rent for {unit}, {amount} for {month}, is due on {date}. Thank you.'**
  String askNext(String name, String unit, String amount, String month, String date);

  /// A message to a tenant who owes nothing.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, thank you: the rent for {unit} is paid in full.'**
  String askPaid(String name, String unit);

  /// In place of a choice of cash books.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get cashBookNone;

  /// Under the month the new rent starts from.
  ///
  /// In en, this message translates to:
  /// **'{month} and earlier stay at {amount}.'**
  String changeEarlier(String month, String amount);

  /// The label of a month: the first one with the new rent.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get changeFrom;

  /// Under the month the new rent starts from: no month keeps the old rent.
  ///
  /// In en, this message translates to:
  /// **'From the first month.'**
  String get changeFromFirst;

  /// No description provided for @changeMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the new monthly rent'**
  String get changeMissing;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'New monthly rent'**
  String get changeNew;

  /// What a tenant pays today.
  ///
  /// In en, this message translates to:
  /// **'{name} pays {amount} a month now.'**
  String changeNow(String name, String amount);

  /// No description provided for @changePaidAhead.
  ///
  /// In en, this message translates to:
  /// **'Money already paid for those months counts towards the new rent.'**
  String get changePaidAhead;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Change the rent'**
  String get changeRent;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Rent changes'**
  String get changes;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Change rent'**
  String get changeSave;

  /// Under a rent: the first month it is for.
  ///
  /// In en, this message translates to:
  /// **'From {month}'**
  String changeSince(String month);

  /// Under the changes of the rent: what it was at the start.
  ///
  /// In en, this message translates to:
  /// **'Started at {amount} in {month}.'**
  String changeStarted(String amount, String month);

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

  /// Before a change of the rent is taken back.
  ///
  /// In en, this message translates to:
  /// **'From {month} the rent goes back to what it was before.'**
  String changeTakeBackText(String month);

  /// No description provided for @changeTakeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this rent change?'**
  String get changeTakeBackTitle;

  /// No description provided for @collect.
  ///
  /// In en, this message translates to:
  /// **'Collect rent'**
  String get collect;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get collectAmount;

  /// No description provided for @collectAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the rent received'**
  String get collectAmountMissing;

  /// No description provided for @collectNoTenant.
  ///
  /// In en, this message translates to:
  /// **'Add a tenant first.'**
  String get collectNoTenant;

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

  /// About a tenant, before money is taken. The months are written like "November 2026" or "October to December 2026".
  ///
  /// In en, this message translates to:
  /// **'{amount} owed for {months}.'**
  String collectOwedFor(String amount, String months);

  /// About a tenant who owes nothing: the next month to pay, and its day.
  ///
  /// In en, this message translates to:
  /// **'Paid up. {month} is due on {date}.'**
  String collectPaidUp(String month, String date);

  /// Under the months that a payment pays.
  ///
  /// In en, this message translates to:
  /// **'Paid up to {month} after this.'**
  String collectPaidUpTo(String month);

  /// In a list of months that a payment pays: only a part of this one.
  ///
  /// In en, this message translates to:
  /// **'{month}, part'**
  String collectPart(String month);

  /// A heading above the months that the amount pays.
  ///
  /// In en, this message translates to:
  /// **'This pays'**
  String get collectPays;

  /// In a list of months that a payment pays: what was still owed for this one.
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
  /// **'{amount} is more than the rent owed.'**
  String collectTooMuch(String amount);

  /// No description provided for @collectWhoMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose a tenant'**
  String get collectWhoMissing;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add cost'**
  String get costAdd;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add a cost, such as a repair or tax'**
  String get costAddFirst;

  /// What money was spent on for a house or flat.
  ///
  /// In en, this message translates to:
  /// **'Agent fee'**
  String get costAgent;

  /// No description provided for @costAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get costAmountMissing;

  /// What money was spent on for a house or flat.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get costCleaning;

  /// Shown when the mouse rests on a cross.
  ///
  /// In en, this message translates to:
  /// **'Delete this cost'**
  String get costDelete;

  /// Before a cost is deleted. The first value is such as "Paint".
  ///
  /// In en, this message translates to:
  /// **'{what}, {amount} on {date}.'**
  String costDeleteText(String what, String amount, String date);

  /// No description provided for @costDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this cost?'**
  String get costDeleteTitle;

  /// What money was spent on for a house or flat.
  ///
  /// In en, this message translates to:
  /// **'Electrician'**
  String get costElectrician;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get costOn;

  /// What money was spent on for a house or flat.
  ///
  /// In en, this message translates to:
  /// **'Paint'**
  String get costPaint;

  /// What money was spent on for a house or flat.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get costPlumbing;

  /// What money was spent on for a house or flat.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get costRepair;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get costs;

  /// What money was spent on for a house or flat.
  ///
  /// In en, this message translates to:
  /// **'Water tank'**
  String get costTank;

  /// What money was spent on for a house or flat.
  ///
  /// In en, this message translates to:
  /// **'Property tax'**
  String get costTax;

  /// A title. The value is the name of a house, flat or shop.
  ///
  /// In en, this message translates to:
  /// **'A cost on {unit}'**
  String costTitle(String unit);

  /// The label of a field: what money was spent on.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get costWhat;

  /// No description provided for @costWhatHint.
  ///
  /// In en, this message translates to:
  /// **'Repair, property tax'**
  String get costWhatHint;

  /// No description provided for @costWhatMissing.
  ///
  /// In en, this message translates to:
  /// **'Say what it was for'**
  String get costWhatMissing;

  /// Between two dates.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String dayToDay(String from, String to);

  /// A choice in a list of the days of a month.
  ///
  /// In en, this message translates to:
  /// **'{day, select, 1{The 1st} 2{The 2nd} 3{The 3rd} 21{The 21st} 22{The 22nd} 23{The 23rd} 31{The last day} other{The {day}th}}'**
  String dueOnDay(String day);

  /// About a tenant who has left: the owner still has the advance.
  ///
  /// In en, this message translates to:
  /// **'advance held'**
  String get earlierHeld;

  /// About a tenant who has left: the advance was not given back.
  ///
  /// In en, this message translates to:
  /// **'advance kept'**
  String get earlierKept;

  /// Under an amount: a tenant who has left still owes it.
  ///
  /// In en, this message translates to:
  /// **'owes'**
  String get earlierOwes;

  /// About a tenant who has left: the advance was given back.
  ///
  /// In en, this message translates to:
  /// **'advance returned'**
  String get earlierReturned;

  /// Above an amount: the rent less the costs.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get earned;

  /// A heading above what a house or flat brings in, and costs, in a year.
  ///
  /// In en, this message translates to:
  /// **'What it earns'**
  String get earns;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Rent collected'**
  String get earnsCollected;

  /// On a house or flat, and above their number: nobody lives there.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get empty;

  /// About a tenant: the rent changes.
  ///
  /// In en, this message translates to:
  /// **'{amount} from {month}'**
  String factNextRent(String amount, String month);

  /// About a tenant. The second value is such as "the 1st" or "the last day".
  ///
  /// In en, this message translates to:
  /// **'{rent} a month, due on {day}'**
  String factRent(String rent, String day);

  /// The note of a payment that the advance has paid.
  ///
  /// In en, this message translates to:
  /// **'From the advance'**
  String get fromAdvance;

  /// No description provided for @guideAdd.
  ///
  /// In en, this message translates to:
  /// **'Press here to add your first tenant, with the house, flat or shop they rent.'**
  String get guideAdd;

  /// No description provided for @guideCollect.
  ///
  /// In en, this message translates to:
  /// **'When a tenant pays, press here. You can give them a receipt.'**
  String get guideCollect;

  /// No description provided for @guideMonth.
  ///
  /// In en, this message translates to:
  /// **'This month at a glance: what is due, what came in and what is late.'**
  String get guideMonth;

  /// No description provided for @guideName.
  ///
  /// In en, this message translates to:
  /// **'Type the name of the tenant.'**
  String get guideName;

  /// No description provided for @guideRent.
  ///
  /// In en, this message translates to:
  /// **'Type the rent for one month.'**
  String get guideRent;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to save the tenant.'**
  String get guideSave;

  /// No description provided for @guideUnit.
  ///
  /// In en, this message translates to:
  /// **'Type what you call the place, such as Flat 2 or Shop 5.'**
  String get guideUnit;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add a tenant'**
  String get homeAddFirst;

  /// Shown when the mouse rests on Add tenant. Ctrl+T is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Put a tenant in a unit (Ctrl+T)'**
  String get homeAddHint;

  /// A choice above the list of houses and flats, with their number.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String homeAll(int count);

  /// Shown when the mouse rests on Collect rent. Ctrl+I is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Record rent received (Ctrl+I)'**
  String get homeCollectHint;

  /// On a house or flat: a tenant who has left still owes this.
  ///
  /// In en, this message translates to:
  /// **'Earlier tenant owes {amount}'**
  String homeEarlierOwes(String amount);

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Every rent, month by month'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add your houses, flats and shops with the tenant in each. See at a glance whose rent is in and whose is late, collect part or all of it, and give a receipt on the spot.'**
  String get homeEmptyText;

  /// A choice above the list of houses and flats, with their number: nobody lives there.
  ///
  /// In en, this message translates to:
  /// **'Empty {count}'**
  String homeEmptyUnits(int count);

  /// No description provided for @homeNoTenantPays.
  ///
  /// In en, this message translates to:
  /// **'No tenant pays this month yet.'**
  String get homeNoTenantPays;

  /// A choice above the list of houses and flats, with their number: the rent is not paid yet.
  ///
  /// In en, this message translates to:
  /// **'Not paid {count}'**
  String homeNotPaid(int count);

  /// No description provided for @homeNoUnits.
  ///
  /// In en, this message translates to:
  /// **'No units here.'**
  String get homeNoUnits;

  /// After an amount: how much of the rent of this month has come in, out of the value.
  ///
  /// In en, this message translates to:
  /// **'of {amount} in'**
  String homeOfIn(String amount);

  /// A choice above the list of houses and flats, with their number: the rent is late.
  ///
  /// In en, this message translates to:
  /// **'Overdue {count}'**
  String homeOverdue(int count);

  /// A choice above the list of houses and flats, with their number: the rent is paid.
  ///
  /// In en, this message translates to:
  /// **'Paid {count}'**
  String homePaid(int count);

  /// Under the rent of this month.
  ///
  /// In en, this message translates to:
  /// **'{tenants, plural, =1{{paid} of 1 tenant has paid this month.} other{{paid} of {tenants} tenants have paid this month.}}'**
  String homeTenantsPaid(int tenants, int paid);

  /// A heading above two choices: Returned and Kept.
  ///
  /// In en, this message translates to:
  /// **'The advance of {amount}'**
  String leaveAdvance(String amount);

  /// A choice: the advance is not given back.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get leaveKept;

  /// The title of a calendar, and the label of a date: the last day a tenant stays.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get leaveLastDay;

  /// About a tenant who leaves.
  ///
  /// In en, this message translates to:
  /// **'Nothing will be owed.'**
  String get leaveNothingOwed;

  /// What a tenant who leaves still has to pay. The months are written like "November 2026" or "October to December 2026".
  ///
  /// In en, this message translates to:
  /// **'Still owed then: {amount} for {months}.'**
  String leaveOwed(String amount, String months);

  /// Under the last day of a tenant.
  ///
  /// In en, this message translates to:
  /// **'Rent is owed up to the end of {month} and not after. Their history stays.'**
  String leaveOwedUpTo(String month);

  /// A choice: the advance is given back to the tenant.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get leaveReturned;

  /// A button: the tenant has left.
  ///
  /// In en, this message translates to:
  /// **'Close tenancy'**
  String get leaveSave;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'{name} is leaving'**
  String leaveTitle(String name);

  /// A choice: a part of the advance pays the rent that is owed.
  ///
  /// In en, this message translates to:
  /// **'Use {amount} of it for the rent owed'**
  String leaveUseAdvance(String amount);

  /// No description provided for @leaveUseAdvanceText.
  ///
  /// In en, this message translates to:
  /// **'Recorded as rent paid from the advance'**
  String get leaveUseAdvanceText;

  /// About a tenant: the last day they stay.
  ///
  /// In en, this message translates to:
  /// **'Leaving {date}'**
  String leavingOn(String date);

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

  /// The title of a calendar, and the label of a date.
  ///
  /// In en, this message translates to:
  /// **'Moved in on'**
  String get movedInOn;

  /// About a tenant who has not come yet.
  ///
  /// In en, this message translates to:
  /// **'Moves in {date}'**
  String movesIn(String date);

  /// The note of a line in a cash book: a cost of a shop, house or room, such as "Shop 4: Repair".
  ///
  /// In en, this message translates to:
  /// **'{unit}: {what}'**
  String noteCost(String unit, String what);

  /// On a house or flat.
  ///
  /// In en, this message translates to:
  /// **'No tenant'**
  String get noTenant;

  /// The note of a line in a cash book: the tenant, the months paid for and what was written, with commas between.
  ///
  /// In en, this message translates to:
  /// **'Rent: {about}'**
  String noteRent(String about);

  /// Under an amount of zero.
  ///
  /// In en, this message translates to:
  /// **'nothing owed yet'**
  String get nothingOwedYet;

  /// Under an amount. The months are written like "November 2026" or "October to December 2026".
  ///
  /// In en, this message translates to:
  /// **'owed for {months}'**
  String owedFor(String months);

  /// Under "Paid up".
  ///
  /// In en, this message translates to:
  /// **'to the end of {month}'**
  String paidToEndOf(String month);

  /// In place of an amount: the tenant owes nothing.
  ///
  /// In en, this message translates to:
  /// **'Paid up'**
  String get paidUp;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Delete payment'**
  String get paymentDelete;

  /// No description provided for @paymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted'**
  String get paymentDeleted;

  /// No description provided for @paymentDeletedText.
  ///
  /// In en, this message translates to:
  /// **'This payment no longer counts.'**
  String get paymentDeletedText;

  /// Before a payment is deleted.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date} no longer counts, and the months it paid are owed again.'**
  String paymentDeleteText(String amount, String date);

  /// No description provided for @paymentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment?'**
  String get paymentDeleteTitle;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @paymentsNone.
  ///
  /// In en, this message translates to:
  /// **'No rent collected yet.'**
  String get paymentsNone;

  /// The title of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Rent receipt'**
  String get receipt;

  /// A title, after money was taken.
  ///
  /// In en, this message translates to:
  /// **'Rent collected: {amount}'**
  String receiptCollected(String amount);

  /// A line of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Rent for {month}'**
  String receiptMonth(String month);

  /// A line of a receipt: only a part of this month.
  ///
  /// In en, this message translates to:
  /// **'Rent for {month} (part)'**
  String receiptMonthPart(String month);

  /// A line of a receipt: what was still owed for this month.
  ///
  /// In en, this message translates to:
  /// **'Rent for {month} (rest)'**
  String receiptMonthRest(String month);

  /// A line of a receipt: the part that pays no month.
  ///
  /// In en, this message translates to:
  /// **'More than the rent owed'**
  String get receiptMore;

  /// A reminder on the phone. The first value is a text such as "Due in 3 days".
  ///
  /// In en, this message translates to:
  /// **'{when}: rent of {amount} from {name}'**
  String remindDue(String when, String amount, String name);

  /// A reminder on the phone. The first value is a text such as "Due in 3 days", the last the name of a house or flat.
  ///
  /// In en, this message translates to:
  /// **'{when}: rent of {amount} from {name}, {unit}'**
  String remindDueUnit(String when, String amount, String name, String unit);

  /// A reminder on the phone. The first value is a text such as "Overdue by 3 days".
  ///
  /// In en, this message translates to:
  /// **'{late}: {name} owes {amount} rent'**
  String remindLate(String late, String name, String amount);

  /// A reminder on the phone. The first value is a text such as "Overdue by 3 days", the last the name of a house or flat.
  ///
  /// In en, this message translates to:
  /// **'{late}: {name} owes {amount} rent, {unit}'**
  String remindLateUnit(String late, String name, String amount, String unit);

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'Rent reminder'**
  String get remindSubject;

  /// A heading, and the head of a column: an amount.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get rent;

  /// The head of a column: the months that are owed.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get reportFor;

  /// Above an amount: the part that is owed from earlier months.
  ///
  /// In en, this message translates to:
  /// **'From before this month'**
  String get reportFromBefore;

  /// After a name: this tenant has moved out.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get reportLeft;

  /// Above a number: houses and flats with a tenant.
  ///
  /// In en, this message translates to:
  /// **'Let'**
  String get reportLet;

  /// In the last line of a table: houses and flats with a tenant.
  ///
  /// In en, this message translates to:
  /// **'{count} let'**
  String reportLetCount(int count);

  /// No description provided for @reportNobodyOwes.
  ///
  /// In en, this message translates to:
  /// **'No tenant owes rent.'**
  String get reportNobodyOwes;

  /// In the column Late.
  ///
  /// In en, this message translates to:
  /// **'Not late'**
  String get reportNotLate;

  /// No description provided for @reportNoUnits.
  ///
  /// In en, this message translates to:
  /// **'No units yet. Add a unit to start.'**
  String get reportNoUnits;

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

  /// Above an amount: the rent of all tenants for a month.
  ///
  /// In en, this message translates to:
  /// **'Rent a month'**
  String get reportRent;

  /// The head of a column: the day a tenant moved in.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get reportSince;

  /// The head of a column: Paid, Not paid and the like.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get reportStatus;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Tenants owing'**
  String get reportTenantsOwing;

  /// About a tenant: the day they moved in.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String since(String date);

  /// No description provided for @tenant.
  ///
  /// In en, this message translates to:
  /// **'Tenant'**
  String get tenant;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Add tenant'**
  String get tenantAdd;

  /// The label of an amount: money the tenant leaves with the owner.
  ///
  /// In en, this message translates to:
  /// **'Advance or security held (optional)'**
  String get tenantAdvance;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Delete tenant'**
  String get tenantDelete;

  /// "Tenant leaving" is the choice tenantLeaving.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The tenant and 1 payment will be removed, as if never entered. When a tenant moves out, use Tenant leaving instead to keep the history.} other{The tenant and {count} payments will be removed, as if never entered. When a tenant moves out, use Tenant leaving instead to keep the history.}}'**
  String tenantDeletePayments(int count);

  /// "Tenant leaving" is the choice tenantLeaving.
  ///
  /// In en, this message translates to:
  /// **'The tenant will be removed, as if never entered. When a tenant moves out, use Tenant leaving instead to keep the history.'**
  String get tenantDeleteText;

  /// The label of a day of the month. Choices: "The 1st", "The last day".
  ///
  /// In en, this message translates to:
  /// **'Due every month on'**
  String get tenantDueOn;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Edit tenant'**
  String get tenantEdit;

  /// No description provided for @tenantGoneText.
  ///
  /// In en, this message translates to:
  /// **'This tenant was deleted.'**
  String get tenantGoneText;

  /// A choice in a menu: the tenant moves out.
  ///
  /// In en, this message translates to:
  /// **'Tenant leaving'**
  String get tenantLeaving;

  /// No description provided for @tenantNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the tenant\'s name'**
  String get tenantNameMissing;

  /// A choice in a menu: the tenant stays, and the last day is taken back.
  ///
  /// In en, this message translates to:
  /// **'Not leaving after all'**
  String get tenantNotLeaving;

  /// Shown when the mouse rests on a menu.
  ///
  /// In en, this message translates to:
  /// **'Tenant options'**
  String get tenantOptions;

  /// Under the day a tenant moved in.
  ///
  /// In en, this message translates to:
  /// **'Rent is owed for every month from {month}, the first one in full.'**
  String tenantOwedFrom(String month);

  /// Under a phone number.
  ///
  /// In en, this message translates to:
  /// **'For sending reminders and receipts on WhatsApp or by text message'**
  String get tenantPhoneHelp;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Monthly rent'**
  String get tenantRent;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Monthly rent at the start'**
  String get tenantRentAtStart;

  /// Under the rent at the start.
  ///
  /// In en, this message translates to:
  /// **'Later changes to the rent stay as they are.'**
  String get tenantRentLater;

  /// No description provided for @tenantRentMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the monthly rent'**
  String get tenantRentMissing;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Tenants before'**
  String get tenantsBefore;

  /// Under an amount: the rent for a month.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get tileAMonth;

  /// Under an amount: the day the rent is to be paid.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String tileDue(String date);

  /// Under an amount: what is still to be paid of the rent.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get tileLeft;

  /// Under an amount: the rent that is late.
  ///
  /// In en, this message translates to:
  /// **'owed'**
  String get tileOwed;

  /// A heading, and the label of a name: a house, flat or shop that is rented out.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add unit'**
  String get unitAdd;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Add a cost'**
  String get unitAddCost;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Delete unit'**
  String get unitDelete;

  /// Before a house or flat is deleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The unit, its costs and 1 tenant with every payment will be removed. To keep the history when a tenant leaves, close the tenancy instead.} other{The unit, its costs and {count} tenants with every payment will be removed. To keep the history when a tenant leaves, close the tenancy instead.}}'**
  String unitDeleteAll(int count);

  /// No description provided for @unitDeleteText.
  ///
  /// In en, this message translates to:
  /// **'The unit and its costs will be removed from this account.'**
  String get unitDeleteText;

  /// No description provided for @unitEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit unit'**
  String get unitEdit;

  /// No description provided for @unitGoneText.
  ///
  /// In en, this message translates to:
  /// **'This unit was deleted from the account.'**
  String get unitGoneText;

  /// No description provided for @unitHint.
  ///
  /// In en, this message translates to:
  /// **'Flat 2, House 14, Shop 3'**
  String get unitHint;

  /// No description provided for @unitNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Name the unit, such as Flat 2'**
  String get unitNameMissing;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'New unit'**
  String get unitNew;

  /// No description provided for @unitNoTenant.
  ///
  /// In en, this message translates to:
  /// **'No tenant yet.'**
  String get unitNoTenant;

  /// Shown when the mouse rests on a menu.
  ///
  /// In en, this message translates to:
  /// **'Unit options'**
  String get unitOptions;

  /// No description provided for @unitTenantLeft.
  ///
  /// In en, this message translates to:
  /// **'The last tenant left. It can take a new one.'**
  String get unitTenantLeft;

  /// Shown when the mouse rests on an arrow.
  ///
  /// In en, this message translates to:
  /// **'Year after'**
  String get yearAfter;

  /// Shown when the mouse rests on an arrow.
  ///
  /// In en, this message translates to:
  /// **'Year before'**
  String get yearBefore;

  /// In place of the name of a house or flat, inside a sentence.
  ///
  /// In en, this message translates to:
  /// **'your unit'**
  String get yourUnit;
}

class _RentTextsDelegate extends LocalizationsDelegate<RentTexts> {
  const _RentTextsDelegate();

  @override
  Future<RentTexts> load(Locale locale) {
    return SynchronousFuture<RentTexts>(lookupRentTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_RentTextsDelegate old) => false;
}

RentTexts lookupRentTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return RentTextsEn();
  }

  throw FlutterError(
    'RentTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
