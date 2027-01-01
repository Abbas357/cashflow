import 'dart:math' as math;

import '../core/utils/days.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../data/repositories/ledger_repository.dart';
import '../data/repositories/todo_repository.dart';
import '../l10n/bills_texts.dart';
import '../l10n/shared_texts.dart';
import '../services/notifier.dart' show thingAddress;
import '../services/reminders.dart';

int _cents(num v) => (v * 100).round();

double _money(int cents) => cents / 100;

double _sum(Iterable<double> values) => _money(values.fold(0, (s, v) => s + _cents(v)));

enum TodoGroup {
  late,
  today,
  week,
  later,
  someday;

  String get label => switch (this) {
    TodoGroup.late => texts.late,
    TodoGroup.today => texts.today,
    TodoGroup.week => billsWords.thisWeek,
    TodoGroup.later => texts.later,
    TodoGroup.someday => billsWords.someDay,
  };
}

class TodoState {
  final TodoItem item;

  /// Null when none was given, or while they have not reached this device yet.
  final Person? person;
  final List<TodoStep> steps;

  /// Oldest first.
  final List<TodoPayment> payments;
  final DateTime today;

  const TodoState(this.item, this.person, this.steps, this.payments, this.today);

  String get id => item.id;
  TodoKind get kind => item.kind;
  bool get isOpen => item.isOpen;
  bool get finished => item.finishedOn != null;
  bool get dropped => !finished && item.droppedOn != null;

  double? get planned => todoPlanned(item, steps);
  double get paid => _sum(payments.map((p) => p.amount));

  /// Still to be bought, collected or paid.
  double get left => isOpen ? _money(math.max(0, _cents(planned ?? 0) - _cents(paid))) : 0;

  /// What it really was against the plan, once finished; null when there was no plan.
  double? get over => finished && planned != null ? _money(_cents(paid) - _cents(planned!)) : null;

  int get stepsDone => steps.where((s) => s.done).length;

  /// Below zero when late, null with no day.
  int? get days => item.dueOn == null ? null : daysBetween(today, item.dueOn!);

  TodoGroup get group => switch (days) {
    null => TodoGroup.someday,
    < 0 => TodoGroup.late,
    0 => TodoGroup.today,
    < 7 => TodoGroup.week,
    _ => TodoGroup.later,
  };

  bool get isLate => isOpen && group == TodoGroup.late;

  /// "Buy school shoes": the title with what it is in front, unless it already says so.
  String get phrase {
    final title = item.title.trim();
    return kind == TodoKind.other || title.toLowerCase().startsWith('${kind.label.toLowerCase()} ') ? title
        : switch (kind) {
            TodoKind.buy => billsWords.phraseBuy(title),
            TodoKind.collect => billsWords.phraseCollect(title),
            TodoKind.pay => billsWords.phrasePay(title),
            TodoKind.other => title,
          };
  }

  /// The day each time it comes until [to]: this one, then the repeats after it.
  Iterable<DateTime> daysTo(DateTime to) sync* {
    final due = item.dueOn;
    if (!isOpen || due == null || due.isAfter(to)) return;
    yield due;
    if (item.repeats == TodoRepeat.never) return;
    var day = [due, item.repeatOn ?? due, today].reduce((a, b) => b.isAfter(a) ? b : a);
    while (true) {
      day = nextTodoDay(item.repeatFrom ?? due, item.repeats, day);
      if (day.isAfter(to)) return;
      yield day;
    }
  }

  /// The same with its amount: what is left of this one, then all of each one after it.
  Iterable<(DateTime, double)> amountsTo(DateTime to) sync* {
    final full = planned;
    for (final (i, day) in daysTo(to).indexed) {
      if (i > 0 && full == null) return;
      yield (day, i == 0 ? left : full!);
    }
  }
}

typedef TodoSums = ({double buy, double collect, double pay});

typedef Afford = ({double balance, double collect, double spend, double left, int noDay});

/// A month of what is coming; [from] is null for what is late.
typedef TodoMonth = ({DateTime? from, double buy, double collect, double pay});

class TodoBook {
  /// In the order they are due; those with no day last.
  final List<TodoState> open;

  /// Finished and dropped, the last one first.
  final List<TodoState> done;
  final List<Person> people;
  final DateTime today;

  const TodoBook(this.open, this.done, this.people, this.today);

  static final empty = TodoBook(const [], const [], const [], dayOf(DateTime.now()));

  factory TodoBook.of(TodoRows rows, List<Person> people, {DateTime? now}) {
    final today = dayOf(now ?? DateTime.now());
    final byId = {for (final p in people) p.id: p};
    final steps = <String, List<TodoStep>>{};
    for (final s in rows.steps) {
      (steps[s.itemId] ??= []).add(s);
    }
    final payments = <String, List<TodoPayment>>{};
    for (final p in rows.payments) {
      (payments[p.itemId] ??= []).add(p);
    }
    final all = [
      for (final i in rows.items) TodoState(i, byId[i.personId], steps[i.id] ?? const [], payments[i.id] ?? const [], today),
    ];
    final far = DateTime(9999);
    DateTime closed(TodoState s) => s.item.finishedOn ?? s.item.droppedOn!;
    return TodoBook(
      [for (final s in all) if (s.isOpen) s]..sort((a, b) {
        var c = (a.item.dueOn ?? far).compareTo(b.item.dueOn ?? far);
        if (c == 0) c = (b.item.important ? 1 : 0) - (a.item.important ? 1 : 0);
        if (c == 0) c = (a.item.dueTime ?? 1440).compareTo(b.item.dueTime ?? 1440);
        return c != 0 ? c : a.item.createdAt.compareTo(b.item.createdAt);
      }),
      [for (final s in all) if (!s.isOpen) s]..sort((a, b) {
        final c = closed(b).compareTo(closed(a));
        return c != 0 ? c : b.item.updatedAt.compareTo(a.item.updatedAt);
      }),
      people,
      today,
    );
  }

  bool get isEmpty => open.isEmpty && done.isEmpty;

  TodoState? state(String id) => open.followedBy(done).where((s) => s.id == id).firstOrNull;

  /// The people named in something here, in the order of their names.
  List<Person> get named {
    final ids = {for (final s in open.followedBy(done)) s.item.personId};
    return [for (final p in people) if (ids.contains(p.id)) p];
  }

  static TodoSums sumsOf(Iterable<TodoState> states) {
    double of(TodoKind k) => _sum([for (final s in states) if (s.kind == k) s.left]);
    return (buy: of(TodoKind.buy), collect: of(TodoKind.collect), pay: of(TodoKind.pay));
  }

  TodoSums get totals => sumsOf(open);

  List<TodoState> shown({TodoKind? kind, String? personId, String search = '', bool closed = false}) {
    final words = search.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return [
      for (final s in closed ? done : open)
        if ((kind == null || s.kind == kind) && (personId == null || s.item.personId == personId))
          if ([s.phrase, s.item.note, s.person?.name ?? '', for (final x in s.steps) x.title].join(' ').toLowerCase() case final text
              when words.every(text.contains))
            s,
    ];
  }

  /// What a cash book with [balance] in it has left once everything up to [to] is collected, bought and paid.
  Afford afford(double balance, DateTime to) {
    var collect = 0, spend = 0;
    for (final s in open) {
      if (s.kind == TodoKind.other) continue;
      for (final (_, amount) in s.amountsTo(to)) {
        if (s.kind == TodoKind.collect) {
          collect += _cents(amount);
        } else {
          spend += _cents(amount);
        }
      }
    }
    return (
      balance: balance,
      collect: _money(collect),
      spend: _money(spend),
      left: _money(_cents(balance) + collect - spend),
      noDay: open.where((s) => s.item.dueOn == null && s.kind != TodoKind.other && s.left > 0).length,
    );
  }

  /// What is late, then this month and the [months] after it up to the last with anything in it.
  List<TodoMonth> comingUp({int months = 11}) {
    final last = DateTime(today.year, today.month + months + 1, 0);
    final sums = <DateTime?, Map<TodoKind, int>>{};
    for (final s in open) {
      for (final (day, amount) in s.amountsTo(last)) {
        final month = day.isBefore(today) ? null : DateTime(day.year, day.month);
        (sums[month] ??= {}).update(s.kind, (v) => v + _cents(amount), ifAbsent: () => _cents(amount));
      }
    }
    TodoMonth row(DateTime? from) {
      double of(TodoKind k) => _money(sums[from]?[k] ?? 0);
      return (from: from, buy: of(TodoKind.buy), collect: of(TodoKind.collect), pay: of(TodoKind.pay));
    }

    bool any(TodoMonth m) => m.buy + m.collect + m.pay > 0;
    final rows = [for (var i = 0; i <= months; i++) row(DateTime(today.year, today.month + i))];
    while (rows.isNotEmpty && !any(rows.last)) {
      rows.removeLast();
    }
    final late = row(null);
    return [if (any(late)) late, ...rows];
  }

  /// Those due after the months of [comingUp], and those with no day.
  ({TodoSums after, TodoSums noDay}) beyond({int months = 11}) {
    final last = DateTime(today.year, today.month + months + 1, 0);
    return (
      after: sumsOf(open.where((s) => s.item.dueOn?.isAfter(last) ?? false)),
      noDay: sumsOf(open.where((s) => s.item.dueOn == null)),
    );
  }

  /// Finished from [from] up to but not on [to].
  List<TodoState> finishedIn((DateTime, DateTime)? period) => [
    for (final s in done)
      if (s.item.finishedOn case final day? when period == null || (!day.isBefore(period.$1) && day.isBefore(period.$2))) s,
  ];
}

String todoTime(int minutes) => Fmt.time(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));

/// "Buy school shoes, 4,500", with who when the title does not name them.
String todoLine(TodoState s, {double? amount}) {
  final name = s.person?.name.trim() ?? '';
  final what = s.phrase;
  final line = name.isEmpty || s.item.title.toLowerCase().contains(name.toLowerCase())
      ? what
      : switch (s.kind) {
          TodoKind.collect => billsWords.lineFrom(what, name),
          TodoKind.pay => billsWords.lineTo(what, name),
          _ => billsWords.lineWith(what, name),
        };
  final money = amount ?? s.left;
  return money > 0 ? billsWords.lineAmount(line, Fmt.money(money)) : line;
}

String todoSay(TodoState s, int days) {
  final time = s.item.dueTime;
  final when = switch (days) {
    < 0 => billsWords.sayLate(-days),
    0 => time == null ? texts.today : billsWords.sayTodayAt(todoTime(time)),
    1 => time == null ? texts.tomorrow : billsWords.sayTomorrowAt(todoTime(time)),
    _ => texts.inDays(days),
  };
  return texts.labelled(when, todoLine(s));
}

/// To the person of a Collect.
String todoAskText(TodoState s) {
  final first = (s.person?.name ?? '').trim().split(RegExp(r'\s+')).first;
  final what = s.left > 0 ? billsWords.askWhat(Fmt.money(s.left), s.item.title) : billsWords.askThing(s.item.title);
  final line = switch (s.days) {
    null => billsWords.askNoDay(what),
    < 0 => billsWords.askWas(what, Fmt.day(s.item.dueOn!)),
    0 => billsWords.askToday(what),
    1 => billsWords.askTomorrow(what),
    _ => billsWords.askOn(what, Fmt.day(s.item.dueOn!)),
  };
  return first.isEmpty ? billsWords.askHello(line) : billsWords.askHelloName(first, line);
}

/// Those with no time ring at nine.
const todoMorning = 9 * 60;

List<DueItem> todoDueOf(TodoBook book, String accountId, String account, {bool forToday = false}) => [
  for (final s in book.open)
    if (s.item.dueOn case final due? when forToday || s.item.remind)
      DueItem(
        // With its day and time: one put off to this evening is told again.
        key: 'todo:${s.id}:${dayCode(due)}:${s.item.dueTime ?? ''}',
        due: due,
        title: account,
        account: accountId,
        say: (days) => todoSay(s, days),
        before: s.item.remindBefore,
        at: s.item.dueTime ?? todoMorning,
        address: thingAddress(accountId, s.id),
        // Other is in no total.
        amount: s.item.kind == TodoKind.other || s.left < 0.005 ? null : s.left,
        collect: s.item.kind == TodoKind.collect,
      ),
];

Future<List<DueItem>> todoDue(LedgerRepository ledger, {bool forToday = false}) async {
  await billsTexts.follow();
  final repo = TodoRepository(ledger);
  return [
    for (final a in await ledger.accounts())
      if (a.type == AccountType.bills && (forToday || a.canEdit))
        ...todoDueOf(TodoBook.of(await repo.read(a.id), await ledger.people(accountId: a.id)), a.id, a.name, forToday: forToday),
  ];
}

/// How long a finished one is remembered as told.
const _toldDays = 30;

/// What someone else finished since [told], and what is told now. An account seen for the first time is only noted.
(Set<String>, List<TodoState>) finishedByOthers(String accountId, TodoBook book, Set<String> told, {required String me}) {
  final recent = [for (final s in book.done) if (s.finished && daysBetween(s.item.finishedOn!, book.today) <= _toldDays) s];
  return (
    {accountId, for (final s in recent) s.id},
    [
      if (told.contains(accountId))
        for (final s in recent)
          if (s.item.finishedBy != me && !told.contains(s.id)) s,
    ],
  );
}

/// "Sara finished: Buy school shoes, 4,500".
String finishedText(String who, List<TodoState> states) {
  if (states.length == 1) return billsWords.doneOne(who, todoLine(states.single, amount: states.single.paid));
  final n = states.length, names = [for (final s in states.take(3)) s.phrase].join(texts.comma);
  return n > 3 ? billsWords.doneMore(n, who, names) : billsWords.doneMany(n, who, names);
}
