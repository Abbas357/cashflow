import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'grocery_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of GroceryTexts
/// returned by `GroceryTexts.of(context)`.
///
/// Applications need to include `GroceryTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/grocery_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: GroceryTexts.localizationsDelegates,
///   supportedLocales: GroceryTexts.supportedLocales,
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
/// be consistent with the languages listed in the GroceryTexts.supportedLocales
/// property.
abstract class GroceryTexts {
  GroceryTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static GroceryTexts of(BuildContext context) {
    return Localizations.of<GroceryTexts>(context, GroceryTexts)!;
  }

  static const LocalizationsDelegate<GroceryTexts> delegate = _GroceryTextsDelegate();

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

  /// No description provided for @addAlready.
  ///
  /// In en, this message translates to:
  /// **'Already on this month\'s list: the quantity is added to it.'**
  String get addAlready;

  /// No description provided for @addFromHousehold.
  ///
  /// In en, this message translates to:
  /// **'From your household list, for this month.'**
  String get addFromHousehold;

  /// No description provided for @addKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep on the household list'**
  String get addKeep;

  /// No description provided for @addKeepOff.
  ///
  /// In en, this message translates to:
  /// **'For this month only.'**
  String get addKeepOff;

  /// No description provided for @addKeepOn.
  ///
  /// In en, this message translates to:
  /// **'Planned every month from now, at this quantity.'**
  String get addKeepOn;

  /// A heading above items to choose from.
  ///
  /// In en, this message translates to:
  /// **'On your household list, not this month'**
  String get addNotThisMonth;

  /// No description provided for @addQuantityMissing.
  ///
  /// In en, this message translates to:
  /// **'How much this month?'**
  String get addQuantityMissing;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add to the list'**
  String get addSave;

  /// A title. The value is a month and a year.
  ///
  /// In en, this message translates to:
  /// **'Add to {month}'**
  String addTitle(String month);

  /// No description provided for @addWhatHint.
  ///
  /// In en, this message translates to:
  /// **'Biscuits'**
  String get addWhatHint;

  /// No description provided for @addWhatMissing.
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get addWhatMissing;

  /// No description provided for @allBought.
  ///
  /// In en, this message translates to:
  /// **'Everything on the list is bought.'**
  String get allBought;

  /// A heading, a mark on an item, and the label of an amount or a number: what is bought.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get bought;

  /// The label of an amount and the head of a column: what may be spent in a month.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budget;

  /// A title. The value is a month and a year.
  ///
  /// In en, this message translates to:
  /// **'Budget for {month}'**
  String budgetTitle(String month);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buy;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add as bought'**
  String get buyAdd;

  /// A button: this item is bought.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get buyDone;

  /// No description provided for @buyExtra.
  ///
  /// In en, this message translates to:
  /// **'Not planned this month: it counts as extra.'**
  String get buyExtra;

  /// No description provided for @buyGone.
  ///
  /// In en, this message translates to:
  /// **'This is no longer on the list.'**
  String get buyGone;

  /// No description provided for @buyNoCashBook.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker to keep the ration in a cash book too.'**
  String get buyNoCashBook;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Bought, not on the list'**
  String get buyOffList;

  /// The label of a date.
  ///
  /// In en, this message translates to:
  /// **'Bought on'**
  String get buyOn;

  /// Under an empty price. The value is a unit, such as kg.
  ///
  /// In en, this message translates to:
  /// **'The price of one {unit}'**
  String buyPriceMissing(String unit);

  /// No description provided for @buyQuantityMissing.
  ///
  /// In en, this message translates to:
  /// **'How much?'**
  String get buyQuantityMissing;

  /// The label of a field: the name of the shop.
  ///
  /// In en, this message translates to:
  /// **'Shop (optional)'**
  String get buyShop;

  /// A title: an item on the list is being bought.
  ///
  /// In en, this message translates to:
  /// **'Buy {item}'**
  String buyTitle(String item);

  /// No description provided for @buyWhatHint.
  ///
  /// In en, this message translates to:
  /// **'Candles'**
  String get buyWhatHint;

  /// No description provided for @buyWhatMissing.
  ///
  /// In en, this message translates to:
  /// **'What did you buy?'**
  String get buyWhatMissing;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get byCategory;

  /// No description provided for @byCategoryNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet.'**
  String get byCategoryNone;

  /// No description provided for @byCategoryText.
  ///
  /// In en, this message translates to:
  /// **'Bought against planned'**
  String get byCategoryText;

  /// A group of things to buy.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get categoryCleaning;

  /// A group of things to buy.
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get categoryDairy;

  /// A group of things to buy.
  ///
  /// In en, this message translates to:
  /// **'Meat'**
  String get categoryMeat;

  /// A group of things to buy.
  ///
  /// In en, this message translates to:
  /// **'Vegetables and fruit'**
  String get categoryProduce;

  /// A group of things to buy: all that fits no other group.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryRest;

  /// A group of things to buy: flour, rice, oil and the like.
  ///
  /// In en, this message translates to:
  /// **'Staples'**
  String get categoryStaples;

  /// Beside a price: it went down.
  ///
  /// In en, this message translates to:
  /// **'down {percent}%'**
  String changeDown(String percent);

  /// Beside a price: it did not move.
  ///
  /// In en, this message translates to:
  /// **'no change'**
  String get changeNone;

  /// Beside a price: it went up.
  ///
  /// In en, this message translates to:
  /// **'up {percent}%'**
  String changeUp(int percent);

  /// A mark on a month that is over.
  ///
  /// In en, this message translates to:
  /// **'Earlier month'**
  String get earlierMonth;

  /// Under the amounts of a month.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One thing bought was not on the list.} other{{count} things bought were not on the list.}}'**
  String extras(int count);

  /// In place of the name of the account.
  ///
  /// In en, this message translates to:
  /// **'Grocery'**
  String get grocery;

  /// No description provided for @guideBudget.
  ///
  /// In en, this message translates to:
  /// **'Type what you want to spend this month. It can stay empty.'**
  String get guideBudget;

  /// No description provided for @guideBuy.
  ///
  /// In en, this message translates to:
  /// **'At the shop, press here and tick things off as you buy them.'**
  String get guideBuy;

  /// No description provided for @guideLeft.
  ///
  /// In en, this message translates to:
  /// **'What you have spent and what is left of the budget show here.'**
  String get guideLeft;

  /// No description provided for @guideSetUp.
  ///
  /// In en, this message translates to:
  /// **'Press here to begin: first the list of what your home buys, then the month.'**
  String get guideSetUp;

  /// No description provided for @guideStart.
  ///
  /// In en, this message translates to:
  /// **'Press to start the month.'**
  String get guideStart;

  /// No description provided for @guideUse.
  ///
  /// In en, this message translates to:
  /// **'This is a list to start from. Press here to use it. You can change it at any time.'**
  String get guideUse;

  /// Shown when the mouse rests on Add item. Ctrl+N is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Add to this month\'s list (Ctrl+N)'**
  String get homeAddHint;

  /// A choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Change the budget'**
  String get homeBudget;

  /// Shown when the mouse rests on Buy. Ctrl+O is a key and stays.
  ///
  /// In en, this message translates to:
  /// **'Go shopping and tick things off (Ctrl+O)'**
  String get homeBuyHint;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Plan the month\'s ration'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Keep a list of what your household buys in a month, set a budget, and tick things off at the shop. See what it cost against the plan and against last month.'**
  String get homeEmptyText;

  /// The subject of an email.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get homeMailSubject;

  /// The value is a month and a year.
  ///
  /// In en, this message translates to:
  /// **'It is {month}: start this month\'s list.'**
  String homeNewMonth(String month);

  /// No description provided for @homeNoItems.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this month\'s list yet. Add item puts something on it.'**
  String get homeNoItems;

  /// No description provided for @homeNoPlan.
  ///
  /// In en, this message translates to:
  /// **'Nothing was planned this month.'**
  String get homeNoPlan;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Send the list'**
  String get homeSend;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Set up the list'**
  String get homeSetUp;

  /// No description provided for @homeStartText.
  ///
  /// In en, this message translates to:
  /// **'A new month takes the usual quantities and the latest prices, with a budget.'**
  String get homeStartText;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Still to buy'**
  String get homeToBuy;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Household items'**
  String get householdItems;

  /// The head of a column.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get item;

  /// A title and a button: puts a thing on the list of this month.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get itemAdd;

  /// A switch. The value is a month and a year.
  ///
  /// In en, this message translates to:
  /// **'Also on {month}\'s list'**
  String itemAlso(String month);

  /// No description provided for @itemAlsoText.
  ///
  /// In en, this message translates to:
  /// **'At the usual quantity.'**
  String get itemAlsoText;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Change item'**
  String get itemChange;

  /// No description provided for @itemNameHint.
  ///
  /// In en, this message translates to:
  /// **'Flour'**
  String get itemNameHint;

  /// No description provided for @itemNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get itemNameMissing;

  /// A title and a button: an item of the household list.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get itemNew;

  /// Under a price.
  ///
  /// In en, this message translates to:
  /// **'Filled in by what you pay'**
  String get itemPriceHelp;

  /// No description provided for @itemRemoveText.
  ///
  /// In en, this message translates to:
  /// **'It leaves the household list and this month\'s list. What was already bought stays in its month.'**
  String get itemRemoveText;

  /// Beside a heading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String items(int count);

  /// Beside a heading: how many things are still to buy, and what they may cost.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item, about {amount}} other{{count} items, about {amount}}}'**
  String itemsAbout(int count, String amount);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add to the household list'**
  String get itemSave;

  /// No description provided for @itemsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get itemsEmpty;

  /// No description provided for @itemsEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add what your household usually buys in a month, with the usual quantity.'**
  String get itemsEmptyText;

  /// No description provided for @itemsText.
  ///
  /// In en, this message translates to:
  /// **'Each new month starts from these quantities, at the latest price paid.'**
  String get itemsText;

  /// Above an amount: what may still be spent.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// About an item, after what is planned. The first value is such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'{quantity} bought for {amount}.'**
  String lineBought(String quantity, String amount);

  /// Under a purchase. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Cash Out in {cashBook}'**
  String lineCashOut(String cashBook);

  /// About an item. The first value is such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'Not on the list: {quantity} bought for {amount}.'**
  String lineExtra(String quantity, String amount);

  /// No description provided for @lineGone.
  ///
  /// In en, this message translates to:
  /// **'No longer on the list.'**
  String get lineGone;

  /// About an item, after what is bought. The value is such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'{quantity} still to buy.'**
  String lineLeft(String quantity);

  /// About an item, after what is planned.
  ///
  /// In en, this message translates to:
  /// **'Nothing bought yet.'**
  String get lineNothing;

  /// A button: takes an item off the list of this month.
  ///
  /// In en, this message translates to:
  /// **'Not this month'**
  String get lineNotMonth;

  /// About an item, after what is bought.
  ///
  /// In en, this message translates to:
  /// **'Bought more than planned.'**
  String get lineOver;

  /// About an item. The value is such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'{quantity} planned.'**
  String linePlanned(String quantity);

  /// About an item. The first value is such as "5 kg", the last is the cost of all of it.
  ///
  /// In en, this message translates to:
  /// **'{quantity} planned at {price}: {amount}.'**
  String linePlannedPrice(String quantity, String price, String amount);

  /// A button: shows what an item has cost.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get linePrices;

  /// A message in place of a shopping list.
  ///
  /// In en, this message translates to:
  /// **'Nothing. Everything on the list is bought.'**
  String get listNothing;

  /// The first line of a message with a shopping list. The value is a month and a year.
  ///
  /// In en, this message translates to:
  /// **'Still to buy, {month}:'**
  String listTitle(String month);

  /// In place of an amount.
  ///
  /// In en, this message translates to:
  /// **'No budget'**
  String get noBudget;

  /// In place of a price.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get noPrice;

  /// The note of a line in a cash book: what was bought.
  ///
  /// In en, this message translates to:
  /// **'Grocery: {items}'**
  String noteTrip(String items);

  /// The note of a line in a cash book: the shop, and what was bought.
  ///
  /// In en, this message translates to:
  /// **'Grocery at {shop}: {items}'**
  String noteTripAt(String shop, String items);

  /// Beside what is spent: the budget, or what was planned.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String ofAmount(String amount);

  /// Above an amount: spent beyond the budget.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get overBudget;

  /// Above an amount: spent beyond the budget.
  ///
  /// In en, this message translates to:
  /// **'Over by'**
  String get overBy;

  /// Under the price of an item.
  ///
  /// In en, this message translates to:
  /// **'Cheapest at {shop}: {price} / {unit}'**
  String pageCheapest(String shop, String price, String unit);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Every purchase'**
  String get pageEvery;

  /// Above a price.
  ///
  /// In en, this message translates to:
  /// **'Latest price'**
  String get pageLatest;

  /// No description provided for @pageNeverBought.
  ///
  /// In en, this message translates to:
  /// **'Nothing bought yet. Each purchase keeps its price.'**
  String get pageNeverBought;

  /// In place of a price.
  ///
  /// In en, this message translates to:
  /// **'no price then'**
  String get pageNoPriceThen;

  /// No description provided for @pageOnce.
  ///
  /// In en, this message translates to:
  /// **'Bought once so far.'**
  String get pageOnce;

  /// A heading above a chart.
  ///
  /// In en, this message translates to:
  /// **'Price over time'**
  String get pageOverTime;

  /// No description provided for @pageRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get pageRemoved;

  /// No description provided for @pageRemovedText.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer on the household list.'**
  String get pageRemovedText;

  /// How a price moved.
  ///
  /// In en, this message translates to:
  /// **'Since three months ago'**
  String get pageSinceThree;

  /// In place of a price.
  ///
  /// In en, this message translates to:
  /// **'Not known yet'**
  String get pageUnknown;

  /// Beside the category of an item that has no usual quantity.
  ///
  /// In en, this message translates to:
  /// **'only when needed'**
  String get pageWhenNeeded;

  /// Under an item, such as "5 kg a month".
  ///
  /// In en, this message translates to:
  /// **'{quantity} {unit} a month'**
  String perMonth(String quantity, String unit);

  /// Under an item, such as "5 kg a month at 250".
  ///
  /// In en, this message translates to:
  /// **'{quantity} {unit} a month at {price}'**
  String perMonthPrice(String quantity, String unit, String price);

  /// No description provided for @planHelp.
  ///
  /// In en, this message translates to:
  /// **'The household list keeps its usual quantity'**
  String get planHelp;

  /// The label of an amount, and the head of a column: what is on the list.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get planned;

  /// About an item. The first value is such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'{quantity} planned at {price}.'**
  String planPrice(String quantity, String price);

  /// About an item. The quantities are such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'{quantity} planned at {price}, {bought} bought so far.'**
  String planPriceSoFar(String quantity, String price, String bought);

  /// About an item. The values are such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'{quantity} planned, {bought} bought so far.'**
  String planSoFar(String quantity, String bought);

  /// A title: how much of an item is planned.
  ///
  /// In en, this message translates to:
  /// **'{item} this month'**
  String planTitle(String item);

  /// The label of an amount. The value is a unit, such as kg.
  ///
  /// In en, this message translates to:
  /// **'Price of 1 {unit}'**
  String priceOfOne(String unit);

  /// The label of a number.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// A purchase, or a plan. The first value is such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'{quantity} at {price}'**
  String quantityAt(String quantity, String price);

  /// The label of a number and a button: how much of an item is planned.
  ///
  /// In en, this message translates to:
  /// **'Quantity this month'**
  String get quantityMonth;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'A month on average'**
  String get reportAverage;

  /// The head of a column: between planned and bought.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get reportDifference;

  /// Above a number: items that cost less now.
  ///
  /// In en, this message translates to:
  /// **'Down since last month'**
  String get reportDown;

  /// The head of a column: what was left of the budget, or spent beyond it.
  ///
  /// In en, this message translates to:
  /// **'Left or over'**
  String get reportLeftOver;

  /// The value is a period, such as "December 2026".
  ///
  /// In en, this message translates to:
  /// **'No list was started for {period}.'**
  String reportNoList(String period);

  /// The value is a period, such as "2026".
  ///
  /// In en, this message translates to:
  /// **'No month was started in {period}.'**
  String reportNoMonth(String period);

  /// No description provided for @reportNoPrices.
  ///
  /// In en, this message translates to:
  /// **'No price has moved yet. Each purchase keeps its price, so changes show here as you shop.'**
  String get reportNoPrices;

  /// No description provided for @reportNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned or bought.'**
  String get reportNothing;

  /// The head of a column: the price today.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get reportNow;

  /// A heading above a table: things bought that were not planned.
  ///
  /// In en, this message translates to:
  /// **'Not on the list'**
  String get reportOffList;

  /// In a table: so much more than the budget was spent.
  ///
  /// In en, this message translates to:
  /// **'Over {amount}'**
  String reportOver(String amount);

  /// In a table: bought for more than planned.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String reportOverPlan(String amount);

  /// Above a number.
  ///
  /// In en, this message translates to:
  /// **'Items with a price'**
  String get reportPriced;

  /// The head of a column: how the price moved.
  ///
  /// In en, this message translates to:
  /// **'Since then'**
  String get reportSinceThen;

  /// The head of a column: the price then.
  ///
  /// In en, this message translates to:
  /// **'3 months ago'**
  String get reportThreeAgo;

  /// In a table: bought for less than planned.
  ///
  /// In en, this message translates to:
  /// **'{amount} under'**
  String reportUnder(String amount);

  /// Above a number: items that cost more now.
  ///
  /// In en, this message translates to:
  /// **'Up since last month'**
  String get reportUp;

  /// No description provided for @setupText.
  ///
  /// In en, this message translates to:
  /// **'A list of common items to start from. Tap one to change its name, quantity or price, remove what you do not buy, or skip it and add your own. Prices fill in as you shop.'**
  String get setupText;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Your household list'**
  String get setupTitle;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Use these {count} items}}'**
  String setupUse(int count);

  /// A small heading in capital letters.
  ///
  /// In en, this message translates to:
  /// **'BOUGHT'**
  String get shopBought;

  /// No description provided for @shopEmpty.
  ///
  /// In en, this message translates to:
  /// **'No month yet'**
  String get shopEmpty;

  /// No description provided for @shopEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Start a month to shop from its list.'**
  String get shopEmptyText;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Finish the trip'**
  String get shopFinish;

  /// Above an amount.
  ///
  /// In en, this message translates to:
  /// **'Left of budget'**
  String get shopLeft;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Something not on the list'**
  String get shopOffList;

  /// No description provided for @shopText.
  ///
  /// In en, this message translates to:
  /// **'Tap what you put in the basket. Each one is saved at once, so home sees it too.'**
  String get shopText;

  /// A title: the user is in a shop.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get shopTitle;

  /// Beside a category.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} to buy}}'**
  String shopToBuy(int count);

  /// Above an amount: what was spent since the shopping began.
  ///
  /// In en, this message translates to:
  /// **'This trip'**
  String get shopTrip;

  /// How a price moved.
  ///
  /// In en, this message translates to:
  /// **'Since last month'**
  String get sinceLastMonth;

  /// Above an amount, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get spent;

  /// Above a large amount. The value is a month and a year.
  ///
  /// In en, this message translates to:
  /// **'Spent in {month}'**
  String spentIn(String month);

  /// A button: begins a new month.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Budget for the month'**
  String get startBudget;

  /// No description provided for @startEmpty.
  ///
  /// In en, this message translates to:
  /// **'No item has a usual quantity yet. Add items to the list after starting.'**
  String get startEmpty;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Bath soap'**
  String get starterBathSoap;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Beef or mutton'**
  String get starterBeef;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Butter'**
  String get starterButter;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Chicken'**
  String get starterChicken;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Chickpeas'**
  String get starterChickpeas;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Dish soap'**
  String get starterDishSoap;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get starterEggs;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Flour'**
  String get starterFlour;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get starterFruit;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Garlic and ginger'**
  String get starterGarlic;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Lentils'**
  String get starterLentils;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get starterMilk;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Cooking oil'**
  String get starterOil;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Onions'**
  String get starterOnions;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Potatoes'**
  String get starterPotatoes;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Rice'**
  String get starterRice;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Salt'**
  String get starterSalt;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Spices'**
  String get starterSpices;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get starterSugar;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Tea'**
  String get starterTea;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Tissues'**
  String get starterTissues;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Tomatoes'**
  String get starterTomatoes;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Washing powder'**
  String get starterWashingPowder;

  /// A thing a home buys. It becomes the name of an item.
  ///
  /// In en, this message translates to:
  /// **'Yogurt'**
  String get starterYogurt;

  /// Before a month is started.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item at their usual quantities. Prices fill in as you shop.} other{{count} items at their usual quantities. Prices fill in as you shop.}}'**
  String startItems(int count);

  /// Before a month is started.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item at their usual quantities and latest prices: {amount} planned. Nothing is ticked yet.} other{{count} items at their usual quantities and latest prices: {amount} planned. Nothing is ticked yet.}}'**
  String startItemsPrice(int count, String amount);

  /// A button and a title. The value is a month and a year.
  ///
  /// In en, this message translates to:
  /// **'Start {month}'**
  String startMonth(String month);

  /// A button: a purchase was a mistake.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get takeBack;

  /// Under an item. The value is such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'{quantity} bought'**
  String tileBought(String quantity);

  /// Under an item that was not on the list. The value is such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'Extra: {quantity} bought'**
  String tileExtra(String quantity);

  /// Under an item. The value is such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'{quantity}, no price yet'**
  String tileNoPrice(String quantity);

  /// Under an item: more was bought than planned. The values are such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'{bought} bought of {planned}'**
  String tileOver(String bought, String planned);

  /// Under an item. The values are such as "5 kg".
  ///
  /// In en, this message translates to:
  /// **'{bought} of {planned}, {left} to buy'**
  String tilePart(String bought, String planned, String left);

  /// No description provided for @tripNotInBook.
  ///
  /// In en, this message translates to:
  /// **'What you bought is saved, but not its line in the cash book.'**
  String get tripNotInBook;

  /// No description provided for @undoText.
  ///
  /// In en, this message translates to:
  /// **'It no longer counts as bought or spent.'**
  String get undoText;

  /// The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'It no longer counts as bought or spent, and the trip\'s Cash Out line in {cashBook} is written again without it.'**
  String undoTextLine(String cashBook);

  /// The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'It no longer counts as bought or spent. The trip\'s Cash Out line in {cashBook} stays as it is, as you cannot change that cash book.'**
  String undoTextStays(String cashBook);

  /// No description provided for @undoTitle.
  ///
  /// In en, this message translates to:
  /// **'Take this purchase back?'**
  String get undoTitle;

  /// A heading above units, such as Kilogram.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// The label of a number: how much of an item a home buys in a month.
  ///
  /// In en, this message translates to:
  /// **'Usual for a month'**
  String get usual;

  /// No description provided for @usualHelp.
  ///
  /// In en, this message translates to:
  /// **'0 to plan it only when needed'**
  String get usualHelp;

  /// The label of a field: the name of a thing to buy.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get what;

  /// Under an item that has no usual quantity.
  ///
  /// In en, this message translates to:
  /// **'Only when needed'**
  String get whenNeeded;
}

class _GroceryTextsDelegate extends LocalizationsDelegate<GroceryTexts> {
  const _GroceryTextsDelegate();

  @override
  Future<GroceryTexts> load(Locale locale) {
    return SynchronousFuture<GroceryTexts>(lookupGroceryTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_GroceryTextsDelegate old) => false;
}

GroceryTexts lookupGroceryTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return GroceryTextsEn();
  }

  throw FlutterError(
    'GroceryTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
