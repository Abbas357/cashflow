import 'package:flutter/foundation.dart';
import 'package:quick_actions/quick_actions.dart';

import '../data/models/models.dart';

/// Cash In and Cash Out on a long press of the app's icon, on Android. For the installed web app they are in web/manifest.json.
class IconShortcuts {
  IconShortcuts._();

  /// Set by the app while it runs. One tap can arrive twice when it is what started the app.
  static void Function(EntryType type)? onOpen;

  static Future<void> start() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    const actions = QuickActions();
    try {
      await actions.initialize((code) => onOpen?.call(EntryType.parse(code)));
      await speak();
    } catch (e) {
      debugPrint('Cash Flow: no shortcuts on the icon: $e');
    }
  }

  /// Names them in the language of the app.
  static Future<void> speak() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await const QuickActions().setShortcutItems([
        // Found by name, so android/app/src/main/res/raw/keep.xml keeps the two pictures in a release.
        for (final type in EntryType.values)
          ShortcutItem(type: type.code, localizedTitle: type.label, icon: 'ic_shortcut_${type.code}'),
      ]);
    } catch (e) {
      debugPrint('Cash Flow: no shortcuts on the icon: $e');
    }
  }
}
