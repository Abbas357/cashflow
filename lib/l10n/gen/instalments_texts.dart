import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'instalments_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of InstalmentsTexts
/// returned by `InstalmentsTexts.of(context)`.
///
/// Applications need to include `InstalmentsTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/instalments_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: InstalmentsTexts.localizationsDelegates,
///   supportedLocales: InstalmentsTexts.supportedLocales,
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
/// be consistent with the languages listed in the InstalmentsTexts.supportedLocales
/// property.
abstract class InstalmentsTexts {
  InstalmentsTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static InstalmentsTexts of(BuildContext context) {
    return Localizations.of<InstalmentsTexts>(context, InstalmentsTexts)!;
  }

  static const LocalizationsDelegate<InstalmentsTexts> delegate = _InstalmentsTextsDelegate();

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

  /// Money paid when a plan starts, before the first instalment.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get advance;

  /// Above the days that were agreed before a change.
  ///
  /// In en, this message translates to:
  /// **'Agreed before'**
  String get agreedBefore;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Agreed on'**
  String get agreedOn;

  /// A button: opens the paper that both sign.
  ///
  /// In en, this message translates to:
  /// **'Agreement'**
  String get agreement;

  /// The title of a page with a paper.
  ///
  /// In en, this message translates to:
  /// **'Agreement, {name}'**
  String agreementOf(String name);

  /// In a message to a customer, after what is late.
  ///
  /// In en, this message translates to:
  /// **'Another {amount} is due today.'**
  String askAlsoToday(String amount);

  /// A message to a customer.
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} is due on {date}.'**
  String askDueOn(String amount, String date);

  /// A message to a customer. The item is what was sold, such as a phone.
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} for {item} is due on {date}.'**
  String askDueOnFor(String amount, String item, String date);

  /// A message to a customer.
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} is due today, {date}.'**
  String askDueToday(String amount, String date);

  /// A message to a customer. The item is what was sold, such as a phone.
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} for {item} is due today, {date}.'**
  String askDueTodayFor(String amount, String item, String date);

  /// A message to a customer.
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} is due tomorrow, {date}.'**
  String askDueTomorrow(String amount, String date);

  /// A message to a customer. The item is what was sold, such as a phone.
  ///
  /// In en, this message translates to:
  /// **'A reminder that {amount} for {item} is due tomorrow, {date}.'**
  String askDueTomorrowFor(String amount, String item, String date);

  /// A message starts with it.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, this is {shop}.'**
  String askHello(String name, String shop);

  /// A message starts with it.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}.'**
  String askHelloOnly(String name);

  /// A message to a customer.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 instalment, {amount}, is late since {date}.} other{{count} instalments, {amount}, are late since {date}.}}'**
  String askLate(int count, String amount, String date);

  /// A message to a customer.
  ///
  /// In en, this message translates to:
  /// **'A late charge, {amount}, is late since {date}.'**
  String askLateCharge(String amount, String date);

  /// A message to a customer. The item is what was sold, such as a phone.
  ///
  /// In en, this message translates to:
  /// **'A late charge for {item}, {amount}, is late since {date}.'**
  String askLateChargeFor(String item, String amount, String date);

  /// A message to a customer. The item is what was sold, such as a phone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 instalment for {item}, {amount}, is late since {date}.} other{{count} instalments for {item}, {amount}, are late since {date}.}}'**
  String askLateFor(int count, String item, String amount, String date);

  /// The end of a message.
  ///
  /// In en, this message translates to:
  /// **'{amount} is left in all. Thank you.'**
  String askLeft(String amount);

  /// The end of a message.
  ///
  /// In en, this message translates to:
  /// **'Everything is paid. Thank you.'**
  String get askPaid;

  /// The end of a message. The item is what was sold, such as a phone.
  ///
  /// In en, this message translates to:
  /// **'Everything for {item} is paid. Thank you.'**
  String askPaidFor(String item);

  /// In a message to a customer.
  ///
  /// In en, this message translates to:
  /// **'Please pay it at your earliest.'**
  String get askPay;

  /// How far a plan is paid.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} of {total}'**
  String barPaid(String amount, String total);

  /// How far a plan is paid.
  ///
  /// In en, this message translates to:
  /// **'Received {amount} of {total}'**
  String barReceived(String amount, String total);

  /// No description provided for @buyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get buyer;

  /// The price when it is paid at once.
  ///
  /// In en, this message translates to:
  /// **'Cash price'**
  String get cashPrice;

  /// No description provided for @chargeAdded.
  ///
  /// In en, this message translates to:
  /// **'The late charge is added to what is left.'**
  String get chargeAdded;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Due on'**
  String get chargeDueOn;

  /// No description provided for @chargeEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter the late charge'**
  String get chargeEnter;

  /// No description provided for @chargeText.
  ///
  /// In en, this message translates to:
  /// **'You decide the amount: Cash Flow never adds a charge by itself. It is added to what is left, due on the day you choose.'**
  String get chargeText;

  /// A choice, a button, and the title of a form.
  ///
  /// In en, this message translates to:
  /// **'Add a late charge'**
  String get chargeTitle;

  /// A kind of plan: I sold something and the instalments come to me.
  ///
  /// In en, this message translates to:
  /// **'I collect'**
  String get collectSide;

  /// In the history of a plan.
  ///
  /// In en, this message translates to:
  /// **'Days moved'**
  String get daysMoved;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Delete the plan'**
  String get deletePlan;

  /// The title is what was sold, the name is the other person's.
  ///
  /// In en, this message translates to:
  /// **'{title} with {name}. Only for one written by mistake.'**
  String deleteText(String title, String name);

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this plan?'**
  String get deleteTitle;

  /// Under the field of an identity card number.
  ///
  /// In en, this message translates to:
  /// **'Printed only on the agreement.'**
  String get detailsCardHelp;

  /// No description provided for @detailsEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name or your shop'**
  String get detailsEnterName;

  /// No description provided for @detailsLastLine.
  ///
  /// In en, this message translates to:
  /// **'Last line of every paper (optional)'**
  String get detailsLastLine;

  /// An example of a last line.
  ///
  /// In en, this message translates to:
  /// **'Thank you for paying on time'**
  String get detailsLastLineHint;

  /// No description provided for @detailsName.
  ///
  /// In en, this message translates to:
  /// **'My name or shop'**
  String get detailsName;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save and make the agreement'**
  String get detailsSaveAndMake;

  /// No description provided for @detailsText.
  ///
  /// In en, this message translates to:
  /// **'The agreement names both of you. Write yours once: the same details go on every paper.'**
  String get detailsText;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// Beside an amount, and the head of a column: money that has been paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get donePaid;

  /// Beside an amount, and the head of a column: money that has come in.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get doneReceived;

  /// Above an amount, and the head of a column: what is to be paid in a month.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// The day an instalment is to be paid.
  ///
  /// In en, this message translates to:
  /// **'Due day'**
  String get dueDay;

  /// A line of the page Today. The first value is "Due tomorrow" or "Due in 5 days".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{when}: 1 instalment, {amount}} other{{when}: {count} instalments, {amount}}}'**
  String dueItemAhead(String when, int count, String amount);

  /// A line of the page Today. The first value is "Due tomorrow" or "Due in 5 days".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{when}: 1 late charge, {amount}} other{{when}: {count} late charges, {amount}}}'**
  String dueItemAheadCharges(String when, int count, String amount);

  /// A notification: dueItemDue and dueItemLate after each other.
  ///
  /// In en, this message translates to:
  /// **'{due}. {late}'**
  String dueItemBoth(String due, String late);

  /// A notification to the one who collects.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 instalment due today, {amount}} other{{count} instalments due today, {amount}}}'**
  String dueItemDue(int count, String amount);

  /// A notification to the one who collects.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 late charge due today, {amount}} other{{count} late charges due today, {amount}}}'**
  String dueItemDueCharges(int count, String amount);

  /// A notification to the one who collects.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 instalment late, {amount}} other{{count} instalments late, {amount}}}'**
  String dueItemLate(int count, String amount);

  /// A notification to the one who collects: late charges that were not paid on their day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 late charge late, {amount}} other{{count} late charges late, {amount}}}'**
  String dueItemLateCharges(int count, String amount);

  /// A notification to the one who pays. When is "Due tomorrow" or "Overdue by 2 days".
  ///
  /// In en, this message translates to:
  /// **'{when}: {amount} to {name}'**
  String dueItemPay(String when, String amount, String name);

  /// A notification to the one who pays. When is "Due tomorrow" or "Overdue by 2 days".
  ///
  /// In en, this message translates to:
  /// **'{when}: {amount} to {name} for {item}'**
  String dueItemPayFor(String when, String amount, String name, String item);

  /// The title of a form.
  ///
  /// In en, this message translates to:
  /// **'Edit the plan'**
  String get editPlan;

  /// No description provided for @everyMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get everyMonth;

  /// No description provided for @everyTwoWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every two weeks'**
  String get everyTwoWeeks;

  /// No description provided for @everyWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get everyWeek;

  /// No description provided for @finishDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount (optional)'**
  String get finishDiscount;

  /// A choice, a button, and the title of a form: all that is left is paid now.
  ///
  /// In en, this message translates to:
  /// **'Finish early'**
  String get finishEarly;

  /// The state of a plan that is all paid.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'To pay now'**
  String get finishPay;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'To receive now'**
  String get finishReceive;

  /// No description provided for @finishText.
  ///
  /// In en, this message translates to:
  /// **'All that is left is paid now, and the plan is finished. Write a discount if you agreed one.'**
  String get finishText;

  /// No description provided for @formAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance paid now (optional)'**
  String get formAdvance;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'The advance paid'**
  String get formAdvancePaid;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'The advance received'**
  String get formAdvanceReceived;

  /// Under the field of an identity card number.
  ///
  /// In en, this message translates to:
  /// **'Printed only on the agreement you both sign.'**
  String get formCardHelp;

  /// No description provided for @formCashPrice.
  ///
  /// In en, this message translates to:
  /// **'Cash price (optional)'**
  String get formCashPrice;

  /// Under a field.
  ///
  /// In en, this message translates to:
  /// **'What it costs when paid at once'**
  String get formCashPriceHelp;

  /// No description provided for @formCollectText.
  ///
  /// In en, this message translates to:
  /// **'I sold something and receive the instalments.'**
  String get formCollectText;

  /// No description provided for @formEnterPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter the instalment price'**
  String get formEnterPrice;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add a guarantor'**
  String get formGuarantorAdd;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add another guarantor'**
  String get formGuarantorAddAnother;

  /// A heading, when there are two.
  ///
  /// In en, this message translates to:
  /// **'Guarantor {number}'**
  String formGuarantorNumber(int number);

  /// Shown when the mouse rests on a cross.
  ///
  /// In en, this message translates to:
  /// **'Remove this guarantor'**
  String get formGuarantorRemove;

  /// A button: it is the same person.
  ///
  /// In en, this message translates to:
  /// **'It is them'**
  String get formItIsThem;

  /// The label of an amount: the price less the advance.
  ///
  /// In en, this message translates to:
  /// **'Left for the instalments'**
  String get formLeftForInstalments;

  /// No description provided for @formLookRed.
  ///
  /// In en, this message translates to:
  /// **'Look at what is marked in red.'**
  String get formLookRed;

  /// A heading: the rest of a form.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get formMore;

  /// A button: shows these three fields.
  ///
  /// In en, this message translates to:
  /// **'Identity card, address, email'**
  String get formMoreAbout;

  /// Under a field.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than the cash price'**
  String formMoreThanCash(String amount);

  /// No description provided for @formNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'A name is needed.'**
  String get formNameNeeded;

  /// Under a field: the advance is the whole price.
  ///
  /// In en, this message translates to:
  /// **'Nothing is left to pay by instalments'**
  String get formNothingLeft;

  /// Another name was typed over a person who had been picked.
  ///
  /// In en, this message translates to:
  /// **'This is no longer {name}, so their details are cleared.'**
  String formNotThem(String name);

  /// No description provided for @formPayText.
  ///
  /// In en, this message translates to:
  /// **'I bought something and pay the instalments.'**
  String get formPayText;

  /// "Move the days" is the choice moveDays.
  ///
  /// In en, this message translates to:
  /// **'Payments have been written, so the price of {price} and its days stay as agreed. To change the days, use Move the days on the plan.'**
  String formPriceFixed(String price);

  /// Under a field.
  ///
  /// In en, this message translates to:
  /// **'The whole price by instalments, with the advance'**
  String get formPriceHelp;

  /// Under a field.
  ///
  /// In en, this message translates to:
  /// **'Profit of this plan: {amount}'**
  String formProfit(String amount);

  /// A choice under "Remind me".
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{The day before} other{{days} days before}}'**
  String formRemindBefore(int days);

  /// Above choices of how many days before.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get formRemindMe;

  /// The name that was typed belongs to someone who is in the account.
  ///
  /// In en, this message translates to:
  /// **'There is already a {name}.'**
  String formSamePerson(String name);

  /// The name that was typed belongs to someone who is in the account.
  ///
  /// In en, this message translates to:
  /// **'There is already a {name}, {phone}.'**
  String formSamePersonPhone(String name, String phone);

  /// No description provided for @formSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial number (optional)'**
  String get formSerial;

  /// Examples of a serial number.
  ///
  /// In en, this message translates to:
  /// **'An IMEI, an engine or a chassis number'**
  String get formSerialHint;

  /// A button: it is the same person after all.
  ///
  /// In en, this message translates to:
  /// **'Still them'**
  String get formStillThem;

  /// No description provided for @formTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms or a note (optional)'**
  String get formTerms;

  /// Under a field.
  ///
  /// In en, this message translates to:
  /// **'Printed on the agreement'**
  String get formTermsHelp;

  /// The label of a field: what was sold or bought.
  ///
  /// In en, this message translates to:
  /// **'Thing (optional)'**
  String get formThing;

  /// Examples of a thing.
  ///
  /// In en, this message translates to:
  /// **'A phone, a motorbike, a plot'**
  String get formThingHint;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'What it is for'**
  String get formWhatFor;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Who I pay'**
  String get formWhoIPay;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Who pays me'**
  String get formWhoPaysMe;

  /// Money returned when a plan was stopped.
  ///
  /// In en, this message translates to:
  /// **'Given back'**
  String get givenBack;

  /// In a small box in place of a number: a late charge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get gridCharge;

  /// Who promised to pay when the customer does not.
  ///
  /// In en, this message translates to:
  /// **'Guarantor'**
  String get guarantor;

  /// In a message to a guarantor.
  ///
  /// In en, this message translates to:
  /// **'Please ask them to pay.'**
  String get guarantorAsk;

  /// A message to a guarantor. The name is the customer's.
  ///
  /// In en, this message translates to:
  /// **'{name}, whose guarantor you are, is late with a late charge: {amount} since {date}.'**
  String guarantorCharge(String name, String amount, String date);

  /// A message to a guarantor. The name is the customer's, the item is what was sold.
  ///
  /// In en, this message translates to:
  /// **'{name}, whose guarantor you are, is late with a late charge for {item}: {amount} since {date}.'**
  String guarantorChargeFor(String name, String item, String amount, String date);

  /// A message to a guarantor. The name is the customer's.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name}, whose guarantor you are, is late with 1 instalment: {amount} since {date}.} other{{name}, whose guarantor you are, is late with {count} instalments: {amount} since {date}.}}'**
  String guarantorLate(int count, String name, String amount, String date);

  /// A message to a guarantor. The name is the customer's, the item is what was sold.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name}, whose guarantor you are, is late with 1 instalment for {item}: {amount} since {date}.} other{{name}, whose guarantor you are, is late with {count} instalments for {item}: {amount} since {date}.}}'**
  String guarantorLateFor(int count, String name, String item, String amount, String date);

  /// No description provided for @guarantors.
  ///
  /// In en, this message translates to:
  /// **'Guarantors'**
  String get guarantors;

  /// No description provided for @guideCount.
  ///
  /// In en, this message translates to:
  /// **'Type how many instalments. Every due day and its amount is shown below, and any of them can be changed.'**
  String get guideCount;

  /// No description provided for @guideMonth.
  ///
  /// In en, this message translates to:
  /// **'What is due this month, what has come in and who is late. From here you can remind them one after another.'**
  String get guideMonth;

  /// No description provided for @guideName.
  ///
  /// In en, this message translates to:
  /// **'Type the name of the other person. The rest about them can wait.'**
  String get guideName;

  /// No description provided for @guidePlan.
  ///
  /// In en, this message translates to:
  /// **'Press here to write your first plan: one you collect, or one you pay.'**
  String get guidePlan;

  /// No description provided for @guidePrice.
  ///
  /// In en, this message translates to:
  /// **'Type the whole price by instalments.'**
  String get guidePrice;

  /// No description provided for @guideReceive.
  ///
  /// In en, this message translates to:
  /// **'When money comes, press here. What is due is already filled in, and a receipt is made.'**
  String get guideReceive;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to save the plan.'**
  String get guideSave;

  /// In the history of a plan. It is saved as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Before: price {price}, 1 instalment from {date}.} other{Before: price {price}, {count} instalments from {date}.}}'**
  String historyBefore(int count, String price, String date);

  /// In the history of a plan. It is saved as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Before: price {price}, advance {advance}, 1 instalment from {date}.} other{Before: price {price}, advance {advance}, {count} instalments from {date}.}}'**
  String historyBeforeAdvance(int count, String price, String advance, String date);

  /// In the history of a plan that was stopped. It is saved as it is written.
  ///
  /// In en, this message translates to:
  /// **'{amount} given back'**
  String historyGivenBack(String amount);

  /// In the history of a plan whose days were moved: before is how many instalments there were. It is saved as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{amount} left, now in 1 instalment from {from} to {to}. Before: {before}, from {beforeFrom} to {beforeTo}.} other{{amount} left, now in {count} instalments from {from} to {to}. Before: {before}, from {beforeFrom} to {beforeTo}.}}'**
  String historyMoved(int count, String amount, String from, String to, int before, String beforeFrom, String beforeTo);

  /// In the history of a plan, before historyBefore. It is saved as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Now price {price}, 1 instalment from {date}.} other{Now price {price}, {count} instalments from {date}.}}'**
  String historyNow(int count, String price, String date);

  /// In the history of a plan, before historyBefore. It is saved as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Now price {price}, advance {advance}, 1 instalment from {date}.} other{Now price {price}, advance {advance}, {count} instalments from {date}.}}'**
  String historyNowAdvance(int count, String price, String advance, String date);

  /// The title of an empty account.
  ///
  /// In en, this message translates to:
  /// **'Goods or money on instalments'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Write what you sold or bought and how it is paid. Cash Flow works out every due day, shows who is due and who is late, and makes the agreement and the receipts.'**
  String get homeEmptyText;

  /// A choice above the list, with how many plans are late.
  ///
  /// In en, this message translates to:
  /// **'Late {count}'**
  String homeLateCount(int count);

  /// A heading in the list: plans due after the next 7 days.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get homeLater;

  /// Above an amount: what is still to be paid of every plan.
  ///
  /// In en, this message translates to:
  /// **'Left in all'**
  String get homeLeftInAll;

  /// Shown when the mouse rests on a button. Ctrl+N is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Write a new plan (Ctrl+N)'**
  String get homeNewHint;

  /// Above an amount, and a heading in the list.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get homeNextWeek;

  /// No description provided for @homeNone.
  ///
  /// In en, this message translates to:
  /// **'No plans here.'**
  String get homeNone;

  /// No description provided for @homeNoneChosen.
  ///
  /// In en, this message translates to:
  /// **'No plan chosen'**
  String get homeNoneChosen;

  /// No description provided for @homeNoneChosenText.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan to see it here.'**
  String get homeNoneChosenText;

  /// No description provided for @homeNothingOpen.
  ///
  /// In en, this message translates to:
  /// **'No plan has anything left to pay.'**
  String get homeNothingOpen;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid today'**
  String get homePaidToday;

  /// Shown when the mouse rests on a button. Ctrl+I is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Record money paid (Ctrl+I)'**
  String get homePayHint;

  /// Shown when the mouse rests on a button. Ctrl+I is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Record money received (Ctrl+I)'**
  String get homeReceiveHint;

  /// A button, with a count after it: writes to those who are late.
  ///
  /// In en, this message translates to:
  /// **'Remind late'**
  String get homeRemindLate;

  /// A button, with a count after it: writes to those who are due today.
  ///
  /// In en, this message translates to:
  /// **'Remind due today'**
  String get homeRemindToday;

  /// No description provided for @homeSaved.
  ///
  /// In en, this message translates to:
  /// **'The plan is saved.'**
  String get homeSaved;

  /// Above an amount: what is left and not late.
  ///
  /// In en, this message translates to:
  /// **'Still to come'**
  String get homeToCome;

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Instalment'**
  String get instalment;

  /// One line of a plan.
  ///
  /// In en, this message translates to:
  /// **'Instalment {number}'**
  String instalmentNumber(int number);

  /// The whole price when it is paid by instalments.
  ///
  /// In en, this message translates to:
  /// **'Instalment price'**
  String get instalmentPrice;

  /// A heading, the label of a count, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Instalments'**
  String get instalments;

  /// A count by itself.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 instalment} other{{count} instalments}}'**
  String instalmentsCount(int count);

  /// Money added to what is left because something was paid late.
  ///
  /// In en, this message translates to:
  /// **'Late charge'**
  String get lateCharge;

  /// In a list of what a payment paid, not at its start.
  ///
  /// In en, this message translates to:
  /// **'late charge'**
  String get lateChargeInside;

  /// No description provided for @lateCharges.
  ///
  /// In en, this message translates to:
  /// **'Late charges'**
  String get lateCharges;

  /// Beside an amount, and the head of a column: what is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Left after this'**
  String get leftAfter;

  /// Under an amount: what is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get leftInside;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Left to pay'**
  String get leftToPay;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'left to pay'**
  String get leftToPayInside;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'left to receive'**
  String get leftToReceive;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'More than the cash price'**
  String get moreThanCash;

  /// A choice, a button, and the title of a form.
  ///
  /// In en, this message translates to:
  /// **'Move the days'**
  String get moveDays;

  /// No description provided for @moveDone.
  ///
  /// In en, this message translates to:
  /// **'The days are moved. What was agreed before is in the history.'**
  String get moveDone;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Left in instalments'**
  String get moveLeft;

  /// The label of moveNowText.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get moveNow;

  /// How many instalments are not paid, and from which day to which.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 instalment, {from} to {to}} other{{count} instalments, {from} to {to}}}'**
  String moveNowText(int count, String from, String to);

  /// No description provided for @moveText.
  ///
  /// In en, this message translates to:
  /// **'Payments stay as they were, and the days agreed before stay in the history of the plan.'**
  String get moveText;

  /// A choice in a menu, and the title of a form: my name or shop, phone and address.
  ///
  /// In en, this message translates to:
  /// **'My details for papers'**
  String get myDetails;

  /// A button, and the title of a form.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get newPlan;

  /// The label of a day and an amount.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get nextDue;

  /// "Expense Tracker" and "Shop" are types of account.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get noCashBook;

  /// The label of what was written by hand.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// The note of a line in a cash book.
  ///
  /// In en, this message translates to:
  /// **'Advance: {name}'**
  String noteAdvance(String name);

  /// The note of a line in a cash book.
  ///
  /// In en, this message translates to:
  /// **'Given back: {name}'**
  String noteGivenBack(String name);

  /// An example of a note, such as the number of a bank transfer.
  ///
  /// In en, this message translates to:
  /// **'A reference'**
  String get noteHint;

  /// The note of a line in a cash book.
  ///
  /// In en, this message translates to:
  /// **'Instalment: {name}'**
  String noteInstalment(String name);

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// A plan or a person that was taken away.
  ///
  /// In en, this message translates to:
  /// **'Not here'**
  String get notHere;

  /// Read aloud: the arrow beside a name.
  ///
  /// In en, this message translates to:
  /// **'Open their page'**
  String get openTheirPage;

  /// The label of how it was paid: cash, card, bank transfer or mobile wallet.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paidBy;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get paidInside;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid to {name}'**
  String paidToName(String name);

  /// Under what is late: the instalment after that.
  ///
  /// In en, this message translates to:
  /// **'Next {amount} on {date}'**
  String paneAhead(String amount, String date);

  /// What is late of a plan, how much it is and for how long.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{days, plural, =1{Late: 1 instalment, {amount}, 1 day, since {date}} other{Late: 1 instalment, {amount}, {days} days, since {date}}}} other{{days, plural, =1{Late: {count} instalments, {amount}, 1 day, since {date}} other{Late: {count} instalments, {amount}, {days} days, since {date}}}}}'**
  String paneLate(int count, int days, String amount, String date);

  /// Only a late charge is late: how much it is and for how long.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Late: a late charge, {amount}, 1 day, since {date}} other{Late: a late charge, {amount}, {days} days, since {date}}}'**
  String paneLateCharge(int days, String amount, String date);

  /// Shown when the mouse rests on a button with more choices.
  ///
  /// In en, this message translates to:
  /// **'More for this plan'**
  String get paneMore;

  /// The next instalment of a plan. When is "Due in 5 days".
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date}. {when}'**
  String paneNext(String amount, String date, String when);

  /// More was paid than the price.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than the plan was written, probably on two devices. Check the payments, and take one back if it is there twice.'**
  String paneOver(String amount);

  /// The title of a paper.
  ///
  /// In en, this message translates to:
  /// **'Instalment agreement'**
  String get paperAgreement;

  /// On a receipt, after "Left to pay".
  ///
  /// In en, this message translates to:
  /// **'Nothing, all paid'**
  String get paperAllPaid;

  /// In a message, after "Left to pay: ".
  ///
  /// In en, this message translates to:
  /// **'nothing, all paid'**
  String get paperAllPaidInside;

  /// No description provided for @paperBuyerPays.
  ///
  /// In en, this message translates to:
  /// **'The buyer pays each instalment on or before its due day.'**
  String get paperBuyerPays;

  /// On the agreement: the label of the amount that is paid in this way.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{By 1 instalment} other{By {count} instalments}}'**
  String paperBy(int count);

  /// On the agreement: the label of a number.
  ///
  /// In en, this message translates to:
  /// **'Identity card'**
  String get paperCard;

  /// On a statement of several pages: the day it was made.
  ///
  /// In en, this message translates to:
  /// **'{date}, page {page} of {pages}'**
  String paperDatePage(String date, int page, int pages);

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get paperDay;

  /// The title of a paper.
  ///
  /// In en, this message translates to:
  /// **'Money given back'**
  String get paperGivenBack;

  /// The head of a narrow column: the number of an instalment.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get paperNo;

  /// On the agreement, after "Advance": there is none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get paperNoAdvance;

  /// The number of an agreement.
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String paperNumber(String number);

  /// The number of an agreement of several pages.
  ///
  /// In en, this message translates to:
  /// **'No. {number}, page {page} of {pages}'**
  String paperNumberPage(String number, int page, int pages);

  /// The head of a column: a payment, an advance, a discount or a late charge.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get paperWhat;

  /// Under "Received" or "Paid".
  ///
  /// In en, this message translates to:
  /// **'with an advance of {amount}'**
  String paperWithAdvance(String amount);

  /// A choice, with an amount after it.
  ///
  /// In en, this message translates to:
  /// **'All that is due'**
  String get payAllDue;

  /// No description provided for @payAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get payAmountPaid;

  /// No description provided for @payAmountReceived.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get payAmountReceived;

  /// A button: goes back to choose a different plan.
  ///
  /// In en, this message translates to:
  /// **'Another plan'**
  String get payAnother;

  /// Under a field. Both are amounts.
  ///
  /// In en, this message translates to:
  /// **'{due} is due now, {left} left in all'**
  String payDueAndLeft(String due, String left);

  /// No description provided for @payEnterPaid.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount paid'**
  String get payEnterPaid;

  /// No description provided for @payEnterReceived.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount received'**
  String get payEnterReceived;

  /// A choice, with an amount after it.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get payEverything;

  /// A button, and the title of a form.
  ///
  /// In en, this message translates to:
  /// **'Pay an instalment'**
  String get payInstalment;

  /// Under a field. It is an amount.
  ///
  /// In en, this message translates to:
  /// **'{left} left in all'**
  String payLeft(String left);

  /// A kind of line in the list of payments, and the title of the paper for money I paid.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// A heading above a list.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// A heading above a list.
  ///
  /// In en, this message translates to:
  /// **'Payments made'**
  String get paymentsMade;

  /// A heading above a list.
  ///
  /// In en, this message translates to:
  /// **'Payments received'**
  String get paymentsReceived;

  /// After six instalments: how many more are paid.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String payMore(int count);

  /// A choice, with an amount after it.
  ///
  /// In en, this message translates to:
  /// **'Next instalment'**
  String get payNext;

  /// No description provided for @payNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No running plan is found.'**
  String get payNoneFound;

  /// Above the instalments that an amount pays.
  ///
  /// In en, this message translates to:
  /// **'The oldest first'**
  String get payOldestFirst;

  /// A choice, with an amount after it.
  ///
  /// In en, this message translates to:
  /// **'One instalment'**
  String get payOne;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get payPaidOn;

  /// An instalment that is paid only in part. The line is instalmentNumber or lateCharge.
  ///
  /// In en, this message translates to:
  /// **'{line}, {date} (part)'**
  String payPart(String line, String date);

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get payReceivedOn;

  /// The label of which instalments a payment paid.
  ///
  /// In en, this message translates to:
  /// **'Pays'**
  String get pays;

  /// After "Pays" on a receipt.
  ///
  /// In en, this message translates to:
  /// **'The advance'**
  String get paysAdvance;

  /// Why money was given back.
  ///
  /// In en, this message translates to:
  /// **'The plan was stopped'**
  String get paysBack;

  /// About a late charge in a list of payments.
  ///
  /// In en, this message translates to:
  /// **'Added to what is left'**
  String get paysCharge;

  /// A kind of plan: I bought something and pay the instalments.
  ///
  /// In en, this message translates to:
  /// **'I pay'**
  String get paySide;

  /// What a payment paid, such as "Instalments 1, 3, 4".
  ///
  /// In en, this message translates to:
  /// **'Instalments {numbers}'**
  String paysList(String numbers);

  /// What a payment paid, at the start of the line.
  ///
  /// In en, this message translates to:
  /// **'Part of instalment {number}'**
  String paysPart(int number);

  /// What a payment paid, after something else in the line.
  ///
  /// In en, this message translates to:
  /// **'part of instalment {number}'**
  String paysPartInside(int number);

  /// What a payment paid.
  ///
  /// In en, this message translates to:
  /// **'Instalments {first} to {last}'**
  String paysRun(int first, int last);

  /// What a payment paid.
  ///
  /// In en, this message translates to:
  /// **'Instalments {first} and {last}'**
  String paysTwo(int first, int last);

  /// Under a field.
  ///
  /// In en, this message translates to:
  /// **'More than is left: at most {amount}'**
  String payTooMuch(String amount);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Another plan'**
  String get personAnotherPlan;

  /// No description provided for @personGone.
  ///
  /// In en, this message translates to:
  /// **'This person is on no plan any more.'**
  String get personGone;

  /// A heading above plans.
  ///
  /// In en, this message translates to:
  /// **'Guarantor of'**
  String get personGuarantees;

  /// Under a name: of how many plans.
  ///
  /// In en, this message translates to:
  /// **'guarantor of {count}'**
  String personGuarantorOf(int count);

  /// Under a name.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 plan} other{{count} plans}}'**
  String personPlans(int count);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Their plans'**
  String get personTheirPlans;

  /// The title of a page when the plan has no name.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get plan;

  /// In the history of a plan.
  ///
  /// In en, this message translates to:
  /// **'Plan changed'**
  String get planChanged;

  /// No description provided for @planGone.
  ///
  /// In en, this message translates to:
  /// **'This plan is no longer here.'**
  String get planGone;

  /// The name of a plan when nothing was written for what it is.
  ///
  /// In en, this message translates to:
  /// **'Instalment plan'**
  String get planNoItem;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Profit of this plan'**
  String get profitOfPlan;

  /// The title of a paper.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// "Edit" is a button.
  ///
  /// In en, this message translates to:
  /// **'The advance is part of the plan. Change it with Edit.'**
  String get receiptAdvancePart;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'Late charge, {name}'**
  String receiptCharge(String name);

  /// The book is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Also a Cash In line in {book}.'**
  String receiptLineIn(String book);

  /// The book is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash In line was deleted in {book}.'**
  String receiptLineInGone(String book);

  /// The book is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Also a Cash Out line in {book}.'**
  String receiptLineOut(String book);

  /// The book is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash Out line was deleted in {book}.'**
  String receiptLineOutGone(String book);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Receipt: send, print or save'**
  String get receiptOpen;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'Received from {name}'**
  String receivedFromName(String name);

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'received'**
  String get receivedInside;

  /// A button, and the title of a form.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get receivePayment;

  /// No description provided for @refuseAdvance.
  ///
  /// In en, this message translates to:
  /// **'The advance is the whole price, so nothing is left to pay by instalments.'**
  String get refuseAdvance;

  /// "Edit the plan" is the title editPlan.
  ///
  /// In en, this message translates to:
  /// **'The advance is part of the plan. Change it with Edit the plan.'**
  String get refuseAdvancePart;

  /// No description provided for @refuseAmounts.
  ///
  /// In en, this message translates to:
  /// **'Every instalment needs an amount.'**
  String get refuseAmounts;

  /// When a plan is stopped.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} was paid, so no more than that can be given back.'**
  String refuseBackPaid(String amount);

  /// When a plan is stopped.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} was received, so no more than that can be given back.'**
  String refuseBackReceived(String amount);

  /// No description provided for @refuseDelete.
  ///
  /// In en, this message translates to:
  /// **'Payments have been written on this plan. Take them back first, or stop the plan.'**
  String get refuseDelete;

  /// No description provided for @refuseDiscount.
  ///
  /// In en, this message translates to:
  /// **'The discount is more than what is left.'**
  String get refuseDiscount;

  /// No description provided for @refuseLeftSum.
  ///
  /// In en, this message translates to:
  /// **'The instalments do not add up to what is left.'**
  String get refuseLeftSum;

  /// No description provided for @refuseNames.
  ///
  /// In en, this message translates to:
  /// **'Everyone in a plan needs a name.'**
  String get refuseNames;

  /// No description provided for @refuseNoAmount.
  ///
  /// In en, this message translates to:
  /// **'Write how much it was.'**
  String get refuseNoAmount;

  /// No description provided for @refuseNoCharge.
  ///
  /// In en, this message translates to:
  /// **'Write how much the late charge is.'**
  String get refuseNoCharge;

  /// No description provided for @refuseNothingLeft.
  ///
  /// In en, this message translates to:
  /// **'Nothing is left to pay on this plan.'**
  String get refuseNothingLeft;

  /// No description provided for @refusePrice.
  ///
  /// In en, this message translates to:
  /// **'Write the instalment price.'**
  String get refusePrice;

  /// "Move the days" is the choice moveDays.
  ///
  /// In en, this message translates to:
  /// **'Payments have been written on this plan, so its price stays. To change the days, use Move the days.'**
  String get refusePriceFixed;

  /// No description provided for @refusePriceSum.
  ///
  /// In en, this message translates to:
  /// **'The instalments do not add up to the price.'**
  String get refusePriceSum;

  /// "Start again" is the button startAgain.
  ///
  /// In en, this message translates to:
  /// **'This plan is stopped. Press Start again first.'**
  String get refuseStartFirst;

  /// No description provided for @refuseStopped.
  ///
  /// In en, this message translates to:
  /// **'This plan is stopped.'**
  String get refuseStopped;

  /// No description provided for @refuseTooMuch.
  ///
  /// In en, this message translates to:
  /// **'That is more than what is left of this plan.'**
  String get refuseTooMuch;

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'Instalment reminder'**
  String get remindSubject;

  /// The title of a table.
  ///
  /// In en, this message translates to:
  /// **'Due from me'**
  String get reportDueFromMe;

  /// The title of a table.
  ///
  /// In en, this message translates to:
  /// **'Due to me'**
  String get reportDueToMe;

  /// Under the title of a report: the days from this one on.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String reportFrom(String date);

  /// The label of an amount that I will pay.
  ///
  /// In en, this message translates to:
  /// **'From me'**
  String get reportFromMe;

  /// The label of an amount: the profit of the plans whose cash price is written.
  ///
  /// In en, this message translates to:
  /// **'Known profit'**
  String get reportKnownProfit;

  /// The label of an amount that is late, so it is not among the coming months.
  ///
  /// In en, this message translates to:
  /// **'Late, not in here'**
  String get reportLateApart;

  /// No description provided for @reportNobodyLate.
  ///
  /// In en, this message translates to:
  /// **'Nobody is late.'**
  String get reportNobodyLate;

  /// No description provided for @reportNoPlans.
  ///
  /// In en, this message translates to:
  /// **'No plans yet.'**
  String get reportNoPlans;

  /// The period is a year, such as 2026.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {period}.'**
  String reportNothingIn(String period);

  /// No description provided for @reportNothingToCome.
  ///
  /// In en, this message translates to:
  /// **'Nothing is still to come.'**
  String get reportNothingToCome;

  /// No description provided for @reportNotLate.
  ///
  /// In en, this message translates to:
  /// **'You are not late with anything.'**
  String get reportNotLate;

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get reportProfit;

  /// The head of a column: the day it is late from.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get reportSince;

  /// The label of an amount, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Still late'**
  String get reportStillLate;

  /// The label of an amount that will come to me.
  ///
  /// In en, this message translates to:
  /// **'To me'**
  String get reportToMe;

  /// The head of a column: the name of the one I pay.
  ///
  /// In en, this message translates to:
  /// **'To whom'**
  String get reportToWhom;

  /// The head of a column: the name of the one who pays me.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get reportWho;

  /// Before a stopped plan is started again.
  ///
  /// In en, this message translates to:
  /// **'{amount} is owed again on the days agreed.'**
  String resumeText(String amount);

  /// Before a stopped plan is started again. Both are amounts.
  ///
  /// In en, this message translates to:
  /// **'{amount} is owed again on the days agreed. The {back} given back is taken off, with its cash book line.'**
  String resumeTextBack(String amount, String back);

  /// No description provided for @resumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Start this plan again?'**
  String get resumeTitle;

  /// In a line about a payment.
  ///
  /// In en, this message translates to:
  /// **'discount {amount}'**
  String rowDiscount(String amount);

  /// The state of a plan that is being paid on time.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get running;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save the plan'**
  String get savePlan;

  /// The label of a field: the number of instalments.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get scheduleCount;

  /// Under the field, when it is empty.
  ///
  /// In en, this message translates to:
  /// **'How many?'**
  String get scheduleCountAsk;

  /// The label of the field beside "How many": the amount of each instalment.
  ///
  /// In en, this message translates to:
  /// **'or each one'**
  String get scheduleEach;

  /// No description provided for @scheduleEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get scheduleEnterAmount;

  /// No description provided for @scheduleFirst.
  ///
  /// In en, this message translates to:
  /// **'First due day'**
  String get scheduleFirst;

  /// A button: the last instalment takes what is missing.
  ///
  /// In en, this message translates to:
  /// **'Fix the last one'**
  String get scheduleFix;

  /// No description provided for @scheduleNone.
  ///
  /// In en, this message translates to:
  /// **'Write how many instalments, or how much each one is.'**
  String get scheduleNone;

  /// Together they are more than the price.
  ///
  /// In en, this message translates to:
  /// **'The instalments are {amount} too much.'**
  String scheduleOver(String amount);

  /// No description provided for @schedulePress.
  ///
  /// In en, this message translates to:
  /// **'Press a line to change its day or amount.'**
  String get schedulePress;

  /// Together they are less than the price.
  ///
  /// In en, this message translates to:
  /// **'The instalments are {amount} short.'**
  String scheduleShort(String amount);

  /// A button under the first instalments.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String scheduleShowMore(int count);

  /// The most is 600.
  ///
  /// In en, this message translates to:
  /// **'{most, plural, other{This amount cannot be split like that. At most {most} instalments.}}'**
  String scheduleTooMany(int most);

  /// In the search field.
  ///
  /// In en, this message translates to:
  /// **'Name, phone, thing or serial number'**
  String get searchHint;

  /// No description provided for @seller.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get seller;

  /// No description provided for @serialNumber.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get serialNumber;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get startAgain;

  /// In the history of a plan.
  ///
  /// In en, this message translates to:
  /// **'Started again'**
  String get startedAgain;

  /// The label of where a plan stands: running, late, finished or stopped.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// A button, and the title of a paper: every due day and every payment.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get statement;

  /// The title of a page with a paper.
  ///
  /// In en, this message translates to:
  /// **'Statement, {name}'**
  String statementOf(String name);

  /// Nothing is left of a plan.
  ///
  /// In en, this message translates to:
  /// **'All paid'**
  String get statusAllPaid;

  /// Nothing is left of a plan since this day.
  ///
  /// In en, this message translates to:
  /// **'All paid on {date}'**
  String statusAllPaidOn(String date);

  /// What is late, how much it is and for how long.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{days, plural, =1{1 instalment, {amount}, 1 day} other{1 instalment, {amount}, {days} days}}} other{{days, plural, =1{{count} instalments, {amount}, 1 day} other{{count} instalments, {amount}, {days} days}}}}'**
  String statusLate(int count, int days, String amount);

  /// Only a late charge is late: how much it is and for how long.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{a late charge, {amount}, 1 day} other{a late charge, {amount}, {days} days}}'**
  String statusLateCharge(int days, String amount);

  /// The state of a plan.
  ///
  /// In en, this message translates to:
  /// **'Stopped on {date}'**
  String statusStoppedOn(String date);

  /// No description provided for @stopBack.
  ///
  /// In en, this message translates to:
  /// **'Money given back (optional)'**
  String get stopBack;

  /// No description provided for @stopDone.
  ///
  /// In en, this message translates to:
  /// **'The plan is stopped.'**
  String get stopDone;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'I have paid'**
  String get stopHavePaid;

  /// An example of why a plan was stopped.
  ///
  /// In en, this message translates to:
  /// **'The phone was brought back'**
  String get stopHint;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'I keep'**
  String get stopKeep;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'No longer owed'**
  String get stopNotOwed;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Stopped on'**
  String get stopOn;

  /// Under a field.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} was paid'**
  String stopOnlyPaid(String amount);

  /// Under a field.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} was received'**
  String stopOnlyReceived(String amount);

  /// Under a field.
  ///
  /// In en, this message translates to:
  /// **'{amount} was paid until now'**
  String stopPaid(String amount);

  /// The state of a plan that ended before it was paid.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get stopped;

  /// Under a field.
  ///
  /// In en, this message translates to:
  /// **'{amount} was received until now'**
  String stopReceived(String amount);

  /// No description provided for @stopText.
  ///
  /// In en, this message translates to:
  /// **'For goods brought back, or a plan both of you ended. The rest is no longer owed, and nothing more is reminded. You can start it again.'**
  String get stopText;

  /// A choice, a button, and the title of a form.
  ///
  /// In en, this message translates to:
  /// **'Stop the plan'**
  String get stopTitle;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get takeBack;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment'**
  String get takeBackPayment;

  /// Before a payment is taken back.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date} no longer counts, and it is left to pay again.'**
  String takeBackText(String amount, String date);

  /// Before a payment is taken back. The book is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date} no longer counts, and it is left to pay again. Its line in {book} goes too.'**
  String takeBackTextLine(String amount, String date, String book);

  /// No description provided for @takeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment?'**
  String get takeBackTitle;

  /// The title when a payment is gone.
  ///
  /// In en, this message translates to:
  /// **'Taken back'**
  String get takenBack;

  /// No description provided for @takenBackText.
  ///
  /// In en, this message translates to:
  /// **'This payment no longer counts.'**
  String get takenBackText;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Take off'**
  String get takeOff;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Take off this late charge'**
  String get takeOffCharge;

  /// Before a late charge is taken off.
  ///
  /// In en, this message translates to:
  /// **'{amount} is no longer owed.'**
  String takeOffText(String amount);

  /// No description provided for @takeOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Take off this late charge?'**
  String get takeOffTitle;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Tell the guarantor'**
  String get tellGuarantor;

  /// A button: there are two.
  ///
  /// In en, this message translates to:
  /// **'Tell the guarantors'**
  String get tellGuarantors;

  /// A heading above what was agreed.
  ///
  /// In en, this message translates to:
  /// **'The plan'**
  String get thePlan;

  /// A choice above the list: plans with an instalment due in the next 7 days.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// In the list: how many instalments are late, from 2 up, and for how long.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{{count} late, 1 day} other{{count} late, {days} days}}'**
  String tileLate(int days, int count);

  /// In the list: for how long something is late.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Late, 1 day} other{Late, {days} days}}'**
  String tileLateOne(int days);

  /// After a number typed in the field "How many".
  ///
  /// In en, this message translates to:
  /// **'instalments'**
  String get unitInstalments;

  /// After a number typed in the field "How many".
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get unitMonths;

  /// After a number typed in the field "How many".
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get unitWeeks;

  /// No description provided for @whyOptional.
  ///
  /// In en, this message translates to:
  /// **'Why (optional)'**
  String get whyOptional;
}

class _InstalmentsTextsDelegate extends LocalizationsDelegate<InstalmentsTexts> {
  const _InstalmentsTextsDelegate();

  @override
  Future<InstalmentsTexts> load(Locale locale) {
    return SynchronousFuture<InstalmentsTexts>(lookupInstalmentsTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_InstalmentsTextsDelegate old) => false;
}

InstalmentsTexts lookupInstalmentsTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return InstalmentsTextsEn();
  }

  throw FlutterError(
    'InstalmentsTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
