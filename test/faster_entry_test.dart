import 'package:cash_flow/core/utils/calculator.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/state/entry_memory.dart';
import 'package:cash_flow/state/quick_line.dart';
import 'package:flutter_test/flutter_test.dart';

const out = EntryType.cashOut, into = EntryType.cashIn;
final today = DateTime(2026, 12, 28);

DateTime ago(int days, [int hour = 9]) => DateTime(today.year, today.month, today.day - days, hour);

var _id = 0;
Entry e(EntryType type, double amount, String note, DateTime at, {String? transfer}) => Entry(
  id: '${_id++}',
  accountId: 'a',
  type: type,
  amount: amount,
  note: note,
  occurredAt: at,
  transferId: transfer,
  createdBy: 'me',
  updatedBy: 'me',
  createdAt: at,
  updatedAt: at,
);

void main() {
  test('the usual direction and amount of a note', () {
    final m = EntryMemory.of([
      e(out, 500, 'Petrol', ago(200)),
      e(out, 500, 'petrol ', ago(150)),
      e(out, 700, 'Petrol', ago(20)),
      e(into, 30000, 'Salary', ago(40)),
      e(into, 32000, ' SALARY', ago(10)),
      e(out, 100, 'Ali', ago(9)),
      e(into, 80, 'Ali', ago(8)),
      e(out, 900, 'Moved', ago(7), transfer: 't'),
      e(out, 900, '', ago(6)),
    ], now: today);

    expect(m.usualType('PETROL'), out);
    expect(m.usualAmount(' petrol', out), 500);
    expect(m.usualAmount('Petrol', into), isNull);

    expect(m.onlyType('salary'), into);
    expect(m.usualAmount('Salary', into), 32000, reason: 'none is there twice, so the latest');

    expect(m.usualType('Ali'), into, reason: 'a tie goes to the latest');
    expect(m.onlyType('Ali'), isNull);

    expect(m.usualType('Moved'), isNull);
    expect(m.usualType(''), isNull);

    final once = EntryMemory.of([e(into, 5, 'Gift', ago(1))], now: today);
    expect(once.onlyType('Gift'), isNull, reason: 'once is not a habit');

    final changed = EntryMemory.of([
      for (var i = 0; i < 9; i++) e(out, 100, 'Rent', ago(60 - i)),
      for (var i = 0; i < 6; i++) e(out, 120, 'Rent', ago(20 - i)),
    ], now: today);
    expect(changed.usualAmount('Rent', out), 120, reason: 'only the last ten count');
  });

  test('entries made often: three times in 90 days, most often first', () {
    final m = EntryMemory.of([
      e(out, 80, 'Bread', ago(91)),
      e(out, 80, 'Bread', ago(3)),
      e(out, 80, 'Bread', ago(2)),
      for (final d in [90, 5, 4]) e(out, 500, 'petrol', ago(d)),
      e(out, 500, 'Petrol', ago(1)),
      for (final d in [9, 8, 1]) e(out, 60, 'Fare', ago(d)),
      for (final d in [9, 8, 7]) e(into, 60, 'Fare', ago(d)),
    ]..sort((a, b) => a.occurredAt.compareTo(b.occurredAt)), now: today);
    expect([for (final o in m.often(out)) (o.note, o.amount)], [('Petrol', 500.0), ('Fare', 60.0)]);
    expect(m.often(into).single.note, 'Fare');
  });

  test('a likely duplicate, but not a habit', () {
    Entry? twin(List<Entry> book, {double amount = 500, String note = ' PETROL', EntryType type = out}) =>
        likelyDuplicate(book, type: type, amount: amount, note: note, at: ago(0, 18));

    final there = e(out, 500, 'Petrol', ago(0));
    expect(twin([there]), there);
    expect(twin([there], amount: 501), isNull);
    expect(twin([there], type: into), isNull);
    expect(twin([there], note: 'Milk'), isNull);
    expect(twin([e(out, 500, 'Petrol', ago(1))]), isNull, reason: 'another day');
    expect(twin([e(out, 500, '', ago(0))], note: '  '), isNotNull, reason: 'two empty notes are the same');

    final fare = [e(out, 500, 'Petrol', ago(4, 8)), e(out, 500, 'Petrol', ago(4, 17)), there];
    expect(twin(fare), isNull, reason: 'twice on one earlier day');
    expect(twin([e(out, 500, 'Petrol', ago(4)), e(out, 500, 'Petrol', ago(3)), there]), there);
  });

  test('far above the usual: five times the middle of the last ten', () {
    final m = EntryMemory.of([
      e(out, 500, 'Petrol', ago(9)),
      e(out, 700, 'Petrol', ago(8)),
      e(out, 500, 'Petrol', ago(7)),
      e(into, 10, 'Petrol', ago(6)),
      e(out, 100, 'Milk', ago(5)),
      e(out, 100, 'Milk', ago(4)),
    ], now: today);
    expect(m.farAbove(out, 2000, 'Petrol'), isNull, reason: 'four times');
    expect(m.farAbove(out, 2499, 'Petrol'), isNull);
    expect(m.farAbove(out, 2500, 'petrol'), 500);
    expect(m.farAbove(out, 5000, 'Petrol'), 500);
    expect(m.farAbove(into, 5000, 'Petrol'), isNull, reason: 'one entry in that direction');
    expect(m.farAbove(out, 5000, 'Milk'), isNull, reason: 'two entries are not enough');
  });

  test('the amount reads a comma, and the digits of other keyboards', () {
    const read = {
      '12,5': 12.5,
      '12,50': 12.5,
      '1,500': 1500,
      '1,50,000': 150000,
      '1,500.75': 1500.75,
      '1.250,50': 1250.50,
      '1.250.000,5': 1250000.5,
      '12.5': 12.5,
      '1.250': 1.25,
      '12.5,': 12.5,
      '12,5.': 12.5,
      '1,500.': 1500,
      '1,500+12,5': 1512.5,
      '1.250,50×2': 2501,
      '١٢٥٠': 1250,
      '۱۲۵۰': 1250,
      '१२५०': 1250,
      '১২৫০': 1250,
      '١٬٢٥٠٫٥': 1250.5,
    };
    for (final MapEntry(key: text, value: amount) in read.entries) {
      expect(readAmount(text), amount, reason: text);
    }
    expect(readAmount(','), isNull);
    expect(evaluateExpression('1,5'), 15, reason: 'the other forms read as before');
  });

  final memory = EntryMemory.of([
    e(out, 500, 'petrol', ago(3)),
    e(out, 500, 'Petrol', ago(2)),
    e(into, 90000, 'Salary', ago(1)),
  ], now: today);

  test('the quick line reads a direction, an amount and a note', () {
    const read = {
      '500 petrol': (out, 500.0, 'Petrol'),
      'in 2000 salary': (into, 2000.0, 'Salary'),
      '2000 salary': (into, 2000.0, 'Salary'),
      'Paid 2000 SALARY': (out, 2000.0, 'Salary'),
      '5 hazar kiraya': (out, 5000.0, 'kiraya'),
      'dhai lakh': (out, 250000.0, ''),
      'dedh hazar chai': (out, 1500.0, 'chai'),
      'mila 3 sau ali': (into, 300.0, 'ali'),
      '1.5 crore plot': (out, 15000000.0, 'plot'),
      '2 lac 5': (out, 200000.0, '5'),
      '5k  bijli  bill': (out, 5000.0, 'bijli bill'),
      'petrol 1,500': (out, 1500.0, 'Petrol'),
      '12,5 chai': (out, 12.5, 'chai'),
      '۵ hazar kiraya': (out, 5000.0, 'kiraya'),
      'milk 500': (out, 500.0, 'milk'),
      'income tax 500': (out, 500.0, 'income tax'),
      'tax paid 500': (out, 500.0, 'tax paid'),
      '500 vitamin k': (out, 500.0, 'vitamin k'),
      'flat ۵b 900 rent': (out, 900.0, 'flat ۵b rent'),
    };
    for (final MapEntry(key: line, value: (type, amount, note)) in read.entries) {
      final q = QuickLine.read(line, memory);
      expect((q.type, q.amount, q.note), (type, amount, note), reason: line);
    }
  });

  test('a line with no number has no amount', () {
    for (final line in ['', '  ', 'petrol', 'in', 'dhai', 'sau petrol', '0 petrol']) {
      expect(QuickLine.read(line, memory).amount, isNull, reason: line);
    }
  });

  test("the money's own mark is not part of the line", () {
    void says(String line, String currency, double amount, String note, int others) {
      final q = QuickLine.read(line, memory, currency: currency);
      expect((q.amount, q.note, q.others.length), (amount, note, others), reason: line);
    }

    says('Rs500 petrol 2 litres', 'Rs', 500, 'petrol 2 litres', 1);
    says('rs. 500 petrol', r'$', 500, 'Petrol', 0);
    says('500/- petrol', 'Rs', 500, 'Petrol', 0);
    says(r'in $50 tips', '', 50, 'tips', 0);
    says('petrol 500 aed', 'AED', 500, 'Petrol', 0);
    says('5k petrol', 'K', 5000, 'Petrol', 0);
    says('K5 petrol', 'K', 5, 'Petrol', 0);
    says('500 rsvp card', 'Rs', 500, 'rsvp card', 0);
  });

  test('a picked number is followed when the line changes', () {
    int follow(int pick, List<double> before, List<double> after) => QuickLine.follow(pick, before, after);
    expect(follow(1, [2, 340], [3, 2, 340]), 2);
    expect(follow(1, [2, 340], [2, 340, 7]), 1);
    expect(follow(1, [2, 340], [2, 34]), 1, reason: 'its last digit was taken away');
    expect(follow(1, [2, 340], [500, 3]), 0);
    expect(follow(1, [2, 340], [2]), 0);
  });

  test('another number of the line can be the amount', () {
    void says(int pick, double amount, String note, List<(int, double)> others) {
      final q = QuickLine.read('2 litres milk 3 sau', memory, pick: pick);
      expect((q.amount, q.note), (amount, note));
      expect(q.others, others);
    }

    says(0, 2, 'litres milk 3 sau', [(1, 300)]);
    says(1, 300, '2 litres milk', [(0, 2)]);
  });
}
