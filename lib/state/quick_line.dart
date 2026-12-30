import '../core/utils/calculator.dart';
import '../data/models/models.dart';
import 'entry_memory.dart';

// The words of decision 57.
final _directions = {
  for (final w in ['in', 'received', 'got', 'mila', 'mili', 'aya']) w: EntryType.cashIn,
  for (final w in ['out', 'paid', 'spent', 'gave', 'diya', 'diye']) w: EntryType.cashOut,
};
const _times = {
  'sau': 100,
  'hazar': 1000,
  'hazaar': 1000,
  'k': 1000,
  'lakh': 100000,
  'lac': 100000,
  'crore': 10000000,
  'karor': 10000000,
};
const _halves = {'dedh': 1.5, 'dhai': 2.5};

final _digits = RegExp(r'^([0-9.,]*[0-9][0-9.,]*)([a-z]*)$');

/// An entry read from a line such as "5 hazar kiraya", by fixed rules.
class QuickLine {
  final EntryType type;

  /// Null when there is no number in the line.
  final double? amount;
  final String note;

  /// Every number of the line, and which of them is the amount.
  final List<double> numbers;
  final int _at;

  const QuickLine._(this.type, this.amount, this.note, this.numbers, this._at);

  /// The other numbers, each with its place in [numbers], in case one of them was the amount.
  List<(int, double)> get others => [for (final (i, n) in numbers.indexed) if (i != _at) (i, n)];

  /// [pick] is the place of the number that is the amount. [currency] is the book's own mark, such as "AED",
  /// and [symbolAfter] whether it is written after the amount.
  factory QuickLine.read(String line, EntryMemory memory, {int pick = 0, String currency = '', bool symbolAfter = false}) {
    final words = _withoutMarks(line, currency, symbolAfter).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final said = words.isEmpty ? null : _directions[words.first.toLowerCase()];
    if (said != null) words.removeAt(0);

    final numbers = <({int at, int length, double value})>[];
    for (var i = 0; i < words.length;) {
      final n = _number(words, i);
      if (n != null) numbers.add(n);
      i += n?.length ?? 1;
    }
    final at = pick < numbers.length ? pick : 0;
    final amount = numbers.elementAtOrNull(at);
    if (amount != null) words.removeRange(amount.at, amount.at + amount.length);

    final typed = words.join(' ');
    return QuickLine._(
      said ?? memory.usualType(typed) ?? EntryType.cashOut,
      amount?.value,
      memory.spelling(typed) ?? typed,
      [for (final n in numbers) n.value],
      at,
    );
  }

  /// Where the number picked in [before] is now that the line holds [after]. 0, the first one, when it is gone.
  static int follow(int pick, List<double> before, List<double> after) {
    if (pick >= before.length) return 0;
    if (after.elementAtOrNull(pick) == before[pick]) return pick;
    final moved = after.indexOf(before[pick]);
    if (moved >= 0) return moved;
    // Its own digits are being changed.
    final same = before.length == after.length && before.indexed.every((n) => n.$1 == pick || after[n.$1] == n.$2);
    return same ? pick : 0;
  }

  /// "Rs 500", "\$50" and "500/-" as 500: the mark is no part of the note either.
  static String _withoutMarks(String line, String currency, bool symbolAfter) {
    final own = currency.trim().toLowerCase();
    final marks = [r'rs\.?', r'\p{Sc}', if (own.isNotEmpty) RegExp.escape(own)];
    // With the K of the kwacha and the kyat, "5k" is still 5,000. Written after the amount, "1,500 K" is 1,500.
    final after = [...marks.take(_times.containsKey(own) ? 2 : 3), '/[-=]', if (symbolAfter && _times.containsKey(own)) '(?<=\\s)$own'];
    RegExp mark(String pattern) => RegExp(pattern, caseSensitive: false, unicode: true);
    return line
        .replaceAllMapped(mark('(^|\\s)(?:${marks.join('|')})\\s*(?=\\p{Nd})'), (m) => m[1]!)
        .replaceAllMapped(mark('(\\p{Nd})\\s*(?:${after.join('|')})(?=\\s|\$)'), (m) => m[1]!);
  }

  /// The number that starts at this word, together with the number word that follows it.
  static ({int at, int length, double value})? _number(List<String> words, int at) {
    final word = latinDigits(words[at].toLowerCase()).replaceAll('\u066C', '');
    final next = at + 1 < words.length ? _times[words[at + 1].toLowerCase()] : null;
    double? value;
    var length = next == null ? 1 : 2;
    if (_halves[word] case final half?) {
      if (next != null) value = half * next;
    } else if (_digits.firstMatch(word) case final found?) {
      final number = readAmount(found[1]!);
      if (found[2]!.isEmpty) {
        value = number == null ? null : number * (next ?? 1);
      } else if (_times[found[2]] case final times? when number != null) {
        // "5k", written as one word.
        value = number * times;
        length = 1;
      }
    }
    if (value == null) return null;
    value = double.parse(value.toStringAsFixed(2));
    return value > 0 ? (at: at, length: length, value: value) : null;
  }
}
