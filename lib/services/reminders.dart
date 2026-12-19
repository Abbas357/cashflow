import 'dart:async';

import 'package:flutter/widgets.dart';

import '../core/utils/days.dart';
import '../data/repositories/ledger_repository.dart';
import '../state/ledger_controller.dart';
import '../state/settings_controller.dart';
import 'notifier.dart';

/// Something due on a day, as any account type hands it to [Reminders].
class DueItem {
  /// Stays the same while the thing stays due, such as `debt:<entry id>`.
  final String key;
  final DateTime due;

  /// The notification's title, usually the account's name.
  final String title;

  /// What to say [days] before the day (negative: after it).
  final String Function(int days) say;

  const DueItem({required this.key, required this.due, required this.title, required this.say});
}

/// Reads what is due across every account of one type.
typedef DueSource = Future<List<DueItem>> Function(LedgerRepository repo);

/// One reminder to set: its id, when, title and text.
typedef PlannedReminder = (int, DateTime, String, String);

/// Reminds me of what is coming due, for every account type that has a
/// [DueSource].
///
/// On Android the reminders are set ahead of time, so they arrive with the
/// app closed and offline. In a browser nothing can be set ahead, so the
/// open app says what is due tomorrow, today or overdue, once a day for
/// each. The whole set is rebuilt whenever the books change, so settling
/// something or moving its date takes its reminders with it.
class Reminders with WidgetsBindingObserver {
  final LedgerController ledger;
  final SettingsController settings;
  final List<DueSource> sources;

  Reminders(this.ledger, this.settings, this.sources);

  /// Clear of the ids `Notifier.show` counts up from 1.
  static const firstId = 700000;

  /// Phones cap how many can wait at once; the soonest are what matter.
  static const most = 48;

  /// Days after the due day on which an overdue reminder repeats.
  static final late = [1, 2, 3, 4, 5, 6, 7, 10, 14, 21, 30, for (var d = 60; d <= 720; d += 30) d];

  int _seen = -1;
  bool? _wanted;
  String? _lastPlan;
  Timer? _soon;
  Timer? _hourly;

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
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  void _onChange() {
    if (ledger.loading) return;
    if (_seen == ledger.revision && _wanted == settings.remindMe) return;
    _seen = ledger.revision;
    _wanted = settings.remindMe;
    // A run of writes (a sync) rebuilds the reminders once.
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 2), refresh);
  }

  Future<void> refresh() async {
    if (!Notifier.supported) return;
    try {
      final items = settings.remindMe
          ? [for (final source in sources) ...await source(ledger.repo)]
          : const <DueItem>[];
      final now = DateTime.now();
      if (Notifier.canSchedule) {
        final planned = plan(items, now);
        final signature = planned.map((p) => '${p.$1}|${p.$2.toIso8601String()}|${p.$4}').join('\n');
        if (signature == _lastPlan) return;
        _lastPlan = signature;
        await Notifier.schedule(planned, firstId: firstId);
      } else {
        await _sayNow(items, now);
      }
    } catch (e) {
      debugPrint('Cash Flow: could not update reminders: $e');
    }
  }

  /// In the browser: what is due tomorrow, today or overdue, once a day for each.
  Future<void> _sayNow(List<DueItem> items, DateTime now) async {
    final today = '${now.year}-${now.month}-${now.day}';
    final said = {for (final s in settings.remindersSaid) if (s.endsWith('|$today')) s};
    final before = said.length;
    for (final item in items) {
      final left = daysBetween(now, item.due);
      if (left > 1 || !said.add('${item.key}|$today')) continue;
      await Notifier.show(item.title, item.say(left), reminder: true);
    }
    if (said.length != before || settings.remindersSaid.length != said.length) {
      await settings.setRemindersSaid(said);
    }
  }

  /// When to remind about something due on [due]: the day before, three
  /// times on the day, every day for the first week overdue, then less
  /// often. Each is the moment and the days left then (negative: late).
  static List<(DateTime, int)> times(DateTime due) {
    DateTime at(int offset, int hour) => DateTime(due.year, due.month, due.day + offset, hour);
    return [
      (at(-1, 10), 1),
      (at(0, 9), 0),
      (at(0, 13), 0),
      (at(0, 18), 0),
      for (final d in late) (at(d, 10), -d),
    ];
  }

  /// The reminders to set after [now], soonest first, at most [most].
  static List<PlannedReminder> plan(List<DueItem> items, DateTime now) {
    final all = <(DateTime, DueItem, int)>[
      for (final item in items)
        for (final (time, days) in times(item.due))
          if (time.isAfter(now)) (time, item, days),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return [
      for (final (i, (time, item, days)) in all.take(most).indexed) (firstId + i, time, item.title, item.say(days)),
    ];
  }
}
