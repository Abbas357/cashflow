import '../data/models/models.dart';

/// Two notes are the same when this is.
String noteKey(String note) => note.trim().toLowerCase();

bool _sameAmount(double a, double b) => (a - b).abs() < 0.005;

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// An entry made often, to fill the form with one tap.
class OftenMade {
  final String note;
  final double amount;

  const OftenMade(this.note, this.amount);
}

class _NoteUse {
  final count = {for (final t in EntryType.values) t: 0};

  /// The last ten of each direction, oldest first.
  final last = {for (final t in EntryType.values) t: <double>[]};
  late EntryType latest;
  late String spelling;

  void add(Entry e) {
    latest = e.type;
    spelling = e.note.trim();
    count[e.type] = count[e.type]! + 1;
    final amounts = last[e.type]!..add(e.amount);
    if (amounts.length > 10) amounts.removeAt(0);
  }
}

/// What a book's own entries say about its notes. Made in one pass, so make it when a form opens and not on each key.
class EntryMemory {
  static const none = EntryMemory._({}, {}, {});

  final Map<String, _NoteUse> _notes;
  final Map<EntryType, List<OftenMade>> _often;
  final Map<String, String> _categories;

  const EntryMemory._(this._notes, this._often, this._categories);

  /// [entries] are oldest first, as `LedgerController.allEntries` is, and [categories] by entry in the order they were saved.
  factory EntryMemory.of(Iterable<Entry> entries, {Map<String, CashCategory> categories = const {}, DateTime? now}) {
    final today = _day(now ?? DateTime.now());
    final from = DateTime(today.year, today.month, today.day - 90);
    final until = DateTime(today.year, today.month, today.day + 1);
    final notes = <String, _NoteUse>{};
    final made = <(EntryType, String, int), (int, int, Entry)>{};
    final filed = <String, String>{};
    for (final (i, e) in entries.indexed) {
      final key = noteKey(e.note);
      if (key.isEmpty || e.transferId != null) continue;
      (notes[key] ??= _NoteUse()).add(e);
      if (categories.containsKey(e.id)) filed[e.id] = key;
      if (e.occurredAt.isBefore(from) || !e.occurredAt.isBefore(until)) continue;
      final same = (e.type, key, (e.amount * 100).round());
      made[same] = ((made[same]?.$1 ?? 0) + 1, i, e);
    }
    final often = made.values.where((m) => m.$1 >= 3).toList()
      ..sort((a, b) => a.$1 != b.$1 ? b.$1 - a.$1 : b.$2 - a.$2);
    return EntryMemory._(notes, {
      for (final t in EntryType.values)
        t: [
          for (final (_, _, e) in often.where((m) => m.$3.type == t).take(6)) OftenMade(e.note.trim(), e.amount),
        ],
    }, {
      for (final MapEntry(key: entry, value: category) in categories.entries) ?filed[entry]: category.id,
    });
  }

  /// The id of the category last saved with this note.
  String? category(String note) => _categories[noteKey(note)];

  /// At most six, the one made most often first.
  List<OftenMade> often(EntryType type) => _often[type] ?? const [];

  /// The direction of most entries with this note; of the latest one when both have as many.
  EntryType? usualType(String note) {
    final use = _notes[noteKey(note)];
    if (use == null) return null;
    final ins = use.count[EntryType.cashIn]!, outs = use.count[EntryType.cashOut]!;
    if (ins == outs) return use.latest;
    return ins > outs ? EntryType.cashIn : EntryType.cashOut;
  }

  /// The note as it was written last. Null when it is not a note of this book.
  String? spelling(String note) => _notes[noteKey(note)]?.spelling;

  /// The one direction this note ever had, once it was used twice.
  EntryType? onlyType(String note) {
    final use = _notes[noteKey(note)];
    if (use == null) return null;
    final used = [for (final t in EntryType.values) if (use.count[t]! > 0) t];
    return used.length == 1 && use.count[used.single]! >= 2 ? used.single : null;
  }

  /// The amount saved most often among the last ten in this direction; the latest when none is there twice.
  double? usualAmount(String note, EntryType type) {
    final last = _notes[noteKey(note)]?.last[type];
    if (last == null || last.isEmpty) return null;
    var best = last.last, most = 1;
    for (final a in last.reversed) {
      final n = last.where((b) => _sameAmount(a, b)).length;
      if (n > most) (best, most) = (a, n);
    }
    return best;
  }

  /// The middle of the note's last ten amounts, when [amount] is five times that or more: a zero too many, perhaps.
  double? farAbove(EntryType type, double amount, String note) {
    final use = _notes[noteKey(note)];
    if (use == null || use.count[type]! < 3) return null;
    final sorted = [...use.last[type]!]..sort();
    final half = sorted.length ~/ 2;
    final middle = sorted.length.isOdd ? sorted[half] : (sorted[half - 1] + sorted[half]) / 2;
    return middle > 0 && amount >= middle * 5 ? middle : null;
  }
}

/// The entry that a new one would repeat: the same direction, amount, note and day. Null for a habit, when the same
/// was there twice on one earlier day.
Entry? likelyDuplicate(
  Iterable<Entry> entries, {
  required EntryType type,
  required double amount,
  required String note,
  required DateTime at,
}) {
  final key = noteKey(note);
  final day = _day(at);
  final earlier = <DateTime>{};
  Entry? found;
  var habit = false;
  for (final e in entries) {
    if (e.type != type || !_sameAmount(e.amount, amount) || noteKey(e.note) != key) continue;
    final d = _day(e.occurredAt);
    if (d == day) {
      found = e;
    } else if (d.isBefore(day) && !earlier.add(d)) {
      habit = true;
    }
  }
  return habit ? null : found;
}
