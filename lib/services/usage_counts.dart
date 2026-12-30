import 'dart:ui' show PlatformDispatcher;

import '../core/config/brand.dart';
import '../data/models/account_type.dart';
import '../state/settings_controller.dart';

/// Everything that is counted, as `report_counts` takes it (migration 0029), and as Settings shows it. Each value is from a fixed list, which that function checks again. One that has nothing to say is null.
({
  String version,
  String? language,
  bool signedIn,
  bool? firstEntry,
  String? types,
  String? guides,
  bool backup,
  bool shortcut,
})
usageCounts(SettingsController settings, {required bool signedIn}) {
  final language = PlatformDispatcher.instance.locale.languageCode;
  final opened = settings.typesOpened;
  final ends = settings.guideEnds;
  String? list(Iterable<String> values) => values.isEmpty ? null : values.join(',');
  return (
    version: appVersion,
    language: RegExp(r'^[a-z]{2,3}$').hasMatch(language) ? language : null,
    signedIn: signedIn,
    firstEntry: settings.firstEntry,
    types: list([
      for (final type in AccountType.values)
        if (opened.contains(type.name)) type.name,
    ]),
    guides: list([
      for (final type in AccountType.values)
        if (ends[type.name] case final finished?) '${type.name}:${finished ? 'finished' : 'skipped'}',
    ]),
    backup: settings.backupSaved,
    shortcut: settings.shortcutUsed,
  );
}
