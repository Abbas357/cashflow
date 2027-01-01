// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'invoices_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class InvoicesTextsEn extends InvoicesTexts {
  InvoicesTextsEn([String locale = 'en']) : super(locale);

  @override
  String get age30 => '1 to 30 days late';

  @override
  String get age60 => '31 to 60 days late';

  @override
  String get age90 => '61 to 90 days late';

  @override
  String get ageMore => 'More than 90 days late';

  @override
  String get ageNotDue => 'Not yet due';

  @override
  String askAll(int count, String name, String amount, String business, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hello $name, a reminder that $amount is still owed to $business on $count invoices ($numbers). Thank you.',
    );
    return '$_temp0';
  }

  @override
  String askDue(String name, String number, String amount, String day) {
    return 'Hello $name, a reminder that invoice $number, $amount, is due on $day. Thank you.';
  }

  @override
  String askDueFrom(String name, String number, String business, String amount, String day) {
    return 'Hello $name, a reminder that invoice $number from $business, $amount, is due on $day. Thank you.';
  }

  @override
  String askLate(String name, String number, String amount, String day) {
    return 'Hello $name, a reminder that invoice $number, $amount, was due on $day and is still unpaid. Please pay it at your earliest. Thank you.';
  }

  @override
  String askLateFrom(String name, String number, String business, String amount, String day) {
    return 'Hello $name, a reminder that invoice $number from $business, $amount, was due on $day and is still unpaid. Please pay it at your earliest. Thank you.';
  }

  @override
  String get balanceDue => 'Balance due';

  @override
  String get billed => 'Billed';

  @override
  String get cancelInvoice => 'Cancel invoice';

  @override
  String get cancelled => 'Cancelled';

  @override
  String cancelledOn(String day) {
    return 'cancelled $day';
  }

  @override
  String get cancelText => 'It stays in the list with its number, and leaves every total. The number is not given again.';

  @override
  String cancelTitle(String number) {
    return 'Cancel invoice $number?';
  }

  @override
  String cashNote(int count, String numbers, String customer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Invoices $numbers: $customer',
      one: 'Invoice $numbers: $customer',
    );
    return '$_temp0';
  }

  @override
  String cashNoteMore(int count, String numbers, String customer, String note) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Invoices $numbers: $customer, $note',
      one: 'Invoice $numbers: $customer, $note',
    );
    return '$_temp0';
  }

  @override
  String get clash => 'Same number as another invoice';

  @override
  String get clashText => 'Same number as another invoice: both were issued on different devices while offline.';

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
  String get customers => 'Customers';

  @override
  String get customersNone => 'No customers yet';

  @override
  String get customersNoneText => 'A customer is added with their first invoice.';

  @override
  String datedOn(String day) {
    return 'Dated $day';
  }

  @override
  String get deleteEstimate => 'Delete estimate';

  @override
  String get deleteEstimateText => 'It goes altogether. It never had a number.';

  @override
  String get deleteEstimateTitle => 'Delete this estimate?';

  @override
  String get discount => 'Discount';

  @override
  String discountOf(String percent) {
    return 'Discount $percent%';
  }

  @override
  String dueOn(String day) {
    return 'due $day';
  }

  @override
  String get estimate => 'Estimate';

  @override
  String get formCustomerMissing => 'Enter the customer\'s name';

  @override
  String formDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
    );
    return '$_temp0';
  }

  @override
  String formEdit(String number) {
    return 'Edit invoice $number';
  }

  @override
  String get formEditEstimate => 'Edit estimate';

  @override
  String get formIssue => 'Issue invoice';

  @override
  String formLine(String line) {
    return 'Line $line: what';
  }

  @override
  String get formLineAdd => 'Add a line';

  @override
  String get formLineMissing => 'Add at least one line';

  @override
  String get formLineNoQuantity => 'Each line needs a quantity above zero';

  @override
  String get formLineRemove => 'Remove this line';

  @override
  String get formLines => 'Lines';

  @override
  String formNext(String number) {
    return 'Next number $number';
  }

  @override
  String get formNote => 'Note for the customer';

  @override
  String get formNoteHint => 'Thank you for your business';

  @override
  String get formOnReceipt => 'On receipt';

  @override
  String get formSaveEstimate => 'Save as estimate';

  @override
  String get formSums => 'Discount and tax';

  @override
  String get formTax => 'Tax percent (worked out after the discount)';

  @override
  String get goneTitle => 'Not here';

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
  String get homeAddHint => 'Make an invoice or estimate (Ctrl+N)';

  @override
  String homeAll(int count) {
    return 'All $count';
  }

  @override
  String get homeEmpty => 'No invoices here.';

  @override
  String homeEstimates(int count) {
    return 'Estimates $count';
  }

  @override
  String homeLate(String amount) {
    return '$amount overdue';
  }

  @override
  String get homeMake => 'Make an invoice';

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
  String get homeOwed => 'Owed to you';

  @override
  String homeOwing(int count, String month, String invoiced, String received) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers owe. In $month: $invoiced invoiced, $received received.',
      one: '1 customer owes. In $month: $invoiced invoiced, $received received.',
    );
    return '$_temp0';
  }

  @override
  String homePaid(int count) {
    return 'Paid $count';
  }

  @override
  String get homePaidUp => 'Every invoice is paid.';

  @override
  String get homeReceiveHint => 'Record money received (Ctrl+I)';

  @override
  String get homeSearch => 'Search by customer or number';

  @override
  String get homeStart => 'Bill your customers';

  @override
  String get homeStartText => 'Make an invoice with its lines, discount and tax, and send it as a PDF. See who has paid, who is late, and receive part or all of it.';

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
  String get invoiceNew => 'New invoice';

  @override
  String invoiceOf(String number) {
    return 'Invoice $number';
  }

  @override
  String get invoices => 'Invoices';

  @override
  String get invoicesNone => 'No invoices yet.';

  @override
  String get issue => 'Issue';

  @override
  String issueText(String number, String day) {
    return 'It becomes invoice $number, counts in the totals and is due on $day.';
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
  String get itemsNone => 'Things you bill often';

  @override
  String get itemsNoneText => 'Save an item with its price, and it is offered as you type a line on an invoice.';

  @override
  String left(String amount) {
    return '$amount left';
  }

  @override
  String lineTotal(String what, String times, String amount) {
    return '$what: $times = $amount';
  }

  @override
  String get numberNext => 'Next number';

  @override
  String get owed => 'Owed';

  @override
  String get owedNow => 'Owed now';

  @override
  String owes(String amount) {
    return 'Owes $amount';
  }

  @override
  String get paidInFull => 'Paid in full';

  @override
  String paidMore(String amount) {
    return 'Paid $amount more than the total. It was probably changed on another device after a payment; check the lines, or take a payment back.';
  }

  @override
  String get paidUp => 'Paid up';

  @override
  String get payments => 'Payments';

  @override
  String paymentShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'one payment for $count invoices',
    );
    return '$_temp0';
  }

  @override
  String get pdfBillTo => 'Bill to';

  @override
  String pdfDated(String day) {
    return 'Date $day';
  }

  @override
  String pdfDue(String day) {
    return 'Due $day';
  }

  @override
  String get pdfNotBill => 'This is an estimate, not a bill.';

  @override
  String pdfNumber(String number) {
    return 'No. $number';
  }

  @override
  String pdfPage(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get pdfPrice => 'Price';

  @override
  String get pdfStatementTo => 'To';

  @override
  String get quantity => 'Quantity';

  @override
  String get receipt => 'Payment receipt';

  @override
  String receiptAbout(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Invoices $numbers',
      one: 'Invoice $numbers',
    );
    return '$_temp0';
  }

  @override
  String receiptCashIn(String book) {
    return 'Also a Cash In line in $book.';
  }

  @override
  String receiptCashInGone(String book) {
    return 'Its Cash In line was deleted in $book.';
  }

  @override
  String get receiptGone => 'This payment no longer counts.';

  @override
  String get receiptGoneTitle => 'Payment taken back';

  @override
  String get receiptOwed => 'all their unpaid invoices';

  @override
  String receiptReceived(String amount) {
    return 'Payment received: $amount';
  }

  @override
  String get receive => 'Receive payment';

  @override
  String get receiveAmount => 'Amount received';

  @override
  String get receiveBy => 'Paid by';

  @override
  String get received => 'Received';

  @override
  String receiveFor(String number, String name) {
    return 'Invoice $number, $name';
  }

  @override
  String get receiveFrom => 'From';

  @override
  String receiveFull(String number) {
    return 'Invoice $number, in full';
  }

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
  String receivePart(String number) {
    return 'Invoice $number, part';
  }

  @override
  String get receivePays => 'This pays';

  @override
  String get receiveRetry => 'Check the amount and try again.';

  @override
  String get refuseCancelEstimate => 'An estimate is deleted, not cancelled.';

  @override
  String get refuseCancelled => 'A cancelled invoice cannot be changed.';

  @override
  String get refuseCancelPaid => 'Money has been received on this invoice. Take the payment back before cancelling it.';

  @override
  String get refuseCustomerMost => 'More than the customer owes.';

  @override
  String get refuseDeleteIssued => 'An issued invoice keeps its number: cancel it instead.';

  @override
  String get refuseInvoiceMost => 'More than the invoice still owes.';

  @override
  String get refuseNoCustomer => 'An invoice needs a customer.';

  @override
  String get refuseNoLine => 'An invoice needs at least one line with a quantity.';

  @override
  String get refuseNothing => 'Nothing to receive.';

  @override
  String get refusePaid => 'Money has been received on this invoice, so it cannot be changed. Take the payment back first.';

  @override
  String get refusePayment => 'This invoice can no longer take a payment.';

  @override
  String refusePaymentOn(String number) {
    return 'Invoice $number can no longer take a payment.';
  }

  @override
  String remind(String when, String number, String name, String amount) {
    return '$when: invoice $number to $name, $amount';
  }

  @override
  String renumberDo(String number) {
    return 'Give it $number';
  }

  @override
  String renumberText(String number, String next) {
    return 'Invoice $number becomes invoice $next. The other invoice keeps $number.';
  }

  @override
  String get renumberTitle => 'Give it the next number?';

  @override
  String get reportAgeNone => 'None.';

  @override
  String reportAllTime(String date) {
    return 'All time, as of $date';
  }

  @override
  String get reportBeforeTax => 'Before tax';

  @override
  String get reportCustomersOwing => 'Customers owing';

  @override
  String reportNone(String period) {
    return 'No invoices in $period.';
  }

  @override
  String get reportNoTax => 'No invoice has tax yet. Set a tax percent on an invoice, or for every new one in Business details.';

  @override
  String get reportOwedToday => 'Owed today, all time';

  @override
  String get reportTaxCharged => 'Tax charged';

  @override
  String get reportUnpaid => 'Unpaid invoices';

  @override
  String sendDated(String day) {
    return 'Date: $day';
  }

  @override
  String sendDatedDue(String day, String due) {
    return 'Date: $day, due $due';
  }

  @override
  String get sendEstimate => 'Send the estimate';

  @override
  String sendInvoice(String number) {
    return 'Send invoice $number';
  }

  @override
  String sendSubject(String number, String business) {
    return 'Invoice $number from $business';
  }

  @override
  String sendSubjectEstimate(String business) {
    return 'Estimate from $business';
  }

  @override
  String sendTo(String name) {
    return 'To: $name';
  }

  @override
  String get settings => 'Business details';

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
  String settingsNext(String number) {
    return 'The next invoice is $number. A number already given is never given again.';
  }

  @override
  String get settingsNumberMissing => 'Enter a number, such as 1001';

  @override
  String get settingsNumbers => 'Numbers';

  @override
  String settingsNumberUsed(String number) {
    return 'Numbers up to $number are already given';
  }

  @override
  String get settingsPrefix => 'Prefix';

  @override
  String get settingsPrefixHint => 'INV-';

  @override
  String get settingsTax => 'Tax number (optional)';

  @override
  String get settingsTop => 'At the top of every invoice';

  @override
  String get statement => 'Statement';

  @override
  String get statementCharged => 'Charged';

  @override
  String statementHead(String name, String day) {
    return 'Statement for $name, $day';
  }

  @override
  String statementOf(String name) {
    return 'Statement for $name';
  }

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
  String get takeBack => 'Take back this payment';

  @override
  String takeBackCashIn(String book) {
    return 'Its Cash In line in $book goes too.';
  }

  @override
  String get takeBackDo => 'Take back';

  @override
  String takeBackText(String amount, String day) {
    return '$amount on $day no longer counts, and the invoices it paid are owed again.';
  }

  @override
  String get takeBackTitle => 'Take back this payment?';

  @override
  String get tax => 'Tax';

  @override
  String taxNumber(String number) {
    return 'Tax number $number';
  }

  @override
  String taxOf(String percent) {
    return 'Tax $percent%';
  }

  @override
  String get tileCancelled => 'cancelled';

  @override
  String get tileEstimate => 'estimate';

  @override
  String get tilePaid => 'paid';

  @override
  String times(String quantity, String price) {
    return '$quantity x $price';
  }

  @override
  String get unitPrice => 'Unit price';

  @override
  String get unpaid => 'Unpaid';

  @override
  String get what => 'What';
}
