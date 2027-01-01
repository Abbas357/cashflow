import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'shop_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ShopTexts
/// returned by `ShopTexts.of(context)`.
///
/// Applications need to include `ShopTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/shop_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ShopTexts.localizationsDelegates,
///   supportedLocales: ShopTexts.supportedLocales,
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
/// be consistent with the languages listed in the ShopTexts.supportedLocales
/// property.
abstract class ShopTexts {
  ShopTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ShopTexts of(BuildContext context) {
    return Localizations.of<ShopTexts>(context, ShopTexts)!;
  }

  static const LocalizationsDelegate<ShopTexts> delegate = _ShopTextsDelegate();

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

  /// The label of a field, and a small heading.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcode;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'Cannot be below zero'**
  String get belowZero;

  /// No description provided for @boughtEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing bought yet'**
  String get boughtEmpty;

  /// No description provided for @boughtEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Restocks show here, with what was paid and what is owed.'**
  String get boughtEmptyText;

  /// "Cash Out" is the button cashOut of the shared texts.
  ///
  /// In en, this message translates to:
  /// **'Its stock comes off again and its Cash Out line is removed.'**
  String get boughtUndoText;

  /// No description provided for @boughtUndoTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo this restock?'**
  String get boughtUndoTitle;

  /// The name of a page.
  ///
  /// In en, this message translates to:
  /// **'Cash book'**
  String get cashBook;

  /// The label of an amount, and a line of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get cashReceived;

  /// No description provided for @categoriesText.
  ///
  /// In en, this message translates to:
  /// **'Group products into categories, like Drinks or Bakery, to find them faster.'**
  String get categoriesText;

  /// Under a category.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} products}}'**
  String categoryProducts(int count);

  /// No description provided for @categoryRemoveText.
  ///
  /// In en, this message translates to:
  /// **'Its products stay, with no category.'**
  String get categoryRemoveText;

  /// A line of a receipt: the money given back to the customer.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// A title and a button: takes the money for a ticket.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get charge;

  /// Shown when the mouse rests on an arrow. "Ticket" is the list of what a customer buys.
  ///
  /// In en, this message translates to:
  /// **'Back to the ticket'**
  String get chargeBack;

  /// A way to pay: a bank transfer.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get chargeBank;

  /// A way to pay.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get chargeCard;

  /// A way to pay.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get chargeCash;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Change to give back'**
  String get chargeChange;

  /// No description provided for @chargeChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose the customer'**
  String get chargeChoose;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Sale {number} saved'**
  String chargeDone(int number);

  /// A short notice. "Change" is the money to give back to the customer.
  ///
  /// In en, this message translates to:
  /// **'Sale {number} saved. Change {amount}'**
  String chargeDoneChange(int number, String amount);

  /// A button: the customer gives just the total.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get chargeExact;

  /// In a sale on credit, before the customer is chosen.
  ///
  /// In en, this message translates to:
  /// **'{amount} goes on their credit.'**
  String chargeOnCredit(String amount);

  /// In a sale on credit.
  ///
  /// In en, this message translates to:
  /// **'{amount} goes on {name}\'s credit.'**
  String chargeOnCreditOf(String amount, String name);

  /// A choice: the money is due after this long.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get chargeOneMonth;

  /// A choice: the money is due after this long.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get chargeOneWeek;

  /// About a customer.
  ///
  /// In en, this message translates to:
  /// **'Already owes {amount}'**
  String chargeOwes(String amount);

  /// About a customer.
  ///
  /// In en, this message translates to:
  /// **'Owes nothing now'**
  String get chargeOwesNothing;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid now (optional, in cash)'**
  String get chargePaidNow;

  /// Under the amount paid now, in a sale on credit. "Cash" is the choice chargeCash.
  ///
  /// In en, this message translates to:
  /// **'That pays it all. Choose Cash instead.'**
  String get chargePaysAll;

  /// A button, while the sale is saved.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get chargeSaving;

  /// Under the cash received: what is missing. "Credit" is the choice credit.
  ///
  /// In en, this message translates to:
  /// **'Short by {amount}. Choose Credit to owe the rest.'**
  String chargeShort(String amount);

  /// Above an amount: the cash received is less than the total.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get chargeStillToPay;

  /// "Done" is the button done. The last one is a mobile wallet.
  ///
  /// In en, this message translates to:
  /// **'{method, select, cash{Take {amount} by cash, then press Done.} card{Take {amount} by card, then press Done.} bank{Take {amount} by bank transfer, then press Done.} other{Take {amount} by mobile wallet, then press Done.}}'**
  String chargeTake(String amount, String method);

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Total to pay'**
  String get chargeTotal;

  /// A choice: the money is due after this long.
  ///
  /// In en, this message translates to:
  /// **'2 weeks'**
  String get chargeTwoWeeks;

  /// A way to pay: a mobile wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get chargeWallet;

  /// No description provided for @chargeWhoMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose who is buying on credit.'**
  String get chargeWhoMissing;

  /// The head of a column, and a small heading: what the shop paid for one.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// Under the number that was counted.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get countNoChange;

  /// The label of a number.
  ///
  /// In en, this message translates to:
  /// **'On the shelf now'**
  String get countNow;

  /// A button: counts what is on the shelf.
  ///
  /// In en, this message translates to:
  /// **'Count stock'**
  String get countStock;

  /// A title: the stock of a product is counted.
  ///
  /// In en, this message translates to:
  /// **'Count {name}'**
  String countTitle(String name);

  /// Above the reasons, such as Damaged.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get countWhy;

  /// A way to pay, and a heading: the customer pays later.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get credit;

  /// A heading, a title, the head of a column, and a line of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @customerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add someone new'**
  String get customerAdd;

  /// In a list of people: adds the name that was typed.
  ///
  /// In en, this message translates to:
  /// **'Add \"{name}\"'**
  String customerAddNamed(String name);

  /// Shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'From contacts'**
  String get customerFromContacts;

  /// No description provided for @customerGoneText.
  ///
  /// In en, this message translates to:
  /// **'This person was removed.'**
  String get customerGoneText;

  /// A button: the person paid the shop.
  ///
  /// In en, this message translates to:
  /// **'Got paid'**
  String get customerGotPaid;

  /// "Cash In" is the button cashIn of the shared texts.
  ///
  /// In en, this message translates to:
  /// **'A Cash In line is added to the cash book.'**
  String get customerLineIn;

  /// "Cash Out" is the button cashOut of the shared texts.
  ///
  /// In en, this message translates to:
  /// **'A Cash Out line is added to the cash book.'**
  String get customerLineOut;

  /// No description provided for @customerNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Type a name'**
  String get customerNameMissing;

  /// No description provided for @customerNew.
  ///
  /// In en, this message translates to:
  /// **'New customer or supplier'**
  String get customerNew;

  /// A line of the history of a customer. The value is such as "Sale 12".
  ///
  /// In en, this message translates to:
  /// **'{sale} on credit'**
  String customerOnCredit(String sale);

  /// A button: the shop paid the person.
  ///
  /// In en, this message translates to:
  /// **'Paid them'**
  String get customerPaidThem;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'{name} paid you'**
  String customerPaidYou(String name);

  /// A line of the history of a customer. The last one is a mobile wallet.
  ///
  /// In en, this message translates to:
  /// **'{method, select, cash{Paid you (cash)} card{Paid you (card)} bank{Paid you (bank transfer)} other{Paid you (mobile wallet)}}'**
  String customerPaidYouBy(String method);

  /// No description provided for @customerPaymentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this payment?'**
  String get customerPaymentRemove;

  /// No description provided for @customerPaymentRemoveText.
  ///
  /// In en, this message translates to:
  /// **'Its line in the cash book is removed too.'**
  String get customerPaymentRemoveText;

  /// Under a phone number.
  ///
  /// In en, this message translates to:
  /// **'For reminders and receipts'**
  String get customerPhoneHelp;

  /// No description provided for @customerRemoveText.
  ///
  /// In en, this message translates to:
  /// **'Old sales keep their receipts, with no name on them.'**
  String get customerRemoveText;

  /// A line of the history of a customer.
  ///
  /// In en, this message translates to:
  /// **'Items returned'**
  String get customerReturned;

  /// The name of a page, a heading, and a choice above a table.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// Beside the heading Sales: how many, and what they came to.
  ///
  /// In en, this message translates to:
  /// **'{count} for {amount}'**
  String customerSales(int count, String amount);

  /// No description provided for @customersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get customersEmpty;

  /// No description provided for @customersEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add customers who buy on credit, and suppliers you buy stock from. Choose a customer on the ticket to sell on credit.'**
  String get customersEmptyText;

  /// Above an amount of zero.
  ///
  /// In en, this message translates to:
  /// **'All settled'**
  String get customerSettled;

  /// No description provided for @customerSettleFirst.
  ///
  /// In en, this message translates to:
  /// **'Settle what is owed first'**
  String get customerSettleFirst;

  /// In place of a list of people.
  ///
  /// In en, this message translates to:
  /// **'Nobody here'**
  String get customersNobody;

  /// No description provided for @customersNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nobody matches.'**
  String get customersNoMatch;

  /// A choice above a list of people.
  ///
  /// In en, this message translates to:
  /// **'Owe you'**
  String get customersOwe;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Customers owe you'**
  String get customersOweYou;

  /// No description provided for @customersPick.
  ///
  /// In en, this message translates to:
  /// **'Pick someone'**
  String get customersPick;

  /// No description provided for @customersPickText.
  ///
  /// In en, this message translates to:
  /// **'What they owe, or what you owe them, shows here.'**
  String get customersPickText;

  /// No description provided for @customersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get customersSearchHint;

  /// A line of the history of a supplier.
  ///
  /// In en, this message translates to:
  /// **'Stock bought on credit'**
  String get customerStockOnCredit;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'You paid {name}'**
  String customerYouPaid(String name);

  /// A line of the history of a supplier. The last one is a mobile wallet.
  ///
  /// In en, this message translates to:
  /// **'{method, select, cash{You paid (cash)} card{You paid (card)} bank{You paid (bank transfer)} other{You paid (mobile wallet)}}'**
  String customerYouPaidBy(String method);

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Shop details for receipts'**
  String get details;

  /// The label of a field: the last line of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Last line'**
  String get detailsLast;

  /// No description provided for @detailsLastHint.
  ///
  /// In en, this message translates to:
  /// **'Thank you for shopping with us'**
  String get detailsLastHint;

  /// Beside an amount, a title, and a line of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add a discount'**
  String get discountAdd;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount off'**
  String get discountAmountOff;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get discountApply;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'No discount'**
  String get discountNone;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Discount ({percent}%)'**
  String discountPercent(String percent);

  /// A choice: the discount is a part of a hundred.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get discountPercentChoice;

  /// The label of a number.
  ///
  /// In en, this message translates to:
  /// **'Percent off'**
  String get discountPercentOff;

  /// Above an amount, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Discounts'**
  String get discounts;

  /// Under the discount.
  ///
  /// In en, this message translates to:
  /// **'On a total of {amount}'**
  String discountTotal(String amount);

  /// Above choices of a day, a choice above a list of people, and a line of a receipt: when the money is to be paid.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// On a line of the history of a customer: the day it is to be paid.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String dueOn(String date);

  /// On stock.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Expired 1 day ago} other{Expired {days} days ago}}'**
  String expiredAgo(int days);

  /// On a product, or on stock that came in.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String expires(String date);

  /// On stock: when it goes bad.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{In 1 day} other{In {days} days}}'**
  String expiresIn(int days);

  /// The title of a calendar.
  ///
  /// In en, this message translates to:
  /// **'Expires on'**
  String get expiresOnTitle;

  /// On stock.
  ///
  /// In en, this message translates to:
  /// **'Expires today'**
  String get expiresToday;

  /// A mark on a product, and a choice above a list: it soon goes bad.
  ///
  /// In en, this message translates to:
  /// **'Expiring'**
  String get expiring;

  /// No description provided for @guideAdd.
  ///
  /// In en, this message translates to:
  /// **'Press here to add the first thing you sell.'**
  String get guideAdd;

  /// No description provided for @guideCharge.
  ///
  /// In en, this message translates to:
  /// **'Then press here to take the money. The sale is saved, and the stock goes down by itself.'**
  String get guideCharge;

  /// No description provided for @guideName.
  ///
  /// In en, this message translates to:
  /// **'Type what it is called.'**
  String get guideName;

  /// No description provided for @guidePrice.
  ///
  /// In en, this message translates to:
  /// **'Type the price you sell it for.'**
  String get guidePrice;

  /// "Ticket" is the list of what a customer buys.
  ///
  /// In en, this message translates to:
  /// **'Here is your product. To sell one, press it and it goes on the ticket.'**
  String get guideProduct;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to save the product.'**
  String get guideSave;

  /// On a ticket that is on hold: since when, and what is on it.
  ///
  /// In en, this message translates to:
  /// **'Held at {time}:  {names}'**
  String heldAt(String time, String names);

  /// Shown when the mouse rests on a button. F4 is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Hold this ticket (F4)'**
  String get heldHold;

  /// On a ticket that is on hold.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String heldItems(String count);

  /// No description provided for @heldNone.
  ///
  /// In en, this message translates to:
  /// **'No tickets on hold'**
  String get heldNone;

  /// No description provided for @heldNoneText.
  ///
  /// In en, this message translates to:
  /// **'Hold a ticket to serve someone else, then pick it up here.'**
  String get heldNoneText;

  /// Shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Throw away'**
  String get heldThrowAway;

  /// A title, and shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Tickets on hold'**
  String get heldTitle;

  /// A line of the history of a product: the stock was counted.
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get historyCorrected;

  /// A line of the history of a product: the stock was counted. The value is what was written then, such as "Damaged".
  ///
  /// In en, this message translates to:
  /// **'Corrected: {reason}'**
  String historyCorrectedWhy(String reason);

  /// A line of the history of a product: its stock went up.
  ///
  /// In en, this message translates to:
  /// **'Returned from sale {number}'**
  String historyReturned(int number);

  /// A line of the history of a product: its stock went down.
  ///
  /// In en, this message translates to:
  /// **'Sold, sale {number}'**
  String historySold(int number);

  /// Inside "Could not read the file: ...". The columns are called "name" and "price" in every language.
  ///
  /// In en, this message translates to:
  /// **'It needs a name and a price column'**
  String get importColumns;

  /// Inside "Could not read the file: ...".
  ///
  /// In en, this message translates to:
  /// **'The file is empty'**
  String get importEmpty;

  /// On a product, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStock;

  /// On a product.
  ///
  /// In en, this message translates to:
  /// **'In stock, minimum {count}'**
  String inStockMinimum(String count);

  /// The name of a line of a sale with no product and no category.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get item;

  /// On a ticket.
  ///
  /// In en, this message translates to:
  /// **'1 item'**
  String get itemOne;

  /// On a ticket. The value can have decimals, such as 2.5.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String items(String count);

  /// No description provided for @labelsFailed.
  ///
  /// In en, this message translates to:
  /// **'The labels could not be made. Check the barcodes.'**
  String get labelsFailed;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Make PDF'**
  String get labelsMake;

  /// No description provided for @labelsNoBarcode.
  ///
  /// In en, this message translates to:
  /// **'Give it a barcode first'**
  String get labelsNoBarcode;

  /// No description provided for @labelsNoneHas.
  ///
  /// In en, this message translates to:
  /// **'No product has a barcode yet'**
  String get labelsNoneHas;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Print barcode labels'**
  String get labelsPrint;

  /// A button: labels with a barcode.
  ///
  /// In en, this message translates to:
  /// **'Print labels'**
  String get labelsPrintButton;

  /// The title of a PDF and the name of its file.
  ///
  /// In en, this message translates to:
  /// **'Price labels'**
  String get labelsTitle;

  /// Above a number, on a product, and a choice above a list.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get lowStock;

  /// On a product.
  ///
  /// In en, this message translates to:
  /// **'Low stock, minimum {count}'**
  String lowStockMinimum(String count);

  /// Under the profit, and under the price of a product.
  ///
  /// In en, this message translates to:
  /// **'Margin {percent}%'**
  String margin(String percent);

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Tickets on hold ({count})'**
  String menuHeld(int count);

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Last receipt'**
  String get menuLast;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Quick sale (no product)'**
  String get menuQuick;

  /// Shown in an empty field for searching.
  ///
  /// In en, this message translates to:
  /// **'Name or barcode'**
  String get nameOrBarcode;

  /// In place of the name of a category.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get noCategory;

  /// A choice, and in a table: there is no day to pay by.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDate;

  /// No description provided for @noSales.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period.'**
  String get noSales;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// The note of a line in a cash book: a supplier was paid.
  ///
  /// In en, this message translates to:
  /// **'Paid {name}'**
  String notePaid(String name);

  /// The note of a line in a cash book: a customer paid what they owed.
  ///
  /// In en, this message translates to:
  /// **'Payment from {name}'**
  String notePaymentFrom(String name);

  /// The note of a line in a cash book: money was given back.
  ///
  /// In en, this message translates to:
  /// **'Return on sale {number}'**
  String noteReturn(int number);

  /// The note of a line in a cash book. The second value is a way to pay, such as "Card".
  ///
  /// In en, this message translates to:
  /// **'Sale {number} ({method})'**
  String noteSaleBy(int number, String method);

  /// The note of a line in a cash book: stock was bought from this supplier.
  ///
  /// In en, this message translates to:
  /// **'Stock from {name}'**
  String noteStockFrom(String name);

  /// In place of a list of products.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get nothingHere;

  /// In a list of ways to pay, and a line of a receipt: the part that is paid later.
  ///
  /// In en, this message translates to:
  /// **'On credit'**
  String get onCredit;

  /// On a product, and a choice above a list.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// Beside an amount: the stock at the price the shop paid.
  ///
  /// In en, this message translates to:
  /// **'Worth at cost'**
  String get overviewAtCost;

  /// Beside an amount: the stock at the price it is sold for.
  ///
  /// In en, this message translates to:
  /// **'Worth at selling price'**
  String get overviewAtPrice;

  /// Under the number of sales: what one comes to.
  ///
  /// In en, this message translates to:
  /// **'Average {amount}'**
  String overviewAverage(String amount);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Best sellers'**
  String get overviewBest;

  /// Beside a heading: the day of the month with the most sales.
  ///
  /// In en, this message translates to:
  /// **'Best: day {day}'**
  String overviewBestDay(String day);

  /// Beside a heading: the hour of the day with the most sales, from 0 to 23.
  ///
  /// In en, this message translates to:
  /// **'Busiest: {hour}:00'**
  String overviewBusiest(String hour);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Sales by category'**
  String get overviewByCategory;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Sales by day'**
  String get overviewByDay;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Sales by hour'**
  String get overviewByHour;

  /// A heading: the people who made the sales.
  ///
  /// In en, this message translates to:
  /// **'Sales by person'**
  String get overviewByPerson;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Number of sales'**
  String get overviewCount;

  /// Shown when the mouse rests on a bar: the day of the month, and its sales.
  ///
  /// In en, this message translates to:
  /// **'Day {day}: {amount}'**
  String overviewDay(String day, String amount);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get overviewExpiring;

  /// Shown when the mouse rests on a bar: the hour of the day, and its sales.
  ///
  /// In en, this message translates to:
  /// **'{hour}:00: {amount}'**
  String overviewHour(String hour, String amount);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Low on stock'**
  String get overviewLow;

  /// A button: shows every product that is low on stock.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String overviewLowAll(int count);

  /// No description provided for @overviewLowNone.
  ///
  /// In en, this message translates to:
  /// **'Everything is above its minimum.'**
  String get overviewLowNone;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'How customers paid'**
  String get overviewMethods;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Sold on credit'**
  String get overviewOnCredit;

  /// Above an amount: a person and how many sales they made.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name}  ·  1 sale} other{{name}  ·  {count} sales}}'**
  String overviewPerson(String name, int count);

  /// Beside an amount: what the stock will earn.
  ///
  /// In en, this message translates to:
  /// **'Profit in it'**
  String get overviewProfitIn;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get overviewRefunds;

  /// In place of the name of a person who made a sale.
  ///
  /// In en, this message translates to:
  /// **'Someone else'**
  String get overviewSomeone;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Stock on hand'**
  String get overviewStock;

  /// Beside a number of products.
  ///
  /// In en, this message translates to:
  /// **'Not sold in 30 days'**
  String get overviewUnsold;

  /// Beside "Not sold in 30 days".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} products}}'**
  String overviewUnsoldCount(int count);

  /// Under "Not sold in 30 days": what the shop paid for these products, the first of them by name.
  ///
  /// In en, this message translates to:
  /// **'{amount} at cost: {names} and more'**
  String overviewUnsoldMore(String amount, String names);

  /// Under "Not sold in 30 days": what the shop paid for these products.
  ///
  /// In en, this message translates to:
  /// **'{amount} at cost: {names}'**
  String overviewUnsoldNames(String amount, String names);

  /// Under stock that was bought: what the shop still owes the supplier.
  ///
  /// In en, this message translates to:
  /// **'{amount} owed'**
  String owedAmount(String amount);

  /// Above an amount: this person owes it to the shop.
  ///
  /// In en, this message translates to:
  /// **'Owes you'**
  String get owesYou;

  /// A line of a receipt. The last one is a mobile wallet.
  ///
  /// In en, this message translates to:
  /// **'{method, select, cash{Paid by cash} card{Paid by card} bank{Paid by bank transfer} other{Paid by mobile wallet}}'**
  String paidBy(String method);

  /// How a sale was paid: a part now, the rest on credit. The last one is a mobile wallet.
  ///
  /// In en, this message translates to:
  /// **'{method, select, cash{Cash and credit} card{Card and credit} bank{Bank transfer and credit} other{Mobile wallet and credit}}'**
  String payCreditAnd(String method);

  /// A choice above a list of sales: the last seven days.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get periodSevenDays;

  /// A choice above the numbers of a shop.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get periodWeek;

  /// The head of a column, and a small heading.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get productAdd;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get productAddFirst;

  /// Under a barcode.
  ///
  /// In en, this message translates to:
  /// **'Scan it, type it, or make one for loose goods'**
  String get productBarcodeHelp;

  /// Shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Make a barcode'**
  String get productBarcodeMake;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Cost price'**
  String get productCost;

  /// Under the cost price.
  ///
  /// In en, this message translates to:
  /// **'What you pay for it'**
  String get productCostHelp;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get productEdit;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Expiry dates'**
  String get productExpiryDates;

  /// Under "Expiry dates". The first value is such as "5 pc".
  ///
  /// In en, this message translates to:
  /// **'{quantity} expire {date}'**
  String productExpiryLine(String quantity, String date);

  /// A button: picks a date.
  ///
  /// In en, this message translates to:
  /// **'Expiry date (optional)'**
  String get productExpiryOptional;

  /// A title, in place of a product.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get productGone;

  /// No description provided for @productGoneText.
  ///
  /// In en, this message translates to:
  /// **'This product is no longer in the catalogue.'**
  String get productGoneText;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Stock history'**
  String get productHistory;

  /// In place of the history of the stock.
  ///
  /// In en, this message translates to:
  /// **'No change yet.'**
  String get productHistoryNone;

  /// The label of a number.
  ///
  /// In en, this message translates to:
  /// **'Minimum stock'**
  String get productMinimum;

  /// Under the minimum stock.
  ///
  /// In en, this message translates to:
  /// **'Low stock at or under this'**
  String get productMinimumHelp;

  /// No description provided for @productNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give the product a name'**
  String get productNameMissing;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get productNew;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Selling price'**
  String get productPrice;

  /// No description provided for @productPriceMissing.
  ///
  /// In en, this message translates to:
  /// **'Type the selling price'**
  String get productPriceMissing;

  /// The label of an amount. The value is a unit, such as kg.
  ///
  /// In en, this message translates to:
  /// **'Price per {unit}'**
  String productPricePer(String unit);

  /// A small heading above an amount.
  ///
  /// In en, this message translates to:
  /// **'Profit each'**
  String get productProfitEach;

  /// No description provided for @productRemoveText.
  ///
  /// In en, this message translates to:
  /// **'It leaves the catalogue. Old sales and receipts keep its name and price.'**
  String get productRemoveText;

  /// The name of a page.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// Above a list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String productsCount(int count);

  /// No description provided for @productsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get productsEmpty;

  /// No description provided for @productsEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add what you sell, with its price and stock. Scan its barcode to fill it in.'**
  String get productsEmptyText;

  /// A choice in a menu. CSV is a kind of file and stays.
  ///
  /// In en, this message translates to:
  /// **'Export products (CSV)'**
  String get productsExport;

  /// The name of a file with the list of products. The value is the name of the shop.
  ///
  /// In en, this message translates to:
  /// **'{shop} products'**
  String productsFile(String shop);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Could not read the file: {error}'**
  String productsFileFailed(String error);

  /// A choice in a menu. CSV is a kind of file and stays.
  ///
  /// In en, this message translates to:
  /// **'Import products (CSV)'**
  String get productsImport;

  /// A short notice, after a file with products was read.
  ///
  /// In en, this message translates to:
  /// **'{added} added, {updated} updated'**
  String productsImported(int added, int updated);

  /// No description provided for @productsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No product matches.'**
  String get productsNoMatch;

  /// No description provided for @productsNoneExpiring.
  ///
  /// In en, this message translates to:
  /// **'Nothing expires in the next 30 days.'**
  String get productsNoneExpiring;

  /// No description provided for @productsNoneLow.
  ///
  /// In en, this message translates to:
  /// **'No product is low on stock.'**
  String get productsNoneLow;

  /// No description provided for @productsNoneOut.
  ///
  /// In en, this message translates to:
  /// **'Nothing is out of stock.'**
  String get productsNoneOut;

  /// Above the units: piece, kilogram, litre, pack.
  ///
  /// In en, this message translates to:
  /// **'Sold by'**
  String get productSoldBy;

  /// A button: products that are low or out of stock.
  ///
  /// In en, this message translates to:
  /// **'Restock these {count}'**
  String productsRestock(int count);

  /// "Count stock" is the button countStock.
  ///
  /// In en, this message translates to:
  /// **'Change it with Count stock'**
  String get productStockHelp;

  /// "Restock" is the button restock.
  ///
  /// In en, this message translates to:
  /// **'Stock can be added later with Restock.'**
  String get productStockLater;

  /// The label of a number.
  ///
  /// In en, this message translates to:
  /// **'In stock now'**
  String get productStockNow;

  /// Above a list. The first value is what the shop paid, the second what the customers will pay.
  ///
  /// In en, this message translates to:
  /// **'Stock worth {cost} at cost, {price} to sell'**
  String productsWorth(String cost, String price);

  /// Under a barcode: another product has it.
  ///
  /// In en, this message translates to:
  /// **'Already on {name}'**
  String productTwin(String name);

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Wholesale price (optional)'**
  String get productWholesale;

  /// "Wholesale" is the switch wholesale of a ticket.
  ///
  /// In en, this message translates to:
  /// **'Used when Wholesale is on for a ticket'**
  String get productWholesaleHelp;

  /// Above an amount, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit;

  /// Why the stock is corrected. It is saved with the count.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get reasonCounted;

  /// Why the stock is corrected. It is saved with the count.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get reasonDamaged;

  /// Why the stock is corrected. It is saved with the count.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get reasonExpired;

  /// Why the stock is corrected: a file with products was read. It is saved with the count.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get reasonImported;

  /// Why the stock is corrected. It is saved with the count.
  ///
  /// In en, this message translates to:
  /// **'Lost or stolen'**
  String get reasonLost;

  /// Why the stock is corrected. It is saved with the count.
  ///
  /// In en, this message translates to:
  /// **'Used in the shop'**
  String get reasonUsed;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @receiptCopied.
  ///
  /// In en, this message translates to:
  /// **'Receipt copied'**
  String get receiptCopied;

  /// On a receipt, under what was returned: this much of the refund is not paid out.
  ///
  /// In en, this message translates to:
  /// **'{amount} of it taken off what the customer owes.'**
  String receiptCredited(String amount);

  /// A line of a receipt that is sent as a message.
  ///
  /// In en, this message translates to:
  /// **'Customer: {name}'**
  String receiptCustomer(String name);

  /// A line of a receipt that is sent as a message.
  ///
  /// In en, this message translates to:
  /// **'Discount: {amount}'**
  String receiptDiscount(String amount);

  /// The first line of a receipt that is sent as a message.
  ///
  /// In en, this message translates to:
  /// **'Receipt {number}, {date}'**
  String receiptHead(int number, String date);

  /// A line of a receipt. The first value is such as "2 x $ 180", the second how many of them came back.
  ///
  /// In en, this message translates to:
  /// **'{line}   ({count} returned)'**
  String receiptLineReturned(String line, String count);

  /// The name of a receipt: its title, the subject of an email and the name of a file.
  ///
  /// In en, this message translates to:
  /// **'Receipt {number}'**
  String receiptNumber(int number);

  /// A line of a receipt that is sent as a message.
  ///
  /// In en, this message translates to:
  /// **'On credit: {amount}'**
  String receiptOnCredit(String amount);

  /// A line of a receipt that is sent as a message.
  ///
  /// In en, this message translates to:
  /// **'On credit: {amount}, due {date}'**
  String receiptOnCreditDue(String amount, String date);

  /// A line of a receipt that is sent as a message. The last one is a mobile wallet.
  ///
  /// In en, this message translates to:
  /// **'{method, select, cash{Paid by cash: {amount}} card{Paid by card: {amount}} bank{Paid by bank transfer: {amount}} other{Paid by mobile wallet: {amount}}}'**
  String receiptPaid(String method, String amount);

  /// A line of a receipt that is sent as a message.
  ///
  /// In en, this message translates to:
  /// **'{name}: {count} x {price} = {total}'**
  String receiptProduct(String name, String count, String price, String total);

  /// A line of a receipt that is sent as a message: what was given back.
  ///
  /// In en, this message translates to:
  /// **'Returned: {amount}'**
  String receiptReturned(String amount);

  /// A line of a receipt: how many, and the price of one or the name of the product.
  ///
  /// In en, this message translates to:
  /// **'{count} x {what}'**
  String receiptTimes(String count, String what);

  /// A line of a receipt that is sent as a message.
  ///
  /// In en, this message translates to:
  /// **'Total: {amount}'**
  String receiptTotal(String amount);

  /// A question, before a person, a product or a category is removed.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeTitle(String name);

  /// Above an amount, and the head of a column: what the shop paid for its stock.
  ///
  /// In en, this message translates to:
  /// **'Stock at cost'**
  String get reportAtCost;

  /// Above an amount, and the head of a column: what its stock sells for.
  ///
  /// In en, this message translates to:
  /// **'At sale price'**
  String get reportAtPrice;

  /// The head of a column: what the shop paid for it.
  ///
  /// In en, this message translates to:
  /// **'At cost'**
  String get reportCostColumn;

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Customers owing'**
  String get reportCustomersOwing;

  /// A choice above a table: a line for each receipt.
  ///
  /// In en, this message translates to:
  /// **'Every receipt'**
  String get reportEvery;

  /// No description provided for @reportFailed.
  ///
  /// In en, this message translates to:
  /// **'The sales could not be read'**
  String get reportFailed;

  /// No description provided for @reportFailedText.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading this period from the device.'**
  String get reportFailedText;

  /// Above a number: products that are low on stock.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get reportLow;

  /// A heading above a table.
  ///
  /// In en, this message translates to:
  /// **'Low or out'**
  String get reportLowOrOut;

  /// The head of a column: the least stock to keep.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get reportMinimum;

  /// The head of a column: a date.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get reportNextDue;

  /// No description provided for @reportNobodyOwes.
  ///
  /// In en, this message translates to:
  /// **'No customer owes the shop.'**
  String get reportNobodyOwes;

  /// Above an amount, and about a product.
  ///
  /// In en, this message translates to:
  /// **'Sold with no cost price'**
  String get reportNoCost;

  /// In a table, in place of an amount.
  ///
  /// In en, this message translates to:
  /// **'No cost'**
  String get reportNoCostPrice;

  /// No description provided for @reportNoCostText.
  ///
  /// In en, this message translates to:
  /// **'Some items sold have no cost price, so all of their price counts as profit. Profit marked in amber includes them. Add a cost price to a product to count it.'**
  String get reportNoCostText;

  /// No description provided for @reportNoneLow.
  ///
  /// In en, this message translates to:
  /// **'Nothing is low or out.'**
  String get reportNoneLow;

  /// The value is a period, such as "December 2026".
  ///
  /// In en, this message translates to:
  /// **'No sales in {period}.'**
  String reportNoSales(String period);

  /// No description provided for @reportNoStock.
  ///
  /// In en, this message translates to:
  /// **'No stock. Add products and buy stock to start.'**
  String get reportNoStock;

  /// The head of a column with a remark.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get reportNote;

  /// Above a number, and about a product: nothing is left.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get reportOut;

  /// The head of a column: an amount.
  ///
  /// In en, this message translates to:
  /// **'Owes'**
  String get reportOwes;

  /// Above a number, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get reportReceipts;

  /// The head of a column: a date.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get reportSince;

  /// A heading above a table.
  ///
  /// In en, this message translates to:
  /// **'Suppliers you owe'**
  String get reportSuppliers;

  /// A heading above a table.
  ///
  /// In en, this message translates to:
  /// **'Value of the stock'**
  String get reportValue;

  /// A title and a button, and a line of the history of a product: more stock came in.
  ///
  /// In en, this message translates to:
  /// **'Restock'**
  String get restock;

  /// On the picture of the camera, after a scan.
  ///
  /// In en, this message translates to:
  /// **'{product} added'**
  String restockAdded(String product);

  /// The label of a number: how many came in.
  ///
  /// In en, this message translates to:
  /// **'Came in'**
  String get restockCameIn;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Choose a product'**
  String get restockChoose;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Cost each'**
  String get restockCostEach;

  /// No description provided for @restockCostWrong.
  ///
  /// In en, this message translates to:
  /// **'A cost cannot be below zero'**
  String get restockCostWrong;

  /// No description provided for @restockCountMissing.
  ///
  /// In en, this message translates to:
  /// **'Type how many came in'**
  String get restockCountMissing;

  /// Shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get restockExpiry;

  /// Under a product. The value is such as "5 pc".
  ///
  /// In en, this message translates to:
  /// **'In stock {quantity}'**
  String restockInStock(String quantity);

  /// Under the amount paid now. "Cash Out" is the button cashOut of the shared texts.
  ///
  /// In en, this message translates to:
  /// **'Adds a Cash Out line to the cash book'**
  String get restockLineOut;

  /// On the picture of the camera, after a scan.
  ///
  /// In en, this message translates to:
  /// **'No product with {code}'**
  String restockNoProduct(String code);

  /// An example for a note.
  ///
  /// In en, this message translates to:
  /// **'Bill number'**
  String get restockNoteHint;

  /// Under the amount paid now.
  ///
  /// In en, this message translates to:
  /// **'{amount} owed to the supplier'**
  String restockOwed(String amount);

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get restockPaidNow;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add to stock'**
  String get restockSave;

  /// In place of the name of a supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier (optional)'**
  String get restockSupplier;

  /// No description provided for @restockSupplierMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose the supplier, to remember what you owe them'**
  String get restockSupplierMissing;

  /// No description provided for @restockSupplierText.
  ///
  /// In en, this message translates to:
  /// **'Who the stock came from'**
  String get restockSupplierText;

  /// Shown when the mouse rests on a cross: takes the product off this list.
  ///
  /// In en, this message translates to:
  /// **'Take out'**
  String get restockTakeOut;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get restockTotal;

  /// Under the refund. "Cash Out" is the button cashOut of the shared texts.
  ///
  /// In en, this message translates to:
  /// **'{amount} is given back in cash, a Cash Out line in the cash book.'**
  String returnCash(String amount);

  /// Under the refund.
  ///
  /// In en, this message translates to:
  /// **'{amount} comes off what the customer owes.'**
  String returnCredited(String amount);

  /// A mark on a sale, a heading, and the head of a column: something was given back.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get returned;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get returnRefund;

  /// A button: takes the items back.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnSave;

  /// Under a product of a sale.
  ///
  /// In en, this message translates to:
  /// **'Sold {count}'**
  String returnSold(String count);

  /// Under a product of a sale: how many were sold, and how many came back before.
  ///
  /// In en, this message translates to:
  /// **'Sold {count}, {back} back already'**
  String returnSoldBack(String count, String back);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Return from sale {number}'**
  String returnTitle(int number);

  /// In place of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Sale undone'**
  String get saleGone;

  /// No description provided for @saleGoneText.
  ///
  /// In en, this message translates to:
  /// **'This sale no longer counts.'**
  String get saleGoneText;

  /// The name of a sale.
  ///
  /// In en, this message translates to:
  /// **'Sale {number}'**
  String saleNumber(int number);

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Return items'**
  String get saleReturn;

  /// A heading, the name of a page, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// Above a list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sale} other{{count} sales}}'**
  String salesCount(int count);

  /// No description provided for @salesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sales'**
  String get salesEmpty;

  /// No description provided for @salesEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Sales in this period show here.'**
  String get salesEmptyText;

  /// The dates that were chosen.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String salesFromTo(String from, String to);

  /// In a list of sales: the first products of a sale, and how many others.
  ///
  /// In en, this message translates to:
  /// **'{names} +{count} more'**
  String salesMore(String names, int count);

  /// In place of a list: nothing was found for the words that were typed.
  ///
  /// In en, this message translates to:
  /// **'No sale matches \"{words}\".'**
  String salesNoMatch(String words);

  /// No description provided for @salesNoneToday.
  ///
  /// In en, this message translates to:
  /// **'No sale yet today.'**
  String get salesNoneToday;

  /// No description provided for @salesPick.
  ///
  /// In en, this message translates to:
  /// **'Pick a sale'**
  String get salesPick;

  /// No description provided for @salesPickText.
  ///
  /// In en, this message translates to:
  /// **'Its receipt shows here, with print, return and undo.'**
  String get salesPickText;

  /// No description provided for @salesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by product, customer or sale number'**
  String get salesSearchHint;

  /// A button, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Undo sale'**
  String get saleUndo;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Sale {number} undone'**
  String saleUndone(int number);

  /// No description provided for @saleUndoText.
  ///
  /// In en, this message translates to:
  /// **'Its items go back into stock and its line in the cash book is removed.'**
  String get saleUndoText;

  /// No description provided for @saleUndoTextCredit.
  ///
  /// In en, this message translates to:
  /// **'Its items go back into stock and its line in the cash book is removed, and the customer no longer owes it.'**
  String get saleUndoTextCredit;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Undo sale {number}?'**
  String saleUndoTitle(int number);

  /// A button, and shown when the mouse rests on one.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// Shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode'**
  String get scanBarcode;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or barcode'**
  String get searchHint;

  /// The name of a page.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get sell;

  /// On the picture of the camera, after a scan put a product on the ticket: how many of it, and the total of the ticket.
  ///
  /// In en, this message translates to:
  /// **'{product}  x{quantity}   {total} in all'**
  String sellAdded(String product, String quantity, String total);

  /// In place of a number: no product is low on stock.
  ///
  /// In en, this message translates to:
  /// **'All good'**
  String get sellAllGood;

  /// A choice above the categories.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get sellAllProducts;

  /// On a line of the ticket. The second value is a unit, such as kg.
  ///
  /// In en, this message translates to:
  /// **'{quantity} {unit} at {price}'**
  String sellAt(String quantity, String unit, String price);

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Average sale'**
  String get sellAverage;

  /// A title, in place of the products.
  ///
  /// In en, this message translates to:
  /// **'Sell by category'**
  String get sellByCategory;

  /// No description provided for @sellByCategoryText.
  ///
  /// In en, this message translates to:
  /// **'Tap a category and type the amount, or add products to sell them by name or barcode.'**
  String get sellByCategoryText;

  /// A small heading in capital letters.
  ///
  /// In en, this message translates to:
  /// **'CATEGORIES'**
  String get sellCategories;

  /// Shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Clear the ticket'**
  String get sellClear;

  /// No description provided for @sellClearText.
  ///
  /// In en, this message translates to:
  /// **'Everything on it is taken off. Nothing is sold.'**
  String get sellClearText;

  /// No description provided for @sellClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the ticket?'**
  String get sellClearTitle;

  /// On the ticket: the customer, and what they owe from before.
  ///
  /// In en, this message translates to:
  /// **'{name}  owes {amount}'**
  String sellCustomerOwes(String name, String amount);

  /// On a line of the ticket: the price of one.
  ///
  /// In en, this message translates to:
  /// **'{price} each'**
  String sellEach(String price);

  /// No description provided for @sellEmpty.
  ///
  /// In en, this message translates to:
  /// **'Set up your shop'**
  String get sellEmpty;

  /// "Quick sale" is the button sellQuick.
  ///
  /// In en, this message translates to:
  /// **'Add products with their price and barcode, or sell without a list: use Quick sale and type the amount.'**
  String get sellEmptyText;

  /// What a key does: keeps the ticket for later.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get sellHold;

  /// A switch: each scan is a sale at once.
  ///
  /// In en, this message translates to:
  /// **'Instant sale'**
  String get sellInstant;

  /// A switch on a narrow screen: each scan is a sale at once.
  ///
  /// In en, this message translates to:
  /// **'Instant'**
  String get sellInstantShort;

  /// Shown when the mouse rests on the switch Instant sale. "Charge" is the button charge.
  ///
  /// In en, this message translates to:
  /// **'Instant sale: each scan is a sale at once, with no Charge step'**
  String get sellInstantText;

  /// The name of a key.
  ///
  /// In en, this message translates to:
  /// **'Del'**
  String get sellKeyDelete;

  /// The name of a key.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get sellKeyEnter;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'New barcode'**
  String get sellNewBarcode;

  /// After a barcode was scanned.
  ///
  /// In en, this message translates to:
  /// **'No product has the code {code}. Add it as a new product?'**
  String sellNewBarcodeText(String code);

  /// No description provided for @sellNoItems.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get sellNoItems;

  /// A short notice: nothing was found for the words that were typed.
  ///
  /// In en, this message translates to:
  /// **'No product matches \"{words}\".'**
  String sellNoMatch(String words);

  /// No description provided for @sellNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No product has that name or barcode.'**
  String get sellNoneFound;

  /// No description provided for @sellNoneInCategory.
  ///
  /// In en, this message translates to:
  /// **'No products in this category yet.'**
  String get sellNoneInCategory;

  /// The label of an amount, beside the quantity.
  ///
  /// In en, this message translates to:
  /// **'Or the amount'**
  String get sellOrAmount;

  /// No description provided for @sellOrAmountHelp.
  ///
  /// In en, this message translates to:
  /// **'Type what the customer wants to spend'**
  String get sellOrAmountHelp;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Price each'**
  String get sellPriceEach;

  /// Under the name of a product: the price of one unit. The last one is a pack.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, piece{{price} a piece} kg{{price} a kilogram} litre{{price} a litre} other{{price} a pack}}'**
  String sellPriceOf(String price, String unit);

  /// The label of a number, and what the keys + and - change.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get sellQuantity;

  /// A title and a button: sells an amount with no product.
  ///
  /// In en, this message translates to:
  /// **'Quick sale'**
  String get sellQuick;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Quick sale: {category}'**
  String sellQuickOf(String category);

  /// Under "Quick sale".
  ///
  /// In en, this message translates to:
  /// **'Type an amount'**
  String get sellQuickText;

  /// Shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Scan with the camera'**
  String get sellScan;

  /// Under the names of some keys.
  ///
  /// In en, this message translates to:
  /// **'A barcode scanner works anywhere on this screen'**
  String get sellScannerHint;

  /// Shown in an empty field for searching. The / is a key.
  ///
  /// In en, this message translates to:
  /// **'Search by name or barcode   ( / )'**
  String get sellSearchHint;

  /// On the picture of the camera, after a scan sold a product at once.
  ///
  /// In en, this message translates to:
  /// **'Sold {name}: {amount}'**
  String sellSold(String name, String amount);

  /// A short notice, after a scan sold a product at once.
  ///
  /// In en, this message translates to:
  /// **'Sold {name} for {amount}'**
  String sellSoldFor(String name, String amount);

  /// A heading: the list of what a customer buys.
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get sellTicket;

  /// No description provided for @sellTicketEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap a product or scan a barcode'**
  String get sellTicketEmpty;

  /// The cash drawer.
  ///
  /// In en, this message translates to:
  /// **'Till'**
  String get sellTill;

  /// About the cash drawer.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get sellTillClosed;

  /// About the cash drawer.
  ///
  /// In en, this message translates to:
  /// **'Open since {time}'**
  String sellTillSince(String time);

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Today\'s sales'**
  String get sellToday;

  /// Under "Low stock".
  ///
  /// In en, this message translates to:
  /// **'{count} to reorder'**
  String sellToReorder(int count);

  /// No description provided for @sellViewOnly.
  ///
  /// In en, this message translates to:
  /// **'You can only view this shop.'**
  String get sellViewOnly;

  /// In place of the name of a shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// A title, a choice in a menu, and a line in a cash book.
  ///
  /// In en, this message translates to:
  /// **'Stock bought'**
  String get stockBought;

  /// On a product: what is in stock.
  ///
  /// In en, this message translates to:
  /// **'{quantity} left'**
  String stockLeft(String quantity);

  /// On a product: it is low on stock. The value is such as "5 pc".
  ///
  /// In en, this message translates to:
  /// **'Low: {quantity}'**
  String stockLow(String quantity);

  /// A line of the history of a product: what was there at the start.
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get stockOpening;

  /// Beside an amount: before the discount.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// A title, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplier;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Cash at the start'**
  String get tillAtStart;

  /// A title, a button, and a choice in a menu: the day ends, the cash in the drawer is counted.
  ///
  /// In en, this message translates to:
  /// **'Close the till'**
  String get tillClose;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Cash counted'**
  String get tillCounted;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Cash expected now'**
  String get tillExpected;

  /// Under "Cash expected now".
  ///
  /// In en, this message translates to:
  /// **'The start, plus cash sales and other cash lines since, less cash paid out.'**
  String get tillExpectedText;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Cash in the drawer'**
  String get tillInDrawer;

  /// A heading above the days before.
  ///
  /// In en, this message translates to:
  /// **'Last closes'**
  String get tillLast;

  /// About the cash of a day before.
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get tillMatched;

  /// About the cash that was counted.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get tillMatches;

  /// Beside an amount: the cash that was counted is more than it should be.
  ///
  /// In en, this message translates to:
  /// **'More than expected'**
  String get tillMore;

  /// A title, and a choice in a menu: the day begins, the cash in the drawer is counted.
  ///
  /// In en, this message translates to:
  /// **'Open the till'**
  String get tillOpen;

  /// Beside a date and a time.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get tillOpened;

  /// No description provided for @tillOpenText.
  ///
  /// In en, this message translates to:
  /// **'Count the cash in the drawer before the first sale.'**
  String get tillOpenText;

  /// About the cash of a day before: more was counted than there should be.
  ///
  /// In en, this message translates to:
  /// **'Over {amount}'**
  String tillOver(String amount);

  /// Beside an amount: the cash that was counted is less than it should be.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get tillShort;

  /// About the cash of a day before: less was counted than there should be.
  ///
  /// In en, this message translates to:
  /// **'Short {amount}'**
  String tillShortBy(String amount);

  /// A switch, and a small heading above an amount: the price for those who buy a lot.
  ///
  /// In en, this message translates to:
  /// **'Wholesale'**
  String get wholesale;

  /// Above an amount, a choice above a list of people, and the head of a column: the shop owes it.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOwe;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'You owe suppliers'**
  String get youOweSuppliers;
}

class _ShopTextsDelegate extends LocalizationsDelegate<ShopTexts> {
  const _ShopTextsDelegate();

  @override
  Future<ShopTexts> load(Locale locale) {
    return SynchronousFuture<ShopTexts>(lookupShopTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_ShopTextsDelegate old) => false;
}

ShopTexts lookupShopTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return ShopTextsEn();
  }

  throw FlutterError(
    'ShopTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
