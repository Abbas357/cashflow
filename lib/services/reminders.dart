import 'dart:async';

import 'package:flutter/widgets.dart';

import '../core/utils/days.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../data/repositories/ledger_repository.dart';
import '../l10n/language.dart';
import '../state/ledger_controller.dart';
import '../state/settings_controller.dart';
import 'day_note.dart' deferred as day_note;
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

  /// From then on a nudge is of no use: one that would come later comes the day before.
  final DateTime? until;

  /// What a tap on it opens ([thingAddress]); without one a tap opens the app.
  final String? address;

  /// The figure in [say], for the sums of Today; null where it names none.
  final double? amount;

  /// [amount] comes in; otherwise it is to pay.
  final bool collect;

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
    this.until,
    this.address,
    this.amount,
    this.collect = false,
  });
}

/// With [forToday] also what has no reminder: accounts the person can only view, and things to do whose reminder is off. Each says what it is about ([DueItem.address]) and nothing is there twice.
typedef DueSource = Future<List<DueItem>> Function(LedgerRepository repo, {bool forToday});

typedef PlannedReminder = (int, DateTime, String, String, String?);

/// The whole set is rebuilt whenever the books change, so settling something takes its reminders with it.
class Reminders with WidgetsBindingObserver {
  final LedgerController ledger;
  final SettingsController settings;
  final List<(AccountType, DueSource)> sources;

  Reminders(this.ledger, this.settings, this.sources);

  /// Clear of the ids `Notifier.show` counts up from 1.
  static const firstId = 700000;

  /// Phones cap how many can wait at once; the soonest are what matter.
  static const most = 48;

  /// How many evenings ahead the note is set, for a phone on which the app is not opened.
  static const _noteDays = 7;

  static final late = [1, 2, 3, 4, 5, 6, 7, 10, 14, 21, 30, for (var d = 60; d <= 720; d += 30) d];

  int _seen = -1;
  (bool, bool, Language, ReminderHours, int?)? _wanted;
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
    if (state == AppLifecycleState.resumed) refresh();
  }

  void _onChange() {
    if (ledger.loading) return;
    // Whether they name the thing is decided when they are set (`Notifier.plain`), so that sets them again too.
    final wanted = (settings.remindMe, settings.plainNotices, Language.current, settings.reminderHours, settings.dayNote ? settings.dayNoteAt : null);
    if (_seen == ledger.revision && _wanted == wanted) return;
    _seen = ledger.revision;
    _wanted = wanted;
    // A run of writes (a sync) rebuilds the reminders once.
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 2), refresh);
  }

  Future<void> refresh() async {
    if (!Notifier.supported) return;
    try {
      // A type with no account has nothing due, and on the web its code is not even fetched.
      final types = {for (final a in ledger.accounts) a.type};
      final items = <DueItem>[];
      for (final (type, source) in sources) {
        if (!settings.remindMe || !types.contains(type)) continue;
        try {
          items.addAll(await source(ledger.repo));
        } catch (e) {
          // On a phone the set is replaced whole, so a type that cannot be read leaves it as it was.
          if (Notifier.canSchedule) rethrow;
          // In a browser a type whose code could not be fetched must not silence the others.
          debugPrint('Cash Flow: could not read what is due in ${type.name}: $e');
        }
      }
      final now = DateTime.now();
      var notes = const <PlannedReminder>[];
      try {
        notes = await _notes(now);
      } catch (e) {
        debugPrint('Cash Flow: could not read the note of the day: $e');
      }
      if (Notifier.canSchedule) {
        final planned = plan(items, now, text: _text, hours: settings.reminderHours);
        final ahead = [for (final n in notes) if (n.$2.isAfter(now)) n];
        final signature = [
          settings.plainNotices,
          Language.current.code,
          for (final p in [...planned, ...ahead]) '${p.$1}|${p.$2.toIso8601String()}|${p.$4}|${p.$5}',
        ].join('\n');
        if (signature == _lastPlan) return;
        _lastPlan = signature;
        await Notifier.schedule(planned, firstId: firstId, notes: ahead);
      } else {
        await _sayNow(items, now, notes.firstOrNull);
      }
    } catch (e) {
      debugPrint('Cash Flow: could not update reminders: $e');
    }
  }

  String _text(DueItem item, int days) =>
      item.account == null ? item.say(days) : Fmt.inBook(ledger.symbolOf(item.account), () => item.say(days));

  /// Each with the totals its day has by now: the books change, and they are set again.
  Future<List<PlannedReminder>> _notes(DateTime now) async {
    if (!settings.dayNote || !ledger.accounts.any((a) => a.isCashBook)) return const [];
    await day_note.loadLibrary();
    return [
      for (var i = 0; i < (Notifier.canSchedule ? _noteDays : 1); i++)
        (firstId + most + i, _timeOf(dayAfter(now, i), settings.dayNoteAt)!, Notifier.appName, await day_note.dayNote(ledger, dayAfter(now, i)), null),
    ];
  }

  Future<void> _sayNow(List<DueItem> items, DateTime now, PlannedReminder? note) async {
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
    if (note case (_, final time, final title, final text, _)) {
      if (time.isAfter(now)) {
        if (next == null || time.isBefore(next)) next = time;
      } else if (said.add('day-note|$today')) {
        await Notifier.show(title, text, reminder: true, asIs: true);
      }
    }
    if (said.length != before || settings.remindersSaid.length != said.length) {
      await settings.setRemindersSaid(said);
    }
    _timed?.cancel();
    _timed = next == null ? null : Timer(next.difference(now) + const Duration(seconds: 1), refresh);
  }

  static DateTime? _timeOf(DateTime due, int? at) => at == null ? null : DateTime(due.year, due.month, due.day, at ~/ 60, at % 60);

  /// The day before unless told, three times on the day or once at its own time ([DueItem.at]), daily for the first week overdue, then less often. A nudge comes once.
  static List<(DateTime, int)> times(DateTime due, {bool nudge = false, int before = 1, int? time, DateTime? until, ReminderHours hours = usualHours}) {
    DateTime at(int offset, int minutes) => _timeOf(dayAfter(due, offset), minutes)!;
    if (nudge) {
      final early = until != null && !at(0, hours.rest).isBefore(until);
      return [early ? (at(-1, hours.rest), 1) : (at(0, hours.rest), 0)];
    }
    return [
      if (before > 0) (at(-before, hours.rest), before),
      // A set: two chosen alike are one reminder.
      for (final minutes in time != null ? {time} : {hours.morning, ?hours.midday, ?hours.evening}) (at(0, minutes), 0),
      for (final d in late) (at(d, hours.rest), -d),
    ];
  }

  /// Money that is due comes first; nudges take the places left.
  static List<PlannedReminder> plan(List<DueItem> items, DateTime now, {String Function(DueItem item, int days)? text, ReminderHours hours = usualHours}) {
    int soonest((DateTime, DueItem, int) a, (DateTime, DueItem, int) b) => a.$1.compareTo(b.$1);
    final all = <(DateTime, DueItem, int)>[
      for (final item in items)
        for (final (time, days) in times(item.due, nudge: item.nudge || item.once, before: item.before, time: item.at, until: item.until, hours: hours))
          if (time.isAfter(now)) (time, item, days),
    ]..sort(soonest);
    final firm = all.where((r) => !r.$2.nudge).take(most).toList();
    final kept = [...firm, ...all.where((r) => r.$2.nudge).take(most - firm.length)]..sort(soonest);
    return [
      for (final (i, (time, item, days)) in kept.indexed) (firstId + i, time, item.title, text?.call(item, days) ?? item.say(days), item.address),
    ];
  }
}
