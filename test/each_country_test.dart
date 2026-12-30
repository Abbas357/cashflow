import 'package:cash_flow/core/utils/formatters.dart';
import 'package:cash_flow/state/entry_memory.dart';
import 'package:cash_flow/state/period.dart';
import 'package:cash_flow/state/quick_line.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/ui/people/send_reminder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SettingsController> install(Map<String, Object> saved) async {
  SharedPreferences.setMockInitialValues(saved);
  return SettingsController(await SharedPreferences.getInstance());
}

void main() {
  final threeFive = DateTime(2026, 12, 28, 15, 5);

  group('a year', () {
    Period year(DateTime anchor, [int start = DateTime.january]) => Period(kind: PeriodKind.yearly, anchor: anchor, yearStart: start);

    test('from July runs to the end of June', () {
      final p = year(DateTime(2026, 12, 28), DateTime.july);
      expect(p.bounds, (DateTime(2026, 7), DateTime(2027, 7)));
      expect(p.label, 'Jul 2026 to Jun 2027');
      expect(p.contains(DateTime(2027, 6, 30, 23, 59)), isTrue);
      expect(p.contains(DateTime(2027, 7)), isFalse);
      expect(year(DateTime(2026, 6, 30), DateTime.july).bounds, (DateTime(2025, 7), DateTime(2026, 7)));
      expect(p.months.first, DateTime(2026, 7));
      expect(p.months.last, DateTime(2027, 6));
      expect(p.months.length, 12);
    });

    test('from July steps one year at a time, from any day in it', () {
      for (final day in [DateTime(2026, 7), DateTime(2026, 12, 28), DateTime(2027, 6, 30)]) {
        final p = year(day, DateTime.july);
        expect(p.step(1).label, 'Jul 2027 to Jun 2028');
        expect(p.step(-1).label, 'Jul 2025 to Jun 2026');
        expect(p.step(1).step(-1).bounds, p.bounds);
      }
    });

    test('from January is the calendar year', () {
      final p = year(DateTime(2026, 12, 28));
      expect(p.bounds, (DateTime(2026), DateTime(2027)));
      expect((p.label, p.step(1).label, p.step(-1).label), ('2026', '2027', '2025'));
    });
  });

  test('a number saved without its country code gets it once', () {
    for (final (typed, country, sent) in [
      ('098765 43210', 'IN', '919876543210'),
      ('98765 43210', 'IN', '919876543210'),
      ('91234 56789', 'IN', '919123456789'),
      ('07 12 34 56 78', 'CI', '2250712345678'),
      ('621 12 34 56', 'GN', '224621123456'),
      ('0300 1234567', 'PK', '923001234567'),
      ('923001234567', 'PK', '923001234567'),
      ('+44 7911 123456', 'PK', '447911123456'),
      ('0044 7911 123456', 'PK', '447911123456'),
      ('8 912 345-67-89', 'RU', '79123456789'),
      ('1 (212) 555-0123', 'US', '12125550123'),
      ('06 20 123 4567', 'HU', '36201234567'),
      ('55 99999-1234', 'BR', '5555999991234'),
      ('55 11 99999-1234', 'BR', '5511999991234'),
      ('831 234-56-78', 'RU', '78312345678'),
      ('6591234567', 'SG', '6591234567'),
      ('011 1234-5678', 'AR', '5491112345678'),
      ('011 15 1234-5678', 'AR', ''),
      ('0300 1234567, 0301 7654321', 'PK', ''),
      ('923001234567, 923017654321', 'PK', ''),
      ('0712345678', 'CM', ''),
      ('0712345678', null, ''),
      ('', 'PK', ''),
    ]) {
      expect(whatsappNumber(typed, country: country), sent, reason: '"$typed" in $country');
    }
  });

  test('a K after the amount is the kyat, and one joined to it a thousand', () {
    double? read(String line) => QuickLine.read(line, EntryMemory.none, currency: 'K', symbolAfter: true).amount;
    expect((read('tea 1,500 K'), read('tea 5k')), (1500, 5000));
  });

  group('the formats of an install', () {
    test('that exists stay as they were', () async {
      for (final country in ['IN', 'ID', 'MM', 'IQ']) {
        final s = await install({'onboarded': true, 'country_code': country});
        expect((s.weekStart, s.clock24, s.chosenClock, s.yearStart), (DateTime.monday, false, null, DateTime.january));
        expect(Fmt.time(threeFive), '03:05 PM');
        expect(Fmt.stamp(threeFive), '28 Dec 2026, 03:05 PM');
      }
      expect((await install({'onboarded': true, 'country_code': 'MM'})).currencyInfo.code, 'USD');
      expect((await install({'onboarded': true, 'currency': 'K'})).currencyInfo.code, 'PKR');
    });

    test('that is new are those of its country, and stay when another country is found', () async {
      for (final (country, week, clock24, currency) in [
        ('PK', DateTime.sunday, false, 'PKR'),
        ('IN', DateTime.sunday, false, 'INR'),
        ('ID', DateTime.sunday, true, 'IDR'),
        ('MM', DateTime.sunday, true, 'MMK'),
        ('IQ', DateTime.saturday, false, 'IQD'),
        ('CI', DateTime.monday, true, 'XOF'),
        ('MV', DateTime.monday, true, 'USD'),
      ]) {
        final s = await install({'country_code': country});
        void same() => expect((s.weekStart, s.clock24, s.currencyInfo.code), (week, clock24, currency), reason: country);
        same();
        expect(Fmt.time(threeFive), clock24 ? '15:05' : '03:05 PM');
        await s.keepFormats();
        await s.welcomed();
        same();
        await s.setCountry(country == 'IQ' ? 'ID' : 'IQ');
        same();
        expect(s.chosenClock, clock24);
      }
    });

    test('that were chosen win, and Undo of a restore takes back what the file brought', () async {
      final s = await install({'country_code': 'IN', 'week_start': DateTime.monday, 'clock_24': true});
      await s.keepFormats();
      expect((s.weekStart, s.clock24), (DateTime.monday, true));
      await s.setSymbolAfter(true);
      await s.setYearStart(DateTime.july);
      expect(Fmt.money(-1500), '-1,500 ₹');
      expect(s.period(PeriodKind.yearly, anchor: threeFive).label, 'Jul 2026 to Jun 2027');
      final saved = s.forBackup;

      final other = await install({'onboarded': true, 'country_code': 'PK'});
      final before = other.forBackup;
      await other.takeFromBackup({...saved, 'year_start': 13, 'phone_country': 'IN'});
      expect((other.symbolAfter, other.clock24, other.yearStart, other.phoneCountry), (true, true, DateTime.january, 'IN'));
      await other.takeFromBackup(before, undo: true);
      expect((other.symbolAfter, other.chosenClock, other.phoneCountry), (false, null, 'PK'));
    });
  });
}
