import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Both empty but on Android.
typedef PhoneInfo = ({String model, String android});

const _none = (model: '', android: '');
const _channel = MethodChannel('com.finance.cash_flow/phone');

Future<PhoneInfo> phoneInfo() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return _none;
  try {
    final info = await _channel.invokeMapMethod<String, String?>('info').timeout(const Duration(seconds: 2));
    return (model: info?['model'] ?? '', android: info?['android'] ?? '');
  } catch (_) {
    return _none;
  }
}
