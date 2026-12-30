import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What the lock needs of Android itself (MainActivity.kt).
class LockPhone {
  LockPhone._();

  static const _channel = MethodChannel('com.finance.cash_flow/lock');

  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Before Android 13 the only way to hide the picture in recent apps also stops screenshots.
  static Future<bool> hidingStopsScreenshots() async {
    if (!supported) return false;
    try {
      return await _channel.invokeMethod<bool>('hidingStopsScreenshots') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> hideInRecents(bool hide) => _tell('hideInRecents', hide);

  /// The app goes behind the others, as it is: a half filled form is still there afterwards.
  static Future<void> leave() => _tell('leave');

  static Future<void> _tell(String what, [Object? value]) async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>(what, value);
    } catch (e) {
      debugPrint('Cash Flow: $what: $e');
    }
  }
}

/// Where the lock is kept on Android: a file that Android leaves out of its own backup, so that a new phone starts without a lock.
class LockFile {
  String? text;

  LockFile._(this.text);

  /// Null where the lock is kept with the other settings.
  static Future<LockFile?> open() async {
    if (!LockPhone.supported) return null;
    for (var tries = 3; tries > 0; tries--) {
      try {
        return LockFile._(await LockPhone._channel.invokeMethod<String>('read'));
      } catch (e) {
        debugPrint('Cash Flow: could not read the lock: $e');
        await Future<void>.delayed(const Duration(milliseconds: 60));
      }
    }
    return LockFile._(null);
  }

  Future<void> write(String? value) async {
    text = value;
    await LockPhone._channel.invokeMethod<void>('write', value);
  }
}
