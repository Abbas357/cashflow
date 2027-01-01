import 'package:intl/intl.dart';

import '../../l10n/language.dart';
import '../../l10n/shared_texts.dart';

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
  static bool _covered = false;

  /// What stands for an amount that is hidden, whatever the amount.
  static const hidden = '••••';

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
    if (_covered) return hidden;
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

  /// [write], a text whose amounts may not be read over a shoulder.
  static T covered<T>(T Function() write) {
    final was = _covered;
    _covered = true;
    try {
      return write();
    } finally {
      _covered = was;
    }
  }

  static String compact(num value) {
    final v = value.abs();
    final sign = value < 0 ? '-' : '';
    String trim(double d) =>
        d >= 100 ? d.toStringAsFixed(0) : d.toStringAsFixed(1).replaceAll('.0', '');
    if (grouping == NumberGrouping.lakh) {
      if (v >= 10000000) return texts.compactCrore('$sign${trim(v / 10000000)}');
      if (v >= 100000) return texts.compactLakh('$sign${trim(v / 100000)}');
    } else {
      if (v >= 1000000000) return texts.compactBillion('$sign${trim(v / 1000000000)}');
      if (v >= 1000000) return texts.compactMillion('$sign${trim(v / 1000000)}');
    }
    if (v >= 1000) return texts.compactThousand('$sign${trim(v / 1000)}');
    return '$sign${trim(v.toDouble())}';
  }

  static final _patterns = <String, DateFormat>{};
  static String? _names;

  /// With the names of the language of the app, and the digits 0 to 9 in every language.
  static String _date(String pattern, DateTime d) {
    final names = Language.current.dates;
    if (names != _names) {
      _names = names;
      _patterns.clear();
    }
    return (_patterns[pattern] ??= DateFormat(pattern, names)..useNativeDigits = false).format(d);
  }

  static String day(DateTime d) => _date('EEE, d MMM yyyy', d);
  static String dayShort(DateTime d) => _date('d MMM yyyy', d);
  static String dayMonth(DateTime d) => _date('d MMM', d);
  static String dayNoYear(DateTime d) => _date('EEE, d MMM', d);
  static String time(DateTime d) => _date(clock24 ? 'HH:mm' : 'hh:mm a', d);
  static String formDate(DateTime d) => _date('dd-MMM-yyyy', d);
  static String month(DateTime d) => _date('MMMM yyyy', d);
  static String monthShort(DateTime d) => _date('MMM yy', d);
  static String monthYear(DateTime d) => _date('MMM yyyy', d);
  static String monthName(DateTime d) => _date('MMMM', d);
  static String monthNameShort(DateTime d) => _date('MMM', d);
  static String monthLetter(DateTime d) => _date('MMMMM', d);
  static String stamp(DateTime d) => texts.dayAndTime(dayShort(d), time(d));

  static String yearDay(DateTime d) => _date('d MMMM', d);

  /// [day] as [DateTime.weekday] counts it. The fourth of January 2027 is a Monday.
  static String weekday(int day) => _date('EEEE', DateTime(2027, 1, 3 + day));
  static String weekdayShort(int day) => _date('EEE', DateTime(2027, 1, 3 + day));

  /// Inside a sentence: "today", "yesterday", "3 December", or "3 Dec 2025" for another year.
  static String dayAgo(DateTime d) {
    final now = DateTime.now();
    final ago = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(d.year, d.month, d.day)).inDays;
    return switch (ago) {
      0 => texts.todayInside,
      1 => texts.yesterdayInside,
      _ => d.year == now.year ? yearDay(d) : dayShort(d),
    };
  }

  static String relativeDay(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(d.year, d.month, d.day);
    final diff = today.difference(that).inDays;
    if (diff == 0) return texts.today;
    if (diff == 1) return texts.yesterday;
    return day(d);
  }
}
