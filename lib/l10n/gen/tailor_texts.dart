import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'tailor_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of TailorTexts
/// returned by `TailorTexts.of(context)`.
///
/// Applications need to include `TailorTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/tailor_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: TailorTexts.localizationsDelegates,
///   supportedLocales: TailorTexts.supportedLocales,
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
/// be consistent with the languages listed in the TailorTexts.supportedLocales
/// property.
abstract class TailorTexts {
  TailorTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static TailorTexts of(BuildContext context) {
    return Localizations.of<TailorTexts>(context, TailorTexts)!;
  }

  static const LocalizationsDelegate<TailorTexts> delegate = _TailorTextsDelegate();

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

  /// Beside an amount, and the note of a payment: money paid when the order is taken.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get advance;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Advance paid now'**
  String get advanceNow;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get amountReceived;

  /// Under an empty amount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount received'**
  String get amountReceivedMissing;

  /// Shown when the mouse rests on a plus.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get another;

  /// A message to a customer. The choice says whether the name of the shop is known. The last value is such as "order 5, order 7".
  ///
  /// In en, this message translates to:
  /// **'{from, select, shop{Hello {name}, {amount} is still to pay at {shop} for {orders}.} other{Hello {name}, {amount} is still to pay for {orders}.}}'**
  String askDues(String from, String name, String amount, String shop, String orders);

  /// A message to a customer. The choice says whether the name of the shop is known.
  ///
  /// In en, this message translates to:
  /// **'{from, select, shop{Hello {name}, your clothes at {shop} (order {number}) were promised for {date} and need a little longer. Sorry for the delay; you will hear as soon as they are ready.} other{Hello {name}, your clothes (order {number}) were promised for {date} and need a little longer. Sorry for the delay; you will hear as soon as they are ready.}}'**
  String askLate(String from, String name, String shop, String number, String date);

  /// A message to a customer. The choice says whether the name of the shop is known.
  ///
  /// In en, this message translates to:
  /// **'{from, select, shop{Hello {name}, {amount} is still to pay for order {number} at {shop}. Please pay it at your earliest.} other{Hello {name}, {amount} is still to pay for order {number}. Please pay it at your earliest.}}'**
  String askOwed(String from, String name, String amount, String number, String shop);

  /// A sentence in a message to a customer.
  ///
  /// In en, this message translates to:
  /// **'{amount} is still to pay.'**
  String askOwes(String amount);

  /// A message to a customer. The choice says whether the name of the shop is known.
  ///
  /// In en, this message translates to:
  /// **'{from, select, shop{Hello {name}, your clothes are ready at {shop} (order {number}).} other{Hello {name}, your clothes are ready (order {number}).}}'**
  String askReady(String from, String name, String shop, String number);

  /// The end of a message to a customer.
  ///
  /// In en, this message translates to:
  /// **'Thank you.'**
  String get askThanks;

  /// A message to a customer. The choice says whether the name of the shop is known.
  ///
  /// In en, this message translates to:
  /// **'{from, select, shop{Hello {name}, the trial of your clothes at {shop} is on {date} (order {number}).} other{Hello {name}, the trial of your clothes is on {date} (order {number}).}}'**
  String askTrialOn(String from, String name, String shop, String date, String number);

  /// A message to a customer. The choice says whether the name of the shop is known.
  ///
  /// In en, this message translates to:
  /// **'{from, select, shop{Hello {name}, the trial of your clothes at {shop} is today (order {number}).} other{Hello {name}, the trial of your clothes is today (order {number}).}}'**
  String askTrialToday(String from, String name, String shop, String number);

  /// A message to a customer. The choice says whether the name of the shop is known.
  ///
  /// In en, this message translates to:
  /// **'{from, select, shop{Hello {name}, the trial of your clothes at {shop} is tomorrow (order {number}).} other{Hello {name}, the trial of your clothes is tomorrow (order {number}).}}'**
  String askTrialTomorrow(String from, String name, String shop, String number);

  /// A message to a customer. The choice says whether the name of the shop is known.
  ///
  /// In en, this message translates to:
  /// **'{from, select, shop{Hello {name}, your clothes at {shop} will be ready on {date} (order {number}).} other{Hello {name}, your clothes will be ready on {date} (order {number}).}}'**
  String askWillBeReady(String from, String name, String shop, String date, String number);

  /// Beside an amount, and on a receipt: what is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// A heading, a mark on an order, and on a receipt.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// In place of a choice of cash books.
  ///
  /// In en, this message translates to:
  /// **'Add an Expense Tracker or a Shop to keep this money in a cash book too.'**
  String get cashBookNone;

  /// A mark on an order: two orders have the same number.
  ///
  /// In en, this message translates to:
  /// **'Number used twice'**
  String get clash;

  /// At the end of a line: two customers have the same number.
  ///
  /// In en, this message translates to:
  /// **'number used twice'**
  String get clashInside;

  /// A heading, and on a work slip.
  ///
  /// In en, this message translates to:
  /// **'Cloth'**
  String get cloth;

  /// The label of a field: how much cloth there is.
  ///
  /// In en, this message translates to:
  /// **'How much'**
  String get clothAmount;

  /// An example, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'4.5 metres'**
  String get clothAmountHint;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get clothColour;

  /// A choice: who brings the cloth.
  ///
  /// In en, this message translates to:
  /// **'Customer\'s cloth'**
  String get clothCustomer;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Photo of the cloth'**
  String get clothPhoto;

  /// No description provided for @clothPhotoWeb.
  ///
  /// In en, this message translates to:
  /// **'A photo of the cloth can be added from the Android app.'**
  String get clothPhotoWeb;

  /// A choice: who brings the cloth.
  ///
  /// In en, this message translates to:
  /// **'Shop\'s cloth'**
  String get clothShop;

  /// A title, the head of a column, on a paper, and in place of a name that is not here.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// A button: a new customer with the name that was typed.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String customerAdd(String name);

  /// Under the button "New customer".
  ///
  /// In en, this message translates to:
  /// **'A name is enough'**
  String get customerAddHelp;

  /// Under the button "Add Ali".
  ///
  /// In en, this message translates to:
  /// **'As a new customer'**
  String get customerAddNew;

  /// In place of a name that is not here, after a comma.
  ///
  /// In en, this message translates to:
  /// **'another customer'**
  String get customerAnother;

  /// Under the number of an identity card.
  ///
  /// In en, this message translates to:
  /// **'Kept for you only: it is on no receipt or slip.'**
  String get customerCardHelp;

  /// A notice.
  ///
  /// In en, this message translates to:
  /// **'Customer number {number} was also given on another device. This one was made later.'**
  String customerClash(String number);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Delete customer'**
  String get customerDelete;

  /// No description provided for @customerDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Their measurements go too.'**
  String get customerDeleteText;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get customerEdit;

  /// A notice under the name of a new customer. The value is a name, often with a number and a phone, such as "Ali, customer 5".
  ///
  /// In en, this message translates to:
  /// **'There is already a {who}.'**
  String customerExists(String who);

  /// Above the choices Man, Woman and Child.
  ///
  /// In en, this message translates to:
  /// **'The figure in the pictures'**
  String get customerFigure;

  /// No description provided for @customerGone.
  ///
  /// In en, this message translates to:
  /// **'This customer is no longer here.'**
  String get customerGone;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get customerNew;

  /// The label of a field, and on a receipt.
  ///
  /// In en, this message translates to:
  /// **'Customer number'**
  String get customerNumber;

  /// A title, and on a paper.
  ///
  /// In en, this message translates to:
  /// **'Customer {number}'**
  String customerNumbered(String number);

  /// After the name of a customer.
  ///
  /// In en, this message translates to:
  /// **'customer {number}'**
  String customerNumberedInside(String number);

  /// Under the number of a customer.
  ///
  /// In en, this message translates to:
  /// **'Write it on the cloth and in your book.'**
  String get customerNumberHelp;

  /// After the name of a customer.
  ///
  /// In en, this message translates to:
  /// **'number {number}'**
  String customerNumberInside(String number);

  /// A button: gives this customer the next free number.
  ///
  /// In en, this message translates to:
  /// **'Make it {number}'**
  String customerNumberNext(String number);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Now customer {number}. Write it on the cloth too.'**
  String customerNumberNow(String number);

  /// Under a form.
  ///
  /// In en, this message translates to:
  /// **'Only the name is needed.'**
  String get customerOnlyName;

  /// Read aloud for an arrow.
  ///
  /// In en, this message translates to:
  /// **'Open the customer'**
  String get customerOpen;

  /// On a customer: how many orders they gave.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 order} other{{count} orders}}'**
  String customerOrders(int count);

  /// At the end of a line about a customer.
  ///
  /// In en, this message translates to:
  /// **'owes {amount}'**
  String customerOwes(String amount);

  /// A title, a heading, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// A button, under a notice that there is already a customer with this name: it is that one.
  ///
  /// In en, this message translates to:
  /// **'It is them'**
  String get customerSame;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save customer'**
  String get customerSave;

  /// In place of a list.
  ///
  /// In en, this message translates to:
  /// **'No customers yet.'**
  String get customersEmpty;

  /// In place of a list.
  ///
  /// In en, this message translates to:
  /// **'Nobody by that name, phone or number.'**
  String get customersNotFound;

  /// At the end of a line about a customer.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 order to make} other{{count} orders to make}}'**
  String customerToMake(int count);

  /// After an amount.
  ///
  /// In en, this message translates to:
  /// **'to pay'**
  String get customerToPay;

  /// Under a day: nothing is promised for it.
  ///
  /// In en, this message translates to:
  /// **'free'**
  String get dayFree;

  /// A button: opens a calendar.
  ///
  /// In en, this message translates to:
  /// **'Other day'**
  String get dayOther;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteTitle(String name);

  /// A button: gives clothes to the customer.
  ///
  /// In en, this message translates to:
  /// **'Deliver'**
  String get deliver;

  /// A mark on a garment or an order, a choice, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// On a garment or an order.
  ///
  /// In en, this message translates to:
  /// **'Delivered {date}'**
  String deliveredOn(String date);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Delivered. {amount} is still to pay.'**
  String deliveredOwing(String amount);

  /// No description provided for @deliverPaid.
  ///
  /// In en, this message translates to:
  /// **'Everything is paid.'**
  String get deliverPaid;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Deliver and receive {amount}'**
  String deliverReceive(String amount);

  /// Under a garment that is being delivered and was not marked ready.
  ///
  /// In en, this message translates to:
  /// **'{stage, select, taken{Still marked Taken} cutting{Still marked Cutting} stitching{Still marked Stitching} ready{Still marked Ready} other{Still marked Delivered}}'**
  String deliverStillAt(String stage);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Deliver to {name}'**
  String deliverTo(String name);

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get deliverToPay;

  /// Above or beside a day.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get delivery;

  /// A heading, the title of a calendar, the head of a column, and on a receipt.
  ///
  /// In en, this message translates to:
  /// **'Delivery day'**
  String get deliveryDay;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Discount (optional)'**
  String get discountOptional;

  /// Read aloud for a handle.
  ///
  /// In en, this message translates to:
  /// **'Drag to another place'**
  String get dragHandle;

  /// A reminder on the phone. The first value is such as "Deliver today", the last such as "3 pieces".
  ///
  /// In en, this message translates to:
  /// **'{when}: order {number}, {name}, {pieces}'**
  String dueDeliver(String when, String number, String name, String pieces);

  /// A reminder on the phone: the clothes are ready. The first value is such as "Deliver today", the last such as "3 pieces".
  ///
  /// In en, this message translates to:
  /// **'{when}: order {number}, {name}, {pieces}, ready'**
  String dueDeliverReady(String when, String number, String name, String pieces);

  /// At the start of a reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Deliver in {count} days}}'**
  String dueInDays(int count);

  /// At the start of a reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Deliver today'**
  String get dueToday;

  /// At the start of a reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Deliver tomorrow'**
  String get dueTomorrow;

  /// A line of the page Today.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{Trial in {days} days: order {number}, {name}}}'**
  String dueTrialIn(int days, String number, String name);

  /// A reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Trial today: order {number}, {name}'**
  String dueTrialToday(String number, String name);

  /// A reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'Trial tomorrow: order {number}, {name}'**
  String dueTrialTomorrow(String number, String name);

  /// Shown when the mouse rests on a minus.
  ///
  /// In en, this message translates to:
  /// **'One fewer'**
  String get fewer;

  /// The label of a name: one measurement, such as Chest.
  ///
  /// In en, this message translates to:
  /// **'Measurement'**
  String get field;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Add a measurement'**
  String get fieldAdd;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Change the measurement'**
  String get fieldChange;

  /// Above a choice of pictures. The value is such as "Shoulder".
  ///
  /// In en, this message translates to:
  /// **'Picture: {picture}'**
  String fieldPicture(String picture);

  /// Above a choice of pictures.
  ///
  /// In en, this message translates to:
  /// **'Picture: none'**
  String get fieldPictureNone;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Add measurements'**
  String get fieldsAdd;

  /// Under the heading "Measurements".
  ///
  /// In en, this message translates to:
  /// **'In the order they are taken. One that is switched off keeps what was written before.'**
  String get fieldsText;

  /// Read aloud for a drawing of a person.
  ///
  /// In en, this message translates to:
  /// **'A figure'**
  String get figure;

  /// Read aloud for a drawing of a person. The value is such as "Shoulder".
  ///
  /// In en, this message translates to:
  /// **'{picture}, seen from the back'**
  String figureBack(String picture);

  /// A choice: the figure in the pictures.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get figureChild;

  /// Under a number: orders.
  ///
  /// In en, this message translates to:
  /// **'to deliver today'**
  String get figureDeliver;

  /// Read aloud for a drawing of a person. The value is such as "Shoulder".
  ///
  /// In en, this message translates to:
  /// **'{picture}, seen from the front'**
  String figureFront(String picture);

  /// Under a number: orders.
  ///
  /// In en, this message translates to:
  /// **'late'**
  String get figureLate;

  /// A choice: the figure in the pictures.
  ///
  /// In en, this message translates to:
  /// **'Man'**
  String get figureMan;

  /// Under a number: orders.
  ///
  /// In en, this message translates to:
  /// **'ready, not collected'**
  String get figureReady;

  /// On a drawing of a person: seen from the back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get figureSideBack;

  /// On a drawing of a person: seen from the front.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get figureSideFront;

  /// Under a number: customers who try the clothes on today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{trial today} other{trials today}}'**
  String figureTrials(int count);

  /// A choice: the figure in the pictures.
  ///
  /// In en, this message translates to:
  /// **'Woman'**
  String get figureWoman;

  /// A choice: every order.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// A choice: orders to be delivered this week.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get filterWeek;

  /// The label of a name, the head of a column, and in place of a name that is not here.
  ///
  /// In en, this message translates to:
  /// **'Garment'**
  String get garment;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Add a garment'**
  String get garmentAdd;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Change the garment'**
  String get garmentChange;

  /// No description provided for @garmentGone.
  ///
  /// In en, this message translates to:
  /// **'This garment is no longer here.'**
  String get garmentGone;

  /// Under a garment.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} measurements}}'**
  String garmentMeasurements(int count);

  /// Under a garment.
  ///
  /// In en, this message translates to:
  /// **'No price yet'**
  String get garmentNoPrice;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Usual price (optional)'**
  String get garmentPrice;

  /// No description provided for @garmentsText.
  ///
  /// In en, this message translates to:
  /// **'Open a garment to change its price, its measurements and its styles. Switch off what you do not make.'**
  String get garmentsText;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Garments and measurements'**
  String get garmentsTitle;

  /// Under a garment.
  ///
  /// In en, this message translates to:
  /// **'Usual price {amount}'**
  String garmentUsual(String amount);

  /// No description provided for @guideMeasure.
  ///
  /// In en, this message translates to:
  /// **'Measurements alone start here. A picture shows where the tape goes for each one.'**
  String get guideMeasure;

  /// No description provided for @guideOrder.
  ///
  /// In en, this message translates to:
  /// **'When a customer brings cloth, press here: who it is for, what to make and the delivery day.'**
  String get guideOrder;

  /// No description provided for @guidePrice.
  ///
  /// In en, this message translates to:
  /// **'Tick what you make, and type your usual price for one. The rest can wait.'**
  String get guidePrice;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to start.'**
  String get guideSave;

  /// No description provided for @guideSetup.
  ///
  /// In en, this message translates to:
  /// **'Press here to set up your shop.'**
  String get guideSetup;

  /// No description provided for @guideShop.
  ///
  /// In en, this message translates to:
  /// **'Type the name of your shop. It is printed on every receipt.'**
  String get guideShop;

  /// No description provided for @guideToday.
  ///
  /// In en, this message translates to:
  /// **'What is due today, what is late, and what is ready and waiting. Press one to see its orders.'**
  String get guideToday;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Run your tailoring shop'**
  String get homeEmpty;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Keep every customer\'s measurements, taken with a picture that shows where the tape goes. Take orders with a delivery day, and see what is due, what is ready and who still owes.'**
  String get homeEmptyText;

  /// A choice: how many orders are late.
  ///
  /// In en, this message translates to:
  /// **'Late {count}'**
  String homeLate(int count);

  /// In place of a list of orders.
  ///
  /// In en, this message translates to:
  /// **'No orders here.'**
  String get homeNoneHere;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'No order chosen'**
  String get homeNoOrder;

  /// No description provided for @homeNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet. Press New order when a customer brings cloth.'**
  String get homeNoOrders;

  /// No description provided for @homeNoOrderText.
  ///
  /// In en, this message translates to:
  /// **'Choose an order or a customer to see it here.'**
  String get homeNoOrderText;

  /// Under the numbers of the day.
  ///
  /// In en, this message translates to:
  /// **'Nothing is owed to you.'**
  String get homeNothingOwed;

  /// Beside an amount: what is owed on clothes that were delivered.
  ///
  /// In en, this message translates to:
  /// **'On delivered'**
  String get homeOnDelivered;

  /// Shown when the mouse rests on a button. Ctrl+N are keys and stay.
  ///
  /// In en, this message translates to:
  /// **'Take an order (Ctrl+N)'**
  String get homeOrderHelp;

  /// Shown when the mouse rests on a button. Ctrl+I are keys and stay.
  ///
  /// In en, this message translates to:
  /// **'Record money received (Ctrl+I)'**
  String get homeReceiveHelp;

  /// Under the numbers of the day.
  ///
  /// In en, this message translates to:
  /// **'{amount} still to collect'**
  String homeToCollect(String amount);

  /// How a measurement is taken: "Abaya hem width".
  ///
  /// In en, this message translates to:
  /// **'Straight across the bottom of the abaya or frock, from one side to the other.'**
  String get howAbayaHem;

  /// How a measurement is taken: "Abaya length".
  ///
  /// In en, this message translates to:
  /// **'From the top of the shoulder beside the neck, down the front to the ankle, standing straight.'**
  String get howAbayaLength;

  /// How a measurement is taken: "Across the back".
  ///
  /// In en, this message translates to:
  /// **'Across the shoulder blades, from one arm crease to the other, arms hanging loose.'**
  String get howAcrossBack;

  /// How a measurement is taken: "Armhole".
  ///
  /// In en, this message translates to:
  /// **'Around the shoulder joint, over the top and under the arm, two fingers loose.'**
  String get howArmhole;

  /// How a measurement is taken: "Bottom".
  ///
  /// In en, this message translates to:
  /// **'Around the bottom of the leg opening, at the ankle.'**
  String get howBottom;

  /// How a measurement is taken: "Chest or bust".
  ///
  /// In en, this message translates to:
  /// **'Around the fullest part of the chest, under the arms, one finger loose.'**
  String get howChest;

  /// How a measurement is taken: "Coat length".
  ///
  /// In en, this message translates to:
  /// **'From the bone at the base of the neck, straight down the middle of the back to where the coat will end.'**
  String get howCoatLength;

  /// How a measurement is taken: "Cuff".
  ///
  /// In en, this message translates to:
  /// **'Around the wrist, with room for the hand to pass if there is no button.'**
  String get howCuff;

  /// How a measurement is taken: "Hem width".
  ///
  /// In en, this message translates to:
  /// **'Straight across the bottom of the kameez, from one side seam to the other.'**
  String get howHem;

  /// How a measurement is taken: "Hip".
  ///
  /// In en, this message translates to:
  /// **'Around the fullest part of the hips, feet together, one finger loose.'**
  String get howHip;

  /// How a measurement is taken: "Inside leg".
  ///
  /// In en, this message translates to:
  /// **'From the top of the inside of the leg, straight down to the ankle.'**
  String get howInsideLeg;

  /// How a measurement is taken: "Kameez length".
  ///
  /// In en, this message translates to:
  /// **'From the top of the shoulder beside the neck, straight down the front to where the hem will end.'**
  String get howKameezLength;

  /// How a measurement is taken: "Knee".
  ///
  /// In en, this message translates to:
  /// **'Around the knee, standing straight.'**
  String get howKnee;

  /// How a measurement is taken: "Trouser length".
  ///
  /// In en, this message translates to:
  /// **'From where the waistband sits, down the outside of the leg to the ankle.'**
  String get howLegLength;

  /// How a measurement is taken: "Neck".
  ///
  /// In en, this message translates to:
  /// **'Around the neck where the collar sits, with one finger inside the tape.'**
  String get howNeck;

  /// How a measurement is taken: "Back neck depth".
  ///
  /// In en, this message translates to:
  /// **'From the bone at the base of the neck, down the back to the lowest point of the neckline.'**
  String get howNeckBack;

  /// How a measurement is taken: "Front neck depth".
  ///
  /// In en, this message translates to:
  /// **'From the top of the shoulder beside the neck, down the front to the lowest point of the neckline.'**
  String get howNeckFront;

  /// How a measurement is taken: "Rise".
  ///
  /// In en, this message translates to:
  /// **'From the middle of the waistband at the front, down to the seam between the legs.'**
  String get howRise;

  /// How a measurement is taken: "Shalwar width".
  ///
  /// In en, this message translates to:
  /// **'Straight across the shalwar at its widest, from one side to the other.'**
  String get howShalwarWidth;

  /// How a measurement is taken: "Shirt length".
  ///
  /// In en, this message translates to:
  /// **'From the top of the shoulder beside the neck, down the front to the bottom of the shirt.'**
  String get howShirtLength;

  /// How a measurement is taken: "Shoulder".
  ///
  /// In en, this message translates to:
  /// **'Across the back, from the bone at the end of one shoulder to the other.'**
  String get howShoulder;

  /// How a measurement is taken: "Sleeve".
  ///
  /// In en, this message translates to:
  /// **'From the bone at the end of the shoulder, along the outside of the arm to the wrist.'**
  String get howSleeve;

  /// How a measurement is taken: "Thigh".
  ///
  /// In en, this message translates to:
  /// **'Around the fullest part of the thigh, one finger loose.'**
  String get howThigh;

  /// How a measurement is taken: "Trouser waist".
  ///
  /// In en, this message translates to:
  /// **'Around the body where the trousers or shalwar will be worn, one finger loose.'**
  String get howTrouserWaist;

  /// How a measurement is taken: "Waist".
  ///
  /// In en, this message translates to:
  /// **'Around the narrowest part of the body, one finger loose. Do not hold the breath in.'**
  String get howWaist;

  /// How a measurement is taken: "Waistcoat length".
  ///
  /// In en, this message translates to:
  /// **'From the top of the shoulder beside the neck, down the front to just below the waist.'**
  String get howWaistcoatLength;

  /// On an order, and at the start of a reminder on the phone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Late by 1 day} other{Late by {count} days}}'**
  String lateBy(int count);

  /// A button: closes the page without saving.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// Under the question "Leave without saving?".
  ///
  /// In en, this message translates to:
  /// **'The new measurements are not kept.'**
  String get leaveText;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get leaveTitle;

  /// A button: shows a paper with the measurements.
  ///
  /// In en, this message translates to:
  /// **'Measurement card'**
  String get measureCard;

  /// A heading above the measurements that are different.
  ///
  /// In en, this message translates to:
  /// **'Changed since {date}'**
  String measureChangedSince(String date);

  /// Shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty'**
  String get measureClear;

  /// At the end of a line about a customer.
  ///
  /// In en, this message translates to:
  /// **'measured {date}'**
  String measuredInside(String date);

  /// Under a garment or a customer.
  ///
  /// In en, this message translates to:
  /// **'Measured {date}'**
  String measuredOn(String date);

  /// Under a garment of an order: the measurements of somebody else.
  ///
  /// In en, this message translates to:
  /// **'Measured {date}, {name}'**
  String measuredOnOf(String date, String name);

  /// Under an empty measurement.
  ///
  /// In en, this message translates to:
  /// **'Empty is allowed'**
  String get measureEmpty;

  /// Under a list of measurements that changed a lot. The day is that of the last time.
  ///
  /// In en, this message translates to:
  /// **'That is far from the last time, {date}.'**
  String measureFar(String date);

  /// A title, above a list of garments.
  ///
  /// In en, this message translates to:
  /// **'Measure for'**
  String get measureFor;

  /// No description provided for @measureGone.
  ///
  /// In en, this message translates to:
  /// **'This customer or garment is no longer here.'**
  String get measureGone;

  /// Above the choices Inches and Centimetres.
  ///
  /// In en, this message translates to:
  /// **'Measure in'**
  String get measureIn;

  /// Under the choices Inches and Centimetres.
  ///
  /// In en, this message translates to:
  /// **'Changing the unit changes no measurement already written: each is shown in both.'**
  String get measureInHelp;

  /// A measurement that was not taken before.
  ///
  /// In en, this message translates to:
  /// **'{field} {now}, new'**
  String measureIsNew(String field, String now);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Yes, keep it'**
  String get measureKeep;

  /// Under a measurement.
  ///
  /// In en, this message translates to:
  /// **'Last time {value}'**
  String measureLast(String value);

  /// A measurement that was taken before and is not now.
  ///
  /// In en, this message translates to:
  /// **'{field} left empty, was {was}'**
  String measureLeftEmpty(String field, String was);

  /// A heading, and the title of a paper.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get measurements;

  /// A button: measures again.
  ///
  /// In en, this message translates to:
  /// **'Take new'**
  String get measureNew;

  /// A button: goes to the next measurement.
  ///
  /// In en, this message translates to:
  /// **'Next: {field}'**
  String measureNext(String field);

  /// A button: goes to the last page.
  ///
  /// In en, this message translates to:
  /// **'Next: style and note'**
  String get measureNextStyle;

  /// Under the title "Nothing to measure".
  ///
  /// In en, this message translates to:
  /// **'{garment} has no measurements yet. Add them first.'**
  String measureNoFields(String garment);

  /// Under the heading "Measurements".
  ///
  /// In en, this message translates to:
  /// **'Not measured yet.'**
  String get measureNone;

  /// An example, shown in an empty field for a note.
  ///
  /// In en, this message translates to:
  /// **'Left shoulder a little lower'**
  String get measureNoteHint;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Nothing to measure'**
  String get measureNothing;

  /// Under a garment.
  ///
  /// In en, this message translates to:
  /// **'Not measured yet'**
  String get measureNotYet;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Take now'**
  String get measureNow;

  /// Under measurements that changed.
  ///
  /// In en, this message translates to:
  /// **'The old measurements stay as they were.'**
  String get measureOldStay;

  /// Under a measurement.
  ///
  /// In en, this message translates to:
  /// **'Same as last time'**
  String get measureSame;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Nothing changed since {date}'**
  String measureSameSince(String date);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save measurements'**
  String get measureSave;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Measurements saved'**
  String get measureSaved;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Is this right?'**
  String get measureSure;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Take measurements'**
  String get measureTake;

  /// A choice: measures the customer again.
  ///
  /// In en, this message translates to:
  /// **'Take new measurements'**
  String get measureTakeNew;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{field} is not a measurement. Write it as 40.5 or 40½.'**
  String measureUnread(String field);

  /// A measurement that changed, such as "Chest 42, was 40".
  ///
  /// In en, this message translates to:
  /// **'{field} {now}, was {was}'**
  String measureWas(String field, String now, String was);

  /// Under a measurement: what it was the last time.
  ///
  /// In en, this message translates to:
  /// **'Was {value}'**
  String measureWasOnly(String value);

  /// A title, above a list of customers.
  ///
  /// In en, this message translates to:
  /// **'Who is measured?'**
  String get measureWho;

  /// In place of how a measurement is taken.
  ///
  /// In en, this message translates to:
  /// **'Measure it the way you always do.'**
  String get measureYourWay;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get money;

  /// Under a picture frame that is empty.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// The note of a line in a cash book: the numbers of the orders that were paid, and who paid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Order {numbers}: {name}} other{Orders {numbers}: {name}}}'**
  String noteOrders(int count, String numbers, String name);

  /// The note of a line in a cash book: the numbers of the orders that were paid, who paid, and what was written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Order {numbers}: {name}, {note}} other{Orders {numbers}: {name}, {note}}}'**
  String noteOrdersWith(int count, String numbers, String name, String note);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Not here'**
  String get notHere;

  /// Small, above the number of a customer: short for "number".
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get numberShort;

  /// A title, and small, above the number of an order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'More than the order comes to: at most {amount}'**
  String orderAdvanceOver(String amount);

  /// Beside an amount, and on a message: an order and the day it was taken.
  ///
  /// In en, this message translates to:
  /// **'Order {number}, {date}'**
  String orderAndDay(String number, String date);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Cancel the order'**
  String get orderCancelButton;

  /// A notice.
  ///
  /// In en, this message translates to:
  /// **'{amount} was received on this order, and it was cancelled on another device. If the money was given back, open the payment below and take it back.'**
  String orderCancelledPaid(String amount);

  /// No description provided for @orderCancelText.
  ///
  /// In en, this message translates to:
  /// **'It stays in the book marked as cancelled, and nothing is owed on it.'**
  String get orderCancelText;

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Cancel order {number}?'**
  String orderCancelTitle(String number);

  /// A notice.
  ///
  /// In en, this message translates to:
  /// **'Order number {number} was also given on another device. This one was made later.'**
  String orderClash(String number);

  /// Read aloud for an arrow that opens more fields.
  ///
  /// In en, this message translates to:
  /// **'Style, cloth and note'**
  String get orderDetails;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'More than the garments come to'**
  String get orderDiscountOver;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Edit order {number}'**
  String orderEdit(String number);

  /// Under a form.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one garment'**
  String get orderGarmentMissing;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Note for this garment (optional)'**
  String get orderGarmentNote;

  /// A heading. Two blanks before the number.
  ///
  /// In en, this message translates to:
  /// **'Garments  {count}'**
  String orderGarments(int count);

  /// No description provided for @orderGone.
  ///
  /// In en, this message translates to:
  /// **'This order is no longer here.'**
  String get orderGone;

  /// In a list of orders, such as "order 5, order 7".
  ///
  /// In en, this message translates to:
  /// **'order {number}'**
  String orderInside(String number);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Measurements for {garment}'**
  String orderMeasurementsFor(String garment);

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get orderNew;

  /// A notice under measurements.
  ///
  /// In en, this message translates to:
  /// **'Newer ones were taken {date}. This order keeps the ones it was made with.'**
  String orderNewerSet(String date);

  /// Under a note.
  ///
  /// In en, this message translates to:
  /// **'It is on the work slip.'**
  String get orderNoteHelp;

  /// A title, a choice, and on a paper.
  ///
  /// In en, this message translates to:
  /// **'Order {number}'**
  String orderNumbered(String number);

  /// A button: gives this order the next free number.
  ///
  /// In en, this message translates to:
  /// **'Next number'**
  String get orderNumberNext;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Now order {number}. Give the customer the new receipt.'**
  String orderNumberNow(String number);

  /// A notice.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} more than the order comes to. It was probably changed after a payment; check it, or take a payment back.'**
  String orderOverpaid(String amount);

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Paid before'**
  String get orderPaidBefore;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'{amount} has been paid already'**
  String orderPaidOver(String amount);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Save order'**
  String get orderSave;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Order {number} saved'**
  String orderSaved(String number);

  /// Under a heading.
  ///
  /// In en, this message translates to:
  /// **'No orders yet.'**
  String get ordersNoneYet;

  /// On an order: what is still owed.
  ///
  /// In en, this message translates to:
  /// **'{amount} to pay'**
  String orderToPay(String amount);

  /// Under a day.
  ///
  /// In en, this message translates to:
  /// **'The trial is after the delivery day'**
  String get orderTrialLate;

  /// A title, above a list of customers.
  ///
  /// In en, this message translates to:
  /// **'New order: who is it for?'**
  String get orderWho;

  /// A title, above a list of customers.
  ///
  /// In en, this message translates to:
  /// **'Who is it for?'**
  String get orderWhoFor;

  /// In place of a list, and a short notice.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes anything.'**
  String get owedNobody;

  /// On an order, beside an amount, and on a receipt: nothing is owed, or what was paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// Above the ways to pay, such as Cash.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paidBy;

  /// A title, and the name of a file.
  ///
  /// In en, this message translates to:
  /// **'Measurements, {name}'**
  String paperCardTitle(String name);

  /// On a work slip and in a message, beside a day.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get paperDeliveryOn;

  /// On a work slip.
  ///
  /// In en, this message translates to:
  /// **'No measurements are written for this garment.'**
  String get paperNoSet;

  /// On a receipt, beside "Balance".
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get paperNothing;

  /// In a message, after "Balance: ".
  ///
  /// In en, this message translates to:
  /// **'nothing'**
  String get paperNothingInside;

  /// On a receipt, under a garment: how many, and the price of one.
  ///
  /// In en, this message translates to:
  /// **'{count} at {price}'**
  String paperQuantity(int count, String price);

  /// A title, and the name of a file.
  ///
  /// In en, this message translates to:
  /// **'Receipt, order {number}'**
  String paperReceiptTitle(String number);

  /// On a work slip, after the day: the measurements are of somebody else.
  ///
  /// In en, this message translates to:
  /// **'measurements of {name}'**
  String paperSetOf(String name);

  /// On a work slip, after the day.
  ///
  /// In en, this message translates to:
  /// **'measurements of another customer'**
  String get paperSetOfAnother;

  /// A title, and the name of a file.
  ///
  /// In en, this message translates to:
  /// **'Work slip, order {number}'**
  String paperSlipTitle(String number);

  /// On a receipt: before the discount.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get paperSubtotal;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Abaya hem width'**
  String get partAbayaHemWidth;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Abaya length'**
  String get partAbayaLength;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Across the back'**
  String get partAcrossTheBack;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Armhole'**
  String get partArmhole;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Back neck depth'**
  String get partBackNeckDepth;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get partBottom;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Bust'**
  String get partBust;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get partChest;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Chest or bust'**
  String get partChestOrBust;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Coat length'**
  String get partCoatLength;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Cuff'**
  String get partCuff;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Front neck depth'**
  String get partFrontNeckDepth;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Hem width'**
  String get partHemWidth;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Hip'**
  String get partHip;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Inside leg'**
  String get partInsideLeg;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Kameez length'**
  String get partKameezLength;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Knee'**
  String get partKnee;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get partLength;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Neck'**
  String get partNeck;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Rise'**
  String get partRise;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Shalwar width'**
  String get partShalwarWidth;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Shirt length'**
  String get partShirtLength;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Shoulder'**
  String get partShoulder;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Sleeve'**
  String get partSleeve;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Thigh'**
  String get partThigh;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Trouser length'**
  String get partTrouserLength;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Trouser waist'**
  String get partTrouserWaist;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get partWaist;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Waistcoat length'**
  String get partWaistcoatLength;

  /// A measurement.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get partWidth;

  /// A button: the whole amount.
  ///
  /// In en, this message translates to:
  /// **'All of it'**
  String get payAll;

  /// A button: nothing is paid now.
  ///
  /// In en, this message translates to:
  /// **'Pays later'**
  String get payLater;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'More than is owed: at most {amount}'**
  String payOver(String amount);

  /// At the end of a line: there is a photo of the cloth.
  ///
  /// In en, this message translates to:
  /// **'photo'**
  String get photoInside;

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'No picture'**
  String get pictureNone;

  /// Beside a number, and the head of a column: how many garments.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get pieces;

  /// How many garments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 piece} other{{count} pieces}}'**
  String piecesCount(int count);

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// The label of an amount: one of several pieces.
  ///
  /// In en, this message translates to:
  /// **'Price of one'**
  String get priceOne;

  /// Under the delivery day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{date}: 1 piece is already promised for that day.} other{{date}: {count} pieces are already promised for that day.}}'**
  String promised(int count, String date);

  /// Under the delivery day.
  ///
  /// In en, this message translates to:
  /// **'{date}: nothing else is promised for that day.'**
  String promisedNone(String date);

  /// Under the delivery day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{date}: 1 piece is already promised for that day, {total} with this order.} other{{date}: {count} pieces are already promised for that day, {total} with this order.}}'**
  String promisedWith(int count, String date, int total);

  /// A mark on a garment or an order, a choice, beside a number, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// A button, and the title of a paper.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// On a receipt, after "Still outstanding": what is owed is for all orders of the customer.
  ///
  /// In en, this message translates to:
  /// **'all their orders'**
  String get receiptAllOrders;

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

  /// On a receipt: the numbers of the orders that were paid, such as "Orders 5, 7".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Order {numbers}} other{Orders {numbers}}}'**
  String receiptOrders(int count, String numbers);

  /// In a line about a payment: the numbers of its orders.
  ///
  /// In en, this message translates to:
  /// **'order {numbers}'**
  String receiptOrdersInside(String numbers);

  /// In a line about a payment that was for more than one order.
  ///
  /// In en, this message translates to:
  /// **'part of {amount}'**
  String receiptPartOf(String amount);

  /// The title of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get receiptPayment;

  /// At the top of a payment.
  ///
  /// In en, this message translates to:
  /// **'Received: {amount}'**
  String receiptReceived(String amount);

  /// A button: the payment did not happen.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get receiptTake;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment'**
  String get receiptTakeBack;

  /// After the text that a payment no longer counts. The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'Its Cash In line in {book} goes too.'**
  String receiptTakeLine(String book);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Payment taken back'**
  String get receiptTaken;

  /// No description provided for @receiptTakenText.
  ///
  /// In en, this message translates to:
  /// **'This payment no longer counts.'**
  String get receiptTakenText;

  /// Under the question "Take back this payment?".
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date} no longer counts, and {name} owes it again.'**
  String receiptTakeText(String amount, String date, String name);

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Take back this payment?'**
  String get receiptTakeTitle;

  /// A title and a button: money from a customer.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get receive;

  /// A choice. Two blanks before the amount.
  ///
  /// In en, this message translates to:
  /// **'All orders, oldest first  {amount}'**
  String receiveAllOrders(String amount);

  /// Beside an amount, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// The label of an amount.
  ///
  /// In en, this message translates to:
  /// **'Received now'**
  String get receivedNow;

  /// The label of a day.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get receivedOn;

  /// Above a list of orders: what is paid for.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get receiveFor;

  /// Above a list of customers: who pays.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get receiveFrom;

  /// An example, shown in an empty field for a note.
  ///
  /// In en, this message translates to:
  /// **'A reference'**
  String get receiveNoteHint;

  /// Above a list of orders: how the money is spread over them.
  ///
  /// In en, this message translates to:
  /// **'Oldest order first'**
  String get receiveOldest;

  /// A choice: one order, and what is owed on it. Two blanks before the amount.
  ///
  /// In en, this message translates to:
  /// **'Order {number}  {amount}'**
  String receiveOrder(String number, String amount);

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Owes {amount} for {count} orders, since {date}}}'**
  String receiveOwesMany(int count, String amount, String date);

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount} for order {number}, since {date}'**
  String receiveOwesOne(String amount, String number, String date);

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'Order {number} still owes {amount}'**
  String receiveOwesOrder(String number, String amount);

  /// Beside an amount: only a part of this order is paid.
  ///
  /// In en, this message translates to:
  /// **'Order {number}, {date} (part)'**
  String receivePart(String number, String date);

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Still owed after this'**
  String get receiveStill;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'The advance is more than the order comes to.'**
  String get refuseAdvance;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Some of this order has been delivered, so it cannot be cancelled.'**
  String get refuseCancelDelivered;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Order {number} is cancelled.'**
  String refuseCancelled(String number);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Money has been received on this order. Take the payment back before cancelling it.'**
  String get refuseCancelPaid;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A customer needs a name.'**
  String get refuseCustomerName;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'This customer has orders, so they stay in the book.'**
  String get refuseCustomerOrders;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'An order for someone else was made to these measurements, so they stay in the book.'**
  String get refuseCustomerSets;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{garment} has been delivered, so it stays on the order.'**
  String refuseDelivered(String garment);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'The delivery day is before the day it was taken.'**
  String get refuseDeliveryEarly;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'The discount is more than the garments come to.'**
  String get refuseDiscount;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A measurement needs a name.'**
  String get refuseFieldName;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A garment needs a name.'**
  String get refuseGarmentName;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'That is more than the customer owes.'**
  String get refuseMoreThanOwed;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Write how much was received.'**
  String get refuseNoAmount;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one garment you make.'**
  String get refuseNoGarment;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Choose what is delivered.'**
  String get refuseNothingChosen;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'This order is no longer being made.'**
  String get refuseNotMade;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A customer number starts from 1.'**
  String get refuseNumberLow;

  /// A short notice: the number of a customer.
  ///
  /// In en, this message translates to:
  /// **'Number {number} belongs to {name}.'**
  String refuseNumberOf(String number, String name);

  /// A short notice: the number of a customer.
  ///
  /// In en, this message translates to:
  /// **'Number {number} belongs to another customer.'**
  String refuseNumberTaken(String number);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'A cancelled order cannot be changed.'**
  String get refuseOrderCancelled;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'An order needs at least one garment.'**
  String get refuseOrderEmpty;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'That is more than order {number} still owes.'**
  String refuseOverOrder(String number);

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'More than that has been paid on this order. Take a payment back first.'**
  String get refusePaidMore;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'Write at least one measurement.'**
  String get refuseSetEmpty;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'An order was made to these measurements, so they stay.'**
  String get refuseSetUsed;

  /// Beside the name of a garment.
  ///
  /// In en, this message translates to:
  /// **'Most made'**
  String get reportMostMade;

  /// In place of a table.
  ///
  /// In en, this message translates to:
  /// **'Nothing is promised.'**
  String get reportNonePromised;

  /// In place of a table.
  ///
  /// In en, this message translates to:
  /// **'No orders were taken in this period.'**
  String get reportNoneTaken;

  /// In place of a table. The value is a period, such as "December 2026".
  ///
  /// In en, this message translates to:
  /// **'No orders in {period}.'**
  String reportNoOrders(String period);

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'On clothes delivered'**
  String get reportOnDelivered;

  /// The head of a column: an amount.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get reportOwed;

  /// Beside a number.
  ///
  /// In en, this message translates to:
  /// **'Customers owing'**
  String get reportOwing;

  /// Beside a number.
  ///
  /// In en, this message translates to:
  /// **'Pieces taken'**
  String get reportPiecesTaken;

  /// The head of a column: the day from which something is owed.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get reportSince;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Still to collect'**
  String get reportStillToCollect;

  /// Beside a number.
  ///
  /// In en, this message translates to:
  /// **'Orders taken'**
  String get reportTaken;

  /// Above a table: orders that are not late.
  ///
  /// In en, this message translates to:
  /// **'To come'**
  String get reportToCome;

  /// Beside a number.
  ///
  /// In en, this message translates to:
  /// **'Pieces to give'**
  String get reportToGive;

  /// Beside a number.
  ///
  /// In en, this message translates to:
  /// **'Still to make'**
  String get reportToMake;

  /// Beside an amount, and the head of a column: what the orders come to.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get reportValue;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'Value before discounts'**
  String get reportValueBefore;

  /// Shown when the mouse rests on a cross.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchClear;

  /// In an empty field for a search.
  ///
  /// In en, this message translates to:
  /// **'Name, phone or number'**
  String get searchHint;

  /// Shown when the mouse rests on a button: shows a paper with these measurements.
  ///
  /// In en, this message translates to:
  /// **'Card of these measurements'**
  String get setCard;

  /// Shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Delete these measurements'**
  String get setDelete;

  /// Under the question "Delete these measurements?".
  ///
  /// In en, this message translates to:
  /// **'{garment}, taken {date}.'**
  String setDeleteText(String garment, String date);

  /// A question.
  ///
  /// In en, this message translates to:
  /// **'Delete these measurements?'**
  String get setDeleteTitle;

  /// A button: shows measurements that were taken before. Two blanks before the number.
  ///
  /// In en, this message translates to:
  /// **'Earlier ones  {count}'**
  String setEarlier(int count);

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Hide the earlier ones'**
  String get setEarlierHide;

  /// Under measurements: not the newest ones.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get setEarlierOne;

  /// Under measurements: the newest ones.
  ///
  /// In en, this message translates to:
  /// **'The latest'**
  String get setLatest;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'{name} has not been measured for {garment}.'**
  String setNobodyFor(String name, String garment);

  /// Under a garment of an order.
  ///
  /// In en, this message translates to:
  /// **'No measurements'**
  String get setNone;

  /// A short notice.
  ///
  /// In en, this message translates to:
  /// **'This customer has not been measured for {garment}.'**
  String setNoneFor(String garment);

  /// On a garment of an order: the measurements of somebody else.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s measurements of {date}'**
  String setOf(String name, String date);

  /// On a garment of an order: the measurements of somebody whose name is not here.
  ///
  /// In en, this message translates to:
  /// **'Another customer\'s measurements of {date}'**
  String setOfAnother(String date);

  /// A title above measurements. The name of the customer is not here.
  ///
  /// In en, this message translates to:
  /// **'{garment}, customer'**
  String setOfCustomer(String garment);

  /// A choice: the measurements of somebody else.
  ///
  /// In en, this message translates to:
  /// **'Another customer\'s'**
  String get setOther;

  /// Under the choice "Another customer's".
  ///
  /// In en, this message translates to:
  /// **'Such as a brother of the same size'**
  String get setOtherHelp;

  /// Under measurements: their unit, and whether they were taken on the body or from a garment.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, inch{{from, select, body{Inches, taken on the body} other{Inches, taken from a garment}}} other{{from, select, body{Centimetres, taken on the body} other{Centimetres, taken from a garment}}}}'**
  String setTakenIn(String unit, String from);

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'What you make'**
  String get setupMake;

  /// Under the heading "What you make".
  ///
  /// In en, this message translates to:
  /// **'Tick them and write your usual price. Every garment, price and measurement can be changed later.'**
  String get setupMakeText;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Your shop'**
  String get setupShop;

  /// Under the heading "Your shop".
  ///
  /// In en, this message translates to:
  /// **'Printed at the top of every receipt.'**
  String get setupShopText;

  /// A button: the shop is set up.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get setupStart;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Set up the shop'**
  String get setupTitle;

  /// A title, above a list of customers.
  ///
  /// In en, this message translates to:
  /// **'Whose measurements?'**
  String get setWhose;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get shopAddress;

  /// A title, and a choice in a menu.
  ///
  /// In en, this message translates to:
  /// **'Shop details'**
  String get shopDetails;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Words at the foot of a receipt (optional)'**
  String get shopFooter;

  /// An example, shown in an empty field.
  ///
  /// In en, this message translates to:
  /// **'Bring this receipt when you collect'**
  String get shopFooterHint;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopName;

  /// How far a garment is, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Cutting'**
  String get stageCutting;

  /// A button: how far a garment is.
  ///
  /// In en, this message translates to:
  /// **'It is ready'**
  String get stageIsReady;

  /// Shown when the mouse rests on a button.
  ///
  /// In en, this message translates to:
  /// **'Set how far it is'**
  String get stageSet;

  /// A button: how far a garment is.
  ///
  /// In en, this message translates to:
  /// **'Start cutting'**
  String get stageStartCutting;

  /// A button: how far a garment is.
  ///
  /// In en, this message translates to:
  /// **'Start stitching'**
  String get stageStartStitching;

  /// How far a garment is, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Stitching'**
  String get stageStitching;

  /// A garment a new shop starts with.
  ///
  /// In en, this message translates to:
  /// **'Abaya or frock'**
  String get startAbaya;

  /// A garment a new shop starts with.
  ///
  /// In en, this message translates to:
  /// **'Coat or sherwani'**
  String get startCoat;

  /// A garment a new shop starts with.
  ///
  /// In en, this message translates to:
  /// **'Kameez or kurta'**
  String get startKameez;

  /// A garment a new shop starts with.
  ///
  /// In en, this message translates to:
  /// **'Shalwar'**
  String get startShalwar;

  /// A garment a new shop starts with.
  ///
  /// In en, this message translates to:
  /// **'Shirt'**
  String get startShirt;

  /// A garment a new shop starts with.
  ///
  /// In en, this message translates to:
  /// **'Trousers'**
  String get startTrousers;

  /// A garment a new shop starts with.
  ///
  /// In en, this message translates to:
  /// **'Waistcoat'**
  String get startWaistcoat;

  /// A garment a new shop starts with.
  ///
  /// In en, this message translates to:
  /// **'Women\'s suit'**
  String get startWomensSuit;

  /// Under an amount.
  ///
  /// In en, this message translates to:
  /// **'{amount} stays owed.'**
  String staysOwed(String amount);

  /// A heading: how a garment is made, such as with a collar.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get style;

  /// A title and a button.
  ///
  /// In en, this message translates to:
  /// **'Add a style'**
  String get styleAdd;

  /// How a garment is made.
  ///
  /// In en, this message translates to:
  /// **'Back pocket'**
  String get styleBackPocket;

  /// How a garment is made.
  ///
  /// In en, this message translates to:
  /// **'Back strap'**
  String get styleBackStrap;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Ban/Lapel'**
  String get styleBanLapel;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Ban/V neck'**
  String get styleBanVNeck;

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Change the style'**
  String get styleChange;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Collar/Ban'**
  String get styleCollarBan;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Cuff/Open sleeve'**
  String get styleCuffOpenSleeve;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Elastic/Drawstring'**
  String get styleElasticDrawstring;

  /// How a garment is made.
  ///
  /// In en, this message translates to:
  /// **'Front pocket'**
  String get styleFrontPocket;

  /// How a garment is made.
  ///
  /// In en, this message translates to:
  /// **'Front pockets'**
  String get styleFrontPockets;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Full sleeve/Half sleeve'**
  String get styleFullSleeveHalfSleeve;

  /// The label of a field. The slash between the two names stays.
  ///
  /// In en, this message translates to:
  /// **'Style, or a choice such as Collar/Ban'**
  String get styleLabel;

  /// How a garment is made.
  ///
  /// In en, this message translates to:
  /// **'Lining'**
  String get styleLining;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Change the list'**
  String get styleList;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Loose/Fitted'**
  String get styleLooseFitted;

  /// In place of a list of choices.
  ///
  /// In en, this message translates to:
  /// **'No styles are written for {garment}.'**
  String styleNone(String garment);

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Open front/Closed front'**
  String get styleOpenFrontClosedFront;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Pleats/Flat front'**
  String get stylePleatsFlatFront;

  /// How a garment is made.
  ///
  /// In en, this message translates to:
  /// **'Pockets'**
  String get stylePockets;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Round hem/Straight hem'**
  String get styleRoundHemStraightHem;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Round neck/V neck/Ban'**
  String get styleRoundNeckVNeckBan;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'Styles'**
  String get styles;

  /// How a garment is made.
  ///
  /// In en, this message translates to:
  /// **'Side pocket'**
  String get styleSidePocket;

  /// How a garment is made.
  ///
  /// In en, this message translates to:
  /// **'Side pockets'**
  String get styleSidePockets;

  /// How a garment is made.
  ///
  /// In en, this message translates to:
  /// **'Side slits'**
  String get styleSideSlits;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Side vents/Back vent'**
  String get styleSideVentsBackVent;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Single breasted/Double breasted'**
  String get styleSingleBreastedDoubleBreasted;

  /// Under the heading "Styles". The slash between the two names stays.
  ///
  /// In en, this message translates to:
  /// **'Chosen with the measurements. Collar/Ban is a choice of one.'**
  String get stylesText;

  /// How a garment is made: a choice of one. The slash between the names stays.
  ///
  /// In en, this message translates to:
  /// **'Trousers/Shalwar'**
  String get styleTrousersShalwar;

  /// How a garment is made.
  ///
  /// In en, this message translates to:
  /// **'Turn up'**
  String get styleTurnUp;

  /// Above or beside a day: when the order was taken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get taken;

  /// A choice: how a customer was measured.
  ///
  /// In en, this message translates to:
  /// **'On the body'**
  String get takenBody;

  /// The title of a calendar.
  ///
  /// In en, this message translates to:
  /// **'Day it was taken'**
  String get takenDay;

  /// On a paper, after the unit. The last one is a garment the customer brought.
  ///
  /// In en, this message translates to:
  /// **'{from, select, body{taken on the body} other{taken from a garment}}'**
  String takenFrom(String from);

  /// A choice: how a customer was measured.
  ///
  /// In en, this message translates to:
  /// **'From a garment'**
  String get takenGarment;

  /// Above the choices "On the body" and "From a garment they brought".
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get takenHow;

  /// The label of a day: when the order was taken.
  ///
  /// In en, this message translates to:
  /// **'Taken on'**
  String get takenOn;

  /// A choice: how a customer was measured.
  ///
  /// In en, this message translates to:
  /// **'From a garment they brought'**
  String get takenTheirGarment;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get toCollect;

  /// Above or beside a day: when the customer tries the clothes on.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get trial;

  /// The title of a calendar.
  ///
  /// In en, this message translates to:
  /// **'Trial day'**
  String get trialDay;

  /// Shown when the mouse rests on a cross: takes the day of the trial away.
  ///
  /// In en, this message translates to:
  /// **'No trial'**
  String get trialNone;

  /// On an order: the customer tries the clothes on that day.
  ///
  /// In en, this message translates to:
  /// **'Trial {date}'**
  String trialOn(String date);

  /// The label of a day: when the customer tries the clothes on.
  ///
  /// In en, this message translates to:
  /// **'Trial (optional)'**
  String get trialOptional;

  /// On an order: the customer tries the clothes on today.
  ///
  /// In en, this message translates to:
  /// **'Trial today'**
  String get trialToday;

  /// On an order: the customer tries the clothes on tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Trial tomorrow'**
  String get trialTomorrow;

  /// A unit.
  ///
  /// In en, this message translates to:
  /// **'Centimetres'**
  String get unitCm;

  /// Short for centimetres, after a number.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get unitCmShort;

  /// A unit.
  ///
  /// In en, this message translates to:
  /// **'Inches'**
  String get unitInch;

  /// Short for inches, after a number.
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get unitInchShort;

  /// A switch, and a mark on an order.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get urgent;

  /// Under the switch "Urgent".
  ///
  /// In en, this message translates to:
  /// **'Comes first on its day, and is marked on the work slip'**
  String get urgentHelp;

  /// A button, and the title of a paper: for the one who cuts and sews.
  ///
  /// In en, this message translates to:
  /// **'Work slip'**
  String get workSlip;
}

class _TailorTextsDelegate extends LocalizationsDelegate<TailorTexts> {
  const _TailorTextsDelegate();

  @override
  Future<TailorTexts> load(Locale locale) {
    return SynchronousFuture<TailorTexts>(lookupTailorTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_TailorTextsDelegate old) => false;
}

TailorTexts lookupTailorTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return TailorTextsEn();
  }

  throw FlutterError(
    'TailorTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
