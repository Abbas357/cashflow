import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'clinic_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClinicTexts
/// returned by `ClinicTexts.of(context)`.
///
/// Applications need to include `ClinicTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/clinic_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClinicTexts.localizationsDelegates,
///   supportedLocales: ClinicTexts.supportedLocales,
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
/// be consistent with the languages listed in the ClinicTexts.supportedLocales
/// property.
abstract class ClinicTexts {
  ClinicTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClinicTexts of(BuildContext context) {
    return Localizations.of<ClinicTexts>(context, ClinicTexts)!;
  }

  static const LocalizationsDelegate<ClinicTexts> delegate = _ClinicTextsDelegate();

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

  /// No description provided for @amountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get amountMissing;

  /// A message to a patient who owes. The number is that of the visits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Hello {name}, a reminder from {clinic}: {amount} is still to pay for your visit of {date}. Thank you.} other{Hello {name}, a reminder from {clinic}: {amount} is still to pay for {count} visits since {date}. Thank you.}}'**
  String askDues(int count, String name, String clinic, String amount, String date);

  /// A message to a patient.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder from {clinic}: your next visit is on {date}. Thank you.'**
  String askNext(String name, String clinic, String date);

  /// In place of a choice of cash books.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get cashBookNone;

  /// Beside an amount, above an amount, and the head of a column: the fees less the discount.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get charged;

  /// A title, and a line of a menu: the cash is counted.
  ///
  /// In en, this message translates to:
  /// **'Close the day'**
  String get close;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'All collected'**
  String get closeAll;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Cash collected'**
  String get closeCash;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Less costs paid from the cash'**
  String get closeCosts;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Counted in the drawer (optional)'**
  String get closeCounted;

  /// Under the amount counted in the drawer.
  ///
  /// In en, this message translates to:
  /// **'Count the cash to check it.'**
  String get closeCountedHelp;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Less paid to doctors from the cash'**
  String get closeDoctors;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Cash in the drawer'**
  String get closeDrawer;

  /// Under the amount counted in the drawer.
  ///
  /// In en, this message translates to:
  /// **'It matches.'**
  String get closeMatches;

  /// Under the amount counted in the drawer.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than it should be.'**
  String closeMore(String amount);

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Nothing collected'**
  String get closeNothing;

  /// Under the cash of a day. Both are amounts.
  ///
  /// In en, this message translates to:
  /// **'Owed for this day\'s visits: {owed}. Discounts given: {discounts}.'**
  String closeOwed(String owed, String discounts);

  /// Under the amount counted in the drawer: that much is missing.
  ///
  /// In en, this message translates to:
  /// **'{amount} short.'**
  String closeShort(String amount);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Close the day: {amount} in cash'**
  String closeWith(String amount);

  /// A service a new clinic starts with, and a choice: the service filled in on every new visit.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get consultation;

  /// In place of a name that was left empty: what money was spent on.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// A button, and a title.
  ///
  /// In en, this message translates to:
  /// **'Add a cost'**
  String get costAdd;

  /// Under the question "Delete this cost?".
  ///
  /// In en, this message translates to:
  /// **'{what}, {amount} on {date}.'**
  String costDeleteText(String what, String amount, String date);

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Delete this cost?'**
  String get costDeleteTitle;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Edit cost'**
  String get costEdit;

  /// Under a cost that is changed, in place of the tick Also record as Cash Out: somebody else wrote its line in a cash book that is not shared with this person.
  ///
  /// In en, this message translates to:
  /// **'Already a Cash Out line in a cash book that is not on this device. That line stays as it is.'**
  String get costLineElsewhere;

  /// A cost of the clinic: electricity.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get costPower;

  /// A cost of the clinic, and an example in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get costRent;

  /// A title, a line of a menu, and beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get costs;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Collected from patients'**
  String get costsCollected;

  /// A heading above a list, and how many they are.
  ///
  /// In en, this message translates to:
  /// **'Costs  {count}'**
  String costsCount(int count);

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid to doctors'**
  String get costsDoctors;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Left for the clinic'**
  String get costsLeft;

  /// A heading. The period is written like "December 2026".
  ///
  /// In en, this message translates to:
  /// **'No costs in {period}'**
  String costsNone(String period);

  /// Beside an amount: more went out than came in.
  ///
  /// In en, this message translates to:
  /// **'Short by'**
  String get costsShort;

  /// A cost of the clinic: wages.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get costStaff;

  /// A cost of the clinic: bandages, medicine and the like.
  ///
  /// In en, this message translates to:
  /// **'Supplies'**
  String get costSupplies;

  /// The label of a field: what money was spent on.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get costWhat;

  /// No description provided for @costWhatMissing.
  ///
  /// In en, this message translates to:
  /// **'Say what it was for'**
  String get costWhatMissing;

  /// The head of a column, and the label of the day of a visit.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// Shown when the mouse rests on an arrow.
  ///
  /// In en, this message translates to:
  /// **'Day after'**
  String get dayAfter;

  /// Shown when the mouse rests on an arrow.
  ///
  /// In en, this message translates to:
  /// **'Day before'**
  String get dayBefore;

  /// Under the day.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a day'**
  String get dayChoose;

  /// A title, and a line of a menu.
  ///
  /// In en, this message translates to:
  /// **'Clinic details'**
  String get details;

  /// The label of a number: for how many days a patient who comes again pays the follow up fee.
  ///
  /// In en, this message translates to:
  /// **'Follow up days'**
  String get detailsDays;

  /// No description provided for @detailsDaysHelp.
  ///
  /// In en, this message translates to:
  /// **'A patient seen again within these days is offered the follow up fee. 0 for never.'**
  String get detailsDaysHelp;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Clinic name'**
  String get detailsName;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Discounts'**
  String get discounts;

  /// The head of a column, and in place of a name that is not known.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get doctor;

  /// A button, and a title.
  ///
  /// In en, this message translates to:
  /// **'Add a doctor'**
  String get doctorAdd;

  /// About a doctor who was paid more than they earned.
  ///
  /// In en, this message translates to:
  /// **'Paid ahead by {amount}'**
  String doctorAhead(String amount);

  /// Under an amount: what the patients of a doctor were charged.
  ///
  /// In en, this message translates to:
  /// **'charged'**
  String get doctorCharged;

  /// A switch: the doctor has left the clinic.
  ///
  /// In en, this message translates to:
  /// **'No longer here'**
  String get doctorGone;

  /// Under the switch "No longer here".
  ///
  /// In en, this message translates to:
  /// **'Not offered for new visits. Their visits and share stay.'**
  String get doctorGoneText;

  /// In place of a name in "500 paid to the doctor on 5 Jan".
  ///
  /// In en, this message translates to:
  /// **'the doctor'**
  String get doctorInside;

  /// A doctor who no longer works here.
  ///
  /// In en, this message translates to:
  /// **'{name} (left)'**
  String doctorLeft(String name);

  /// An example, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Dr Ayesha Khan'**
  String get doctorNameHint;

  /// No description provided for @doctorNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the doctor\'s name'**
  String get doctorNameMissing;

  /// About a doctor.
  ///
  /// In en, this message translates to:
  /// **'Owed to them now: {amount}'**
  String doctorOwed(String amount);

  /// About a doctor.
  ///
  /// In en, this message translates to:
  /// **'Nothing owed to them'**
  String get doctorOwedNothing;

  /// Under an amount: what a doctor was paid.
  ///
  /// In en, this message translates to:
  /// **'paid to them'**
  String get doctorPaid;

  /// Under the number of patients of a doctor.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{patients}}'**
  String doctorPatients(int count);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Pay doctor'**
  String get doctorPay;

  /// Under the question whether to remove a doctor.
  ///
  /// In en, this message translates to:
  /// **'They are no longer offered for a visit.'**
  String get doctorRemoveText;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get doctors;

  /// A title, and a line of a menu.
  ///
  /// In en, this message translates to:
  /// **'Doctors and shares'**
  String get doctorsAndShares;

  /// Under an amount: what a doctor earned.
  ///
  /// In en, this message translates to:
  /// **'their share'**
  String get doctorShare;

  /// No description provided for @doctorShareNew.
  ///
  /// In en, this message translates to:
  /// **'A new share counts for visits from now on. Visits already taken keep the share they were taken with.'**
  String get doctorShareNew;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'No doctors yet'**
  String get doctorsNone;

  /// No description provided for @doctorsNoneText.
  ///
  /// In en, this message translates to:
  /// **'Add each doctor who sees patients, with their share.'**
  String get doctorsNoneText;

  /// A heading. The period is written like "December 2026".
  ///
  /// In en, this message translates to:
  /// **'Paid to doctors in {period}'**
  String doctorsPaidIn(String period);

  /// A heading above the share of a doctor.
  ///
  /// In en, this message translates to:
  /// **'Their share'**
  String get doctorTheirShare;

  /// A heading: patients who were told to come again on this day, and how many they are.
  ///
  /// In en, this message translates to:
  /// **'Due back this day  {count}'**
  String dueBack(int count);

  /// A patient who was told to come again.
  ///
  /// In en, this message translates to:
  /// **'{patient}, to see {doctor}'**
  String dueBackLine(String patient, String doctor);

  /// A heading: patients who were told to come again today, and how many they are.
  ///
  /// In en, this message translates to:
  /// **'Due back today  {count}'**
  String dueBackToday(int count);

  /// A line of the page Today.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Due back tomorrow: {patient}, to see {doctor}} other{Due back in {days} days: {patient}, to see {doctor}}}'**
  String dueNextIn(int days, String patient, String doctor);

  /// A notice on the phone.
  ///
  /// In en, this message translates to:
  /// **'Due back today: {patient}, to see {doctor}'**
  String dueNotice(String patient, String doctor);

  /// A title. The name of a doctor or of a service.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editNamed(String name);

  /// The label of an amount: what one service costs.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get fee;

  /// Beside an amount and above an amount: what the services cost before a discount.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get fees;

  /// A service a new clinic starts with, and a choice: the service filled in for a patient who comes again within a few days.
  ///
  /// In en, this message translates to:
  /// **'Follow up'**
  String get followUp;

  /// In a line about money that was paid: it came out of the cash drawer.
  ///
  /// In en, this message translates to:
  /// **'from the cash'**
  String get fromCash;

  /// No description provided for @guideConsultation.
  ///
  /// In en, this message translates to:
  /// **'Type the fee of a consultation. The other fees can wait.'**
  String get guideConsultation;

  /// No description provided for @guideDay.
  ///
  /// In en, this message translates to:
  /// **'The day at a glance: the patients, the fees taken and what is still owed.'**
  String get guideDay;

  /// No description provided for @guideDoctor.
  ///
  /// In en, this message translates to:
  /// **'Type the name of the doctor who sees the patients.'**
  String get guideDoctor;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to start your clinic.'**
  String get guideSave;

  /// No description provided for @guideSetup.
  ///
  /// In en, this message translates to:
  /// **'Press here to set up your clinic.'**
  String get guideSetup;

  /// No description provided for @guideVisit.
  ///
  /// In en, this message translates to:
  /// **'When a patient comes, press here. They get the next token.'**
  String get guideVisit;

  /// A choice: the patients of every doctor, and how many they are.
  ///
  /// In en, this message translates to:
  /// **'All  {count}'**
  String homeAll(int count);

  /// Above an amount: what every patient still owes, from any day.
  ///
  /// In en, this message translates to:
  /// **'All dues'**
  String get homeAllDues;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Charged today'**
  String get homeChargedToday;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'collected'**
  String get homeCollected;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'discounts'**
  String get homeDiscounts;

  /// A title, before the clinic is set up.
  ///
  /// In en, this message translates to:
  /// **'Run your clinic'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add your doctors and their share, and your services with their fees. Then take each patient with a token, collect fees, and see what each doctor is owed.'**
  String get homeEmptyText;

  /// No description provided for @homeNobody.
  ///
  /// In en, this message translates to:
  /// **'No patient on this day.'**
  String get homeNobody;

  /// No description provided for @homeNobodyToday.
  ///
  /// In en, this message translates to:
  /// **'No patient yet today.'**
  String get homeNobodyToday;

  /// A heading above an empty list.
  ///
  /// In en, this message translates to:
  /// **'No patients'**
  String get homeNoPatients;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'No visit chosen'**
  String get homeNoVisit;

  /// No description provided for @homeNoVisitText.
  ///
  /// In en, this message translates to:
  /// **'Choose a token to see the visit and the patient\'s earlier visits.'**
  String get homeNoVisitText;

  /// Under the number of patients of the day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{patient} other{patients}}'**
  String homePatients(int count);

  /// Shown when the mouse rests on a button. Ctrl+I are keys and stay.
  ///
  /// In en, this message translates to:
  /// **'Record money received (Ctrl+I)'**
  String get homeReceiveHelp;

  /// A heading above the patients of a day.
  ///
  /// In en, this message translates to:
  /// **'Tokens  {count}'**
  String homeTokens(int count);

  /// A heading above the patients of a day. The second number is those the doctor has not seen yet.
  ///
  /// In en, this message translates to:
  /// **'Tokens  {count}, {waiting} waiting'**
  String homeTokensWaiting(int count, int waiting);

  /// Shown when the mouse rests on a button. Ctrl+N are keys and stay.
  ///
  /// In en, this message translates to:
  /// **'Take a patient (Ctrl+N)'**
  String get homeVisitHelp;

  /// A heading, a button, and the title of a calendar.
  ///
  /// In en, this message translates to:
  /// **'Next visit'**
  String get next;

  /// A choice: the patient comes again after this time.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get nextMonth;

  /// When the patient is to come again.
  ///
  /// In en, this message translates to:
  /// **'Next visit {date}'**
  String nextOn(String date);

  /// A button: opens a calendar.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get nextPick;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Remind about the next visit'**
  String get nextRemind;

  /// Under the day of the next visit.
  ///
  /// In en, this message translates to:
  /// **'You are reminded on that day: {date}.'**
  String nextReminded(String date);

  /// The subject of an email to a patient.
  ///
  /// In en, this message translates to:
  /// **'Your next visit'**
  String get nextSubject;

  /// A choice: the patient comes again after this time.
  ///
  /// In en, this message translates to:
  /// **'3 days'**
  String get nextThreeDays;

  /// A choice: the patient comes again after this time.
  ///
  /// In en, this message translates to:
  /// **'2 weeks'**
  String get nextTwoWeeks;

  /// A choice: the patient comes again after this time.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get nextWeek;

  /// A choice: the patient is not told to come again. In a report: no service was given.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// The note of a line in a cash book: a cost of the clinic, such as "Electricity".
  ///
  /// In en, this message translates to:
  /// **'Clinic: {what}'**
  String noteCost(String what);

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// A note written in a cash book when a patient pays.
  ///
  /// In en, this message translates to:
  /// **'Clinic: {patient}'**
  String notePayment(String patient);

  /// A note written in a cash book when a patient pays, with what was typed about the payment.
  ///
  /// In en, this message translates to:
  /// **'Clinic: {patient}, {note}'**
  String notePaymentWith(String patient, String note);

  /// The note of a line in a cash book: a doctor was paid their share.
  ///
  /// In en, this message translates to:
  /// **'Clinic: paid to {doctor}'**
  String notePayout(String doctor);

  /// The note of a line in a cash book: a doctor was paid their share, and what was written.
  ///
  /// In en, this message translates to:
  /// **'Clinic: paid to {doctor}, {note}'**
  String notePayoutWith(String doctor, String note);

  /// A note written in a cash book when a patient pays at a visit.
  ///
  /// In en, this message translates to:
  /// **'Clinic: {patient}, {doctor}'**
  String noteVisit(String patient, String doctor);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Not here'**
  String get notHere;

  /// Beside an amount, above an amount, and the head of a column: what patients still have to pay.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get owed;

  /// Under what a visit charged.
  ///
  /// In en, this message translates to:
  /// **'{amount} owed'**
  String owedAmount(String amount);

  /// Under an amount: what patients still have to pay.
  ///
  /// In en, this message translates to:
  /// **'owed'**
  String get owedInside;

  /// In place of a list, and a short notice.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes anything.'**
  String get owedNobody;

  /// A title, and a line of a menu.
  ///
  /// In en, this message translates to:
  /// **'Patients who owe'**
  String get owing;

  /// About a patient.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount} in all, since {date}.'**
  String owingInAll(String amount, String date);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes'**
  String get owingNone;

  /// No description provided for @owingNoneText.
  ///
  /// In en, this message translates to:
  /// **'Every visit is paid for.'**
  String get owingNoneText;

  /// In a line about a patient who owes.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String owingSince(String date);

  /// Above a list of patients.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 patient owes {amount}. The longest owing first.} other{{count} patients owe {amount}. The longest owing first.}}'**
  String owingSum(int count, String amount);

  /// Beside an amount: what the patient has paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// Above the ways to pay, such as Cash.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paidBy;

  /// A switch.
  ///
  /// In en, this message translates to:
  /// **'Paid from the cash drawer'**
  String get paidFromCash;

  /// Under the switch "Paid from the cash drawer".
  ///
  /// In en, this message translates to:
  /// **'Taken off the cash when the day is closed.'**
  String get paidFromCashText;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get paidOn;

  /// A heading, the head of a column, a button that opens the name and the phone, and in place of a name that is not known.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get patient;

  /// The head of a column, and above a number.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get patients;

  /// After the day, when it is closed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 patient} other{{count} patients}}'**
  String patientsCount(int count);

  /// A button: money given to a doctor.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get pay;

  /// Under the amount paid to a doctor.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than owed: it counts ahead.'**
  String payAhead(String amount);

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get payAmount;

  /// No description provided for @payAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount paid'**
  String get payAmountMissing;

  /// About a visit: nothing is charged.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get payFree;

  /// Under an amount: nothing is charged for this visit.
  ///
  /// In en, this message translates to:
  /// **'free'**
  String get payFreeInside;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// An example, shown in an empty field for a note.
  ///
  /// In en, this message translates to:
  /// **'For the first half of the month'**
  String get payNoteHint;

  /// About a visit whose fees come to nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing charged'**
  String get payNothing;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'nothing charged'**
  String get payNothingInside;

  /// About a doctor.
  ///
  /// In en, this message translates to:
  /// **'Nothing is owed to them now.'**
  String get payOwedNothing;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get payPaidInside;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'part paid'**
  String get payPartInside;

  /// Under the question "Take back this payment?". The name of a doctor.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid to {name} on {date}. What is owed to them goes up again.'**
  String payTakeText(String amount, String name, String date);

  /// A title: money given to a doctor.
  ///
  /// In en, this message translates to:
  /// **'Pay {name}'**
  String payTitle(String name);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// On a receipt: the patient.
  ///
  /// In en, this message translates to:
  /// **'{name}, age {age}'**
  String receiptAge(String name, String age);

  /// On a receipt, in "500 for earlier visits": what is still owed for.
  ///
  /// In en, this message translates to:
  /// **'earlier visits'**
  String get receiptEarlier;

  /// Under a receipt. "Cash In" is the button cashIn of the shared texts; the book is a cash book.
  ///
  /// In en, this message translates to:
  /// **'Also a Cash In line in {book}.'**
  String receiptInBook(String book);

  /// Under a receipt. "Cash In" is the button cashIn of the shared texts; the book is a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash In line was deleted in {book}.'**
  String receiptInBookGone(String book);

  /// A line of a receipt, such as "Visit of 5 Jan, Consultation, Injection".
  ///
  /// In en, this message translates to:
  /// **'Visit of {date}, {services}'**
  String receiptLine(String date, String services);

  /// On a receipt: how it was paid, such as "Cash", and when the patient is to come again.
  ///
  /// In en, this message translates to:
  /// **'{methods}. Next visit {date}'**
  String receiptMethodsNext(String methods, String date);

  /// On a receipt, after "For": what was paid for.
  ///
  /// In en, this message translates to:
  /// **'Visit of {date}'**
  String receiptOfVisit(String date);

  /// The title of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get receiptPayment;

  /// At the top of a payment.
  ///
  /// In en, this message translates to:
  /// **'Received: {amount}'**
  String receiptReceived(String amount);

  /// On a receipt, after "For": the doctor, and when the visit was.
  ///
  /// In en, this message translates to:
  /// **'{doctor}, {date} at {time}'**
  String receiptSeen(String doctor, String date, String time);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment'**
  String get receiptTakeBack;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Payment taken back'**
  String get receiptTaken;

  /// No description provided for @receiptTakenText.
  ///
  /// In en, this message translates to:
  /// **'This payment no longer counts.'**
  String get receiptTakenText;

  /// Under the question "Take back this payment?".
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date} no longer counts, and {name} owes it again.'**
  String receiptTakeText(String amount, String date, String name);

  /// Under the question "Take back this payment?". "Cash In" is the button cashIn of the shared texts; the book is a cash book.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date} no longer counts, and {name} owes it again. Its Cash In line in {book} goes too.'**
  String receiptTakeTextLine(String amount, String date, String name, String book);

  /// The title of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Visit receipt'**
  String get receiptVisit;

  /// A button, and a title.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get receive;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get receiveAmount;

  /// Under an empty amount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount received'**
  String get receiveAmountMissing;

  /// Above the patients who owe: who pays.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get receiveFrom;

  /// No description provided for @receiveNobody.
  ///
  /// In en, this message translates to:
  /// **'No patient owes anything.'**
  String get receiveNobody;

  /// An example, shown in an empty field for a note.
  ///
  /// In en, this message translates to:
  /// **'A reference'**
  String get receiveNoteHint;

  /// Above the visits that a payment pays.
  ///
  /// In en, this message translates to:
  /// **'Oldest visit first'**
  String get receiveOldest;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get receiveOn;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'More than {name} owes: at most {amount}'**
  String receiveOver(String name, String amount);

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Owes {amount} for 1 visit since {date}} other{Owes {amount} for {count} visits since {date}}}'**
  String receiveOwes(int count, String amount, String date);

  /// A visit that a payment pays only a part of.
  ///
  /// In en, this message translates to:
  /// **'{date}, {doctor} (part)'**
  String receivePart(String date, String doctor);

  /// In an empty field for a search.
  ///
  /// In en, this message translates to:
  /// **'Find by name or phone'**
  String get receiveSearch;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Still owed after this'**
  String get receiveStill;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'This doctor is no longer here.'**
  String get refuseDoctorGone;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A doctor needs a name.'**
  String get refuseDoctorName;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'This doctor has visits or payments, so they stay. Mark them as no longer here instead.'**
  String get refuseDoctorUsed;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A visit needs a patient.'**
  String get refuseNoPatient;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A visit needs at least one service.'**
  String get refuseNoService;

  /// A short notice: too much was typed as paid.
  ///
  /// In en, this message translates to:
  /// **'More than the visit charges.'**
  String get refuseOver;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Money was paid on this visit. Take the payment back first.'**
  String get refusePaid;

  /// A short notice. Both are amounts.
  ///
  /// In en, this message translates to:
  /// **'{paid} is paid on this visit, more than the {charged} it would charge. Take a payment back first.'**
  String refusePaidMore(String paid, String charged);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Nothing to receive. Check the amount and try again.'**
  String get refuseReceiveNothing;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'More than the patient owes. Check the amount and try again.'**
  String get refuseReceiveOver;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A share is at most 100%.'**
  String get refuseShare;

  /// A question. The name of a doctor or of a service.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeTitle(String name);

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Owed to doctors now'**
  String get reportDoctorsOwed;

  /// Above an amount: what all doctors earned.
  ///
  /// In en, this message translates to:
  /// **'Doctors\' share'**
  String get reportDoctorsShare;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Services given'**
  String get reportGiven;

  /// Above the name of a service.
  ///
  /// In en, this message translates to:
  /// **'Most given'**
  String get reportMostGiven;

  /// In place of a table.
  ///
  /// In en, this message translates to:
  /// **'No doctors yet.'**
  String get reportNoDoctors;

  /// In place of a table. The period is written like "December 2026".
  ///
  /// In en, this message translates to:
  /// **'No services given in {period}.'**
  String reportNoServices(String period);

  /// In place of a table. The period is written like "December 2026".
  ///
  /// In en, this message translates to:
  /// **'No visits in {period}.'**
  String reportNoVisits(String period);

  /// The head of a column: what a doctor is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'Owed to them now'**
  String get reportOwedThem;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Patients owing'**
  String get reportOwing;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Owing over 30 days'**
  String get reportOwingLong;

  /// The head of a column: what a doctor was paid.
  ///
  /// In en, this message translates to:
  /// **'Paid to them'**
  String get reportPaidThem;

  /// The head of a column: what a doctor earned.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get reportShare;

  /// The head of a column: how the share of a doctor is worked out.
  ///
  /// In en, this message translates to:
  /// **'Share rule'**
  String get reportShareRule;

  /// The head of a column: the day of the oldest visit that is not paid.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get reportSince;

  /// The head of a column: how often a service was given.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get reportTimes;

  /// A mark on a visit: the doctor has seen the patient.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get seen;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Mark seen'**
  String get seenMark;

  /// Shown when the mouse rests on a tick.
  ///
  /// In en, this message translates to:
  /// **'Seen. Tap to mark waiting'**
  String get seenTap;

  /// A button: the patient was marked as seen by mistake.
  ///
  /// In en, this message translates to:
  /// **'Back to waiting'**
  String get seenUndo;

  /// The label of a field, the head of a column, and in place of a name that is not known: what a patient is charged for.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get service;

  /// A button, and a title.
  ///
  /// In en, this message translates to:
  /// **'Add a service'**
  String get serviceAdd;

  /// Under the fee of a service.
  ///
  /// In en, this message translates to:
  /// **'It can be changed on each visit'**
  String get serviceFeeHelp;

  /// Examples, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Consultation, dressing, ECG'**
  String get serviceNameHint;

  /// Under an empty name of a service.
  ///
  /// In en, this message translates to:
  /// **'Enter its name'**
  String get serviceNameMissing;

  /// In place of the services of a visit that has none.
  ///
  /// In en, this message translates to:
  /// **'No service'**
  String get serviceNone;

  /// A service of a visit: the doctor gets no part of its fee.
  ///
  /// In en, this message translates to:
  /// **'{service} (no share)'**
  String serviceNoShare(String service);

  /// In a line about a service.
  ///
  /// In en, this message translates to:
  /// **'no doctor\'s share'**
  String get serviceNotShared;

  /// Above a choice: when a service is filled in on a visit.
  ///
  /// In en, this message translates to:
  /// **'Offered'**
  String get serviceOffered;

  /// No description provided for @serviceOfferedText.
  ///
  /// In en, this message translates to:
  /// **'The consultation is filled in on every new visit, and the follow up in its place for a patient seen within the follow up days.'**
  String get serviceOfferedText;

  /// In a line about a service that is no longer offered.
  ///
  /// In en, this message translates to:
  /// **'removed'**
  String get serviceRemoved;

  /// Under the question whether to remove a service.
  ///
  /// In en, this message translates to:
  /// **'It is no longer offered. Earlier visits keep it with its fee.'**
  String get serviceRemoveText;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get services;

  /// A title, a heading, and a line of a menu.
  ///
  /// In en, this message translates to:
  /// **'Services and fees'**
  String get servicesAndFees;

  /// A switch: the doctor gets a part of the fee of this service.
  ///
  /// In en, this message translates to:
  /// **'The doctor\'s share applies'**
  String get serviceShare;

  /// In a line about a service.
  ///
  /// In en, this message translates to:
  /// **'doctor\'s share applies'**
  String get serviceShared;

  /// Under the switch "The doctor's share applies".
  ///
  /// In en, this message translates to:
  /// **'Off for a test or supplies the clinic keeps whole'**
  String get serviceShareText;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'No services'**
  String get servicesNone;

  /// No description provided for @servicesNoneText.
  ///
  /// In en, this message translates to:
  /// **'Add each service you charge for, with its fee.'**
  String get servicesNoneText;

  /// A choice: the service is not filled in by itself.
  ///
  /// In en, this message translates to:
  /// **'When chosen'**
  String get serviceWhenChosen;

  /// A button, and a title.
  ///
  /// In en, this message translates to:
  /// **'Set up the clinic'**
  String get setUp;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'The clinic'**
  String get setUpClinic;

  /// Under the heading "The clinic".
  ///
  /// In en, this message translates to:
  /// **'Printed at the top of every receipt.'**
  String get setUpClinicText;

  /// No description provided for @setUpDoctorMissing.
  ///
  /// In en, this message translates to:
  /// **'Add at least one doctor'**
  String get setUpDoctorMissing;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s name'**
  String get setUpDoctorName;

  /// Under the heading "Doctors".
  ///
  /// In en, this message translates to:
  /// **'How each doctor\'s share is worked out. The owner usually takes no share.'**
  String get setUpDoctorsText;

  /// No description provided for @setUpKeeps.
  ///
  /// In en, this message translates to:
  /// **'This account keeps money only: patients\' names, phone numbers, ages and visits. It has no place for a diagnosis, a prescription or a test result.'**
  String get setUpKeeps;

  /// Under the heading "Services and fees".
  ///
  /// In en, this message translates to:
  /// **'Change the names and fees, or clear a name to leave it out. More can be added later.'**
  String get setUpServicesText;

  /// A button: the clinic is set up.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get setUpStart;

  /// A choice: the doctor gets a fixed amount for each patient.
  ///
  /// In en, this message translates to:
  /// **'Per patient'**
  String get shareFixed;

  /// Under the label "Amount per patient".
  ///
  /// In en, this message translates to:
  /// **'For each patient charged anything, never more than was charged.'**
  String get shareFixedHelp;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount per patient'**
  String get shareFixedLabel;

  /// Under the name of a doctor: what they get.
  ///
  /// In en, this message translates to:
  /// **'{amount} a patient'**
  String shareIsFixed(String amount);

  /// Under the name of a doctor: what they get.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of what is charged'**
  String shareIsPercent(String percent);

  /// No description provided for @shareMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the share'**
  String get shareMissing;

  /// A choice, and under the name of a doctor: the clinic keeps all of the fees.
  ///
  /// In en, this message translates to:
  /// **'No share'**
  String get shareNone;

  /// Beside an amount. The rule is written like "40% of what is charged".
  ///
  /// In en, this message translates to:
  /// **'{doctor}\'s share, {rule}'**
  String shareOfDoctor(String doctor, String rule);

  /// A choice: the doctor gets a percent of the fees.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get sharePercent;

  /// Under the label "Percent of the fees".
  ///
  /// In en, this message translates to:
  /// **'Of what each patient is charged after the discount, on the services the share applies to.'**
  String get sharePercentHelp;

  /// The label of a number.
  ///
  /// In en, this message translates to:
  /// **'Percent of the fees'**
  String get sharePercentLabel;

  /// Under a percent that is too high.
  ///
  /// In en, this message translates to:
  /// **'At most 100%'**
  String get shareTooMuch;

  /// A service a new clinic starts with: a wound is dressed.
  ///
  /// In en, this message translates to:
  /// **'Dressing'**
  String get starterDressing;

  /// A service a new clinic starts with.
  ///
  /// In en, this message translates to:
  /// **'Injection'**
  String get starterInjection;

  /// The name of the first doctor of a new clinic, until the person types another.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get starterMe;

  /// A service a new clinic starts with: a blood test and the like.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get starterTest;

  /// A button: the payment did not happen.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get takeBack;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment?'**
  String get takeBackTitle;

  /// The number a patient gets for the day, from 1.
  ///
  /// In en, this message translates to:
  /// **'Token {number}'**
  String token(int number);

  /// Very small, above the number.
  ///
  /// In en, this message translates to:
  /// **'TOKEN'**
  String get tokenBadge;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get visit;

  /// In a line about a patient.
  ///
  /// In en, this message translates to:
  /// **'Age {age}'**
  String visitAge(String age);

  /// The label of a number.
  ///
  /// In en, this message translates to:
  /// **'Age (optional)'**
  String get visitAgeOptional;

  /// When a visit was.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String visitAt(String date, String time);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Delete visit'**
  String get visitDelete;

  /// Under the question "Delete this visit?".
  ///
  /// In en, this message translates to:
  /// **'{name}, Token {number} on {date}. The tokens after it move up by one.'**
  String visitDeleteText(String name, int number, String date);

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Delete this visit?'**
  String get visitDeleteTitle;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Discount (optional)'**
  String get visitDiscountOptional;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Doctor and time'**
  String get visitDoctorAndTime;

  /// No description provided for @visitDoctorFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a doctor first'**
  String get visitDoctorFirst;

  /// No description provided for @visitDoctorMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose the doctor'**
  String get visitDoctorMissing;

  /// A heading above a list, and how many they are.
  ///
  /// In en, this message translates to:
  /// **'Earlier visits  {count}'**
  String visitEarlier(int count);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Edit visit'**
  String get visitEdit;

  /// A heading: the patient has not been here before.
  ///
  /// In en, this message translates to:
  /// **'First visit'**
  String get visitFirst;

  /// After "Last seen 5 Jan by Dr Ayesha.".
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{Within {days} days, so the follow up fee is offered.}}'**
  String visitFollowUp(int days);

  /// A button: takes the lower fee in place of the full one.
  ///
  /// In en, this message translates to:
  /// **'Follow up fee'**
  String get visitFollowUpFee;

  /// A switch, beside an amount, and in place of the services of a visit.
  ///
  /// In en, this message translates to:
  /// **'Free visit'**
  String get visitFree;

  /// Under the switch "Free visit".
  ///
  /// In en, this message translates to:
  /// **'Counts as a patient, charges nothing and gives no share'**
  String get visitFreeText;

  /// A button: takes the fee of a consultation in place of the follow up fee.
  ///
  /// In en, this message translates to:
  /// **'Full fee'**
  String get visitFullFee;

  /// No description provided for @visitGone.
  ///
  /// In en, this message translates to:
  /// **'This visit is no longer here.'**
  String get visitGone;

  /// No description provided for @visitKeeps.
  ///
  /// In en, this message translates to:
  /// **'A visit keeps money only: no diagnosis, prescription or test result is written here.'**
  String get visitKeeps;

  /// A notice about a patient who has been here before.
  ///
  /// In en, this message translates to:
  /// **'Last seen {date} by {doctor}.'**
  String visitLast(String date, String doctor);

  /// A notice about a patient who has been here before.
  ///
  /// In en, this message translates to:
  /// **'Last seen {date} by {doctor}, still owes {amount}.'**
  String visitLastOwes(String date, String doctor, String amount);

  /// A button, and a title.
  ///
  /// In en, this message translates to:
  /// **'New visit'**
  String get visitNew;

  /// A notice.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} more than charged. It was probably changed after a payment; check it, or take a payment back.'**
  String visitOverpaid(String amount);

  /// A button: the patient pays the whole amount now.
  ///
  /// In en, this message translates to:
  /// **'All of it'**
  String get visitPaidAll;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid before'**
  String get visitPaidBefore;

  /// A button: the patient pays nothing now.
  ///
  /// In en, this message translates to:
  /// **'Pays later'**
  String get visitPaidLater;

  /// A heading, the label of an amount, and beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get visitPaidNow;

  /// Under the amount paid now.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty if the patient pays later: it is kept as owed.'**
  String get visitPaidNowHelp;

  /// Under the amount paid now.
  ///
  /// In en, this message translates to:
  /// **'More than the visit charges: at most {amount}'**
  String visitPaidOver(String amount);

  /// About a payment that paid for other visits too.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{with {count} more visits}}'**
  String visitPaidWith(int count);

  /// No description provided for @visitPatientMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the patient\'s name'**
  String get visitPatientMissing;

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visits;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save visit'**
  String get visitSave;

  /// In a line about a patient who owes, and on a receipt.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 visit} other{{count} visits}}'**
  String visitsCount(int count);

  /// No description provided for @visitServicesMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one service'**
  String get visitServicesMissing;

  /// No description provided for @visitTokenHelp.
  ///
  /// In en, this message translates to:
  /// **'The token comes from the order of the day\'s patients for this doctor.'**
  String get visitTokenHelp;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Reason for the discount'**
  String get visitWhyDiscount;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Why it is free'**
  String get visitWhyFree;

  /// Examples, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Staff, family, poor patient'**
  String get visitWhyHint;

  /// A mark on a visit: the doctor has not seen the patient yet.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waiting;
}

class _ClinicTextsDelegate extends LocalizationsDelegate<ClinicTexts> {
  const _ClinicTextsDelegate();

  @override
  Future<ClinicTexts> load(Locale locale) {
    return SynchronousFuture<ClinicTexts>(lookupClinicTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClinicTextsDelegate old) => false;
}

ClinicTexts lookupClinicTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return ClinicTextsEn();
  }

  throw FlutterError(
    'ClinicTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
