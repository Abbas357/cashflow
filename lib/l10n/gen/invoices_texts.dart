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

  /// A heading: how late the invoices under it are.
  ///
  /// In en, this message translates to:
  /// **'More than 90 days late'**
  String get ageMore;

  /// A heading, and beside an amount: invoices whose day to pay has not come.
  ///
  /// In en, this message translates to:
  /// **'Not yet due'**
  String get ageNotDue;

  /// A heading: how late the invoices under it are.
  ///
  /// In en, this message translates to:
  /// **'1 to 30 days late'**
  String get ageTo30;

  /// A heading: how late the invoices under it are.
  ///
  /// In en, this message translates to:
  /// **'31 to 60 days late'**
  String get ageTo60;

  /// A heading: how late the invoices under it are.
  ///
  /// In en, this message translates to:
  /// **'61 to 90 days late'**
  String get ageTo90;

  /// A message to a customer.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder that invoice {number}, {amount}, is due on {date}. Thank you.'**
  String askDue(String name, String number, String amount, String date);

  /// A message to a customer.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder that invoice {number} from {business}, {amount}, is due on {date}. Thank you.'**
  String askDueFrom(String name, String number, String business, String amount, String date);

  /// A message to a customer.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder that invoice {number}, {amount}, was due on {date} and is still unpaid. Please pay it at your earliest. Thank you.'**
  String askLate(String name, String number, String amount, String date);

  /// A message to a customer.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, a reminder that invoice {number} from {business}, {amount}, was due on {date} and is still unpaid. Please pay it at your earliest. Thank you.'**
  String askLateFrom(String name, String number, String business, String amount, String date);

  /// A message to a customer. The last value is the numbers of the invoices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Hello {name}, a reminder that {amount} is still owed to {business} on {count} invoices ({numbers}). Thank you.}}'**
  String askMany(int count, String name, String amount, String business, String numbers);

  /// Beside an amount: what is still to be paid of an invoice.
  ///
  /// In en, this message translates to:
  /// **'Balance due'**
  String get balanceDue;

  /// Above an amount: all that was invoiced to a customer.
  ///
  /// In en, this message translates to:
  /// **'Billed'**
  String get billed;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Business details'**
  String get businessDetails;

  /// A button. The invoice stays in the list and no longer counts.
  ///
  /// In en, this message translates to:
  /// **'Cancel invoice'**
  String get cancelInvoice;

  /// How an invoice stands.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// Under the question "Cancel invoice 12?".
  ///
  /// In en, this message translates to:
  /// **'It stays in the list with its number, and leaves every total. The number is not given again.'**
  String get cancelText;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Cancel invoice {number}?'**
  String cancelTitle(String number);

  /// A heading, the head of a column, and in place of a name that is not known yet.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// Under the name of a customer.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} invoices, {amount} billed}}'**
  String customerBilled(int count, String amount);

  /// Shown when the mouse rests on a pencil.
  ///
  /// In en, this message translates to:
  /// **'Edit name, phone and email'**
  String get customerEdit;

  /// No description provided for @customerGone.
  ///
  /// In en, this message translates to:
  /// **'This customer is no longer here.'**
  String get customerGone;

  /// Under the name of a customer.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}'**
  String customerOwes(String amount);

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get customersEmpty;

  /// No description provided for @customersEmptyText.
  ///
  /// In en, this message translates to:
  /// **'A customer is added with their first invoice.'**
  String get customersEmptyText;

  /// Under an estimate.
  ///
  /// In en, this message translates to:
  /// **'Dated {date}'**
  String dated(String date);

  /// Under an invoice: three days.
  ///
  /// In en, this message translates to:
  /// **'Dated {date}, due {due}, cancelled {cancelled}'**
  String datedCancelled(String date, String due, String cancelled);

  /// Under an invoice: two days.
  ///
  /// In en, this message translates to:
  /// **'Dated {date}, due {due}'**
  String datedDue(String date, String due);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Delete estimate'**
  String get deleteEstimate;

  /// Under the question "Delete this estimate?".
  ///
  /// In en, this message translates to:
  /// **'It goes altogether. It never had a number.'**
  String get deleteText;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Delete this estimate?'**
  String get deleteTitle;

  /// Beside an amount, and the label of a field.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Discount {percent}%'**
  String discountPercent(String percent);

  /// The label of a date, and the head of a column: the day an invoice is to be paid.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// A title, and how a paper stands: what a job would cost, before there is an invoice. It has no number.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get estimate;

  /// A heading: the day of the invoice, and the day it is to be paid.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get formDates;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Discount and tax'**
  String get formDiscountTax;

  /// A choice: the invoice is to be paid this many days after its date.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} days}}'**
  String formDueDays(int count);

  /// A choice: the invoice is to be paid at once.
  ///
  /// In en, this message translates to:
  /// **'On receipt'**
  String get formDueNow;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Edit invoice {number}'**
  String formEdit(String number);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Edit estimate'**
  String get formEditEstimate;

  /// A button: the invoice gets its number and is saved.
  ///
  /// In en, this message translates to:
  /// **'Issue invoice'**
  String get formIssue;

  /// The label of a field: what was sold or done. The value counts the lines of the invoice.
  ///
  /// In en, this message translates to:
  /// **'Line {number}: what'**
  String formLine(int number);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add a line'**
  String get formLineAdd;

  /// Under the lines of an invoice.
  ///
  /// In en, this message translates to:
  /// **'Each line needs a quantity above zero'**
  String get formLineQuantity;

  /// Shown when the mouse rests on a cross.
  ///
  /// In en, this message translates to:
  /// **'Remove this line'**
  String get formLineRemove;

  /// A heading: what the invoice is for.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get formLines;

  /// Under the lines of an invoice.
  ///
  /// In en, this message translates to:
  /// **'Add at least one line'**
  String get formLinesMissing;

  /// Under an empty name.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer\'s name'**
  String get formNameMissing;

  /// Under a title: the number a new invoice will get.
  ///
  /// In en, this message translates to:
  /// **'Next number {number}'**
  String formNextNumber(String number);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Note for the customer'**
  String get formNote;

  /// An example, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your business'**
  String get formNoteHint;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save as estimate'**
  String get formSaveEstimate;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Tax percent (worked out after the discount)'**
  String get formTaxPercent;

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

  /// A choice above the list of invoices, with their number.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String homeAll(int count);

  /// No description provided for @homeAllPaid.
  ///
  /// In en, this message translates to:
  /// **'Every invoice is paid.'**
  String get homeAllPaid;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Bill your customers'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Make an invoice with its lines, discount and tax, and send it as a PDF. See who has paid, who is late, and receive part or all of it.'**
  String get homeEmptyText;

  /// A choice above the list of invoices, with their number.
  ///
  /// In en, this message translates to:
  /// **'Estimates {count}'**
  String homeEstimates(int count);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Make an invoice'**
  String get homeMake;

  /// Under what is owed. The last two values are amounts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 customer owes. In {month}: {invoiced} invoiced, {received} received.} other{{count} customers owe. In {month}: {invoiced} invoiced, {received} received.}}'**
  String homeMonth(int count, String month, String invoiced, String received);

  /// Shown when the mouse rests on New invoice. Ctrl+N is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Make an invoice or estimate (Ctrl+N)'**
  String get homeNewHint;

  /// In place of a list.
  ///
  /// In en, this message translates to:
  /// **'No invoices here.'**
  String get homeNoInvoices;

  /// Under the title "Nothing here".
  ///
  /// In en, this message translates to:
  /// **'No invoice matches.'**
  String get homeNoMatch;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get homeNothing;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'No invoice is owed.'**
  String get homeNothingOwed;

  /// A choice above the list of invoices, with their number: they are late.
  ///
  /// In en, this message translates to:
  /// **'Overdue {count}'**
  String homeOverdue(int count);

  /// Beside what is owed in all: how much of it is late.
  ///
  /// In en, this message translates to:
  /// **'{amount} overdue'**
  String homeOverdueOf(String amount);

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Owed to you'**
  String get homeOwed;

  /// A choice above the list of invoices, with their number: nothing is owed on them.
  ///
  /// In en, this message translates to:
  /// **'Paid {count}'**
  String homePaid(int count);

  /// Shown when the mouse rests on Receive payment. Ctrl+I is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Record money received (Ctrl+I)'**
  String get homeReceiveHint;

  /// In an empty field.
  ///
  /// In en, this message translates to:
  /// **'Search by customer or number'**
  String get homeSearch;

  /// A choice above the list of invoices, with their number: something is still owed on them.
  ///
  /// In en, this message translates to:
  /// **'Unpaid {count}'**
  String homeUnpaid(int count);

  /// The title of a paper, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// Beside an amount, and the head of a column: what was billed.
  ///
  /// In en, this message translates to:
  /// **'Invoiced'**
  String get invoiced;

  /// No description provided for @invoiceGone.
  ///
  /// In en, this message translates to:
  /// **'This invoice is no longer here.'**
  String get invoiceGone;

  /// A title, a row of a list, the name of a file, and a line of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}'**
  String invoiceNumbered(String number);

  /// A heading, and the head of a column: how many.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoices;

  /// A button: the estimate becomes an invoice and gets its number.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get issue;

  /// Under the question "Issue this invoice?".
  ///
  /// In en, this message translates to:
  /// **'It becomes invoice {number}, counts in the totals and is due on {date}.'**
  String issueText(String number, String date);

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Issue this invoice?'**
  String get issueTitle;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get itemEdit;

  /// An example, shown in an empty field: something a business bills.
  ///
  /// In en, this message translates to:
  /// **'Logo design'**
  String get itemNameHint;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get itemNew;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Saved items'**
  String get items;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Things you bill often'**
  String get itemsEmpty;

  /// No description provided for @itemsEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Save an item with its price, and it is offered as you type a line on an invoice.'**
  String get itemsEmptyText;

  /// Under a line of an invoice: how many, and the price of one.
  ///
  /// In en, this message translates to:
  /// **'{quantity} x {price}'**
  String lineTimes(String quantity, String price);

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'New invoice'**
  String get newInvoice;

  /// In place of a table.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet.'**
  String get noInvoicesYet;

  /// The note of a line in a cash book: the numbers of the invoices that were paid, and who paid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Invoice {numbers}: {name}} other{Invoices {numbers}: {name}}}'**
  String noteInvoices(int count, String numbers, String name);

  /// The note of a line in a cash book: the numbers of the invoices that were paid, who paid, and what was written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Invoice {numbers}: {name}, {note}} other{Invoices {numbers}: {name}, {note}}}'**
  String noteInvoicesWith(int count, String numbers, String name, String note);

  /// A title: what was opened has gone.
  ///
  /// In en, this message translates to:
  /// **'Not here'**
  String get notHere;

  /// Beside an amount, and the head of a column: what is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get owed;

  /// Beside an amount, and the head of a column: what was paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// Above the ways to pay, such as Cash.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paidBy;

  /// Under the total of an invoice.
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get paidInFull;

  /// About a customer: nothing is owed.
  ///
  /// In en, this message translates to:
  /// **'Paid up'**
  String get paidUp;

  /// A notice. Beside it is the button "Next number".
  ///
  /// In en, this message translates to:
  /// **'Same number as another invoice: both were issued on different devices while offline.'**
  String get paneClash;

  /// Shown when the mouse rests on a warning sign.
  ///
  /// In en, this message translates to:
  /// **'Same number as another invoice'**
  String get paneClashShort;

  /// A button: gives the invoice the next number that is free.
  ///
  /// In en, this message translates to:
  /// **'Next number'**
  String get paneNextNumber;

  /// A notice.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} more than the total. It was probably changed on another device after a payment; check the lines, or take a payment back.'**
  String paneOverpaid(String amount);

  /// On an invoice: above the name of the customer.
  ///
  /// In en, this message translates to:
  /// **'Bill to'**
  String get paperBillTo;

  /// At the top of an invoice.
  ///
  /// In en, this message translates to:
  /// **'Date {date}'**
  String paperDate(String date);

  /// At the top of an invoice.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String paperDue(String date);

  /// At the foot of an estimate.
  ///
  /// In en, this message translates to:
  /// **'This is an estimate, not a bill.'**
  String get paperNotBill;

  /// At the top of an invoice: its number.
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String paperNumber(String number);

  /// At the foot of a page.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String paperPage(int page, int pages);

  /// The head of a column: the price of one.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get paperPrice;

  /// Under the name of the business.
  ///
  /// In en, this message translates to:
  /// **'Tax number {number}'**
  String paperTaxNumber(String number);

  /// Before the name of the customer an invoice or a statement is for.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get paperTo;

  /// The head of a column: what was sold, done or paid.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get paperWhat;

  /// A part of a line under a payment.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{one payment for {count} invoices}}'**
  String paymentForMany(int count);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// The label of a field, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// On a receipt, after the amount that is still owed: what it is owed for.
  ///
  /// In en, this message translates to:
  /// **'all their unpaid invoices'**
  String get receiptAll;

  /// On a receipt: the numbers of the invoices that were paid, such as "Invoices 5, 7".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Invoice {numbers}} other{Invoices {numbers}}}'**
  String receiptInvoices(int count, String numbers);

  /// Under a payment. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash In line was deleted in {book}.'**
  String receiptLineGone(String book);

  /// Under a payment. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Also a Cash In line in {book}.'**
  String receiptLineIn(String book);

  /// The title of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get receiptPayment;

  /// At the top of a new receipt.
  ///
  /// In en, this message translates to:
  /// **'Payment received: {amount}'**
  String receiptReceived(String amount);

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get receiveAmount;

  /// Beside an amount, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// Under the title "Receive payment": the invoice and its customer.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}, {name}'**
  String receiveFor(String number, String name);

  /// Above the names of the customers who owe.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get receiveFrom;

  /// Under an empty amount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount received'**
  String get receiveMissing;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'More than the customer owes: at most {amount}'**
  String receiveMostCustomer(String amount);

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'More than the invoice owes: at most {amount}'**
  String receiveMostInvoice(String amount);

  /// No description provided for @receiveNobody.
  ///
  /// In en, this message translates to:
  /// **'No customer owes anything.'**
  String get receiveNobody;

  /// Expense Tracker and Shop are types of account.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get receiveNoBook;

  /// An example, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'A cheque number or a reference'**
  String get receiveNoteHint;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get receiveOn;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get receivePayment;

  /// Above the invoices that the amount pays.
  ///
  /// In en, this message translates to:
  /// **'This pays'**
  String get receivePays;

  /// Beside an amount: the payment covers all of this invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}, in full'**
  String receivePaysFull(String number);

  /// Beside an amount: the payment covers a part of this invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}, part'**
  String receivePaysPart(String number);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'An estimate is deleted, not cancelled.'**
  String get refuseCancelEstimate;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A cancelled invoice cannot be changed.'**
  String get refuseCancelled;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Money has been received on this invoice. Take the payment back before cancelling it.'**
  String get refuseCancelPaid;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Money has been received on this invoice, so it cannot be changed. Take the payment back first.'**
  String get refuseChangePaid;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'An issued invoice keeps its number: cancel it instead.'**
  String get refuseDeleteIssued;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'This estimate is no longer here.'**
  String get refuseEstimateGone;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'An invoice needs a customer.'**
  String get refuseNoCustomer;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'An invoice needs at least one line with a quantity.'**
  String get refuseNoLine;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Only an issued invoice has a number.'**
  String get refuseNoNumber;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number} can no longer take a payment.'**
  String refuseNoPayment(String number);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'This invoice can no longer take a payment.'**
  String get refuseNoPaymentThis;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Nothing to receive. Check the amount and try again.'**
  String get refuseNothing;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'More than the customer owes. Check the amount and try again.'**
  String get refuseOverCustomer;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'More than the invoice still owes. Check the amount and try again.'**
  String get refuseOverInvoice;

  /// A reminder on the phone. The first value is a text such as "Overdue by 3 days".
  ///
  /// In en, this message translates to:
  /// **'{late}: invoice {number} to {name}, {amount}'**
  String remind(String late, String number, String name, String amount);

  /// A button: the invoice gets this number.
  ///
  /// In en, this message translates to:
  /// **'Give it {number}'**
  String renumberGive(String number);

  /// Under the question "Give it the next number?". The values are two numbers of invoices.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number} becomes invoice {next}. The other invoice keeps {number}.'**
  String renumberText(String number, String next);

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Give it the next number?'**
  String get renumberTitle;

  /// Under the title of a report.
  ///
  /// In en, this message translates to:
  /// **'All time, as of {date}'**
  String reportAllTime(String date);

  /// Beside an amount, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Before tax'**
  String get reportBeforeTax;

  /// In place of a table. The value is such as "2027".
  ///
  /// In en, this message translates to:
  /// **'No invoices in {period}.'**
  String reportNoInvoices(String period);

  /// In place of a table: no invoice is this late.
  ///
  /// In en, this message translates to:
  /// **'None.'**
  String get reportNone;

  /// "Business details" is the title businessDetails.
  ///
  /// In en, this message translates to:
  /// **'No invoice has tax yet. Set a tax percent on an invoice, or for every new one in Business details.'**
  String get reportNoTax;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Owed today, all time'**
  String get reportOwedToday;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Customers owing'**
  String get reportOwing;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Tax charged'**
  String get reportTaxCharged;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Unpaid invoices'**
  String get reportUnpaidCount;

  /// Under the total of an invoice in a list.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get rowCancelled;

  /// Under what is owed of an invoice in a list.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String rowDue(String date);

  /// Under the total of an estimate in a list.
  ///
  /// In en, this message translates to:
  /// **'estimate'**
  String get rowEstimate;

  /// Under the total of an invoice in a list.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get rowPaid;

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'Estimate from {business}'**
  String sendEstimateSubject(String business);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Send the estimate'**
  String get sendEstimateTitle;

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number} from {business}'**
  String sendSubject(String number, String business);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Send invoice {number}'**
  String sendTitle(String number);

  /// In a field, after the number: "Due after" so many days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get settingsDays;

  /// The label of a field for a number of days.
  ///
  /// In en, this message translates to:
  /// **'Due after'**
  String get settingsDueAfter;

  /// The label of a field: the words at the foot of an invoice.
  ///
  /// In en, this message translates to:
  /// **'Footer'**
  String get settingsFooter;

  /// An example, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Bank details, or how to pay'**
  String get settingsFooterHint;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get settingsName;

  /// Under the name of the business.
  ///
  /// In en, this message translates to:
  /// **'Left empty, the account name is used.'**
  String get settingsNameHelp;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'For a new invoice'**
  String get settingsNew;

  /// The label of a field: the number the next invoice gets.
  ///
  /// In en, this message translates to:
  /// **'Next number'**
  String get settingsNext;

  /// Under the next number.
  ///
  /// In en, this message translates to:
  /// **'The next invoice is {number}. A number already given is never given again.'**
  String settingsNextText(String number);

  /// Under an empty number.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, such as 1001'**
  String get settingsNumberMissing;

  /// A heading: how invoices are numbered.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get settingsNumbers;

  /// Under a number that is too low.
  ///
  /// In en, this message translates to:
  /// **'Numbers up to {number} are already given'**
  String settingsNumberUsed(int number);

  /// The label of a field: what stands before the number of every invoice, such as INV-.
  ///
  /// In en, this message translates to:
  /// **'Prefix'**
  String get settingsPrefix;

  /// In an empty field for a tax percent.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get settingsTaxNone;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Tax number (optional)'**
  String get settingsTaxNumber;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'At the top of every invoice'**
  String get settingsTop;

  /// A button, and the title of a paper: the invoices and payments of a customer.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get statement;

  /// The head of a column: what an invoice came to.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get statementCharged;

  /// The title of a page, and the name of a file.
  ///
  /// In en, this message translates to:
  /// **'Statement for {name}'**
  String statementFor(String name);

  /// At the top of a statement that is sent as a message.
  ///
  /// In en, this message translates to:
  /// **'Statement for {name}, {date}'**
  String statementHead(String name, String date);

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Owed now'**
  String get statementOwed;

  /// A line of a statement: a payment, with the number of its invoice.
  ///
  /// In en, this message translates to:
  /// **'Paid on {number}'**
  String statementPaid(String number);

  /// A line of a statement: a payment, with the number of its invoice and what was written.
  ///
  /// In en, this message translates to:
  /// **'Paid on {number}, {note}'**
  String statementPaidNote(String number, String note);

  /// Beside an amount: before the discount and the tax.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// A button: the payment no longer counts.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get takeBack;

  /// Under the question "Take back this payment?".
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date} no longer counts, and the invoices it paid are owed again.'**
  String takeBackText(String amount, String date);

  /// Under the question "Take back this payment?". The last value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date} no longer counts, and the invoices it paid are owed again. Its Cash In line in {book} goes too.'**
  String takeBackTextLine(String amount, String date, String book);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment'**
  String get takeBackThis;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment?'**
  String get takeBackTitle;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Payment taken back'**
  String get takenBack;

  /// No description provided for @takenBackText.
  ///
  /// In en, this message translates to:
  /// **'This payment no longer counts.'**
  String get takenBackText;

  /// The label of a field, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Tax {percent}%'**
  String taxPercent(String percent);

  /// A line of an invoice that is sent as a message.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}, due {due}'**
  String textDateDue(String date, String due);

  /// A line of an invoice that is sent as a message.
  ///
  /// In en, this message translates to:
  /// **'{what}: {quantity} x {price} = {amount}'**
  String textLine(String what, String quantity, String price, String amount);

  /// The label of an amount: the price of one.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// How an invoice stands: nothing has been paid and it is not late.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaid;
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
