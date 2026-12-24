import 'package:flutter/services.dart';

const idCardLength = 30;

/// Any country's card is taken as it is typed. In Pakistan 13 digits read as 12345-1234567-1.
String idCardText(String card, {String? country}) {
  final text = card.trim();
  if (country != 'PK' || !RegExp(r'^[\d\s-]+$').hasMatch(text)) return text;
  final d = text.replaceAll(RegExp(r'\D'), '');
  return d.length == 13 ? '${d.substring(0, 5)}-${d.substring(5, 12)}-${d.substring(12)}' : text;
}

/// The last four letters or digits: all that a paper given to anyone else may show.
String idCardEnd(String card) {
  final text = card.replaceAll('-', '');
  return text.length <= 4 ? text : text.substring(text.length - 4);
}

class IdCardFormatter extends TextInputFormatter {
  final String? country;

  const IdCardFormatter(this.country);

  static final _other = RegExp(r'[^\p{L}\p{N}-]', unicode: true);

  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue now) {
    var text = now.text.replaceAll(_other, '');
    if (text.length > idCardLength) text = text.substring(0, idCardLength);
    text = idCardText(text, country: country);
    if (text == now.text) return now;
    final atEnd = now.selection.end >= now.text.length;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: atEnd ? text.length : now.selection.end.clamp(0, text.length)),
    );
  }
}
