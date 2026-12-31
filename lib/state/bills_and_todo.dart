import '../data/models/models.dart';
import '../l10n/bills_texts.dart';
import '../l10n/shared_texts.dart';
import 'bills.dart';
import 'todo.dart';

int _cents(num v) => (v * 100).round();

double _money(int cents) => cents / 100;

enum ListGroup {
  late,
  today,
  week,
  later,
  someday,
  settled,
  paused,
  ended;

  String get label => switch (this) {
    ListGroup.late => texts.late,
    ListGroup.today => texts.today,
    ListGroup.week => billsWords.thisWeek,
    ListGroup.later => texts.later,
    ListGroup.someday => billsWords.someDay,
    ListGroup.settled => texts.paid,
    ListGroup.paused => billsWords.paused,
    ListGroup.ended => billsWords.ended,
  };
}

enum ListFilter {
  bills,
  buy(TodoKind.buy),
  collect(TodoKind.collect),
  pay(TodoKind.pay),
  other(TodoKind.other);

  final TodoKind? kind;
  const ListFilter([this.kind]);

  String get label => switch (this) {
    ListFilter.bills => billsWords.bills,
    ListFilter.buy => billsWords.toBuy,
    ListFilter.collect => billsWords.toCollect,
    ListFilter.pay => billsWords.toPay,
    ListFilter.other => billsWords.kindOther,
  };
}

/// A row of the one list.
sealed class Listed {
  const Listed();

  /// Of the bill or the thing to do.
  String get id;
}

class ListedBill extends Listed {
  final BillState bill;
  const ListedBill(this.bill);

  @override
  String get id => bill.bill.id;
}

class ListedThing extends Listed {
  final TodoState thing;
  const ListedThing(this.thing);

  @override
  String get id => thing.id;
}

/// A bill paid or skipped, under Done and paid.
class ListedPayment extends Listed {
  final BillState bill;
  final BillPayment payment;
  const ListedPayment(this.bill, this.payment);

  @override
  String get id => bill.bill.id;
}

/// Money that goes out and money that comes in.
typedef OutIn = ({double out, double come});

typedef ListTotals = ({
  double toPay,
  double toBuy,
  double toCollect,
  double overdue,

  /// How many bills and things [overdue] is made of.
  int late,
  double paidThisMonth,

  /// Bills paid and things finished this month.
  int done,
});

typedef AffordAll = ({double balance, double collect, double spend, double bills, double left, int noDay, int noAmount});

/// A month of what is coming; [from] is null for what is late.
typedef ComingMonth = ({DateTime? from, double bills, double buy, double collect, double pay});

typedef ComingSums = ({double bills, double buy, double collect, double pay});

typedef DayLine = ({Listed on, DateTime day, DayMark mark, double amount});

/// [counts] is false for what is not money of yours: it is in no total.
typedef MonthLine = ({String name, TodoKind? kind, DateTime day, DayMark mark, double amount, bool about, bool comes, bool counts});

/// The bills and the things to do of one account, together. Each keeps its own book and its own rules.
class BillsAndTodo {
  final BillsBook bills;
  final TodoBook todo;


  /// What a bill's category is called on the screen, for the search.
  final String Function(String code)? categoryName;

  const BillsAndTodo(this.bills, this.todo, {this.categoryName});

  DateTime get today => todo.today;
  DateTime get monthEnd => DateTime(today.year, today.month + 1, 0);
  (DateTime, DateTime) get _month => (DateTime(today.year, today.month), DateTime(today.year, today.month + 1));

  bool get isEmpty => bills.bills.isEmpty && todo.isEmpty;

  Listed? find(String? id) {
    if (id == null) return null;
    final bill = bills.bill(id);
    if (bill != null) return ListedBill(bill);
    final thing = todo.state(id);
    return thing == null ? null : ListedThing(thing);
  }

  static ListGroup groupOf(Listed row) => switch (row) {
    ListedThing(:final thing) => switch (thing.group) {
      TodoGroup.late => ListGroup.late,
      TodoGroup.today => ListGroup.today,
      TodoGroup.week => ListGroup.week,
      TodoGroup.later => ListGroup.later,
      TodoGroup.someday => ListGroup.someday,
    },
    ListedPayment() => ListGroup.settled,
    ListedBill(:final bill) =>
      bill.bill.ended
          ? ListGroup.ended
          : bill.bill.paused
          ? ListGroup.paused
          : switch (bill.daysLeft) {
              null => ListGroup.settled,
              < 0 => ListGroup.late,
              0 => ListGroup.today,
              < 7 => ListGroup.week,
              _ => ListGroup.later,
            },
  };

  static bool _payable(Listed row) => row is! ListedBill || row.bill.payable;

  bool _matches(BillState s, Iterable<String> words) {
    final category = s.bill.category.isEmpty ? '' : categoryName?.call(s.bill.category) ?? '';
    final text = '${s.bill.name} ${s.bill.note} $category'.toLowerCase();
    return words.every(text.contains);
  }

  /// To pay takes the bills with it: they are to be paid too. No bill names a person.
  Iterable<BillState> _billsFor(ListFilter? filter, String? personId, String search) {
    if (personId != null || !const {null, ListFilter.bills, ListFilter.pay}.contains(filter)) return const [];
    final words = search.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return bills.bills.where((b) => _matches(b, words));
  }

  List<TodoState> _thingsFor(ListFilter? filter, String? personId, String search, {bool closed = false}) =>
      filter == ListFilter.bills
      ? const []
      : todo.shown(kind: filter?.kind, personId: personId, search: search, closed: closed);

  /// What is open, by its day: on the same day what is important first, then the bills. The bills not due at all come last.
  List<Listed> open({ListFilter? filter, String? personId, String search = ''}) {
    final rows = <Listed>[
      for (final b in _billsFor(filter, personId, search)) ListedBill(b),
      for (final s in _thingsFor(filter, personId, search)) ListedThing(s),
    ];
    final far = DateTime(9999);
    DateTime day(Listed r) => switch (r) {
      ListedBill(:final bill) => bill.nextDue ?? far,
      ListedThing(:final thing) => thing.item.dueOn ?? far,
      ListedPayment(:final payment) => payment.occurredAt,
    };
    int rank(Listed r) => r is ListedThing ? (r.thing.item.important ? 0 : 2) : 1;
    final sorted = rows.indexed.toList()
      ..sort((a, b) {
        var c = groupOf(a.$2).index - groupOf(b.$2).index;
        if (c == 0) c = _payable(a.$2) && _payable(b.$2) ? day(a.$2).compareTo(day(b.$2)) : 0;
        if (c == 0) c = rank(a.$2) - rank(b.$2);
        return c != 0 ? c : a.$1 - b.$1;
      });
    return [
      for (final (_, r) in sorted)
        if (filter != ListFilter.pay || _payable(r)) r,
    ];
  }

  /// Finished and dropped things with the bills paid and skipped, the last one first.
  List<Listed> closed({ListFilter? filter, String? personId, String search = ''}) {
    final rows = <(DateTime, Listed)>[
      for (final b in _billsFor(filter, personId, search))
        for (final p in b.payments) (dayOf(p.occurredAt), ListedPayment(b, p)),
      for (final s in _thingsFor(filter, personId, search, closed: true)) (closedOn(ListedThing(s)), ListedThing(s)),
    ];
    final sorted = rows.indexed.toList()
      ..sort((a, b) {
        final c = b.$2.$1.compareTo(a.$2.$1);
        return c != 0 ? c : a.$1 - b.$1;
      });
    return [for (final (_, (_, r)) in sorted) r];
  }

  /// The day a row of [closed] is under.
  static DateTime closedOn(Listed row) => switch (row) {
    ListedPayment(:final payment) => dayOf(payment.occurredAt),
    ListedThing(:final thing) => thing.item.finishedOn ?? thing.item.droppedOn!,
    ListedBill(:final bill) => bill.today,
  };

  /// What the rows of a group still come to. Something that is not money of yours counts nothing, nor does a stopped bill.
  static OutIn owed(Iterable<Listed> rows) {
    var out = 0, come = 0;
    for (final r in rows) {
      switch (r) {
        case ListedBill(:final bill) when bill.payable:
          out += _cents(bill.overdueDays.isEmpty ? bill.expected : bill.overdueAmount);
        case ListedThing(:final thing) when thing.kind == TodoKind.collect:
          come += _cents(thing.left);
        case ListedThing(:final thing) when thing.kind != TodoKind.other:
          out += _cents(thing.left);
        case _:
      }
    }
    return (out: _money(out), come: _money(come));
  }

  /// Nothing is in two of them: what is late to be paid is overdue, and no longer in [ListTotals.toPay].
  ListTotals get totals {
    final sums = todo.totals;
    final behind = todo.open.where((s) => s.isLate && s.kind == TodoKind.pay);
    final late = TodoBook.sumsOf(behind).pay;
    final (from, to) = _month;
    var paid = _cents(bills.paidThisMonth);
    for (final s in todo.open.followedBy(todo.done)) {
      if (s.kind != TodoKind.buy && s.kind != TodoKind.pay) continue;
      for (final p in s.payments) {
        if (!p.day.isBefore(from) && p.day.isBefore(to)) paid += _cents(p.amount);
      }
    }
    return (
      toPay: _money(_cents(bills.dueThisMonth) + _cents(sums.pay) - _cents(late)),
      toBuy: sums.buy,
      toCollect: sums.collect,
      overdue: _money(_cents(bills.overdue) + _cents(late)),
      late: behind.length + bills.bills.where((b) => b.overdueDays.isNotEmpty).length,
      paidThisMonth: _money(paid),
      done:
          todo.finishedIn(_month).length +
          bills.bills.fold(0, (n, b) => n + b.paid.where((p) => !p.occurredAt.isBefore(from) && p.occurredAt.isBefore(to)).length),
    );
  }

  /// What a cash book with [balance] in it has left once everything up to [to] is collected, bought and paid, the bills too.
  AffordAll afford(double balance, DateTime to) {
    final things = todo.afford(balance, to);
    var due = 0, blank = 0;
    for (final b in bills.payable) {
      final days = b.unpaid(until: to).length;
      due += days * _cents(b.expected);
      if (days > 0 && b.expected < 0.005) blank++;
    }
    return (
      balance: balance,
      collect: things.collect,
      spend: things.spend,
      bills: _money(due),
      left: _money(_cents(things.left) - due),
      noDay: things.noDay,
      noAmount: blank,
    );
  }

  /// What is late, then this month and the [months] after it up to the last with anything in it.
  List<ComingMonth> comingUp({int months = 11}) {
    final last = DateTime(today.year, today.month + months + 1, 0);
    final things = {for (final m in todo.comingUp(months: months)) m.from: m};
    final due = <DateTime?, int>{};
    for (final b in bills.payable) {
      for (final d in b.unpaid(until: last)) {
        final month = d.isBefore(today) ? null : DateTime(d.year, d.month);
        due[month] = (due[month] ?? 0) + _cents(b.expected);
      }
    }
    ComingMonth row(DateTime? from) {
      final m = things[from];
      return (from: from, bills: _money(due[from] ?? 0), buy: m?.buy ?? 0, collect: m?.collect ?? 0, pay: m?.pay ?? 0);
    }

    bool any(ComingMonth m) => m.bills + m.buy + m.collect + m.pay > 0;
    final rows = [for (var i = 0; i <= months; i++) row(DateTime(today.year, today.month + i))];
    while (rows.isNotEmpty && !any(rows.last)) {
      rows.removeLast();
    }
    final late = row(null);
    return [if (any(late)) late, ...rows];
  }

  /// Those due after the months of [comingUp], and those with no day.
  ({ComingSums after, ComingSums noDay}) beyond({int months = 11}) {
    final last = DateTime(today.year, today.month + months + 1, 0);
    final (:after, :noDay) = todo.beyond(months: months);
    final due = bills.payable.where((b) => b.nextDue!.isAfter(last)).fold(0, (s, b) => s + _cents(b.expected));
    return (
      after: (bills: _money(due), buy: after.buy, collect: after.collect, pay: after.pay),
      noDay: (bills: 0, buy: noDay.buy, collect: noDay.collect, pay: noDay.pay),
    );
  }

  /// Every day from [from] to [to] on which something falls, was paid or was finished.
  List<DayLine> marks(DateTime from, DateTime to) => [
    for (final (b, day, mark, amount) in bills.marks(from, to)) (on: ListedBill(b), day: day, mark: mark, amount: amount),
    for (final s in todo.open)
      for (final (i, day) in s.daysTo(to).indexed)
        if (!day.isBefore(from))
          (
            on: ListedThing(s),
            day: day,
            mark: day.isBefore(today) ? DayMark.overdue : DayMark.due,
            amount: i == 0 ? s.left : s.planned ?? 0,
          ),
    for (final s in todo.finishedIn((from, dayAfter(to, 1))))
      (on: ListedThing(s), day: s.item.finishedOn!, mark: DayMark.paid, amount: s.paid),
  ]..sort((a, b) => a.day.compareTo(b.day));

  /// What [lines] take out and bring in. What was skipped, or is not money of yours, counts nothing.
  static OutIn flow(Iterable<DayLine> lines) {
    var out = 0, come = 0;
    for (final l in lines) {
      final kind = switch (l.on) { ListedThing(:final thing) => thing.kind, _ => TodoKind.pay };
      if (l.mark == DayMark.skipped || kind == TodoKind.other) continue;
      kind == TodoKind.collect ? come += _cents(l.amount) : out += _cents(l.amount);
    }
    return (out: _money(out), come: _money(come));
  }

  /// For the report of the month: what is late, what falls due until its end, and what was paid, collected or finished in it.
  List<MonthLine> get monthLines {
    final (from, to) = _month;
    bool inside(DateTime d) => !d.isBefore(from) && d.isBefore(to);
    MonthLine thing(TodoState s, DateTime day, DayMark mark, double amount) => (
      name: s.item.title,
      kind: s.kind,
      day: day,
      mark: mark,
      amount: amount,
      about: false,
      comes: s.kind == TodoKind.collect,
      counts: s.kind != TodoKind.other,
    );
    return [
      for (final l in bills.monthLines)
        (
          name: l.bill.bill.name,
          kind: null,
          day: l.day,
          mark: switch (l.kind) {
            BillLineKind.overdue => DayMark.overdue,
            BillLineKind.due => DayMark.due,
            BillLineKind.paid => DayMark.paid,
          },
          amount: l.amount,
          about: l.bill.bill.varies && l.kind != BillLineKind.paid,
          comes: false,
          counts: true,
        ),
      for (final s in todo.open)
        for (final (i, day) in s.daysTo(monthEnd).indexed)
          thing(s, day, day.isBefore(today) ? DayMark.overdue : DayMark.due, i == 0 ? s.left : s.planned ?? 0),
      for (final s in todo.open.followedBy(todo.done))
        for (final p in s.payments)
          if (inside(p.day)) thing(s, p.day, DayMark.paid, p.amount),
      // Finished with nothing paid this month: it is there, with no money.
      for (final s in todo.finishedIn(_month))
        if (!s.payments.any((p) => inside(p.day))) thing(s, s.item.finishedOn!, DayMark.paid, 0),
    ]..sort((a, b) => a.day.compareTo(b.day));
  }
}
