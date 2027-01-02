import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../l10n/shared_texts.dart';

/// Carried by a reminder, so that a tap opens the thing itself in its account.
String thingAddress(String accountId, String id) => '/account/$accountId?open=$id';

(String, String)? readThingAddress(String? address) {
  final uri = Uri.tryParse(address ?? '');
  final id = uri?.queryParameters['open'];
  return switch (uri?.pathSegments) {
    ['account', final account] when id != null && id.isNotEmpty => (account, id),
    _ => null,
  };
}

class Notifier {
  Notifier._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static Future<bool>? _ready;

  static void Function(String accountId, String id)? _onOpenThing;
  static (String, String)? _openPending;

  /// A reminder tapped before anyone listens, such as the one that started the app, waits for this.
  static set onOpenThing(void Function(String accountId, String id)? open) {
    _onOpenThing = open;
    if (_openPending case (final account, final id) when open != null) {
      _openPending = null;
      open(account, id);
    }
  }

  static void _tapped(String? address) {
    final thing = readThingAddress(address);
    if (thing == null) return;
    final open = _onOpenThing;
    if (open == null) {
      _openPending = thing;
    } else {
      open(thing.$1, thing.$2);
    }
  }

  static bool get supported => kIsWeb || defaultTargetPlatform == TargetPlatform.android;

  static Future<bool> _init() => _ready ??= () async {
    if (!supported) return false;
    try {
      final ok = await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/ic_notification'),
          web: WebInitializationSettings(),
        ),
        onDidReceiveNotificationResponse: (r) => _tapped(r.payload),
      );
      await _makeChannels();
      if (canSchedule) {
        final launch = await _plugin.getNotificationAppLaunchDetails();
        if (launch?.didNotificationLaunchApp ?? false) _tapped(launch!.notificationResponse?.payload);
      }
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }();

  static Future<void> _makeChannels() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    // The channel Firebase pushes arrive in too (AndroidManifest.xml).
    await android?.createNotificationChannel(
      AndroidNotificationChannel(channelId, texts.channelChanges, description: texts.channelChangesText, importance: Importance.high),
    );
    await android?.createNotificationChannel(
      AndroidNotificationChannel(reminderChannelId, texts.channelReminders, description: texts.channelRemindersText, importance: Importance.high),
    );
  }

  /// Names the channels in the language of the app: Android takes a new name for one that is there.
  static Future<void> speak() async {
    if (await _init()) await _makeChannels();
  }

  /// On the web the browser only shows its question after a tap, so call this from one.
  static Future<bool> requestPermission() async {
    if (!await _init()) return false;
    try {
      if (kIsWeb) {
        return await _plugin
                .resolvePlatformSpecificImplementation<WebFlutterLocalNotificationsPlugin>()
                ?.requestNotificationsPermission() ??
            false;
      }
      return await _plugin
              .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
              ?.requestNotificationsPermission() ??
          false;
    } catch (_) {
      return false;
    }
  }

  static const channelId = 'shared_changes';

  /// At startup, so pushes that arrive before anything else is shown land in the channel.
  static Future<void> prepare() => _init();

  /// Also the channel the notify-debts Edge Function pushes into.
  static const reminderChannelId = 'reminders';

  static NotificationDetails get _changes => NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      texts.channelChanges,
      channelDescription: texts.channelChangesText,
      importance: Importance.high,
      priority: Priority.high,
      color: const Color(0xFF006B3C),
    ),
    web: const WebNotificationDetails(),
  );

  static NotificationDetails get _reminders => NotificationDetails(
    android: AndroidNotificationDetails(
      reminderChannelId,
      texts.channelReminders,
      channelDescription: texts.channelRemindersText,
      importance: Importance.high,
      priority: Priority.high,
      color: const Color(0xFF006B3C),
    ),
    web: const WebNotificationDetails(),
  );

  static int _next = 1;

  /// The lock is on or the amounts are hidden: no notification of the app's own names a thing or an amount.
  static bool Function() plain = () => false;
  static const appTitle = 'Cash Flow';

  /// All plain ones of a kind say the same, so a new one takes the place of the last.
  static const _plainReminderId = 600000, _plainChangeId = 600001;

  /// [asIs]: it names nothing that [plain] would hide.
  static Future<void> show(String title, String body, {bool reminder = false, String? address, bool asIs = false}) async {
    if (!await _init()) return;
    final plain = !asIs && Notifier.plain();
    if (plain) (title, body) = (appTitle, reminder ? texts.plainReminder : texts.plainChange);
    try {
      await _plugin.show(
        id: !plain ? _next++ : (reminder ? _plainReminderId : _plainChangeId),
        title: title,
        body: body,
        notificationDetails: reminder ? _reminders : _changes,
        payload: address,
      );
    } catch (_) {
      // No permission, or the browser cannot show them: nothing to do.
    }
  }

  /// Only the phone can set a reminder for later; a browser shows them while it is open.
  static bool get canSchedule => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Replaces every reminder set before with an id from [firstId] up; those below are [show]'s. The [notes] name nothing that [plain] would hide.
  static Future<void> schedule(
    List<(int, DateTime, String, String, String?)> reminders, {
    required int firstId,
    List<(int, DateTime, String)> notes = const [],
  }) async {
    if (!canSchedule || !await _init()) return;
    if (plain()) {
      final moments = <DateTime>{};
      reminders = [
        for (final (id, time, _, _, address) in reminders)
          if (moments.add(time)) (id, time, appTitle, texts.plainReminder, address),
      ];
    }
    try {
      for (final pending in await _plugin.pendingNotificationRequests()) {
        if (pending.id >= firstId) await _plugin.cancel(id: pending.id);
      }
      for (final (id, time, title, body, address) in [...reminders, for (final (id, time, body) in notes) (id, time, appTitle, body, null)]) {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          // An exact moment, so the zone it is written in does not matter.
          scheduledDate: tz.TZDateTime.from(time.toUtc(), tz.UTC),
          notificationDetails: _reminders,
          payload: address,
          // Within a few minutes is close enough, and needs no permission the way exact alarms do.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('Cash Flow: could not set reminders: $e');
    }
  }
}
