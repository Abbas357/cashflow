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

  /// No description provided for @addGuarantor.
  ///
  /// In en, this message translates to:
  /// **'Add a guarantor'**
  String get addGuarantor;

  /// No description provided for @addGuarantorMore.
  ///
  /// In en, this message translates to:
  /// **'Add another guarantor'**
  String get addGuarantorMore;

  /// No description provided for @addressOptional.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get addressOptional;

  /// The part of the price that is paid at once.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get advance;

  /// On an agreement, beside the advance: nothing is paid at once.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get advanceNone;

  /// A heading: the days that counted before a change.
  ///
  /// In en, this message translates to:
  /// **'Agreed before'**
  String get agreedBefore;

  /// The label of a day: the one of the agreement.
  ///
  /// In en, this message translates to:
  /// **'Agreed on'**
  String get agreedOn;

  /// A button, and the name of a paper: what both people sign.
  ///
  /// In en, this message translates to:
  /// **'Agreement'**
  String get agreement;

  /// In the corner of an agreement.
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String agreementNumber(String number);

  /// The name of a paper that both people sign.
  ///
  /// In en, this message translates to:
  /// **'Instalment agreement'**
  String get agreementTitle;

  /// Nothing is left to pay on a plan.
  ///
  /// In en, this message translates to:
  /// **'All paid'**
  String get allPaid;

  /// Under a finished plan.
  ///
  /// In en, this message translates to:
  /// **'All paid on {day}'**
  String allPaidOn(String day);

  /// In a message to a customer who is late, after what is late.
  ///
  /// In en, this message translates to:
  /// **'Another {amount} is due today.'**
  String askAnother(String amount);

  /// A message to a customer, after "Hello Ali.".
  ///
  /// In en, this message translates to:
  /// **'{when, select, today{A reminder that {amount} is due today, {day}.} tomorrow{A reminder that {amount} is due tomorrow, {day}.} other{A reminder that {amount} is due on {day}.}}'**
  String askDue(String when, String amount, String day);

  /// A message to a customer, after "Hello Ali.". The item is what was sold, such as "Honda 125".
  ///
  /// In en, this message translates to:
  /// **'{when, select, today{A reminder that {amount} for {item} is due today, {day}.} tomorrow{A reminder that {amount} for {item} is due tomorrow, {day}.} other{A reminder that {amount} for {item} is due on {day}.}}'**
  String askDueFor(String when, String amount, String item, String day);

  /// A message to a guarantor, after what the customer owes.
  ///
  /// In en, this message translates to:
  /// **'Please ask them to pay.'**
  String get askGuarantor;

  /// The start of a message, with the first name.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}.'**
  String askHello(String name);

  /// The start of a message, with the first name and who sends it.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, this is {shop}.'**
  String askHelloFrom(String name, String shop);

  /// A message to a customer, after "Hello Ali.". With 0 only a late charge is unpaid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{A late charge, {amount}, is late since {day}.} =1{1 instalment, {amount}, is late since {day}.} other{{count} instalments, {amount}, are late since {day}.}}'**
  String askLate(int count, String amount, String day);

  /// A message to a customer, after "Hello Ali.". The item is what was sold. With 0 only a late charge is unpaid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{A late charge for {item}, {amount}, is late since {day}.} =1{1 instalment for {item}, {amount}, is late since {day}.} other{{count} instalments for {item}, {amount}, are late since {day}.}}'**
  String askLateFor(int count, String item, String amount, String day);

  /// The end of a message to a customer or a guarantor.
  ///
  /// In en, this message translates to:
  /// **'{amount} is left in all. Thank you.'**
  String askLeft(String amount);

  /// A message to a customer, after "Hello Ali.".
  ///
  /// In en, this message translates to:
  /// **'Everything is paid. Thank you.'**
  String get askPaid;

  /// A message to a customer, after "Hello Ali.". The item is what was sold.
  ///
  /// In en, this message translates to:
  /// **'Everything for {item} is paid. Thank you.'**
  String askPaidFor(String item);

  /// A message to a customer, after what is late.
  ///
  /// In en, this message translates to:
  /// **'Please pay it at your earliest.'**
  String get askPay;

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'Instalment reminder'**
  String get askSubject;

  /// No description provided for @barAdd.
  ///
  /// In en, this message translates to:
  /// **'Write a new plan (Ctrl+N)'**
  String get barAdd;

  /// Under the list, over a sum.
  ///
  /// In en, this message translates to:
  /// **'Paid today'**
  String get barPaidToday;

  /// No description provided for @barPay.
  ///
  /// In en, this message translates to:
  /// **'Record money paid (Ctrl+I)'**
  String get barPay;

  /// No description provided for @barReceive.
  ///
  /// In en, this message translates to:
  /// **'Record money received (Ctrl+I)'**
  String get barReceive;

  /// No description provided for @buyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get buyer;

  /// On an agreement, beside the sum that is paid that way.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{By 1 instalment} other{By {count} instalments}}'**
  String byInstalments(int count);

  /// No description provided for @cashBookNone.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get cashBookNone;

  /// The note of a line in a cash book: what was paid, and by whom or to whom.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, advance{Advance: {name}} back{Given back: {name}} other{Instalment: {name}}}'**
  String cashNote(String kind, String name);

  /// What the thing costs when it is paid at once.
  ///
  /// In en, this message translates to:
  /// **'Cash price'**
  String get cashPrice;

  /// No description provided for @cashPriceHelp.
  ///
  /// In en, this message translates to:
  /// **'What it costs when paid at once'**
  String get cashPriceHelp;

  /// Under the cash price of a thing I pay for by instalments.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than the cash price'**
  String cashPriceMore(String amount);

  /// No description provided for @cashPriceOptional.
  ///
  /// In en, this message translates to:
  /// **'Cash price (optional)'**
  String get cashPriceOptional;

  /// Under the cash price of a thing I sell by instalments.
  ///
  /// In en, this message translates to:
  /// **'Profit of this plan: {amount}'**
  String cashPriceProfit(String amount);

  /// In the history of a plan: what was done.
  ///
  /// In en, this message translates to:
  /// **'Plan changed'**
  String get changeEdited;

  /// In the history of a plan: what was done.
  ///
  /// In en, this message translates to:
  /// **'Days moved'**
  String get changeMoved;

  /// In the history of a plan: what was done.
  ///
  /// In en, this message translates to:
  /// **'Started again'**
  String get changeResumed;

  /// In the history of a plan: what was done.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get changeStopped;

  /// In the history of a plan. Each is such as "price Rs 50,000, advance Rs 10,000, 10 instalments from 5 Dec 2026".
  ///
  /// In en, this message translates to:
  /// **'Now {now}. Before: {before}.'**
  String changeTerms(String now, String before);

  /// No description provided for @chargeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a late charge'**
  String get chargeAdd;

  /// No description provided for @chargeAdded.
  ///
  /// In en, this message translates to:
  /// **'The late charge is added to what is left.'**
  String get chargeAdded;

  /// No description provided for @chargeMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the late charge'**
  String get chargeMissing;

  /// No description provided for @chargeText.
  ///
  /// In en, this message translates to:
  /// **'You decide the amount: Cash Flow never adds a charge by itself. It is added to what is left, due on the day you choose.'**
  String get chargeText;

  /// No description provided for @chargeZero.
  ///
  /// In en, this message translates to:
  /// **'Write how much the late charge is.'**
  String get chargeZero;

  /// No description provided for @chooseText.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan to see it here.'**
  String get chooseText;

  /// No description provided for @chooseTitle.
  ///
  /// In en, this message translates to:
  /// **'No plan chosen'**
  String get chooseTitle;

  /// The head of a column: when something was paid.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get columnDay;

  /// The head of a column: the number of an instalment.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get columnNumber;

  /// How long something is late.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String daysCount(int days);

  /// No description provided for @deleteHasPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments have been written on this plan. Take them back first, or stop the plan.'**
  String get deleteHasPayments;

  /// No description provided for @deletePlan.
  ///
  /// In en, this message translates to:
  /// **'Delete the plan'**
  String get deletePlan;

  /// Asked before a plan is deleted. The item is what was sold or bought.
  ///
  /// In en, this message translates to:
  /// **'{item} with {name}. Only for one written by mistake.'**
  String deleteText(String item, String name);

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this plan?'**
  String get deleteTitle;

  /// No description provided for @detailsFirst.
  ///
  /// In en, this message translates to:
  /// **'The agreement names both of you. Write yours once: the same details go on every paper.'**
  String get detailsFirst;

  /// No description provided for @detailsFooter.
  ///
  /// In en, this message translates to:
  /// **'Last line of every paper (optional)'**
  String get detailsFooter;

  /// An example in an empty field: the last line of every paper.
  ///
  /// In en, this message translates to:
  /// **'Thank you for paying on time'**
  String get detailsFooterHint;

  /// Under the field of an identity card number.
  ///
  /// In en, this message translates to:
  /// **'Printed only on the agreement.'**
  String get detailsIdCard;

  /// No description provided for @detailsName.
  ///
  /// In en, this message translates to:
  /// **'My name or shop'**
  String get detailsName;

  /// No description provided for @detailsNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter your name or your shop'**
  String get detailsNameMissing;

  /// No description provided for @detailsSaveFirst.
  ///
  /// In en, this message translates to:
  /// **'Save and make the agreement'**
  String get detailsSaveFirst;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'My details for papers'**
  String get detailsTitle;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @discountOptional.
  ///
  /// In en, this message translates to:
  /// **'Discount (optional)'**
  String get discountOptional;

  /// The head of a column, and the label of a field.
  ///
  /// In en, this message translates to:
  /// **'Due day'**
  String get dueDay;

  /// No description provided for @editPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit the plan'**
  String get editPlan;

  /// No description provided for @emptyText.
  ///
  /// In en, this message translates to:
  /// **'Write what you sold or bought and how it is paid. Cash Flow works out every due day, shows who is due and who is late, and makes the agreement and the receipts.'**
  String get emptyText;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Goods or money on instalments'**
  String get emptyTitle;

  /// No description provided for @everyFortnight.
  ///
  /// In en, this message translates to:
  /// **'Every two weeks'**
  String get everyFortnight;

  /// No description provided for @everyMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get everyMonth;

  /// No description provided for @everyWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get everyWeek;

  /// A filter: how many plans are late.
  ///
  /// In en, this message translates to:
  /// **'Late {count}'**
  String filterLate(int count);

  /// All that is left of a plan is paid at once.
  ///
  /// In en, this message translates to:
  /// **'Finish early'**
  String get finish;

  /// The state of a plan, and a heading over such plans.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @finishNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing is left to pay on this plan.'**
  String get finishNothing;

  /// No description provided for @finishText.
  ///
  /// In en, this message translates to:
  /// **'All that is left is paid now, and the plan is finished. Write a discount if you agreed one.'**
  String get finishText;

  /// No description provided for @finishTooMuch.
  ///
  /// In en, this message translates to:
  /// **'The discount is more than what is left.'**
  String get finishTooMuch;

  /// In the form of a plan. "Move the days" is in its menu.
  ///
  /// In en, this message translates to:
  /// **'Payments have been written, so the price of {amount} and its days stay as agreed. To change the days, use Move the days on the plan.'**
  String fixedText(String amount);

  /// Money of a stopped plan that went back.
  ///
  /// In en, this message translates to:
  /// **'Given back'**
  String get givenBack;

  /// In a small box among the instalments: a late charge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get gridCharge;

  /// No description provided for @guarantor.
  ///
  /// In en, this message translates to:
  /// **'Guarantor'**
  String get guarantor;

  /// A message to a guarantor, after "Hello Ali.". The name is that of the customer. With 0 only a late charge is unpaid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{{name}, whose guarantor you are, is late with a late charge: {amount} since {day}.} =1{{name}, whose guarantor you are, is late with 1 instalment: {amount} since {day}.} other{{name}, whose guarantor you are, is late with {count} instalments: {amount} since {day}.}}'**
  String guarantorLate(int count, String name, String amount, String day);

  /// A message to a guarantor, after "Hello Ali.". The name is that of the customer, the item what was sold. With 0 only a late charge is unpaid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{{name}, whose guarantor you are, is late with a late charge for {item}: {amount} since {day}.} =1{{name}, whose guarantor you are, is late with 1 instalment for {item}: {amount} since {day}.} other{{name}, whose guarantor you are, is late with {count} instalments for {item}: {amount} since {day}.}}'**
  String guarantorLateFor(int count, String name, String item, String amount, String day);

  /// A heading in the form of a plan with two guarantors.
  ///
  /// In en, this message translates to:
  /// **'Guarantor {number}'**
  String guarantorNumbered(String number);

  /// No description provided for @guarantorRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this guarantor'**
  String get guarantorRemove;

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

  /// A heading over the plans whose next instalment is more than a week away.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get headLater;

  /// In place of a list, after a search or a filter.
  ///
  /// In en, this message translates to:
  /// **'No plans here.'**
  String get homeNone;

  /// No description provided for @homeSaved.
  ///
  /// In en, this message translates to:
  /// **'The plan is saved.'**
  String get homeSaved;

  /// Over a sum: what is left and not late.
  ///
  /// In en, this message translates to:
  /// **'Still to come'**
  String get homeStillToCome;

  /// On an agreement, beside the number.
  ///
  /// In en, this message translates to:
  /// **'Identity card'**
  String get idCard;

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Instalment'**
  String get instalment;

  /// One payment of a plan, by its place.
  ///
  /// In en, this message translates to:
  /// **'Instalment {number}'**
  String instalmentNumbered(String number);

  /// No description provided for @instalmentPrice.
  ///
  /// In en, this message translates to:
  /// **'Instalment price'**
  String get instalmentPrice;

  /// No description provided for @instalmentPriceHelp.
  ///
  /// In en, this message translates to:
  /// **'The whole price by instalments, with the advance'**
  String get instalmentPriceHelp;

  /// No description provided for @instalments.
  ///
  /// In en, this message translates to:
  /// **'Instalments'**
  String get instalments;

  /// How many payments a plan has, or are late.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 instalment} other{{count} instalments}}'**
  String instalmentsCount(int count);

  /// In the history of a plan, among "price Rs 50,000, advance Rs 10,000".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 instalment from {day}} other{{count} instalments from {day}}}'**
  String instalmentsFromDay(int count, String day);

  /// Which instalments a payment paid. The numbers are such as "3 and 4".
  ///
  /// In en, this message translates to:
  /// **'Instalments {numbers}'**
  String instalmentsListed(String numbers);

  /// Which instalments a payment paid: all from one number to another.
  ///
  /// In en, this message translates to:
  /// **'Instalments {first} to {last}'**
  String instalmentsRange(String first, String last);

  /// How many are left to pay, from which day to which day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 instalment, {from} to {to}} other{{count} instalments, {from} to {to}}}'**
  String instalmentsSpan(int count, String from, String to);

  /// The name of a receipt: money of a stopped plan that went back.
  ///
  /// In en, this message translates to:
  /// **'Money given back'**
  String get kindBack;

  /// The name of a receipt for money I paid, and what was written on a plan.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get kindPayment;

  /// The name of a paper: money I received.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get kindReceipt;

  /// An amount added because a payment came late.
  ///
  /// In en, this message translates to:
  /// **'Late charge'**
  String get lateCharge;

  /// In a list after another thing that was paid, such as "Instalment 3, late charge".
  ///
  /// In en, this message translates to:
  /// **'late charge'**
  String get lateChargeInside;

  /// After "Late:", in the place of how many instalments are late.
  ///
  /// In en, this message translates to:
  /// **'a late charge'**
  String get lateChargeOne;

  /// No description provided for @lateCharges.
  ///
  /// In en, this message translates to:
  /// **'Late charges'**
  String get lateCharges;

  /// Before a sum, and the head of a column: what is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// Before a sum: what is still to be paid after this payment.
  ///
  /// In en, this message translates to:
  /// **'Left after this'**
  String get leftAfter;

  /// Before a sum: the price without the advance.
  ///
  /// In en, this message translates to:
  /// **'Left for the instalments'**
  String get leftForInstalments;

  /// Under the list, over a sum.
  ///
  /// In en, this message translates to:
  /// **'Left in all'**
  String get leftInAll;

  /// Before a sum.
  ///
  /// In en, this message translates to:
  /// **'Left in instalments'**
  String get leftInInstalments;

  /// Under a sum: what is still to be paid on a plan.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get leftInside;

  /// On a paper, before a sum.
  ///
  /// In en, this message translates to:
  /// **'Left to pay'**
  String get leftToPay;

  /// How the money was paid, such as cash or a bank transfer.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get methodTitle;

  /// No description provided for @missingPlan.
  ///
  /// In en, this message translates to:
  /// **'This plan is no longer here.'**
  String get missingPlan;

  /// A heading in the form of a plan, over the day, the reminder and the note.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// In the history of a plan, after the new days: how many instalments there were, and their first and last day.
  ///
  /// In en, this message translates to:
  /// **'Before: {count}, from {from} to {to}.'**
  String moveBefore(int count, String from, String to);

  /// No description provided for @moveDays.
  ///
  /// In en, this message translates to:
  /// **'Move the days'**
  String get moveDays;

  /// Under a sum: what came in, or went out, on a stopped plan.
  ///
  /// In en, this message translates to:
  /// **'{side, select, collect{received} other{paid}}'**
  String movedInside(String side);

  /// How far a plan is paid.
  ///
  /// In en, this message translates to:
  /// **'{side, select, collect{Received {moved} of {total}} other{Paid {moved} of {total}}}'**
  String movedOf(String side, String moved, String total);

  /// No description provided for @moveDone.
  ///
  /// In en, this message translates to:
  /// **'The days are moved. What was agreed before is in the history.'**
  String get moveDone;

  /// Before how many instalments are left, and their first and last day.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get moveNow;

  /// In the history of a plan: the new days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{amount} left, now in 1 instalment from {from} to {to}.} other{{amount} left, now in {count} instalments from {from} to {to}.}}'**
  String moveSaved(int count, String amount, String from, String to);

  /// No description provided for @moveText.
  ///
  /// In en, this message translates to:
  /// **'Payments stay as they were, and the days agreed before stay in the history of the plan.'**
  String get moveText;

  /// No description provided for @namesMissing.
  ///
  /// In en, this message translates to:
  /// **'Everyone in a plan needs a name.'**
  String get namesMissing;

  /// No description provided for @newPlan.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get newPlan;

  /// No description provided for @newPlanAnother.
  ///
  /// In en, this message translates to:
  /// **'Another plan'**
  String get newPlanAnother;

  /// Under a plan that is late: the next instalment.
  ///
  /// In en, this message translates to:
  /// **'Next {amount} on {day}'**
  String nextAmount(String amount, String day);

  /// No description provided for @nextDays.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get nextDays;

  /// On a receipt, before a day and an amount.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get nextDue;

  /// No description provided for @nobodyHere.
  ///
  /// In en, this message translates to:
  /// **'This person is on no plan any more.'**
  String get nobodyHere;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// On a receipt, before what was written.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteTitle;

  /// The title of a page: the plan or the person is not in the account any more.
  ///
  /// In en, this message translates to:
  /// **'Not here'**
  String get notHere;

  /// On a paper, after "Left to pay".
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get nothing;

  /// On a receipt, after "Left to pay".
  ///
  /// In en, this message translates to:
  /// **'Nothing, all paid'**
  String get nothingAllPaid;

  /// In a message, after "Left to pay:".
  ///
  /// In en, this message translates to:
  /// **'nothing, all paid'**
  String get nothingAllPaidInside;

  /// Refused when a plan is stopped.
  ///
  /// In en, this message translates to:
  /// **'{side, select, collect{Only {amount} was received, so no more than that can be given back.} other{Only {amount} was paid, so no more than that can be given back.}}'**
  String onlyGiveBack(String side, String amount);

  /// Under a field: more than that was to be given back.
  ///
  /// In en, this message translates to:
  /// **'{side, select, collect{Only {amount} was received} other{Only {amount} was paid}}'**
  String onlyMoved(String side, String amount);

  /// Read aloud on an arrow beside the name of a person.
  ///
  /// In en, this message translates to:
  /// **'Open their page'**
  String get openTheirPage;

  /// A warning on a plan.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than the plan was written, probably on two devices. Check the payments, and take one back if it is there twice.'**
  String overText(String amount);

  /// In the corner of a paper with more than one page, after its number or day.
  ///
  /// In en, this message translates to:
  /// **'{what}, page {page} of {pages}'**
  String pageOf(String what, int page, int pages);

  /// On a plan. What is late is such as "2 instalments, Rs 5,000, 12 days".
  ///
  /// In en, this message translates to:
  /// **'Late: {what}, since {day}'**
  String paneLate(String what, String day);

  /// No description provided for @paneMore.
  ///
  /// In en, this message translates to:
  /// **'More for this plan'**
  String get paneMore;

  /// On a plan: the next instalment. When is such as "Due in 3 days".
  ///
  /// In en, this message translates to:
  /// **'{amount} on {day}. {when}'**
  String paneNext(String amount, String day, String when);

  /// In a list after another thing that was paid, such as "Instalment 3, part of instalment 4".
  ///
  /// In en, this message translates to:
  /// **'part of instalment {number}'**
  String partInside(String number);

  /// What a payment paid.
  ///
  /// In en, this message translates to:
  /// **'Part of instalment {number}'**
  String partStart(String number);

  /// Someone in the account has the name that was typed.
  ///
  /// In en, this message translates to:
  /// **'There is already a {name}.'**
  String partyExists(String name);

  /// Someone in the account has the name that was typed.
  ///
  /// In en, this message translates to:
  /// **'There is already a {name}, {phone}.'**
  String partyExistsPhone(String name, String phone);

  /// Under the field of an identity card number.
  ///
  /// In en, this message translates to:
  /// **'Printed only on the agreement you both sign.'**
  String get partyIdCard;

  /// A button: the person of that name is meant.
  ///
  /// In en, this message translates to:
  /// **'It is them'**
  String get partyIsThem;

  /// A button: opens the fields for these.
  ///
  /// In en, this message translates to:
  /// **'Identity card, address, email'**
  String get partyMore;

  /// Another name was typed over the one of a person.
  ///
  /// In en, this message translates to:
  /// **'This is no longer {name}, so their details are cleared.'**
  String partyNotThem(String name);

  /// A button: only the spelling of the name was changed.
  ///
  /// In en, this message translates to:
  /// **'Still them'**
  String get partyStillThem;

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

  /// Under the amount of a payment.
  ///
  /// In en, this message translates to:
  /// **'{amount} is due now'**
  String payDueNow(String amount);

  /// No description provided for @payEnough.
  ///
  /// In en, this message translates to:
  /// **'That is more than what is left of this plan.'**
  String get payEnough;

  /// A button with an amount: all that is left of the plan.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get payEverything;

  /// Before a sum, when a plan is stopped.
  ///
  /// In en, this message translates to:
  /// **'I keep'**
  String get payKeep;

  /// Under the amount of a payment.
  ///
  /// In en, this message translates to:
  /// **'{amount} left in all'**
  String payLeftInAll(String amount);

  /// A heading on a statement.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// A heading on a plan: money I paid.
  ///
  /// In en, this message translates to:
  /// **'Payments made'**
  String get paymentsMade;

  /// A heading on a plan: money that came in.
  ///
  /// In en, this message translates to:
  /// **'Payments received'**
  String get paymentsReceived;

  /// No description provided for @payMissingPaid.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount paid'**
  String get payMissingPaid;

  /// No description provided for @payMissingReceived.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount received'**
  String get payMissingReceived;

  /// Under the first instalments a payment pays: how many others.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String payMore(int count);

  /// A button with an amount.
  ///
  /// In en, this message translates to:
  /// **'Next instalment'**
  String get payNextInstalment;

  /// Before a sum, when a plan is stopped.
  ///
  /// In en, this message translates to:
  /// **'No longer owed'**
  String get payNoLongerOwed;

  /// No description provided for @payNone.
  ///
  /// In en, this message translates to:
  /// **'No plan has anything left to pay.'**
  String get payNone;

  /// An example in an empty field: a note of a payment.
  ///
  /// In en, this message translates to:
  /// **'A reference'**
  String get payNoteHint;

  /// No description provided for @payNotFound.
  ///
  /// In en, this message translates to:
  /// **'No running plan is found.'**
  String get payNotFound;

  /// Over the instalments a payment pays.
  ///
  /// In en, this message translates to:
  /// **'The oldest first'**
  String get payOldest;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get payOn;

  /// No description provided for @payOne.
  ///
  /// In en, this message translates to:
  /// **'Pay an instalment'**
  String get payOne;

  /// A button with an amount.
  ///
  /// In en, this message translates to:
  /// **'One instalment'**
  String get payOneInstalment;

  /// Before a sum, when a plan is stopped.
  ///
  /// In en, this message translates to:
  /// **'I have paid'**
  String get payPaidUntilNow;

  /// An instalment of which a payment pays a part. The first is such as "Instalment 3".
  ///
  /// In en, this message translates to:
  /// **'{instalment}, {day} (part)'**
  String payPart(String instalment, String day);

  /// No description provided for @payReceive.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get payReceive;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get payReceivedOn;

  /// On a receipt, before the instalments the money is for.
  ///
  /// In en, this message translates to:
  /// **'Pays'**
  String get pays;

  /// Under a field with an amount.
  ///
  /// In en, this message translates to:
  /// **'More than is left: at most {amount}'**
  String payTooMuch(String amount);

  /// Before a sum.
  ///
  /// In en, this message translates to:
  /// **'To pay now'**
  String get payToPay;

  /// Before a sum.
  ///
  /// In en, this message translates to:
  /// **'To receive now'**
  String get payToReceive;

  /// Under the money that is given back when a plan is stopped.
  ///
  /// In en, this message translates to:
  /// **'{side, select, collect{{amount} was received until now} other{{amount} was paid until now}}'**
  String payUntilNow(String side, String amount);

  /// A button with an amount.
  ///
  /// In en, this message translates to:
  /// **'All that is due'**
  String get payWhatIsDue;

  /// No description provided for @payZero.
  ///
  /// In en, this message translates to:
  /// **'Write how much it was.'**
  String get payZero;

  /// Under the name of a person, after how many plans they have: for how many plans of others they stand.
  ///
  /// In en, this message translates to:
  /// **'guarantor of {count}'**
  String personGuarantorOf(int count);

  /// Under the name of a person.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 plan} other{{count} plans}}'**
  String personPlans(int count);

  /// A heading over the plans of others this person is a guarantor of.
  ///
  /// In en, this message translates to:
  /// **'Guarantor of'**
  String get personStandsFor;

  /// No description provided for @personTheirs.
  ///
  /// In en, this message translates to:
  /// **'Their plans'**
  String get personTheirs;

  /// Under a sum: what I still pay this person.
  ///
  /// In en, this message translates to:
  /// **'left to pay'**
  String get personToPay;

  /// Under a sum: what this person still pays me.
  ///
  /// In en, this message translates to:
  /// **'left to receive'**
  String get personToReceive;

  /// The title of a page when the plan is not known.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get plan;

  /// A heading in the form of a plan.
  ///
  /// In en, this message translates to:
  /// **'What it is for'**
  String get planFor;

  /// The label of a field: what is sold or bought.
  ///
  /// In en, this message translates to:
  /// **'Thing (optional)'**
  String get planItem;

  /// Examples in an empty field: what is sold or bought.
  ///
  /// In en, this message translates to:
  /// **'A phone, a motorbike, a plot'**
  String get planItemHint;

  /// No description provided for @planNamesNeeded.
  ///
  /// In en, this message translates to:
  /// **'A name is needed.'**
  String get planNamesNeeded;

  /// No description provided for @planNote.
  ///
  /// In en, this message translates to:
  /// **'Terms or a note (optional)'**
  String get planNote;

  /// No description provided for @planNoteHelp.
  ///
  /// In en, this message translates to:
  /// **'Printed on the agreement'**
  String get planNoteHelp;

  /// No description provided for @planRed.
  ///
  /// In en, this message translates to:
  /// **'Look at what is marked in red.'**
  String get planRed;

  /// Before a number: how many plans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get plans;

  /// No description provided for @planSave.
  ///
  /// In en, this message translates to:
  /// **'Save the plan'**
  String get planSave;

  /// No description provided for @planSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial number (optional)'**
  String get planSerial;

  /// Examples in an empty field: the serial number of a thing.
  ///
  /// In en, this message translates to:
  /// **'An IMEI, an engine or a chassis number'**
  String get planSerialHint;

  /// In place of what was sold or bought, when it was not written.
  ///
  /// In en, this message translates to:
  /// **'Instalment plan'**
  String get planTitle;

  /// A heading over what was agreed.
  ///
  /// In en, this message translates to:
  /// **'The plan'**
  String get planWhole;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @priceAdvanceOptional.
  ///
  /// In en, this message translates to:
  /// **'Advance paid now (optional)'**
  String get priceAdvanceOptional;

  /// A heading in the form of a plan.
  ///
  /// In en, this message translates to:
  /// **'The advance paid'**
  String get priceAdvancePaid;

  /// A heading in the form of a plan.
  ///
  /// In en, this message translates to:
  /// **'The advance received'**
  String get priceAdvanceReceived;

  /// No description provided for @priceMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the instalment price'**
  String get priceMissing;

  /// Before a sum: what instalments cost me more.
  ///
  /// In en, this message translates to:
  /// **'More than the cash price'**
  String get priceMoreThanCash;

  /// Under the advance: it is as much as the price.
  ///
  /// In en, this message translates to:
  /// **'Nothing is left to pay by instalments'**
  String get priceNothingLeft;

  /// Before a sum.
  ///
  /// In en, this message translates to:
  /// **'Profit of this plan'**
  String get priceProfit;

  /// No description provided for @priceStays.
  ///
  /// In en, this message translates to:
  /// **'Payments have been written on this plan, so its price stays. To change the days, use Move the days.'**
  String get priceStays;

  /// No description provided for @priceWholeAdvance.
  ///
  /// In en, this message translates to:
  /// **'The advance is the whole price, so nothing is left to pay by instalments.'**
  String get priceWholeAdvance;

  /// No description provided for @priceZero.
  ///
  /// In en, this message translates to:
  /// **'Write the instalment price.'**
  String get priceZero;

  /// No description provided for @receiptAdvanceFixed.
  ///
  /// In en, this message translates to:
  /// **'The advance is part of the plan. Change it with Edit.'**
  String get receiptAdvanceFixed;

  /// Over a late charge that was written, with the name of the person.
  ///
  /// In en, this message translates to:
  /// **'Late charge, {name}'**
  String receiptCharge(String name);

  /// In a list under a payment, after its day and how it was paid.
  ///
  /// In en, this message translates to:
  /// **'discount {amount}'**
  String receiptDiscount(String amount);

  /// No description provided for @receiptGone.
  ///
  /// In en, this message translates to:
  /// **'This payment no longer counts.'**
  String get receiptGone;

  /// The title in place of a receipt whose payment was taken back.
  ///
  /// In en, this message translates to:
  /// **'Taken back'**
  String get receiptGoneTitle;

  /// Under a receipt: the payment is in a cash book too.
  ///
  /// In en, this message translates to:
  /// **'{way, select, cashIn{Also a Cash In line in {book}.} other{Also a Cash Out line in {book}.}}'**
  String receiptLine(String way, String book);

  /// Under a receipt: the payment was in a cash book too.
  ///
  /// In en, this message translates to:
  /// **'{way, select, cashIn{Its Cash In line was deleted in {book}.} other{Its Cash Out line was deleted in {book}.}}'**
  String receiptLineGone(String way, String book);

  /// No description provided for @receiptSend.
  ///
  /// In en, this message translates to:
  /// **'Receipt: send, print or save'**
  String get receiptSend;

  /// Money that came in, before a sum and as the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @refusedAdvance.
  ///
  /// In en, this message translates to:
  /// **'The advance is part of the plan. Change it with Edit the plan.'**
  String get refusedAdvance;

  /// No description provided for @refusedStopped.
  ///
  /// In en, this message translates to:
  /// **'This plan is stopped.'**
  String get refusedStopped;

  /// No description provided for @refusedStoppedFirst.
  ///
  /// In en, this message translates to:
  /// **'This plan is stopped. Press Start again first.'**
  String get refusedStoppedFirst;

  /// A reminder: what is due today, then what is late.
  ///
  /// In en, this message translates to:
  /// **'{today}. {late}'**
  String remindBoth(String today, String late);

  /// A choice: when I am reminded of an instalment I pay.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{The day before} other{{days} days before}}'**
  String remindDays(int days);

  /// A button, before how many: sends a message to all with an instalment today.
  ///
  /// In en, this message translates to:
  /// **'Remind due today'**
  String get remindDueToday;

  /// A button, before how many: sends a message to all who are late.
  ///
  /// In en, this message translates to:
  /// **'Remind late'**
  String get remindLate;

  /// A reminder: late charges whose day has passed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 late charge late, {amount}} other{{count} late charges late, {amount}}}'**
  String remindLateCharges(int count, String amount);

  /// A reminder: instalments whose day has passed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 instalment late, {amount}} other{{count} instalments late, {amount}}}'**
  String remindLateInstalments(int count, String amount);

  /// Over the choices when I am reminded.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get remindMe;

  /// A reminder of an instalment I pay. When is such as "Due in 3 days".
  ///
  /// In en, this message translates to:
  /// **'{when}: {amount} to {name}'**
  String remindPay(String when, String amount, String name);

  /// A reminder of an instalment I pay. When is such as "Due in 3 days", the item what was bought.
  ///
  /// In en, this message translates to:
  /// **'{when}: {amount} to {name} for {item}'**
  String remindPayFor(String when, String amount, String name, String item);

  /// A reminder: late charges that are due today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 late charge due today, {amount}} other{{count} late charges due today, {amount}}}'**
  String remindTodayCharges(int count, String amount);

  /// A reminder: instalments that are due today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 instalment due today, {amount}} other{{count} instalments due today, {amount}}}'**
  String remindTodayInstalments(int count, String amount);

  /// No description provided for @reportComingNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing is still to come.'**
  String get reportComingNone;

  /// Over a table: what I still pay, by month.
  ///
  /// In en, this message translates to:
  /// **'Due from me'**
  String get reportDueFromMe;

  /// Over a table: what others still pay me, by month.
  ///
  /// In en, this message translates to:
  /// **'Due to me'**
  String get reportDueToMe;

  /// Under the title of a report: the first day it shows.
  ///
  /// In en, this message translates to:
  /// **'From {day}'**
  String reportFrom(String day);

  /// Before a sum: what I still pay.
  ///
  /// In en, this message translates to:
  /// **'From me'**
  String get reportFromMe;

  /// Before a sum: the profit of the plans with a cash price.
  ///
  /// In en, this message translates to:
  /// **'Known profit'**
  String get reportKnownProfit;

  /// No description provided for @reportLateNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody is late.'**
  String get reportLateNone;

  /// No description provided for @reportLateNoneMine.
  ///
  /// In en, this message translates to:
  /// **'You are not late with anything.'**
  String get reportLateNoneMine;

  /// Before a sum: what is late is not counted in the months to come.
  ///
  /// In en, this message translates to:
  /// **'Late, not in here'**
  String get reportLateNotHere;

  /// In place of a table: no money was due or came in then.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {period}.'**
  String reportNothingIn(String period);

  /// No description provided for @reportPlansNone.
  ///
  /// In en, this message translates to:
  /// **'No plans yet.'**
  String get reportPlansNone;

  /// No description provided for @reportProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get reportProfit;

  /// The head of a column: the day someone is late from.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get reportSince;

  /// Before a sum, and the head of a column: what was due and is not paid.
  ///
  /// In en, this message translates to:
  /// **'Still late'**
  String get reportStillLate;

  /// Before a sum: what others still pay me.
  ///
  /// In en, this message translates to:
  /// **'To me'**
  String get reportToMe;

  /// The head of a column: the person I pay.
  ///
  /// In en, this message translates to:
  /// **'To whom'**
  String get reportToWhom;

  /// The head of a column: the person who pays me.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get reportWho;

  /// A button: a stopped plan counts again.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get resume;

  /// Asked before a stopped plan is started again, after what is owed.
  ///
  /// In en, this message translates to:
  /// **'The {amount} given back is taken off, with its cash book line.'**
  String resumeBack(String amount);

  /// Asked before a stopped plan is started again.
  ///
  /// In en, this message translates to:
  /// **'{amount} is owed again on the days agreed.'**
  String resumeText(String amount);

  /// No description provided for @resumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Start this plan again?'**
  String get resumeTitle;

  /// The state of a plan: it is being paid and nothing is late.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get running;

  /// No description provided for @scheduleAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get scheduleAmountMissing;

  /// The label of a field: the number of instalments.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get scheduleCount;

  /// No description provided for @scheduleCountMissing.
  ///
  /// In en, this message translates to:
  /// **'How many?'**
  String get scheduleCountMissing;

  /// The label of a field, after the one for how many: the amount of each instalment.
  ///
  /// In en, this message translates to:
  /// **'or each one'**
  String get scheduleEach;

  /// No description provided for @scheduleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write how many instalments, or how much each one is.'**
  String get scheduleEmpty;

  /// No description provided for @scheduleFirst.
  ///
  /// In en, this message translates to:
  /// **'First due day'**
  String get scheduleFirst;

  /// A button: the last instalment takes what is short or too much.
  ///
  /// In en, this message translates to:
  /// **'Fix the last one'**
  String get scheduleFix;

  /// No description provided for @scheduleHelp.
  ///
  /// In en, this message translates to:
  /// **'Press a line to change its day or amount.'**
  String get scheduleHelp;

  /// Under the number of instalments, or the amount of each.
  ///
  /// In en, this message translates to:
  /// **'This amount cannot be split like that. At most {count} instalments.'**
  String scheduleImpossible(int count);

  /// After a number in a field: how many, when there is one every two weeks.
  ///
  /// In en, this message translates to:
  /// **'instalments'**
  String get scheduleInstalments;

  /// After a number in a field: how many, when there is one every month.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get scheduleMonths;

  /// No description provided for @scheduleNoAmount.
  ///
  /// In en, this message translates to:
  /// **'Every instalment needs an amount.'**
  String get scheduleNoAmount;

  /// They come to less than the price.
  ///
  /// In en, this message translates to:
  /// **'The instalments are {amount} short.'**
  String scheduleShort(String amount);

  /// A button under a list that is cut short.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String scheduleShowMore(int count);

  /// They come to more than the price.
  ///
  /// In en, this message translates to:
  /// **'The instalments are {amount} too much.'**
  String scheduleTooMuch(String amount);

  /// After a number in a field: how many, when there is one every week.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get scheduleWeeks;

  /// No description provided for @scheduleWrongLeft.
  ///
  /// In en, this message translates to:
  /// **'The instalments do not add up to what is left.'**
  String get scheduleWrongLeft;

  /// No description provided for @scheduleWrongPrice.
  ///
  /// In en, this message translates to:
  /// **'The instalments do not add up to the price.'**
  String get scheduleWrongPrice;

  /// In an empty search field. The thing is what was sold or bought.
  ///
  /// In en, this message translates to:
  /// **'Name, phone, thing or serial number'**
  String get searchHint;

  /// No description provided for @seller.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get seller;

  /// On a paper, before the number.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get serialNumber;

  /// A plan whose instalments come to me.
  ///
  /// In en, this message translates to:
  /// **'I collect'**
  String get sideCollect;

  /// No description provided for @sideCollectText.
  ///
  /// In en, this message translates to:
  /// **'I sold something and receive the instalments.'**
  String get sideCollectText;

  /// A plan whose instalments I pay.
  ///
  /// In en, this message translates to:
  /// **'I pay'**
  String get sidePay;

  /// No description provided for @sidePayText.
  ///
  /// In en, this message translates to:
  /// **'I bought something and pay the instalments.'**
  String get sidePayText;

  /// A heading in the form of a plan.
  ///
  /// In en, this message translates to:
  /// **'Who pays me'**
  String get sideWhoCollect;

  /// A heading in the form of a plan.
  ///
  /// In en, this message translates to:
  /// **'Who I pay'**
  String get sideWhoPay;

  /// On the agreement, over where both sign.
  ///
  /// In en, this message translates to:
  /// **'The buyer pays each instalment on or before its due day.'**
  String get signText;

  /// How far a plan is, such as Running or Finished.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// A button, and the name of a paper: every due day and every payment.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get statement;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop the plan'**
  String get stop;

  /// No description provided for @stopBack.
  ///
  /// In en, this message translates to:
  /// **'Money given back (optional)'**
  String get stopBack;

  /// In the history of a plan that was stopped.
  ///
  /// In en, this message translates to:
  /// **'{amount} given back'**
  String stopBackSaved(String amount);

  /// No description provided for @stopDone.
  ///
  /// In en, this message translates to:
  /// **'The plan is stopped.'**
  String get stopDone;

  /// The label of a day: the one of a late charge.
  ///
  /// In en, this message translates to:
  /// **'Due on'**
  String get stopDueOn;

  /// An example in an empty field: why a plan was stopped.
  ///
  /// In en, this message translates to:
  /// **'The phone was brought back'**
  String get stopNoteHint;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Stopped on'**
  String get stopOn;

  /// The state of a plan, and a heading over such plans: it ended before it was paid.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get stopped;

  /// Under a plan that was stopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped on {day}'**
  String stoppedOn(String day);

  /// No description provided for @stopText.
  ///
  /// In en, this message translates to:
  /// **'For goods brought back, or a plan both of you ended. The rest is no longer owed, and nothing more is reminded. You can start it again.'**
  String get stopText;

  /// A button: a payment no longer counts.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get takeBack;

  /// Asked before a payment is taken back, after what happens to the plan. The book is a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its line in {book} goes too.'**
  String takeBackLine(String book);

  /// Asked before a payment is taken back.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {day} no longer counts, and it is left to pay again.'**
  String takeBackText(String amount, String day);

  /// No description provided for @takeBackThis.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment'**
  String get takeBackThis;

  /// No description provided for @takeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment?'**
  String get takeBackTitle;

  /// A button: a late charge no longer counts.
  ///
  /// In en, this message translates to:
  /// **'Take off'**
  String get takeOff;

  /// Asked before a late charge is taken off.
  ///
  /// In en, this message translates to:
  /// **'{amount} is no longer owed.'**
  String takeOffText(String amount);

  /// No description provided for @takeOffThis.
  ///
  /// In en, this message translates to:
  /// **'Take off this late charge'**
  String get takeOffThis;

  /// No description provided for @takeOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Take off this late charge?'**
  String get takeOffTitle;

  /// A button: sends a message to those who stand for the customer. The number is not shown in English.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Tell the guarantor} other{Tell the guarantors}}'**
  String tellGuarantors(int count);

  /// In the history of a plan, between the price and the instalments.
  ///
  /// In en, this message translates to:
  /// **'advance {amount}'**
  String termsAdvance(String amount);

  /// In the history of a plan, after "Now" or "Before:".
  ///
  /// In en, this message translates to:
  /// **'price {amount}'**
  String termsPrice(String amount);

  /// What a payment was for.
  ///
  /// In en, this message translates to:
  /// **'The advance'**
  String get theAdvance;

  /// What a late charge did.
  ///
  /// In en, this message translates to:
  /// **'Added to what is left'**
  String get theCharge;

  /// Why money was given back.
  ///
  /// In en, this message translates to:
  /// **'The plan was stopped'**
  String get theStop;

  /// A filter: plans with an instalment in the next 7 days.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// In a list, before how many days: how many instalments of a plan are late.
  ///
  /// In en, this message translates to:
  /// **'{count} late'**
  String tileLate(int count);

  /// The head of a column: what was written on a plan.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get whatTitle;

  /// On a receipt for money that went out.
  ///
  /// In en, this message translates to:
  /// **'Paid to {name}'**
  String whoPaid(String name);

  /// On a receipt for money that came in.
  ///
  /// In en, this message translates to:
  /// **'Received from {name}'**
  String whoReceived(String name);

  /// No description provided for @whyOptional.
  ///
  /// In en, this message translates to:
  /// **'Why (optional)'**
  String get whyOptional;

  /// On a statement, under the money that was received or paid.
  ///
  /// In en, this message translates to:
  /// **'with an advance of {amount}'**
  String withAdvance(String amount);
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
