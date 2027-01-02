import 'dart:async';

import 'package:flutter/widgets.dart';

import '../core/utils/days.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../data/repositories/ledger_repository.dart';
import '../l10n/language.dart';
import '../l10n/shared_texts.dart';
import '../state/ledger_controller.dart';
import '../state/settings_controller.dart';
import 'notifier.dart';

class DueItem {
  /// Stays the same while the thing stays due, such as `debt:<entry id>`.
  final String key;
  final DateTime due;

  final String title;

  /// Whose amounts [say] writes. Without it they are written in the currency of the open account.
  final String? account;

  final String Function(int days) say;

  /// A nudge comes once on its day and is never overdue.
  final bool nudge;

  /// Money that is due, said one time on its day.
  final bool once;

  final int before;

  /// Minutes after midnight: told once on its day, at this time. Null for the fixed hours.
  final int? at;

  /// What a tap on it opens ([thingAddress]); without one a tap opens the app.
  final String? address;

  /// The money in [say], in the currency of [account]. Only the page Today reads it and [side].
  final double? amount;

  /// Money in is to collect, money out is to pay.
  final EntryType? side;

  const DueItem({
    required this.key,
    required this.due,
    required this.title,
    this.account,
    required this.say,
    this.nudge = false,
    this.once = false,
    this.before = 1,
    this.at,
    this.address,
    this.amount,
    this.side,
  });
}

/// Who asks what is due. The reminders want each thing as it is told on its day. The page Today lists it beforehand, each
/// amount once, and for accounts that can only be viewed too.
class DueAsk {
  final bool today;

  /// When the phone tells a nudge, in minutes after midnight.
  final int nudgeAt;

  const DueAsk({this.today = false, this.nudgeAt = 10 * 60});

  bool wants(Account a) => today || a.canEdit;
}

typedef DueSource = Future<List<DueItem>> Function(LedgerRepository repo, {DueAsk ask});

/// The days from [from] on, each with what the note at its end says, or null for no more than that there is something to see.
typedef DayNotes = Future<List<(DateTime, String?)>> Function(LedgerController ledger, DateTime from);

typedef PlannedReminder = (int, DateTime, String, String, String?);

/// The whole set is rebuilt whenever the books change, so settling something takes its reminders with it.
class Reminders with WidgetsBindingObserver {
  final LedgerController ledger;
  final SettingsController settings;
  final List<(AccountType, DueSource)> sources;
  final DayNotes dayNotes;

  Reminders(this.ledger, this.settings, this.sources, this.dayNotes);

  /// Clear of the ids `Notifier.show` counts up from 1.
  static const firstId = 700000;

  /// Phones cap how many can wait at once; the soonest are what matter.
  static const most = 48;

  /// The app is not opened for this many days: then it is time to ask for what was spent, and again after as many.
  static const trackAfter = 3;
  static const _trackTimes = 10;

  static final late = [1, 2, 3, 4, 5, 6, 7, 10, 14, 21, 30, for (var d = 60; d <= 720; d += 30) d];

  int _seen = -1;
  (bool, bool, Language, ReminderTimes, int?, int?)? _wanted;
  DateTime _opened = DateTime.now();
  String? _lastPlan;
  Timer? _soon;
  Timer? _hourly;
  Timer? _timed;

  void start() {
    ledger.addListener(_onChange);
    settings.addListener(_onChange);
    WidgetsBinding.instance.addObserver(this);
    // A page left open over midnight still says what became due.
    _hourly = Timer.periodic(const Duration(hours: 1), (_) => refresh());
    _onChange();
  }

  void dispose() {
    ledger.removeListener(_onChange);
    settings.removeListener(_onChange);
    WidgetsBinding.instance.removeObserver(this);
    _soon?.cancel();
    _hourly?.cancel();
    _timed?.cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _opened = DateTime.now();
    refresh();
  }

  void _onChange() {
    if (ledger.loading) return;
    // Whether they name the thing is decided when they are set (`Notifier.plain`), so that sets them again too.
    final wanted = (settings.remindMe, settings.plainNotices, Language.current, settings.reminderTimes, settings.dayNoteAt, settings.trackNoteAt);
    if (_seen == ledger.revision && _wanted == wanted) return;
    _seen = ledger.revision;
    _wanted = wanted;
    // A run of writes (a sync) rebuilds the reminders once.
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 2), refresh);
  }

  Future<void> refresh() async {
    if (!Notifier.supported) return;
    _askOnce();
    try {
      // A type with no account has nothing due, and on the web its code is not even fetched.
      final types = {for (final a in ledger.accounts) a.type};
      final items = <DueItem>[];
      for (final (type, source) in sources) {
        if (!settings.remindMe || !types.contains(type)) continue;
        try {
          items.addAll(await source(ledger.repo, ask: DueAsk(nudgeAt: settings.reminderTimes.other)));
        } catch (e) {
          // On a phone the set is replaced whole, so a type that cannot be read leaves it as it was.
          if (Notifier.canSchedule) rethrow;
          // In a browser a type whose code could not be fetched must not silence the others.
          debugPrint('Cash Flow: could not read what is due in ${type.name}: $e');
        }
      }
      final now = DateTime.now();
      final totals = await _totals(now);
      if (Notifier.canSchedule) {
        final planned = plan(items, now, text: _text, hours: settings.reminderTimes);
        // Beside [most], so that no note takes the place of money that is due.
        final notes = [for (final (i, (time, body)) in [...totals, ..._track()].where((n) => n.$1.isAfter(now)).indexed) (firstId + most + i, time, body)];
        final signature = [
          settings.plainNotices,
          Language.current.code,
          for (final p in planned) '${p.$1}|${p.$2.toIso8601String()}|${p.$4}|${p.$5}',
          for (final n in notes) '${n.$1}|${n.$2.toIso8601String()}|${n.$3}',
        ].join('\n');
        if (signature == _lastPlan) return;
        _lastPlan = signature;
        await Notifier.schedule(planned, firstId: firstId, notes: notes);
      } else {
        await _sayNow(items, totals, now);
      }
    } catch (e) {
      debugPrint('Cash Flow: could not update reminders: $e');
    }
  }

  String _text(DueItem item, int days) =>
      item.account == null ? item.say(days) : Fmt.inBook(ledger.symbolOf(item.account), () => item.say(days));

  /// A phone with a new Android shows no notification before its owner allowed them. Who has no due dates was never asked,
  /// so that is done once, after something was written.
  void _askOnce() {
    if (!Notifier.canSchedule || settings.noticesAsked || !settings.onboarded || ledger.writes == 0) return;
    if (!settings.remindMe || settings.trackNoteAt == null) return;
    unawaited(settings.setNoticesAsked());
    unawaited(Notifier.requestPermission());
  }

  Future<List<(DateTime, String)>> _totals(DateTime now) async {
    final at = settings.dayNoteAt;
    if (!settings.remindMe || at == null) return const [];
    try {
      return [
        for (final (day, body) in await dayNotes(ledger, dayOf(now)))
          (_timeOf(day, at)!, settings.plainNotices ? texts.dayNotePlain : body ?? texts.dayNotePlain),
      ];
    } catch (e) {
      if (Notifier.canSchedule) rethrow;
      debugPrint('Cash Flow: could not read the totals of the day: $e');
      return const [];
    }
  }

  /// Planned anew whenever the app is opened, so it never comes to who uses it. In a browser there is nobody to tell.
  List<(DateTime, String)> _track() {
    final at = settings.trackNoteAt;
    if (!settings.remindMe || at == null || ledger.writableCashBooks.isEmpty) return const [];
    return [for (var i = 1; i <= _trackTimes; i++) (_timeOf(dayAfter(_opened, i * trackAfter), at)!, texts.trackNote)];
  }

  Future<void> _sayNow(List<DueItem> items, List<(DateTime, String)> totals, DateTime now) async {
    final today = '${now.year}-${now.month}-${now.day}';
    final said = {for (final s in settings.remindersSaid) if (s.endsWith('|$today')) s};
    final before = said.length;
    DateTime? next;
    for (final item in items) {
      final left = daysBetween(now, item.due);
      if (_timeOf(item.due, item.at) case final time? when left == 0 && time.isAfter(now)) {
        if (next == null || time.isBefore(next)) next = time;
        continue;
      }
      if ((item.nudge || item.once ? left != 0 : left > item.before) || !said.add('${item.key}|$today')) continue;
      await Notifier.show(item.title, _text(item, left), reminder: true, address: item.address);
    }
    if (totals.firstOrNull case (final time, final body)?) {
      if (time.isAfter(now)) {
        if (next == null || time.isBefore(next)) next = time;
      } else if (said.add('day-note|$today')) {
        await Notifier.show(Notifier.appTitle, body, reminder: true, asIs: true);
      }
    }
    if (said.length != before || settings.remindersSaid.length != said.length) {
      await settings.setRemindersSaid(said);
    }
    _timed?.cancel();
    _timed = next == null ? null : Timer(next.difference(now) + const Duration(seconds: 1), refresh);
  }

  static DateTime? _timeOf(DateTime due, int? at) => at == null ? null : DateTime(due.year, due.month, due.day, at ~/ 60, at % 60);

  /// The day before unless told, up to three times on the day or once at its own time ([DueItem.at]), daily for the first week overdue, then less often. A nudge comes once.
  static List<(DateTime, int)> times(DateTime due, {bool nudge = false, int before = 1, int? time, ReminderTimes hours = usualTimes}) {
    DateTime at(int offset, int minutes) => _timeOf(dayAfter(due, offset), minutes)!;
    if (nudge) return [(at(0, hours.other), 0)];
    return [
      if (before > 0) (at(-before, hours.other), before),
      // A set: two of them at the same time are said once.
      for (final minutes in time == null ? {hours.morning, ?hours.midday, ?hours.evening} : {time}) (at(0, minutes), 0),
      for (final d in late) (at(d, hours.other), -d),
    ];
  }

  /// Money that is due comes first; nudges take the places left.
  static List<PlannedReminder> plan(
    List<DueItem> items,
    DateTime now, {
    String Function(DueItem item, int days)? text,
    ReminderTimes hours = usualTimes,
  }) {
    int soonest((DateTime, DueItem, int) a, (DateTime, DueItem, int) b) => a.$1.compareTo(b.$1);
    final all = <(DateTime, DueItem, int)>[
      for (final item in items)
        for (final (time, days) in times(item.due, nudge: item.nudge || item.once, before: item.before, time: item.at, hours: hours))
          if (time.isAfter(now)) (time, item, days),
    ]..sort(soonest);
    final firm = all.where((r) => !r.$2.nudge).take(most).toList();
    final kept = [...firm, ...all.where((r) => r.$2.nudge).take(most - firm.length)]..sort(soonest);
    return [
      for (final (i, (time, item, days)) in kept.indexed) (firstId + i, time, item.title, text?.call(item, days) ?? item.say(days), item.address),
    ];
  }
}
