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

  /// No description provided for @addDoctor.
  ///
  /// In en, this message translates to:
  /// **'Add a doctor'**
  String get addDoctor;

  /// No description provided for @addService.
  ///
  /// In en, this message translates to:
  /// **'Add a service'**
  String get addService;

  /// No description provided for @amountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get amountMissing;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get amountReceived;

  /// A message to a patient.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Hello {name}, a reminder from {clinic}: {amount} is still to pay for your visit of {date}. Thank you.} other{Hello {name}, a reminder from {clinic}: {amount} is still to pay for {count} visits since {date}. Thank you.}}'**
  String askDues(int count, String name, String clinic, String amount, String date);

  /// A message to a patient.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder from {clinic}: your next visit is on {day}. Thank you.'**
  String askNext(String name, String clinic, String day);

  /// In place of a choice of cash books.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get cashBookNone;

  /// The note of a line in a cash book. The value is the name of a patient.
  ///
  /// In en, this message translates to:
  /// **'Clinic: {name}'**
  String cashNote(String name);

  /// The note of a line in a cash book: a patient, and then the doctor or what the person typed.
  ///
  /// In en, this message translates to:
  /// **'Clinic: {name}, {what}'**
  String cashNoteWith(String name, String what);

  /// Beside an amount, and the head of a column: what patients were asked to pay, after a discount.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get charged;

  /// Beside an amount: every way to pay together.
  ///
  /// In en, this message translates to:
  /// **'All collected'**
  String get closeAll;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Cash collected'**
  String get closeCash;

  /// Beside an amount that is taken off.
  ///
  /// In en, this message translates to:
  /// **'Less costs paid from the cash'**
  String get closeCosts;

  /// The label of an amount: the cash that was counted.
  ///
  /// In en, this message translates to:
  /// **'Counted in the drawer (optional)'**
  String get closeCounted;

  /// No description provided for @closeCountHelp.
  ///
  /// In en, this message translates to:
  /// **'Count the cash to check it.'**
  String get closeCountHelp;

  /// A title and a choice in a menu: the cash of a day is counted.
  ///
  /// In en, this message translates to:
  /// **'Close the day'**
  String get closeDay;

  /// Beside an amount: the cash there should be.
  ///
  /// In en, this message translates to:
  /// **'Cash in the drawer'**
  String get closeDrawer;

  /// The cash that was counted is as it should be.
  ///
  /// In en, this message translates to:
  /// **'It matches.'**
  String get closeMatches;

  /// The cash that was counted is too much.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than it should be.'**
  String closeMore(String amount);

  /// Beside an amount of zero.
  ///
  /// In en, this message translates to:
  /// **'Nothing collected'**
  String get closeNone;

  /// Both values are amounts.
  ///
  /// In en, this message translates to:
  /// **'Owed for this day\'s visits: {owed}. Discounts given: {discounts}.'**
  String closeOwed(String owed, String discounts);

  /// After a date.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 patient} other{{count} patients}}'**
  String closePatients(int count);

  /// Beside an amount that is taken off.
  ///
  /// In en, this message translates to:
  /// **'Less paid to doctors from the cash'**
  String get closePayouts;

  /// The cash that was counted is too little.
  ///
  /// In en, this message translates to:
  /// **'{amount} short.'**
  String closeShort(String amount);

  /// A service of a clinic: the doctor sees the patient.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get consultation;

  /// What the clinic spent money on, when nothing was typed.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @costAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a cost'**
  String get costAdd;

  /// The cost that is about to be deleted.
  ///
  /// In en, this message translates to:
  /// **'{what}, {amount} on {date}.'**
  String costDeleteText(String what, String amount, String date);

  /// No description provided for @costDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this cost?'**
  String get costDeleteTitle;

  /// No description provided for @costEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit cost'**
  String get costEdit;

  /// No description provided for @costMissing.
  ///
  /// In en, this message translates to:
  /// **'Say what it was for'**
  String get costMissing;

  /// A cost that is offered: electricity.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get costPower;

  /// A title and a label: what the clinic spent.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get costs;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Collected from patients'**
  String get costsCollected;

  /// A heading, with how many.
  ///
  /// In en, this message translates to:
  /// **'Costs  {count}'**
  String costsCount(int count);

  /// Beside an amount: what is left after costs and doctors.
  ///
  /// In en, this message translates to:
  /// **'Left for the clinic'**
  String get costsLeft;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'No costs in {period}'**
  String costsNone(String period);

  /// Beside an amount: costs and doctors took more than came in.
  ///
  /// In en, this message translates to:
  /// **'Short by'**
  String get costsShort;

  /// A cost that is offered: the pay of the people who work here.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get costStaff;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid to doctors'**
  String get costsToDoctors;

  /// A cost that is offered: what the clinic uses up.
  ///
  /// In en, this message translates to:
  /// **'Supplies'**
  String get costSupplies;

  /// The label of a field: what the money was spent on.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get costWhat;

  /// Shown when the mouse rests on an arrow: one day forward.
  ///
  /// In en, this message translates to:
  /// **'Day after'**
  String get dayAfter;

  /// Shown when the mouse rests on an arrow: one day back.
  ///
  /// In en, this message translates to:
  /// **'Day before'**
  String get dayBefore;

  /// No description provided for @dayChoose.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a day'**
  String get dayChoose;

  /// The label of a number.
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

  /// Under the heading setupClinic.
  ///
  /// In en, this message translates to:
  /// **'Printed at the top of every receipt.'**
  String get detailsOnReceipt;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic details'**
  String get detailsTitle;

  /// On a receipt and beside an amount: what was taken off.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// The head of a column, and in place of a name that is not known.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get doctor;

  /// A switch: the doctor no longer works here.
  ///
  /// In en, this message translates to:
  /// **'No longer here'**
  String get doctorGone;

  /// No description provided for @doctorGoneText.
  ///
  /// In en, this message translates to:
  /// **'Not offered for new visits. Their visits and share stay.'**
  String get doctorGoneText;

  /// A doctor who no longer works here.
  ///
  /// In en, this message translates to:
  /// **'{name} (left)'**
  String doctorLeft(String name);

  /// No description provided for @doctorMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the doctor\'s name'**
  String get doctorMissing;

  /// An example of the name of a doctor, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Dr Ayesha Khan'**
  String get doctorNameHint;

  /// No description provided for @doctorRemoveText.
  ///
  /// In en, this message translates to:
  /// **'They are no longer offered for a visit.'**
  String get doctorRemoveText;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get doctors;

  /// A doctor was paid more than they earned.
  ///
  /// In en, this message translates to:
  /// **'Paid ahead by {amount}'**
  String doctorsAhead(String amount);

  /// A title and a choice in a menu: a share is the part of the fees a doctor earns.
  ///
  /// In en, this message translates to:
  /// **'Doctors and shares'**
  String get doctorsAndShares;

  /// Under an amount: what the patients of a doctor were charged.
  ///
  /// In en, this message translates to:
  /// **'charged'**
  String get doctorsCharged;

  /// A heading: the part of the fees a doctor earns.
  ///
  /// In en, this message translates to:
  /// **'Their share'**
  String get doctorShare;

  /// No description provided for @doctorShareLater.
  ///
  /// In en, this message translates to:
  /// **'A new share counts for visits from now on. Visits already taken keep the share they were taken with.'**
  String get doctorShareLater;

  /// No description provided for @doctorsNone.
  ///
  /// In en, this message translates to:
  /// **'No doctors yet'**
  String get doctorsNone;

  /// No description provided for @doctorsNoneText.
  ///
  /// In en, this message translates to:
  /// **'Add each doctor who sees patients, with their share.'**
  String get doctorsNoneText;

  /// About a doctor.
  ///
  /// In en, this message translates to:
  /// **'Owed to them now: {amount}'**
  String doctorsOwed(String amount);

  /// About a doctor.
  ///
  /// In en, this message translates to:
  /// **'Nothing owed to them'**
  String get doctorsOwedNothing;

  /// Under an amount: what a doctor was paid.
  ///
  /// In en, this message translates to:
  /// **'paid to them'**
  String get doctorsPaid;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Paid to doctors in {period}'**
  String doctorsPaidIn(String period);

  /// Under a number: the patients of a doctor.
  ///
  /// In en, this message translates to:
  /// **'patients'**
  String get doctorsPatients;

  /// Under an amount: what a doctor earned.
  ///
  /// In en, this message translates to:
  /// **'their share'**
  String get doctorsShare;

  /// A reminder on the phone of the clinic: this patient should come today.
  ///
  /// In en, this message translates to:
  /// **'Due back today: {name}, to see {doctor}'**
  String dueBack(String name, String doctor);

  /// No description provided for @duesNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes'**
  String get duesNone;

  /// No description provided for @duesNoneText.
  ///
  /// In en, this message translates to:
  /// **'Every visit is paid for.'**
  String get duesNoneText;

  /// After how many visits a patient owes for.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String duesSince(String date);

  /// Above a list of patients.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 patient owes {amount}. The longest owing first.} other{{count} patients owe {amount}. The longest owing first.}}'**
  String duesTotal(int count, String amount);

  /// On a patient: how many visits are not paid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 visit} other{{count} visits}}'**
  String duesVisits(int count);

  /// A title, with the name of a doctor or a service.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editTitle(String name);

  /// The label of an amount: what a service costs.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get fee;

  /// Beside an amount: what the services cost in all.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get fees;

  /// A service of a clinic: the patient comes back within a few days.
  ///
  /// In en, this message translates to:
  /// **'Follow up'**
  String get followUp;

  /// The label of a number.
  ///
  /// In en, this message translates to:
  /// **'Age (optional)'**
  String get formAge;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get formDay;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Discount (optional)'**
  String get formDiscount;

  /// No description provided for @formDoctorFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a doctor first'**
  String get formDoctorFirst;

  /// No description provided for @formDoctorMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose the doctor'**
  String get formDoctorMissing;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Doctor and time'**
  String get formDoctorTime;

  /// No description provided for @formEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit visit'**
  String get formEdit;

  /// After when a patient was last seen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Within {count} days, so the follow up fee is offered.}}'**
  String formFollowUp(int count);

  /// A button: the follow up fee in place of the full one.
  ///
  /// In en, this message translates to:
  /// **'Follow up fee'**
  String get formFollowUpFee;

  /// No description provided for @formFreeText.
  ///
  /// In en, this message translates to:
  /// **'Counts as a patient, charges nothing and gives no share'**
  String get formFreeText;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Why it is free'**
  String get formFreeWhy;

  /// A button: the full fee in place of the follow up one.
  ///
  /// In en, this message translates to:
  /// **'Full fee'**
  String get formFullFee;

  /// About the patient who is chosen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {date} by {doctor}.'**
  String formLastSeen(String date, String doctor);

  /// About the patient who is chosen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {date} by {doctor}, still owes {amount}.'**
  String formLastSeenOwes(String date, String doctor, String amount);

  /// No description provided for @formMoneyOnly.
  ///
  /// In en, this message translates to:
  /// **'A visit keeps money only: no diagnosis, prescription or test result is written here.'**
  String get formMoneyOnly;

  /// No description provided for @formNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the patient\'s name'**
  String get formNameMissing;

  /// A choice: the patient comes back after a month.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get formNextMonth;

  /// A choice: the patient does not have to come back.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get formNextNone;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get formNextPick;

  /// Under the day the patient should come back.
  ///
  /// In en, this message translates to:
  /// **'You are reminded that morning: {day}.'**
  String formNextRemind(String day);

  /// A choice: the patient comes back after three days.
  ///
  /// In en, this message translates to:
  /// **'3 days'**
  String get formNextThreeDays;

  /// A choice: the patient comes back after two weeks.
  ///
  /// In en, this message translates to:
  /// **'2 weeks'**
  String get formNextTwoWeeks;

  /// A choice: the patient comes back after a week.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get formNextWeek;

  /// A button: the whole amount is paid now.
  ///
  /// In en, this message translates to:
  /// **'All of it'**
  String get formPaidAll;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid before'**
  String get formPaidBefore;

  /// A button: nothing is paid now.
  ///
  /// In en, this message translates to:
  /// **'Pays later'**
  String get formPaidLater;

  /// A heading, and beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get formPaidNow;

  /// No description provided for @formPaidNowHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty if the patient pays later: it is kept as owed.'**
  String get formPaidNowHelp;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Reason for the discount'**
  String get formReason;

  /// Examples, shown in an empty field: why a visit is free or costs less.
  ///
  /// In en, this message translates to:
  /// **'Staff, family, poor patient'**
  String get formReasonHint;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save visit'**
  String get formSave;

  /// In a list of facts about a service: it is no longer offered.
  ///
  /// In en, this message translates to:
  /// **'removed'**
  String get formServiceRemoved;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get formServices;

  /// No description provided for @formServicesMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one service'**
  String get formServicesMissing;

  /// No description provided for @formToken.
  ///
  /// In en, this message translates to:
  /// **'The token comes from the order of the day\'s patients for this doctor.'**
  String get formToken;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'More than the visit charges: at most {amount}'**
  String formTooMuch(String amount);

  /// A visit that is not charged.
  ///
  /// In en, this message translates to:
  /// **'Free visit'**
  String get freeVisit;

  /// In a list of facts about a payment: it was paid from the cash drawer.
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

  /// A filter: the patients of every doctor, and how many.
  ///
  /// In en, this message translates to:
  /// **'All  {count}'**
  String homeAll(int count);

  /// A heading: patients who should come back on the day that is open.
  ///
  /// In en, this message translates to:
  /// **'Due back this day  {count}'**
  String homeBackDay(int count);

  /// A heading: patients who should come back today.
  ///
  /// In en, this message translates to:
  /// **'Due back today  {count}'**
  String homeBackToday(int count);

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Charged today'**
  String get homeChargedToday;

  /// A button, with the cash in the drawer.
  ///
  /// In en, this message translates to:
  /// **'Close the day: {amount} in cash'**
  String homeCloseDay(String amount);

  /// Under an amount on the card of the day.
  ///
  /// In en, this message translates to:
  /// **'collected'**
  String get homeDayCollected;

  /// Under an amount on the card of the day.
  ///
  /// In en, this message translates to:
  /// **'discounts'**
  String get homeDayDiscounts;

  /// Under an amount on the card of the day.
  ///
  /// In en, this message translates to:
  /// **'owed'**
  String get homeDayOwed;

  /// Under the number of patients on the card of the day. The number itself stands above it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{patient} other{patients}}'**
  String homeDayPatients(int count);

  /// Above an amount: what every patient owes.
  ///
  /// In en, this message translates to:
  /// **'All dues'**
  String get homeDues;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add your doctors and their share, and your services with their fees. Then take each patient with a token, collect fees, and see what each doctor is owed.'**
  String get homeEmptyText;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Run your clinic'**
  String get homeEmptyTitle;

  /// No description provided for @homeNone.
  ///
  /// In en, this message translates to:
  /// **'No patient on this day.'**
  String get homeNone;

  /// A heading, in place of the tokens of a day.
  ///
  /// In en, this message translates to:
  /// **'No patients'**
  String get homeNonePatients;

  /// No description provided for @homeNoneToday.
  ///
  /// In en, this message translates to:
  /// **'No patient yet today.'**
  String get homeNoneToday;

  /// No description provided for @homePickText.
  ///
  /// In en, this message translates to:
  /// **'Choose a token to see the visit and the patient\'s earlier visits.'**
  String get homePickText;

  /// No description provided for @homePickTitle.
  ///
  /// In en, this message translates to:
  /// **'No visit chosen'**
  String get homePickTitle;

  /// Shown when the mouse rests on a button. Ctrl+I are keys and stay.
  ///
  /// In en, this message translates to:
  /// **'Record money received (Ctrl+I)'**
  String get homeReceiveHelp;

  /// A heading: how many patients came on a day.
  ///
  /// In en, this message translates to:
  /// **'Tokens  {count}'**
  String homeTokens(int count);

  /// A heading: how many patients came on a day, and how many were not seen yet.
  ///
  /// In en, this message translates to:
  /// **'Tokens  {count}, {waiting} waiting'**
  String homeTokensWaiting(int count, int waiting);

  /// A patient who should come back.
  ///
  /// In en, this message translates to:
  /// **'{name}, to see {doctor}'**
  String homeToSee(String name, String doctor);

  /// Shown when the mouse rests on a button. Ctrl+N are keys and stay.
  ///
  /// In en, this message translates to:
  /// **'Take a patient (Ctrl+N)'**
  String get homeVisitHelp;

  /// A button on a visit: the doctor has seen the patient.
  ///
  /// In en, this message translates to:
  /// **'Mark seen'**
  String get markSeen;

  /// Shown when the mouse rests on the button of a visit that is seen.
  ///
  /// In en, this message translates to:
  /// **'Seen. Tap to mark waiting'**
  String get markWaiting;

  /// A heading and a button: the day the patient should come back.
  ///
  /// In en, this message translates to:
  /// **'Next visit'**
  String get nextVisit;

  /// No description provided for @nobodyOwes.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes anything.'**
  String get nobodyOwes;

  /// In place of the services of a visit.
  ///
  /// In en, this message translates to:
  /// **'No service'**
  String get noService;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// Beside an amount, and the head of a column: what is not paid yet.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get owed;

  /// On a visit.
  ///
  /// In en, this message translates to:
  /// **'{amount} owed'**
  String owedAmount(String amount);

  /// Above the ways to pay, such as Cash.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paidBy;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get paidOn;

  /// In a list of facts about a visit.
  ///
  /// In en, this message translates to:
  /// **'Age {age}'**
  String paneAge(String age);

  /// When a patient came.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String paneDayTime(String date, String time);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Delete visit'**
  String get paneDelete;

  /// The visit that is about to be deleted.
  ///
  /// In en, this message translates to:
  /// **'{name}, Token {number} on {date}. The tokens after it move up by one.'**
  String paneDeleteText(String name, String number, String date);

  /// No description provided for @paneDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this visit?'**
  String get paneDeleteTitle;

  /// A heading, with how many.
  ///
  /// In en, this message translates to:
  /// **'Earlier visits  {count}'**
  String paneEarlier(int count);

  /// A heading: the patient did not come before.
  ///
  /// In en, this message translates to:
  /// **'First visit'**
  String get paneFirst;

  /// A service the doctor earns nothing on.
  ///
  /// In en, this message translates to:
  /// **'{service} (no share)'**
  String paneLineNoShare(String service);

  /// The day the patient should come back.
  ///
  /// In en, this message translates to:
  /// **'Next visit {day}'**
  String paneNext(String day);

  /// A title: the visit was deleted.
  ///
  /// In en, this message translates to:
  /// **'Not here'**
  String get paneNotHere;

  /// A warning on a visit.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} more than charged. It was probably changed after a payment; check it, or take a payment back.'**
  String paneOverpaid(String amount);

  /// About the patient of a visit.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount} in all, since {date}.'**
  String paneOwesInAll(String amount, String date);

  /// A heading: what was paid on a visit.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get panePayments;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get paneReceipt;

  /// Beside an amount: what the doctor earns on a visit. The rule is such as "40% of what is charged".
  ///
  /// In en, this message translates to:
  /// **'{doctor}\'s share, {rule}'**
  String paneShare(String doctor, String rule);

  /// A button: the patient was not seen yet after all.
  ///
  /// In en, this message translates to:
  /// **'Back to waiting'**
  String get paneToWaiting;

  /// In a list of facts about a payment: it also paid other visits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{with {count} more visits}}'**
  String paneWithMore(int count);

  /// A heading, the head of a column, and in place of a name that is not known.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get patient;

  /// The head of a column, and beside a number.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get patients;

  /// No description provided for @patientsWhoOwe.
  ///
  /// In en, this message translates to:
  /// **'Patients who owe'**
  String get patientsWhoOwe;

  /// A button: money is paid to a doctor.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get payDo;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Pay doctor'**
  String get payDoctor;

  /// On a visit that is not charged.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get payFree;

  /// A switch.
  ///
  /// In en, this message translates to:
  /// **'Paid from the cash drawer'**
  String get payFromCash;

  /// No description provided for @payFromCashText.
  ///
  /// In en, this message translates to:
  /// **'Taken off the cash when the day is closed.'**
  String get payFromCashText;

  /// Under a payment. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash In line was deleted in {book}.'**
  String paymentLineGone(String book);

  /// Under a payment. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Also a Cash In line in {book}.'**
  String paymentLineIn(String book);

  /// A title, after a payment.
  ///
  /// In en, this message translates to:
  /// **'Received: {amount}'**
  String paymentReceived(String amount);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment'**
  String get paymentTakeBack;

  /// Before a payment of a patient is undone.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date} no longer counts, and {name} owes it again.'**
  String paymentTakeBackText(String amount, String date, String name);

  /// After the text that a payment no longer counts. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash In line in {book} goes too.'**
  String paymentTakeLine(String book);

  /// No description provided for @paymentTaken.
  ///
  /// In en, this message translates to:
  /// **'Payment taken back'**
  String get paymentTaken;

  /// No description provided for @paymentTakenText.
  ///
  /// In en, this message translates to:
  /// **'This payment no longer counts.'**
  String get paymentTakenText;

  /// No description provided for @payMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount paid'**
  String get payMissing;

  /// Under an amount paid to a doctor.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than owed: it counts ahead.'**
  String payMore(String amount);

  /// An example, shown in an empty field for a note.
  ///
  /// In en, this message translates to:
  /// **'For the first half of the month'**
  String get payNoteHint;

  /// On a visit: the services cost nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing charged'**
  String get payNothing;

  /// About a doctor.
  ///
  /// In en, this message translates to:
  /// **'Nothing is owed to them now.'**
  String get payNothingOwed;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get payPaid;

  /// Before a payment to a doctor is undone.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid to {name} on {date}. What is owed to them goes up again.'**
  String payTakeBackText(String amount, String name, String date);

  /// Before a payment to a doctor is undone, when the name is not known.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid to the doctor on {date}. What is owed to them goes up again.'**
  String payTakeBackTextNoName(String amount, String date);

  /// A title, with the name of a doctor.
  ///
  /// In en, this message translates to:
  /// **'Pay {name}'**
  String payTitle(String name);

  /// On a receipt, after "For": the doctor and when the patient came.
  ///
  /// In en, this message translates to:
  /// **'{doctor}, {date} at {time}'**
  String receiptAbout(String doctor, String date, String time);

  /// On a receipt, after an amount that is still owed: what it is for.
  ///
  /// In en, this message translates to:
  /// **'earlier visits'**
  String get receiptEarlier;

  /// A line of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Visit of {date}, {services}'**
  String receiptLine(String date, String services);

  /// The note of a receipt: how it was paid, such as Cash, and the day to come back.
  ///
  /// In en, this message translates to:
  /// **'{methods}. Next visit {date}'**
  String receiptMethodsNext(String methods, String date);

  /// The note of a receipt: the day to come back.
  ///
  /// In en, this message translates to:
  /// **'Next visit {date}'**
  String receiptNext(String date);

  /// On a receipt: the patient.
  ///
  /// In en, this message translates to:
  /// **'{name}, age {age}'**
  String receiptPatientAge(String name, String age);

  /// The title of a receipt for money that came in later.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get receiptPayment;

  /// The title of a receipt for a visit.
  ///
  /// In en, this message translates to:
  /// **'Visit receipt'**
  String get receiptVisit;

  /// On a receipt, after "For".
  ///
  /// In en, this message translates to:
  /// **'Visit of {date}'**
  String receiptVisitOf(String date);

  /// On a receipt, after "For". There are always two or more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} visits}}'**
  String receiptVisits(int count);

  /// A title and a button: money from a patient.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get receive;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Still owed after this'**
  String get receiveAfter;

  /// A heading: the patient who pays.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get receiveFrom;

  /// A visit of which a part is paid now.
  ///
  /// In en, this message translates to:
  /// **'{date}, {doctor} (part)'**
  String receiveLinePart(String date, String doctor);

  /// No description provided for @receiveMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount received'**
  String get receiveMissing;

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

  /// A heading: the payment goes to the oldest visit first.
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
  /// **'{count, plural, =1{Owes {amount} for 1 visit since {date}} other{Owes {amount} for {count} visits since {date}}}'**
  String receiveOwes(int count, String amount, String date);

  /// In an empty field.
  ///
  /// In en, this message translates to:
  /// **'Find by name or phone'**
  String get receiveSearch;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'More than {name} owes: at most {amount}'**
  String receiveTooMuch(String name, String amount);

  /// No description provided for @refuseDoctorGone.
  ///
  /// In en, this message translates to:
  /// **'This doctor is no longer here.'**
  String get refuseDoctorGone;

  /// No description provided for @refuseDoctorName.
  ///
  /// In en, this message translates to:
  /// **'A doctor needs a name.'**
  String get refuseDoctorName;

  /// No description provided for @refuseDoctorUsed.
  ///
  /// In en, this message translates to:
  /// **'This doctor has visits or payments, so they stay. Mark them as no longer here instead.'**
  String get refuseDoctorUsed;

  /// A short notice: the amount typed as paid is too much.
  ///
  /// In en, this message translates to:
  /// **'More than the visit charges.'**
  String get refuseMoreThanCharged;

  /// No description provided for @refuseNoPatient.
  ///
  /// In en, this message translates to:
  /// **'A visit needs a patient.'**
  String get refuseNoPatient;

  /// No description provided for @refuseNoService.
  ///
  /// In en, this message translates to:
  /// **'A visit needs at least one service.'**
  String get refuseNoService;

  /// A visit that was paid is changed so that it costs less. Both values are amounts.
  ///
  /// In en, this message translates to:
  /// **'{paid} is paid on this visit, more than the {charged} it would charge. Take a payment back first.'**
  String refusePaidMore(String paid, String charged);

  /// No description provided for @refuseReceiveMore.
  ///
  /// In en, this message translates to:
  /// **'More than the patient owes. Check the amount and try again.'**
  String get refuseReceiveMore;

  /// No description provided for @refuseReceiveNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to receive. Check the amount and try again.'**
  String get refuseReceiveNothing;

  /// No description provided for @refuseShare.
  ///
  /// In en, this message translates to:
  /// **'A share is at most 100%.'**
  String get refuseShare;

  /// No description provided for @refuseVisitPaid.
  ///
  /// In en, this message translates to:
  /// **'Money was paid on this visit. Take the payment back first.'**
  String get refuseVisitPaid;

  /// The subject of an email to a patient.
  ///
  /// In en, this message translates to:
  /// **'Your next visit'**
  String get remindNextSubject;

  /// No description provided for @remindNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Remind about the next visit'**
  String get remindNextTitle;

  /// A question, with the name of a doctor or a service.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeTitle(String name);

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get reportByDay;

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Discounts'**
  String get reportDiscounts;

  /// No description provided for @reportDoctorsNone.
  ///
  /// In en, this message translates to:
  /// **'No doctors yet.'**
  String get reportDoctorsNone;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Owed to doctors now'**
  String get reportDoctorsOwed;

  /// Above an amount: what the doctors earned.
  ///
  /// In en, this message translates to:
  /// **'Doctors\' share'**
  String get reportDoctorsShare;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Services given'**
  String get reportGiven;

  /// In place of a table.
  ///
  /// In en, this message translates to:
  /// **'No services given in {period}.'**
  String reportGivenNone(String period);

  /// Above the name of a service.
  ///
  /// In en, this message translates to:
  /// **'Most given'**
  String get reportMost;

  /// After "Most given": no service was given.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get reportMostNone;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Owing over 30 days'**
  String get reportOldOwed;

  /// The head of a column: what a doctor earned and was not paid.
  ///
  /// In en, this message translates to:
  /// **'Owed to them now'**
  String get reportOwedNow;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Patients owing'**
  String get reportOwing;

  /// The head of a column: what a doctor was paid.
  ///
  /// In en, this message translates to:
  /// **'Paid to them'**
  String get reportPaid;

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

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get reportVisits;

  /// In place of a table.
  ///
  /// In en, this message translates to:
  /// **'No visits in {period}.'**
  String reportVisitsNone(String period);

  /// On a visit: the doctor has seen the patient.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get seen;

  /// The label of a field and the head of a column: what a clinic charges for.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get service;

  /// No description provided for @serviceFeeHelp.
  ///
  /// In en, this message translates to:
  /// **'It can be changed on each visit'**
  String get serviceFeeHelp;

  /// Under the empty name of a service.
  ///
  /// In en, this message translates to:
  /// **'Enter its name'**
  String get serviceMissing;

  /// Examples, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Consultation, dressing, ECG'**
  String get serviceNameHint;

  /// A heading: when a service is filled in on a new visit.
  ///
  /// In en, this message translates to:
  /// **'Offered'**
  String get serviceOffered;

  /// No description provided for @serviceOfferedText.
  ///
  /// In en, this message translates to:
  /// **'The consultation is filled in on every new visit, and the follow up in its place for a patient seen within the follow up days.'**
  String get serviceOfferedText;

  /// No description provided for @serviceRemoveText.
  ///
  /// In en, this message translates to:
  /// **'It is no longer offered. Earlier visits keep it with its fee.'**
  String get serviceRemoveText;

  /// No description provided for @servicesAndFees.
  ///
  /// In en, this message translates to:
  /// **'Services and fees'**
  String get servicesAndFees;

  /// In a list of facts about a service: the doctor earns nothing on it.
  ///
  /// In en, this message translates to:
  /// **'no doctor\'s share'**
  String get serviceShareOff;

  /// In a list of facts about a service: the doctor earns a part of its fee.
  ///
  /// In en, this message translates to:
  /// **'doctor\'s share applies'**
  String get serviceShareOn;

  /// No description provided for @serviceShareText.
  ///
  /// In en, this message translates to:
  /// **'Off for a test or supplies the clinic keeps whole'**
  String get serviceShareText;

  /// No description provided for @servicesNone.
  ///
  /// In en, this message translates to:
  /// **'No services'**
  String get servicesNone;

  /// No description provided for @servicesNoneText.
  ///
  /// In en, this message translates to:
  /// **'Add each service you charge for, with its fee.'**
  String get servicesNoneText;

  /// A choice: the service is not filled in by itself on a new visit.
  ///
  /// In en, this message translates to:
  /// **'When chosen'**
  String get serviceWhenChosen;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'The clinic'**
  String get setupClinic;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s name'**
  String get setupDoctorName;

  /// No description provided for @setupDoctorsText.
  ///
  /// In en, this message translates to:
  /// **'How each doctor\'s share is worked out. The owner usually takes no share.'**
  String get setupDoctorsText;

  /// No description provided for @setupMoneyOnly.
  ///
  /// In en, this message translates to:
  /// **'This account keeps money only: patients\' names, phone numbers, ages and visits. It has no place for a diagnosis, a prescription or a test result.'**
  String get setupMoneyOnly;

  /// No description provided for @setupNoDoctor.
  ///
  /// In en, this message translates to:
  /// **'Add at least one doctor'**
  String get setupNoDoctor;

  /// No description provided for @setupServicesText.
  ///
  /// In en, this message translates to:
  /// **'Change the names and fees, or clear a name to leave it out. More can be added later.'**
  String get setupServicesText;

  /// A button: the clinic is set up.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get setupStart;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up the clinic'**
  String get setupTitle;

  /// The label of an amount: what a doctor earns for each patient.
  ///
  /// In en, this message translates to:
  /// **'Amount per patient'**
  String get shareAmount;

  /// No description provided for @shareAmountHelp.
  ///
  /// In en, this message translates to:
  /// **'For each patient charged anything, never more than was charged.'**
  String get shareAmountHelp;

  /// A switch on a service: the doctor earns a part of its fee.
  ///
  /// In en, this message translates to:
  /// **'The doctor\'s share applies'**
  String get shareApplies;

  /// No description provided for @shareMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the share'**
  String get shareMissing;

  /// A doctor who earns no part of the fees.
  ///
  /// In en, this message translates to:
  /// **'No share'**
  String get shareNone;

  /// The label of a number: the part of the fees a doctor earns.
  ///
  /// In en, this message translates to:
  /// **'Percent of the fees'**
  String get sharePercent;

  /// No description provided for @sharePercentHelp.
  ///
  /// In en, this message translates to:
  /// **'Of what each patient is charged after the discount, on the services the share applies to.'**
  String get sharePercentHelp;

  /// A choice: the doctor earns a part of the fees.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get sharePercentShort;

  /// A choice: the doctor earns an amount for each patient.
  ///
  /// In en, this message translates to:
  /// **'Per patient'**
  String get sharePerPatient;

  /// What a doctor earns for each patient.
  ///
  /// In en, this message translates to:
  /// **'{amount} a patient'**
  String shareRuleFixed(String amount);

  /// What a doctor earns.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of what is charged'**
  String shareRulePercent(String percent);

  /// No description provided for @shareTooMuch.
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

  /// The first doctor of a new clinic: the owner.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get starterMe;

  /// A service a new clinic starts with: a laboratory test.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get starterTest;

  /// A button: a payment is undone.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get takeBack;

  /// No description provided for @takeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment?'**
  String get takeBackTitle;

  /// Under the amount of a visit on the list: seen without a charge.
  ///
  /// In en, this message translates to:
  /// **'free'**
  String get tileFree;

  /// Under the amount of a visit on the list.
  ///
  /// In en, this message translates to:
  /// **'nothing charged'**
  String get tileNothing;

  /// Under the amount of a visit on the list.
  ///
  /// In en, this message translates to:
  /// **'owed'**
  String get tileOwed;

  /// Under the amount of a visit on the list.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get tilePaid;

  /// Under what is still owed of a visit on the list: some of it is paid.
  ///
  /// In en, this message translates to:
  /// **'part paid'**
  String get tilePartPaid;

  /// The place of a patient in the line of the day.
  ///
  /// In en, this message translates to:
  /// **'Token {number}'**
  String token(String number);

  /// Very small, above the number of a token.
  ///
  /// In en, this message translates to:
  /// **'TOKEN'**
  String get tokenMark;

  /// A title: one time a patient came.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get visit;

  /// No description provided for @visitGone.
  ///
  /// In en, this message translates to:
  /// **'This visit is no longer here.'**
  String get visitGone;

  /// No description provided for @visitNew.
  ///
  /// In en, this message translates to:
  /// **'New visit'**
  String get visitNew;

  /// On a visit: the patient has not been seen yet.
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
