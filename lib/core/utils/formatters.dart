import 'package:intl/intl.dart';

enum NumberGrouping {
  lakh('4,78,940.50', 'en_IN'),

  million('478,940.50', 'en_US'),

  dotComma('478.940,50', 'de'),

  spaceComma('478 940,50', 'fr'),

  apostrophe("478'940.50", 'de_CH');

  final String example;
  final String _locale;
  const NumberGrouping(this.example, this._locale);
}

class Fmt {
  Fmt._();

  static String _device = '';
  static String? _book;
  static String? _other;

  /// What stands beside an amount: the symbol of the open book, or the device's when that book has none of its own.
  static String get currency => _other ?? _book ?? _device;

  /// The device's own. It never takes the place of the open book's.
  static set currency(String symbol) => _device = symbol;

  static set book(String? symbol) => _book = symbol;

  static NumberGrouping grouping = NumberGrouping.lakh;
  static int decimals = 0;
  static bool symbolAfter = false;
  static bool clock24 = false;

  static NumberFormat get _number {
    final fraction = decimals == 0 ? '' : '.${'0' * decimals}';
    final optional = decimals == 0 ? '.##' : '';
    final pattern = grouping == NumberGrouping.lakh ? '#,##,##0' : '#,##0';
    return NumberFormat('$pattern$fraction$optional', grouping._locale);
  }

  /// French grouping uses a narrow space some fonts lack; a plain no-break space looks the same and prints everywhere.
  static String number(num value) => _number.format(value).replaceAll(' ', ' ');

  /// [symbol] is for an amount of a book that need not be the open one.
  static String money(num value, {bool signed = false, String? symbol}) {
    final currency = symbol ?? Fmt.currency;
    final sign = value < 0 ? '-' : (signed && value > 0 ? '+' : '');
    final body = number(value.abs());
    if (currency.isEmpty) return '$sign$body';
    return symbolAfter ? '$sign$body $currency' : '$sign$currency $body';
  }

  /// [money] inside a sentence, where a line must not break between the symbol and the number.
  static String moneyInText(num value) => money(value).replaceAll(' ', '\u00A0');

  /// [write], a text with amounts of a book that need not be the open one.
  static T inBook<T>(String symbol, T Function() write) {
    final was = _other;
    _other = symbol;
    try {
      return write();
    } finally {
      _other = was;
    }
  }

  static String compact(num value) {
    final v = value.abs();
    final sign = value < 0 ? '-' : '';
    String trim(double d) =>
        d >= 100 ? d.toStringAsFixed(0) : d.toStringAsFixed(1).replaceAll('.0', '');
    if (grouping == NumberGrouping.lakh) {
      if (v >= 10000000) return '$sign${trim(v / 10000000)}Cr';
      if (v >= 100000) return '$sign${trim(v / 100000)}L';
    } else {
      if (v >= 1000000000) return '$sign${trim(v / 1000000000)}B';
      if (v >= 1000000) return '$sign${trim(v / 1000000)}M';
    }
    if (v >= 1000) return '$sign${trim(v / 1000)}K';
    return '$sign${trim(v.toDouble())}';
  }

  static final _day = DateFormat('EEE, d MMM yyyy');
  static final _dayShort = DateFormat('d MMM yyyy');
  static final _time = DateFormat('hh:mm a');
  static final _time24 = DateFormat('HH:mm');
  static final _formDate = DateFormat('dd-MMM-yyyy');
  static final _month = DateFormat('MMMM yyyy');
  static final _monthShort = DateFormat('MMM yy');
  static final _monthYear = DateFormat('MMM yyyy');
  static final _monthName = DateFormat('MMMM');
  static final _yearDay = DateFormat('d MMMM');

  static String day(DateTime d) => _day.format(d);
  static String dayShort(DateTime d) => _dayShort.format(d);
  static String time(DateTime d) => (clock24 ? _time24 : _time).format(d);
  static String formDate(DateTime d) => _formDate.format(d);
  static String month(DateTime d) => _month.format(d);
  static String monthShort(DateTime d) => _monthShort.format(d);
  static String monthYear(DateTime d) => _monthYear.format(d);
  static String monthName(DateTime d) => _monthName.format(d);
  static String stamp(DateTime d) => '${dayShort(d)}, ${time(d)}';

  static String yearDay(DateTime d) => _yearDay.format(d);

  /// Inside a sentence: "today", "yesterday", "3 December", or "3 Dec 2025" for another year.
  static String dayAgo(DateTime d) {
    final now = DateTime.now();
    final ago = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(d.year, d.month, d.day)).inDays;
    return switch (ago) {
      0 => 'today',
      1 => 'yesterday',
      _ => d.year == now.year ? yearDay(d) : dayShort(d),
    };
  }

  static String relativeDay(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(d.year, d.month, d.day);
    final diff = today.difference(that).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return day(d);
  }
}
