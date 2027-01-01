// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'shop_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ShopTextsEn extends ShopTexts {
  ShopTextsEn([String locale = 'en']) : super(locale);

  @override
  String get barcode => 'Barcode';

  @override
  String get belowZero => 'Cannot be below zero';

  @override
  String get boughtEmpty => 'Nothing bought yet';

  @override
  String get boughtEmptyText => 'Restocks show here, with what was paid and what is owed.';

  @override
  String get boughtUndoText => 'Its stock comes off again and its Cash Out line is removed.';

  @override
  String get boughtUndoTitle => 'Undo this restock?';

  @override
  String get cashBook => 'Cash book';

  @override
  String get cashReceived => 'Cash received';

  @override
  String get categoriesText => 'Group products into categories, like Drinks or Bakery, to find them faster.';

  @override
  String categoryProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
    );
    return '$_temp0';
  }

  @override
  String get categoryRemoveText => 'Its products stay, with no category.';

  @override
  String get change => 'Change';

  @override
  String get charge => 'Charge';

  @override
  String get chargeBack => 'Back to the ticket';

  @override
  String get chargeBank => 'Bank';

  @override
  String get chargeCard => 'Card';

  @override
  String get chargeCash => 'Cash';

  @override
  String get chargeChange => 'Change to give back';

  @override
  String get chargeChoose => 'Choose the customer';

  @override
  String chargeDone(int number) {
    return 'Sale $number saved';
  }

  @override
  String chargeDoneChange(int number, String amount) {
    return 'Sale $number saved. Change $amount';
  }

  @override
  String get chargeExact => 'Exact';

  @override
  String chargeOnCredit(String amount) {
    return '$amount goes on their credit.';
  }

  @override
  String chargeOnCreditOf(String amount, String name) {
    return '$amount goes on $name\'s credit.';
  }

  @override
  String get chargeOneMonth => '1 month';

  @override
  String get chargeOneWeek => '1 week';

  @override
  String chargeOwes(String amount) {
    return 'Already owes $amount';
  }

  @override
  String get chargeOwesNothing => 'Owes nothing now';

  @override
  String get chargePaidNow => 'Paid now (optional, in cash)';

  @override
  String get chargePaysAll => 'That pays it all. Choose Cash instead.';

  @override
  String get chargeSaving => 'Saving';

  @override
  String chargeShort(String amount) {
    return 'Short by $amount. Choose Credit to owe the rest.';
  }

  @override
  String get chargeStillToPay => 'Still to pay';

  @override
  String chargeTake(String amount, String method) {
    String _temp0 = intl.Intl.selectLogic(
      method,
      {
        'cash': 'Take $amount by cash, then press Done.',
        'card': 'Take $amount by card, then press Done.',
        'bank': 'Take $amount by bank transfer, then press Done.',
        'other': 'Take $amount by mobile wallet, then press Done.',
      },
    );
    return '$_temp0';
  }

  @override
  String get chargeTotal => 'Total to pay';

  @override
  String get chargeTwoWeeks => '2 weeks';

  @override
  String get chargeWallet => 'Wallet';

  @override
  String get chargeWhoMissing => 'Choose who is buying on credit.';

  @override
  String get cost => 'Cost';

  @override
  String get countNoChange => 'No change';

  @override
  String get countNow => 'On the shelf now';

  @override
  String get countStock => 'Count stock';

  @override
  String countTitle(String name) {
    return 'Count $name';
  }

  @override
  String get countWhy => 'Why';

  @override
  String get credit => 'Credit';

  @override
  String get customer => 'Customer';

  @override
  String get customerAdd => 'Add someone new';

  @override
  String customerAddNamed(String name) {
    return 'Add \"$name\"';
  }

  @override
  String get customerFromContacts => 'From contacts';

  @override
  String get customerGoneText => 'This person was removed.';

  @override
  String get customerGotPaid => 'Got paid';

  @override
  String get customerLineIn => 'A Cash In line is added to the cash book.';

  @override
  String get customerLineOut => 'A Cash Out line is added to the cash book.';

  @override
  String get customerNameMissing => 'Type a name';

  @override
  String get customerNew => 'New customer or supplier';

  @override
  String customerOnCredit(String sale) {
    return '$sale on credit';
  }

  @override
  String get customerPaidThem => 'Paid them';

  @override
  String customerPaidYou(String name) {
    return '$name paid you';
  }

  @override
  String customerPaidYouBy(String method) {
    String _temp0 = intl.Intl.selectLogic(
      method,
      {
        'cash': 'Paid you (cash)',
        'card': 'Paid you (card)',
        'bank': 'Paid you (bank transfer)',
        'other': 'Paid you (mobile wallet)',
      },
    );
    return '$_temp0';
  }

  @override
  String get customerPaymentRemove => 'Remove this payment?';

  @override
  String get customerPaymentRemoveText => 'Its line in the cash book is removed too.';

  @override
  String get customerPhoneHelp => 'For reminders and receipts';

  @override
  String get customerRemoveText => 'Old sales keep their receipts, with no name on them.';

  @override
  String get customerReturned => 'Items returned';

  @override
  String get customers => 'Customers';

  @override
  String customerSales(int count, String amount) {
    return '$count for $amount';
  }

  @override
  String get customersEmpty => 'No customers yet';

  @override
  String get customersEmptyText => 'Add customers who buy on credit, and suppliers you buy stock from. Choose a customer on the ticket to sell on credit.';

  @override
  String get customerSettled => 'All settled';

  @override
  String get customerSettleFirst => 'Settle what is owed first';

  @override
  String get customersNobody => 'Nobody here';

  @override
  String get customersNoMatch => 'Nobody matches.';

  @override
  String get customersOwe => 'Owe you';

  @override
  String get customersOweYou => 'Customers owe you';

  @override
  String get customersPick => 'Pick someone';

  @override
  String get customersPickText => 'What they owe, or what you owe them, shows here.';

  @override
  String get customersSearchHint => 'Search by name or phone';

  @override
  String get customerStockOnCredit => 'Stock bought on credit';

  @override
  String customerYouPaid(String name) {
    return 'You paid $name';
  }

  @override
  String customerYouPaidBy(String method) {
    String _temp0 = intl.Intl.selectLogic(
      method,
      {
        'cash': 'You paid (cash)',
        'card': 'You paid (card)',
        'bank': 'You paid (bank transfer)',
        'other': 'You paid (mobile wallet)',
      },
    );
    return '$_temp0';
  }

  @override
  String get details => 'Shop details for receipts';

  @override
  String get detailsLast => 'Last line';

  @override
  String get detailsLastHint => 'Thank you for shopping with us';

  @override
  String get discount => 'Discount';

  @override
  String get discountAdd => 'Add a discount';

  @override
  String get discountAmountOff => 'Amount off';

  @override
  String get discountApply => 'Apply';

  @override
  String get discountNone => 'No discount';

  @override
  String discountPercent(String percent) {
    return 'Discount ($percent%)';
  }

  @override
  String get discountPercentChoice => 'Percent';

  @override
  String get discountPercentOff => 'Percent off';

  @override
  String get discounts => 'Discounts';

  @override
  String discountTotal(String amount) {
    return 'On a total of $amount';
  }

  @override
  String get due => 'Due';

  @override
  String dueOn(String date) {
    return 'due $date';
  }

  @override
  String expiredAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expired $days days ago',
      one: 'Expired 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String expires(String date) {
    return 'Expires $date';
  }

  @override
  String expiresIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }

  @override
  String get expiresOnTitle => 'Expires on';

  @override
  String get expiresToday => 'Expires today';

  @override
  String get expiring => 'Expiring';

  @override
  String get guideAdd => 'Press here to add the first thing you sell.';

  @override
  String get guideCharge => 'Then press here to take the money. The sale is saved, and the stock goes down by itself.';

  @override
  String get guideName => 'Type what it is called.';

  @override
  String get guidePrice => 'Type the price you sell it for.';

  @override
  String get guideProduct => 'Here is your product. To sell one, press it and it goes on the ticket.';

  @override
  String get guideSave => 'Press to save the product.';

  @override
  String heldAt(String time, String names) {
    return 'Held at $time:  $names';
  }

  @override
  String get heldHold => 'Hold this ticket (F4)';

  @override
  String heldItems(String count) {
    return '$count items';
  }

  @override
  String get heldNone => 'No tickets on hold';

  @override
  String get heldNoneText => 'Hold a ticket to serve someone else, then pick it up here.';

  @override
  String get heldThrowAway => 'Throw away';

  @override
  String get heldTitle => 'Tickets on hold';

  @override
  String get historyCorrected => 'Corrected';

  @override
  String historyCorrectedWhy(String reason) {
    return 'Corrected: $reason';
  }

  @override
  String historyReturned(int number) {
    return 'Returned from sale $number';
  }

  @override
  String historySold(int number) {
    return 'Sold, sale $number';
  }

  @override
  String get importColumns => 'It needs a name and a price column';

  @override
  String get importEmpty => 'The file is empty';

  @override
  String get inStock => 'In stock';

  @override
  String inStockMinimum(String count) {
    return 'In stock, minimum $count';
  }

  @override
  String get item => 'Item';

  @override
  String get itemOne => '1 item';

  @override
  String items(String count) {
    return '$count items';
  }

  @override
  String get labelsFailed => 'The labels could not be made. Check the barcodes.';

  @override
  String get labelsMake => 'Make PDF';

  @override
  String get labelsNoBarcode => 'Give it a barcode first';

  @override
  String get labelsNoneHas => 'No product has a barcode yet';

  @override
  String get labelsPrint => 'Print barcode labels';

  @override
  String get labelsPrintButton => 'Print labels';

  @override
  String get labelsTitle => 'Price labels';

  @override
  String get lowStock => 'Low stock';

  @override
  String lowStockMinimum(String count) {
    return 'Low stock, minimum $count';
  }

  @override
  String margin(String percent) {
    return 'Margin $percent%';
  }

  @override
  String menuHeld(int count) {
    return 'Tickets on hold ($count)';
  }

  @override
  String get menuLast => 'Last receipt';

  @override
  String get menuQuick => 'Quick sale (no product)';

  @override
  String get nameOrBarcode => 'Name or barcode';

  @override
  String get noCategory => 'No category';

  @override
  String get noDate => 'No date';

  @override
  String get noSales => 'No sales in this period.';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String notePaid(String name) {
    return 'Paid $name';
  }

  @override
  String notePaymentFrom(String name) {
    return 'Payment from $name';
  }

  @override
  String noteReturn(int number) {
    return 'Return on sale $number';
  }

  @override
  String noteSaleBy(int number, String method) {
    return 'Sale $number ($method)';
  }

  @override
  String noteStockFrom(String name) {
    return 'Stock from $name';
  }

  @override
  String get nothingHere => 'Nothing here';

  @override
  String get onCredit => 'On credit';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get overviewAtCost => 'Worth at cost';

  @override
  String get overviewAtPrice => 'Worth at selling price';

  @override
  String overviewAverage(String amount) {
    return 'Average $amount';
  }

  @override
  String get overviewBest => 'Best sellers';

  @override
  String overviewBestDay(String day) {
    return 'Best: day $day';
  }

  @override
  String overviewBusiest(String hour) {
    return 'Busiest: $hour:00';
  }

  @override
  String get overviewByCategory => 'Sales by category';

  @override
  String get overviewByDay => 'Sales by day';

  @override
  String get overviewByHour => 'Sales by hour';

  @override
  String get overviewByPerson => 'Sales by person';

  @override
  String get overviewCount => 'Number of sales';

  @override
  String overviewDay(String day, String amount) {
    return 'Day $day: $amount';
  }

  @override
  String get overviewExpiring => 'Expiring soon';

  @override
  String overviewHour(String hour, String amount) {
    return '$hour:00: $amount';
  }

  @override
  String get overviewLow => 'Low on stock';

  @override
  String overviewLowAll(int count) {
    return 'All $count';
  }

  @override
  String get overviewLowNone => 'Everything is above its minimum.';

  @override
  String get overviewMethods => 'How customers paid';

  @override
  String get overviewOnCredit => 'Sold on credit';

  @override
  String overviewPerson(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name  ·  $count sales',
      one: '$name  ·  1 sale',
    );
    return '$_temp0';
  }

  @override
  String get overviewProfitIn => 'Profit in it';

  @override
  String get overviewRefunds => 'Refunds';

  @override
  String get overviewSomeone => 'Someone else';

  @override
  String get overviewStock => 'Stock on hand';

  @override
  String get overviewUnsold => 'Not sold in 30 days';

  @override
  String overviewUnsoldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
    );
    return '$_temp0';
  }

  @override
  String overviewUnsoldMore(String amount, String names) {
    return '$amount at cost: $names and more';
  }

  @override
  String overviewUnsoldNames(String amount, String names) {
    return '$amount at cost: $names';
  }

  @override
  String owedAmount(String amount) {
    return '$amount owed';
  }

  @override
  String get owesYou => 'Owes you';

  @override
  String paidBy(String method) {
    String _temp0 = intl.Intl.selectLogic(
      method,
      {
        'cash': 'Paid by cash',
        'card': 'Paid by card',
        'bank': 'Paid by bank transfer',
        'other': 'Paid by mobile wallet',
      },
    );
    return '$_temp0';
  }

  @override
  String payCreditAnd(String method) {
    String _temp0 = intl.Intl.selectLogic(
      method,
      {
        'cash': 'Cash and credit',
        'card': 'Card and credit',
        'bank': 'Bank transfer and credit',
        'other': 'Mobile wallet and credit',
      },
    );
    return '$_temp0';
  }

  @override
  String get periodSevenDays => '7 days';

  @override
  String get periodWeek => 'This week';

  @override
  String get price => 'Price';

  @override
  String get product => 'Product';

  @override
  String get productAdd => 'Add product';

  @override
  String get productAddFirst => 'Add a product';

  @override
  String get productBarcodeHelp => 'Scan it, type it, or make one for loose goods';

  @override
  String get productBarcodeMake => 'Make a barcode';

  @override
  String get productCost => 'Cost price';

  @override
  String get productCostHelp => 'What you pay for it';

  @override
  String get productEdit => 'Edit product';

  @override
  String get productExpiryDates => 'Expiry dates';

  @override
  String productExpiryLine(String quantity, String date) {
    return '$quantity expire $date';
  }

  @override
  String get productExpiryOptional => 'Expiry date (optional)';

  @override
  String get productGone => 'Removed';

  @override
  String get productGoneText => 'This product is no longer in the catalogue.';

  @override
  String get productHistory => 'Stock history';

  @override
  String get productHistoryNone => 'No change yet.';

  @override
  String get productMinimum => 'Minimum stock';

  @override
  String get productMinimumHelp => 'Low stock at or under this';

  @override
  String get productNameMissing => 'Give the product a name';

  @override
  String get productNew => 'New product';

  @override
  String get productPrice => 'Selling price';

  @override
  String get productPriceMissing => 'Type the selling price';

  @override
  String productPricePer(String unit) {
    return 'Price per $unit';
  }

  @override
  String get productProfitEach => 'Profit each';

  @override
  String get productRemoveText => 'It leaves the catalogue. Old sales and receipts keep its name and price.';

  @override
  String get products => 'Products';

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String get productsEmpty => 'No products yet';

  @override
  String get productsEmptyText => 'Add what you sell, with its price and stock. Scan its barcode to fill it in.';

  @override
  String get productsExport => 'Export products (CSV)';

  @override
  String productsFile(String shop) {
    return '$shop products';
  }

  @override
  String productsFileFailed(String error) {
    return 'Could not read the file: $error';
  }

  @override
  String get productsImport => 'Import products (CSV)';

  @override
  String productsImported(int added, int updated) {
    return '$added added, $updated updated';
  }

  @override
  String get productsNoMatch => 'No product matches.';

  @override
  String get productsNoneExpiring => 'Nothing expires in the next 30 days.';

  @override
  String get productsNoneLow => 'No product is low on stock.';

  @override
  String get productsNoneOut => 'Nothing is out of stock.';

  @override
  String get productSoldBy => 'Sold by';

  @override
  String productsRestock(int count) {
    return 'Restock these $count';
  }

  @override
  String get productStockHelp => 'Change it with Count stock';

  @override
  String get productStockLater => 'Stock can be added later with Restock.';

  @override
  String get productStockNow => 'In stock now';

  @override
  String productsWorth(String cost, String price) {
    return 'Stock worth $cost at cost, $price to sell';
  }

  @override
  String productTwin(String name) {
    return 'Already on $name';
  }

  @override
  String get productWholesale => 'Wholesale price (optional)';

  @override
  String get productWholesaleHelp => 'Used when Wholesale is on for a ticket';

  @override
  String get profit => 'Profit';

  @override
  String get reasonCounted => 'Counted';

  @override
  String get reasonDamaged => 'Damaged';

  @override
  String get reasonExpired => 'Expired';

  @override
  String get reasonImported => 'Imported';

  @override
  String get reasonLost => 'Lost or stolen';

  @override
  String get reasonUsed => 'Used in the shop';

  @override
  String get receipt => 'Receipt';

  @override
  String get receiptCopied => 'Receipt copied';

  @override
  String receiptCredited(String amount) {
    return '$amount of it taken off what the customer owes.';
  }

  @override
  String receiptCustomer(String name) {
    return 'Customer: $name';
  }

  @override
  String receiptDiscount(String amount) {
    return 'Discount: $amount';
  }

  @override
  String receiptHead(int number, String date) {
    return 'Receipt $number, $date';
  }

  @override
  String receiptLineReturned(String line, String count) {
    return '$line   ($count returned)';
  }

  @override
  String receiptNumber(int number) {
    return 'Receipt $number';
  }

  @override
  String receiptOnCredit(String amount) {
    return 'On credit: $amount';
  }

  @override
  String receiptOnCreditDue(String amount, String date) {
    return 'On credit: $amount, due $date';
  }

  @override
  String receiptPaid(String method, String amount) {
    String _temp0 = intl.Intl.selectLogic(
      method,
      {
        'cash': 'Paid by cash: $amount',
        'card': 'Paid by card: $amount',
        'bank': 'Paid by bank transfer: $amount',
        'other': 'Paid by mobile wallet: $amount',
      },
    );
    return '$_temp0';
  }

  @override
  String receiptProduct(String name, String count, String price, String total) {
    return '$name: $count x $price = $total';
  }

  @override
  String receiptReturned(String amount) {
    return 'Returned: $amount';
  }

  @override
  String receiptTimes(String count, String what) {
    return '$count x $what';
  }

  @override
  String receiptTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String removeTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get reportAtCost => 'Stock at cost';

  @override
  String get reportAtPrice => 'At sale price';

  @override
  String get reportCostColumn => 'At cost';

  @override
  String get reportCustomersOwing => 'Customers owing';

  @override
  String get reportEvery => 'Every receipt';

  @override
  String get reportFailed => 'The sales could not be read';

  @override
  String get reportFailedText => 'Something went wrong reading this period from the device.';

  @override
  String get reportLow => 'Low';

  @override
  String get reportLowOrOut => 'Low or out';

  @override
  String get reportMinimum => 'Minimum';

  @override
  String get reportNextDue => 'Next due';

  @override
  String get reportNobodyOwes => 'No customer owes the shop.';

  @override
  String get reportNoCost => 'Sold with no cost price';

  @override
  String get reportNoCostPrice => 'No cost';

  @override
  String get reportNoCostText => 'Some items sold have no cost price, so all of their price counts as profit. Profit marked in amber includes them. Add a cost price to a product to count it.';

  @override
  String get reportNoneLow => 'Nothing is low or out.';

  @override
  String reportNoSales(String period) {
    return 'No sales in $period.';
  }

  @override
  String get reportNoStock => 'No stock. Add products and buy stock to start.';

  @override
  String get reportNote => 'Note';

  @override
  String get reportOut => 'Out';

  @override
  String get reportOwes => 'Owes';

  @override
  String get reportReceipts => 'Receipts';

  @override
  String get reportSince => 'Since';

  @override
  String get reportSuppliers => 'Suppliers you owe';

  @override
  String get reportValue => 'Value of the stock';

  @override
  String get restock => 'Restock';

  @override
  String restockAdded(String product) {
    return '$product added';
  }

  @override
  String get restockCameIn => 'Came in';

  @override
  String get restockChoose => 'Choose a product';

  @override
  String get restockCostEach => 'Cost each';

  @override
  String get restockCostWrong => 'A cost cannot be below zero';

  @override
  String get restockCountMissing => 'Type how many came in';

  @override
  String get restockExpiry => 'Expiry date';

  @override
  String restockInStock(String quantity) {
    return 'In stock $quantity';
  }

  @override
  String get restockLineOut => 'Adds a Cash Out line to the cash book';

  @override
  String restockNoProduct(String code) {
    return 'No product with $code';
  }

  @override
  String get restockNoteHint => 'Bill number';

  @override
  String restockOwed(String amount) {
    return '$amount owed to the supplier';
  }

  @override
  String get restockPaidNow => 'Paid now';

  @override
  String get restockSave => 'Add to stock';

  @override
  String get restockSupplier => 'Supplier (optional)';

  @override
  String get restockSupplierMissing => 'Choose the supplier, to remember what you owe them';

  @override
  String get restockSupplierText => 'Who the stock came from';

  @override
  String get restockTakeOut => 'Take out';

  @override
  String get restockTotal => 'Total cost';

  @override
  String returnCash(String amount) {
    return '$amount is given back in cash, a Cash Out line in the cash book.';
  }

  @override
  String returnCredited(String amount) {
    return '$amount comes off what the customer owes.';
  }

  @override
  String get returned => 'Returned';

  @override
  String get returnRefund => 'Refund';

  @override
  String get returnSave => 'Return';

  @override
  String returnSold(String count) {
    return 'Sold $count';
  }

  @override
  String returnSoldBack(String count, String back) {
    return 'Sold $count, $back back already';
  }

  @override
  String returnTitle(int number) {
    return 'Return from sale $number';
  }

  @override
  String get saleGone => 'Sale undone';

  @override
  String get saleGoneText => 'This sale no longer counts.';

  @override
  String saleNumber(int number) {
    return 'Sale $number';
  }

  @override
  String get saleReturn => 'Return items';

  @override
  String get sales => 'Sales';

  @override
  String salesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales',
      one: '1 sale',
    );
    return '$_temp0';
  }

  @override
  String get salesEmpty => 'No sales';

  @override
  String get salesEmptyText => 'Sales in this period show here.';

  @override
  String salesFromTo(String from, String to) {
    return '$from to $to';
  }

  @override
  String salesMore(String names, int count) {
    return '$names +$count more';
  }

  @override
  String salesNoMatch(String words) {
    return 'No sale matches \"$words\".';
  }

  @override
  String get salesNoneToday => 'No sale yet today.';

  @override
  String get salesPick => 'Pick a sale';

  @override
  String get salesPickText => 'Its receipt shows here, with print, return and undo.';

  @override
  String get salesSearchHint => 'Search by product, customer or sale number';

  @override
  String get saleUndo => 'Undo sale';

  @override
  String saleUndone(int number) {
    return 'Sale $number undone';
  }

  @override
  String get saleUndoText => 'Its items go back into stock and its line in the cash book is removed.';

  @override
  String get saleUndoTextCredit => 'Its items go back into stock and its line in the cash book is removed, and the customer no longer owes it.';

  @override
  String saleUndoTitle(int number) {
    return 'Undo sale $number?';
  }

  @override
  String get scan => 'Scan';

  @override
  String get scanBarcode => 'Scan a barcode';

  @override
  String get searchHint => 'Search by name or barcode';

  @override
  String get sell => 'Sell';

  @override
  String sellAdded(String product, String quantity, String total) {
    return '$product  x$quantity   $total in all';
  }

  @override
  String get sellAllGood => 'All good';

  @override
  String get sellAllProducts => 'All products';

  @override
  String sellAt(String quantity, String unit, String price) {
    return '$quantity $unit at $price';
  }

  @override
  String get sellAverage => 'Average sale';

  @override
  String get sellByCategory => 'Sell by category';

  @override
  String get sellByCategoryText => 'Tap a category and type the amount, or add products to sell them by name or barcode.';

  @override
  String get sellCategories => 'CATEGORIES';

  @override
  String get sellClear => 'Clear the ticket';

  @override
  String get sellClearText => 'Everything on it is taken off. Nothing is sold.';

  @override
  String get sellClearTitle => 'Clear the ticket?';

  @override
  String sellCustomerOwes(String name, String amount) {
    return '$name  owes $amount';
  }

  @override
  String sellEach(String price) {
    return '$price each';
  }

  @override
  String get sellEmpty => 'Set up your shop';

  @override
  String get sellEmptyText => 'Add products with their price and barcode, or sell without a list: use Quick sale and type the amount.';

  @override
  String get sellHold => 'Hold';

  @override
  String get sellInstant => 'Instant sale';

  @override
  String get sellInstantShort => 'Instant';

  @override
  String get sellInstantText => 'Instant sale: each scan is a sale at once, with no Charge step';

  @override
  String get sellKeyDelete => 'Del';

  @override
  String get sellKeyEnter => 'Enter';

  @override
  String get sellNewBarcode => 'New barcode';

  @override
  String sellNewBarcodeText(String code) {
    return 'No product has the code $code. Add it as a new product?';
  }

  @override
  String get sellNoItems => 'No items yet';

  @override
  String sellNoMatch(String words) {
    return 'No product matches \"$words\".';
  }

  @override
  String get sellNoneFound => 'No product has that name or barcode.';

  @override
  String get sellNoneInCategory => 'No products in this category yet.';

  @override
  String get sellOrAmount => 'Or the amount';

  @override
  String get sellOrAmountHelp => 'Type what the customer wants to spend';

  @override
  String get sellPriceEach => 'Price each';

  @override
  String sellPriceOf(String price, String unit) {
    String _temp0 = intl.Intl.selectLogic(
      unit,
      {
        'piece': '$price a piece',
        'kg': '$price a kilogram',
        'litre': '$price a litre',
        'other': '$price a pack',
      },
    );
    return '$_temp0';
  }

  @override
  String get sellQuantity => 'Quantity';

  @override
  String get sellQuick => 'Quick sale';

  @override
  String sellQuickOf(String category) {
    return 'Quick sale: $category';
  }

  @override
  String get sellQuickText => 'Type an amount';

  @override
  String get sellScan => 'Scan with the camera';

  @override
  String get sellScannerHint => 'A barcode scanner works anywhere on this screen';

  @override
  String get sellSearchHint => 'Search by name or barcode   ( / )';

  @override
  String sellSold(String name, String amount) {
    return 'Sold $name: $amount';
  }

  @override
  String sellSoldFor(String name, String amount) {
    return 'Sold $name for $amount';
  }

  @override
  String get sellTicket => 'Ticket';

  @override
  String get sellTicketEmpty => 'Tap a product or scan a barcode';

  @override
  String get sellTill => 'Till';

  @override
  String get sellTillClosed => 'Closed';

  @override
  String sellTillSince(String time) {
    return 'Open since $time';
  }

  @override
  String get sellToday => 'Today\'s sales';

  @override
  String sellToReorder(int count) {
    return '$count to reorder';
  }

  @override
  String get sellViewOnly => 'You can only view this shop.';

  @override
  String get shop => 'Shop';

  @override
  String get stockBought => 'Stock bought';

  @override
  String stockLeft(String quantity) {
    return '$quantity left';
  }

  @override
  String stockLow(String quantity) {
    return 'Low: $quantity';
  }

  @override
  String get stockOpening => 'Opening stock';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get supplier => 'Supplier';

  @override
  String get tillAtStart => 'Cash at the start';

  @override
  String get tillClose => 'Close the till';

  @override
  String get tillCounted => 'Cash counted';

  @override
  String get tillExpected => 'Cash expected now';

  @override
  String get tillExpectedText => 'The start, plus cash sales and other cash lines since, less cash paid out.';

  @override
  String get tillInDrawer => 'Cash in the drawer';

  @override
  String get tillLast => 'Last closes';

  @override
  String get tillMatched => 'Matched';

  @override
  String get tillMatches => 'Matches';

  @override
  String get tillMore => 'More than expected';

  @override
  String get tillOpen => 'Open the till';

  @override
  String get tillOpened => 'Opened';

  @override
  String get tillOpenText => 'Count the cash in the drawer before the first sale.';

  @override
  String tillOver(String amount) {
    return 'Over $amount';
  }

  @override
  String get tillShort => 'Short';

  @override
  String tillShortBy(String amount) {
    return 'Short $amount';
  }

  @override
  String get wholesale => 'Wholesale';

  @override
  String get youOwe => 'You owe';

  @override
  String get youOweSuppliers => 'You owe suppliers';
}
