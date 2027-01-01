import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'pay_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of PayTexts
/// returned by `PayTexts.of(context)`.
///
/// Applications need to include `PayTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/pay_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: PayTexts.localizationsDelegates,
///   supportedLocales: PayTexts.supportedLocales,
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
/// be consistent with the languages listed in the PayTexts.supportedLocales
/// property.
abstract class PayTexts {
  PayTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static PayTexts of(BuildContext context) {
    return Localizations.of<PayTexts>(context, PayTexts)!;
  }

  static const LocalizationsDelegate<PayTexts> delegate = _PayTextsDelegate();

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

  /// No description provided for @changeOwner.
  ///
  /// In en, this message translates to:
  /// **'Only the owner of this account can change this.'**
  String get changeOwner;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Your payment code'**
  String get code;

  /// No description provided for @codeCheck.
  ///
  /// In en, this message translates to:
  /// **'Scan this code once with your own bank\'s app, and see that it shows your own name. Do not rely on it before that.'**
  String get codeCheck;

  /// No description provided for @codeFrom.
  ///
  /// In en, this message translates to:
  /// **'Your bank or wallet gives you a code to be paid with. Show it on another phone, or take the printed card, and scan it here. Cash Flow keeps the text of the code and draws it again. It never keeps the picture.'**
  String get codeFrom;

  /// No description provided for @codeNoCamera.
  ///
  /// In en, this message translates to:
  /// **'No camera could be opened. Close this, and paste the text of the code instead.'**
  String get codeNoCamera;

  /// No description provided for @codeOnPapers.
  ///
  /// In en, this message translates to:
  /// **'It is printed beside your details. A message cannot hold a code.'**
  String get codeOnPapers;

  /// No description provided for @codeOnScreen.
  ///
  /// In en, this message translates to:
  /// **'This account has no papers to print it on, so show it from this page.'**
  String get codeOnScreen;

  /// No description provided for @codePaste.
  ///
  /// In en, this message translates to:
  /// **'Paste its text'**
  String get codePaste;

  /// No description provided for @codePasteText.
  ///
  /// In en, this message translates to:
  /// **'Paste the whole text of the code. Not one letter or space may be missing.'**
  String get codePasteText;

  /// No description provided for @codeRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove the code'**
  String get codeRemove;

  /// No description provided for @codeScan.
  ///
  /// In en, this message translates to:
  /// **'Scan my code'**
  String get codeScan;

  /// No description provided for @codeScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan another'**
  String get codeScanAgain;

  /// No description provided for @codeScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at your own payment code.'**
  String get codeScanHint;

  /// No description provided for @codeTooLong.
  ///
  /// In en, this message translates to:
  /// **'This code is too long to be kept here.'**
  String get codeTooLong;

  /// No description provided for @codeUse.
  ///
  /// In en, this message translates to:
  /// **'Use this code'**
  String get codeUse;

  /// No description provided for @codeWarning.
  ///
  /// In en, this message translates to:
  /// **'Show this code only to be paid. Scanning someone else\'s code pays money out. It never brings money in.'**
  String get codeWarning;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get details;

  /// No description provided for @detailsHint.
  ///
  /// In en, this message translates to:
  /// **'Bank, name on the account, account number or IBAN\nWallet and its number'**
  String get detailsHint;

  /// No description provided for @detailsLatin.
  ///
  /// In en, this message translates to:
  /// **'Receipts and invoices can only print Latin letters, such as A to Z. Write these details in Latin letters, or customers cannot read them there.'**
  String get detailsLatin;

  /// Under the box for the bank or wallet details. The value is 6
  ///
  /// In en, this message translates to:
  /// **'At most {count} lines. Nobody checks them, so read each number twice.'**
  String detailsLines(int count);

  /// Under the box for the bank or wallet details, when there are more. The value is 6
  ///
  /// In en, this message translates to:
  /// **'Use at most {count} lines.'**
  String detailsTooMany(int count);

  /// No description provided for @goesMessages.
  ///
  /// In en, this message translates to:
  /// **'These lines go at the end of your reminders.'**
  String get goesMessages;

  /// No description provided for @goesPapers.
  ///
  /// In en, this message translates to:
  /// **'These lines go at the end of your reminders, and on papers that still have something to pay.'**
  String get goesPapers;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow only prints these details. It never moves money.'**
  String get never;

  /// No description provided for @nothingYet.
  ///
  /// In en, this message translates to:
  /// **'The owner of this account has not written here how to pay.'**
  String get nothingYet;
}

class _PayTextsDelegate extends LocalizationsDelegate<PayTexts> {
  const _PayTextsDelegate();

  @override
  Future<PayTexts> load(Locale locale) {
    return SynchronousFuture<PayTexts>(lookupPayTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_PayTextsDelegate old) => false;
}

PayTexts lookupPayTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return PayTextsEn();
  }

  throw FlutterError(
    'PayTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
