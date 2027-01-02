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

  /// Opens the account where this is answered.
  ///
  /// In en, this message translates to:
  /// **'Can I afford it?'**
  String get afford;

  /// No description provided for @affordAdd.
  ///
  /// In en, this message translates to:
  /// **'Add the account'**
  String get affordAdd;

  /// Under "Can I afford it?": the account it opens.
  ///
  /// In en, this message translates to:
  /// **'In {account}'**
  String affordIn(String account);

  /// No description provided for @affordNone.
  ///
  /// In en, this message translates to:
  /// **'This is answered in an account of the type Bills, To-do and Subscriptions. Add one?'**
  String get affordNone;

  /// No description provided for @affordNoneShort.
  ///
  /// In en, this message translates to:
  /// **'Add a Bills, To-do and Subscriptions account to see it'**
  String get affordNoneShort;

  /// No description provided for @affordWhich.
  ///
  /// In en, this message translates to:
  /// **'Choose an account'**
  String get affordWhich;

  /// No description provided for @cashInHand.
  ///
  /// In en, this message translates to:
  /// **'Cash in hand'**
  String get cashInHand;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due in the next 30 days'**
  String get empty;

  /// No description provided for @emptyText.
  ///
  /// In en, this message translates to:
  /// **'What is due in any of your accounts shows here.'**
  String get emptyText;

  /// The value names one or more types of account.
  ///
  /// In en, this message translates to:
  /// **'Left out, because it could not be read: {types}'**
  String failed(String types);

  /// Money that came in today.
  ///
  /// In en, this message translates to:
  /// **'In today'**
  String get inToday;

  /// Above what should have been paid before today.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get late;

  /// Above what is due then, after the next 7 days.
  ///
  /// In en, this message translates to:
  /// **'Next 30 days'**
  String get month;

  /// A notification at the end of the day.
  ///
  /// In en, this message translates to:
  /// **'Nothing was written today'**
  String get noteNone;

  /// A notification at the end of the day.
  ///
  /// In en, this message translates to:
  /// **'Today: in {cashIn}, out {cashOut}'**
  String noteTotals(String cashIn, String cashOut);

  /// A notification at the end of the day, with one such sentence for each currency. The first value is the code of a currency, such as USD.
  ///
  /// In en, this message translates to:
  /// **'Today in {code}: in {cashIn}, out {cashOut}'**
  String noteTotalsIn(String code, String cashIn, String cashOut);

  /// Money that went out today.
  ///
  /// In en, this message translates to:
  /// **'Out today'**
  String get outToday;

  /// Under what is due: in which account, and when.
  ///
  /// In en, this message translates to:
  /// **'{account}, {day}'**
  String row(String account, String day);

  /// What is late is in the first value too.
  ///
  /// In en, this message translates to:
  /// **'To pay in the next 7 days: {pay}. Cash in hand: {cash}. Short by {short}.'**
  String short(String pay, String cash, String short);

  /// Under "short". The money to collect is not counted as cash.
  ///
  /// In en, this message translates to:
  /// **'To collect by then: {amount}'**
  String shortCollect(String amount);

  /// Under "short". The value is the code of a currency, or several.
  ///
  /// In en, this message translates to:
  /// **'Not counted: what is to pay in {codes}, because you have no cash book in it.'**
  String shortOthers(String codes);

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get toCollect;

  /// Beside an amount.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get toPay;

  /// Above what is due then, after today.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get week;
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
