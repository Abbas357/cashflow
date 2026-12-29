import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/brand.dart';
import '../core/utils/phone_info.dart';
import '../data/models/models.dart' show ViewOnly;
import '../state/settings_controller.dart';
import 'install_report.dart';
import 'update_check.dart';

/// Tells the developers of an error that nothing caught. Only [_fields] decides what leaves the device.
class CrashReport {
  static final instance = CrashReport();

  final Future<void> Function(Map<String, Object?> params) _send;
  final Future<PhoneInfo> Function() _phone;

  CrashReport({Future<void> Function(Map<String, Object?> params)? send, Future<PhoneInfo> Function()? phone})
    : _send = send ?? _toCloud,
      _phone = phone ?? phoneInfo;

  static const perRun = 5;
  static const perDay = 20;

  /// For a try of the whole way with a build made for it, never a release: `--dart-define=CRASH_TEST=true`.
  static const _test = bool.fromEnvironment('CRASH_TEST');

  SettingsController? _settings;
  final _waiting = <(Object, StackTrace?)>[];
  final _seen = <String>{};
  bool _sending = false;

  static Future<void> _toCloud(Map<String, Object?> params) =>
      Supabase.instance.client.rpc('report_crash', params: params);

  /// Runs the app and sees each error that nothing in it caught. What is done with the error otherwise does not change.
  void watch(void Function() app) {
    void run() {
      final show = FlutterError.onError;
      FlutterError.onError = (details) {
        show?.call(details);
        // Flutter leaves these out of a release's log: a picture that did not load, mostly for want of a connection.
        if (!details.silent) caught(details.exception, details.stack);
      };
      app();
    }

    // The web engine takes PlatformDispatcher.onError and never calls it.
    if (kIsWeb) {
      runZoned(
        run,
        zoneSpecification: ZoneSpecification(
          handleUncaughtError: (_, parent, zone, error, stack) {
            caught(error, stack);
            parent.handleUncaughtError(zone, error, stack);
          },
        ),
      );
      return;
    }
    final before = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      caught(error, stack);
      return before?.call(error, stack) ?? false;
    };
    run();
  }

  /// Until [start] it waits in memory, and so it does until the person was told what is sent.
  void caught(Object error, StackTrace? stack) {
    try {
      // Not a fault: the person was told that nothing was saved.
      if (error is ViewOnly) return;
      if (_settings?.usageOff ?? false) return;
      // Three places and not one: on the web the first is often Dart's own helper, the same for every error thrown.
      if (_seen.length >= perRun || !_seen.add('${kindOf(error)} ${placesIn(stack).take(3)}')) return;
      _waiting.add((error, stack));
      unawaited(_sendWaiting());
    } catch (_) {
      // Never a second error on top of the first.
    }
  }

  /// Once the first screen is up and there is a cloud to send to.
  void start(SettingsController settings) {
    if (identical(_settings, settings)) return;
    // Try again after a failed start reads the settings anew.
    stop();
    _settings = settings;
    settings.addListener(_sendWaiting);
    unawaited(_sendWaiting());
    if (_test) Timer.run(() => throw StateError('Ahmed, 12,500, a note'));
  }

  void stop() => _settings?.removeListener(_sendWaiting);

  Future<void> _sendWaiting() async {
    final settings = _settings;
    if (settings == null || _sending) return;
    if (settings.usageOff) return _waiting.clear();
    if (_waiting.isEmpty || !settings.mayReport) return;
    _sending = true;
    try {
      final phone = await _phone();
      while (_waiting.isNotEmpty && settings.mayReport) {
        final (error, stack) = _waiting.removeAt(0);
        final day = DateTime.now().toIso8601String().substring(0, 10);
        final sent = settings.crashesOn(day);
        if (sent >= perDay) continue;
        await settings.setCrashesOn(day, sent + 1);
        try {
          await _send(_fields(error, stack, phone)).timeout(const Duration(seconds: 30));
        } catch (_) {
          // One that cannot be sent is dropped.
        }
      }
    } catch (_) {
      // Never a second error on top of the first.
    } finally {
      _sending = false;
    }
  }

  /// All that is ever sent. Not the error's text: that of a database error holds the row being written, with its names, amounts and notes.
  static Map<String, Object?> _fields(Object error, StackTrace? stack, PhoneInfo phone) => {
    'p_error': kindOf(error),
    'p_stack': placesIn(stack).join('\n'),
    'p_version': appVersion,
    'p_build': kIsWeb ? UpdateCheck.buildId : '',
    'p_platform': InstallReport.platform,
    'p_device': phone.model,
    'p_os': phone.android,
  };

  /// A release on the web shortens the names of types, and to other ones in every build: the usual kinds are named here.
  static String kindOf(Object error) {
    final name = '${error.runtimeType}';
    if (!name.startsWith('minified:')) return name;
    return switch (error) {
      // It is an AssertionError too, so it comes first.
      FlutterError() => 'FlutterError',
      AssertionError() => 'AssertionError',
      TypeError() => 'TypeError',
      NoSuchMethodError() => 'NoSuchMethodError',
      RangeError() => 'RangeError',
      ArgumentError() => 'ArgumentError',
      ConcurrentModificationError() => 'ConcurrentModificationError',
      StateError() => 'StateError',
      UnimplementedError() => 'UnimplementedError',
      UnsupportedError() => 'UnsupportedError',
      FormatException() => 'FormatException',
      TimeoutException() => 'TimeoutException',
      MissingPluginException() => 'MissingPluginException',
      PlatformException() => 'PlatformException',
      _ => name,
    };
  }

  static final _dart = RegExp(r'^#\d+ +(.+ \((?:package|dart):[^\s()]+\))$');
  static final _script = RegExp(r'([\w.-]+\.m?js)(?:\?[^\s:]*)?:(\d+:\d+)');
  static final _module = RegExp(r'([\w.-]*)(?:\?[^\s:]*)?:(wasm-function\[\d+\]:0x[0-9a-f]+)');

  /// The places in the code, first the one where it happened. Only what looks like one is taken: on the web a stack can begin with the error's text, and a script of the page itself is named by the page's address, which holds the account's id.
  static List<String> placesIn(StackTrace? stack) {
    if (stack == null) return const [];
    return [
      for (final line in const LineSplitter().convert('$stack'))
        if (_dart.firstMatch(line) case final m?)
          m[1]!
        else if (_module.firstMatch(line) case final m?)
          '${m[1]}:${m[2]}'
        else if (_script.firstMatch(line) case final m?)
          '${m[1]}:${m[2]}',
    ].take(40).toList();
  }
}
