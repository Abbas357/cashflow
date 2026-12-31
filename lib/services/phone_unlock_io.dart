import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

import '../l10n/shared_texts.dart';

/// The phone's own fingerprint, face, PIN or pattern. Android says only yes or no.
class PhoneUnlock {
  const PhoneUnlock();

  /// Whether the phone has a screen lock at all.
  Future<bool> ready() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await LocalAuthentication().isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<bool> ask() async {
    try {
      return await LocalAuthentication().authenticate(
        localizedReason: texts.unlockReason,
        // Without this a face that was recognised still has to be confirmed with a tap.
        sensitiveTransaction: false,
      );
    } catch (_) {
      // Cancelled, too many tries, or no lock any more: the PIN is there.
      return false;
    }
  }

  /// Takes away a question that is still open.
  Future<void> stop() async {
    try {
      await LocalAuthentication().stopAuthentication();
    } catch (_) {
      // Nothing was open.
    }
  }
}
