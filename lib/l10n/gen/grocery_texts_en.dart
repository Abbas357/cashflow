// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'grocery_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class GroceryTextsEn extends GroceryTexts {
  GroceryTextsEn([String locale = 'en']) : super(locale);

  @override
  String get addAlready => 'Already on this month\'s list: the quantity is added to it.';

  @override
  String get addFromHousehold => 'From your household list, for this month.';

  @override
  String get addKeep => 'Keep on the household list';

  @override
  String get addKeepOff => 'For this month only.';

  @override
  String get addKeepOn => 'Planned every month from now, at this quantity.';

  @override
  String get addNotThisMonth => 'On your household list, not this month';

  @override
  String get addQuantityMissing => 'How much this month?';

  @override
  String get addSave => 'Add to the list';

  @override
  String addTitle(String month) {
    return 'Add to $month';
  }

  @override
  String get addWhatHint => 'Biscuits';

  @override
  String get addWhatMissing => 'What do you need?';

  @override
  String get allBought => 'Everything on the list is bought.';

  @override
  String get bought => 'Bought';

  @override
  String get budget => 'Budget';

  @override
  String budgetTitle(String month) {
    return 'Budget for $month';
  }

  @override
  String get buy => 'Buy';

  @override
  String get buyAdd => 'Add as bought';

  @override
  String get buyDone => 'Bought';

  @override
  String get buyExtra => 'Not planned this month: it counts as extra.';

  @override
  String get buyGone => 'This is no longer on the list.';

  @override
  String get buyNoCashBook => 'Add an Expense Tracker to keep the ration in a cash book too.';

  @override
  String get buyOffList => 'Bought, not on the list';

  @override
  String get buyOn => 'Bought on';

  @override
  String buyPriceMissing(String unit) {
    return 'The price of one $unit';
  }

  @override
  String get buyQuantityMissing => 'How much?';

  @override
  String get buyShop => 'Shop (optional)';

  @override
  String buyTitle(String item) {
    return 'Buy $item';
  }

  @override
  String get buyWhatHint => 'Candles';

  @override
  String get buyWhatMissing => 'What did you buy?';

  @override
  String get byCategory => 'By category';

  @override
  String get byCategoryNone => 'Nothing planned yet.';

  @override
  String get byCategoryText => 'Bought against planned';

  @override
  String get categoryCleaning => 'Cleaning';

  @override
  String get categoryDairy => 'Dairy';

  @override
  String get categoryMeat => 'Meat';

  @override
  String get categoryProduce => 'Vegetables and fruit';

  @override
  String get categoryRest => 'Other';

  @override
  String get categoryStaples => 'Staples';

  @override
  String changeDown(String percent) {
    return 'down $percent%';
  }

  @override
  String get changeNone => 'no change';

  @override
  String changeUp(int percent) {
    return 'up $percent%';
  }

  @override
  String get earlierMonth => 'Earlier month';

  @override
  String extras(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things bought were not on the list.',
      one: 'One thing bought was not on the list.',
    );
    return '$_temp0';
  }

  @override
  String get grocery => 'Grocery';

  @override
  String get guideBudget => 'Type what you want to spend this month. It can stay empty.';

  @override
  String get guideBuy => 'At the shop, press here and tick things off as you buy them.';

  @override
  String get guideLeft => 'What you have spent and what is left of the budget show here.';

  @override
  String get guideSetUp => 'Press here to begin: first the list of what your home buys, then the month.';

  @override
  String get guideStart => 'Press to start the month.';

  @override
  String get guideUse => 'This is a list to start from. Press here to use it. You can change it at any time.';

  @override
  String get homeAddHint => 'Add to this month\'s list (Ctrl+N)';

  @override
  String get homeBudget => 'Change the budget';

  @override
  String get homeBuyHint => 'Go shopping and tick things off (Ctrl+O)';

  @override
  String get homeEmpty => 'Plan the month\'s ration';

  @override
  String get homeEmptyText => 'Keep a list of what your household buys in a month, set a budget, and tick things off at the shop. See what it cost against the plan and against last month.';

  @override
  String get homeMailSubject => 'Shopping list';

  @override
  String homeNewMonth(String month) {
    return 'It is $month: start this month\'s list.';
  }

  @override
  String get homeNoItems => 'Nothing on this month\'s list yet. Add item puts something on it.';

  @override
  String get homeNoPlan => 'Nothing was planned this month.';

  @override
  String get homeSend => 'Send the list';

  @override
  String get homeSetUp => 'Set up the list';

  @override
  String get homeStartText => 'A new month takes the usual quantities and the latest prices, with a budget.';

  @override
  String get homeToBuy => 'Still to buy';

  @override
  String get householdItems => 'Household items';

  @override
  String get item => 'Item';

  @override
  String get itemAdd => 'Add item';

  @override
  String itemAlso(String month) {
    return 'Also on $month\'s list';
  }

  @override
  String get itemAlsoText => 'At the usual quantity.';

  @override
  String get itemChange => 'Change item';

  @override
  String get itemNameHint => 'Flour';

  @override
  String get itemNameMissing => 'Give it a name';

  @override
  String get itemNew => 'New item';

  @override
  String get itemPriceHelp => 'Filled in by what you pay';

  @override
  String get itemRemoveText => 'It leaves the household list and this month\'s list. What was already bought stays in its month.';

  @override
  String items(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String itemsAbout(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items, about $amount',
      one: '1 item, about $amount',
    );
    return '$_temp0';
  }

  @override
  String get itemSave => 'Add to the household list';

  @override
  String get itemsEmpty => 'No items yet';

  @override
  String get itemsEmptyText => 'Add what your household usually buys in a month, with the usual quantity.';

  @override
  String get itemsText => 'Each new month starts from these quantities, at the latest price paid.';

  @override
  String get left => 'Left';

  @override
  String lineBought(String quantity, String amount) {
    return '$quantity bought for $amount.';
  }

  @override
  String lineCashOut(String cashBook) {
    return 'Cash Out in $cashBook';
  }

  @override
  String lineExtra(String quantity, String amount) {
    return 'Not on the list: $quantity bought for $amount.';
  }

  @override
  String get lineGone => 'No longer on the list.';

  @override
  String lineLeft(String quantity) {
    return '$quantity still to buy.';
  }

  @override
  String get lineNothing => 'Nothing bought yet.';

  @override
  String get lineNotMonth => 'Not this month';

  @override
  String get lineOver => 'Bought more than planned.';

  @override
  String linePlanned(String quantity) {
    return '$quantity planned.';
  }

  @override
  String linePlannedPrice(String quantity, String price, String amount) {
    return '$quantity planned at $price: $amount.';
  }

  @override
  String get linePrices => 'Prices';

  @override
  String get listNothing => 'Nothing. Everything on the list is bought.';

  @override
  String listTitle(String month) {
    return 'Still to buy, $month:';
  }

  @override
  String get noBudget => 'No budget';

  @override
  String get noPrice => 'No price';

  @override
  String noteTrip(String items) {
    return 'Grocery: $items';
  }

  @override
  String noteTripAt(String shop, String items) {
    return 'Grocery at $shop: $items';
  }

  @override
  String ofAmount(String amount) {
    return 'of $amount';
  }

  @override
  String get overBudget => 'Over budget';

  @override
  String get overBy => 'Over by';

  @override
  String pageCheapest(String shop, String price, String unit) {
    return 'Cheapest at $shop: $price / $unit';
  }

  @override
  String get pageEvery => 'Every purchase';

  @override
  String get pageLatest => 'Latest price';

  @override
  String get pageNeverBought => 'Nothing bought yet. Each purchase keeps its price.';

  @override
  String get pageNoPriceThen => 'no price then';

  @override
  String get pageOnce => 'Bought once so far.';

  @override
  String get pageOverTime => 'Price over time';

  @override
  String get pageRemoved => 'Removed';

  @override
  String get pageRemovedText => 'This item is no longer on the household list.';

  @override
  String get pageSinceThree => 'Since three months ago';

  @override
  String get pageUnknown => 'Not known yet';

  @override
  String get pageWhenNeeded => 'only when needed';

  @override
  String perMonth(String quantity, String unit) {
    return '$quantity $unit a month';
  }

  @override
  String perMonthPrice(String quantity, String unit, String price) {
    return '$quantity $unit a month at $price';
  }

  @override
  String get planHelp => 'The household list keeps its usual quantity';

  @override
  String get planned => 'Planned';

  @override
  String planPrice(String quantity, String price) {
    return '$quantity planned at $price.';
  }

  @override
  String planPriceSoFar(String quantity, String price, String bought) {
    return '$quantity planned at $price, $bought bought so far.';
  }

  @override
  String planSoFar(String quantity, String bought) {
    return '$quantity planned, $bought bought so far.';
  }

  @override
  String planTitle(String item) {
    return '$item this month';
  }

  @override
  String priceOfOne(String unit) {
    return 'Price of 1 $unit';
  }

  @override
  String get quantity => 'Quantity';

  @override
  String quantityAt(String quantity, String price) {
    return '$quantity at $price';
  }

  @override
  String get quantityMonth => 'Quantity this month';

  @override
  String get reportAverage => 'A month on average';

  @override
  String get reportDifference => 'Difference';

  @override
  String get reportDown => 'Down since last month';

  @override
  String get reportLeftOver => 'Left or over';

  @override
  String reportNoList(String period) {
    return 'No list was started for $period.';
  }

  @override
  String reportNoMonth(String period) {
    return 'No month was started in $period.';
  }

  @override
  String get reportNoPrices => 'No price has moved yet. Each purchase keeps its price, so changes show here as you shop.';

  @override
  String get reportNothing => 'Nothing planned or bought.';

  @override
  String get reportNow => 'Now';

  @override
  String get reportOffList => 'Not on the list';

  @override
  String reportOver(String amount) {
    return 'Over $amount';
  }

  @override
  String reportOverPlan(String amount) {
    return '$amount over';
  }

  @override
  String get reportPriced => 'Items with a price';

  @override
  String get reportSinceThen => 'Since then';

  @override
  String get reportThreeAgo => '3 months ago';

  @override
  String reportUnder(String amount) {
    return '$amount under';
  }

  @override
  String get reportUp => 'Up since last month';

  @override
  String get setupText => 'A list of common items to start from. Tap one to change its name, quantity or price, remove what you do not buy, or skip it and add your own. Prices fill in as you shop.';

  @override
  String get setupTitle => 'Your household list';

  @override
  String setupUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Use these $count items',
    );
    return '$_temp0';
  }

  @override
  String get shopBought => 'BOUGHT';

  @override
  String get shopEmpty => 'No month yet';

  @override
  String get shopEmptyText => 'Start a month to shop from its list.';

  @override
  String get shopFinish => 'Finish the trip';

  @override
  String get shopLeft => 'Left of budget';

  @override
  String get shopOffList => 'Something not on the list';

  @override
  String get shopText => 'Tap what you put in the basket. Each one is saved at once, so home sees it too.';

  @override
  String get shopTitle => 'Shopping';

  @override
  String shopToBuy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to buy',
    );
    return '$_temp0';
  }

  @override
  String get shopTrip => 'This trip';

  @override
  String get sinceLastMonth => 'Since last month';

  @override
  String get spent => 'Spent';

  @override
  String spentIn(String month) {
    return 'Spent in $month';
  }

  @override
  String get start => 'Start';

  @override
  String get startBudget => 'Budget for the month';

  @override
  String get startEmpty => 'No item has a usual quantity yet. Add items to the list after starting.';

  @override
  String get starterBathSoap => 'Bath soap';

  @override
  String get starterBeef => 'Beef or mutton';

  @override
  String get starterButter => 'Butter';

  @override
  String get starterChicken => 'Chicken';

  @override
  String get starterChickpeas => 'Chickpeas';

  @override
  String get starterDishSoap => 'Dish soap';

  @override
  String get starterEggs => 'Eggs';

  @override
  String get starterFlour => 'Flour';

  @override
  String get starterFruit => 'Fruit';

  @override
  String get starterGarlic => 'Garlic and ginger';

  @override
  String get starterLentils => 'Lentils';

  @override
  String get starterMilk => 'Milk';

  @override
  String get starterOil => 'Cooking oil';

  @override
  String get starterOnions => 'Onions';

  @override
  String get starterPotatoes => 'Potatoes';

  @override
  String get starterRice => 'Rice';

  @override
  String get starterSalt => 'Salt';

  @override
  String get starterSpices => 'Spices';

  @override
  String get starterSugar => 'Sugar';

  @override
  String get starterTea => 'Tea';

  @override
  String get starterTissues => 'Tissues';

  @override
  String get starterTomatoes => 'Tomatoes';

  @override
  String get starterWashingPowder => 'Washing powder';

  @override
  String get starterYogurt => 'Yogurt';

  @override
  String startItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items at their usual quantities. Prices fill in as you shop.',
      one: '1 item at their usual quantities. Prices fill in as you shop.',
    );
    return '$_temp0';
  }

  @override
  String startItemsPrice(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items at their usual quantities and latest prices: $amount planned. Nothing is ticked yet.',
      one: '1 item at their usual quantities and latest prices: $amount planned. Nothing is ticked yet.',
    );
    return '$_temp0';
  }

  @override
  String startMonth(String month) {
    return 'Start $month';
  }

  @override
  String get takeBack => 'Take back';

  @override
  String tileBought(String quantity) {
    return '$quantity bought';
  }

  @override
  String tileExtra(String quantity) {
    return 'Extra: $quantity bought';
  }

  @override
  String tileNoPrice(String quantity) {
    return '$quantity, no price yet';
  }

  @override
  String tileOver(String bought, String planned) {
    return '$bought bought of $planned';
  }

  @override
  String tilePart(String bought, String planned, String left) {
    return '$bought of $planned, $left to buy';
  }

  @override
  String get tripNotInBook => 'What you bought is saved, but not its line in the cash book.';

  @override
  String get undoText => 'It no longer counts as bought or spent.';

  @override
  String undoTextLine(String cashBook) {
    return 'It no longer counts as bought or spent, and the trip\'s Cash Out line in $cashBook is written again without it.';
  }

  @override
  String undoTextStays(String cashBook) {
    return 'It no longer counts as bought or spent. The trip\'s Cash Out line in $cashBook stays as it is, as you cannot change that cash book.';
  }

  @override
  String get undoTitle => 'Take this purchase back?';

  @override
  String get unit => 'Unit';

  @override
  String get usual => 'Usual for a month';

  @override
  String get usualHelp => '0 to plan it only when needed';

  @override
  String get what => 'What';

  @override
  String get whenNeeded => 'Only when needed';
}
