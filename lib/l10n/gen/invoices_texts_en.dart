// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'invoices_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class InvoicesTextsEn extends InvoicesTexts {
  InvoicesTextsEn([String locale = 'en']) : super(locale);

  @override
  String get ageMore => 'More than 90 days late';

  @override
  String get ageNotDue => 'Not yet due';

  @override
  String get ageTo30 => '1 to 30 days late';

  @override
  String get ageTo60 => '31 to 60 days late';

  @override
  String get ageTo90 => '61 to 90 days late';

  @override
  String askDue(String name, String number, String amount, String date) {
    return 'Hello $name, a reminder that invoice $number, $amount, is due on $date. Thank you.';
  }

  @override
  String askDueFrom(String name, String number, String business, String amount, String date) {
    return 'Hello $name, a reminder that invoice $number from $business, $amount, is due on $date. Thank you.';
  }

  @override
  String askLate(String name, String number, String amount, String date) {
    return 'Hello $name, a reminder that invoice $number, $amount, was due on $date and is still unpaid. Please pay it at your earliest. Thank you.';
  }

  @override
  String askLateFrom(String name, String number, String business, String amount, String date) {
    return 'Hello $name, a reminder that invoice $number from $business, $amount, was due on $date and is still unpaid. Please pay it at your earliest. Thank you.';
  }

  @override
  String askMany(int count, String name, String amount, String business, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hello $name, a reminder that $amount is still owed to $business on $count invoices ($numbers). Thank you.',
    );
    return '$_temp0';
  }

  @override
  String get balanceDue => 'Balance due';

  @override
  String get billed => 'Billed';

  @override
  String get businessDetails => 'Business details';

  @override
  String get cancelInvoice => 'Cancel invoice';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get cancelText => 'It stays in the list with its number, and leaves every total. The number is not given again.';

  @override
  String cancelTitle(String number) {
    return 'Cancel invoice $number?';
  }

  @override
  String get customer => 'Customer';

  @override
  String customerBilled(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices, $amount billed',
    );
    return '$_temp0';
  }

  @override
  String get customerEdit => 'Edit name, phone and email';

  @override
  String get customerGone => 'This customer is no longer here.';

  @override
  String customerOwes(String amount) {
    return 'Owes $amount';
  }

  @override
  String get customers => 'Customers';

  @override
  String get customersEmpty => 'No customers yet';

  @override
  String get customersEmptyText => 'A customer is added with their first invoice.';

  @override
  String dated(String date) {
    return 'Dated $date';
  }

  @override
  String datedCancelled(String date, String due, String cancelled) {
    return 'Dated $date, due $due, cancelled $cancelled';
  }

  @override
  String datedDue(String date, String due) {
    return 'Dated $date, due $due';
  }

  @override
  String get deleteEstimate => 'Delete estimate';

  @override
  String get deleteText => 'It goes altogether. It never had a number.';

  @override
  String get deleteTitle => 'Delete this estimate?';

  @override
  String get discount => 'Discount';

  @override
  String discountPercent(String percent) {
    return 'Discount $percent%';
  }

  @override
  String get due => 'Due';

  @override
  String get estimate => 'Estimate';

  @override
  String get formDates => 'Dates';

  @override
  String get formDiscountTax => 'Discount and tax';

  @override
  String formDueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
    );
    return '$_temp0';
  }

  @override
  String get formDueNow => 'On receipt';

  @override
  String formEdit(String number) {
    return 'Edit invoice $number';
  }

  @override
  String get formEditEstimate => 'Edit estimate';

  @override
  String get formIssue => 'Issue invoice';

  @override
  String formLine(int number) {
    return 'Line $number: what';
  }

  @override
  String get formLineAdd => 'Add a line';

  @override
  String get formLineQuantity => 'Each line needs a quantity above zero';

  @override
  String get formLineRemove => 'Remove this line';

  @override
  String get formLines => 'Lines';

  @override
  String get formLinesMissing => 'Add at least one line';

  @override
  String get formNameMissing => 'Enter the customer\'s name';

  @override
  String formNextNumber(String number) {
    return 'Next number $number';
  }

  @override
  String get formNote => 'Note for the customer';

  @override
  String get formNoteHint => 'Thank you for your business';

  @override
  String get formSaveEstimate => 'Save as estimate';

  @override
  String get formTaxPercent => 'Tax percent (worked out after the discount)';

  @override
  String get guideAdd => 'Press here to make your first invoice.';

  @override
  String get guideCustomer => 'Type who the invoice is for.';

  @override
  String get guideInvoice => 'Here is your invoice, with what is owed. Press it to send it as a PDF.';

  @override
  String get guideIssue => 'Press to give the invoice its number and save it.';

  @override
  String get guideLine => 'Type what you sold or did, how many, and the price of one. The total is worked out for you.';

  @override
  String get guideReceive => 'When the customer pays, press here. It can be a part or all of it.';

  @override
  String homeAll(int count) {
    return 'All $count';
  }

  @override
  String get homeAllPaid => 'Every invoice is paid.';

  @override
  String get homeEmpty => 'Bill your customers';

  @override
  String get homeEmptyText => 'Make an invoice with its lines, discount and tax, and send it as a PDF. See who has paid, who is late, and receive part or all of it.';

  @override
  String homeEstimates(int count) {
    return 'Estimates $count';
  }

  @override
  String get homeMake => 'Make an invoice';

  @override
  String homeMonth(int count, String month, String invoiced, String received) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers owe. In $month: $invoiced invoiced, $received received.',
      one: '1 customer owes. In $month: $invoiced invoiced, $received received.',
    );
    return '$_temp0';
  }

  @override
  String get homeNewHint => 'Make an invoice or estimate (Ctrl+N)';

  @override
  String get homeNoInvoices => 'No invoices here.';

  @override
  String get homeNoMatch => 'No invoice matches.';

  @override
  String get homeNothing => 'Nothing here';

  @override
  String get homeNothingOwed => 'No invoice is owed.';

  @override
  String homeOverdue(int count) {
    return 'Overdue $count';
  }

  @override
  String homeOverdueOf(String amount) {
    return '$amount overdue';
  }

  @override
  String get homeOwed => 'Owed to you';

  @override
  String homePaid(int count) {
    return 'Paid $count';
  }

  @override
  String get homeReceiveHint => 'Record money received (Ctrl+I)';

  @override
  String get homeSearch => 'Search by customer or number';

  @override
  String homeUnpaid(int count) {
    return 'Unpaid $count';
  }

  @override
  String get invoice => 'Invoice';

  @override
  String get invoiced => 'Invoiced';

  @override
  String get invoiceGone => 'This invoice is no longer here.';

  @override
  String invoiceNumbered(String number) {
    return 'Invoice $number';
  }

  @override
  String get invoices => 'Invoices';

  @override
  String get issue => 'Issue';

  @override
  String issueText(String number, String date) {
    return 'It becomes invoice $number, counts in the totals and is due on $date.';
  }

  @override
  String get issueTitle => 'Issue this invoice?';

  @override
  String get itemEdit => 'Edit item';

  @override
  String get itemNameHint => 'Logo design';

  @override
  String get itemNew => 'New item';

  @override
  String get items => 'Saved items';

  @override
  String get itemsEmpty => 'Things you bill often';

  @override
  String get itemsEmptyText => 'Save an item with its price, and it is offered as you type a line on an invoice.';

  @override
  String lineTimes(String quantity, String price) {
    return '$quantity x $price';
  }

  @override
  String get newInvoice => 'New invoice';

  @override
  String get noInvoicesYet => 'No invoices yet.';

  @override
  String noteInvoices(int count, String numbers, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Invoices $numbers: $name',
      one: 'Invoice $numbers: $name',
    );
    return '$_temp0';
  }

  @override
  String noteInvoicesWith(int count, String numbers, String name, String note) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Invoices $numbers: $name, $note',
      one: 'Invoice $numbers: $name, $note',
    );
    return '$_temp0';
  }

  @override
  String get notHere => 'Not here';

  @override
  String get owed => 'Owed';

  @override
  String get paid => 'Paid';

  @override
  String get paidBy => 'Paid by';

  @override
  String get paidInFull => 'Paid in full';

  @override
  String get paidUp => 'Paid up';

  @override
  String get paneClash => 'Same number as another invoice: both were issued on different devices while offline.';

  @override
  String get paneClashShort => 'Same number as another invoice';

  @override
  String get paneNextNumber => 'Next number';

  @override
  String paneOverpaid(String amount) {
    return 'Paid $amount more than the total. It was probably changed on another device after a payment; check the lines, or take a payment back.';
  }

  @override
  String get paperBillTo => 'Bill to';

  @override
  String paperDate(String date) {
    return 'Date $date';
  }

  @override
  String paperDue(String date) {
    return 'Due $date';
  }

  @override
  String get paperNotBill => 'This is an estimate, not a bill.';

  @override
  String paperNumber(String number) {
    return 'No. $number';
  }

  @override
  String paperPage(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get paperPrice => 'Price';

  @override
  String paperTaxNumber(String number) {
    return 'Tax number $number';
  }

  @override
  String get paperTo => 'To';

  @override
  String get paperWhat => 'What';

  @override
  String paymentForMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'one payment for $count invoices',
    );
    return '$_temp0';
  }

  @override
  String get payments => 'Payments';

  @override
  String get quantity => 'Quantity';

  @override
  String get receiptAll => 'all their unpaid invoices';

  @override
  String receiptInvoices(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Invoices $numbers',
      one: 'Invoice $numbers',
    );
    return '$_temp0';
  }

  @override
  String receiptLineGone(String book) {
    return 'Its Cash In line was deleted in $book.';
  }

  @override
  String receiptLineIn(String book) {
    return 'Also a Cash In line in $book.';
  }

  @override
  String get receiptPayment => 'Payment receipt';

  @override
  String receiptReceived(String amount) {
    return 'Payment received: $amount';
  }

  @override
  String get receiveAmount => 'Amount received';

  @override
  String get received => 'Received';

  @override
  String receiveFor(String number, String name) {
    return 'Invoice $number, $name';
  }

  @override
  String get receiveFrom => 'From';

  @override
  String get receiveMissing => 'Enter the amount received';

  @override
  String receiveMostCustomer(String amount) {
    return 'More than the customer owes: at most $amount';
  }

  @override
  String receiveMostInvoice(String amount) {
    return 'More than the invoice owes: at most $amount';
  }

  @override
  String get receiveNobody => 'No customer owes anything.';

  @override
  String get receiveNoBook => 'Add an Expense Tracker or a Shop to keep this money in a cash book too.';

  @override
  String get receiveNoteHint => 'A cheque number or a reference';

  @override
  String get receiveOn => 'Received on';

  @override
  String get receivePayment => 'Receive payment';

  @override
  String get receivePays => 'This pays';

  @override
  String receivePaysFull(String number) {
    return 'Invoice $number, in full';
  }

  @override
  String receivePaysPart(String number) {
    return 'Invoice $number, part';
  }

  @override
  String get refuseCancelEstimate => 'An estimate is deleted, not cancelled.';

  @override
  String get refuseCancelled => 'A cancelled invoice cannot be changed.';

  @override
  String get refuseCancelPaid => 'Money has been received on this invoice. Take the payment back before cancelling it.';

  @override
  String get refuseChangePaid => 'Money has been received on this invoice, so it cannot be changed. Take the payment back first.';

  @override
  String get refuseDeleteIssued => 'An issued invoice keeps its number: cancel it instead.';

  @override
  String get refuseEstimateGone => 'This estimate is no longer here.';

  @override
  String get refuseNoCustomer => 'An invoice needs a customer.';

  @override
  String get refuseNoLine => 'An invoice needs at least one line with a quantity.';

  @override
  String get refuseNoNumber => 'Only an issued invoice has a number.';

  @override
  String refuseNoPayment(String number) {
    return 'Invoice $number can no longer take a payment.';
  }

  @override
  String get refuseNoPaymentThis => 'This invoice can no longer take a payment.';

  @override
  String get refuseNothing => 'Nothing to receive. Check the amount and try again.';

  @override
  String get refuseOverCustomer => 'More than the customer owes. Check the amount and try again.';

  @override
  String get refuseOverInvoice => 'More than the invoice still owes. Check the amount and try again.';

  @override
  String remind(String late, String number, String name, String amount) {
    return '$late: invoice $number to $name, $amount';
  }

  @override
  String renumberGive(String number) {
    return 'Give it $number';
  }

  @override
  String renumberText(String number, String next) {
    return 'Invoice $number becomes invoice $next. The other invoice keeps $number.';
  }

  @override
  String get renumberTitle => 'Give it the next number?';

  @override
  String reportAllTime(String date) {
    return 'All time, as of $date';
  }

  @override
  String get reportBeforeTax => 'Before tax';

  @override
  String reportNoInvoices(String period) {
    return 'No invoices in $period.';
  }

  @override
  String get reportNone => 'None.';

  @override
  String get reportNoTax => 'No invoice has tax yet. Set a tax percent on an invoice, or for every new one in Business details.';

  @override
  String get reportOwedToday => 'Owed today, all time';

  @override
  String get reportOwing => 'Customers owing';

  @override
  String get reportTaxCharged => 'Tax charged';

  @override
  String get reportUnpaidCount => 'Unpaid invoices';

  @override
  String get rowCancelled => 'cancelled';

  @override
  String rowDue(String date) {
    return 'due $date';
  }

  @override
  String get rowEstimate => 'estimate';

  @override
  String get rowPaid => 'paid';

  @override
  String sendEstimateSubject(String business) {
    return 'Estimate from $business';
  }

  @override
  String get sendEstimateTitle => 'Send the estimate';

  @override
  String sendSubject(String number, String business) {
    return 'Invoice $number from $business';
  }

  @override
  String sendTitle(String number) {
    return 'Send invoice $number';
  }

  @override
  String get settingsDays => 'days';

  @override
  String get settingsDueAfter => 'Due after';

  @override
  String get settingsFooter => 'Footer';

  @override
  String get settingsFooterHint => 'Bank details, or how to pay';

  @override
  String get settingsName => 'Business name';

  @override
  String get settingsNameHelp => 'Left empty, the account name is used.';

  @override
  String get settingsNew => 'For a new invoice';

  @override
  String get settingsNext => 'Next number';

  @override
  String settingsNextText(String number) {
    return 'The next invoice is $number. A number already given is never given again.';
  }

  @override
  String get settingsNumberMissing => 'Enter a number, such as 1001';

  @override
  String get settingsNumbers => 'Numbers';

  @override
  String settingsNumberUsed(int number) {
    return 'Numbers up to $number are already given';
  }

  @override
  String get settingsPrefix => 'Prefix';

  @override
  String get settingsTaxNone => 'None';

  @override
  String get settingsTaxNumber => 'Tax number (optional)';

  @override
  String get settingsTop => 'At the top of every invoice';

  @override
  String get statement => 'Statement';

  @override
  String get statementCharged => 'Charged';

  @override
  String statementFor(String name) {
    return 'Statement for $name';
  }

  @override
  String statementHead(String name, String date) {
    return 'Statement for $name, $date';
  }

  @override
  String get statementOwed => 'Owed now';

  @override
  String statementPaid(String number) {
    return 'Paid on $number';
  }

  @override
  String statementPaidNote(String number, String note) {
    return 'Paid on $number, $note';
  }

  @override
  String get subtotal => 'Subtotal';

  @override
  String get takeBack => 'Take back';

  @override
  String takeBackText(String amount, String date) {
    return '$amount on $date no longer counts, and the invoices it paid are owed again.';
  }

  @override
  String takeBackTextLine(String amount, String date, String book) {
    return '$amount on $date no longer counts, and the invoices it paid are owed again. Its Cash In line in $book goes too.';
  }

  @override
  String get takeBackThis => 'Take back this payment';

  @override
  String get takeBackTitle => 'Take back this payment?';

  @override
  String get takenBack => 'Payment taken back';

  @override
  String get takenBackText => 'This payment no longer counts.';

  @override
  String get tax => 'Tax';

  @override
  String taxPercent(String percent) {
    return 'Tax $percent%';
  }

  @override
  String textDateDue(String date, String due) {
    return 'Date: $date, due $due';
  }

  @override
  String textLine(String what, String quantity, String price, String amount) {
    return '$what: $quantity x $price = $amount';
  }

  @override
  String get unitPrice => 'Unit price';

  @override
  String get unpaid => 'Unpaid';
}
