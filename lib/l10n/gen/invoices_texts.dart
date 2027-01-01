import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'invoices_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of InvoicesTexts
/// returned by `InvoicesTexts.of(context)`.
///
/// Applications need to include `InvoicesTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/invoices_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: InvoicesTexts.localizationsDelegates,
///   supportedLocales: InvoicesTexts.supportedLocales,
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
/// be consistent with the languages listed in the InvoicesTexts.supportedLocales
/// property.
abstract class InvoicesTexts {
  InvoicesTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static InvoicesTexts of(BuildContext context) {
    return Localizations.of<InvoicesTexts>(context, InvoicesTexts)!;
  }

  static const LocalizationsDelegate<InvoicesTexts> delegate = _InvoicesTextsDelegate();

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

  /// The head of a group of invoices: how long ago they were due.
  ///
  /// In en, this message translates to:
  /// **'1 to 30 days late'**
  String get age30;

  /// The head of a group of invoices: how long ago they were due.
  ///
  /// In en, this message translates to:
  /// **'31 to 60 days late'**
  String get age60;

  /// The head of a group of invoices: how long ago they were due.
  ///
  /// In en, this message translates to:
  /// **'61 to 90 days late'**
  String get age90;

  /// The head of a group of invoices: how long ago they were due.
  ///
  /// In en, this message translates to:
  /// **'More than 90 days late'**
  String get ageMore;

  /// The head of a group of invoices, and the money of them: their day has not come.
  ///
  /// In en, this message translates to:
  /// **'Not yet due'**
  String get ageNotDue;

  /// A message to a customer who owes on more than one invoice. The numbers are such as "INV-1, INV-2".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Hello {name}, a reminder that {amount} is still owed to {business} on {count} invoices ({numbers}). Thank you.}}'**
  String askAll(int count, String name, String amount, String business, String numbers);

  /// A message to a customer, when the business has no name.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder that invoice {number}, {amount}, is due on {day}. Thank you.'**
  String askDue(String name, String number, String amount, String day);

  /// A message to a customer.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder that invoice {number} from {business}, {amount}, is due on {day}. Thank you.'**
  String askDueFrom(String name, String number, String business, String amount, String day);

  /// A message to a customer, when the business has no name.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder that invoice {number}, {amount}, was due on {day} and is still unpaid. Please pay it at your earliest. Thank you.'**
  String askLate(String name, String number, String amount, String day);

  /// A message to a customer.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder that invoice {number} from {business}, {amount}, was due on {day} and is still unpaid. Please pay it at your earliest. Thank you.'**
  String askLateFrom(String name, String number, String business, String amount, String day);

  /// A line of an invoice: what is left of the total after what was paid.
  ///
  /// In en, this message translates to:
  /// **'Balance due'**
  String get balanceDue;

  /// The label of an amount: all invoices of a customer.
  ///
  /// In en, this message translates to:
  /// **'Billed'**
  String get billed;

  /// A button: the invoice no longer counts.
  ///
  /// In en, this message translates to:
  /// **'Cancel invoice'**
  String get cancelInvoice;

  /// How an invoice stands: it no longer counts.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// One of the facts of an invoice, after "Dated 1 March" and "due 15 March".
  ///
  /// In en, this message translates to:
  /// **'cancelled {day}'**
  String cancelledOn(String day);

  /// Asked before an invoice is cancelled.
  ///
  /// In en, this message translates to:
  /// **'It stays in the list with its number, and leaves every total. The number is not given again.'**
  String get cancelText;

  /// A question, before an invoice is cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancel invoice {number}?'**
  String cancelTitle(String number);

  /// Saved as the note of a Cash In in a cash book: the invoices that a payment was for. The numbers are such as "INV-1, INV-2".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Invoice {numbers}: {customer}} other{Invoices {numbers}: {customer}}}'**
  String cashNote(int count, String numbers, String customer);

  /// As cashNote, with the note of the payment after it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Invoice {numbers}: {customer}, {note}} other{Invoices {numbers}: {customer}, {note}}}'**
  String cashNoteMore(int count, String numbers, String customer, String note);

  /// A warning about an invoice.
  ///
  /// In en, this message translates to:
  /// **'Same number as another invoice'**
  String get clash;

  /// No description provided for @clashText.
  ///
  /// In en, this message translates to:
  /// **'Same number as another invoice: both were issued on different devices while offline.'**
  String get clashText;

  /// Who an invoice is for.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// Under the name of a customer: how many invoices they were sent, and what they come to.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} invoices, {amount} billed}}'**
  String customerBilled(int count, String amount);

  /// A button: what is known of a customer.
  ///
  /// In en, this message translates to:
  /// **'Edit name, phone and email'**
  String get customerEdit;

  /// No description provided for @customerGone.
  ///
  /// In en, this message translates to:
  /// **'This customer is no longer here.'**
  String get customerGone;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @customersNone.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get customersNone;

  /// No description provided for @customersNoneText.
  ///
  /// In en, this message translates to:
  /// **'A customer is added with their first invoice.'**
  String get customersNoneText;

  /// The first of the facts of an invoice: its own day.
  ///
  /// In en, this message translates to:
  /// **'Dated {day}'**
  String datedOn(String day);

  /// No description provided for @deleteEstimate.
  ///
  /// In en, this message translates to:
  /// **'Delete estimate'**
  String get deleteEstimate;

  /// Asked before an estimate is deleted.
  ///
  /// In en, this message translates to:
  /// **'It goes altogether. It never had a number.'**
  String get deleteEstimateText;

  /// No description provided for @deleteEstimateTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this estimate?'**
  String get deleteEstimateTitle;

  /// A line of an invoice, and the label of a field: what is taken off the price.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// A line of an invoice: what is taken off the price.
  ///
  /// In en, this message translates to:
  /// **'Discount {percent}%'**
  String discountOf(String percent);

  /// One of the facts of an invoice, after its own day or under its amount: the day by which it is to be paid.
  ///
  /// In en, this message translates to:
  /// **'due {day}'**
  String dueOn(String day);

  /// A paper that says what a job would cost, before there is an invoice.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get estimate;

  /// No description provided for @formCustomerMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer\'s name'**
  String get formCustomerMissing;

  /// A choice: how long after its own day an invoice is due.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} days}}'**
  String formDays(int count);

  /// The title of a form.
  ///
  /// In en, this message translates to:
  /// **'Edit invoice {number}'**
  String formEdit(String number);

  /// The title of a form.
  ///
  /// In en, this message translates to:
  /// **'Edit estimate'**
  String get formEditEstimate;

  /// A button: saves an invoice and gives it its number.
  ///
  /// In en, this message translates to:
  /// **'Issue invoice'**
  String get formIssue;

  /// The label of a field: what was sold or done. The value is the number of the line, such as 1.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: what'**
  String formLine(String line);

  /// No description provided for @formLineAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a line'**
  String get formLineAdd;

  /// No description provided for @formLineMissing.
  ///
  /// In en, this message translates to:
  /// **'Add at least one line'**
  String get formLineMissing;

  /// No description provided for @formLineNoQuantity.
  ///
  /// In en, this message translates to:
  /// **'Each line needs a quantity above zero'**
  String get formLineNoQuantity;

  /// No description provided for @formLineRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this line'**
  String get formLineRemove;

  /// A heading: what an invoice is for.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get formLines;

  /// Under the title of a form: the number that the next invoice will have.
  ///
  /// In en, this message translates to:
  /// **'Next number {number}'**
  String formNext(String number);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Note for the customer'**
  String get formNote;

  /// An example of a note on an invoice.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your business'**
  String get formNoteHint;

  /// A choice: an invoice is due on its own day.
  ///
  /// In en, this message translates to:
  /// **'On receipt'**
  String get formOnReceipt;

  /// No description provided for @formSaveEstimate.
  ///
  /// In en, this message translates to:
  /// **'Save as estimate'**
  String get formSaveEstimate;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Discount and tax'**
  String get formSums;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Tax percent (worked out after the discount)'**
  String get formTax;

  /// A title, when an invoice or a customer was deleted.
  ///
  /// In en, this message translates to:
  /// **'Not here'**
  String get goneTitle;

  /// No description provided for @guideAdd.
  ///
  /// In en, this message translates to:
  /// **'Press here to make your first invoice.'**
  String get guideAdd;

  /// No description provided for @guideCustomer.
  ///
  /// In en, this message translates to:
  /// **'Type who the invoice is for.'**
  String get guideCustomer;

  /// No description provided for @guideInvoice.
  ///
  /// In en, this message translates to:
  /// **'Here is your invoice, with what is owed. Press it to send it as a PDF.'**
  String get guideInvoice;

  /// No description provided for @guideIssue.
  ///
  /// In en, this message translates to:
  /// **'Press to give the invoice its number and save it.'**
  String get guideIssue;

  /// No description provided for @guideLine.
  ///
  /// In en, this message translates to:
  /// **'Type what you sold or did, how many, and the price of one. The total is worked out for you.'**
  String get guideLine;

  /// No description provided for @guideReceive.
  ///
  /// In en, this message translates to:
  /// **'When the customer pays, press here. It can be a part or all of it.'**
  String get guideReceive;

  /// Shown when the mouse rests on New invoice. Ctrl+N is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Make an invoice or estimate (Ctrl+N)'**
  String get homeAddHint;

  /// A choice above the list: all invoices, and how many there are.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String homeAll(int count);

  /// Under a choice that fits no invoice.
  ///
  /// In en, this message translates to:
  /// **'No invoices here.'**
  String get homeEmpty;

  /// A choice above the list, with how many there are.
  ///
  /// In en, this message translates to:
  /// **'Estimates {count}'**
  String homeEstimates(int count);

  /// After what is owed in all: what of it is late.
  ///
  /// In en, this message translates to:
  /// **'{amount} overdue'**
  String homeLate(String amount);

  /// A button, when there is no invoice yet.
  ///
  /// In en, this message translates to:
  /// **'Make an invoice'**
  String get homeMake;

  /// No description provided for @homeNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No invoice matches.'**
  String get homeNoMatch;

  /// A title: no invoice fits what was typed or chosen.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get homeNothing;

  /// No description provided for @homeNothingOwed.
  ///
  /// In en, this message translates to:
  /// **'No invoice is owed.'**
  String get homeNothingOwed;

  /// A choice above the list, with how many there are.
  ///
  /// In en, this message translates to:
  /// **'Overdue {count}'**
  String homeOverdue(int count);

  /// A heading: what all customers still have to pay.
  ///
  /// In en, this message translates to:
  /// **'Owed to you'**
  String get homeOwed;

  /// Under what is owed in all. The month is such as "March 2027", the other two are amounts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 customer owes. In {month}: {invoiced} invoiced, {received} received.} other{{count} customers owe. In {month}: {invoiced} invoiced, {received} received.}}'**
  String homeOwing(int count, String month, String invoiced, String received);

  /// A choice above the list, with how many there are.
  ///
  /// In en, this message translates to:
  /// **'Paid {count}'**
  String homePaid(int count);

  /// No description provided for @homePaidUp.
  ///
  /// In en, this message translates to:
  /// **'Every invoice is paid.'**
  String get homePaidUp;

  /// Shown when the mouse rests on Receive payment. Ctrl+I is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Record money received (Ctrl+I)'**
  String get homeReceiveHint;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by customer or number'**
  String get homeSearch;

  /// A title, when there is no invoice yet.
  ///
  /// In en, this message translates to:
  /// **'Bill your customers'**
  String get homeStart;

  /// No description provided for @homeStartText.
  ///
  /// In en, this message translates to:
  /// **'Make an invoice with its lines, discount and tax, and send it as a PDF. See who has paid, who is late, and receive part or all of it.'**
  String get homeStartText;

  /// A choice above the list, with how many there are.
  ///
  /// In en, this message translates to:
  /// **'Unpaid {count}'**
  String homeUnpaid(int count);

  /// A paper that asks a customer for money.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// The label of an amount, and the head of a column: what the invoices come to.
  ///
  /// In en, this message translates to:
  /// **'Invoiced'**
  String get invoiced;

  /// No description provided for @invoiceGone.
  ///
  /// In en, this message translates to:
  /// **'This invoice is no longer here.'**
  String get invoiceGone;

  /// A button, and the title of a form.
  ///
  /// In en, this message translates to:
  /// **'New invoice'**
  String get invoiceNew;

  /// The name of one invoice, such as "Invoice INV-12".
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}'**
  String invoiceOf(String number);

  /// A heading, and the head of a column: how many.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoices;

  /// No description provided for @invoicesNone.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet.'**
  String get invoicesNone;

  /// A button: an estimate becomes an invoice and gets its number.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get issue;

  /// Asked before an estimate becomes an invoice.
  ///
  /// In en, this message translates to:
  /// **'It becomes invoice {number}, counts in the totals and is due on {day}.'**
  String issueText(String number, String day);

  /// No description provided for @issueTitle.
  ///
  /// In en, this message translates to:
  /// **'Issue this invoice?'**
  String get issueTitle;

  /// No description provided for @itemEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get itemEdit;

  /// An example of something that is billed often.
  ///
  /// In en, this message translates to:
  /// **'Logo design'**
  String get itemNameHint;

  /// No description provided for @itemNew.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get itemNew;

  /// Things that are billed often, with their price.
  ///
  /// In en, this message translates to:
  /// **'Saved items'**
  String get items;

  /// A title, when nothing is saved yet.
  ///
  /// In en, this message translates to:
  /// **'Things you bill often'**
  String get itemsNone;

  /// No description provided for @itemsNoneText.
  ///
  /// In en, this message translates to:
  /// **'Save an item with its price, and it is offered as you type a line on an invoice.'**
  String get itemsNoneText;

  /// Under the total of an invoice: what is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String left(String amount);

  /// A line of an invoice in a message, such as "Logo design: 2 x Rs 500 = Rs 1,000".
  ///
  /// In en, this message translates to:
  /// **'{what}: {times} = {amount}'**
  String lineTotal(String what, String times, String amount);

  /// A button: gives an invoice the next free number. Also the label of that number.
  ///
  /// In en, this message translates to:
  /// **'Next number'**
  String get numberNext;

  /// The label of an amount, and the head of a column: what is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get owed;

  /// The last line of a statement: what the customer owes today.
  ///
  /// In en, this message translates to:
  /// **'Owed now'**
  String get owedNow;

  /// Above the invoices of a customer.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}'**
  String owes(String amount);

  /// Under the total of an invoice.
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get paidInFull;

  /// A warning about an invoice. The amount is what was paid too much.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} more than the total. It was probably changed on another device after a payment; check the lines, or take a payment back.'**
  String paidMore(String amount);

  /// This customer owes nothing.
  ///
  /// In en, this message translates to:
  /// **'Paid up'**
  String get paidUp;

  /// A heading: the money that came in.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// One of the facts of a payment, after how it was paid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{one payment for {count} invoices}}'**
  String paymentShared(int count);

  /// On an invoice, above the name of the customer.
  ///
  /// In en, this message translates to:
  /// **'Bill to'**
  String get pdfBillTo;

  /// On an invoice, under its number.
  ///
  /// In en, this message translates to:
  /// **'Date {day}'**
  String pdfDated(String day);

  /// On an invoice, under its date.
  ///
  /// In en, this message translates to:
  /// **'Due {day}'**
  String pdfDue(String day);

  /// No description provided for @pdfNotBill.
  ///
  /// In en, this message translates to:
  /// **'This is an estimate, not a bill.'**
  String get pdfNotBill;

  /// On an invoice: its number.
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String pdfNumber(String number);

  /// At the foot of a page.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String pdfPage(int page, int pages);

  /// The head of a column: what one costs.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get pdfPrice;

  /// On a statement, above the name of the customer.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get pdfStatementTo;

  /// The label of a field, and the head of a column: how many.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// The title of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get receipt;

  /// On a receipt, after "For": the invoices that a payment was for, such as "INV-1, INV-2".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Invoice {numbers}} other{Invoices {numbers}}}'**
  String receiptAbout(int count, String numbers);

  /// Under a receipt, with the name of the cash book.
  ///
  /// In en, this message translates to:
  /// **'Also a Cash In line in {book}.'**
  String receiptCashIn(String book);

  /// Under a receipt, with the name of the cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash In line was deleted in {book}.'**
  String receiptCashInGone(String book);

  /// No description provided for @receiptGone.
  ///
  /// In en, this message translates to:
  /// **'This payment no longer counts.'**
  String get receiptGone;

  /// No description provided for @receiptGoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment taken back'**
  String get receiptGoneTitle;

  /// On a receipt, after an amount and "for": what is still owed.
  ///
  /// In en, this message translates to:
  /// **'all their unpaid invoices'**
  String get receiptOwed;

  /// Above a new receipt.
  ///
  /// In en, this message translates to:
  /// **'Payment received: {amount}'**
  String receiptReceived(String amount);

  /// A button, and the title of a form.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get receive;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get receiveAmount;

  /// A heading, above cash, card, bank and so on.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get receiveBy;

  /// The label of an amount, and the head of a column: the money that came in.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// Under the title of a form: the invoice that is paid, and its customer.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}, {name}'**
  String receiveFor(String number, String name);

  /// A heading, above the customers: who pays.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get receiveFrom;

  /// Under "This pays": the payment pays all that is left of this invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}, in full'**
  String receiveFull(String number);

  /// No description provided for @receiveMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount received'**
  String get receiveMissing;

  /// Under a field: the amount is too high.
  ///
  /// In en, this message translates to:
  /// **'More than the customer owes: at most {amount}'**
  String receiveMostCustomer(String amount);

  /// Under a field: the amount is too high.
  ///
  /// In en, this message translates to:
  /// **'More than the invoice owes: at most {amount}'**
  String receiveMostInvoice(String amount);

  /// No description provided for @receiveNobody.
  ///
  /// In en, this message translates to:
  /// **'No customer owes anything.'**
  String get receiveNobody;

  /// When there is no cash book yet. Expense Tracker and Shop are types of account.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get receiveNoBook;

  /// An example of a note on a payment.
  ///
  /// In en, this message translates to:
  /// **'A cheque number or a reference'**
  String get receiveNoteHint;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get receiveOn;

  /// Under "This pays": the payment pays a part of what is left of this invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}, part'**
  String receivePart(String number);

  /// A heading, above the invoices that a payment pays.
  ///
  /// In en, this message translates to:
  /// **'This pays'**
  String get receivePays;

  /// After why a payment was refused.
  ///
  /// In en, this message translates to:
  /// **'Check the amount and try again.'**
  String get receiveRetry;

  /// No description provided for @refuseCancelEstimate.
  ///
  /// In en, this message translates to:
  /// **'An estimate is deleted, not cancelled.'**
  String get refuseCancelEstimate;

  /// No description provided for @refuseCancelled.
  ///
  /// In en, this message translates to:
  /// **'A cancelled invoice cannot be changed.'**
  String get refuseCancelled;

  /// No description provided for @refuseCancelPaid.
  ///
  /// In en, this message translates to:
  /// **'Money has been received on this invoice. Take the payment back before cancelling it.'**
  String get refuseCancelPaid;

  /// No description provided for @refuseCustomerMost.
  ///
  /// In en, this message translates to:
  /// **'More than the customer owes.'**
  String get refuseCustomerMost;

  /// No description provided for @refuseDeleteIssued.
  ///
  /// In en, this message translates to:
  /// **'An issued invoice keeps its number: cancel it instead.'**
  String get refuseDeleteIssued;

  /// No description provided for @refuseInvoiceMost.
  ///
  /// In en, this message translates to:
  /// **'More than the invoice still owes.'**
  String get refuseInvoiceMost;

  /// No description provided for @refuseNoCustomer.
  ///
  /// In en, this message translates to:
  /// **'An invoice needs a customer.'**
  String get refuseNoCustomer;

  /// No description provided for @refuseNoLine.
  ///
  /// In en, this message translates to:
  /// **'An invoice needs at least one line with a quantity.'**
  String get refuseNoLine;

  /// No description provided for @refuseNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to receive.'**
  String get refuseNothing;

  /// No description provided for @refusePaid.
  ///
  /// In en, this message translates to:
  /// **'Money has been received on this invoice, so it cannot be changed. Take the payment back first.'**
  String get refusePaid;

  /// No description provided for @refusePayment.
  ///
  /// In en, this message translates to:
  /// **'This invoice can no longer take a payment.'**
  String get refusePayment;

  /// A payment for several invoices was refused because of this one.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number} can no longer take a payment.'**
  String refusePaymentOn(String number);

  /// A reminder on the phone. When is such as "Due tomorrow", the name is that of the customer.
  ///
  /// In en, this message translates to:
  /// **'{when}: invoice {number} to {name}, {amount}'**
  String remind(String when, String number, String name, String amount);

  /// A button: the invoice gets this number.
  ///
  /// In en, this message translates to:
  /// **'Give it {number}'**
  String renumberDo(String number);

  /// Asked when two invoices have one number.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number} becomes invoice {next}. The other invoice keeps {number}.'**
  String renumberText(String number, String next);

  /// Asked when two invoices have one number.
  ///
  /// In en, this message translates to:
  /// **'Give it the next number?'**
  String get renumberTitle;

  /// In place of a table: there are no such invoices.
  ///
  /// In en, this message translates to:
  /// **'None.'**
  String get reportAgeNone;

  /// Under the title of a report.
  ///
  /// In en, this message translates to:
  /// **'All time, as of {date}'**
  String reportAllTime(String date);

  /// The head of a column: what the invoices come to without the tax.
  ///
  /// In en, this message translates to:
  /// **'Before tax'**
  String get reportBeforeTax;

  /// The label of a number: how many customers owe money.
  ///
  /// In en, this message translates to:
  /// **'Customers owing'**
  String get reportCustomersOwing;

  /// In place of a table. The period is a year.
  ///
  /// In en, this message translates to:
  /// **'No invoices in {period}.'**
  String reportNone(String period);

  /// No description provided for @reportNoTax.
  ///
  /// In en, this message translates to:
  /// **'No invoice has tax yet. Set a tax percent on an invoice, or for every new one in Business details.'**
  String get reportNoTax;

  /// The label of an amount, in a report of one year.
  ///
  /// In en, this message translates to:
  /// **'Owed today, all time'**
  String get reportOwedToday;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Tax charged'**
  String get reportTaxCharged;

  /// The label of a number.
  ///
  /// In en, this message translates to:
  /// **'Unpaid invoices'**
  String get reportUnpaid;

  /// In a message with an estimate.
  ///
  /// In en, this message translates to:
  /// **'Date: {day}'**
  String sendDated(String day);

  /// In a message with an invoice. Both values are days.
  ///
  /// In en, this message translates to:
  /// **'Date: {day}, due {due}'**
  String sendDatedDue(String day, String due);

  /// The title of a sheet.
  ///
  /// In en, this message translates to:
  /// **'Send the estimate'**
  String get sendEstimate;

  /// The title of a sheet.
  ///
  /// In en, this message translates to:
  /// **'Send invoice {number}'**
  String sendInvoice(String number);

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number} from {business}'**
  String sendSubject(String number, String business);

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'Estimate from {business}'**
  String sendSubjectEstimate(String business);

  /// In a message with an invoice: the customer.
  ///
  /// In en, this message translates to:
  /// **'To: {name}'**
  String sendTo(String name);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Business details'**
  String get settings;

  /// After a number in a field: an invoice is due so many days after its own day.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get settingsDays;

  /// The label of a field: how many days after its own day an invoice is due.
  ///
  /// In en, this message translates to:
  /// **'Due after'**
  String get settingsDueAfter;

  /// The label of a field: what stands at the foot of every invoice.
  ///
  /// In en, this message translates to:
  /// **'Footer'**
  String get settingsFooter;

  /// No description provided for @settingsFooterHint.
  ///
  /// In en, this message translates to:
  /// **'Bank details, or how to pay'**
  String get settingsFooterHint;

  /// No description provided for @settingsName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get settingsName;

  /// No description provided for @settingsNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Left empty, the account name is used.'**
  String get settingsNameHelp;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'For a new invoice'**
  String get settingsNew;

  /// Under the fields for the number.
  ///
  /// In en, this message translates to:
  /// **'The next invoice is {number}. A number already given is never given again.'**
  String settingsNext(String number);

  /// No description provided for @settingsNumberMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, such as 1001'**
  String get settingsNumberMissing;

  /// A heading: how invoices are numbered.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get settingsNumbers;

  /// Under a field: the number is too low.
  ///
  /// In en, this message translates to:
  /// **'Numbers up to {number} are already given'**
  String settingsNumberUsed(String number);

  /// The label of a field: what stands before the number of an invoice.
  ///
  /// In en, this message translates to:
  /// **'Prefix'**
  String get settingsPrefix;

  /// An example of what stands before the number of an invoice.
  ///
  /// In en, this message translates to:
  /// **'INV-'**
  String get settingsPrefixHint;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Tax number (optional)'**
  String get settingsTax;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'At the top of every invoice'**
  String get settingsTop;

  /// A paper with all invoices and payments of one customer.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get statement;

  /// The head of a column: what an invoice added to what is owed.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get statementCharged;

  /// The first line of a statement in a message.
  ///
  /// In en, this message translates to:
  /// **'Statement for {name}, {day}'**
  String statementHead(String name, String day);

  /// The name of a paper.
  ///
  /// In en, this message translates to:
  /// **'Statement for {name}'**
  String statementOf(String name);

  /// A line of a statement: a payment for this invoice.
  ///
  /// In en, this message translates to:
  /// **'Paid on {number}'**
  String statementPaid(String number);

  /// A line of a statement: a payment for this invoice, with its note.
  ///
  /// In en, this message translates to:
  /// **'Paid on {number}, {note}'**
  String statementPaidNote(String number, String note);

  /// A line of an invoice: before the discount and the tax.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment'**
  String get takeBack;

  /// After takeBackText, with the name of the cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash In line in {book} goes too.'**
  String takeBackCashIn(String book);

  /// A button: the payment no longer counts.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get takeBackDo;

  /// Asked before a payment is taken back.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {day} no longer counts, and the invoices it paid are owed again.'**
  String takeBackText(String amount, String day);

  /// No description provided for @takeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment?'**
  String get takeBackTitle;

  /// The label of a field, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// At the top of an invoice: the number of the business.
  ///
  /// In en, this message translates to:
  /// **'Tax number {number}'**
  String taxNumber(String number);

  /// A line of an invoice.
  ///
  /// In en, this message translates to:
  /// **'Tax {percent}%'**
  String taxOf(String percent);

  /// Under the amount of an invoice in a list.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get tileCancelled;

  /// Under the amount of an invoice in a list.
  ///
  /// In en, this message translates to:
  /// **'estimate'**
  String get tileEstimate;

  /// Under the amount of an invoice in a list.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get tilePaid;

  /// How many, and what one costs.
  ///
  /// In en, this message translates to:
  /// **'{quantity} x {price}'**
  String times(String quantity, String price);

  /// The label of a field: what one costs.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// How an invoice stands: nothing was paid and it is not late.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaid;

  /// The head of a column: what was sold or done, or what happened.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get what;
}

class _InvoicesTextsDelegate extends LocalizationsDelegate<InvoicesTexts> {
  const _InvoicesTextsDelegate();

  @override
  Future<InvoicesTexts> load(Locale locale) {
    return SynchronousFuture<InvoicesTexts>(lookupInvoicesTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_InvoicesTextsDelegate old) => false;
}

InvoicesTexts lookupInvoicesTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return InvoicesTextsEn();
  }

  throw FlutterError(
    'InvoicesTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
