import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../core/utils/country_formats.dart';
import '../core/utils/currencies.dart';
import '../core/utils/formatters.dart';
import '../core/utils/phone_countries.dart';
import '../data/models/models.dart';
import '../l10n/language.dart';
import '../services/lock_phone.dart';
import 'lock_settings.dart';
import 'period.dart';

/// When a phone tells what is due, in minutes after midnight: on the day itself, of which midday and evening can be off, and at all other times.
typedef ReminderTimes = ({int morning, int? midday, int? evening, int other});

const ReminderTimes usualTimes = (morning: 9 * 60, midday: 13 * 60, evening: 18 * 60, other: 10 * 60);

enum ReminderTime { morning, midday, evening, other }

class SettingsController extends ChangeNotifier {
  final SharedPreferences _prefs;
  final LockFile? _lockFile;

  SettingsController(this._prefs, {this._lockFile}) {
    _apply();
  }

  static const _kTheme = 'theme_mode';
  static const _kCurrency = 'currency';
  static const _kCurrencyCode = 'currency_code';
  static const _kGrouping = 'grouping';
  static const _kDecimals = 'decimals';
  static const _kSymbolAfter = 'symbol_after';
  static const _kWeekStart = 'week_start';
  static const _kClock24 = 'clock_24';
  static const _kYearStart = 'year_start';
  static const _kPhoneCountry = 'phone_country';
  static const _kName = 'profile_name';
  static const _kAddress = 'profile_address';
  static const _kPhone = 'profile_phone';
  static const _kUserId = 'local_user_id';
  static const _kLastAccount = 'last_account';
  static const _kOnboarded = 'onboarded';

  ThemeMode get themeMode => ThemeMode.values.firstWhere(
    (m) => m.name == _prefs.getString(_kTheme),
    orElse: () => ThemeMode.system,
  );

  /// Before one is picked: the device's region's, or for books started when the app only knew rupees, the one matching their symbol.
  Currency get currencyInfo {
    final picked = Currency.byCode(_prefs.getString(_kCurrencyCode));
    if (picked != null) return picked;
    // Not in the list when an install that never picked one was welcomed: it keeps what it has shown since.
    Currency? known(Currency? c) => onboarded && const {'MMK', 'GNF', 'XOF'}.contains(c?.code) ? null : c;
    final symbol = _prefs.getString(_kCurrency);
    if (symbol != null) {
      return known(currencies.where((c) => c.symbol == symbol).firstOrNull) ?? Currency.byCode('PKR')!;
    }
    return known(Currency.forCountry(country)) ?? known(Currency.forCountry(_languageRegion)) ?? Currency.byCode('USD')!;
  }

  static String? get _languageRegion => PlatformDispatcher.instance.locale.countryCode;

  static const _kLanguage = 'language';

  /// The chosen one. The app is in [Language.current], which is English when the texts of this one could not be fetched.
  Language get language => Language.of(_prefs.getString(_kLanguage));

  /// Throws when its texts cannot be fetched, and then nothing changes.
  Future<void> setLanguage(Language to) async {
    if (await Language.speak(to)) await _set(_prefs.setString(_kLanguage, to.code));
  }

  static const _kCountry = 'country_code';

  String? get country => _prefs.getString(_kCountry);
  Future<void> setCountry(String code) => _set(_prefs.setString(_kCountry, code));

  /// Whose week and clock are shown until the Welcome is over. An install from before they came from the country has none.
  String? get _newIn => onboarded ? null : country ?? _languageRegion;

  static const _kInstallId = 'install_id';
  static const _kInstallReported = 'install_reported';

  /// Separate from [userId], so it cannot be tied to their account or their books.
  String get installId {
    var id = _prefs.getString(_kInstallId);
    if (id == null) {
      id = const Uuid().v4();
      _prefs.setString(_kInstallId, id);
    }
    return id;
  }

  String? get installReported => _prefs.getString(_kInstallReported);
  Future<void> setInstallReported(String what) => _prefs.setString(_kInstallReported, what);
  Future<void> clearInstallReported() async {
    await _prefs.remove(_kCountsReported);
    await _set(_prefs.remove(_kInstallReported));
  }

  static const _kInstallStatsOff = 'install_stats_off';

  /// They deleted what this install reported, so it reports nothing more.
  bool get installStatsOff => _prefs.getBool(_kInstallStatsOff) ?? false;
  Future<void> setInstallStatsOff(bool v) => _set(_prefs.setBool(_kInstallStatsOff, v));

  static const _kUsageOff = 'usage_off';
  static const _kUsageTold = 'usage_told';

  /// Crash reports and usage counts. Who deleted what this install reported before there was a switch wants neither.
  bool get usageOff => _prefs.getBool(_kUsageOff) ?? installStatsOff;
  Future<void> setUsageOff(bool v) => _set(_prefs.setBool(_kUsageOff, v));

  /// They read what is sent: in the Welcome, in the notice, or at the switch in Settings.
  bool get usageTold => _prefs.getBool(_kUsageTold) ?? false;
  Future<void> setUsageTold() => _prefs.setBool(_kUsageTold, true);

  bool get mayReport => onboarded && usageTold && !usageOff;

  /// Their own choice. On again after a deletion, the install record is sent again too.
  Future<void> chooseUsage(bool on) async {
    await setUsageTold();
    if (on) await _prefs.setBool(_kInstallStatsOff, false);
    await setUsageOff(!on);
  }

  /// The run in which the app was set up.
  bool firstRun = false;

  /// The Welcome is over.
  Future<void> welcomed() async {
    firstRun = true;
    await _prefs.setBool(_kFirstEntry, false);
    await setOnboarded();
  }

  static const _kFirstEntry = 'first_entry';
  static const _kTypesOpened = 'types_opened';
  static const _kGuideEnds = 'guide_ends';
  static const _kBackupSaved = 'backup_saved';
  static const _kShortcutUsed = 'shortcut_used';
  static const _kCountsReported = 'counts_reported';
  static const _kCrashDay = 'crash_day';

  // What is counted (lib/services/usage_counts.dart). None is a preference, so none notifies listeners.

  /// Whether something was written in the first run. Null when the app was in use before this was counted.
  bool? get firstEntry => _prefs.getBool(_kFirstEntry);
  Future<void> setFirstEntry() => _prefs.setBool(_kFirstEntry, true);

  Set<String> get typesOpened => {...?_prefs.getStringList(_kTypesOpened)};
  Future<void> setTypeOpened(String type) async {
    if (!typesOpened.contains(type)) await _prefs.setStringList(_kTypesOpened, [...typesOpened, type]);
  }

  /// The walkthroughs seen, by account type: true when it was finished once, false when it was only skipped.
  Map<String, bool> get guideEnds => {
    for (final s in _prefs.getStringList(_kGuideEnds) ?? const <String>[])
      if (s.split(':') case [final type, final end]) type: end == 'finished',
  };
  Future<void> setGuideEnd(String type, {required bool finished}) async {
    final ends = guideEnds;
    ends[type] = finished || (ends[type] ?? false);
    await _prefs.setStringList(_kGuideEnds, [
      for (final MapEntry(:key, :value) in ends.entries) '$key:${value ? 'finished' : 'skipped'}',
    ]);
  }

  bool get backupSaved => _prefs.getBool(_kBackupSaved) ?? false;
  Future<void> setBackupSaved() => _prefs.setBool(_kBackupSaved, true);

  /// An entry form was opened from a shortcut on the app's icon.
  bool get shortcutUsed => _prefs.getBool(_kShortcutUsed) ?? false;
  Future<void> setShortcutUsed() => _prefs.setBool(_kShortcutUsed, true);

  static const _kBackupMark = 'backup_mark';
  static const _kCopyOut = 'copy_out';
  static const _kCopyAsked = 'copy_asked';
  static const _kStorageAsked = 'storage_asked';
  static const _kBackupsLeft = 'backups_left';

  /// The state of the books at the last automatic backup (`LedgerRepository.mark`).
  String? get backupMark => _prefs.getString(_kBackupMark);
  Future<void> setBackupMark(String v) => _prefs.setString(_kBackupMark, v);

  DateTime? _time(String key) => switch (_prefs.getInt(key)) {
    null => null,
    final ms => DateTime.fromMillisecondsSinceEpoch(ms),
  };

  /// When the newest backup that was sent or saved outside the app was made.
  DateTime? get copyOut => _time(_kCopyOut);
  Future<void> setCopyOut(DateTime made) async {
    if (copyOut?.isAfter(made) ?? false) return;
    await _set(_prefs.setInt(_kCopyOut, made.millisecondsSinceEpoch));
  }

  Future<void> setCopyAsked(DateTime at) => _prefs.setInt(_kCopyAsked, at.millisecondsSinceEpoch);

  static bool _lately(DateTime? t, DateTime now) => t != null && now.difference(t).abs() < const Duration(days: 14);

  bool copyIsOld(DateTime now) => !_lately(copyOut, now);

  bool copyToAsk(DateTime now) => copyIsOld(now) && !_lately(_time(_kCopyAsked), now);

  /// Backups of erased books are still to be removed.
  bool get backupsLeft => _prefs.getBool(_kBackupsLeft) ?? false;
  Future<void> setBackupsLeft(bool v) => _prefs.setBool(_kBackupsLeft, v);

  bool get storageAsked => _prefs.getBool(_kStorageAsked) ?? false;
  Future<void> setStorageAsked() => _prefs.setBool(_kStorageAsked, true);

  /// They were about books that are being erased.
  Future<void> forgetBackups() async {
    await _prefs.remove(_kBackupMark);
    await _prefs.remove(_kCopyAsked);
    await _set(_prefs.remove(_kCopyOut));
  }

  /// What a backup file carries of the settings: this list and nothing else. No id, nothing of the sign in.
  Map<String, Object?> get forBackup => {
    'currency': currencyInfo.code,
    'symbol': currency,
    'grouping': grouping.name,
    'decimals': decimals,
    'week_start': weekStart,
    'name': name,
    'address': address,
    'phone': phone,
    'theme': themeMode.name,
    // Only what was chosen: elsewhere the rest stays as it is.
    'symbol_after': ?_prefs.getBool(_kSymbolAfter),
    'clock_24': ?chosenClock,
    'year_start': ?_prefs.getInt(_kYearStart),
    'phone_country': ?_prefs.getString(_kPhoneCountry),
  };

  /// Whatever this app does not know stays as it is here. For [undo], what was not chosen before is not chosen again.
  Future<void> takeFromBackup(Map<String, Object?> saved, {bool undo = false}) async {
    if (saved['currency'] case final String code when Currency.byCode(code) != null) await _prefs.setString(_kCurrencyCode, code);
    if (saved['symbol'] case final String symbol) await _prefs.setString(_kCurrency, symbol);
    if (saved['grouping'] case final String g when NumberGrouping.values.any((v) => v.name == g)) await _prefs.setString(_kGrouping, g);
    if (saved['decimals'] case final int d when d >= 0 && d <= 2) await _prefs.setInt(_kDecimals, d);
    if (saved['week_start'] case final int d when d >= DateTime.monday && d <= DateTime.sunday) await _prefs.setInt(_kWeekStart, d);
    for (final (key, value) in [(_kName, saved['name']), (_kAddress, saved['address']), (_kPhone, saved['phone'])]) {
      if (value is String) await _prefs.setString(key, value);
    }
    for (final key in [_kSymbolAfter, _kClock24, _kYearStart, _kPhoneCountry]) {
      if (undo && !saved.containsKey(key)) await _prefs.remove(key);
    }
    if (saved['symbol_after'] case final bool v) await _prefs.setBool(_kSymbolAfter, v);
    if (saved['clock_24'] case final bool v) await _prefs.setBool(_kClock24, v);
    if (saved['year_start'] case final int m when m >= DateTime.january && m <= DateTime.december) await _prefs.setInt(_kYearStart, m);
    if (saved['phone_country'] case final String code when PhoneCountry.byCode(code) != null) await _prefs.setString(_kPhoneCountry, code);
    if (saved['theme'] case final String t when ThemeMode.values.any((v) => v.name == t)) await _prefs.setString(_kTheme, t);
    _apply();
    notifyListeners();
  }

  /// The counts as they were sent last.
  String? get countsReported => _prefs.getString(_kCountsReported);
  Future<void> setCountsReported(String what) => _prefs.setString(_kCountsReported, what);

  /// How many crash reports were sent on [day].
  int crashesOn(String day) => switch (_prefs.getString(_kCrashDay)?.split(' ')) {
    [final d, final n] when d == day => int.tryParse(n) ?? 0,
    _ => 0,
  };
  Future<void> setCrashesOn(String day, int n) => _prefs.setString(_kCrashDay, '$day $n');

  String get currency => _prefs.getString(_kCurrency) ?? currencyInfo.symbol;

  /// What tells this device's currency from another: its code. A symbol typed by hand that belongs to no one currency
  /// is its own, so that two currencies are never taken for one.
  String get currencyKey {
    String bare(String s) => s.replaceAll('.', '').trim().toUpperCase();
    final typed = bare(currency);
    bool means(Currency c) => bare(c.symbol) == typed || c.code == typed;
    if (typed.isEmpty || means(currencyInfo)) return currencyInfo.code;
    final all = currencies.where(means).toList();
    return all.length == 1 ? all.single.code : currency;
  }

  /// The currency an account's amounts are in: its own, or else this device's.
  BookCurrency currencyOf(Account? a) => a?.currency ?? (code: currencyKey, symbol: currency);
  NumberGrouping get grouping => NumberGrouping.values.firstWhere(
    (g) => g.name == _prefs.getString(_kGrouping),
    orElse: () => currencyInfo.grouping,
  );
  int get decimals => _prefs.getInt(_kDecimals) ?? 0;

  bool get symbolAfter => _prefs.getBool(_kSymbolAfter) ?? false;

  int get weekStart =>
      _prefs.getInt(_kWeekStart) ?? switch (_newIn) {
        null => DateTime.monday,
        final country => weekStartIn(country),
      };

  /// Null where none was ever saved: times are then as [clock24] says, and the time pickers follow the phone.
  bool? get chosenClock => _prefs.getBool(_kClock24);
  bool get clock24 =>
      chosenClock ?? switch (_newIn) {
        null => false,
        final country => clock24In(country),
      };

  /// The month the year starts in. Never from the country: when a tax year starts is its tax law.
  int get yearStart => _prefs.getInt(_kYearStart) ?? DateTime.january;

  Period period(PeriodKind kind, {DateTime? anchor, DateTimeRange? range}) =>
      Period(kind: kind, anchor: anchor ?? DateTime.now(), range: range, weekStart: weekStart, yearStart: yearStart);

  /// Where phone numbers saved without a country code are from.
  String? get phoneCountry => _prefs.getString(_kPhoneCountry) ?? country;

  String get name => _prefs.getString(_kName) ?? '';
  String get address => _prefs.getString(_kAddress) ?? '';
  String get phone => _prefs.getString(_kPhone) ?? '';
  String? get lastAccountId => _prefs.getString(_kLastAccount);
  bool get onboarded => _prefs.getBool(_kOnboarded) ?? false;

  String get userId {
    var id = _prefs.getString(_kUserId);
    if (id == null) {
      id = const Uuid().v4();
      _prefs.setString(_kUserId, id);
    }
    return id;
  }

  String get displayName => name.trim().isEmpty ? namelessYou : name.trim();

  static const _kCloudUser = 'cloud_user_id';

  String? get cloudUserId => _prefs.getString(_kCloudUser);

  Future<void> setCloudUser(String id) async {
    await _prefs.setString(_kCloudUser, id);
    await _set(_prefs.setString(_kUserId, id));
  }

  /// After signing out: a fresh local id for whatever is written next.
  Future<void> forgetCloudUser() async {
    await _prefs.remove(_kCloudUser);
    await _set(_prefs.setString(_kUserId, const Uuid().v4()));
  }

  /// The list of how-to videos stays: it is the app's, not the person's. So does the language, or they could not read what comes next.
  Future<void> eraseAll() async {
    final (videos, due, left, spoken) = (howToVideos, howToVideosDue, backupsLeft, _prefs.getString(_kLanguage));
    lock = LockSettings.off;
    await _saveLock();
    await _set(_prefs.clear());
    if (left) await setBackupsLeft(true);
    if (spoken != null) await _prefs.setString(_kLanguage, spoken);
    if (due != null) await setHowToVideos(videos, due: due);
  }

  Future<void> setName(String v) => _set(_prefs.setString(_kName, v.trim()));

  static const _kNotifyChanges = 'notify_changes';

  bool get notifyChanges => _prefs.getBool(_kNotifyChanges) ?? true;
  Future<void> setNotifyChanges(bool v) => _set(_prefs.setBool(_kNotifyChanges, v));

  static const _kRemindMe = 'due_reminders';

  bool get remindMe => _prefs.getBool(_kRemindMe) ?? true;
  Future<void> setRemindMe(bool v) => _set(_prefs.setBool(_kRemindMe, v));

  static String _kRemindAt(ReminderTime t) => 'remind_at_${t.name}';
  static String _kRemindOff(ReminderTime t) => 'remind_off_${t.name}';

  int _remindAt(ReminderTime t, int usual) => _prefs.getInt(_kRemindAt(t)) ?? usual;
  int? _remindAtOrOff(ReminderTime t, int usual) => _prefs.getBool(_kRemindOff(t)) ?? false ? null : _remindAt(t, usual);

  ReminderTimes get reminderTimes => (
    morning: _remindAt(ReminderTime.morning, usualTimes.morning),
    midday: _remindAtOrOff(ReminderTime.midday, usualTimes.midday!),
    evening: _remindAtOrOff(ReminderTime.evening, usualTimes.evening!),
    other: _remindAt(ReminderTime.other, usualTimes.other),
  );
  Future<void> setReminderTime(ReminderTime t, int minutes) => _set(_prefs.setInt(_kRemindAt(t), minutes));

  /// For midday and evening. Its time is kept for when it is on again.
  Future<void> setReminderOff(ReminderTime t, bool off) => _set(_prefs.setBool(_kRemindOff(t), off));

  static const _kDayNote = 'day_note';
  static const _kDayNoteAt = 'day_note_at';
  static const _kTrackNote = 'track_note';
  static const _kTrackNoteAt = 'track_note_at';

  /// The totals of the day, told at its end: when, in minutes after midnight, or null while it is off, as it is until they turn it on.
  int? get dayNoteAt => _prefs.getBool(_kDayNote) ?? false ? _prefs.getInt(_kDayNoteAt) ?? 21 * 60 : null;
  Future<void> setDayNote(bool on) => _set(_prefs.setBool(_kDayNote, on));
  Future<void> setDayNoteAt(int minutes) => _set(_prefs.setInt(_kDayNoteAt, minutes));

  /// "Don't forget to track your expenses", once the app was not opened for some days. On until they turn it off.
  int? get trackNoteAt => _prefs.getBool(_kTrackNote) ?? true ? _prefs.getInt(_kTrackNoteAt) ?? 13 * 60 : null;
  Future<void> setTrackNote(bool on) => _set(_prefs.setBool(_kTrackNote, on));
  Future<void> setTrackNoteAt(int minutes) => _set(_prefs.setInt(_kTrackNoteAt, minutes));

  static const _kNoticesAsked = 'notices_asked';

  /// The phone was asked to let the app show notifications. Not a preference, so it does not notify listeners.
  bool get noticesAsked => _prefs.getBool(_kNoticesAsked) ?? false;
  Future<void> setNoticesAsked() => _prefs.setBool(_kNoticesAsked, true);

  static const _kTellOthers = 'tell_others';

  bool get tellOthers => _prefs.getBool(_kTellOthers) ?? true;
  Future<void> setTellOthers(bool v) => _set(_prefs.setBool(_kTellOthers, v));

  static const _kRemindersSaid = 'reminders_said';

  /// Not a preference, so it does not notify listeners.
  Set<String> get remindersSaid => {...?_prefs.getStringList(_kRemindersSaid)};
  Future<void> setRemindersSaid(Set<String> v) => _prefs.setStringList(_kRemindersSaid, v.toList());

  static const _kGoalMarks = 'goal_marks';

  /// Not a preference, so it does not notify listeners.
  Map<String, int> get goalMarks => {
    for (final s in _prefs.getStringList(_kGoalMarks) ?? const <String>[])
      if (s.split(':') case [final id, final mark]) id: int.tryParse(mark) ?? 0,
  };
  Future<void> setGoalMarks(Map<String, int> v) =>
      _prefs.setStringList(_kGoalMarks, [for (final MapEntry(:key, :value) in v.entries) '$key:$value']);

  static const _kTodoTold = 'todo_told';

  /// The shared accounts and finished things to do already told about. Not a preference, so it does not notify listeners.
  Set<String> get todoTold => {...?_prefs.getStringList(_kTodoTold)};
  Future<void> setTodoTold(Set<String> v) => _prefs.setStringList(_kTodoTold, [...v]);

  static String _kAffordBook(String accountId) => 'todo_book_$accountId';

  /// The cash book chosen in "Can I afford it", on this device only.
  String? affordBook(String accountId) => _prefs.getString(_kAffordBook(accountId));
  Future<void> setAffordBook(String accountId, String bookId) => _prefs.setString(_kAffordBook(accountId), bookId);

  static const _kGuideSeen = 'guide_seen';
  static const _kGuideDue = 'guide_due';

  /// The account types whose walkthrough was seen or skipped. Not a preference, so it does not notify listeners.
  Set<String> get guideSeen => {...?_prefs.getStringList(_kGuideSeen)};
  Future<void> setGuideSeen(String type) => _prefs.setStringList(_kGuideSeen, [...guideSeen, type]);

  /// The new accounts whose walkthrough has still to be shown. Not a preference, so it does not notify listeners.
  Set<String> get guideDue => {...?_prefs.getStringList(_kGuideDue)};
  Future<void> setGuideDue(String accountId, bool due) =>
      _prefs.setStringList(_kGuideDue, [...guideDue.where((id) => id != accountId), if (due) accountId]);

  static const _kVideos = 'how_to_videos';
  static const _kVideosDue = 'how_to_videos_due';

  /// The YouTube id of each how-to video that has a real address, by its code.
  Map<String, String> get howToVideos => {
    for (final s in _prefs.getStringList(_kVideos) ?? const <String>[])
      if (s.split(':') case [final code, final id]) code: id,
  };

  /// When the list is read from the cloud again.
  DateTime? get howToVideosDue => _time(_kVideosDue);

  Future<void> setHowToVideos(Map<String, String> v, {required DateTime due}) async {
    await _prefs.setInt(_kVideosDue, due.millisecondsSinceEpoch);
    if (mapEquals(v, howToVideos)) return;
    await _set(_prefs.setStringList(_kVideos, [for (final MapEntry(:key, :value) in v.entries) '$key:$value']));
  }

  static const _kUnread = 'unread_changes';

  Set<String> get unreadChanges => {...?_prefs.getStringList(_kUnread)};
  Future<void> setUnreadChanges(Set<String> ids) async {
    // The newest few hundred are plenty for a badge.
    final list = ids.toList();
    await _prefs.setStringList(_kUnread, list.length > 500 ? list.sublist(list.length - 500) : list);
  }

  static const _kPendingJoin = 'pending_join';

  String? get pendingJoin => _prefs.getString(_kPendingJoin);
  Future<void> setPendingJoin(String? code) =>
      code == null ? _prefs.remove(_kPendingJoin) : _prefs.setString(_kPendingJoin, code);

  static const _kPendingDelete = 'pending_delete_account';

  bool get pendingDeleteAccount => _prefs.getBool(_kPendingDelete) ?? false;
  Future<void> setPendingDeleteAccount(bool v) =>
      v ? _prefs.setBool(_kPendingDelete, true) : _prefs.remove(_kPendingDelete);

  static const _kLock = 'app_lock';
  static const _kPinQuestion = 'pin_question';
  static const _kHideAmounts = 'hide_amounts';
  static const _kHideInRecents = 'hide_in_recents';

  /// On this device only: in no table and in no backup.
  late LockSettings lock = LockSettings.read(_lockFile == null ? _prefs.getString(_kLock) : _lockFile.text);

  Future<void> setLock(LockSettings v) async {
    lock = v;
    try {
      await _saveLock();
    } finally {
      notifyListeners();
    }
  }

  /// In a browser another tab may have changed it: writing an old copy back would bring an old PIN back.
  Future<void> rereadLock() async {
    if (_lockFile != null) return;
    await _prefs.reload();
    final kept = LockSettings.read(_prefs.getString(_kLock));
    if (kept.write() == lock.write()) return;
    lock = kept;
    notifyListeners();
  }

  Future<void> _saveLock() async {
    final text = lock.write();
    if (_lockFile != null) {
      await _lockFile.write(text);
    } else {
      text == null ? await _prefs.remove(_kLock) : await _prefs.setString(_kLock, text);
    }
  }

  /// "Forgot PIN?" went to Google and waits for the answer (lib/services/google_check.dart). Not a preference, so it does not notify listeners.
  String? get pinQuestion => _prefs.getString(_kPinQuestion);
  Future<void> setPinQuestion(String? verifier) =>
      verifier == null ? _prefs.remove(_kPinQuestion) : _prefs.setString(_kPinQuestion, verifier);

  /// Dots in place of amounts on the first screens, see `veiled` in lib/ui/widgets/common.dart.
  bool get hideAmounts => _prefs.getBool(_kHideAmounts) ?? false;
  Future<void> setHideAmounts(bool v) => _set(_prefs.setBool(_kHideAmounts, v));

  bool get hideInRecents => _prefs.getBool(_kHideInRecents) ?? false;
  Future<void> setHideInRecents(bool v) => _set(_prefs.setBool(_kHideInRecents, v));

  /// What may not be read over a shoulder may not be read in a notification either.
  bool get plainNotices => lock.on || hideAmounts;

  bool isDark(BuildContext context) => switch (themeMode) {
    ThemeMode.dark => true,
    ThemeMode.light => false,
    ThemeMode.system =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark,
  };

  void _apply() {
    Fmt.currency = currency;
    Fmt.grouping = grouping;
    Fmt.decimals = decimals;
    Fmt.symbolAfter = symbolAfter;
    Fmt.clock24 = clock24;
  }

  Future<void> _set(Future<bool> write) async {
    await write;
    _apply();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode m) => _set(_prefs.setString(_kTheme, m.name));

  Future<void> toggleDark(BuildContext context) =>
      setThemeMode(isDark(context) ? ThemeMode.light : ThemeMode.dark);

  Future<void> setCurrency(String v) => _set(_prefs.setString(_kCurrency, v.trim()));

  Future<void> setCurrencyCode(String code) async {
    final c = Currency.byCode(code);
    if (c == null) return;
    await _prefs.setString(_kCurrencyCode, c.code);
    await _prefs.setString(_kGrouping, c.grouping.name);
    await _set(_prefs.setString(_kCurrency, c.symbol));
  }

  /// So what was guessed from the device's region stays put.
  Future<void> keepFormats() async {
    final (week, clock) = (weekStart, clock24);
    if (_prefs.getString(_kCurrency) == null) await setCurrencyCode(currencyInfo.code);
    if (_prefs.getInt(_kWeekStart) == null) await setWeekStart(week);
    if (chosenClock == null) await setClock24(clock);
  }

  Future<void> setGrouping(NumberGrouping g) =>
      _set(_prefs.setString(_kGrouping, g.name));
  Future<void> setDecimals(int d) => _set(_prefs.setInt(_kDecimals, d));
  Future<void> setSymbolAfter(bool v) => _set(_prefs.setBool(_kSymbolAfter, v));
  Future<void> setWeekStart(int d) => _set(_prefs.setInt(_kWeekStart, d));
  Future<void> setClock24(bool v) => _set(_prefs.setBool(_kClock24, v));
  Future<void> setYearStart(int month) => _set(_prefs.setInt(_kYearStart, month));
  Future<void> setPhoneCountry(String code) => _set(_prefs.setString(_kPhoneCountry, code));
  Future<void> setOnboarded() => _set(_prefs.setBool(_kOnboarded, true));

  Future<void> setProfile({
    required String name,
    required String address,
    required String phone,
  }) async {
    await _prefs.setString(_kName, name.trim());
    await _prefs.setString(_kAddress, address.trim());
    await _set(_prefs.setString(_kPhone, phone.trim()));
  }

  Future<void> setLastAccount(String id) => _prefs.setString(_kLastAccount, id);

  static const _kSidebarWidth = 'sidebar_width';
  static const _kSidebarCollapsed = 'sidebar_collapsed';

  /// Saved quietly (no rebuild of the app): the sidebar keeps its own copy while used.
  double? get sidebarWidth => _prefs.getDouble(_kSidebarWidth);
  bool get sidebarCollapsed => _prefs.getBool(_kSidebarCollapsed) ?? false;
  Future<void> saveSidebar({required double width, required bool collapsed}) async {
    await _prefs.setDouble(_kSidebarWidth, width);
    await _prefs.setBool(_kSidebarCollapsed, collapsed);
  }

  static const _kMenuGroupOpen = 'menu_reports_open';
  static const _kLastType = 'last_account_type';

  bool get menuGroupOpen => _prefs.getBool(_kMenuGroupOpen) ?? true;
  Future<void> saveMenuGroupOpen(bool open) => _prefs.setBool(_kMenuGroupOpen, open);

  /// The type of the account open last time, so the menu drawn before the ledger is read is already that account's.
  String? get lastTypeCode => _prefs.getString(_kLastType);
  Future<void> saveLastType(String? code) async {
    if (code == lastTypeCode) return;
    code == null ? await _prefs.remove(_kLastType) : await _prefs.setString(_kLastType, code);
  }

  static const _kEntryDraft = 'entry_draft';

  /// Not a preference, so it does not notify listeners.
  String? get entryDraft => _prefs.getString(_kEntryDraft);

  Future<void> setEntryDraft(String? json) =>
      json == null ? _prefs.remove(_kEntryDraft) : _prefs.setString(_kEntryDraft, json);
}
