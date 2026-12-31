import 'package:flutter/widgets.dart';

import 'shared_texts.dart';
import 'text_group.dart';

/// The languages of the app. The texts of each stand beside the group they belong to (`shared_texts.dart`, and one such file for each account type).
class Language {
  /// The app's own, as the settings keep it.
  final String code;

  /// Written in itself.
  final String name;

  final TextDirection direction;

  /// Whose names of months and days are written, as `intl` calls it. Null is the English of always.
  final String? dates;

  /// The texts of Flutter's own widgets, such as the date picker. Null leaves them in English, with nothing to fetch.
  final Future<FlutterTexts> Function()? flutter;

  /// Offered in Settings.
  final bool ready;

  const Language({
    required this.code,
    required this.name,
    this.direction = TextDirection.ltr,
    this.dates,
    this.flutter,
    this.ready = false,
  });

  static const english = Language(code: 'en', name: 'English', ready: true);

  static const all = [english];

  static List<Language> get offered => [for (final l in all) if (l.ready) l];

  /// English for a code that this version does not know or does not offer.
  static Language of(String? code) => offered.where((l) => l.code == code).firstOrNull ?? english;

  /// The one the app is in now. It is English when the chosen one could not be fetched at the start.
  static Language get current => _current;
  static Language _current = english;

  static FlutterTexts? _flutter;

  /// What `MaterialApp` is told of Flutter's own widgets, null for English.
  static FlutterTexts? get flutterTexts => _flutter;

  static int _asked = 0;

  /// Puts the whole app in [language]. Throws when its part cannot be fetched, and then nothing changes. False when another was asked for meanwhile.
  static Future<bool> speak(Language language) async {
    final mine = ++_asked;
    final flutter = await language.flutter?.call();
    // Last, so that no set can arrive between this and the switch.
    final put = await TextGroup.fetch(language, sharedTexts);
    if (mine != _asked) return false;
    put();
    _current = language;
    _flutter = flutter;
    return true;
  }

  /// Before the first screen: English when the part of [language] does not come soon, and then it stays English until the next start.
  static Future<void> start(Language language) async {
    if (language == _current) return;
    try {
      await speak(language).timeout(const Duration(seconds: 6));
    } catch (_) {
      _asked++;
    }
  }
}

class FlutterTexts {
  final Locale locale;
  final List<LocalizationsDelegate<Object?>> delegates;

  const FlutterTexts(this.locale, this.delegates);
}
