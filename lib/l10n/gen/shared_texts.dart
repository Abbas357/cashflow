import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'shared_texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of SharedTexts
/// returned by `SharedTexts.of(context)`.
///
/// Applications need to include `SharedTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/shared_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: SharedTexts.localizationsDelegates,
///   supportedLocales: SharedTexts.supportedLocales,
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
/// be consistent with the languages listed in the SharedTexts.supportedLocales
/// property.
abstract class SharedTexts {
  SharedTexts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static SharedTexts of(BuildContext context) {
    return Localizations.of<SharedTexts>(context, SharedTexts)!;
  }

  static const LocalizationsDelegate<SharedTexts> delegate = _SharedTextsDelegate();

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

  /// A button: says yes to an invitation.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// One of the person's books.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountAddOne.
  ///
  /// In en, this message translates to:
  /// **'Add an account'**
  String get accountAddOne;

  /// No description provided for @accountDeletePlain.
  ///
  /// In en, this message translates to:
  /// **'The account will be removed.'**
  String get accountDeletePlain;

  /// No description provided for @accountDeleteShared.
  ///
  /// In en, this message translates to:
  /// **'The account will be removed, also for the people it is shared with.'**
  String get accountDeleteShared;

  /// No description provided for @accountDeleteText.
  ///
  /// In en, this message translates to:
  /// **'The account and all of its entries will be removed.'**
  String get accountDeleteText;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Delete this account'**
  String get accountDeleteThis;

  /// The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String accountDeleteTitle(String name);

  /// In the list of accounts: how many lines a cash book has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} entries}}'**
  String accountEntries(int count);

  /// The name of the first cash book, which the app makes by itself.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get accountFirstName;

  /// The value is a sentence such as "Nothing was saved."
  ///
  /// In en, this message translates to:
  /// **'This account is no longer here. {outcome}'**
  String accountGone(String outcome);

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountName;

  /// No description provided for @accountNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give the account a name'**
  String get accountNameMissing;

  /// No description provided for @accountNew.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get accountNew;

  /// No description provided for @accountNewText.
  ///
  /// In en, this message translates to:
  /// **'Select which type of account you want to open.'**
  String get accountNewText;

  /// No description provided for @accountNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No accounts match.'**
  String get accountNoMatch;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Open another account'**
  String get accountOpenAnother;

  /// On the account that is on the screen now.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get accountOpenNow;

  /// Shown when the mouse rests on the open account.
  ///
  /// In en, this message translates to:
  /// **'{account}\n{type}'**
  String accountPillHint(String account, String type);

  /// Shown when the mouse rests on the open account, which this person may only look at.
  ///
  /// In en, this message translates to:
  /// **'{account}\n{type}, view only'**
  String accountPillHintViewOnly(String account, String type);

  /// No description provided for @accountRename.
  ///
  /// In en, this message translates to:
  /// **'Rename account'**
  String get accountRename;

  /// The title of a printed report. The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'{account} report'**
  String accountReport(String account);

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts;

  /// No description provided for @accountsAll.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get accountsAll;

  /// No description provided for @accountSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search accounts'**
  String get accountSearchHint;

  /// No description provided for @accountsReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder. Share an account by email or QR code to let others follow it.'**
  String get accountsReorder;

  /// No description provided for @accountSummary.
  ///
  /// In en, this message translates to:
  /// **'Account summary'**
  String get accountSummary;

  /// No description provided for @accountSwitchOrAdd.
  ///
  /// In en, this message translates to:
  /// **'Switch or add account'**
  String get accountSwitchOrAdd;

  /// No description provided for @accountThis.
  ///
  /// In en, this message translates to:
  /// **'This account'**
  String get accountThis;

  /// No description provided for @accountTypeHintMouse.
  ///
  /// In en, this message translates to:
  /// **'Point at a type to read what it is for.'**
  String get accountTypeHintMouse;

  /// No description provided for @accountTypeHintTouch.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold a type to read what it is for.'**
  String get accountTypeHintTouch;

  /// The value is a type of account, such as "Shop".
  ///
  /// In en, this message translates to:
  /// **'{type}, coming soon'**
  String accountTypeSoon(String type);

  /// The value is a type of account, such as "Shop".
  ///
  /// In en, this message translates to:
  /// **'{type} is coming soon, in a later update of Cash Flow.'**
  String accountTypeSoonText(String type);

  /// The value is a sentence such as "Nothing was saved."
  ///
  /// In en, this message translates to:
  /// **'You can only view this account now. {outcome}'**
  String accountViewOnlyNow(String outcome);

  /// The page with every change to the cash book.
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get activityLog;

  /// No description provided for @activityNone.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get activityNone;

  /// No description provided for @activityNoneText.
  ///
  /// In en, this message translates to:
  /// **'Adds, edits and deletes will be listed here.'**
  String get activityNoneText;

  /// No description provided for @adChoices.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get adChoices;

  /// No description provided for @adChoicesText.
  ///
  /// In en, this message translates to:
  /// **'Change what you agreed to for ads'**
  String get adChoicesText;

  /// A button: makes one more.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccount;

  /// The label of a field: where a person or a shop is.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// A choice beside Cash In and Cash Out: both.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @allTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get allTime;

  /// A field, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @amountAboveZero.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero'**
  String get amountAboveZero;

  /// In place of an action: nothing was saved.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get amountAboveZeroStop;

  /// A button: the amount that is usual for this note.
  ///
  /// In en, this message translates to:
  /// **'{amount}, as usual'**
  String amountAsUsual(String amount);

  /// Two amounts. On a report: what it was filtered by.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String amountBetween(String from, String to);

  /// The label of a field: the smallest amount.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get amountFrom;

  /// What is still to be paid of a sum.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String amountLeft(String amount);

  /// Under the field "To", when it is smaller than the field "From".
  ///
  /// In en, this message translates to:
  /// **'Less than From'**
  String get amountLessThanFrom;

  /// On a report: what it was filtered by.
  ///
  /// In en, this message translates to:
  /// **'{amount} or less'**
  String amountOrLess(String amount);

  /// On a report: what it was filtered by.
  ///
  /// In en, this message translates to:
  /// **'{amount} or more'**
  String amountOrMore(String amount);

  /// No description provided for @amountRange.
  ///
  /// In en, this message translates to:
  /// **'Amount range'**
  String get amountRange;

  /// A button: shows the entries in the range.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get amountRangeShow;

  /// No description provided for @amountRangeText.
  ///
  /// In en, this message translates to:
  /// **'Shows only the entries in this range. Either one can stay empty.'**
  String get amountRangeText;

  /// No description provided for @amountsHidden.
  ///
  /// In en, this message translates to:
  /// **'Amounts are hidden'**
  String get amountsHidden;

  /// Under "Amounts are hidden".
  ///
  /// In en, this message translates to:
  /// **'This page shows them.'**
  String get amountsHiddenText;

  /// No description provided for @amountsHide.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get amountsHide;

  /// No description provided for @amountsHideText.
  ///
  /// In en, this message translates to:
  /// **'Dots in place of the amounts on the first screen of every account. The eye at the top does the same. Reports and papers still show them.'**
  String get amountsHideText;

  /// No description provided for @amountsShow.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get amountsShow;

  /// The label of a field: the largest amount.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get amountTo;

  /// No description provided for @amountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This amount is too large'**
  String get amountTooLarge;

  /// A heading: how the app looks.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// Money from earlier months that has not come in.
  ///
  /// In en, this message translates to:
  /// **'Arrears'**
  String get arrears;

  /// Money from earlier months that has not come in.
  ///
  /// In en, this message translates to:
  /// **'Arrears today'**
  String get arrearsToday;

  /// Under the title of a report: the day it shows.
  ///
  /// In en, this message translates to:
  /// **'As of {date}'**
  String asOf(String date);

  /// A button: to the page before.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @backupAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get backupAndRestore;

  /// No description provided for @backupAndroid.
  ///
  /// In en, this message translates to:
  /// **'If backup is on in this phone\'s settings, Android also keeps a copy in your Google account.'**
  String get backupAndroid;

  /// Why a backup was made.
  ///
  /// In en, this message translates to:
  /// **'Before a restore'**
  String get backupBeforeRestore;

  /// Why a backup was made.
  ///
  /// In en, this message translates to:
  /// **'Before an update'**
  String get backupBeforeUpdate;

  /// Why a backup was made: the app makes one a day.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get backupDaily;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get backupExport;

  /// The value is the reason, in the words of the phone.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {error}'**
  String backupFailed(String error);

  /// The subject of an email with the backup in it.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow backup'**
  String get backupFileSubject;

  /// No description provided for @backupFileText.
  ///
  /// In en, this message translates to:
  /// **'Save every account, entry, change history and your settings to a single file. Keep it on a USB drive, email it to yourself, or move it to a new phone. Anyone who has this file can read your books.'**
  String get backupFileText;

  /// No description provided for @backupLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get backupLast;

  /// No description provided for @backupNotShared.
  ///
  /// In en, this message translates to:
  /// **'Files cannot be shared from here, so it was saved. Keep it somewhere safe.'**
  String get backupNotShared;

  /// No description provided for @backupOut.
  ///
  /// In en, this message translates to:
  /// **'Sent or saved outside the app'**
  String get backupOut;

  /// No description provided for @backupsAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups'**
  String get backupsAutomatic;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// A button: opens the choice of where to send it.
  ///
  /// In en, this message translates to:
  /// **'Send a backup'**
  String get backupSend;

  /// No description provided for @backupSendMyself.
  ///
  /// In en, this message translates to:
  /// **'Send a backup to myself'**
  String get backupSendMyself;

  /// Under the list of backups the app makes by itself.
  ///
  /// In en, this message translates to:
  /// **'{device, select, browser{These copies are in this browser. They bring back a wrong restore, a bad update or a deleted account. When the browser clears its data they go too: that needs a copy kept outside it.} computer{These copies are on this computer. They bring back a wrong restore, a bad update or a deleted account. A lost, broken or reset computer needs a copy that left it.} other{These copies are on this phone. They bring back a wrong restore, a bad update or a deleted account. A lost, broken or reset phone needs a copy that left it.}}'**
  String backupsKeptHere(String device);

  /// No description provided for @backupsNone.
  ///
  /// In en, this message translates to:
  /// **'None yet. The app makes one a day by itself, when you open it and something has changed.'**
  String get backupsNone;

  /// A warning: nothing is saved online, and the last backup is old.
  ///
  /// In en, this message translates to:
  /// **'{device, select, browser{Your books are only in this browser. If its data is cleared, they are gone. Sign in with Google, or send a backup to yourself.} computer{Your books are only on this computer. If it is lost, broken or reset, they are gone. Sign in with Google, or send a backup to yourself.} other{Your books are only on this phone. If it is lost, broken or reset, they are gone. Sign in with Google, or send a backup to yourself.}}'**
  String backupWarning(String device);

  /// What came in less what went out.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// Kept nowhere else, so they are lost with it.
  ///
  /// In en, this message translates to:
  /// **'{device, select, browser{Your books are only in this browser.} computer{Your books are only on this computer.} other{Your books are only on this phone.}}'**
  String booksOnlyHere(String device);

  /// Under the loading bar when the start is slow.
  ///
  /// In en, this message translates to:
  /// **'Loading accounts'**
  String get bootAccounts;

  /// Under the loading bar when the start is slow.
  ///
  /// In en, this message translates to:
  /// **'Opening your books'**
  String get bootBooks;

  /// Under the loading bar when the start is slow.
  ///
  /// In en, this message translates to:
  /// **'Preparing dates'**
  String get bootDates;

  /// No description provided for @bootFailed.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow could not start'**
  String get bootFailed;

  /// No description provided for @bootFailedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading accounts.'**
  String get bootFailedAccounts;

  /// No description provided for @bootFailedBooks.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while opening your books.'**
  String get bootFailedBooks;

  /// No description provided for @bootFailedDates.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while preparing dates.'**
  String get bootFailedDates;

  /// No description provided for @bootFailedSettings.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while reading settings.'**
  String get bootFailedSettings;

  /// No description provided for @bootFailedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while checking sign-in.'**
  String get bootFailedSignIn;

  /// No description provided for @bootFailedStarting.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while starting.'**
  String get bootFailedStarting;

  /// Read out by a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Loading Cash Flow'**
  String get bootLoading;

  /// Under the loading bar when the start is slow.
  ///
  /// In en, this message translates to:
  /// **'Reading settings'**
  String get bootSettings;

  /// Under the loading bar when the start is slow.
  ///
  /// In en, this message translates to:
  /// **'Checking sign-in'**
  String get bootSignIn;

  /// Under the loading bar when the start is slow. The value is one of the five steps, such as "Opening your books".
  ///
  /// In en, this message translates to:
  /// **'{step}…'**
  String bootWaiting(String step);

  /// A heading above a table with a line for each person.
  ///
  /// In en, this message translates to:
  /// **'By person'**
  String get byPerson;

  /// On a line of the history, after its date: who wrote it.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String byWho(String name);

  /// No description provided for @calculator.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get calculator;

  /// On the picture of the camera.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a barcode.'**
  String get cameraHint;

  /// No description provided for @cameraNone.
  ///
  /// In en, this message translates to:
  /// **'No camera could be opened. Type the code in the search box instead, or use a barcode scanner plugged into this computer.'**
  String get cameraNone;

  /// A title above the picture of the camera.
  ///
  /// In en, this message translates to:
  /// **'Scan barcodes'**
  String get cameraTitle;

  /// Shown when the mouse rests on a button: the light of the phone.
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get cameraTorch;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cashBookAlsoIn.
  ///
  /// In en, this message translates to:
  /// **'Also record as Cash In'**
  String get cashBookAlsoIn;

  /// No description provided for @cashBookAlsoOut.
  ///
  /// In en, this message translates to:
  /// **'Also record as Cash Out'**
  String get cashBookAlsoOut;

  /// No description provided for @cashBookAlsoText.
  ///
  /// In en, this message translates to:
  /// **'An ordinary line in a cash book. Taking it back here takes the line away too.'**
  String get cashBookAlsoText;

  /// The value is a sentence such as "Nothing was saved."
  ///
  /// In en, this message translates to:
  /// **'This cash book is no longer here. {outcome}'**
  String cashBookGone(String outcome);

  /// The label of a choice between cash books.
  ///
  /// In en, this message translates to:
  /// **'In the cash book'**
  String get cashBookIn;

  /// Under a payment that was also written in a cash book.
  ///
  /// In en, this message translates to:
  /// **'{side, select, in{Also a Cash In line in {book}.} other{Also a Cash Out line in {book}.}}'**
  String cashBookLine(String side, String book);

  /// Under a payment that was also written in a cash book, and deleted there.
  ///
  /// In en, this message translates to:
  /// **'{side, select, in{Its Cash In line was deleted in {book}.} other{Its Cash Out line was deleted in {book}.}}'**
  String cashBookLineGone(String side, String book);

  /// After the question whether to delete a tenant or a member with all their payments.
  ///
  /// In en, this message translates to:
  /// **'Lines already recorded in a cash book stay there.'**
  String get cashBookLinesStay;

  /// After the question whether to delete a payment, when its line is in a cash book the person can only view.
  ///
  /// In en, this message translates to:
  /// **'{side, select, in{Its Cash In line in {book} stays: you cannot change that cash book.} other{Its Cash Out line in {book} stays: you cannot change that cash book.}}'**
  String cashBookLineStays(String side, String book);

  /// After the question whether to delete a payment: the line it wrote in a cash book is deleted with it.
  ///
  /// In en, this message translates to:
  /// **'{side, select, in{Its Cash In line in {book} goes too.} other{Its Cash Out line in {book} goes too.}}'**
  String cashBookLineTaken(String side, String book);

  /// No description provided for @cashBookOtherCurrency.
  ///
  /// In en, this message translates to:
  /// **'Your cash books are in another currency than this account.'**
  String get cashBookOtherCurrency;

  /// Under a payment in a list, after its date: the cash book it was written in too.
  ///
  /// In en, this message translates to:
  /// **'in {book}'**
  String cashBookRow(String book);

  /// Under a payment in a list, after its date: its line was deleted in the cash book.
  ///
  /// In en, this message translates to:
  /// **'deleted in {book}'**
  String cashBookRowGone(String book);

  /// The value is a sentence such as "Nothing was saved."
  ///
  /// In en, this message translates to:
  /// **'You can only view this cash book now. {outcome}'**
  String cashBookViewOnlyNow(String outcome);

  /// Money that comes in. The big green button.
  ///
  /// In en, this message translates to:
  /// **'Cash In'**
  String get cashIn;

  /// Money that goes out. The big red button.
  ///
  /// In en, this message translates to:
  /// **'Cash Out'**
  String get cashOut;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @categoriesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit the list'**
  String get categoriesEdit;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// The category that was chosen for the same note before.
  ///
  /// In en, this message translates to:
  /// **'{category}, as last time'**
  String categoryAsLastTime(String category);

  /// A category every cash book starts with.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get categoryBills;

  /// A category every cash book starts with.
  ///
  /// In en, this message translates to:
  /// **'Charity'**
  String get categoryCharity;

  /// No description provided for @categoryClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the category'**
  String get categoryClear;

  /// A category every cash book starts with.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get categoryClothes;

  /// No description provided for @categoryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get categoryEdit;

  /// A category every cash book starts with.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get categoryFamily;

  /// A category every cash book starts with.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryFood;

  /// A category every cash book starts with.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// No description provided for @categoryNew.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoryNew;

  /// No description provided for @categoryNone.
  ///
  /// In en, this message translates to:
  /// **'There is no category in this account yet.'**
  String get categoryNone;

  /// No description provided for @categoryOptional.
  ///
  /// In en, this message translates to:
  /// **'Category (optional)'**
  String get categoryOptional;

  /// A category every cash book starts with.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// A category every cash book starts with.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get categoryPhone;

  /// Read aloud: a picture to choose for a category. The value is a fixed word.
  ///
  /// In en, this message translates to:
  /// **'{icon, select, tag{tag picture} food{food picture} groceries{groceries picture} tea{tea picture} transport{transport picture} car{car picture} fuel{fuel picture} travel{travel picture} bills{bills picture} electricity{electricity picture} water{water picture} internet{internet picture} phone{phone picture} home{home picture} repair{repair picture} health{health picture} school{school picture} clothes{clothes picture} shopping{shopping picture} hair{hair picture} family{family picture} child{child picture} charity{charity picture} gift{gift picture} work{work picture} savings{savings picture} farm{farm picture} animals{animals picture} sport{sport picture} film{film picture} other{other picture} other{{icon} picture}}'**
  String categoryPicture(String icon);

  /// No description provided for @categoryRemoveText.
  ///
  /// In en, this message translates to:
  /// **'Its entries stay, with no category.'**
  String get categoryRemoveText;

  /// The value is the name of a category.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String categoryRemoveTitle(String name);

  /// A category every cash book starts with.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get categoryRent;

  /// A category every cash book starts with.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get categorySchool;

  /// A category every cash book starts with.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get categoryTransport;

  /// The value is the name of a category.
  ///
  /// In en, this message translates to:
  /// **'There is already a {name}'**
  String categoryTwice(String name);

  /// A category every cash book starts with.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get categoryWork;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// What another person did in a shared cash book.
  ///
  /// In en, this message translates to:
  /// **'{name} added Cash In {amount}'**
  String changeAddedIn(String name, String amount);

  /// What another person did in a shared cash book.
  ///
  /// In en, this message translates to:
  /// **'{name} added Cash Out {amount}'**
  String changeAddedOut(String name, String amount);

  /// What was done to an entry, by whom and when.
  ///
  /// In en, this message translates to:
  /// **'{action, select, added{Added by {name}  ·  {date}} edited{Edited by {name}  ·  {date}} other{Deleted by {name}  ·  {date}}}'**
  String changeBy(String action, String name, String date);

  /// What another person did in a shared cash book.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted Cash In {amount}'**
  String changeDeletedIn(String name, String amount);

  /// What another person did in a shared cash book.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted Cash Out {amount}'**
  String changeDeletedOut(String name, String amount);

  /// What another person did in a shared cash book.
  ///
  /// In en, this message translates to:
  /// **'{name} edited Cash In {amount}'**
  String changeEditedIn(String name, String amount);

  /// What another person did in a shared cash book. The values are the amount now and the one before.
  ///
  /// In en, this message translates to:
  /// **'{name} edited Cash In {amount} (was {before})'**
  String changeEditedInWas(String name, String amount, String before);

  /// What another person did in a shared cash book.
  ///
  /// In en, this message translates to:
  /// **'{name} edited Cash Out {amount}'**
  String changeEditedOut(String name, String amount);

  /// What another person did in a shared cash book. The values are the amount now and the one before.
  ///
  /// In en, this message translates to:
  /// **'{name} edited Cash Out {amount} (was {before})'**
  String changeEditedOutWas(String name, String amount, String before);

  /// A notification about a shared account. The value people is one name or a list of names.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{people} made {count} changes}}'**
  String changesMany(String people, int count);

  /// No description provided for @changesNotify.
  ///
  /// In en, this message translates to:
  /// **'Changes in shared accounts'**
  String get changesNotify;

  /// No description provided for @changesNotifyText.
  ///
  /// In en, this message translates to:
  /// **'When someone you share with adds, edits or deletes an entry, or finishes a thing to do'**
  String get changesNotifyText;

  /// No description provided for @changeToIn.
  ///
  /// In en, this message translates to:
  /// **'Change to Cash In'**
  String get changeToIn;

  /// No description provided for @changeToOut.
  ///
  /// In en, this message translates to:
  /// **'Change to Cash Out'**
  String get changeToOut;

  /// A kind of notification, in the settings of the phone.
  ///
  /// In en, this message translates to:
  /// **'Changes by others'**
  String get channelChanges;

  /// A kind of notification, in the settings of the phone.
  ///
  /// In en, this message translates to:
  /// **'When someone you share an account with adds, edits or deletes an entry.'**
  String get channelChangesText;

  /// A kind of notification, in the settings of the phone.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get channelReminders;

  /// A kind of notification, in the settings of the phone.
  ///
  /// In en, this message translates to:
  /// **'When money is due, and while it is overdue.'**
  String get channelRemindersText;

  /// On a chart: the day an instalment was due.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String chartDue(String date);

  /// No description provided for @chartExpectedNow.
  ///
  /// In en, this message translates to:
  /// **'Expected now'**
  String get chartExpectedNow;

  /// On a chart: money that came in.
  ///
  /// In en, this message translates to:
  /// **'In  {amount}'**
  String chartIn(String amount);

  /// No description provided for @chartNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries in these months yet'**
  String get chartNoEntries;

  /// No description provided for @chartNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved in these months'**
  String get chartNothingSaved;

  /// On a chart: money that went out.
  ///
  /// In en, this message translates to:
  /// **'Out  {amount}'**
  String chartOut(String amount);

  /// On a chart: how fast to save to reach the target on its day.
  ///
  /// In en, this message translates to:
  /// **'Pace to the date'**
  String get chartPace;

  /// On a chart: money that was saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get chartSaved;

  /// On a chart: the amount to reach.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get chartTarget;

  /// Shown on the cross that takes one filter away.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clock24.
  ///
  /// In en, this message translates to:
  /// **'24 hour clock'**
  String get clock24;

  /// A button that closes what is open.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cloudHistory.
  ///
  /// In en, this message translates to:
  /// **'Every change is kept with the value it replaced.'**
  String get cloudHistory;

  /// No description provided for @cloudOffDevices.
  ///
  /// In en, this message translates to:
  /// **'Then sign in on another phone or the web and the same books appear.'**
  String get cloudOffDevices;

  /// No description provided for @cloudOffKept.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to save your books online, so they are not lost if this phone is lost, broken or replaced.'**
  String get cloudOffKept;

  /// No description provided for @cloudOffline.
  ///
  /// In en, this message translates to:
  /// **'Keeps working offline. Changes are saved here first and go online when there is internet.'**
  String get cloudOffline;

  /// No description provided for @cloudOfflineNow.
  ///
  /// In en, this message translates to:
  /// **'Offline right now.'**
  String get cloudOfflineNow;

  /// Changes to the books that are not saved online yet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Offline: 1 change waits on this device.} other{Offline: {count} changes wait on this device.}}'**
  String cloudOfflineWaiting(int count);

  /// No description provided for @cloudOnDevices.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the same Google account on another phone or the web and the same books appear.'**
  String get cloudOnDevices;

  /// No description provided for @cloudOnKept.
  ///
  /// In en, this message translates to:
  /// **'Your books are saved online, so they are not lost if this phone is lost, broken or replaced.'**
  String get cloudOnKept;

  /// No description provided for @cloudPaused.
  ///
  /// In en, this message translates to:
  /// **'Sync paused; it tries again on the next change.'**
  String get cloudPaused;

  /// No description provided for @cloudSaved.
  ///
  /// In en, this message translates to:
  /// **'Everything is saved online.'**
  String get cloudSaved;

  /// The name or email address of the person, and a whole sentence such as "Everything is saved online."
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}. {status}'**
  String cloudSignedIn(String name, String status);

  /// No description provided for @cloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync'**
  String get cloudSync;

  /// No description provided for @cloudSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing now.'**
  String get cloudSyncing;

  /// Changes to the books that are not saved online yet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change to upload.} other{{count} changes to upload.}}'**
  String cloudToSend(int count);

  /// Money that came in.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collected;

  /// The value is a year or a span of months.
  ///
  /// In en, this message translates to:
  /// **'Nothing was owed in {period}.'**
  String collectionNone(String period);

  /// The label of a row of colours.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colour;

  /// Between the parts of a list of facts, with its space.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get comma;

  /// A short amount on a chart: a thousand million.
  ///
  /// In en, this message translates to:
  /// **'{number}B'**
  String compactBillion(String number);

  /// A short amount on a chart: ten million.
  ///
  /// In en, this message translates to:
  /// **'{number}Cr'**
  String compactCrore(String number);

  /// A short amount on a chart: a hundred thousand.
  ///
  /// In en, this message translates to:
  /// **'{number}L'**
  String compactLakh(String number);

  /// A short amount on a chart: a million.
  ///
  /// In en, this message translates to:
  /// **'{number}M'**
  String compactMillion(String number);

  /// A short amount on a chart: a thousand.
  ///
  /// In en, this message translates to:
  /// **'{number}K'**
  String compactThousand(String number);

  /// No description provided for @contactPick.
  ///
  /// In en, this message translates to:
  /// **'Pick from contacts'**
  String get contactPick;

  /// No description provided for @contactPickEmail.
  ///
  /// In en, this message translates to:
  /// **'Pick an email from contacts'**
  String get contactPickEmail;

  /// Google's own words for its sign in button.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @copyDetails.
  ///
  /// In en, this message translates to:
  /// **'Copy details'**
  String get copyDetails;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @countrySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Type to search by country'**
  String get countrySearchHint;

  /// A button: makes the new account.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @csvSaved.
  ///
  /// In en, this message translates to:
  /// **'CSV saved'**
  String get csvSaved;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// The currency is a code such as PKR.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{currency}, 1 account} other{{currency}, {count} accounts}}'**
  String currencyAccounts(String currency, int count);

  /// Said after a change. The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'{account} shows the currency of each device'**
  String currencyNowDevice(String account);

  /// Said after a change. The name of an account, and the code of a currency such as PKR.
  ///
  /// In en, this message translates to:
  /// **'{account} is in {code} now'**
  String currencyNowOwn(String account, String code);

  /// A title. The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'Currency of {account}'**
  String currencyOf(String account);

  /// No description provided for @currencyOnlySymbol.
  ///
  /// In en, this message translates to:
  /// **'Only the symbol changes. No amount is converted: 500 stays 500.'**
  String get currencyOnlySymbol;

  /// A choice: this account has a currency of its own.
  ///
  /// In en, this message translates to:
  /// **'Its own currency'**
  String get currencyOwn;

  /// No description provided for @currencyOwnText.
  ///
  /// In en, this message translates to:
  /// **'The same for everyone who opens this account.'**
  String get currencyOwnText;

  /// A choice: this account shows the currency of each device.
  ///
  /// In en, this message translates to:
  /// **'Same as this device'**
  String get currencySameAsDevice;

  /// A choice: this account shows the currency of each device. The value is the currency of this one, such as "Pakistani Rupee, Rs".
  ///
  /// In en, this message translates to:
  /// **'Same as this device ({currency})'**
  String currencySameAsDeviceNow(String currency);

  /// No description provided for @currencySameAsDeviceText.
  ///
  /// In en, this message translates to:
  /// **'Each person sees the currency of their own Settings.'**
  String get currencySameAsDeviceText;

  /// No description provided for @currencySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Type to search by name or code'**
  String get currencySearchHint;

  /// No description provided for @currencySymbol.
  ///
  /// In en, this message translates to:
  /// **'Currency symbol'**
  String get currencySymbol;

  /// No description provided for @currencySymbolAfter.
  ///
  /// In en, this message translates to:
  /// **'After the amount'**
  String get currencySymbolAfter;

  /// No description provided for @currencySymbolBefore.
  ///
  /// In en, this message translates to:
  /// **'Before the amount'**
  String get currencySymbolBefore;

  /// No description provided for @currencySymbolShown.
  ///
  /// In en, this message translates to:
  /// **'Symbol shown'**
  String get currencySymbolShown;

  /// A setting: whether the symbol of the currency stands before or after the amount.
  ///
  /// In en, this message translates to:
  /// **'Symbol'**
  String get currencySymbolSide;

  /// No description provided for @currencySymbolText.
  ///
  /// In en, this message translates to:
  /// **'For example Rs, PKR, \$, €. Leave empty for none.'**
  String get currencySymbolText;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// A field, and the head of a column.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @datePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get datePick;

  /// No description provided for @dateRangeClear.
  ///
  /// In en, this message translates to:
  /// **'Clear range'**
  String get dateRangeClear;

  /// No description provided for @dateRangePick.
  ///
  /// In en, this message translates to:
  /// **'Select date range'**
  String get dateRangePick;

  /// A heading: the period of a report.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get dates;

  /// Under a date that has to be in the future.
  ///
  /// In en, this message translates to:
  /// **'Pick a day after today'**
  String get dayAfterToday;

  /// Such as "today, 09:15 am".
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}'**
  String dayAndTime(String day, String time);

  /// No description provided for @dayNext.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get dayNext;

  /// No description provided for @dayNote.
  ///
  /// In en, this message translates to:
  /// **'A note at the end of the day'**
  String get dayNote;

  /// A notification. It says no amount, because amounts are hidden or the app is locked.
  ///
  /// In en, this message translates to:
  /// **'Your totals for today are ready'**
  String get dayNotePlain;

  /// No description provided for @dayNoteText.
  ///
  /// In en, this message translates to:
  /// **'What came in and went out today, in all your cash books'**
  String get dayNoteText;

  /// In Settings, in a browser.
  ///
  /// In en, this message translates to:
  /// **'What came in and went out today, in all your cash books. Here it comes only while this page is open.'**
  String get dayNoteTextBrowser;

  /// No description provided for @dayPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get dayPrevious;

  /// A day that has passed.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day ago} other{{days} days ago}}'**
  String daysAgo(int days);

  /// No description provided for @debtTell.
  ///
  /// In en, this message translates to:
  /// **'Tell the other person'**
  String get debtTell;

  /// No description provided for @debtTellText.
  ///
  /// In en, this message translates to:
  /// **'When a debt is recorded with the email of a Cash Flow user, they get a notification of it and of its due date'**
  String get debtTellText;

  /// No description provided for @decimalsShow.
  ///
  /// In en, this message translates to:
  /// **'Always show decimals'**
  String get decimalsShow;

  /// A button: says no to an invitation.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBackup.
  ///
  /// In en, this message translates to:
  /// **'Save a backup first'**
  String get deleteAccountBackup;

  /// No description provided for @deleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account permanently'**
  String get deleteAccountButton;

  /// The value is the word DELETE.
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String deleteAccountConfirm(String word);

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account and data have been deleted'**
  String get deleteAccountDone;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete your account, and nothing was removed. Check the connection and try again.'**
  String get deleteAccountFailed;

  /// No description provided for @deleteAccountNotHere.
  ///
  /// In en, this message translates to:
  /// **'Sign in on the web or the Android app'**
  String get deleteAccountNotHere;

  /// No description provided for @deleteAccountNotHereText.
  ///
  /// In en, this message translates to:
  /// **'Accounts are deleted after signing in with Google, which this version of Cash Flow cannot do. Its books stay on this device: Settings, Delete all data erases them.'**
  String get deleteAccountNotHereText;

  /// No description provided for @deleteAccountOthers.
  ///
  /// In en, this message translates to:
  /// **'People you share with lose access'**
  String get deleteAccountOthers;

  /// The value is a list of names of accounts.
  ///
  /// In en, this message translates to:
  /// **'These accounts are deleted for everyone in them: {accounts}.'**
  String deleteAccountOthersText(String accounts);

  /// No description provided for @deleteAccountShort.
  ///
  /// In en, this message translates to:
  /// **'Remove your account and data from Cash Flow for good'**
  String get deleteAccountShort;

  /// No description provided for @deleteAccountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to delete your account'**
  String get deleteAccountSignIn;

  /// No description provided for @deleteAccountSignInText.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the Google account you use in Cash Flow. You will be asked to confirm before anything is deleted.'**
  String get deleteAccountSignInText;

  /// No description provided for @deleteAccountStays.
  ///
  /// In en, this message translates to:
  /// **'What stays'**
  String get deleteAccountStays;

  /// No description provided for @deleteAccountStaysCopy.
  ///
  /// In en, this message translates to:
  /// **'A copy on another phone or browser stays there until you use Delete all data on it or remove the app.'**
  String get deleteAccountStaysCopy;

  /// "Deleted user" is a name the app writes, and stays as it is.
  ///
  /// In en, this message translates to:
  /// **'Entries you added to accounts other people own stay in their books, shown as made by \"Deleted user\".'**
  String get deleteAccountStaysEntries;

  /// No description provided for @deleteAccountStaysGoogle.
  ///
  /// In en, this message translates to:
  /// **'Your Google account itself. Only its link to Cash Flow is removed.'**
  String get deleteAccountStaysGoogle;

  /// The value is an email address, or the name of a person.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes the Cash Flow account of {name}. It cannot be undone.'**
  String deleteAccountText(String name);

  /// No description provided for @deleteAccountWhat.
  ///
  /// In en, this message translates to:
  /// **'What is deleted'**
  String get deleteAccountWhat;

  /// No description provided for @deleteAccountWhatBooks.
  ///
  /// In en, this message translates to:
  /// **'Your accounts, entries and change history, in the cloud and on this device.'**
  String get deleteAccountWhatBooks;

  /// No description provided for @deleteAccountWhatGoogle.
  ///
  /// In en, this message translates to:
  /// **'The Google details Cash Flow holds: your name, email address, photo and sign-in.'**
  String get deleteAccountWhatGoogle;

  /// No description provided for @deleteAccountWhatProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile, settings and receipt photos on this device.'**
  String get deleteAccountWhatProfile;

  /// No description provided for @deleteAccountWhatShared.
  ///
  /// In en, this message translates to:
  /// **'Your place in accounts other people shared with you, and invitations sent to you.'**
  String get deleteAccountWhatShared;

  /// Said when something is deleted, or on what is deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted;

  /// No description provided for @deleteData.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get deleteData;

  /// No description provided for @deleteDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteDataConfirm;

  /// No description provided for @deleteDataDone.
  ///
  /// In en, this message translates to:
  /// **'All data deleted'**
  String get deleteDataDone;

  /// No description provided for @deleteDataHere.
  ///
  /// In en, this message translates to:
  /// **'Every account, entry and history record on this device will be erased. This cannot be undone.'**
  String get deleteDataHere;

  /// No description provided for @deleteDataSynced.
  ///
  /// In en, this message translates to:
  /// **'Every account, entry and history record on this device and in the cloud will be erased. This cannot be undone.'**
  String get deleteDataSynced;

  /// No description provided for @deleteDataText.
  ///
  /// In en, this message translates to:
  /// **'Erase everything on this device'**
  String get deleteDataText;

  /// No description provided for @deleteDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data?'**
  String get deleteDataTitle;

  /// Under an entry that was deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted by {name}\n{date}'**
  String deletedBy(String name, String date);

  /// Under an entry that was deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted by you\n{date}'**
  String deletedByYou(String date);

  /// No description provided for @deletedNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing was deleted'**
  String get deletedNone;

  /// On an empty page.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{An entry you delete stays here for {days} days, so you can put it back.}}'**
  String deletedNoneText(int days);

  /// Put back is a button.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{Entries deleted in the last {days} days. Put back returns one just as it was.}}'**
  String deletedText(int days);

  /// The title of a question: a line of the history.
  ///
  /// In en, this message translates to:
  /// **'Delete this line?'**
  String get deleteLineTitle;

  /// The value is the name of what is deleted, such as a goal.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteTitle(String name);

  /// The word that is typed to confirm that an account is deleted for good. In capital letters if the language has them.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get deleteWord;

  /// On a button while it works.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get deleting;

  /// No description provided for @detailsCopied.
  ///
  /// In en, this message translates to:
  /// **'Details copied'**
  String get detailsCopied;

  /// A button: closes this.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// It is to be paid now.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// From two days up.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{Due in {days} days}}'**
  String dueInDays(int days);

  /// The day a month's money is due, and how much.
  ///
  /// In en, this message translates to:
  /// **'Due {date}: {amount}'**
  String dueLine(String date, String amount);

  /// How many days are left for something to be paid.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// How many days are left for something to be paid.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get dueTomorrow;

  /// The head of a column: how many days are left.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get dueWhen;

  /// A button beside a period: goes to the one before.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// The label of a field, or a way to send something.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// An example in an empty field.
  ///
  /// In en, this message translates to:
  /// **'ali.khan@gmail.com'**
  String get emailExample;

  /// No description provided for @emailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get emailOptional;

  /// No description provided for @emailWrong.
  ///
  /// In en, this message translates to:
  /// **'That does not look like an email address'**
  String get emailWrong;

  /// In place of a note that has no words.
  ///
  /// In en, this message translates to:
  /// **'(empty)'**
  String get emptyNote;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN.'**
  String get enterPin;

  /// Above the entries of one day: what came in.
  ///
  /// In en, this message translates to:
  /// **'In {amount}'**
  String entriesIn(String amount);

  /// No description provided for @entriesNone.
  ///
  /// In en, this message translates to:
  /// **'No entries here yet'**
  String get entriesNone;

  /// No description provided for @entriesNoneAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap Cash In or Cash Out below to record your first entry.'**
  String get entriesNoneAdd;

  /// The value is what somebody typed in the search.
  ///
  /// In en, this message translates to:
  /// **'No entry matches \"{words}\" and the filter in this period.'**
  String entriesNoneForBoth(String words);

  /// No description provided for @entriesNoneForFilter.
  ///
  /// In en, this message translates to:
  /// **'No entry matches the filter in this period.'**
  String get entriesNoneForFilter;

  /// The value is what somebody typed in the search.
  ///
  /// In en, this message translates to:
  /// **'No entry matches \"{words}\" in this period.'**
  String entriesNoneForSearch(String words);

  /// No description provided for @entriesNoneFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get entriesNoneFound;

  /// No description provided for @entriesNoneGuest.
  ///
  /// In en, this message translates to:
  /// **'Entries added by the account owner will show up here.'**
  String get entriesNoneGuest;

  /// Above the entries of one day: what went out.
  ///
  /// In en, this message translates to:
  /// **'Out {amount}'**
  String entriesOut(String amount);

  /// The value shown is the count as it is written, such as 1,250.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{shown} entries}}'**
  String entriesTotal(int count, String shown);

  /// Before the day and time an entry was written.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get entryAdded;

  /// Under an entry: the balance after it. Short for Balance.
  ///
  /// In en, this message translates to:
  /// **'Bal {amount}'**
  String entryBalance(String amount);

  /// No description provided for @entryBalanceAfter.
  ///
  /// In en, this message translates to:
  /// **'Balance after this entry'**
  String get entryBalanceAfter;

  /// No description provided for @entryChangeBack.
  ///
  /// In en, this message translates to:
  /// **'Change back'**
  String get entryChangeBack;

  /// The value is what the entry was for, such as "salary".
  ///
  /// In en, this message translates to:
  /// **'Changed to Cash In, as before for {note}.'**
  String entryChangedToIn(String note);

  /// The value is what the entry was for, such as "petrol".
  ///
  /// In en, this message translates to:
  /// **'Changed to Cash Out, as before for {note}.'**
  String entryChangedToOut(String note);

  /// How many lines a cash book has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String entryCount(int count);

  /// In the list of accounts: how many lines a cash book has, and that other people have it too.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry  ·  Shared} other{{count} entries  ·  Shared}}'**
  String entryCountShared(int count);

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get entryDeleted;

  /// No description provided for @entryDeleteText.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from the account. The change log keeps a record.'**
  String get entryDeleteText;

  /// No description provided for @entryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get entryDeleteTitle;

  /// No description provided for @entryDeleteTransfer.
  ///
  /// In en, this message translates to:
  /// **'This is part of a transfer. Both sides will be deleted.'**
  String get entryDeleteTransfer;

  /// No description provided for @entryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get entryEdit;

  /// A small mark on an entry that was changed after it was made.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get entryEdited;

  /// No description provided for @entryEditText.
  ///
  /// In en, this message translates to:
  /// **'Changes are recorded in the entry history, so anyone sharing this account can see the previous values.'**
  String get entryEditText;

  /// No description provided for @entryFarChange.
  ///
  /// In en, this message translates to:
  /// **'Change the amount'**
  String get entryFarChange;

  /// Follows a question about an amount far above the usual one.
  ///
  /// In en, this message translates to:
  /// **'It is usually about {amount}.'**
  String entryFarText(String amount);

  /// A question about an amount far above the usual one. The value note is what the entry was for, such as "petrol".
  ///
  /// In en, this message translates to:
  /// **'{amount} for {note}?'**
  String entryFarTitle(String amount, String note);

  /// Under an entry in the cash book of a shop: what wrote it. "giveBack" is a return, the last one a purchase of stock.
  ///
  /// In en, this message translates to:
  /// **'{what, select, sale{Written by sale {number}. Change it in the Shop, in Sales, Customers or Products, so stock and credit stay right.} giveBack{Written by a return on sale {number}. Change it in the Shop, in Sales, Customers or Products, so stock and credit stay right.} payment{Written by a payment. Change it in the Shop, in Sales, Customers or Products, so stock and credit stay right.} other{Written by a purchase of stock. Change it in the Shop, in Sales, Customers or Products, so stock and credit stay right.}}'**
  String entryMadeBy(String what, int number);

  /// No description provided for @entryPutBack.
  ///
  /// In en, this message translates to:
  /// **'Entry put back'**
  String get entryPutBack;

  /// The value note is what the entry was for, such as "petrol".
  ///
  /// In en, this message translates to:
  /// **'Cash In of {amount} for {note} saved'**
  String entrySavedForIn(String amount, String note);

  /// The value note is what the entry was for, such as "petrol".
  ///
  /// In en, this message translates to:
  /// **'Cash Out of {amount} for {note} saved'**
  String entrySavedForOut(String amount, String note);

  /// Said when an entry is saved.
  ///
  /// In en, this message translates to:
  /// **'Cash In of {amount} saved'**
  String entrySavedIn(String amount);

  /// Said when an entry is saved.
  ///
  /// In en, this message translates to:
  /// **'Cash Out of {amount} saved'**
  String entrySavedOut(String amount);

  /// No description provided for @entrySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes or amounts'**
  String get entrySearchHint;

  /// The entry that is being changed was Cash In, and is Cash Out now.
  ///
  /// In en, this message translates to:
  /// **'This was Cash In, and is not saved yet.'**
  String get entryTurnedIn;

  /// The entry that is being changed was Cash Out, and is Cash In now.
  ///
  /// In en, this message translates to:
  /// **'This was Cash Out, and is not saved yet.'**
  String get entryTurnedOut;

  /// The value note is what the entry was for, such as "salary".
  ///
  /// In en, this message translates to:
  /// **'Cash In of {amount} for {note} is already there on {date}.'**
  String entryTwiceForIn(String amount, String note, String date);

  /// The value note is what the entry was for, such as "petrol".
  ///
  /// In en, this message translates to:
  /// **'Cash Out of {amount} for {note} is already there on {date}.'**
  String entryTwiceForOut(String amount, String note, String date);

  /// Asked before the same entry is saved twice.
  ///
  /// In en, this message translates to:
  /// **'Cash In of {amount} with no note is already there on {date}.'**
  String entryTwiceIn(String amount, String date);

  /// Asked before the same entry is saved twice.
  ///
  /// In en, this message translates to:
  /// **'Cash Out of {amount} with no note is already there on {date}.'**
  String entryTwiceOut(String amount, String date);

  /// No description provided for @entryTwiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Already saved?'**
  String get entryTwiceTitle;

  /// Whether it is Cash In or Cash Out.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get entryType;

  /// The value shows how an amount or a time is written.
  ///
  /// In en, this message translates to:
  /// **'Example: {value}'**
  String example(String value);

  /// Money that should come in.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get expected;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// Before a value, such as "Amount:" and then the amount.
  ///
  /// In en, this message translates to:
  /// **'{field}:'**
  String fieldLabel(String field);

  /// The value is the reason, in the words of the phone.
  ///
  /// In en, this message translates to:
  /// **'Could not save the file: {error}'**
  String fileNotSaved(String error);

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go home'**
  String get goHome;

  /// No description provided for @guideAgain.
  ///
  /// In en, this message translates to:
  /// **'You can start it again from Help.'**
  String get guideAgain;

  /// No description provided for @guideHelp.
  ///
  /// In en, this message translates to:
  /// **'Help is always here. It explains this account, and can show you around again.'**
  String get guideHelp;

  /// What a step of the walkthrough says, and a key of the keyboard that does the same, such as Ctrl+O.
  ///
  /// In en, this message translates to:
  /// **'{text} Its key is {keys}.'**
  String guideItsKey(String text, String keys);

  /// What a step of the walkthrough says, and a key of the keyboard that does the same, such as Ctrl+I.
  ///
  /// In en, this message translates to:
  /// **'{text} Or press {keys}.'**
  String guideOrPress(String text, String keys);

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// A heading: what is kept on the device itself.
  ///
  /// In en, this message translates to:
  /// **'{device, select, browser{In this browser} computer{On this computer} other{On this phone}}'**
  String here(String device);

  /// A heading: what was changed in an entry.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @historyText.
  ///
  /// In en, this message translates to:
  /// **'Every change is kept, so people sharing this account can see what it was before.'**
  String get historyText;

  /// The first page, in the menu.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @homeGuideAmount.
  ///
  /// In en, this message translates to:
  /// **'Type how much came in.'**
  String get homeGuideAmount;

  /// No description provided for @homeGuideEntry.
  ///
  /// In en, this message translates to:
  /// **'Here is your entry, with the balance after it. Press it to change or delete it.'**
  String get homeGuideEntry;

  /// No description provided for @homeGuideIn.
  ///
  /// In en, this message translates to:
  /// **'Press here when money comes in, such as pay or a sale. A form opens to write it down.'**
  String get homeGuideIn;

  /// No description provided for @homeGuideNote.
  ///
  /// In en, this message translates to:
  /// **'Write what it was for, so you still know next month. It can stay empty.'**
  String get homeGuideNote;

  /// No description provided for @homeGuideOut.
  ///
  /// In en, this message translates to:
  /// **'Press here when you spend. The balance goes down by itself.'**
  String get homeGuideOut;

  /// No description provided for @homeGuideSave.
  ///
  /// In en, this message translates to:
  /// **'Press to save it and go back to your cash book.'**
  String get homeGuideSave;

  /// Above the bank or wallet details of a business on its papers, for its customer
  ///
  /// In en, this message translates to:
  /// **'How to pay'**
  String get howToPay;

  /// At the end of a message to a customer. The value is the lines the business wrote, such as its bank account
  ///
  /// In en, this message translates to:
  /// **'How to pay:\n{details}'**
  String howToPayLines(String details);

  /// A row in the three dot menu: the page where a business writes how it wants to be paid
  ///
  /// In en, this message translates to:
  /// **'How to pay me'**
  String get howToPayMe;

  /// A button under an empty page: opens the help of this type of account.
  ///
  /// In en, this message translates to:
  /// **'How to use it'**
  String get howToUseIt;

  /// No description provided for @idCard.
  ///
  /// In en, this message translates to:
  /// **'Identity card number (optional)'**
  String get idCard;

  /// A day that comes, from two days on.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{In {days} days}}'**
  String inDays(int days);

  /// A filter: only money that came in.
  ///
  /// In en, this message translates to:
  /// **'In only'**
  String get inOnly;

  /// On a report: what it was filtered by.
  ///
  /// In en, this message translates to:
  /// **'Cash In only'**
  String get inOnlyLong;

  /// The page with charts and sums about a cash book.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @insightsBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance at month end'**
  String get insightsBalance;

  /// No description provided for @insightsByCategory.
  ///
  /// In en, this message translates to:
  /// **'by category and note'**
  String get insightsByCategory;

  /// Beside a heading: how the list below it is grouped.
  ///
  /// In en, this message translates to:
  /// **'by note'**
  String get insightsByNote;

  /// No description provided for @insightsComesBack.
  ///
  /// In en, this message translates to:
  /// **'Comes back every month'**
  String get insightsComesBack;

  /// The value is a type of account, "Bills, To-do and Subscriptions".
  ///
  /// In en, this message translates to:
  /// **'To be reminded of one, keep it in a {type} account.'**
  String insightsComesBackText(String type);

  /// No description provided for @insightsDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily average spend'**
  String get insightsDaily;

  /// Such as "Over the 12 days of March 2026".
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{Over the {days} days of {month}}}'**
  String insightsDailyNote(int days, String month);

  /// No description provided for @insightsInOut.
  ///
  /// In en, this message translates to:
  /// **'Cash in and out by month'**
  String get insightsInOut;

  /// No description provided for @insightsInShort.
  ///
  /// In en, this message translates to:
  /// **'This month in short'**
  String get insightsInShort;

  /// Money in less money out.
  ///
  /// In en, this message translates to:
  /// **'Kept this month'**
  String get insightsKept;

  /// No description provided for @insightsLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest expenses'**
  String get insightsLargest;

  /// No description provided for @insightsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly average'**
  String get insightsMonthly;

  /// Beside the average of what goes out in a month: the average of what comes in.
  ///
  /// In en, this message translates to:
  /// **'Out, against {amount} in'**
  String insightsMonthlyNote(String amount);

  /// No description provided for @insightsNone.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get insightsNone;

  /// No description provided for @insightsNoneOut.
  ///
  /// In en, this message translates to:
  /// **'No cash out in this window.'**
  String get insightsNoneOut;

  /// No description provided for @insightsNoneText.
  ///
  /// In en, this message translates to:
  /// **'Insights appear once a few entries are recorded.'**
  String get insightsNoneText;

  /// No description provided for @insightsSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get insightsSpent;

  /// No description provided for @insightsWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Spending by weekday'**
  String get insightsWeekdays;

  /// No description provided for @insightsWhere.
  ///
  /// In en, this message translates to:
  /// **'Where the money went'**
  String get insightsWhere;

  /// No description provided for @invitation.
  ///
  /// In en, this message translates to:
  /// **'Invitation'**
  String get invitation;

  /// No description provided for @invitationCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get invitationCancel;

  /// No description provided for @invitationCancelText.
  ///
  /// In en, this message translates to:
  /// **'They will no longer see the invitation.'**
  String get invitationCancelText;

  /// The value is the name of a person or their email address.
  ///
  /// In en, this message translates to:
  /// **'Cancel the invitation to {name}?'**
  String invitationCancelTitle(String name);

  /// No description provided for @invitationSend.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get invitationSend;

  /// The value is an email address.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {email}. They will see it when they open Cash Flow.'**
  String invitationSent(String email);

  /// No description provided for @invitationsForYou.
  ///
  /// In en, this message translates to:
  /// **'Invitations for you'**
  String get invitationsForYou;

  /// A button under one invitation, when more are waiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more invitation} other{{count} more invitations}}'**
  String invitationsMore(int count);

  /// No description provided for @invitationsNone.
  ///
  /// In en, this message translates to:
  /// **'None waiting. When someone shares an account with your Google address, it shows here and on the home screen.'**
  String get invitationsNone;

  /// No description provided for @inviteAcceptFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not accept. Check the connection and try again.'**
  String get inviteAcceptFailed;

  /// No description provided for @inviteDeclineFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not decline. Check the connection and try again.'**
  String get inviteDeclineFailed;

  /// The value is the name of the person who sent the invitation.
  ///
  /// In en, this message translates to:
  /// **'{name} will see that you declined. They can invite you again later.'**
  String inviteDeclineText(String name);

  /// No description provided for @inviteDeclineTextOwner.
  ///
  /// In en, this message translates to:
  /// **'The owner will see that you declined. They can invite you again later.'**
  String get inviteDeclineTextOwner;

  /// The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'Decline \"{account}\"?'**
  String inviteDeclineTitle(String account);

  /// No description provided for @inviteEmail.
  ///
  /// In en, this message translates to:
  /// **'Their Gmail address'**
  String get inviteEmail;

  /// No description provided for @inviteHow.
  ///
  /// In en, this message translates to:
  /// **'By email: they see the invitation when they open Cash Flow and accept it. By QR code: they scan it on their phone, there and then.'**
  String get inviteHow;

  /// The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'You joined \"{account}\"'**
  String inviteJoined(String account);

  /// Under a QR code. The value is the name of an account. The person who scans it can edit.
  ///
  /// In en, this message translates to:
  /// **'\"{account}\", can edit'**
  String inviteQrEditor(String account);

  /// No description provided for @inviteQrHow.
  ///
  /// In en, this message translates to:
  /// **'In the Cash Flow app: Sharing, then Scan QR code. Or point any phone camera at it to open it in the browser.'**
  String get inviteQrHow;

  /// No description provided for @inviteQrOffline.
  ///
  /// In en, this message translates to:
  /// **'A QR code needs the internet. Check the connection and try again.'**
  String get inviteQrOffline;

  /// Under a QR code. The value is the name of an account. The person who scans it can only look.
  ///
  /// In en, this message translates to:
  /// **'\"{account}\", view only'**
  String inviteQrViewer(String account);

  /// A title.
  ///
  /// In en, this message translates to:
  /// **'Scan invitation'**
  String get inviteScan;

  /// No description provided for @inviteScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get inviteScanQr;

  /// No description provided for @inviteScanText.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code on the other phone.'**
  String get inviteScanText;

  /// No description provided for @inviteScanToJoin.
  ///
  /// In en, this message translates to:
  /// **'Scan to join'**
  String get inviteScanToJoin;

  /// No description provided for @inviteScanWrong.
  ///
  /// In en, this message translates to:
  /// **'That code is not a Cash Flow invitation. Point at the QR code on the other phone.'**
  String get inviteScanWrong;

  /// The value role is what the person may do: "Can edit" or "View only".
  ///
  /// In en, this message translates to:
  /// **'{name} shared {account} with you. {role}.'**
  String inviteShared(String name, String account, String role);

  /// No description provided for @inviteShowQr.
  ///
  /// In en, this message translates to:
  /// **'Show QR code to scan'**
  String get inviteShowQr;

  /// No description provided for @inviteSomeone.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get inviteSomeone;

  /// No description provided for @inviteStop.
  ///
  /// In en, this message translates to:
  /// **'Stop this code'**
  String get inviteStop;

  /// No description provided for @inviteStopFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not stop it. Check the connection and try again.'**
  String get inviteStopFailed;

  /// No description provided for @inviteStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped. Nobody else can join with this code.'**
  String get inviteStopped;

  /// The value is a date and a time.
  ///
  /// In en, this message translates to:
  /// **'Works until {date}, or until you stop it.'**
  String inviteWorksUntil(String date);

  /// The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'You are already in \"{account}\"'**
  String joinAlready(String account);

  /// No description provided for @joinAlreadyText.
  ///
  /// In en, this message translates to:
  /// **'It is in your accounts.'**
  String get joinAlreadyText;

  /// No description provided for @joinEnded.
  ///
  /// In en, this message translates to:
  /// **'This invitation has ended'**
  String get joinEnded;

  /// The value is the name of the person who made the code.
  ///
  /// In en, this message translates to:
  /// **'It expired or was stopped. Ask {name} for a new QR code.'**
  String joinEndedText(String name);

  /// No description provided for @joinEndedTextOwner.
  ///
  /// In en, this message translates to:
  /// **'It expired or was stopped. Ask the owner for a new QR code.'**
  String get joinEndedTextOwner;

  /// No description provided for @joinFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not join. The code may have expired, or the connection dropped.'**
  String get joinFailed;

  /// On a button while it works.
  ///
  /// In en, this message translates to:
  /// **'Joining…'**
  String get joining;

  /// No description provided for @joinInvited.
  ///
  /// In en, this message translates to:
  /// **'You have been invited'**
  String get joinInvited;

  /// No description provided for @joinInvitedText.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to see the invitation. Your books are saved online, so they are not lost with your phone.'**
  String get joinInvitedText;

  /// No description provided for @joinNoInvite.
  ///
  /// In en, this message translates to:
  /// **'Not an invitation'**
  String get joinNoInvite;

  /// No description provided for @joinNoInviteText.
  ///
  /// In en, this message translates to:
  /// **'This link does not hold a Cash Flow invitation.'**
  String get joinNoInviteText;

  /// No description provided for @joinNotFound.
  ///
  /// In en, this message translates to:
  /// **'Invitation not found'**
  String get joinNotFound;

  /// No description provided for @joinNotFoundText.
  ///
  /// In en, this message translates to:
  /// **'Ask the person who shared it for a new QR code.'**
  String get joinNotFoundText;

  /// No description provided for @joinNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is not set up'**
  String get joinNotSetUp;

  /// No description provided for @joinNotSetUpText.
  ///
  /// In en, this message translates to:
  /// **'This build of Cash Flow cannot join shared accounts.'**
  String get joinNotSetUpText;

  /// No description provided for @joinOffline.
  ///
  /// In en, this message translates to:
  /// **'Opening an invitation needs the internet. Try again when you are online.'**
  String get joinOffline;

  /// The value is the name of a person.
  ///
  /// In en, this message translates to:
  /// **'{name} shared it with you. Can edit: you can add, change and delete entries.'**
  String joinTextEditor(String name);

  /// The value is the name of a person.
  ///
  /// In en, this message translates to:
  /// **'{name} shared it with you. View only: you can see every entry, but not change them.'**
  String joinTextViewer(String name);

  /// The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'Join \"{account}\"?'**
  String joinTitle(String account);

  /// Such as "Food: Rs 500".
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String labelled(String label, String value);

  /// A setting: the language of the app.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageFailed.
  ///
  /// In en, this message translates to:
  /// **'This language could not be fetched. Check your connection and try again.'**
  String get languageFailed;

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get lastMonth;

  /// The day it was due has passed.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get late;

  /// A button beside a period: goes to the one after.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// How much of a month is not paid yet.
  ///
  /// In en, this message translates to:
  /// **'Left {amount}'**
  String leftLine(String amount);

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get lightMode;

  /// Two amounts.
  ///
  /// In en, this message translates to:
  /// **'{left} left of {limit}'**
  String limitLeft(String left, String limit);

  /// No description provided for @limitMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get limitMonthly;

  /// Two amounts.
  ///
  /// In en, this message translates to:
  /// **'{over} over the limit of {limit}'**
  String limitOver(String over, String limit);

  /// No description provided for @limitSet.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly limit'**
  String get limitSet;

  /// No description provided for @limitSetText.
  ///
  /// In en, this message translates to:
  /// **'See what is left to spend this month.'**
  String get limitSetText;

  /// The value is the name of a cash book.
  ///
  /// In en, this message translates to:
  /// **'What you mean to spend in a month from {account}. A new month starts from zero, and transfers to your other books are not counted.'**
  String limitText(String account);

  /// The end of a list, such as "1, 2 and 3".
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String listAnd(String first, String last);

  /// A list that is cut short, such as "Ali, Sara and 3 more".
  ///
  /// In en, this message translates to:
  /// **'{names} and {count} more'**
  String listMore(String names, int count);

  /// A setting: how long the app may be away before it asks for the PIN.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get lockAfter;

  /// No description provided for @lockAfterText.
  ///
  /// In en, this message translates to:
  /// **'How long Cash Flow may be away'**
  String get lockAfterText;

  /// A choice: the app asks for the PIN as soon as it was away.
  ///
  /// In en, this message translates to:
  /// **'At once'**
  String get lockAtOnce;

  /// No description provided for @lockBackToPin.
  ///
  /// In en, this message translates to:
  /// **'Back to the PIN'**
  String get lockBackToPin;

  /// No description provided for @lockForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get lockForgot;

  /// No description provided for @lockForgotPhone.
  ///
  /// In en, this message translates to:
  /// **'Open Cash Flow with your fingerprint or the lock of this phone, then choose a new PIN under Settings, App lock.'**
  String get lockForgotPhone;

  /// First line of the help for a forgotten PIN.
  ///
  /// In en, this message translates to:
  /// **'{device, select, browser{A forgotten PIN never erases anything: your books stay on this device.} other{A forgotten PIN never erases anything: your books stay on this phone.}}'**
  String lockForgotSafe(String device);

  /// No description provided for @lockGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Google could not be asked. Check the internet and try again.'**
  String get lockGoogleFailed;

  /// No description provided for @lockGoogleNobody.
  ///
  /// In en, this message translates to:
  /// **'No Google account was chosen.'**
  String get lockGoogleNobody;

  /// No description provided for @lockGoogleWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Google'**
  String get lockGoogleWaiting;

  /// No description provided for @lockHide.
  ///
  /// In en, this message translates to:
  /// **'Hide in recent apps'**
  String get lockHide;

  /// No description provided for @lockHideScreenshots.
  ///
  /// In en, this message translates to:
  /// **'On this phone this also stops screenshots.'**
  String get lockHideScreenshots;

  /// No description provided for @lockHideText.
  ///
  /// In en, this message translates to:
  /// **'The list of recent apps shows no picture of your books.'**
  String get lockHideText;

  /// No description provided for @lockIsOff.
  ///
  /// In en, this message translates to:
  /// **'App lock is off'**
  String get lockIsOff;

  /// No description provided for @lockIsOn.
  ///
  /// In en, this message translates to:
  /// **'App lock is on'**
  String get lockIsOn;

  /// No description provided for @lockLastTry.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. After the next wrong one you have to wait.'**
  String get lockLastTry;

  /// A choice: how long the app may be away before it asks for the PIN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String lockMinutes(int count);

  /// In the help for a forgotten PIN.
  ///
  /// In en, this message translates to:
  /// **'{device, select, browser{Nothing else opens Cash Flow on this device: nobody is signed in. Try the PIN again when you remember it.} other{Nothing else opens Cash Flow on this phone: the phone has no screen lock and nobody is signed in. Try the PIN again when you remember it.}}'**
  String lockNoOtherWay(String device);

  /// No description provided for @lockNoScreenLock.
  ///
  /// In en, this message translates to:
  /// **'This phone has no screen lock any more, so only the PIN opens Cash Flow.'**
  String get lockNoScreenLock;

  /// No description provided for @lockNoScreenLockSignIn.
  ///
  /// In en, this message translates to:
  /// **'This phone has no screen lock any more, so only the PIN opens Cash Flow. Sign in with Google, or a forgotten PIN cannot be replaced.'**
  String get lockNoScreenLockSignIn;

  /// No description provided for @lockNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications about shared accounts can still show names and amounts. Turn them off under Notifications.'**
  String get lockNotifications;

  /// No description provided for @lockOtherGoogle.
  ///
  /// In en, this message translates to:
  /// **'That is another Google account. Nothing was changed, and Cash Flow stays locked.'**
  String get lockOtherGoogle;

  /// No description provided for @lockPhone.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or phone lock'**
  String get lockPhone;

  /// No description provided for @lockPhoneNeeded.
  ///
  /// In en, this message translates to:
  /// **'Your way back in if you forget the PIN. It can be turned off once you are signed in with Google.'**
  String get lockPhoneNeeded;

  /// No description provided for @lockPhoneNone.
  ///
  /// In en, this message translates to:
  /// **'This phone has no screen lock. Turn one on in the settings of the phone first.'**
  String get lockPhoneNone;

  /// No description provided for @lockPhoneText.
  ///
  /// In en, this message translates to:
  /// **'Opens Cash Flow too, beside the PIN'**
  String get lockPhoneText;

  /// No description provided for @lockSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again with the Google account you use in Cash Flow, and you can choose a new PIN here. It needs the internet.'**
  String get lockSignInAgain;

  /// No description provided for @lockSignInFirst.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google first, so that a forgotten PIN cannot shut you out of your books.'**
  String get lockSignInFirst;

  /// No description provided for @lockSignInToGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Google with the Google account you use in Cash Flow, and you can choose a new PIN here. It needs the internet.'**
  String get lockSignInToGoogle;

  /// Under the switch of the app lock.
  ///
  /// In en, this message translates to:
  /// **'{device, select, browser{Keeps Cash Flow closed to someone who picks up this device. It does not encrypt your books.} other{Keeps Cash Flow closed to someone who picks up this phone. It does not encrypt your books.}}'**
  String lockText(String device);

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow is locked'**
  String get lockTitle;

  /// Two tries or more.
  ///
  /// In en, this message translates to:
  /// **'{tries, plural, other{Wrong PIN. {tries} tries before you have to wait.}}'**
  String lockTriesLeft(int tries);

  /// No description provided for @lockUsePhone.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or phone lock'**
  String get lockUsePhone;

  /// The time is minutes and seconds, such as 4:30.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. Wait {time} minutes, then try again.'**
  String lockWaitMinutes(String time);

  /// Under a minute.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, other{Wrong PIN. Wait {seconds} seconds, then try again.}}'**
  String lockWaitSeconds(int seconds);

  /// A button: opens who may see this account.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @memberChange.
  ///
  /// In en, this message translates to:
  /// **'Change access'**
  String get memberChange;

  /// This person said no to the invitation.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get memberDeclined;

  /// Under the name of a person: how many entries they have written, and the day of the last one.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry, last {date}} other{{count} entries, last {date}}}'**
  String memberEntriesLast(int count, String date);

  /// Under the name of a person.
  ///
  /// In en, this message translates to:
  /// **'Invited, has not answered yet'**
  String get memberPending;

  /// The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'They will no longer see \"{account}\". Entries they made stay.'**
  String memberRemoveText(String account);

  /// The value is the name of a person or their email address.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String memberRemoveTitle(String name);

  /// A small mark on a person who has not answered an invitation yet.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get memberWaiting;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'share rename delete'**
  String get menuAccountsKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports balances'**
  String get menuAccountSummaryKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'history changes edits'**
  String get menuActivityKeywords;

  /// A heading in the menu, above Settings and Help.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get menuApp;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'export import file'**
  String get menuBackupKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports bills to do months ahead buy collect pay difference planned'**
  String get menuBillsComingKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports yearly monthly subscriptions total'**
  String get menuBillsCostPerYearKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports to do finished done planned real cost over under kind'**
  String get menuBillsRealKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports due paid overdue done to do'**
  String get menuBillsThisMonthKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports month how many value received collect hires'**
  String get menuBookingsByMonthKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports security deposit held returned kept damage'**
  String get menuBookingsDepositsKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports customers owe unpaid balance since'**
  String get menuBookingsDuesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports things items days booked earned hall tents car'**
  String get menuBookingsUseKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports bus daily monthly trips collected costs left'**
  String get menuBusByMonthKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports bus ahead advance future booked'**
  String get menuBusComingKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports bus trips seats booked fares collected costs left today'**
  String get menuBusDayKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports bus from to fares seats share stops'**
  String get menuBusDestinationsKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports bus passengers owe unpaid balance'**
  String get menuBusDuesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports bus route vehicle full trips earned'**
  String get menuBusRoutesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports day month patients charged discounts collected owed'**
  String get menuClinicDailyKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports doctors share paid owed patients'**
  String get menuClinicDoctorsKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports patients owe unpaid balance since'**
  String get menuClinicDuesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports services fees consultation test times'**
  String get menuClinicServicesKeywords;

  /// No description provided for @menuClose.
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get menuClose;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports members paid behind late'**
  String get menuCommitteePaymentsKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports pot collected taken'**
  String get menuCommitteeRoundsKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports people owe given taken settled'**
  String get menuDebtBalancesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports overdue this week later'**
  String get menuDebtDueDatesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports class batch members due paid'**
  String get menuFeesByGroupKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports month expected collected outstanding'**
  String get menuFeesCollectionKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports members owe overdue late'**
  String get menuFeesUnpaidKeywords;

  /// Above the entries of every cash book that the search of the menu found.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get menuFoundEntries;

  /// Above the entries that the search of the menu found, when there are more than it shows.
  ///
  /// In en, this message translates to:
  /// **'Entries, the newest {count}'**
  String menuFoundEntriesMost(int count);

  /// An invoice without a number yet, and its customer, in the search of the menu.
  ///
  /// In en, this message translates to:
  /// **'Estimate, {name}'**
  String menuFoundEstimate(String name);

  /// An invoice and its customer in the search of the menu, such as "INV-4, Ahmed".
  ///
  /// In en, this message translates to:
  /// **'{number}, {name}'**
  String menuFoundInvoice(String number, String name);

  /// Above the invoices that the search of the menu found.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get menuFoundInvoices;

  /// Above the invoices that the search of the menu found, when there are more than it shows.
  ///
  /// In en, this message translates to:
  /// **'Invoices, the newest {count}'**
  String menuFoundInvoicesMost(int count);

  /// Above the people of every account that the search of the menu found.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get menuFoundPeople;

  /// Above the people that the search of the menu found, when there are more than it shows.
  ///
  /// In en, this message translates to:
  /// **'People, the first {count}'**
  String menuFoundPeopleMost(int count);

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports year budget spent left over'**
  String get menuGroceryByMonthKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports prices up down last month three months'**
  String get menuGroceryPricesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports category planned bought difference budget ration'**
  String get menuGroceryThisMonthKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports paid share settle who pays whom'**
  String get menuGroupBalancesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports by person by title'**
  String get menuGroupSpendingKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'faq version about guide how to use tutorial'**
  String get menuHelpKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'start account'**
  String get menuHomeKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports charts trends spending'**
  String get menuInsightsKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports instalments installments monthly due received paid late'**
  String get menuInstalmentsCollectionKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports instalments installments coming months ahead due to me from me'**
  String get menuInstalmentsComingKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports instalments installments late overdue guarantor phone since'**
  String get menuInstalmentsLateKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports instalments installments plans price received left profit state'**
  String get menuInstalmentsPlansKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports customers billed paid owed'**
  String get menuInvoicesByCustomerKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports unpaid overdue late age'**
  String get menuInvoicesOutstandingKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports month invoiced received owed'**
  String get menuInvoicesSalesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports tax month'**
  String get menuInvoicesTaxKeywords;

  /// Beside a result of the search: one of the person's accounts.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get menuKindAccount;

  /// Beside a result of the search: something to do, such as Cash In.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get menuKindAction;

  /// Beside a result of the search: a page of the app.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get menuKindPage;

  /// A heading in the menu, above Accounts, Sharing and Backup.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get menuManage;

  /// No description provided for @menuNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get menuNoMatch;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports tenants owe overdue late'**
  String get menuRentArrearsKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports month expected collected outstanding'**
  String get menuRentCollectionKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports let empty vacant rent'**
  String get menuRentUnitsKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports export print all accounts'**
  String get menuReportsKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports months added withdrawn chart'**
  String get menuSavingsByMonthKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports goals target pace'**
  String get menuSavingsProgressKeywords;

  /// No description provided for @menuSearch.
  ///
  /// In en, this message translates to:
  /// **'Search menu'**
  String get menuSearch;

  /// The hint of the search of the menu.
  ///
  /// In en, this message translates to:
  /// **'Search pages, accounts, entries, people'**
  String get menuSearchHint;

  /// No description provided for @menuSearchKeys.
  ///
  /// In en, this message translates to:
  /// **'Search (Ctrl+K)'**
  String get menuSearchKeys;

  /// Up and down are the arrow keys, Enter and Esc are keys too.
  ///
  /// In en, this message translates to:
  /// **'Up and down to choose, Enter to open, Esc to close'**
  String get menuSearchKeysHint;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'currency theme profile'**
  String get menuSettingsKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'invitations invite people members shared with me qr email'**
  String get menuSharingKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports credit owe customers suppliers'**
  String get menuShopDuesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports by day by month discounts profit'**
  String get menuShopSalesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports low out value products'**
  String get menuShopStockKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports loans owed back'**
  String get menuStaffAdvancesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports salary month earned bonus deduction paid'**
  String get menuStaffPayrollKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports tailor customers owe unpaid balance since'**
  String get menuTailorDuesKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports tailor kameez shirt pieces value most made'**
  String get menuTailorGarmentsKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports tailor monthly orders pieces taken delivered value received'**
  String get menuTailorOrdersKeywords;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports tailor pieces to make cutting stitching ready late delivery day'**
  String get menuTailorWorkKeywords;

  /// No description provided for @menuToDark.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get menuToDark;

  /// What the menu search finds the page Today by, beside its name.
  ///
  /// In en, this message translates to:
  /// **'due late owe pay collect cash hand short afford bills week'**
  String get menuTodayKeywords;

  /// No description provided for @menuToLight.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get menuToLight;

  /// Never shown: words somebody may type to find this page, in small letters.
  ///
  /// In en, this message translates to:
  /// **'reports entries list all accounts'**
  String get menuTransactionsKeywords;

  /// The label of a field: what will be sent.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// A way to pay.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get methodBank;

  /// A way to pay.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get methodCard;

  /// A way to pay.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get methodCash;

  /// A way to pay.
  ///
  /// In en, this message translates to:
  /// **'Mobile wallet'**
  String get methodWallet;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @months12.
  ///
  /// In en, this message translates to:
  /// **'12 months'**
  String get months12;

  /// No description provided for @months6.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get months6;

  /// Three months or more, such as "March to June 2026".
  ///
  /// In en, this message translates to:
  /// **'{first} to {last}'**
  String monthsSpan(String first, String last);

  /// Two months, such as "March and April 2026".
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String monthsTwo(String first, String last);

  /// The button with three dots.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// The label of a field: the name of a person or an account.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get nameMissing;

  /// No description provided for @nameOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Name or phone'**
  String get nameOrPhone;

  /// Money in less money out.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get net;

  /// Beside "Last backup": there is none.
  ///
  /// In en, this message translates to:
  /// **'never'**
  String get never;

  /// The button for the day, week, month or year after.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// In a line of facts, after a colon.
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get no;

  /// No description provided for @noCashBook.
  ///
  /// In en, this message translates to:
  /// **'There is no cash book to add to'**
  String get noCashBook;

  /// No description provided for @noConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get noConnection;

  /// The money has no day on which it is due.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDueDate;

  /// Under the name of a person: they have written nothing in this account.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get noEntriesYet;

  /// There is no symbol.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// In an empty field for the note of an entry.
  ///
  /// In en, this message translates to:
  /// **'What was it for?'**
  String get noteHint;

  /// In a list of what was spent most on: entries with no note.
  ///
  /// In en, this message translates to:
  /// **'No note'**
  String get noteNone;

  /// The label of a field, and a heading: what an entry was for.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notesNone.
  ///
  /// In en, this message translates to:
  /// **'No notes'**
  String get notesNone;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// The title of a page whose thing was removed meanwhile.
  ///
  /// In en, this message translates to:
  /// **'Not here any more'**
  String get notHereNow;

  /// In place of a list that is still empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing added yet.'**
  String get nothingAdded;

  /// In place of a list that is still empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet.'**
  String get nothingRecorded;

  /// Follows "This account is no longer here."
  ///
  /// In en, this message translates to:
  /// **'Nothing was saved.'**
  String get nothingSaved;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for Cash Flow in your phone or browser settings.'**
  String get notificationsAllow;

  /// No description provided for @notificationsNone.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notificationsNone;

  /// No description provided for @notificationsNoneText.
  ///
  /// In en, this message translates to:
  /// **'When someone you share an account with adds, edits or deletes an entry, it shows here.'**
  String get notificationsNoneText;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsRead;

  /// Read out on the bell.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} unread notifications}}'**
  String notificationsUnread(int count);

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// Of money that is due.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get notPaid;

  /// The title of a message.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get notSaved;

  /// In place of a name: none was written.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// Of money that is due every month: the first month has not come.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get notStarted;

  /// No description provided for @numberGrouping.
  ///
  /// In en, this message translates to:
  /// **'Number grouping'**
  String get numberGrouping;

  /// No description provided for @numberGroupingText.
  ///
  /// In en, this message translates to:
  /// **'Set by the currency; change it if you write numbers differently'**
  String get numberGroupingText;

  /// A heading: how amounts, dates and times are written.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get numbers;

  /// A small mark: it is switched off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// A small mark: it is switched on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @onThisDevice.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get onThisDevice;

  /// A button: opens the thing it stands on.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// A choice in a menu: something that was finished is open once more.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get openAgain;

  /// What was in the account before the first entry of the report.
  ///
  /// In en, this message translates to:
  /// **'Opening balance: {amount}'**
  String openingBalance(String amount);

  /// A button: opens the page that is covered.
  ///
  /// In en, this message translates to:
  /// **'Open it'**
  String get openIt;

  /// A button. The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String openThe(String name);

  /// A button with three dots.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// A filter: only money that went out.
  ///
  /// In en, this message translates to:
  /// **'Out only'**
  String get outOnly;

  /// On a report: what it was filtered by.
  ///
  /// In en, this message translates to:
  /// **'Cash Out only'**
  String get outOnlyLong;

  /// Money that is still to be paid.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get outstanding;

  /// Money that was due before today. Also a heading and a choice above a list.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// How long ago something was due.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Overdue by 1 day} other{Overdue by {days} days}}'**
  String overdueBy(int days);

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'Balance in {account}'**
  String overviewBalance(String account);

  /// How many entries a cash book has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} entries in total}}'**
  String overviewEntries(int count);

  /// No description provided for @overviewIn.
  ///
  /// In en, this message translates to:
  /// **'In this month'**
  String get overviewIn;

  /// No description provided for @overviewMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get overviewMonths;

  /// No description provided for @overviewOut.
  ///
  /// In en, this message translates to:
  /// **'Out this month'**
  String get overviewOut;

  /// No description provided for @overviewTopSpending.
  ///
  /// In en, this message translates to:
  /// **'Top spending this month'**
  String get overviewTopSpending;

  /// Nothing is owed any more.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// How much of a month is paid.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String paidLine(String amount);

  /// No description provided for @paperA4.
  ///
  /// In en, this message translates to:
  /// **'On A4 paper'**
  String get paperA4;

  /// No description provided for @paperA5.
  ///
  /// In en, this message translates to:
  /// **'On A5 paper'**
  String get paperA5;

  /// A choice under Save.
  ///
  /// In en, this message translates to:
  /// **'As a PDF'**
  String get paperAsPdf;

  /// A choice under Save.
  ///
  /// In en, this message translates to:
  /// **'As a picture'**
  String get paperAsPicture;

  /// The pages of a paper, sent as pictures.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Files cannot be shared from here, so it was downloaded. Attach it in the chat.} other{Files cannot be shared from here, so it was downloaded, {count} pictures. Attach it in the chat.}}'**
  String paperDownloaded(int count);

  /// The value is the reason, in the words of the phone.
  ///
  /// In en, this message translates to:
  /// **'That did not work: {error}'**
  String paperFailed(String error);

  /// No description provided for @paperRoll.
  ///
  /// In en, this message translates to:
  /// **'On an 80 mm roll'**
  String get paperRoll;

  /// No description provided for @paperSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send as a message'**
  String get paperSendMessage;

  /// A button in a narrow row.
  ///
  /// In en, this message translates to:
  /// **'Send as PDF'**
  String get paperSendPdf;

  /// A button in a narrow row.
  ///
  /// In en, this message translates to:
  /// **'Send as picture'**
  String get paperSendPicture;

  /// A button: sends the words of the paper as a message.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get paperText;

  /// No description provided for @partFailed.
  ///
  /// In en, this message translates to:
  /// **'This part of Cash Flow could not be loaded. Check the connection and try again.'**
  String get partFailed;

  /// Some of it is paid.
  ///
  /// In en, this message translates to:
  /// **'Part paid'**
  String get partPaid;

  /// No description provided for @pdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get pdf;

  /// No description provided for @pdfAndCsv.
  ///
  /// In en, this message translates to:
  /// **'PDF and CSV'**
  String get pdfAndCsv;

  /// At the bottom of every page of a printed report.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow  |  Generated {date}  |  Page {page} of {pages}'**
  String pdfFooter(String date, int page, int pages);

  /// A heading: who an account is shared with.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get people;

  /// A choice of a period.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get periodDaily;

  /// Two dates.
  ///
  /// In en, this message translates to:
  /// **'{from}  to  {to}'**
  String periodFromTo(String from, String to);

  /// A choice of a period.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get periodMonthly;

  /// A choice of a period: from one date to another.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get periodRange;

  /// A choice of a period.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get periodWeekly;

  /// A choice of a period.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get periodYearly;

  /// The head of a column, and the title of a page when the name is not known.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get person;

  /// No description provided for @personEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit person'**
  String get personEdit;

  /// The label of a field: a phone number.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @phoneCountry.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers are from'**
  String get phoneCountry;

  /// No description provided for @phoneCountryText.
  ///
  /// In en, this message translates to:
  /// **'Added to numbers saved without a country code when WhatsApp opens'**
  String get phoneCountryText;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneOptional;

  /// No description provided for @photoAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach a photo'**
  String get photoAttach;

  /// No description provided for @photoChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get photoChoose;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not attach the photo.'**
  String get photoFailed;

  /// No description provided for @photoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photoRemove;

  /// No description provided for @photoTake.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoTake;

  /// No description provided for @pinChange.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get pinChange;

  /// No description provided for @pinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get pinChanged;

  /// No description provided for @pinChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN of 4 to 8 digits.'**
  String get pinChoose;

  /// Read out by a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Delete a digit'**
  String get pinDeleteDigit;

  /// Read out by a screen reader.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No digit typed} =1{1 digit typed} other{{n} digits typed}}'**
  String pinDigits(int n);

  /// No description provided for @pinNotStored.
  ///
  /// In en, this message translates to:
  /// **'The PIN could not be saved. Choose one again.'**
  String get pinNotStored;

  /// No description provided for @pinNotTheSame.
  ///
  /// In en, this message translates to:
  /// **'The two were not the same. Choose a PIN of 4 to 8 digits.'**
  String get pinNotTheSame;

  /// No description provided for @pinRepeat.
  ///
  /// In en, this message translates to:
  /// **'Type the same PIN again.'**
  String get pinRepeat;

  /// A notification that names nothing, while the app is locked.
  ///
  /// In en, this message translates to:
  /// **'Something changed in a shared account.'**
  String get plainChange;

  /// A notification that names nothing, while the app is locked.
  ///
  /// In en, this message translates to:
  /// **'Something is due. Open the app to see it.'**
  String get plainReminder;

  /// No description provided for @previewPdf.
  ///
  /// In en, this message translates to:
  /// **'Preview PDF'**
  String get previewPdf;

  /// The button for the day, week, month or year before.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// A button: prints this cash book.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get print;

  /// The subject of an email about privacy.
  ///
  /// In en, this message translates to:
  /// **'Email about privacy'**
  String get privacyEmailSubject;

  /// Above the privacy policy, in every language but English.
  ///
  /// In en, this message translates to:
  /// **'This policy is written in English.'**
  String get privacyInEnglish;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Your name and address'**
  String get profile;

  /// No description provided for @profileText.
  ///
  /// In en, this message translates to:
  /// **'Shown on printed reports and PDFs, and to people you share accounts with.'**
  String get profileText;

  /// No description provided for @projectNoticeGuest.
  ///
  /// In en, this message translates to:
  /// **'This account can no longer be opened. Your other accounts are as they were. Only its owner can delete it.'**
  String get projectNoticeGuest;

  /// No description provided for @projectNoticeOwner.
  ///
  /// In en, this message translates to:
  /// **'This account can no longer be opened. Your other accounts are as they were. You can delete it, or leave it here.'**
  String get projectNoticeOwner;

  /// No description provided for @projectNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Project accounts are no longer part of Cash Flow'**
  String get projectNoticeTitle;

  /// A button: the entry is there again.
  ///
  /// In en, this message translates to:
  /// **'Put back'**
  String get putBack;

  /// No description provided for @quickLine.
  ///
  /// In en, this message translates to:
  /// **'Quick line'**
  String get quickLine;

  /// An example of what to type: an amount and a note.
  ///
  /// In en, this message translates to:
  /// **'500 petrol'**
  String get quickLineExample;

  /// No description provided for @quickLineHint.
  ///
  /// In en, this message translates to:
  /// **'Type an amount, like 500 petrol'**
  String get quickLineHint;

  /// No description provided for @quickLineLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount and note'**
  String get quickLineLabel;

  /// Before other numbers in the line, which can be tapped.
  ///
  /// In en, this message translates to:
  /// **'Or was the amount'**
  String get quickLineOther;

  /// "500 petrol" is what somebody may type: an amount and what it was for.
  ///
  /// In en, this message translates to:
  /// **'Quick line: type 500 petrol'**
  String get quickLineTip;

  /// Recently deleted is a page of the app.
  ///
  /// In en, this message translates to:
  /// **'Taken back. It is in Recently deleted.'**
  String get quickLineUndone;

  /// A choice: the person picks the two dates.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get rangeCustom;

  /// A category or a note, and how many entries have it.
  ///
  /// In en, this message translates to:
  /// **'{name}  ({count}x)'**
  String rankTimes(String name, int count);

  /// On a receipt: what the money is for.
  ///
  /// In en, this message translates to:
  /// **'For {what}'**
  String receiptFor(String what);

  /// On a receipt, beside what the money is for.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get receiptForLabel;

  /// The first line of a receipt, such as "Receipt R-12AB34CD, 5 Dec 2026".
  ///
  /// In en, this message translates to:
  /// **'{title} {number}, {date}'**
  String receiptHead(String title, String number, String date);

  /// On a receipt.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String receiptNote(String note);

  /// On a receipt, after "Still outstanding": nothing is owed.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get receiptNothing;

  /// On a receipt, after "Still outstanding": nothing is owed.
  ///
  /// In en, this message translates to:
  /// **'Nothing, paid up to {date}'**
  String receiptNothingUpTo(String date);

  /// On a receipt, after "Still outstanding".
  ///
  /// In en, this message translates to:
  /// **'{amount} for {what}'**
  String receiptOwedFor(String amount, String what);

  /// On a receipt, when nothing is owed any more.
  ///
  /// In en, this message translates to:
  /// **'Paid up to {date}'**
  String receiptPaidUpTo(String date);

  /// On a receipt, such as "Received from Ali".
  ///
  /// In en, this message translates to:
  /// **'{label} {name}'**
  String receiptPayer(String label, String name);

  /// No description provided for @receiptSend.
  ///
  /// In en, this message translates to:
  /// **'Send the receipt'**
  String get receiptSend;

  /// On a receipt, under a line to sign on.
  ///
  /// In en, this message translates to:
  /// **'Received by'**
  String get receivedBy;

  /// On a receipt, before the name of who paid.
  ///
  /// In en, this message translates to:
  /// **'Received from'**
  String get receivedFrom;

  /// No description provided for @recentlyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted'**
  String get recentlyDeleted;

  /// A button: loads the page again, with the new version of the app.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @reloadApp.
  ///
  /// In en, this message translates to:
  /// **'Reload the app'**
  String get reloadApp;

  /// In Settings, under a note of the app: when it comes. A tap changes it.
  ///
  /// In en, this message translates to:
  /// **'At {time}'**
  String reminderAt(String time);

  /// No description provided for @reminderCopied.
  ///
  /// In en, this message translates to:
  /// **'Reminder copied'**
  String get reminderCopied;

  /// No description provided for @reminderCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy the message'**
  String get reminderCopy;

  /// No description provided for @reminderEmailOpens.
  ///
  /// In en, this message translates to:
  /// **'Opens your email app'**
  String get reminderEmailOpens;

  /// A time of the day.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get reminderEvening;

  /// A time of the day.
  ///
  /// In en, this message translates to:
  /// **'Midday'**
  String get reminderMidday;

  /// A time of the day.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get reminderMorning;

  /// No description provided for @reminderNoApp.
  ///
  /// In en, this message translates to:
  /// **'No app here can send that. Copy the message instead.'**
  String get reminderNoApp;

  /// No description provided for @reminderOther.
  ///
  /// In en, this message translates to:
  /// **'All other reminders'**
  String get reminderOther;

  /// No description provided for @reminderOtherText.
  ///
  /// In en, this message translates to:
  /// **'The day before, when something is late, on pay days and for savings goals'**
  String get reminderOtherText;

  /// Notifications when money is due.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// A button: opens a message to someone who owes money.
  ///
  /// In en, this message translates to:
  /// **'Send a reminder'**
  String get reminderSend;

  /// A button. The value is the name of a person.
  ///
  /// In en, this message translates to:
  /// **'Skip {name}'**
  String reminderSkip(String name);

  /// A button on the last of several reminders.
  ///
  /// In en, this message translates to:
  /// **'Skip and finish'**
  String get reminderSkipLast;

  /// Such as "3 of 5 reminders sent".
  ///
  /// In en, this message translates to:
  /// **'{sent} of {count} reminders sent'**
  String remindersSent(int sent, int count);

  /// No description provided for @remindersText.
  ///
  /// In en, this message translates to:
  /// **'When money is due, and for savings goals'**
  String get remindersText;

  /// The subject of an email that asks for money that is due.
  ///
  /// In en, this message translates to:
  /// **'Payment reminder'**
  String get reminderSubject;

  /// No description provided for @reminderText.
  ///
  /// In en, this message translates to:
  /// **'Sent from your own apps. You can change the message first.'**
  String get reminderText;

  /// No description provided for @reminderTextNext.
  ///
  /// In en, this message translates to:
  /// **'Sent from your own apps. Once sent, the next one comes up.'**
  String get reminderTextNext;

  /// No description provided for @reminderTextWho.
  ///
  /// In en, this message translates to:
  /// **'Choose who in your messages app'**
  String get reminderTextWho;

  /// No description provided for @reminderTimes.
  ///
  /// In en, this message translates to:
  /// **'Reminder times'**
  String get reminderTimes;

  /// Above the times of the reminders on the day something is due.
  ///
  /// In en, this message translates to:
  /// **'On the day itself'**
  String get reminderTimesDay;

  /// The first value is one time or up to three, as "9:00 AM, 1:00 PM".
  ///
  /// In en, this message translates to:
  /// **'On the day at {times}, all others at {other}'**
  String reminderTimesText(String times, String other);

  /// No description provided for @reminderTimesTodo.
  ///
  /// In en, this message translates to:
  /// **'A thing to do comes at its own time.'**
  String get reminderTimesTodo;

  /// A title. The value is the name of a person.
  ///
  /// In en, this message translates to:
  /// **'Remind {name}'**
  String reminderTo(String name);

  /// No description provided for @reminderWhatsAppWho.
  ///
  /// In en, this message translates to:
  /// **'Choose who in WhatsApp'**
  String get reminderWhatsAppWho;

  /// A button: takes something off a list.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// A button: writes the same entry again, for today.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// A heading or a button: one report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// A report: money paid to staff before their salary.
  ///
  /// In en, this message translates to:
  /// **'Advances'**
  String get reportAdvances;

  /// No description provided for @reportAllAccounts.
  ///
  /// In en, this message translates to:
  /// **'All accounts report'**
  String get reportAllAccounts;

  /// A report: rent that is late.
  ///
  /// In en, this message translates to:
  /// **'Arrears'**
  String get reportArrears;

  /// A report: who owes whom.
  ///
  /// In en, this message translates to:
  /// **'Balances'**
  String get reportBalances;

  /// A report: hires by month.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get reportBookings;

  /// No description provided for @reportByCustomer.
  ///
  /// In en, this message translates to:
  /// **'By customer'**
  String get reportByCustomer;

  /// No description provided for @reportByDoctor.
  ///
  /// In en, this message translates to:
  /// **'By doctor'**
  String get reportByDoctor;

  /// A report: fees for each class or batch.
  ///
  /// In en, this message translates to:
  /// **'By group'**
  String get reportByGroup;

  /// No description provided for @reportByMonth.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get reportByMonth;

  /// No description provided for @reportByService.
  ///
  /// In en, this message translates to:
  /// **'By service'**
  String get reportByService;

  /// No description provided for @reportChooseAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one account'**
  String get reportChooseAccount;

  /// A report: rent, fees or instalments that came in this month.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get reportCollection;

  /// No description provided for @reportComingDays.
  ///
  /// In en, this message translates to:
  /// **'Coming days'**
  String get reportComingDays;

  /// No description provided for @reportComingMonths.
  ///
  /// In en, this message translates to:
  /// **'Coming months'**
  String get reportComingMonths;

  /// A report: bills and things to do in the next months.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get reportComingUp;

  /// No description provided for @reportCostPerYear.
  ///
  /// In en, this message translates to:
  /// **'Cost per year'**
  String get reportCostPerYear;

  /// A report: what customers of a shop still have to pay.
  ///
  /// In en, this message translates to:
  /// **'Customer dues'**
  String get reportCustomerDues;

  /// No description provided for @reportDailySummary.
  ///
  /// In en, this message translates to:
  /// **'Daily summary'**
  String get reportDailySummary;

  /// A report of a bus office: one day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get reportDay;

  /// A report: money held as security for a hire.
  ///
  /// In en, this message translates to:
  /// **'Deposits'**
  String get reportDeposits;

  /// A report of a bus: where the passengers went.
  ///
  /// In en, this message translates to:
  /// **'Destinations'**
  String get reportDestinations;

  /// A report: money lent or borrowed, by the day it is due.
  ///
  /// In en, this message translates to:
  /// **'Due dates'**
  String get reportDueDates;

  /// A report: what customers or passengers still have to pay.
  ///
  /// In en, this message translates to:
  /// **'Dues'**
  String get reportDues;

  /// No description provided for @reportEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet.'**
  String get reportEmpty;

  /// No description provided for @reportFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow report'**
  String get reportFileTitle;

  /// A report of a tailor: which garments were made most.
  ///
  /// In en, this message translates to:
  /// **'Garments'**
  String get reportGarments;

  /// A report: instalments that are overdue.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get reportLate;

  /// The value is a type of account, such as "Shop".
  ///
  /// In en, this message translates to:
  /// **'No {type} account yet'**
  String reportNoAccount(String type);

  /// No description provided for @reportNoAccountText.
  ///
  /// In en, this message translates to:
  /// **'Add one from the account menu, then its reports show here.'**
  String get reportNoAccountText;

  /// No description provided for @reportNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries in this period.'**
  String get reportNoEntries;

  /// The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'Showing all cash books. This page has nothing of {account}, which is not a cash book.'**
  String reportNotOfBook(String account);

  /// The name of an account, and its type such as "Shop".
  ///
  /// In en, this message translates to:
  /// **'Showing all cash books. This page has nothing of {account}, which is a {type} account.'**
  String reportNotOfType(String account, String type);

  /// The name of a report such as "Stock", and a type of account such as "Shop".
  ///
  /// In en, this message translates to:
  /// **'{report} is a report for {type} accounts.'**
  String reportOfTypes(String report, String type);

  /// The name of the open account, and its type such as "Shop". English only: an is "yes" before a vowel. Another language needs one sentence.
  ///
  /// In en, this message translates to:
  /// **'{an, select, yes{{account} is an {type} account.} other{{account} is a {type} account.}}'**
  String reportOpenIs(String account, String type, String an);

  /// The value is the name of the open account.
  ///
  /// In en, this message translates to:
  /// **'{account} is a type this version cannot open.'**
  String reportOpenUnknown(String account);

  /// A report of a tailor: orders by month.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get reportOrders;

  /// The value code is a currency, such as PKR.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Totals are in {code} only. 1 book in another currency is left out of them.} other{Totals are in {code} only. {count} books in another currency are left out of them.}}'**
  String reportOtherCurrency(String code, int count);

  /// A report: invoices that are not paid.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get reportOutstanding;

  /// No description provided for @reportPatientDues.
  ///
  /// In en, this message translates to:
  /// **'Patient dues'**
  String get reportPatientDues;

  /// A report of a committee: who has paid.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get reportPayments;

  /// A report: salaries of the month.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get reportPayroll;

  /// No description provided for @reportPlannedAndReal.
  ///
  /// In en, this message translates to:
  /// **'Planned and real'**
  String get reportPlannedAndReal;

  /// A report: all instalment plans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get reportPlans;

  /// A report: prices of groceries that went up or down.
  ///
  /// In en, this message translates to:
  /// **'Price changes'**
  String get reportPriceChanges;

  /// A report: how far each savings goal is.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get reportProgress;

  /// A report of a committee, round by round.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get reportRounds;

  /// No description provided for @reportRoutesAndBuses.
  ///
  /// In en, this message translates to:
  /// **'Routes and buses'**
  String get reportRoutesAndBuses;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// A report: what was sold, or invoiced.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get reportSales;

  /// No description provided for @reportSavedByMonth.
  ///
  /// In en, this message translates to:
  /// **'Saved by month'**
  String get reportSavedByMonth;

  /// A report of a shared trip or flat.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get reportSpending;

  /// No description provided for @reportsText.
  ///
  /// In en, this message translates to:
  /// **'The PDF opens with a summary table, then every account with its entries, running balance and totals. Your name and address from Settings appear in the header.'**
  String get reportsText;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports: all accounts'**
  String get reportsTitle;

  /// A report: how much of each product is left.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get reportStock;

  /// Above the one account the report is for.
  ///
  /// In en, this message translates to:
  /// **'Switch to this account'**
  String get reportSwitchOne;

  /// Above the accounts the report is for.
  ///
  /// In en, this message translates to:
  /// **'Switch to one of these accounts'**
  String get reportSwitchSome;

  /// A report: tax on the invoices.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get reportTax;

  /// A report: the flats and shops that are let or empty.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get reportUnits;

  /// No description provided for @reportUnknown.
  ///
  /// In en, this message translates to:
  /// **'No such report'**
  String get reportUnknown;

  /// No description provided for @reportUnknownText.
  ///
  /// In en, this message translates to:
  /// **'This address has no report. The reports of the open account are in the menu.'**
  String get reportUnknownText;

  /// A report: members who still have to pay.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get reportUnpaid;

  /// A report: how often each hall, tent or car was booked.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get reportUse;

  /// A report of a tailor: garments still to be made.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get reportWork;

  /// A button: puts back what a backup holds.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Restore 1 account} other{Restore {count} accounts}}'**
  String restoreAccounts(int count);

  /// Part of a list of facts about an account.
  ///
  /// In en, this message translates to:
  /// **'balance {amount}'**
  String restoreBalance(String amount);

  /// Follows "Nothing was restored:".
  ///
  /// In en, this message translates to:
  /// **'something changed meanwhile. Look at the list again'**
  String get restoreBooksChanged;

  /// Above the accounts of a backup.
  ///
  /// In en, this message translates to:
  /// **'{device, select, browser{Choose what to put back. A copy of everything in this browser is kept first, under Automatic backups. Accounts that are not ticked or not in this backup stay as they are.} computer{Choose what to put back. A copy of everything on this computer is kept first, under Automatic backups. Accounts that are not ticked or not in this backup stay as they are.} other{Choose what to put back. A copy of everything on this phone is kept first, under Automatic backups. Accounts that are not ticked or not in this backup stay as they are.}}'**
  String restoreChoose(String device);

  /// No description provided for @restoreComesBack.
  ///
  /// In en, this message translates to:
  /// **'It comes back by itself when you sign in.'**
  String get restoreComesBack;

  /// The values are codes of currencies, such as PKR.
  ///
  /// In en, this message translates to:
  /// **'It is in {now} now, and will be in {then} again. No amount is converted.'**
  String restoreCurrency(String now, String then);

  /// The value is the code of a currency, such as PKR.
  ///
  /// In en, this message translates to:
  /// **'It is in the currency of the device now, and will be in {then} again. No amount is converted.'**
  String restoreCurrencyFromDevice(String then);

  /// The value is the code of a currency, such as PKR.
  ///
  /// In en, this message translates to:
  /// **'It is in {now} now, and will be in the currency of the device again. No amount is converted.'**
  String restoreCurrencyToDevice(String now);

  /// Said when a restore is done.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account restored} other{{count} accounts restored}}'**
  String restoredAccounts(int count);

  /// A small mark on an account in a backup.
  ///
  /// In en, this message translates to:
  /// **'{device, select, browser{Deleted in this browser} computer{Deleted on this computer} other{Deleted on this phone}}'**
  String restoreDeleted(String device);

  /// No description provided for @restoredSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings restored'**
  String get restoredSettings;

  /// Lines of a cash book. The value shown is the count as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{shown} entries}}'**
  String restoreEntries(int count, String shown);

  /// The value shown is the count as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry will come back.} other{{shown} entries will come back.}}'**
  String restoreEntriesBack(int count, String shown);

  /// The value shown is the count as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry changed since will be as in the backup.} other{{shown} entries changed since will be as in the backup.}}'**
  String restoreEntriesChanged(int count, String shown);

  /// The value shown is the count as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry not in the backup will be removed. It can be put back from Recently deleted.} other{{shown} entries not in the backup will be removed. They can be put back from Recently deleted.}}'**
  String restoreEntriesGone(int count, String shown);

  /// The value shown is the count as it is written, and day such as "yesterday" or "5 Dec 2026".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry written since {day} will be removed. It can be put back from Recently deleted.} other{{shown} entries written since {day} will be removed. They can be put back from Recently deleted.}}'**
  String restoreEntriesGoneSince(int count, String shown, String day);

  /// The value is the reason, in the words of the phone.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String restoreFailed(String error);

  /// No description provided for @restoreFromFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get restoreFromFile;

  /// The value side is a list of facts, such as "12 entries, balance Rs 500, last change today".
  ///
  /// In en, this message translates to:
  /// **'{device, select, browser{In this browser: {side}} computer{On this computer: {side}} other{On this phone: {side}}}'**
  String restoreHere(String device, String side);

  /// The value is a list of facts, such as "12 entries, balance Rs 500, last change today".
  ///
  /// In en, this message translates to:
  /// **'In the backup: {side}'**
  String restoreIn(String side);

  /// Part of a list of facts about an account. The value is a day, such as "today" or "5 Dec 2026".
  ///
  /// In en, this message translates to:
  /// **'last change {day}'**
  String restoreLastChange(String day);

  /// No description provided for @restoreLeavesLines.
  ///
  /// In en, this message translates to:
  /// **'The lines it wrote in your cash books stay as they are.'**
  String get restoreLeavesLines;

  /// The value shown is the count as it is written, and account the name of an account.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of these entries is the line of a payment in {account}, which stays as it is.} other{{shown} of these entries are lines of payments in {account}, which stays as it is.}}'**
  String restoreLinesOf(int count, String shown, String account);

  /// A small mark on an account in a backup.
  ///
  /// In en, this message translates to:
  /// **'{device, select, browser{Not in this browser} computer{Not on this computer} other{Not on this phone}}'**
  String restoreMissing(String device);

  /// The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'It is named {name} now, and gets its old name back.'**
  String restoreNameBack(String name);

  /// A small mark on an account in a backup.
  ///
  /// In en, this message translates to:
  /// **'{device, select, browser{Newer in this browser} computer{Newer on this computer} other{Newer on this phone}}'**
  String restoreNewer(String device);

  /// A small mark on an account.
  ///
  /// In en, this message translates to:
  /// **'Newer in the backup'**
  String get restoreNewerBackup;

  /// No description provided for @restoreNewerText.
  ///
  /// In en, this message translates to:
  /// **'This backup was made with a newer version of Cash Flow. Update the app, then restore it.'**
  String get restoreNewerText;

  /// No description provided for @restoreNewerTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Cash Flow first'**
  String get restoreNewerTitle;

  /// No description provided for @restoreNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'This backup has no accounts.'**
  String get restoreNoAccounts;

  /// The value is the reason, in the words of the phone.
  ///
  /// In en, this message translates to:
  /// **'Nothing was restored: {error}'**
  String restoreNothing(String error);

  /// The value says what was restored, such as "2 accounts restored".
  ///
  /// In en, this message translates to:
  /// **'{done}, but not saved yet. Keep this page open for now.'**
  String restoreNotSaved(String done);

  /// No description provided for @restoreNotYours.
  ///
  /// In en, this message translates to:
  /// **'Somebody shares this one with you. Only its owner can restore it.'**
  String get restoreNotYours;

  /// A title. The value is a date and a time.
  ///
  /// In en, this message translates to:
  /// **'Backup of {date}'**
  String restoreOf(String date);

  /// No description provided for @restoreOnlyCategories.
  ///
  /// In en, this message translates to:
  /// **'Its categories and monthly limit will be as in the backup.'**
  String get restoreOnlyCategories;

  /// No description provided for @restoreOnlySettings.
  ///
  /// In en, this message translates to:
  /// **'Its settings will be as in the backup.'**
  String get restoreOnlySettings;

  /// No description provided for @restoreOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'Another Google account'**
  String get restoreOtherAccount;

  /// No description provided for @restoreOtherAccountText.
  ///
  /// In en, this message translates to:
  /// **'This backup belongs to another Google account. Sign in with that one to restore it.\n\nIf you deleted your Cash Flow account after making it, sign out, restore it, then sign in again.'**
  String get restoreOtherAccountText;

  /// Lines of an account that is not a cash book. The value shown is the count as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record} other{{shown} records}}'**
  String restoreRecords(int count, String shown);

  /// The value shown is the count as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record will come back.} other{{shown} records will come back.}}'**
  String restoreRecordsBack(int count, String shown);

  /// The value shown is the count as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record changed since will be as in the backup.} other{{shown} records changed since will be as in the backup.}}'**
  String restoreRecordsChanged(int count, String shown);

  /// The value shown is the count as it is written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record not in the backup will be removed. The copy that is kept first still has it.} other{{shown} records not in the backup will be removed. The copy that is kept first still has them.}}'**
  String restoreRecordsGone(int count, String shown);

  /// The value shown is the count as it is written, and day such as "yesterday" or "5 Dec 2026".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record written since {day} will be removed. The copy that is kept first still has it.} other{{shown} records written since {day} will be removed. The copy that is kept first still has them.}}'**
  String restoreRecordsGoneSince(int count, String shown, String day);

  /// A small mark on an account.
  ///
  /// In en, this message translates to:
  /// **'The same'**
  String get restoreSame;

  /// A choice: the settings are put back as well.
  ///
  /// In en, this message translates to:
  /// **'Settings too'**
  String get restoreSettings;

  /// No description provided for @restoreSettingsText.
  ///
  /// In en, this message translates to:
  /// **'Your name, address and phone, the currency, how numbers are shown, the first day of the week and the theme.'**
  String get restoreSettingsText;

  /// No description provided for @restoreSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google and your books come back by themselves. Use the Google account they belong to: another one cannot save them online.'**
  String get restoreSignIn;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Restore the settings'**
  String get restoreTheSettings;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get restoreTitle;

  /// The value shown is the count as it is written, and account the name of an account.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transfer will change in {account} too, which has the other half.} other{{shown} transfers will change in {account} too, which has the other half.}}'**
  String restoreTransfersBoth(int count, String shown, String account);

  /// The value shown is the count as it is written, and account the name of an account.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transfer will change here only: you can only view {account}, which has the other half.} other{{shown} transfers will change here only: you can only view {account}, which has the other half.}}'**
  String restoreTransfersHere(int count, String shown, String account);

  /// The value is the reason, in the words of the phone.
  ///
  /// In en, this message translates to:
  /// **'It could not be undone: {error}'**
  String restoreUndoFailed(String error);

  /// No description provided for @restoreUndone.
  ///
  /// In en, this message translates to:
  /// **'Everything is as it was before the restore'**
  String get restoreUndone;

  /// No description provided for @restoreUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This backup cannot be read'**
  String get restoreUnreadable;

  /// No description provided for @restoreWhose.
  ///
  /// In en, this message translates to:
  /// **'This backup does not say whose it is. Restore it only if these are your own books.'**
  String get restoreWhose;

  /// What somebody may do in a shared account.
  ///
  /// In en, this message translates to:
  /// **'Can edit'**
  String get roleEditor;

  /// No description provided for @roleEditorText.
  ///
  /// In en, this message translates to:
  /// **'Add, change and delete entries. Every change is logged with the previous value.'**
  String get roleEditorText;

  /// No description provided for @roleHelp.
  ///
  /// In en, this message translates to:
  /// **'What each role can do'**
  String get roleHelp;

  /// The name of a role and a sentence about what it may do, such as "Can edit. Add, change and delete entries."
  ///
  /// In en, this message translates to:
  /// **'{role}. {text}'**
  String roleMeans(String role, String text);

  /// What somebody is in a shared account.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleViewerText.
  ///
  /// In en, this message translates to:
  /// **'See every entry, the totals, reports and the change history, but cannot change anything.'**
  String get roleViewerText;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// A button in a narrow row.
  ///
  /// In en, this message translates to:
  /// **'Save & continue'**
  String get saveAndContinue;

  /// A button in a narrow row.
  ///
  /// In en, this message translates to:
  /// **'Save & exit'**
  String get saveAndExit;

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @saveAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Save as PDF'**
  String get saveAsPdf;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// Said when something is saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @saveNot.
  ///
  /// In en, this message translates to:
  /// **'Do not save'**
  String get saveNot;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchClose.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get searchClose;

  /// A heading above types of accounts.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get sectionBusiness;

  /// A heading above types of accounts: for oneself, not for a business.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get sectionPersonal;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsCurrencyText.
  ///
  /// In en, this message translates to:
  /// **'For books with no currency of their own. Type to search by name or code'**
  String get settingsCurrencyText;

  /// A heading: what is kept on the device.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// A heading: the name and address of the person.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfile;

  /// Nothing is owed any more.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settled;

  /// A button: lets other people into an account.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareAccount.
  ///
  /// In en, this message translates to:
  /// **'Share account'**
  String get shareAccount;

  /// No description provided for @shareConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect with Google to share'**
  String get shareConnect;

  /// On an account: other people have it too.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get shared;

  /// In place of the name of an account that is not known.
  ///
  /// In en, this message translates to:
  /// **'A shared account'**
  String get sharedAccount;

  /// No description provided for @sharedByYou.
  ///
  /// In en, this message translates to:
  /// **'People you shared with'**
  String get sharedByYou;

  /// Part of a list of facts about an account.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry by you} other{{count} entries by you}}'**
  String sharedByYouEntries(int count);

  /// Part of a list of facts about an account, with the day of the last entry.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry by you, last {date}} other{{count} entries by you, last {date}}}'**
  String sharedByYouEntriesLast(int count, String date);

  /// No description provided for @sharedByYouNone.
  ///
  /// In en, this message translates to:
  /// **'You have not shared an account yet. Open Accounts, choose one, then Share, and invite someone by their Gmail address or a QR code.'**
  String get sharedByYouNone;

  /// The value is the name of the person who owns the account.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String sharedFrom(String name);

  /// In place of a name that is not known.
  ///
  /// In en, this message translates to:
  /// **'From the owner'**
  String get sharedFromOwner;

  /// No description provided for @sharedNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet.'**
  String get sharedNoAccounts;

  /// Part of a list of facts about a person.
  ///
  /// In en, this message translates to:
  /// **'no entries yet'**
  String get sharedNoneByThem;

  /// Part of a list of facts about an account.
  ///
  /// In en, this message translates to:
  /// **'no entries by you yet'**
  String get sharedNoneByYou;

  /// No description provided for @sharedOnlyYou.
  ///
  /// In en, this message translates to:
  /// **'Only you'**
  String get sharedOnlyYou;

  /// No description provided for @sharedWithOthers.
  ///
  /// In en, this message translates to:
  /// **'Shared with others'**
  String get sharedWithOthers;

  /// No description provided for @sharedWithYou.
  ///
  /// In en, this message translates to:
  /// **'Shared with you'**
  String get sharedWithYou;

  /// That person can already open this account.
  ///
  /// In en, this message translates to:
  /// **'They already have access'**
  String get shareEmailHas;

  /// No description provided for @shareEmailOwn.
  ///
  /// In en, this message translates to:
  /// **'That is your own address'**
  String get shareEmailOwn;

  /// No description provided for @shareEmailWrong.
  ///
  /// In en, this message translates to:
  /// **'Type an email address, like ali.khan@gmail.com'**
  String get shareEmailWrong;

  /// The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'You are offline: your books are saved only on this device. To share \"{account}\", sign in with Google. Your books are then saved online, so they are not lost, and the people you share with see every entry.'**
  String shareOffline(String account);

  /// No description provided for @shareSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to share this account. The people you share it with sign in too, and see every entry on their phone or the web. Your books are also saved online, so they are not lost.'**
  String get shareSignIn;

  /// The page about who has an account.
  ///
  /// In en, this message translates to:
  /// **'Sharing'**
  String get sharing;

  /// No description provided for @sharingCheck.
  ///
  /// In en, this message translates to:
  /// **'Check for changes'**
  String get sharingCheck;

  /// No description provided for @sidebarCloseKeys.
  ///
  /// In en, this message translates to:
  /// **'Close sidebar (Ctrl+B)'**
  String get sidebarCloseKeys;

  /// No description provided for @sidebarOpen.
  ///
  /// In en, this message translates to:
  /// **'Open sidebar'**
  String get sidebarOpen;

  /// No description provided for @sidebarOpenKeys.
  ///
  /// In en, this message translates to:
  /// **'Open sidebar (Ctrl+B)'**
  String get sidebarOpenKeys;

  /// No description provided for @sidebarResize.
  ///
  /// In en, this message translates to:
  /// **'Drag to resize, double-click to reset'**
  String get sidebarResize;

  /// On a paper, under a line to sign on.
  ///
  /// In en, this message translates to:
  /// **'Signature and date'**
  String get signatureAndDate;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in with Google. Check the connection and try again.'**
  String get signInFailed;

  /// Read out by a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Signing in'**
  String get signingIn;

  /// No description provided for @signInNotOnDesktop.
  ///
  /// In en, this message translates to:
  /// **'Sign in on the web or the Android app. This desktop app keeps its books on this device.'**
  String get signInNotOnDesktop;

  /// No description provided for @signInNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Cloud sign-in is not set up in this build yet'**
  String get signInNotSetUp;

  /// In the small window of the browser, until Google's own page is there.
  ///
  /// In en, this message translates to:
  /// **'Opening Google…'**
  String get signInOpening;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutLock.
  ///
  /// In en, this message translates to:
  /// **'App lock is turned off.'**
  String get signOutLock;

  /// Asked before signing out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change has not reached the cloud yet and will be lost if this device is offline.} other{{count} changes have not reached the cloud yet and will be lost if this device is offline.}}'**
  String signOutLost(int count);

  /// No description provided for @signOutText.
  ///
  /// In en, this message translates to:
  /// **'Your books stay in the cloud and come back when you sign in again. The copy on this device is removed.'**
  String get signOutText;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// The size of a file in kilobytes.
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String sizeKb(String size);

  /// The size of a file in megabytes.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String sizeMb(String size);

  /// A button: ends the walkthrough.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// In place of the name of a person that is not known.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get someone;

  /// A small mark on a type of account that cannot be opened yet.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get soon;

  /// Notes in the order of the alphabet.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get sortAToZ;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// The newest entry first.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// The oldest entry first.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get sortOldest;

  /// Beside "Newest" and "Oldest".
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get sortOrder;

  /// Notes in the order of the alphabet, from its end.
  ///
  /// In en, this message translates to:
  /// **'Z to A'**
  String get sortZToA;

  /// Such as "2 of 5": the second of five reminders.
  ///
  /// In en, this message translates to:
  /// **'{at} of {count}'**
  String stepOf(int at, int count);

  /// On a receipt: what is not paid yet.
  ///
  /// In en, this message translates to:
  /// **'Still outstanding'**
  String get stillOutstanding;

  /// Money that has not come in.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get stillOwed;

  /// A button: ends sending reminders one after the other.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// The label of a figure: all money that came in.
  ///
  /// In en, this message translates to:
  /// **'Cash in'**
  String get sumIn;

  /// A heading in a printed report.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// Above the sum of what is in all accounts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Net balance across {count} accounts}}'**
  String summaryBalance(int count);

  /// How many entries an account has, and the day of the last one.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} entries, last on {date}}}'**
  String summaryEntries(int count, String date);

  /// The value is a number, such as 45.
  ///
  /// In en, this message translates to:
  /// **'Cash out is {percent}% of all money moved'**
  String summaryShare(String percent);

  /// The label of a figure: all money that went out.
  ///
  /// In en, this message translates to:
  /// **'Cash out'**
  String get sumOut;

  /// No description provided for @syncDone.
  ///
  /// In en, this message translates to:
  /// **'Synced to the cloud'**
  String get syncDone;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline, saved on this device'**
  String get syncOffline;

  /// Changes to the books that are not saved online yet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Offline, 1 change waiting} other{Offline, {count} changes waiting}}'**
  String syncOfflineWaiting(int count);

  /// No description provided for @syncPaused.
  ///
  /// In en, this message translates to:
  /// **'Sync paused, tap for details'**
  String get syncPaused;

  /// No description provided for @syncRunning.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncRunning;

  /// Changes to the books that are not saved online yet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change to sync} other{{count} changes to sync}}'**
  String syncToSend(int count);

  /// Under the name of the app.
  ///
  /// In en, this message translates to:
  /// **'All in one finance and expense management solution'**
  String get tagline;

  /// An SMS.
  ///
  /// In en, this message translates to:
  /// **'Text message'**
  String get textMessage;

  /// At the end of a receipt.
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get thankYou;

  /// A day of every month, inside a sentence: "due on the 5th".
  ///
  /// In en, this message translates to:
  /// **'{day, select, 1{the 1st} 2{the 2nd} 3{the 3rd} 21{the 21st} 22{the 22nd} 23{the 23rd} other{the {day}th}}'**
  String theDay(String day);

  /// Of every month, inside a sentence: "due on the last day".
  ///
  /// In en, this message translates to:
  /// **'the last day'**
  String get theLastDay;

  /// A choice: dark colours.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// A choice: light colours.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// A choice: light or dark, as the phone is.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// A report, and the name of the month that is running.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get thisYear;

  /// The head of a column: the time of day.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// It is not due yet.
  ///
  /// In en, this message translates to:
  /// **'To come'**
  String get toCome;

  /// A heading in a list, and a day on a line of its own.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// Inside a sentence, such as "last change today".
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get todayInside;

  /// A day.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// Before a sum.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @totalCashIn.
  ///
  /// In en, this message translates to:
  /// **'Total Cash In'**
  String get totalCashIn;

  /// No description provided for @totalCashOut.
  ///
  /// In en, this message translates to:
  /// **'Total Cash Out'**
  String get totalCashOut;

  /// In a table: the total in one currency, such as PKR.
  ///
  /// In en, this message translates to:
  /// **'Total {currency}'**
  String totalOf(String currency);

  /// On a receipt.
  ///
  /// In en, this message translates to:
  /// **'Total received'**
  String get totalReceived;

  /// A notification, when the app was not opened for some days.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget to track your expenses'**
  String get trackNote;

  /// No description provided for @trackNoteAsk.
  ///
  /// In en, this message translates to:
  /// **'Remind me to track my expenses'**
  String get trackNoteAsk;

  /// In Settings, under "Remind me to track my expenses".
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{When you have not opened the app for 1 day} other{When you have not opened the app for {days} days}}'**
  String trackNoteText(int days);

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @transactionsAll.
  ///
  /// In en, this message translates to:
  /// **'All transactions'**
  String get transactionsAll;

  /// No description provided for @transactionsNone.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get transactionsNone;

  /// No description provided for @transactionsNoneText.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches this period and filter.'**
  String get transactionsNoneText;

  /// No description provided for @transactionsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes or account'**
  String get transactionsSearchHint;

  /// The page that moves money between two accounts, and its button.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// The two are names of accounts.
  ///
  /// In en, this message translates to:
  /// **'Moved {amount} from {from} to {to}'**
  String transferDone(String amount, String from, String to);

  /// The account the money leaves.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get transferFrom;

  /// No description provided for @transferMoney.
  ///
  /// In en, this message translates to:
  /// **'Transfer money'**
  String get transferMoney;

  /// No description provided for @transferNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'You need two accounts'**
  String get transferNeedsTwo;

  /// No description provided for @transferNeedsTwoText.
  ///
  /// In en, this message translates to:
  /// **'Create another account to move money between them.'**
  String get transferNeedsTwoText;

  /// The value is the code of a currency, such as PKR.
  ///
  /// In en, this message translates to:
  /// **'No other account is in {currency}. To move money between two currencies, write a Cash Out in one account and a Cash In in the other, each with its own amount.'**
  String transferNoOther(String currency);

  /// Saved as the note of an entry. The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'Transfer from {account}'**
  String transferNoteFrom(String account);

  /// Saved as the note of an entry. The value is the name of an account.
  ///
  /// In en, this message translates to:
  /// **'Transfer to {account}'**
  String transferNoteTo(String account);

  /// The value is the code of a currency, such as PKR.
  ///
  /// In en, this message translates to:
  /// **'Only accounts in {currency} are listed. To move money between two currencies, write a Cash Out in one account and a Cash In in the other, each with its own amount.'**
  String transferOnlySame(String currency);

  /// No description provided for @transferPutBack.
  ///
  /// In en, this message translates to:
  /// **'Transfer put back'**
  String get transferPutBack;

  /// No description provided for @transferSameAccount.
  ///
  /// In en, this message translates to:
  /// **'Pick two different accounts'**
  String get transferSameAccount;

  /// Read out and shown on the button that changes the two accounts round.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get transferSwap;

  /// No description provided for @transferText.
  ///
  /// In en, this message translates to:
  /// **'Records a Cash Out in the first account and a Cash In in the second. Editing or deleting one side updates the other.'**
  String get transferText;

  /// The account the money goes to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get transferTo;

  /// No description provided for @transferTwoCurrencies.
  ///
  /// In en, this message translates to:
  /// **'These two accounts are in different currencies'**
  String get transferTwoCurrencies;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// A button: turns off what the text above says.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get turnOff;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Bills, To-do and Subscriptions'**
  String get typeBills;

  /// No description provided for @typeBillsText.
  ///
  /// In en, this message translates to:
  /// **'Bills that come again, and things to buy, collect or pay, with a reminder'**
  String get typeBillsText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Bookings and Rentals'**
  String get typeBookings;

  /// No description provided for @typeBookingsText.
  ///
  /// In en, this message translates to:
  /// **'Whole hires by date: a hall, tents, a car or a bus'**
  String get typeBookingsText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Bus Fare'**
  String get typeBus;

  /// No description provided for @typeBusText.
  ///
  /// In en, this message translates to:
  /// **'Seats sold by day and trip, with a ticket for each passenger'**
  String get typeBusText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Clinic'**
  String get typeClinic;

  /// No description provided for @typeClinicText.
  ///
  /// In en, this message translates to:
  /// **'Patients by day, fees collected and each doctor\'s share'**
  String get typeClinicText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Committee'**
  String get typeCommittee;

  /// No description provided for @typeCommitteeText.
  ///
  /// In en, this message translates to:
  /// **'Group savings: everyone pays each round, one member takes the pot'**
  String get typeCommitteeText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Debt Tracker'**
  String get typeDebt;

  /// No description provided for @typeDebtText.
  ///
  /// In en, this message translates to:
  /// **'Money lent and borrowed, person by person'**
  String get typeDebtText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Expense Tracker'**
  String get typeExpense;

  /// No description provided for @typeExpenseText.
  ///
  /// In en, this message translates to:
  /// **'A cash book: money in and money out'**
  String get typeExpenseText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Fee Collection'**
  String get typeFees;

  /// No description provided for @typeFeesText.
  ///
  /// In en, this message translates to:
  /// **'An academy, tuition or gym with monthly fees'**
  String get typeFeesText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Grocery and Ration'**
  String get typeGrocery;

  /// No description provided for @typeGroceryText.
  ///
  /// In en, this message translates to:
  /// **'The month\'s ration list, bought against a budget'**
  String get typeGroceryText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Group Expenses'**
  String get typeGroup;

  /// No description provided for @typeGroupText.
  ///
  /// In en, this message translates to:
  /// **'A trip, shared flat or dinner split between people'**
  String get typeGroupText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Instalment Plans'**
  String get typeInstalments;

  /// No description provided for @typeInstalmentsText.
  ///
  /// In en, this message translates to:
  /// **'Goods or money on instalments, with who is due and who is late'**
  String get typeInstalmentsText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get typeInvoices;

  /// No description provided for @typeInvoicesText.
  ///
  /// In en, this message translates to:
  /// **'Bills for work or goods, with payments and who is late'**
  String get typeInvoicesText;

  /// In the list of accounts, where its type stands.
  ///
  /// In en, this message translates to:
  /// **'Needs a newer app'**
  String get typeNeedsNewer;

  /// In the list of accounts, where its type stands.
  ///
  /// In en, this message translates to:
  /// **'Project, no longer opens'**
  String get typeProjectGone;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Rent and Tenants'**
  String get typeRent;

  /// No description provided for @typeRentText.
  ///
  /// In en, this message translates to:
  /// **'Properties rented out, month by month'**
  String get typeRentText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Savings Goal'**
  String get typeSavings;

  /// No description provided for @typeSavingsText.
  ///
  /// In en, this message translates to:
  /// **'Saving towards a target amount by a date'**
  String get typeSavingsText;

  /// In the list of accounts: its type, such as "Shop", and that other people have it too.
  ///
  /// In en, this message translates to:
  /// **'{type}  ·  Shared'**
  String typeShared(String type);

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get typeShop;

  /// No description provided for @typeShopText.
  ///
  /// In en, this message translates to:
  /// **'A point of sale with products, barcodes and stock'**
  String get typeShopText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Staff and Salary'**
  String get typeStaff;

  /// No description provided for @typeStaffText.
  ///
  /// In en, this message translates to:
  /// **'Employees, advances and monthly pay'**
  String get typeStaffText;

  /// A type of account.
  ///
  /// In en, this message translates to:
  /// **'Tailor'**
  String get typeTailor;

  /// No description provided for @typeTailorText.
  ///
  /// In en, this message translates to:
  /// **'Customers\' measurements, orders and delivery days'**
  String get typeTailorText;

  /// A button: takes back what was just deleted.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// A unit.
  ///
  /// In en, this message translates to:
  /// **'Kilogram'**
  String get unitKg;

  /// Short for a kilogram, after a number.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKgShort;

  /// A unit.
  ///
  /// In en, this message translates to:
  /// **'Litre'**
  String get unitLitre;

  /// Short for a litre, after a number.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get unitLitreShort;

  /// A unit.
  ///
  /// In en, this message translates to:
  /// **'Pack'**
  String get unitPack;

  /// Short for a pack, after a number.
  ///
  /// In en, this message translates to:
  /// **'pack'**
  String get unitPackShort;

  /// A unit.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get unitPiece;

  /// Short for a piece, after a number.
  ///
  /// In en, this message translates to:
  /// **'pc'**
  String get unitPieceShort;

  /// In the phone's own question for a fingerprint or its lock.
  ///
  /// In en, this message translates to:
  /// **'Open Cash Flow'**
  String get unlockReason;

  /// No description provided for @updateNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Cash Flow to open this account'**
  String get updateNoticeTitle;

  /// The value is a type of account, such as "Bus Fare".
  ///
  /// In en, this message translates to:
  /// **'This account is a {type}, which this version of the app cannot open yet. Its data is safe and stays as it is. Update the app to open it.'**
  String updateNoticeTyped(String type);

  /// No description provided for @updateNoticeUnknown.
  ///
  /// In en, this message translates to:
  /// **'This account is made with a newer version of Cash Flow, which this version of the app cannot open yet. Its data is safe and stays as it is. Update the app to open it.'**
  String get updateNoticeUnknown;

  /// No description provided for @updateReady.
  ///
  /// In en, this message translates to:
  /// **'A new version of Cash Flow is ready'**
  String get updateReady;

  /// Whether a backup was saved: yes or no.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get usageBackupSaved;

  /// No description provided for @usageCounting.
  ///
  /// In en, this message translates to:
  /// **'Counting users per country'**
  String get usageCounting;

  /// No description provided for @usageCrashText.
  ///
  /// In en, this message translates to:
  /// **'A crash report holds the kind of error, the place in the code, the version of the app and the device type, and on Android the phone\'s model and Android version. It has no ID.'**
  String get usageCrashText;

  /// No description provided for @usageDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this information'**
  String get usageDelete;

  /// No description provided for @usageDeletedText.
  ///
  /// In en, this message translates to:
  /// **'This device no longer sends information for counting users per country.'**
  String get usageDeletedText;

  /// No description provided for @usageDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete. Check the connection and try again.'**
  String get usageDeleteFailed;

  /// No description provided for @usageDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'Also stops this device sending it, and turns the switch off'**
  String get usageDeleteHint;

  /// No description provided for @usageDeleteText.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from the cloud together with the usage counts, and this device will stop sending both, and crash reports too. Your accounts and entries are not affected.'**
  String get usageDeleteText;

  /// No description provided for @usageDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this information?'**
  String get usageDeleteTitle;

  /// The kind of device, such as Android or web.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get usageDevice;

  /// What was done the first time the app was opened.
  ///
  /// In en, this message translates to:
  /// **'First run'**
  String get usageFirstRun;

  /// No description provided for @usageIconShortcut.
  ///
  /// In en, this message translates to:
  /// **'Icon shortcut'**
  String get usageIconShortcut;

  /// No description provided for @usageNoneYet.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get usageNoneYet;

  /// No description provided for @usageNotCounted.
  ///
  /// In en, this message translates to:
  /// **'Not counted'**
  String get usageNotCounted;

  /// No description provided for @usageNotDetected.
  ///
  /// In en, this message translates to:
  /// **'Not detected'**
  String get usageNotDetected;

  /// The privacy policy says the same at more length.
  ///
  /// In en, this message translates to:
  /// **'To count users and find faults, Cash Flow sends a random ID, your country, currency and device type, a few counts of how the app is used, and a crash report when something breaks. Never your name, amounts or entries. You can turn this off or delete it in Settings.'**
  String get usageNote;

  /// No description provided for @usageNothingWritten.
  ///
  /// In en, this message translates to:
  /// **'Nothing was written'**
  String get usageNothingWritten;

  /// No description provided for @usageNoticeText.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow now also sends a crash report when something breaks, and a few counts of how the app is used: its version, your language, whether you are signed in, which account types you opened, which walkthroughs you finished or skipped, whether you saved a backup, and whether you used a shortcut on the app\'s icon.\n\nNever your name, amounts or entries.\n\nYou can see the counts, and turn this off at any time, in Settings under Usage statistics.'**
  String get usageNoticeText;

  /// No description provided for @usageNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Help find faults'**
  String get usageNoticeTitle;

  /// No description provided for @usageNotKnown.
  ///
  /// In en, this message translates to:
  /// **'Not known'**
  String get usageNotKnown;

  /// No description provided for @usageNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet: only this, never your name or entries.'**
  String get usageNotSent;

  /// The shortcut on the app's icon was not used.
  ///
  /// In en, this message translates to:
  /// **'Not used'**
  String get usageNotUsed;

  /// No description provided for @usageRandomId.
  ///
  /// In en, this message translates to:
  /// **'Random ID'**
  String get usageRandomId;

  /// No description provided for @usageSent.
  ///
  /// In en, this message translates to:
  /// **'Sent: only this, never your name or entries.'**
  String get usageSent;

  /// Whether the person is signed in: yes or no.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get usageSignedIn;

  /// No description provided for @usageSomethingWritten.
  ///
  /// In en, this message translates to:
  /// **'Something was written'**
  String get usageSomethingWritten;

  /// No description provided for @usageStatistics.
  ///
  /// In en, this message translates to:
  /// **'Usage statistics'**
  String get usageStatistics;

  /// No description provided for @usageSwitch.
  ///
  /// In en, this message translates to:
  /// **'Send crash reports and usage counts'**
  String get usageSwitch;

  /// No description provided for @usageSwitchDeleted.
  ///
  /// In en, this message translates to:
  /// **'Off since you deleted this information. Turning it on also sends your random ID, country, currency and device type again.'**
  String get usageSwitchDeleted;

  /// No description provided for @usageSwitchText.
  ///
  /// In en, this message translates to:
  /// **'To find faults and see how the app is used. Never your name, amounts or entries.'**
  String get usageSwitchText;

  /// The types of accounts that were opened.
  ///
  /// In en, this message translates to:
  /// **'Types opened'**
  String get usageTypesOpened;

  /// The shortcut on the app's icon was used.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get usageUsed;

  /// A count that is sent: how many guides were finished.
  ///
  /// In en, this message translates to:
  /// **'Walkthroughs'**
  String get usageWalkthroughs;

  /// Of the app.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// A button and a title.
  ///
  /// In en, this message translates to:
  /// **'Watch the video'**
  String get videoWatch;

  /// What somebody may do in an account that is shared with them.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get viewOnly;

  /// No description provided for @viewOnlyAccount.
  ///
  /// In en, this message translates to:
  /// **'You can only view this account.'**
  String get viewOnlyAccount;

  /// No description provided for @viewOnlyShared.
  ///
  /// In en, this message translates to:
  /// **'View only: shared with you'**
  String get viewOnlyShared;

  /// No description provided for @weekStart.
  ///
  /// In en, this message translates to:
  /// **'Week starts on'**
  String get weekStart;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get welcomeContinue;

  /// One of four reasons to sign in with Google.
  ///
  /// In en, this message translates to:
  /// **'See the same data on all your devices'**
  String get welcomeDevices;

  /// One of four reasons to sign in with Google.
  ///
  /// In en, this message translates to:
  /// **'Keep your data after reinstalling the app or changing your phone'**
  String get welcomeKeep;

  /// No description provided for @welcomeLater.
  ///
  /// In en, this message translates to:
  /// **'Google can be connected later via side menu'**
  String get welcomeLater;

  /// The label of a field.
  ///
  /// In en, this message translates to:
  /// **'Name or business name'**
  String get welcomeName;

  /// One of four reasons to sign in with Google.
  ///
  /// In en, this message translates to:
  /// **'Get a notification when someone adds, changes or removes an entry in a shared account'**
  String get welcomeNotify;

  /// A button: use the app without signing in.
  ///
  /// In en, this message translates to:
  /// **'Continue offline'**
  String get welcomeOffline;

  /// No description provided for @welcomeOfflineText.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow works offline. Your entries are saved only on this device.'**
  String get welcomeOfflineText;

  /// One of four reasons to sign in with Google.
  ///
  /// In en, this message translates to:
  /// **'Share an account and work on it with friends and family'**
  String get welcomeShare;

  /// Above the four reasons to sign in with Google.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to:'**
  String get welcomeSignInTo;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Cash Flow'**
  String get welcomeTitle;

  /// What was done, such as "Ali added Cash In Rs 500", and the note of that entry.
  ///
  /// In en, this message translates to:
  /// **'{what}: {note}'**
  String withNote(String what, String note);

  /// An amount, and words such as "Rs 500 more".
  ///
  /// In en, this message translates to:
  /// **'By this day last month you had spent {before}. This month is {than}.'**
  String wordsByDay(String before, String than);

  /// The value is an amount.
  ///
  /// In en, this message translates to:
  /// **'By this day last month you had spent {before}. This month is the same.'**
  String wordsByDaySame(String before);

  /// What comes back every month: its note, the amount, and the day of the month.
  ///
  /// In en, this message translates to:
  /// **'{note}, about {amount}, around the {day, select, 1{1st} 2{2nd} 3{3rd} 21{21st} 22{22nd} 23{23rd} 31{31st} other{{day}th}}'**
  String wordsComesBack(String note, String amount, String day);

  /// The days that have an entry.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You recorded on 1 day this month.} other{You recorded on {count} days this month.}}'**
  String wordsDays(int count);

  /// Compares two amounts, and is put into sentences such as "This month is Rs 500 less."
  ///
  /// In en, this message translates to:
  /// **'{amount} less'**
  String wordsLess(String amount);

  /// The value month is a name such as December.
  ///
  /// In en, this message translates to:
  /// **'In {month} you received {cashIn} and spent {cashOut}. {left} is left over.'**
  String wordsMonthLeft(String month, String cashIn, String cashOut, String left);

  /// The value month is a name such as December.
  ///
  /// In en, this message translates to:
  /// **'In {month} you received {cashIn} and spent {cashOut}. That is {over} more than came in.'**
  String wordsMonthOver(String month, String cashIn, String cashOut, String over);

  /// Compares two amounts, and is put into sentences such as "This month is Rs 500 more."
  ///
  /// In en, this message translates to:
  /// **'{amount} more'**
  String wordsMore(String amount);

  /// The value name is a category or a note, such as Food.
  ///
  /// In en, this message translates to:
  /// **'Most went to {name}: {amount}.'**
  String wordsMost(String name, String amount);

  /// No description provided for @wordsNoCashIn.
  ///
  /// In en, this message translates to:
  /// **'No cash in this month yet'**
  String get wordsNoCashIn;

  /// No description provided for @wordsNothingByDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing spent by this day last month'**
  String get wordsNothingByDay;

  /// Under what was kept of it.
  ///
  /// In en, this message translates to:
  /// **'Of {amount} cash in'**
  String wordsOfCashIn(String amount);

  /// No description provided for @wordsSameByDay.
  ///
  /// In en, this message translates to:
  /// **'The same as by this day last month'**
  String get wordsSameByDay;

  /// More went out than came in.
  ///
  /// In en, this message translates to:
  /// **'{amount} short'**
  String wordsShort(String amount);

  /// The value is words such as "Rs 500 more".
  ///
  /// In en, this message translates to:
  /// **'{than} than by this day last month'**
  String wordsThanByDay(String than);

  /// Two amounts, and words such as "Rs 500 more".
  ///
  /// In en, this message translates to:
  /// **'Last 7 days: {last}. A usual week: {usual}. That is {than}.'**
  String wordsWeek(String last, String usual, String than);

  /// Two amounts.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days: {last}. A usual week: {usual}. That is the same.'**
  String wordsWeekSame(String last, String usual);

  /// No description provided for @yearStart.
  ///
  /// In en, this message translates to:
  /// **'Year starts in'**
  String get yearStart;

  /// Yearly and This year are choices of a period in the app.
  ///
  /// In en, this message translates to:
  /// **'For Yearly, This year and the yearly reports'**
  String get yearStartText;

  /// In a line of facts, after a colon.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get yes;

  /// A heading in a list, and a day on a line of its own.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// Inside a sentence, such as "last change yesterday".
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get yesterdayInside;

  /// Stands for the person who uses the app, where their name would be.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;
}

class _SharedTextsDelegate extends LocalizationsDelegate<SharedTexts> {
  const _SharedTextsDelegate();

  @override
  Future<SharedTexts> load(Locale locale) {
    return SynchronousFuture<SharedTexts>(lookupSharedTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_SharedTextsDelegate old) => false;
}

SharedTexts lookupSharedTexts(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return SharedTextsEn();
  }

  throw FlutterError(
    'SharedTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
