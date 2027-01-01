import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'today_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of TodayTexts
/// returned by `TodayTexts.of(context)`.
///
/// Applications need to include `TodayTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/today_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: TodayTexts.localizationsDelegates,
///   supportedLocales: TodayTexts.supportedLocales,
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
/// be consistent with the languages listed in the TodayTexts.supportedLocales
/// property.
abstract class TodayTexts {
  TodayTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static TodayTexts of(BuildContext context) {
    return Localizations.of<TodayTexts>(context, TodayTexts)!;
  }

  static const LocalizationsDelegate<TodayTexts> delegate = _TodayTextsDelegate();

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

  /// A row that leads to an account of the type Bills, To-do and Subscriptions, where the answer is.
  ///
  /// In en, this message translates to:
  /// **'Can I afford it?'**
  String get afford;

  /// Under "Can I afford it?", when there is no such account. The value is the name of an account type.
  ///
  /// In en, this message translates to:
  /// **'Add an account of {type} to see it'**
  String affordAdd(String type);

  /// Under "Can I afford it?" and above a list of accounts.
  ///
  /// In en, this message translates to:
  /// **'Choose the account to see it in'**
  String get affordChoose;

  /// Under "Can I afford it?". The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'See it in {account}'**
  String affordOpen(String account);

  /// Above the sum of all cash books.
  ///
  /// In en, this message translates to:
  /// **'Cash in hand'**
  String get cash;

  /// Under what is to pay in the next 7 days.
  ///
  /// In en, this message translates to:
  /// **'To collect by then: {amount}'**
  String collectByThen(String amount);

  /// Above what was due before today.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get groupLate;

  /// Above what is due after the next 7 days.
  ///
  /// In en, this message translates to:
  /// **'Next 30 days'**
  String get groupMonth;

  /// Above what is due from tomorrow on.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get groupWeek;

  /// Beside an amount: the Cash In of today.
  ///
  /// In en, this message translates to:
  /// **'In today'**
  String get inToday;

  /// Under what is to pay in the next 7 days. The value is one amount, or several with commas.
  ///
  /// In en, this message translates to:
  /// **'Not counted, as no cash book is in that currency: {amounts} to pay.'**
  String leftOut(String amounts);

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due in the next 30 days'**
  String get none;

  /// No description provided for @noneText.
  ///
  /// In en, this message translates to:
  /// **'What you have to pay or collect shows here, from all your accounts.'**
  String get noneText;

  /// A switch in Settings.
  ///
  /// In en, this message translates to:
  /// **'A note at the end of the day'**
  String get note;

  /// A notification. The first value says the same for another currency: "Today: in Rs 4,200, out Rs 3,100".
  ///
  /// In en, this message translates to:
  /// **'{first}; in {cashIn}, out {cashOut}'**
  String noteMore(String first, String cashIn, String cashOut);

  /// A notification in the evening: no Cash In and no Cash Out.
  ///
  /// In en, this message translates to:
  /// **'Nothing was written today'**
  String get noteNothing;

  /// A notification in the evening, when amounts are hidden.
  ///
  /// In en, this message translates to:
  /// **'Your totals for today are ready'**
  String get noteReady;

  /// Under "A note at the end of the day".
  ///
  /// In en, this message translates to:
  /// **'What came in and went out that day, over all your cash books'**
  String get noteText;

  /// Under "A note at the end of the day", in a browser.
  ///
  /// In en, this message translates to:
  /// **'What came in and went out that day, over all your cash books, while this page is open'**
  String get noteTextWeb;

  /// Beside a time, in Settings.
  ///
  /// In en, this message translates to:
  /// **'Time of the note'**
  String get noteTime;

  /// A notification in the evening: the Cash In and the Cash Out of the day.
  ///
  /// In en, this message translates to:
  /// **'Today: in {cashIn}, out {cashOut}'**
  String noteToday(String cashIn, String cashOut);

  /// Beside an amount: the Cash Out of today.
  ///
  /// In en, this message translates to:
  /// **'Out today'**
  String get outToday;

  /// What is late counts too.
  ///
  /// In en, this message translates to:
  /// **'To pay in the next 7 days: {pay}. Cash in hand: {cash}. Short by {short}.'**
  String short(String pay, String cash, String short);

  /// A row in Settings and the title of what it opens.
  ///
  /// In en, this message translates to:
  /// **'Reminder times'**
  String get times;

  /// Above the times Morning, Midday and Evening.
  ///
  /// In en, this message translates to:
  /// **'On the day itself'**
  String get timesDay;

  /// A time at which reminders come.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get timesEvening;

  /// A time at which reminders come.
  ///
  /// In en, this message translates to:
  /// **'Midday'**
  String get timesMidday;

  /// A time at which reminders come.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get timesMorning;

  /// A time at which reminders come: the day before and the days after.
  ///
  /// In en, this message translates to:
  /// **'Other days'**
  String get timesRest;

  /// Under "Other days".
  ///
  /// In en, this message translates to:
  /// **'The day before, the days it is late, and what is said only once'**
  String get timesRestText;

  /// Under the reminder times.
  ///
  /// In en, this message translates to:
  /// **'A thing to do keeps its own time. One without a time reminds at {time}.'**
  String timesTodo(String time);

  /// Beside the name of a group, such as "Next 7 days".
  ///
  /// In en, this message translates to:
  /// **'To collect {amount}'**
  String toCollect(String amount);

  /// Beside the name of a group, such as "Next 7 days".
  ///
  /// In en, this message translates to:
  /// **'To pay {amount}'**
  String toPay(String amount);

  /// The value is the name of an account type, or several with commas.
  ///
  /// In en, this message translates to:
  /// **'What is due in {types} could not be read, so it is not here.'**
  String unread(String types);
}

class _TodayTextsDelegate extends LocalizationsDelegate<TodayTexts> {
  const _TodayTextsDelegate();

  @override
  Future<TodayTexts> load(Locale locale) {
    return SynchronousFuture<TodayTexts>(lookupTodayTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_TodayTextsDelegate old) => false;
}

TodayTexts lookupTodayTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return TodayTextsEn();
  }

  throw FlutterError(
    'TodayTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
