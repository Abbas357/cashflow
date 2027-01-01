import 'dart:convert';
import 'dart:math' as math;

/// How an account wants to be paid: its owner's own lines and the text of their own payment code. Nothing in them is checked.
class PayDetails {
  static const maxLines = 6;
  static const maxDetails = 400;
  static const maxCode = 1000;

  final String details;

  /// As it was read, to the letter: a payment code ends in a check over every character before it.
  final String code;

  const PayDetails({this.details = '', this.code = ''});

  bool get isEmpty => details.isEmpty && code.isEmpty;

  List<String> get lines => details.isEmpty ? const [] : details.split('\n');

  /// How wide the code is on a paper, in millimetres: 28 at least, and more for a long one, whose squares would be too small for a phone to read.
  double get codeSize => switch (utf8.encode(code).length) {
    <= 300 => 28,
    <= 700 => 38,
    _ => 48,
  };

  /// The rows of a table on an A4 page that take as much room.
  int get rows => 1 + (math.max(code.isEmpty ? 0 : codeSize, 4.5 * lines.length + 5) / 6.5).ceil();

  @override
  bool operator ==(Object other) => other is PayDetails && other.details == details && other.code == code;

  @override
  int get hashCode => Object.hash(details, code);
}
