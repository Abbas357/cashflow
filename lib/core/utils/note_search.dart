/// A previous note that matches what was typed, and the parts of it to show in bold.
class NoteMatch {
  final String note;

  /// Start and end of each bold part, in order and not overlapping.
  final List<(int, int)> bold;

  const NoteMatch(this.note, [this.bold = const []]);
}

final _wordChar = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// The [notes] that contain every word of [query], in any order and ignoring capitals.
///
/// [notes] come most used first, then most recent. Notes where each typed
/// word starts a word rank above notes where a word is only found inside
/// another word; within a rank the order of [notes] is kept. An empty query
/// returns every note. A note exactly equal to the query is left out, as
/// there is nothing to pick.
List<NoteMatch> matchNotes(List<String> notes, String query) {
  final words = query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return [for (final n in notes) NoteMatch(n)];
  final whole = query.trim();

  final found = <(int, int, NoteMatch)>[];
  notes:
  for (var i = 0; i < notes.length; i++) {
    final note = notes[i];
    final lower = note.toLowerCase();
    if (note.trim() == whole) continue;
    var inside = 0;
    final parts = <(int, int)>[];
    for (final w in words) {
      final at = _bestIndex(lower, w);
      if (at < 0) continue notes;
      if (!_startsWord(lower, at)) inside++;
      parts.add((at, at + w.length));
    }
    // Lower-casing a few letters changes the length; the bold parts would land in the wrong place.
    final bold = lower.length == note.length ? _merge(parts) : const <(int, int)>[];
    found.add((inside, i, NoteMatch(note, bold)));
  }
  found.sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
  return [for (final f in found) f.$3];
}

bool _startsWord(String s, int i) => i == 0 || !_wordChar.hasMatch(s[i - 1]);

/// Where [word] is in [s]: the first place it starts a word, else the first place at all.
int _bestIndex(String s, String word) {
  final first = s.indexOf(word);
  for (var i = first; i >= 0; i = s.indexOf(word, i + 1)) {
    if (_startsWord(s, i)) return i;
  }
  return first;
}

List<(int, int)> _merge(List<(int, int)> parts) {
  parts.sort((a, b) => a.$1 - b.$1);
  final out = <(int, int)>[];
  for (final p in parts) {
    if (out.isNotEmpty && p.$1 <= out.last.$2) {
      final last = out.removeLast();
      out.add((last.$1, p.$2 > last.$2 ? p.$2 : last.$2));
    } else {
      out.add(p);
    }
  }
  return out;
}
