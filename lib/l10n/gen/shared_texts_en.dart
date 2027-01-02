// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'shared_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SharedTextsEn extends SharedTexts {
  SharedTextsEn([String locale = 'en']) : super(locale);

  @override
  String get accept => 'Accept';

  @override
  String get account => 'Account';

  @override
  String get accountAddOne => 'Add an account';

  @override
  String get accountDeletePlain => 'The account will be removed.';

  @override
  String get accountDeleteShared => 'The account will be removed, also for the people it is shared with.';

  @override
  String get accountDeleteText => 'The account and all of its entries will be removed.';

  @override
  String get accountDeleteThis => 'Delete this account';

  @override
  String accountDeleteTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String accountEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
    );
    return '$_temp0';
  }

  @override
  String get accountFirstName => 'Personal';

  @override
  String accountGone(String outcome) {
    return 'This account is no longer here. $outcome';
  }

  @override
  String get accountName => 'Account name';

  @override
  String get accountNameMissing => 'Give the account a name';

  @override
  String get accountNew => 'New account';

  @override
  String get accountNewText => 'Select which type of account you want to open.';

  @override
  String get accountNoMatch => 'No accounts match.';

  @override
  String get accountOpenAnother => 'Open another account';

  @override
  String get accountOpenNow => 'Open now';

  @override
  String accountPillHint(String account, String type) {
    return '$account\n$type';
  }

  @override
  String accountPillHintViewOnly(String account, String type) {
    return '$account\n$type, view only';
  }

  @override
  String get accountRename => 'Rename account';

  @override
  String accountReport(String account) {
    return '$account report';
  }

  @override
  String get accounts => 'Accounts';

  @override
  String get accountsAll => 'All accounts';

  @override
  String get accountSearchHint => 'Search accounts';

  @override
  String get accountsReorder => 'Drag to reorder. Share an account by email or QR code to let others follow it.';

  @override
  String get accountSummary => 'Account summary';

  @override
  String get accountSwitchOrAdd => 'Switch or add account';

  @override
  String get accountThis => 'This account';

  @override
  String get accountTypeHintMouse => 'Point at a type to read what it is for.';

  @override
  String get accountTypeHintTouch => 'Touch and hold a type to read what it is for.';

  @override
  String accountTypeSoon(String type) {
    return '$type, coming soon';
  }

  @override
  String accountTypeSoonText(String type) {
    return '$type is coming soon, in a later update of Cash Flow.';
  }

  @override
  String accountViewOnlyNow(String outcome) {
    return 'You can only view this account now. $outcome';
  }

  @override
  String get activityLog => 'Activity log';

  @override
  String get activityNone => 'No activity yet';

  @override
  String get activityNoneText => 'Adds, edits and deletes will be listed here.';

  @override
  String get adChoices => 'Ad privacy choices';

  @override
  String get adChoicesText => 'Change what you agreed to for ads';

  @override
  String get add => 'Add';

  @override
  String get addAccount => 'Add account';

  @override
  String get address => 'Address';

  @override
  String get all => 'All';

  @override
  String get allTime => 'All time';

  @override
  String get amount => 'Amount';

  @override
  String get amountAboveZero => 'Enter an amount greater than zero';

  @override
  String get amountAboveZeroStop => 'Enter an amount greater than zero.';

  @override
  String amountAsUsual(String amount) {
    return '$amount, as usual';
  }

  @override
  String amountBetween(String from, String to) {
    return '$from to $to';
  }

  @override
  String get amountFrom => 'From';

  @override
  String amountLeft(String amount) {
    return '$amount left';
  }

  @override
  String get amountLessThanFrom => 'Less than From';

  @override
  String amountOrLess(String amount) {
    return '$amount or less';
  }

  @override
  String amountOrMore(String amount) {
    return '$amount or more';
  }

  @override
  String get amountRange => 'Amount range';

  @override
  String get amountRangeShow => 'Show';

  @override
  String get amountRangeText => 'Shows only the entries in this range. Either one can stay empty.';

  @override
  String get amountsHidden => 'Amounts are hidden';

  @override
  String get amountsHiddenText => 'This page shows them.';

  @override
  String get amountsHide => 'Hide amounts';

  @override
  String get amountsHideText => 'Dots in place of the amounts on the first screen of every account. The eye at the top does the same. Reports and papers still show them.';

  @override
  String get amountsShow => 'Show amounts';

  @override
  String get amountTo => 'To';

  @override
  String get amountTooLarge => 'This amount is too large';

  @override
  String get appearance => 'Appearance';

  @override
  String get appLock => 'App lock';

  @override
  String get arrears => 'Arrears';

  @override
  String get arrearsToday => 'Arrears today';

  @override
  String asOf(String date) {
    return 'As of $date';
  }

  @override
  String get back => 'Back';

  @override
  String get backupAndRestore => 'Backup and restore';

  @override
  String get backupAndroid => 'If backup is on in this phone\'s settings, Android also keeps a copy in your Google account.';

  @override
  String get backupBeforeRestore => 'Before a restore';

  @override
  String get backupBeforeUpdate => 'Before an update';

  @override
  String get backupDaily => 'Automatic';

  @override
  String get backupExport => 'Export backup';

  @override
  String backupFailed(String error) {
    return 'Backup failed: $error';
  }

  @override
  String get backupFileSubject => 'Cash Flow backup';

  @override
  String get backupFileText => 'Save every account, entry, change history and your settings to a single file. Keep it on a USB drive, email it to yourself, or move it to a new phone. Anyone who has this file can read your books.';

  @override
  String get backupLast => 'Last backup';

  @override
  String get backupNotShared => 'Files cannot be shared from here, so it was saved. Keep it somewhere safe.';

  @override
  String get backupOut => 'Sent or saved outside the app';

  @override
  String get backupsAutomatic => 'Automatic backups';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupSend => 'Send a backup';

  @override
  String get backupSendMyself => 'Send a backup to myself';

  @override
  String backupsKeptHere(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'browser': 'These copies are in this browser. They bring back a wrong restore, a bad update or a deleted account. When the browser clears its data they go too: that needs a copy kept outside it.',
        'computer': 'These copies are on this computer. They bring back a wrong restore, a bad update or a deleted account. A lost, broken or reset computer needs a copy that left it.',
        'other': 'These copies are on this phone. They bring back a wrong restore, a bad update or a deleted account. A lost, broken or reset phone needs a copy that left it.',
      },
    );
    return '$_temp0';
  }

  @override
  String get backupsNone => 'None yet. The app makes one a day by itself, when you open it and something has changed.';

  @override
  String backupWarning(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'browser': 'Your books are only in this browser. If its data is cleared, they are gone. Sign in with Google, or send a backup to yourself.',
        'computer': 'Your books are only on this computer. If it is lost, broken or reset, they are gone. Sign in with Google, or send a backup to yourself.',
        'other': 'Your books are only on this phone. If it is lost, broken or reset, they are gone. Sign in with Google, or send a backup to yourself.',
      },
    );
    return '$_temp0';
  }

  @override
  String get balance => 'Balance';

  @override
  String booksOnlyHere(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'browser': 'Your books are only in this browser.',
        'computer': 'Your books are only on this computer.',
        'other': 'Your books are only on this phone.',
      },
    );
    return '$_temp0';
  }

  @override
  String get bootAccounts => 'Loading accounts';

  @override
  String get bootBooks => 'Opening your books';

  @override
  String get bootDates => 'Preparing dates';

  @override
  String get bootFailed => 'Cash Flow could not start';

  @override
  String get bootFailedAccounts => 'Something went wrong while loading accounts.';

  @override
  String get bootFailedBooks => 'Something went wrong while opening your books.';

  @override
  String get bootFailedDates => 'Something went wrong while preparing dates.';

  @override
  String get bootFailedSettings => 'Something went wrong while reading settings.';

  @override
  String get bootFailedSignIn => 'Something went wrong while checking sign-in.';

  @override
  String get bootFailedStarting => 'Something went wrong while starting.';

  @override
  String get bootLoading => 'Loading Cash Flow';

  @override
  String get bootSettings => 'Reading settings';

  @override
  String get bootSignIn => 'Checking sign-in';

  @override
  String bootWaiting(String step) {
    return '$step…';
  }

  @override
  String get byPerson => 'By person';

  @override
  String byWho(String name) {
    return 'by $name';
  }

  @override
  String get calculator => 'Calculator';

  @override
  String get cameraHint => 'Point the camera at a barcode.';

  @override
  String get cameraNone => 'No camera could be opened. Type the code in the search box instead, or use a barcode scanner plugged into this computer.';

  @override
  String get cameraTitle => 'Scan barcodes';

  @override
  String get cameraTorch => 'Torch';

  @override
  String get cancel => 'Cancel';

  @override
  String get cashBookAlsoIn => 'Also record as Cash In';

  @override
  String get cashBookAlsoOut => 'Also record as Cash Out';

  @override
  String get cashBookAlsoText => 'An ordinary line in a cash book. Taking it back here takes the line away too.';

  @override
  String cashBookGone(String outcome) {
    return 'This cash book is no longer here. $outcome';
  }

  @override
  String get cashBookIn => 'In the cash book';

  @override
  String cashBookLine(String side, String book) {
    String _temp0 = intl.Intl.selectLogic(
      side,
      {
        'in': 'Also a Cash In line in $book.',
        'other': 'Also a Cash Out line in $book.',
      },
    );
    return '$_temp0';
  }

  @override
  String cashBookLineGone(String side, String book) {
    String _temp0 = intl.Intl.selectLogic(
      side,
      {
        'in': 'Its Cash In line was deleted in $book.',
        'other': 'Its Cash Out line was deleted in $book.',
      },
    );
    return '$_temp0';
  }

  @override
  String get cashBookLinesStay => 'Lines already recorded in a cash book stay there.';

  @override
  String cashBookLineStays(String side, String book) {
    String _temp0 = intl.Intl.selectLogic(
      side,
      {
        'in': 'Its Cash In line in $book stays: you cannot change that cash book.',
        'other': 'Its Cash Out line in $book stays: you cannot change that cash book.',
      },
    );
    return '$_temp0';
  }

  @override
  String cashBookLineTaken(String side, String book) {
    String _temp0 = intl.Intl.selectLogic(
      side,
      {
        'in': 'Its Cash In line in $book goes too.',
        'other': 'Its Cash Out line in $book goes too.',
      },
    );
    return '$_temp0';
  }

  @override
  String get cashBookOtherCurrency => 'Your cash books are in another currency than this account.';

  @override
  String cashBookRow(String book) {
    return 'in $book';
  }

  @override
  String cashBookRowGone(String book) {
    return 'deleted in $book';
  }

  @override
  String cashBookViewOnlyNow(String outcome) {
    return 'You can only view this cash book now. $outcome';
  }

  @override
  String get cashIn => 'Cash In';

  @override
  String get cashOut => 'Cash Out';

  @override
  String get categories => 'Categories';

  @override
  String get categoriesEdit => 'Edit the list';

  @override
  String get category => 'Category';

  @override
  String categoryAsLastTime(String category) {
    return '$category, as last time';
  }

  @override
  String get categoryBills => 'Bills';

  @override
  String get categoryCharity => 'Charity';

  @override
  String get categoryClear => 'Clear the category';

  @override
  String get categoryClothes => 'Clothes';

  @override
  String get categoryEdit => 'Edit category';

  @override
  String get categoryFamily => 'Family';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryNew => 'New category';

  @override
  String get categoryNone => 'There is no category in this account yet.';

  @override
  String get categoryOptional => 'Category (optional)';

  @override
  String get categoryOther => 'Other';

  @override
  String get categoryPhone => 'Phone';

  @override
  String categoryPicture(String icon) {
    String _temp0 = intl.Intl.selectLogic(
      icon,
      {
        'tag': 'tag picture',
        'food': 'food picture',
        'groceries': 'groceries picture',
        'tea': 'tea picture',
        'transport': 'transport picture',
        'car': 'car picture',
        'fuel': 'fuel picture',
        'travel': 'travel picture',
        'bills': 'bills picture',
        'electricity': 'electricity picture',
        'water': 'water picture',
        'internet': 'internet picture',
        'phone': 'phone picture',
        'home': 'home picture',
        'repair': 'repair picture',
        'health': 'health picture',
        'school': 'school picture',
        'clothes': 'clothes picture',
        'shopping': 'shopping picture',
        'hair': 'hair picture',
        'family': 'family picture',
        'child': 'child picture',
        'charity': 'charity picture',
        'gift': 'gift picture',
        'work': 'work picture',
        'savings': 'savings picture',
        'farm': 'farm picture',
        'animals': 'animals picture',
        'sport': 'sport picture',
        'film': 'film picture',
        'other': 'other picture',
        'other': '$icon picture',
      },
    );
    return '$_temp0';
  }

  @override
  String get categoryRemoveText => 'Its entries stay, with no category.';

  @override
  String categoryRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get categoryRent => 'Rent';

  @override
  String get categorySchool => 'School';

  @override
  String get categoryTransport => 'Transport';

  @override
  String categoryTwice(String name) {
    return 'There is already a $name';
  }

  @override
  String get categoryWork => 'Work';

  @override
  String get change => 'Change';

  @override
  String changeAddedIn(String name, String amount) {
    return '$name added Cash In $amount';
  }

  @override
  String changeAddedOut(String name, String amount) {
    return '$name added Cash Out $amount';
  }

  @override
  String changeBy(String action, String name, String date) {
    String _temp0 = intl.Intl.selectLogic(
      action,
      {
        'added': 'Added by $name  ·  $date',
        'edited': 'Edited by $name  ·  $date',
        'other': 'Deleted by $name  ·  $date',
      },
    );
    return '$_temp0';
  }

  @override
  String changeDeletedIn(String name, String amount) {
    return '$name deleted Cash In $amount';
  }

  @override
  String changeDeletedOut(String name, String amount) {
    return '$name deleted Cash Out $amount';
  }

  @override
  String changeEditedIn(String name, String amount) {
    return '$name edited Cash In $amount';
  }

  @override
  String changeEditedInWas(String name, String amount, String before) {
    return '$name edited Cash In $amount (was $before)';
  }

  @override
  String changeEditedOut(String name, String amount) {
    return '$name edited Cash Out $amount';
  }

  @override
  String changeEditedOutWas(String name, String amount, String before) {
    return '$name edited Cash Out $amount (was $before)';
  }

  @override
  String changesMany(String people, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$people made $count changes',
    );
    return '$_temp0';
  }

  @override
  String get changesNotify => 'Changes in shared accounts';

  @override
  String get changesNotifyText => 'When someone you share with adds, edits or deletes an entry, or finishes a thing to do';

  @override
  String get changeToIn => 'Change to Cash In';

  @override
  String get changeToOut => 'Change to Cash Out';

  @override
  String get channelChanges => 'Changes by others';

  @override
  String get channelChangesText => 'When someone you share an account with adds, edits or deletes an entry.';

  @override
  String get channelReminders => 'Reminders';

  @override
  String get channelRemindersText => 'When money is due, and while it is overdue.';

  @override
  String chartDue(String date) {
    return 'Due $date';
  }

  @override
  String get chartExpectedNow => 'Expected now';

  @override
  String chartIn(String amount) {
    return 'In  $amount';
  }

  @override
  String get chartNoEntries => 'No entries in these months yet';

  @override
  String get chartNothingSaved => 'Nothing saved in these months';

  @override
  String chartOut(String amount) {
    return 'Out  $amount';
  }

  @override
  String get chartPace => 'Pace to the date';

  @override
  String get chartSaved => 'Saved';

  @override
  String get chartTarget => 'Target';

  @override
  String get clear => 'Clear';

  @override
  String get clock24 => '24 hour clock';

  @override
  String get close => 'Close';

  @override
  String get cloudHistory => 'Every change is kept with the value it replaced.';

  @override
  String get cloudOffDevices => 'Then sign in on another phone or the web and the same books appear.';

  @override
  String get cloudOffKept => 'Sign in with Google to save your books online, so they are not lost if this phone is lost, broken or replaced.';

  @override
  String get cloudOffline => 'Keeps working offline. Changes are saved here first and go online when there is internet.';

  @override
  String get cloudOfflineNow => 'Offline right now.';

  @override
  String cloudOfflineWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offline: $count changes wait on this device.',
      one: 'Offline: 1 change waits on this device.',
    );
    return '$_temp0';
  }

  @override
  String get cloudOnDevices => 'Sign in with the same Google account on another phone or the web and the same books appear.';

  @override
  String get cloudOnKept => 'Your books are saved online, so they are not lost if this phone is lost, broken or replaced.';

  @override
  String get cloudPaused => 'Sync paused; it tries again on the next change.';

  @override
  String get cloudSaved => 'Everything is saved online.';

  @override
  String cloudSignedIn(String name, String status) {
    return 'Signed in as $name. $status';
  }

  @override
  String get cloudSync => 'Cloud sync';

  @override
  String get cloudSyncing => 'Syncing now.';

  @override
  String cloudToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes to upload.',
      one: '1 change to upload.',
    );
    return '$_temp0';
  }

  @override
  String get collected => 'Collected';

  @override
  String collectionNone(String period) {
    return 'Nothing was owed in $period.';
  }

  @override
  String get colour => 'Colour';

  @override
  String get comma => ', ';

  @override
  String compactBillion(String number) {
    return '${number}B';
  }

  @override
  String compactCrore(String number) {
    return '${number}Cr';
  }

  @override
  String compactLakh(String number) {
    return '${number}L';
  }

  @override
  String compactMillion(String number) {
    return '${number}M';
  }

  @override
  String compactThousand(String number) {
    return '${number}K';
  }

  @override
  String get contactPick => 'Pick from contacts';

  @override
  String get contactPickEmail => 'Pick an email from contacts';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get copyDetails => 'Copy details';

  @override
  String get country => 'Country';

  @override
  String get countrySearchHint => 'Type to search by country';

  @override
  String get create => 'Create';

  @override
  String get csvSaved => 'CSV saved';

  @override
  String get currency => 'Currency';

  @override
  String currencyAccounts(String currency, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$currency, $count accounts',
      one: '$currency, 1 account',
    );
    return '$_temp0';
  }

  @override
  String currencyNowDevice(String account) {
    return '$account shows the currency of each device';
  }

  @override
  String currencyNowOwn(String account, String code) {
    return '$account is in $code now';
  }

  @override
  String currencyOf(String account) {
    return 'Currency of $account';
  }

  @override
  String get currencyOnlySymbol => 'Only the symbol changes. No amount is converted: 500 stays 500.';

  @override
  String get currencyOwn => 'Its own currency';

  @override
  String get currencyOwnText => 'The same for everyone who opens this account.';

  @override
  String get currencySameAsDevice => 'Same as this device';

  @override
  String currencySameAsDeviceNow(String currency) {
    return 'Same as this device ($currency)';
  }

  @override
  String get currencySameAsDeviceText => 'Each person sees the currency of their own Settings.';

  @override
  String get currencySearchHint => 'Type to search by name or code';

  @override
  String get currencySymbol => 'Currency symbol';

  @override
  String get currencySymbolAfter => 'After the amount';

  @override
  String get currencySymbolBefore => 'Before the amount';

  @override
  String get currencySymbolShown => 'Symbol shown';

  @override
  String get currencySymbolSide => 'Symbol';

  @override
  String get currencySymbolText => 'For example Rs, PKR, \$, €. Leave empty for none.';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get date => 'Date';

  @override
  String get datePick => 'Pick a date';

  @override
  String get dateRangeClear => 'Clear range';

  @override
  String get dateRangePick => 'Select date range';

  @override
  String get dates => 'Dates';

  @override
  String get dayAfterToday => 'Pick a day after today';

  @override
  String dayAndTime(String day, String time) {
    return '$day, $time';
  }

  @override
  String get dayNext => 'Next day';

  @override
  String get dayNote => 'A note at the end of the day';

  @override
  String get dayNotePlain => 'Your totals for today are ready';

  @override
  String get dayNoteText => 'What came in and went out today, in all your cash books';

  @override
  String get dayNoteTextBrowser => 'What came in and went out today, in all your cash books. Here it comes only while this page is open.';

  @override
  String get dayPrevious => 'Previous day';

  @override
  String daysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get debtTell => 'Tell the other person';

  @override
  String get debtTellText => 'When a debt is recorded with the email of a Cash Flow user, they get a notification of it and of its due date';

  @override
  String get decimalsShow => 'Always show decimals';

  @override
  String get decline => 'Decline';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountBackup => 'Save a backup first';

  @override
  String get deleteAccountButton => 'Delete my account permanently';

  @override
  String deleteAccountConfirm(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get deleteAccountDone => 'Your account and data have been deleted';

  @override
  String get deleteAccountFailed => 'Could not delete your account, and nothing was removed. Check the connection and try again.';

  @override
  String get deleteAccountNotHere => 'Sign in on the web or the Android app';

  @override
  String get deleteAccountNotHereText => 'Accounts are deleted after signing in with Google, which this version of Cash Flow cannot do. Its books stay on this device: Settings, Delete all data erases them.';

  @override
  String get deleteAccountOthers => 'People you share with lose access';

  @override
  String deleteAccountOthersText(String accounts) {
    return 'These accounts are deleted for everyone in them: $accounts.';
  }

  @override
  String get deleteAccountShort => 'Remove your account and data from Cash Flow for good';

  @override
  String get deleteAccountSignIn => 'Sign in to delete your account';

  @override
  String get deleteAccountSignInText => 'Sign in with the Google account you use in Cash Flow. You will be asked to confirm before anything is deleted.';

  @override
  String get deleteAccountStays => 'What stays';

  @override
  String get deleteAccountStaysCopy => 'A copy on another phone or browser stays there until you use Delete all data on it or remove the app.';

  @override
  String get deleteAccountStaysEntries => 'Entries you added to accounts other people own stay in their books, shown as made by \"Deleted user\".';

  @override
  String get deleteAccountStaysGoogle => 'Your Google account itself. Only its link to Cash Flow is removed.';

  @override
  String deleteAccountText(String name) {
    return 'This permanently deletes the Cash Flow account of $name. It cannot be undone.';
  }

  @override
  String get deleteAccountWhat => 'What is deleted';

  @override
  String get deleteAccountWhatBooks => 'Your accounts, entries and change history, in the cloud and on this device.';

  @override
  String get deleteAccountWhatGoogle => 'The Google details Cash Flow holds: your name, email address, photo and sign-in.';

  @override
  String get deleteAccountWhatProfile => 'Your profile, settings and receipt photos on this device.';

  @override
  String get deleteAccountWhatShared => 'Your place in accounts other people shared with you, and invitations sent to you.';

  @override
  String get deleted => 'Deleted';

  @override
  String get deleteData => 'Delete all data';

  @override
  String get deleteDataConfirm => 'Delete everything';

  @override
  String get deleteDataDone => 'All data deleted';

  @override
  String get deleteDataHere => 'Every account, entry and history record on this device will be erased. This cannot be undone.';

  @override
  String get deleteDataSynced => 'Every account, entry and history record on this device and in the cloud will be erased. This cannot be undone.';

  @override
  String get deleteDataText => 'Erase everything on this device';

  @override
  String get deleteDataTitle => 'Delete all data?';

  @override
  String deletedBy(String name, String date) {
    return 'Deleted by $name\n$date';
  }

  @override
  String deletedByYou(String date) {
    return 'Deleted by you\n$date';
  }

  @override
  String get deletedNone => 'Nothing was deleted';

  @override
  String deletedNoneText(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'An entry you delete stays here for $days days, so you can put it back.',
    );
    return '$_temp0';
  }

  @override
  String deletedText(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Entries deleted in the last $days days. Put back returns one just as it was.',
    );
    return '$_temp0';
  }

  @override
  String get deleteLineTitle => 'Delete this line?';

  @override
  String deleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteWord => 'DELETE';

  @override
  String get deleting => 'Deleting…';

  @override
  String get detailsCopied => 'Details copied';

  @override
  String get done => 'Done';

  @override
  String get due => 'Due';

  @override
  String dueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in $days days',
    );
    return '$_temp0';
  }

  @override
  String dueLine(String date, String amount) {
    return 'Due $date: $amount';
  }

  @override
  String get dueToday => 'Due today';

  @override
  String get dueTomorrow => 'Due tomorrow';

  @override
  String get dueWhen => 'When';

  @override
  String get earlier => 'Earlier';

  @override
  String get edit => 'Edit';

  @override
  String get email => 'Email';

  @override
  String get emailExample => 'ali.khan@gmail.com';

  @override
  String get emailOptional => 'Email (optional)';

  @override
  String get emailWrong => 'That does not look like an email address';

  @override
  String get emptyNote => '(empty)';

  @override
  String get enterPin => 'Enter your PIN.';

  @override
  String entriesIn(String amount) {
    return 'In $amount';
  }

  @override
  String get entriesNone => 'No entries here yet';

  @override
  String get entriesNoneAdd => 'Tap Cash In or Cash Out below to record your first entry.';

  @override
  String entriesNoneForBoth(String words) {
    return 'No entry matches \"$words\" and the filter in this period.';
  }

  @override
  String get entriesNoneForFilter => 'No entry matches the filter in this period.';

  @override
  String entriesNoneForSearch(String words) {
    return 'No entry matches \"$words\" in this period.';
  }

  @override
  String get entriesNoneFound => 'Nothing found';

  @override
  String get entriesNoneGuest => 'Entries added by the account owner will show up here.';

  @override
  String entriesOut(String amount) {
    return 'Out $amount';
  }

  @override
  String entriesTotal(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown entries',
    );
    return '$_temp0';
  }

  @override
  String get entryAdded => 'Added';

  @override
  String entryBalance(String amount) {
    return 'Bal $amount';
  }

  @override
  String get entryBalanceAfter => 'Balance after this entry';

  @override
  String get entryChangeBack => 'Change back';

  @override
  String entryChangedToIn(String note) {
    return 'Changed to Cash In, as before for $note.';
  }

  @override
  String entryChangedToOut(String note) {
    return 'Changed to Cash Out, as before for $note.';
  }

  @override
  String entryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String entryCountShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries  ·  Shared',
      one: '1 entry  ·  Shared',
    );
    return '$_temp0';
  }

  @override
  String get entryDeleted => 'Entry deleted';

  @override
  String get entryDeleteText => 'It will be removed from the account. The change log keeps a record.';

  @override
  String get entryDeleteTitle => 'Delete this entry?';

  @override
  String get entryDeleteTransfer => 'This is part of a transfer. Both sides will be deleted.';

  @override
  String get entryEdit => 'Edit entry';

  @override
  String get entryEdited => 'Edited';

  @override
  String get entryEditText => 'Changes are recorded in the entry history, so anyone sharing this account can see the previous values.';

  @override
  String get entryFarChange => 'Change the amount';

  @override
  String entryFarText(String amount) {
    return 'It is usually about $amount.';
  }

  @override
  String entryFarTitle(String amount, String note) {
    return '$amount for $note?';
  }

  @override
  String entryMadeBy(String what, int number) {
    String _temp0 = intl.Intl.selectLogic(
      what,
      {
        'sale': 'Written by sale $number. Change it in the Shop, in Sales, Customers or Products, so stock and credit stay right.',
        'giveBack': 'Written by a return on sale $number. Change it in the Shop, in Sales, Customers or Products, so stock and credit stay right.',
        'payment': 'Written by a payment. Change it in the Shop, in Sales, Customers or Products, so stock and credit stay right.',
        'other': 'Written by a purchase of stock. Change it in the Shop, in Sales, Customers or Products, so stock and credit stay right.',
      },
    );
    return '$_temp0';
  }

  @override
  String get entryPutBack => 'Entry put back';

  @override
  String entrySavedForIn(String amount, String note) {
    return 'Cash In of $amount for $note saved';
  }

  @override
  String entrySavedForOut(String amount, String note) {
    return 'Cash Out of $amount for $note saved';
  }

  @override
  String entrySavedIn(String amount) {
    return 'Cash In of $amount saved';
  }

  @override
  String entrySavedOut(String amount) {
    return 'Cash Out of $amount saved';
  }

  @override
  String get entrySearchHint => 'Search notes or amounts';

  @override
  String get entryTurnedIn => 'This was Cash In, and is not saved yet.';

  @override
  String get entryTurnedOut => 'This was Cash Out, and is not saved yet.';

  @override
  String entryTwiceForIn(String amount, String note, String date) {
    return 'Cash In of $amount for $note is already there on $date.';
  }

  @override
  String entryTwiceForOut(String amount, String note, String date) {
    return 'Cash Out of $amount for $note is already there on $date.';
  }

  @override
  String entryTwiceIn(String amount, String date) {
    return 'Cash In of $amount with no note is already there on $date.';
  }

  @override
  String entryTwiceOut(String amount, String date) {
    return 'Cash Out of $amount with no note is already there on $date.';
  }

  @override
  String get entryTwiceTitle => 'Already saved?';

  @override
  String get entryType => 'Type';

  @override
  String example(String value) {
    return 'Example: $value';
  }

  @override
  String get expected => 'Expected';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String fieldLabel(String field) {
    return '$field:';
  }

  @override
  String fileNotSaved(String error) {
    return 'Could not save the file: $error';
  }

  @override
  String get goHome => 'Go home';

  @override
  String get guideAgain => 'You can start it again from Help.';

  @override
  String get guideHelp => 'Help is always here. It explains this account, and can show you around again.';

  @override
  String guideItsKey(String text, String keys) {
    return '$text Its key is $keys.';
  }

  @override
  String guideOrPress(String text, String keys) {
    return '$text Or press $keys.';
  }

  @override
  String get help => 'Help';

  @override
  String here(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'browser': 'In this browser',
        'computer': 'On this computer',
        'other': 'On this phone',
      },
    );
    return '$_temp0';
  }

  @override
  String get history => 'History';

  @override
  String get historyText => 'Every change is kept, so people sharing this account can see what it was before.';

  @override
  String get home => 'Home';

  @override
  String get homeGuideAmount => 'Type how much came in.';

  @override
  String get homeGuideEntry => 'Here is your entry, with the balance after it. Press it to change or delete it.';

  @override
  String get homeGuideIn => 'Press here when money comes in, such as pay or a sale. A form opens to write it down.';

  @override
  String get homeGuideNote => 'Write what it was for, so you still know next month. It can stay empty.';

  @override
  String get homeGuideOut => 'Press here when you spend. The balance goes down by itself.';

  @override
  String get homeGuideSave => 'Press to save it and go back to your cash book.';

  @override
  String get howToPay => 'How to pay';

  @override
  String howToPayLines(String details) {
    return 'How to pay:\n$details';
  }

  @override
  String get howToPayMe => 'How to pay me';

  @override
  String get howToUseIt => 'How to use it';

  @override
  String get idCard => 'Identity card number (optional)';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
    );
    return '$_temp0';
  }

  @override
  String get inOnly => 'In only';

  @override
  String get inOnlyLong => 'Cash In only';

  @override
  String get insights => 'Insights';

  @override
  String get insightsBalance => 'Balance at month end';

  @override
  String get insightsByCategory => 'by category and note';

  @override
  String get insightsByNote => 'by note';

  @override
  String get insightsComesBack => 'Comes back every month';

  @override
  String insightsComesBackText(String type) {
    return 'To be reminded of one, keep it in a $type account.';
  }

  @override
  String get insightsDaily => 'Daily average spend';

  @override
  String insightsDailyNote(int days, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Over the $days days of $month',
    );
    return '$_temp0';
  }

  @override
  String get insightsInOut => 'Cash in and out by month';

  @override
  String get insightsInShort => 'This month in short';

  @override
  String get insightsKept => 'Kept this month';

  @override
  String get insightsLargest => 'Largest expenses';

  @override
  String get insightsMonthly => 'Monthly average';

  @override
  String insightsMonthlyNote(String amount) {
    return 'Out, against $amount in';
  }

  @override
  String get insightsNone => 'No data yet';

  @override
  String get insightsNoneOut => 'No cash out in this window.';

  @override
  String get insightsNoneText => 'Insights appear once a few entries are recorded.';

  @override
  String get insightsSpent => 'Spent this month';

  @override
  String get insightsWeekdays => 'Spending by weekday';

  @override
  String get insightsWhere => 'Where the money went';

  @override
  String get invitation => 'Invitation';

  @override
  String get invitationCancel => 'Cancel invitation';

  @override
  String get invitationCancelText => 'They will no longer see the invitation.';

  @override
  String invitationCancelTitle(String name) {
    return 'Cancel the invitation to $name?';
  }

  @override
  String get invitationSend => 'Send invitation';

  @override
  String invitationSent(String email) {
    return 'Invitation sent to $email. They will see it when they open Cash Flow.';
  }

  @override
  String get invitationsForYou => 'Invitations for you';

  @override
  String invitationsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more invitations',
      one: '1 more invitation',
    );
    return '$_temp0';
  }

  @override
  String get invitationsNone => 'None waiting. When someone shares an account with your Google address, it shows here and on the home screen.';

  @override
  String get inviteAcceptFailed => 'Could not accept. Check the connection and try again.';

  @override
  String get inviteDeclineFailed => 'Could not decline. Check the connection and try again.';

  @override
  String inviteDeclineText(String name) {
    return '$name will see that you declined. They can invite you again later.';
  }

  @override
  String get inviteDeclineTextOwner => 'The owner will see that you declined. They can invite you again later.';

  @override
  String inviteDeclineTitle(String account) {
    return 'Decline \"$account\"?';
  }

  @override
  String get inviteEmail => 'Their Gmail address';

  @override
  String get inviteHow => 'By email: they see the invitation when they open Cash Flow and accept it. By QR code: they scan it on their phone, there and then.';

  @override
  String inviteJoined(String account) {
    return 'You joined \"$account\"';
  }

  @override
  String inviteQrEditor(String account) {
    return '\"$account\", can edit';
  }

  @override
  String get inviteQrHow => 'In the Cash Flow app: Sharing, then Scan QR code. Or point any phone camera at it to open it in the browser.';

  @override
  String get inviteQrOffline => 'A QR code needs the internet. Check the connection and try again.';

  @override
  String inviteQrViewer(String account) {
    return '\"$account\", view only';
  }

  @override
  String get inviteScan => 'Scan invitation';

  @override
  String get inviteScanQr => 'Scan QR code';

  @override
  String get inviteScanText => 'Point the camera at the QR code on the other phone.';

  @override
  String get inviteScanToJoin => 'Scan to join';

  @override
  String get inviteScanWrong => 'That code is not a Cash Flow invitation. Point at the QR code on the other phone.';

  @override
  String inviteShared(String name, String account, String role) {
    return '$name shared $account with you. $role.';
  }

  @override
  String get inviteShowQr => 'Show QR code to scan';

  @override
  String get inviteSomeone => 'Invite someone';

  @override
  String get inviteStop => 'Stop this code';

  @override
  String get inviteStopFailed => 'Could not stop it. Check the connection and try again.';

  @override
  String get inviteStopped => 'Stopped. Nobody else can join with this code.';

  @override
  String inviteWorksUntil(String date) {
    return 'Works until $date, or until you stop it.';
  }

  @override
  String joinAlready(String account) {
    return 'You are already in \"$account\"';
  }

  @override
  String get joinAlreadyText => 'It is in your accounts.';

  @override
  String get joinEnded => 'This invitation has ended';

  @override
  String joinEndedText(String name) {
    return 'It expired or was stopped. Ask $name for a new QR code.';
  }

  @override
  String get joinEndedTextOwner => 'It expired or was stopped. Ask the owner for a new QR code.';

  @override
  String get joinFailed => 'Could not join. The code may have expired, or the connection dropped.';

  @override
  String get joining => 'Joining…';

  @override
  String get joinInvited => 'You have been invited';

  @override
  String get joinInvitedText => 'Sign in with Google to see the invitation. Your books are saved online, so they are not lost with your phone.';

  @override
  String get joinNoInvite => 'Not an invitation';

  @override
  String get joinNoInviteText => 'This link does not hold a Cash Flow invitation.';

  @override
  String get joinNotFound => 'Invitation not found';

  @override
  String get joinNotFoundText => 'Ask the person who shared it for a new QR code.';

  @override
  String get joinNotSetUp => 'Sign-in is not set up';

  @override
  String get joinNotSetUpText => 'This build of Cash Flow cannot join shared accounts.';

  @override
  String get joinOffline => 'Opening an invitation needs the internet. Try again when you are online.';

  @override
  String joinTextEditor(String name) {
    return '$name shared it with you. Can edit: you can add, change and delete entries.';
  }

  @override
  String joinTextViewer(String name) {
    return '$name shared it with you. View only: you can see every entry, but not change them.';
  }

  @override
  String joinTitle(String account) {
    return 'Join \"$account\"?';
  }

  @override
  String labelled(String label, String value) {
    return '$label: $value';
  }

  @override
  String get language => 'Language';

  @override
  String get languageFailed => 'This language could not be fetched. Check your connection and try again.';

  @override
  String get lastMonth => 'Last month';

  @override
  String get late => 'Late';

  @override
  String get later => 'Later';

  @override
  String leftLine(String amount) {
    return 'Left $amount';
  }

  @override
  String get lightMode => 'Light mode';

  @override
  String limitLeft(String left, String limit) {
    return '$left left of $limit';
  }

  @override
  String get limitMonthly => 'Monthly limit';

  @override
  String limitOver(String over, String limit) {
    return '$over over the limit of $limit';
  }

  @override
  String get limitSet => 'Set a monthly limit';

  @override
  String get limitSetText => 'See what is left to spend this month.';

  @override
  String limitText(String account) {
    return 'What you mean to spend in a month from $account. A new month starts from zero, and transfers to your other books are not counted.';
  }

  @override
  String listAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String listMore(String names, int count) {
    return '$names and $count more';
  }

  @override
  String get lockAfter => 'Lock after';

  @override
  String get lockAfterText => 'How long Cash Flow may be away';

  @override
  String get lockAtOnce => 'At once';

  @override
  String get lockBackToPin => 'Back to the PIN';

  @override
  String get lockForgot => 'Forgot PIN?';

  @override
  String get lockForgotPhone => 'Open Cash Flow with your fingerprint or the lock of this phone, then choose a new PIN under Settings, App lock.';

  @override
  String lockForgotSafe(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'browser': 'A forgotten PIN never erases anything: your books stay on this device.',
        'other': 'A forgotten PIN never erases anything: your books stay on this phone.',
      },
    );
    return '$_temp0';
  }

  @override
  String get lockGoogleFailed => 'Google could not be asked. Check the internet and try again.';

  @override
  String get lockGoogleNobody => 'No Google account was chosen.';

  @override
  String get lockGoogleWaiting => 'Waiting for Google';

  @override
  String get lockHide => 'Hide in recent apps';

  @override
  String get lockHideScreenshots => 'On this phone this also stops screenshots.';

  @override
  String get lockHideText => 'The list of recent apps shows no picture of your books.';

  @override
  String get lockIsOff => 'App lock is off';

  @override
  String get lockIsOn => 'App lock is on';

  @override
  String get lockLastTry => 'Wrong PIN. After the next wrong one you have to wait.';

  @override
  String lockMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String lockNoOtherWay(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'browser': 'Nothing else opens Cash Flow on this device: nobody is signed in. Try the PIN again when you remember it.',
        'other': 'Nothing else opens Cash Flow on this phone: the phone has no screen lock and nobody is signed in. Try the PIN again when you remember it.',
      },
    );
    return '$_temp0';
  }

  @override
  String get lockNoScreenLock => 'This phone has no screen lock any more, so only the PIN opens Cash Flow.';

  @override
  String get lockNoScreenLockSignIn => 'This phone has no screen lock any more, so only the PIN opens Cash Flow. Sign in with Google, or a forgotten PIN cannot be replaced.';

  @override
  String get lockNotifications => 'Notifications about shared accounts can still show names and amounts. Turn them off under Notifications.';

  @override
  String get lockOtherGoogle => 'That is another Google account. Nothing was changed, and Cash Flow stays locked.';

  @override
  String get lockPhone => 'Fingerprint or phone lock';

  @override
  String get lockPhoneNeeded => 'Your way back in if you forget the PIN. It can be turned off once you are signed in with Google.';

  @override
  String get lockPhoneNone => 'This phone has no screen lock. Turn one on in the settings of the phone first.';

  @override
  String get lockPhoneText => 'Opens Cash Flow too, beside the PIN';

  @override
  String get lockSignInAgain => 'Sign in again with the Google account you use in Cash Flow, and you can choose a new PIN here. It needs the internet.';

  @override
  String get lockSignInFirst => 'Sign in with Google first, so that a forgotten PIN cannot shut you out of your books.';

  @override
  String get lockSignInToGoogle => 'Sign in to Google with the Google account you use in Cash Flow, and you can choose a new PIN here. It needs the internet.';

  @override
  String lockText(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'browser': 'Keeps Cash Flow closed to someone who picks up this device. It does not encrypt your books.',
        'other': 'Keeps Cash Flow closed to someone who picks up this phone. It does not encrypt your books.',
      },
    );
    return '$_temp0';
  }

  @override
  String get lockTitle => 'Cash Flow is locked';

  @override
  String lockTriesLeft(int tries) {
    String _temp0 = intl.Intl.pluralLogic(
      tries,
      locale: localeName,
      other: 'Wrong PIN. $tries tries before you have to wait.',
    );
    return '$_temp0';
  }

  @override
  String get lockUsePhone => 'Use fingerprint or phone lock';

  @override
  String lockWaitMinutes(String time) {
    return 'Wrong PIN. Wait $time minutes, then try again.';
  }

  @override
  String lockWaitSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Wrong PIN. Wait $seconds seconds, then try again.',
    );
    return '$_temp0';
  }

  @override
  String get manage => 'Manage';

  @override
  String get memberChange => 'Change access';

  @override
  String get memberDeclined => 'Declined';

  @override
  String memberEntriesLast(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries, last $date',
      one: '1 entry, last $date',
    );
    return '$_temp0';
  }

  @override
  String get memberPending => 'Invited, has not answered yet';

  @override
  String memberRemoveText(String account) {
    return 'They will no longer see \"$account\". Entries they made stay.';
  }

  @override
  String memberRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get memberWaiting => 'Waiting';

  @override
  String get menu => 'Menu';

  @override
  String get menuAccountsKeywords => 'share rename delete';

  @override
  String get menuAccountSummaryKeywords => 'reports balances';

  @override
  String get menuActivityKeywords => 'history changes edits';

  @override
  String get menuApp => 'App';

  @override
  String get menuBackupKeywords => 'export import file';

  @override
  String get menuBillsComingKeywords => 'reports bills to do months ahead buy collect pay difference planned';

  @override
  String get menuBillsCostPerYearKeywords => 'reports yearly monthly subscriptions total';

  @override
  String get menuBillsRealKeywords => 'reports to do finished done planned real cost over under kind';

  @override
  String get menuBillsThisMonthKeywords => 'reports due paid overdue done to do';

  @override
  String get menuBookingsByMonthKeywords => 'reports month how many value received collect hires';

  @override
  String get menuBookingsDepositsKeywords => 'reports security deposit held returned kept damage';

  @override
  String get menuBookingsDuesKeywords => 'reports customers owe unpaid balance since';

  @override
  String get menuBookingsUseKeywords => 'reports things items days booked earned hall tents car';

  @override
  String get menuBusByMonthKeywords => 'reports bus daily monthly trips collected costs left';

  @override
  String get menuBusComingKeywords => 'reports bus ahead advance future booked';

  @override
  String get menuBusDayKeywords => 'reports bus trips seats booked fares collected costs left today';

  @override
  String get menuBusDestinationsKeywords => 'reports bus from to fares seats share stops';

  @override
  String get menuBusDuesKeywords => 'reports bus passengers owe unpaid balance';

  @override
  String get menuBusRoutesKeywords => 'reports bus route vehicle full trips earned';

  @override
  String get menuClinicDailyKeywords => 'reports day month patients charged discounts collected owed';

  @override
  String get menuClinicDoctorsKeywords => 'reports doctors share paid owed patients';

  @override
  String get menuClinicDuesKeywords => 'reports patients owe unpaid balance since';

  @override
  String get menuClinicServicesKeywords => 'reports services fees consultation test times';

  @override
  String get menuClose => 'Close menu';

  @override
  String get menuCommitteePaymentsKeywords => 'reports members paid behind late';

  @override
  String get menuCommitteeRoundsKeywords => 'reports pot collected taken';

  @override
  String get menuDebtBalancesKeywords => 'reports people owe given taken settled';

  @override
  String get menuDebtDueDatesKeywords => 'reports overdue this week later';

  @override
  String get menuFeesByGroupKeywords => 'reports class batch members due paid';

  @override
  String get menuFeesCollectionKeywords => 'reports month expected collected outstanding';

  @override
  String get menuFeesUnpaidKeywords => 'reports members owe overdue late';

  @override
  String get menuFoundEntries => 'Entries';

  @override
  String menuFoundEntriesMost(int count) {
    return 'Entries, the newest $count';
  }

  @override
  String menuFoundEstimate(String name) {
    return 'Estimate, $name';
  }

  @override
  String menuFoundInvoice(String number, String name) {
    return '$number, $name';
  }

  @override
  String get menuFoundInvoices => 'Invoices';

  @override
  String menuFoundInvoicesMost(int count) {
    return 'Invoices, the newest $count';
  }

  @override
  String get menuFoundPeople => 'People';

  @override
  String menuFoundPeopleMost(int count) {
    return 'People, the first $count';
  }

  @override
  String get menuGroceryByMonthKeywords => 'reports year budget spent left over';

  @override
  String get menuGroceryPricesKeywords => 'reports prices up down last month three months';

  @override
  String get menuGroceryThisMonthKeywords => 'reports category planned bought difference budget ration';

  @override
  String get menuGroupBalancesKeywords => 'reports paid share settle who pays whom';

  @override
  String get menuGroupSpendingKeywords => 'reports by person by title';

  @override
  String get menuHelpKeywords => 'faq version about guide how to use tutorial';

  @override
  String get menuHomeKeywords => 'start account';

  @override
  String get menuInsightsKeywords => 'reports charts trends spending';

  @override
  String get menuInstalmentsCollectionKeywords => 'reports instalments installments monthly due received paid late';

  @override
  String get menuInstalmentsComingKeywords => 'reports instalments installments coming months ahead due to me from me';

  @override
  String get menuInstalmentsLateKeywords => 'reports instalments installments late overdue guarantor phone since';

  @override
  String get menuInstalmentsPlansKeywords => 'reports instalments installments plans price received left profit state';

  @override
  String get menuInvoicesByCustomerKeywords => 'reports customers billed paid owed';

  @override
  String get menuInvoicesOutstandingKeywords => 'reports unpaid overdue late age';

  @override
  String get menuInvoicesSalesKeywords => 'reports month invoiced received owed';

  @override
  String get menuInvoicesTaxKeywords => 'reports tax month';

  @override
  String get menuKindAccount => 'Account';

  @override
  String get menuKindAction => 'Action';

  @override
  String get menuKindPage => 'Page';

  @override
  String get menuManage => 'Manage';

  @override
  String get menuNoMatch => 'Nothing matches.';

  @override
  String get menuRentArrearsKeywords => 'reports tenants owe overdue late';

  @override
  String get menuRentCollectionKeywords => 'reports month expected collected outstanding';

  @override
  String get menuRentUnitsKeywords => 'reports let empty vacant rent';

  @override
  String get menuReportsKeywords => 'reports export print all accounts';

  @override
  String get menuSavingsByMonthKeywords => 'reports months added withdrawn chart';

  @override
  String get menuSavingsProgressKeywords => 'reports goals target pace';

  @override
  String get menuSearch => 'Search menu';

  @override
  String get menuSearchHint => 'Search pages, accounts, entries, people';

  @override
  String get menuSearchKeys => 'Search (Ctrl+K)';

  @override
  String get menuSearchKeysHint => 'Up and down to choose, Enter to open, Esc to close';

  @override
  String get menuSettingsKeywords => 'currency theme profile';

  @override
  String get menuSharingKeywords => 'invitations invite people members shared with me qr email';

  @override
  String get menuShopDuesKeywords => 'reports credit owe customers suppliers';

  @override
  String get menuShopSalesKeywords => 'reports by day by month discounts profit';

  @override
  String get menuShopStockKeywords => 'reports low out value products';

  @override
  String get menuStaffAdvancesKeywords => 'reports loans owed back';

  @override
  String get menuStaffPayrollKeywords => 'reports salary month earned bonus deduction paid';

  @override
  String get menuTailorDuesKeywords => 'reports tailor customers owe unpaid balance since';

  @override
  String get menuTailorGarmentsKeywords => 'reports tailor kameez shirt pieces value most made';

  @override
  String get menuTailorOrdersKeywords => 'reports tailor monthly orders pieces taken delivered value received';

  @override
  String get menuTailorWorkKeywords => 'reports tailor pieces to make cutting stitching ready late delivery day';

  @override
  String get menuToDark => 'Switch to dark mode';

  @override
  String get menuTodayKeywords => 'due late owe pay collect cash hand short afford bills week';

  @override
  String get menuToLight => 'Switch to light mode';

  @override
  String get menuTransactionsKeywords => 'reports entries list all accounts';

  @override
  String get message => 'Message';

  @override
  String get methodBank => 'Bank transfer';

  @override
  String get methodCard => 'Card';

  @override
  String get methodCash => 'Cash';

  @override
  String get methodWallet => 'Mobile wallet';

  @override
  String get month => 'Month';

  @override
  String get months12 => '12 months';

  @override
  String get months6 => '6 months';

  @override
  String monthsSpan(String first, String last) {
    return '$first to $last';
  }

  @override
  String monthsTwo(String first, String last) {
    return '$first and $last';
  }

  @override
  String get more => 'More';

  @override
  String get name => 'Name';

  @override
  String get nameMissing => 'Enter a name';

  @override
  String get nameOrPhone => 'Name or phone';

  @override
  String get net => 'Net';

  @override
  String get never => 'never';

  @override
  String get next => 'Next';

  @override
  String get no => 'no';

  @override
  String get noCashBook => 'There is no cash book to add to';

  @override
  String get noConnection => 'No connection';

  @override
  String get noDueDate => 'No due date';

  @override
  String get noEntriesYet => 'No entries yet';

  @override
  String get none => 'None';

  @override
  String get noteHint => 'What was it for?';

  @override
  String get noteNone => 'No note';

  @override
  String get notes => 'Notes';

  @override
  String get notesNone => 'No notes';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get notHereNow => 'Not here any more';

  @override
  String get nothingAdded => 'Nothing added yet.';

  @override
  String get nothingRecorded => 'Nothing recorded yet.';

  @override
  String get nothingSaved => 'Nothing was saved.';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsAllow => 'Allow notifications for Cash Flow in your phone or browser settings.';

  @override
  String get notificationsNone => 'No notifications';

  @override
  String get notificationsNoneText => 'When someone you share an account with adds, edits or deletes an entry, it shows here.';

  @override
  String get notificationsRead => 'Mark all read';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread notifications',
    );
    return '$_temp0';
  }

  @override
  String get notNow => 'Not now';

  @override
  String get notPaid => 'Not paid';

  @override
  String get notSaved => 'Not saved';

  @override
  String get notSet => 'Not set';

  @override
  String get notStarted => 'Not started';

  @override
  String get numberGrouping => 'Number grouping';

  @override
  String get numberGroupingText => 'Set by the currency; change it if you write numbers differently';

  @override
  String get numbers => 'Numbers';

  @override
  String get off => 'Off';

  @override
  String get ok => 'OK';

  @override
  String get on => 'On';

  @override
  String get onThisDevice => 'On this device';

  @override
  String get open => 'Open';

  @override
  String get openAgain => 'Open again';

  @override
  String openingBalance(String amount) {
    return 'Opening balance: $amount';
  }

  @override
  String get openIt => 'Open it';

  @override
  String openThe(String name) {
    return 'Open $name';
  }

  @override
  String get options => 'Options';

  @override
  String get outOnly => 'Out only';

  @override
  String get outOnlyLong => 'Cash Out only';

  @override
  String get outstanding => 'Outstanding';

  @override
  String get overdue => 'Overdue';

  @override
  String overdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Overdue by $days days',
      one: 'Overdue by 1 day',
    );
    return '$_temp0';
  }

  @override
  String get overview => 'Overview';

  @override
  String overviewBalance(String account) {
    return 'Balance in $account';
  }

  @override
  String overviewEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries in total',
    );
    return '$_temp0';
  }

  @override
  String get overviewIn => 'In this month';

  @override
  String get overviewMonths => 'Last 6 months';

  @override
  String get overviewOut => 'Out this month';

  @override
  String get overviewTopSpending => 'Top spending this month';

  @override
  String get paid => 'Paid';

  @override
  String paidLine(String amount) {
    return 'Paid $amount';
  }

  @override
  String get paperA4 => 'On A4 paper';

  @override
  String get paperA5 => 'On A5 paper';

  @override
  String get paperAsPdf => 'As a PDF';

  @override
  String get paperAsPicture => 'As a picture';

  @override
  String paperDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Files cannot be shared from here, so it was downloaded, $count pictures. Attach it in the chat.',
      one: 'Files cannot be shared from here, so it was downloaded. Attach it in the chat.',
    );
    return '$_temp0';
  }

  @override
  String paperFailed(String error) {
    return 'That did not work: $error';
  }

  @override
  String get paperRoll => 'On an 80 mm roll';

  @override
  String get paperSendMessage => 'Send as a message';

  @override
  String get paperSendPdf => 'Send as PDF';

  @override
  String get paperSendPicture => 'Send as picture';

  @override
  String get paperText => 'Text';

  @override
  String get partFailed => 'This part of Cash Flow could not be loaded. Check the connection and try again.';

  @override
  String get partPaid => 'Part paid';

  @override
  String get pdf => 'PDF';

  @override
  String get pdfAndCsv => 'PDF and CSV';

  @override
  String pdfFooter(String date, int page, int pages) {
    return 'Cash Flow  |  Generated $date  |  Page $page of $pages';
  }

  @override
  String get people => 'People';

  @override
  String get periodDaily => 'Daily';

  @override
  String periodFromTo(String from, String to) {
    return '$from  to  $to';
  }

  @override
  String get periodMonthly => 'Monthly';

  @override
  String get periodRange => 'Range';

  @override
  String get periodWeekly => 'Weekly';

  @override
  String get periodYearly => 'Yearly';

  @override
  String get person => 'Person';

  @override
  String get personEdit => 'Edit person';

  @override
  String get phone => 'Phone';

  @override
  String get phoneCountry => 'Phone numbers are from';

  @override
  String get phoneCountryText => 'Added to numbers saved without a country code when WhatsApp opens';

  @override
  String get phoneOptional => 'Phone (optional)';

  @override
  String get photoAttach => 'Attach a photo';

  @override
  String get photoChoose => 'Choose from gallery';

  @override
  String get photoFailed => 'Could not attach the photo.';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoTake => 'Take a photo';

  @override
  String get pinChange => 'Change PIN';

  @override
  String get pinChanged => 'PIN changed';

  @override
  String get pinChoose => 'Choose a PIN of 4 to 8 digits.';

  @override
  String get pinDeleteDigit => 'Delete a digit';

  @override
  String pinDigits(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n digits typed',
      one: '1 digit typed',
      zero: 'No digit typed',
    );
    return '$_temp0';
  }

  @override
  String get pinNotStored => 'The PIN could not be saved. Choose one again.';

  @override
  String get pinNotTheSame => 'The two were not the same. Choose a PIN of 4 to 8 digits.';

  @override
  String get pinRepeat => 'Type the same PIN again.';

  @override
  String get plainChange => 'Something changed in a shared account.';

  @override
  String get plainReminder => 'Something is due. Open the app to see it.';

  @override
  String get previewPdf => 'Preview PDF';

  @override
  String get previous => 'Previous';

  @override
  String get print => 'Print';

  @override
  String get privacyEmailSubject => 'Email about privacy';

  @override
  String get privacyInEnglish => 'This policy is written in English.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get profile => 'Your name and address';

  @override
  String get profileText => 'Shown on printed reports and PDFs, and to people you share accounts with.';

  @override
  String get projectNoticeGuest => 'This account can no longer be opened. Your other accounts are as they were. Only its owner can delete it.';

  @override
  String get projectNoticeOwner => 'This account can no longer be opened. Your other accounts are as they were. You can delete it, or leave it here.';

  @override
  String get projectNoticeTitle => 'Project accounts are no longer part of Cash Flow';

  @override
  String get putBack => 'Put back';

  @override
  String get quickLine => 'Quick line';

  @override
  String get quickLineExample => '500 petrol';

  @override
  String get quickLineHint => 'Type an amount, like 500 petrol';

  @override
  String get quickLineLabel => 'Amount and note';

  @override
  String get quickLineOther => 'Or was the amount';

  @override
  String get quickLineTip => 'Quick line: type 500 petrol';

  @override
  String get quickLineUndone => 'Taken back. It is in Recently deleted.';

  @override
  String get rangeCustom => 'Custom';

  @override
  String rankTimes(String name, int count) {
    return '$name  (${count}x)';
  }

  @override
  String receiptFor(String what) {
    return 'For $what';
  }

  @override
  String get receiptForLabel => 'For';

  @override
  String receiptHead(String title, String number, String date) {
    return '$title $number, $date';
  }

  @override
  String receiptNote(String note) {
    return 'Note: $note';
  }

  @override
  String get receiptNothing => 'Nothing';

  @override
  String receiptNothingUpTo(String date) {
    return 'Nothing, paid up to $date';
  }

  @override
  String receiptOwedFor(String amount, String what) {
    return '$amount for $what';
  }

  @override
  String receiptPaidUpTo(String date) {
    return 'Paid up to $date';
  }

  @override
  String receiptPayer(String label, String name) {
    return '$label $name';
  }

  @override
  String get receiptSend => 'Send the receipt';

  @override
  String get receivedBy => 'Received by';

  @override
  String get receivedFrom => 'Received from';

  @override
  String get recentlyDeleted => 'Recently deleted';

  @override
  String get reload => 'Reload';

  @override
  String get reloadApp => 'Reload the app';

  @override
  String reminderAt(String time) {
    return 'At $time';
  }

  @override
  String get reminderCopied => 'Reminder copied';

  @override
  String get reminderCopy => 'Copy the message';

  @override
  String get reminderEmailOpens => 'Opens your email app';

  @override
  String get reminderEvening => 'Evening';

  @override
  String get reminderMidday => 'Midday';

  @override
  String get reminderMorning => 'Morning';

  @override
  String get reminderNoApp => 'No app here can send that. Copy the message instead.';

  @override
  String get reminderOther => 'All other reminders';

  @override
  String get reminderOtherText => 'The day before, when something is late, on pay days and for savings goals';

  @override
  String get reminders => 'Reminders';

  @override
  String get reminderSend => 'Send a reminder';

  @override
  String reminderSkip(String name) {
    return 'Skip $name';
  }

  @override
  String get reminderSkipLast => 'Skip and finish';

  @override
  String remindersSent(int sent, int count) {
    return '$sent of $count reminders sent';
  }

  @override
  String get remindersText => 'When money is due, and for savings goals';

  @override
  String get reminderSubject => 'Payment reminder';

  @override
  String get reminderText => 'Sent from your own apps. You can change the message first.';

  @override
  String get reminderTextNext => 'Sent from your own apps. Once sent, the next one comes up.';

  @override
  String get reminderTextWho => 'Choose who in your messages app';

  @override
  String get reminderTimes => 'Reminder times';

  @override
  String get reminderTimesDay => 'On the day itself';

  @override
  String reminderTimesText(String times, String other) {
    return 'On the day at $times, all others at $other';
  }

  @override
  String get reminderTimesTodo => 'A thing to do comes at its own time.';

  @override
  String reminderTo(String name) {
    return 'Remind $name';
  }

  @override
  String get reminderWhatsAppWho => 'Choose who in WhatsApp';

  @override
  String get remove => 'Remove';

  @override
  String get rename => 'Rename';

  @override
  String get repeat => 'Repeat';

  @override
  String get report => 'Report';

  @override
  String get reportAdvances => 'Advances';

  @override
  String get reportAllAccounts => 'All accounts report';

  @override
  String get reportArrears => 'Arrears';

  @override
  String get reportBalances => 'Balances';

  @override
  String get reportBookings => 'Bookings';

  @override
  String get reportByCustomer => 'By customer';

  @override
  String get reportByDoctor => 'By doctor';

  @override
  String get reportByGroup => 'By group';

  @override
  String get reportByMonth => 'By month';

  @override
  String get reportByService => 'By service';

  @override
  String get reportChooseAccount => 'Choose at least one account';

  @override
  String get reportCollection => 'Collection';

  @override
  String get reportComingDays => 'Coming days';

  @override
  String get reportComingMonths => 'Coming months';

  @override
  String get reportComingUp => 'Coming up';

  @override
  String get reportCostPerYear => 'Cost per year';

  @override
  String get reportCustomerDues => 'Customer dues';

  @override
  String get reportDailySummary => 'Daily summary';

  @override
  String get reportDay => 'Day';

  @override
  String get reportDeposits => 'Deposits';

  @override
  String get reportDestinations => 'Destinations';

  @override
  String get reportDueDates => 'Due dates';

  @override
  String get reportDues => 'Dues';

  @override
  String get reportEmpty => 'Nothing to show yet.';

  @override
  String get reportFileTitle => 'Cash Flow report';

  @override
  String get reportGarments => 'Garments';

  @override
  String get reportLate => 'Late';

  @override
  String reportNoAccount(String type) {
    return 'No $type account yet';
  }

  @override
  String get reportNoAccountText => 'Add one from the account menu, then its reports show here.';

  @override
  String get reportNoEntries => 'No entries in this period.';

  @override
  String reportNotOfBook(String account) {
    return 'Showing all cash books. This page has nothing of $account, which is not a cash book.';
  }

  @override
  String reportNotOfType(String account, String type) {
    return 'Showing all cash books. This page has nothing of $account, which is a $type account.';
  }

  @override
  String reportOfTypes(String report, String type) {
    return '$report is a report for $type accounts.';
  }

  @override
  String reportOpenIs(String account, String type, String an) {
    String _temp0 = intl.Intl.selectLogic(
      an,
      {
        'yes': '$account is an $type account.',
        'other': '$account is a $type account.',
      },
    );
    return '$_temp0';
  }

  @override
  String reportOpenUnknown(String account) {
    return '$account is a type this version cannot open.';
  }

  @override
  String get reportOrders => 'Orders';

  @override
  String reportOtherCurrency(String code, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Totals are in $code only. $count books in another currency are left out of them.',
      one: 'Totals are in $code only. 1 book in another currency is left out of them.',
    );
    return '$_temp0';
  }

  @override
  String get reportOutstanding => 'Outstanding';

  @override
  String get reportPatientDues => 'Patient dues';

  @override
  String get reportPayments => 'Payments';

  @override
  String get reportPayroll => 'Payroll';

  @override
  String get reportPlannedAndReal => 'Planned and real';

  @override
  String get reportPlans => 'Plans';

  @override
  String get reportPriceChanges => 'Price changes';

  @override
  String get reportProgress => 'Progress';

  @override
  String get reportRounds => 'Rounds';

  @override
  String get reportRoutesAndBuses => 'Routes and buses';

  @override
  String get reports => 'Reports';

  @override
  String get reportSales => 'Sales';

  @override
  String get reportSavedByMonth => 'Saved by month';

  @override
  String get reportSpending => 'Spending';

  @override
  String get reportsText => 'The PDF opens with a summary table, then every account with its entries, running balance and totals. Your name and address from Settings appear in the header.';

  @override
  String get reportsTitle => 'Reports: all accounts';

  @override
  String get reportStock => 'Stock';

  @override
  String get reportSwitchOne => 'Switch to this account';

  @override
  String get reportSwitchSome => 'Switch to one of these accounts';

  @override
  String get reportTax => 'Tax';

  @override
  String get reportUnits => 'Units';

  @override
  String get reportUnknown => 'No such report';

  @override
  String get reportUnknownText => 'This address has no report. The reports of the open account are in the menu.';

  @override
  String get reportUnpaid => 'Unpaid';

  @override
  String get reportUse => 'Use';

  @override
  String get reportWork => 'Work';

  @override
  String get restore => 'Restore';

  @override
  String restoreAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restore $count accounts',
      one: 'Restore 1 account',
    );
    return '$_temp0';
  }

  @override
  String restoreBalance(String amount) {
    return 'balance $amount';
  }

  @override
  String get restoreBooksChanged => 'something changed meanwhile. Look at the list again';

  @override
  String restoreChoose(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'browser': 'Choose what to put back. A copy of everything in this browser is kept first, under Automatic backups. Accounts that are not ticked or not in this backup stay as they are.',
        'computer': 'Choose what to put back. A copy of everything on this computer is kept first, under Automatic backups. Accounts that are not ticked or not in this backup stay as they are.',
        'other': 'Choose what to put back. A copy of everything on this phone is kept first, under Automatic backups. Accounts that are not ticked or not in this backup stay as they are.',
      },
    );
    return '$_temp0';
  }

  @override
  String get restoreComesBack => 'It comes back by itself when you sign in.';

  @override
  String restoreCurrency(String now, String then) {
    return 'It is in $now now, and will be in $then again. No amount is converted.';
  }

  @override
  String restoreCurrencyFromDevice(String then) {
    return 'It is in the currency of the device now, and will be in $then again. No amount is converted.';
  }

  @override
  String restoreCurrencyToDevice(String now) {
    return 'It is in $now now, and will be in the currency of the device again. No amount is converted.';
  }

  @override
  String restoredAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts restored',
      one: '1 account restored',
    );
    return '$_temp0';
  }

  @override
  String restoreDeleted(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'browser': 'Deleted in this browser',
        'computer': 'Deleted on this computer',
        'other': 'Deleted on this phone',
      },
    );
    return '$_temp0';
  }

  @override
  String get restoredSettings => 'Settings restored';

  @override
  String restoreEntries(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String restoreEntriesBack(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown entries will come back.',
      one: '1 entry will come back.',
    );
    return '$_temp0';
  }

  @override
  String restoreEntriesChanged(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown entries changed since will be as in the backup.',
      one: '1 entry changed since will be as in the backup.',
    );
    return '$_temp0';
  }

  @override
  String restoreEntriesGone(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown entries not in the backup will be removed. They can be put back from Recently deleted.',
      one: '1 entry not in the backup will be removed. It can be put back from Recently deleted.',
    );
    return '$_temp0';
  }

  @override
  String restoreEntriesGoneSince(int count, String shown, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown entries written since $day will be removed. They can be put back from Recently deleted.',
      one: '1 entry written since $day will be removed. It can be put back from Recently deleted.',
    );
    return '$_temp0';
  }

  @override
  String restoreFailed(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get restoreFromFile => 'Restore from file';

  @override
  String restoreHere(String device, String side) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'browser': 'In this browser: $side',
        'computer': 'On this computer: $side',
        'other': 'On this phone: $side',
      },
    );
    return '$_temp0';
  }

  @override
  String restoreIn(String side) {
    return 'In the backup: $side';
  }

  @override
  String restoreLastChange(String day) {
    return 'last change $day';
  }

  @override
  String get restoreLeavesLines => 'The lines it wrote in your cash books stay as they are.';

  @override
  String restoreLinesOf(int count, String shown, String account) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown of these entries are lines of payments in $account, which stays as it is.',
      one: '1 of these entries is the line of a payment in $account, which stays as it is.',
    );
    return '$_temp0';
  }

  @override
  String restoreMissing(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'browser': 'Not in this browser',
        'computer': 'Not on this computer',
        'other': 'Not on this phone',
      },
    );
    return '$_temp0';
  }

  @override
  String restoreNameBack(String name) {
    return 'It is named $name now, and gets its old name back.';
  }

  @override
  String restoreNewer(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'browser': 'Newer in this browser',
        'computer': 'Newer on this computer',
        'other': 'Newer on this phone',
      },
    );
    return '$_temp0';
  }

  @override
  String get restoreNewerBackup => 'Newer in the backup';

  @override
  String get restoreNewerText => 'This backup was made with a newer version of Cash Flow. Update the app, then restore it.';

  @override
  String get restoreNewerTitle => 'Update Cash Flow first';

  @override
  String get restoreNoAccounts => 'This backup has no accounts.';

  @override
  String restoreNothing(String error) {
    return 'Nothing was restored: $error';
  }

  @override
  String restoreNotSaved(String done) {
    return '$done, but not saved yet. Keep this page open for now.';
  }

  @override
  String get restoreNotYours => 'Somebody shares this one with you. Only its owner can restore it.';

  @override
  String restoreOf(String date) {
    return 'Backup of $date';
  }

  @override
  String get restoreOnlyCategories => 'Its categories and monthly limit will be as in the backup.';

  @override
  String get restoreOnlySettings => 'Its settings will be as in the backup.';

  @override
  String get restoreOtherAccount => 'Another Google account';

  @override
  String get restoreOtherAccountText => 'This backup belongs to another Google account. Sign in with that one to restore it.\n\nIf you deleted your Cash Flow account after making it, sign out, restore it, then sign in again.';

  @override
  String restoreRecords(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String restoreRecordsBack(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown records will come back.',
      one: '1 record will come back.',
    );
    return '$_temp0';
  }

  @override
  String restoreRecordsChanged(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown records changed since will be as in the backup.',
      one: '1 record changed since will be as in the backup.',
    );
    return '$_temp0';
  }

  @override
  String restoreRecordsGone(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown records not in the backup will be removed. The copy that is kept first still has them.',
      one: '1 record not in the backup will be removed. The copy that is kept first still has it.',
    );
    return '$_temp0';
  }

  @override
  String restoreRecordsGoneSince(int count, String shown, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown records written since $day will be removed. The copy that is kept first still has them.',
      one: '1 record written since $day will be removed. The copy that is kept first still has it.',
    );
    return '$_temp0';
  }

  @override
  String get restoreSame => 'The same';

  @override
  String get restoreSettings => 'Settings too';

  @override
  String get restoreSettingsText => 'Your name, address and phone, the currency, how numbers are shown, the first day of the week and the theme.';

  @override
  String get restoreSignIn => 'Sign in with Google and your books come back by themselves. Use the Google account they belong to: another one cannot save them online.';

  @override
  String get restoreTheSettings => 'Restore the settings';

  @override
  String get restoreTitle => 'Restore a backup';

  @override
  String restoreTransfersBoth(int count, String shown, String account) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown transfers will change in $account too, which has the other half.',
      one: '1 transfer will change in $account too, which has the other half.',
    );
    return '$_temp0';
  }

  @override
  String restoreTransfersHere(int count, String shown, String account) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown transfers will change here only: you can only view $account, which has the other half.',
      one: '1 transfer will change here only: you can only view $account, which has the other half.',
    );
    return '$_temp0';
  }

  @override
  String restoreUndoFailed(String error) {
    return 'It could not be undone: $error';
  }

  @override
  String get restoreUndone => 'Everything is as it was before the restore';

  @override
  String get restoreUnreadable => 'This backup cannot be read';

  @override
  String get restoreWhose => 'This backup does not say whose it is. Restore it only if these are your own books.';

  @override
  String get roleEditor => 'Can edit';

  @override
  String get roleEditorText => 'Add, change and delete entries. Every change is logged with the previous value.';

  @override
  String get roleHelp => 'What each role can do';

  @override
  String roleMeans(String role, String text) {
    return '$role. $text';
  }

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleViewerText => 'See every entry, the totals, reports and the change history, but cannot change anything.';

  @override
  String get save => 'Save';

  @override
  String get saveAndContinue => 'Save & continue';

  @override
  String get saveAndExit => 'Save & exit';

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String get saveAsPdf => 'Save as PDF';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get saved => 'Saved';

  @override
  String get saveNot => 'Do not save';

  @override
  String get search => 'Search';

  @override
  String get searchClose => 'Close search';

  @override
  String get sectionBusiness => 'Business';

  @override
  String get sectionPersonal => 'Personal';

  @override
  String get selectAll => 'Select all';

  @override
  String get send => 'Send';

  @override
  String get settings => 'Settings';

  @override
  String get settingsCurrencyText => 'For books with no currency of their own. Type to search by name or code';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settled => 'Settled';

  @override
  String get share => 'Share';

  @override
  String get shareAccount => 'Share account';

  @override
  String get shareConnect => 'Connect with Google to share';

  @override
  String get shared => 'Shared';

  @override
  String get sharedAccount => 'A shared account';

  @override
  String get sharedByYou => 'People you shared with';

  @override
  String sharedByYouEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries by you',
      one: '1 entry by you',
    );
    return '$_temp0';
  }

  @override
  String sharedByYouEntriesLast(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries by you, last $date',
      one: '1 entry by you, last $date',
    );
    return '$_temp0';
  }

  @override
  String get sharedByYouNone => 'You have not shared an account yet. Open Accounts, choose one, then Share, and invite someone by their Gmail address or a QR code.';

  @override
  String sharedFrom(String name) {
    return 'From $name';
  }

  @override
  String get sharedFromOwner => 'From the owner';

  @override
  String get sharedNoAccounts => 'No accounts yet.';

  @override
  String get sharedNoneByThem => 'no entries yet';

  @override
  String get sharedNoneByYou => 'no entries by you yet';

  @override
  String get sharedOnlyYou => 'Only you';

  @override
  String get sharedWithOthers => 'Shared with others';

  @override
  String get sharedWithYou => 'Shared with you';

  @override
  String get shareEmailHas => 'They already have access';

  @override
  String get shareEmailOwn => 'That is your own address';

  @override
  String get shareEmailWrong => 'Type an email address, like ali.khan@gmail.com';

  @override
  String shareOffline(String account) {
    return 'You are offline: your books are saved only on this device. To share \"$account\", sign in with Google. Your books are then saved online, so they are not lost, and the people you share with see every entry.';
  }

  @override
  String get shareSignIn => 'Sign in with Google to share this account. The people you share it with sign in too, and see every entry on their phone or the web. Your books are also saved online, so they are not lost.';

  @override
  String get sharing => 'Sharing';

  @override
  String get sharingCheck => 'Check for changes';

  @override
  String get sidebarCloseKeys => 'Close sidebar (Ctrl+B)';

  @override
  String get sidebarOpen => 'Open sidebar';

  @override
  String get sidebarOpenKeys => 'Open sidebar (Ctrl+B)';

  @override
  String get sidebarResize => 'Drag to resize, double-click to reset';

  @override
  String get signatureAndDate => 'Signature and date';

  @override
  String get signInFailed => 'Could not sign in with Google. Check the connection and try again.';

  @override
  String get signingIn => 'Signing in';

  @override
  String get signInNotOnDesktop => 'Sign in on the web or the Android app. This desktop app keeps its books on this device.';

  @override
  String get signInNotSetUp => 'Cloud sign-in is not set up in this build yet';

  @override
  String get signInOpening => 'Opening Google…';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutLock => 'App lock is turned off.';

  @override
  String signOutLost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes have not reached the cloud yet and will be lost if this device is offline.',
      one: '1 change has not reached the cloud yet and will be lost if this device is offline.',
    );
    return '$_temp0';
  }

  @override
  String get signOutText => 'Your books stay in the cloud and come back when you sign in again. The copy on this device is removed.';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String sizeKb(String size) {
    return '$size KB';
  }

  @override
  String sizeMb(String size) {
    return '$size MB';
  }

  @override
  String get skip => 'Skip';

  @override
  String get someone => 'Someone';

  @override
  String get soon => 'Soon';

  @override
  String get sortAToZ => 'A to Z';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortOldest => 'Oldest';

  @override
  String get sortOrder => 'Order';

  @override
  String get sortZToA => 'Z to A';

  @override
  String stepOf(int at, int count) {
    return '$at of $count';
  }

  @override
  String get stillOutstanding => 'Still outstanding';

  @override
  String get stillOwed => 'Still owed';

  @override
  String get stop => 'Stop';

  @override
  String get sumIn => 'Cash in';

  @override
  String get summary => 'Summary';

  @override
  String summaryBalance(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Net balance across $count accounts',
    );
    return '$_temp0';
  }

  @override
  String summaryEntries(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries, last on $date',
    );
    return '$_temp0';
  }

  @override
  String summaryShare(String percent) {
    return 'Cash out is $percent% of all money moved';
  }

  @override
  String get sumOut => 'Cash out';

  @override
  String get syncDone => 'Synced to the cloud';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncOffline => 'Offline, saved on this device';

  @override
  String syncOfflineWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offline, $count changes waiting',
      one: 'Offline, 1 change waiting',
    );
    return '$_temp0';
  }

  @override
  String get syncPaused => 'Sync paused, tap for details';

  @override
  String get syncRunning => 'Syncing…';

  @override
  String syncToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes to sync',
      one: '1 change to sync',
    );
    return '$_temp0';
  }

  @override
  String get tagline => 'All in one finance and expense management solution';

  @override
  String get textMessage => 'Text message';

  @override
  String get thankYou => 'Thank you';

  @override
  String theDay(String day) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        '1': 'the 1st',
        '2': 'the 2nd',
        '3': 'the 3rd',
        '21': 'the 21st',
        '22': 'the 22nd',
        '23': 'the 23rd',
        'other': 'the ${day}th',
      },
    );
    return '$_temp0';
  }

  @override
  String get theLastDay => 'the last day';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get thisMonth => 'This month';

  @override
  String get thisYear => 'This year';

  @override
  String get time => 'Time';

  @override
  String get toCome => 'To come';

  @override
  String get today => 'Today';

  @override
  String get todayInside => 'today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get total => 'Total';

  @override
  String get totalCashIn => 'Total Cash In';

  @override
  String get totalCashOut => 'Total Cash Out';

  @override
  String totalOf(String currency) {
    return 'Total $currency';
  }

  @override
  String get totalReceived => 'Total received';

  @override
  String get trackNote => 'Don\'t forget to track your expenses';

  @override
  String get trackNoteAsk => 'Remind me to track my expenses';

  @override
  String trackNoteText(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'When you have not opened the app for $days days',
      one: 'When you have not opened the app for 1 day',
    );
    return '$_temp0';
  }

  @override
  String get transactions => 'Transactions';

  @override
  String get transactionsAll => 'All transactions';

  @override
  String get transactionsNone => 'No transactions';

  @override
  String get transactionsNoneText => 'Nothing matches this period and filter.';

  @override
  String get transactionsSearchHint => 'Search notes or account';

  @override
  String get transfer => 'Transfer';

  @override
  String transferDone(String amount, String from, String to) {
    return 'Moved $amount from $from to $to';
  }

  @override
  String get transferFrom => 'From';

  @override
  String get transferMoney => 'Transfer money';

  @override
  String get transferNeedsTwo => 'You need two accounts';

  @override
  String get transferNeedsTwoText => 'Create another account to move money between them.';

  @override
  String transferNoOther(String currency) {
    return 'No other account is in $currency. To move money between two currencies, write a Cash Out in one account and a Cash In in the other, each with its own amount.';
  }

  @override
  String transferNoteFrom(String account) {
    return 'Transfer from $account';
  }

  @override
  String transferNoteTo(String account) {
    return 'Transfer to $account';
  }

  @override
  String transferOnlySame(String currency) {
    return 'Only accounts in $currency are listed. To move money between two currencies, write a Cash Out in one account and a Cash In in the other, each with its own amount.';
  }

  @override
  String get transferPutBack => 'Transfer put back';

  @override
  String get transferSameAccount => 'Pick two different accounts';

  @override
  String get transferSwap => 'Swap';

  @override
  String get transferText => 'Records a Cash Out in the first account and a Cash In in the second. Editing or deleting one side updates the other.';

  @override
  String get transferTo => 'To';

  @override
  String get transferTwoCurrencies => 'These two accounts are in different currencies';

  @override
  String get tryAgain => 'Try again';

  @override
  String get turnOff => 'Turn off';

  @override
  String get typeBills => 'Bills, To-do and Subscriptions';

  @override
  String get typeBillsText => 'Bills that come again, and things to buy, collect or pay, with a reminder';

  @override
  String get typeBookings => 'Bookings and Rentals';

  @override
  String get typeBookingsText => 'Whole hires by date: a hall, tents, a car or a bus';

  @override
  String get typeBus => 'Bus Fare';

  @override
  String get typeBusText => 'Seats sold by day and trip, with a ticket for each passenger';

  @override
  String get typeClinic => 'Clinic';

  @override
  String get typeClinicText => 'Patients by day, fees collected and each doctor\'s share';

  @override
  String get typeCommittee => 'Committee';

  @override
  String get typeCommitteeText => 'Group savings: everyone pays each round, one member takes the pot';

  @override
  String get typeDebt => 'Debt Tracker';

  @override
  String get typeDebtText => 'Money lent and borrowed, person by person';

  @override
  String get typeExpense => 'Expense Tracker';

  @override
  String get typeExpenseText => 'A cash book: money in and money out';

  @override
  String get typeFees => 'Fee Collection';

  @override
  String get typeFeesText => 'An academy, tuition or gym with monthly fees';

  @override
  String get typeGrocery => 'Grocery and Ration';

  @override
  String get typeGroceryText => 'The month\'s ration list, bought against a budget';

  @override
  String get typeGroup => 'Group Expenses';

  @override
  String get typeGroupText => 'A trip, shared flat or dinner split between people';

  @override
  String get typeInstalments => 'Instalment Plans';

  @override
  String get typeInstalmentsText => 'Goods or money on instalments, with who is due and who is late';

  @override
  String get typeInvoices => 'Invoices';

  @override
  String get typeInvoicesText => 'Bills for work or goods, with payments and who is late';

  @override
  String get typeNeedsNewer => 'Needs a newer app';

  @override
  String get typeProjectGone => 'Project, no longer opens';

  @override
  String get typeRent => 'Rent and Tenants';

  @override
  String get typeRentText => 'Properties rented out, month by month';

  @override
  String get typeSavings => 'Savings Goal';

  @override
  String get typeSavingsText => 'Saving towards a target amount by a date';

  @override
  String typeShared(String type) {
    return '$type  ·  Shared';
  }

  @override
  String get typeShop => 'Shop';

  @override
  String get typeShopText => 'A point of sale with products, barcodes and stock';

  @override
  String get typeStaff => 'Staff and Salary';

  @override
  String get typeStaffText => 'Employees, advances and monthly pay';

  @override
  String get typeTailor => 'Tailor';

  @override
  String get typeTailorText => 'Customers\' measurements, orders and delivery days';

  @override
  String get undo => 'Undo';

  @override
  String get unitKg => 'Kilogram';

  @override
  String get unitKgShort => 'kg';

  @override
  String get unitLitre => 'Litre';

  @override
  String get unitLitreShort => 'L';

  @override
  String get unitPack => 'Pack';

  @override
  String get unitPackShort => 'pack';

  @override
  String get unitPiece => 'Piece';

  @override
  String get unitPieceShort => 'pc';

  @override
  String get unlockReason => 'Open Cash Flow';

  @override
  String get updateNoticeTitle => 'Update Cash Flow to open this account';

  @override
  String updateNoticeTyped(String type) {
    return 'This account is a $type, which this version of the app cannot open yet. Its data is safe and stays as it is. Update the app to open it.';
  }

  @override
  String get updateNoticeUnknown => 'This account is made with a newer version of Cash Flow, which this version of the app cannot open yet. Its data is safe and stays as it is. Update the app to open it.';

  @override
  String get updateReady => 'A new version of Cash Flow is ready';

  @override
  String get usageBackupSaved => 'Backup saved';

  @override
  String get usageCounting => 'Counting users per country';

  @override
  String get usageCrashText => 'A crash report holds the kind of error, the place in the code, the version of the app and the device type, and on Android the phone\'s model and Android version. It has no ID.';

  @override
  String get usageDelete => 'Delete this information';

  @override
  String get usageDeletedText => 'This device no longer sends information for counting users per country.';

  @override
  String get usageDeleteFailed => 'Could not delete. Check the connection and try again.';

  @override
  String get usageDeleteHint => 'Also stops this device sending it, and turns the switch off';

  @override
  String get usageDeleteText => 'It will be removed from the cloud together with the usage counts, and this device will stop sending both, and crash reports too. Your accounts and entries are not affected.';

  @override
  String get usageDeleteTitle => 'Delete this information?';

  @override
  String get usageDevice => 'Device';

  @override
  String get usageFirstRun => 'First run';

  @override
  String get usageIconShortcut => 'Icon shortcut';

  @override
  String get usageNoneYet => 'None yet';

  @override
  String get usageNotCounted => 'Not counted';

  @override
  String get usageNotDetected => 'Not detected';

  @override
  String get usageNote => 'To count users and find faults, Cash Flow sends a random ID, your country, currency and device type, a few counts of how the app is used, and a crash report when something breaks. Never your name, amounts or entries. You can turn this off or delete it in Settings.';

  @override
  String get usageNothingWritten => 'Nothing was written';

  @override
  String get usageNoticeText => 'Cash Flow now also sends a crash report when something breaks, and a few counts of how the app is used: its version, your language, whether you are signed in, which account types you opened, which walkthroughs you finished or skipped, whether you saved a backup, and whether you used a shortcut on the app\'s icon.\n\nNever your name, amounts or entries.\n\nYou can see the counts, and turn this off at any time, in Settings under Usage statistics.';

  @override
  String get usageNoticeTitle => 'Help find faults';

  @override
  String get usageNotKnown => 'Not known';

  @override
  String get usageNotSent => 'Not sent yet: only this, never your name or entries.';

  @override
  String get usageNotUsed => 'Not used';

  @override
  String get usageRandomId => 'Random ID';

  @override
  String get usageSent => 'Sent: only this, never your name or entries.';

  @override
  String get usageSignedIn => 'Signed in';

  @override
  String get usageSomethingWritten => 'Something was written';

  @override
  String get usageStatistics => 'Usage statistics';

  @override
  String get usageSwitch => 'Send crash reports and usage counts';

  @override
  String get usageSwitchDeleted => 'Off since you deleted this information. Turning it on also sends your random ID, country, currency and device type again.';

  @override
  String get usageSwitchText => 'To find faults and see how the app is used. Never your name, amounts or entries.';

  @override
  String get usageTypesOpened => 'Types opened';

  @override
  String get usageUsed => 'Used';

  @override
  String get usageWalkthroughs => 'Walkthroughs';

  @override
  String get version => 'Version';

  @override
  String get videoWatch => 'Watch the video';

  @override
  String get viewOnly => 'View only';

  @override
  String get viewOnlyAccount => 'You can only view this account.';

  @override
  String get viewOnlyShared => 'View only: shared with you';

  @override
  String get weekStart => 'Week starts on';

  @override
  String get welcomeContinue => 'Continue';

  @override
  String get welcomeDevices => 'See the same data on all your devices';

  @override
  String get welcomeKeep => 'Keep your data after reinstalling the app or changing your phone';

  @override
  String get welcomeLater => 'Google can be connected later via side menu';

  @override
  String get welcomeName => 'Name or business name';

  @override
  String get welcomeNotify => 'Get a notification when someone adds, changes or removes an entry in a shared account';

  @override
  String get welcomeOffline => 'Continue offline';

  @override
  String get welcomeOfflineText => 'Cash Flow works offline. Your entries are saved only on this device.';

  @override
  String get welcomeShare => 'Share an account and work on it with friends and family';

  @override
  String get welcomeSignInTo => 'Sign in with Google to:';

  @override
  String get welcomeTitle => 'Welcome to Cash Flow';

  @override
  String withNote(String what, String note) {
    return '$what: $note';
  }

  @override
  String wordsByDay(String before, String than) {
    return 'By this day last month you had spent $before. This month is $than.';
  }

  @override
  String wordsByDaySame(String before) {
    return 'By this day last month you had spent $before. This month is the same.';
  }

  @override
  String wordsComesBack(String note, String amount, String day) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        '1': '1st',
        '2': '2nd',
        '3': '3rd',
        '21': '21st',
        '22': '22nd',
        '23': '23rd',
        '31': '31st',
        'other': '${day}th',
      },
    );
    return '$note, about $amount, around the $_temp0';
  }

  @override
  String wordsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You recorded on $count days this month.',
      one: 'You recorded on 1 day this month.',
    );
    return '$_temp0';
  }

  @override
  String wordsLess(String amount) {
    return '$amount less';
  }

  @override
  String wordsMonthLeft(String month, String cashIn, String cashOut, String left) {
    return 'In $month you received $cashIn and spent $cashOut. $left is left over.';
  }

  @override
  String wordsMonthOver(String month, String cashIn, String cashOut, String over) {
    return 'In $month you received $cashIn and spent $cashOut. That is $over more than came in.';
  }

  @override
  String wordsMore(String amount) {
    return '$amount more';
  }

  @override
  String wordsMost(String name, String amount) {
    return 'Most went to $name: $amount.';
  }

  @override
  String get wordsNoCashIn => 'No cash in this month yet';

  @override
  String get wordsNothingByDay => 'Nothing spent by this day last month';

  @override
  String wordsOfCashIn(String amount) {
    return 'Of $amount cash in';
  }

  @override
  String get wordsSameByDay => 'The same as by this day last month';

  @override
  String wordsShort(String amount) {
    return '$amount short';
  }

  @override
  String wordsThanByDay(String than) {
    return '$than than by this day last month';
  }

  @override
  String wordsWeek(String last, String usual, String than) {
    return 'Last 7 days: $last. A usual week: $usual. That is $than.';
  }

  @override
  String wordsWeekSame(String last, String usual) {
    return 'Last 7 days: $last. A usual week: $usual. That is the same.';
  }

  @override
  String get yearStart => 'Year starts in';

  @override
  String get yearStartText => 'For Yearly, This year and the yearly reports';

  @override
  String get yes => 'yes';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get yesterdayInside => 'yesterday';

  @override
  String get you => 'You';
}
