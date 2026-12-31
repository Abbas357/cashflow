import 'language.dart';

/// One set of texts: what the first screen and all types share, the texts of one account type, or Help. English comes with the code that uses the set, every other language as a part of its own.
class TextGroup<T extends Object> {
  static final _all = <TextGroup<Object>>[];

  final T english;

  /// By [Language.code]. A language that is not here yet reads English.
  final Map<String, Future<T> Function()> others;

  late T _now = english;
  String _code = Language.english.code;

  TextGroup(this.english, [this.others = const {}]) {
    _all.add(this);
  }

  /// In the language of the app.
  T get now => _now;

  /// In one language, for a paper that is not in the language of the screen.
  Future<T> of(Language language) => others[language.code]?.call() ?? Future.value(english);

  /// For a set that arrives after the language was chosen: with the part of its account type.
  Future<void> follow() async {
    while (_code != Language.current.code) {
      final to = Language.current;
      T texts;
      try {
        texts = await of(to);
      } catch (_) {
        // English until the next start, rather than no page at all.
        texts = english;
      }
      // Another language was chosen meanwhile, or this one was put by [fetch].
      if (to != Language.current || _code == to.code) continue;
      _code = to.code;
      _now = texts;
    }
  }

  /// Every set that is in use, fetched first and switched together, so that no screen is in two languages. Throws when one cannot come, and then nothing is switched.
  /// [shared] is named because a set joins the others when it is first read, and at the start nothing has read it yet.
  static Future<void Function()> fetch(Language language, TextGroup<Object> shared) async {
    final ready = <TextGroup<Object>, void Function()>{};
    while (true) {
      // Asked again after each wait: the part of a set may have arrived meanwhile.
      final missing = {shared, ..._all}.difference(ready.keys.toSet());
      if (missing.isEmpty) break;
      ready.addAll(Map.fromIterables(missing, await Future.wait([for (final group in missing) group._ready(language)])));
    }
    return () {
      for (final put in ready.values) {
        put();
      }
    };
  }

  Future<void Function()> _ready(Language language) async {
    final texts = await of(language);
    return () {
      _code = language.code;
      _now = texts;
    };
  }
}
