/// 0300 1234567 is found by +92 300 1234567, and the other way round.
bool phoneHas(String phone, String digits) {
  String bare(String s) => s.replaceFirst(RegExp('^0+'), '');
  final own = phone.replaceAll(RegExp(r'\D'), '');
  if (own.contains(digits) || (digits.startsWith('0') && bare(digits).isNotEmpty && own.contains(bare(digits)))) return true;
  return bare(own).length >= 7 && digits.endsWith(bare(own));
}
