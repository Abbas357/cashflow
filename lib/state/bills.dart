import 'dart:math' as math;

import '../core/utils/days.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../data/repositories/bills_repository.dart';
import '../data/repositories/ledger_repository.dart';
import '../services/reminders.dart';
import 'debts.dart' show dueIn;

export '../core/utils/days.dart';
export 'debts.dart' show dueIn;

/// The most due days looked at for one bill: a weekly bill for 40 years.
const _most = 2100;

/// Money worked out by division, to the cent.
double _cents(double v) => (v * 100).round() / 100;

DateTime _inMonth(int year, int month, int day) {
  final first = DateTime(year, month);
  final last = DateTime(first.year, first.month + 1, 0).day;
  return DateTime(first.year, first.month, math.min(day, last));
}

/// The [k]th due day of [bill]'s schedule; 0 is its start. Counted from
/// the start each time, never from the day before, so a bill due on the
/// 31st is back on the 31st after a shorter month.
DateTime dueAt(Bill bill, int k) {
  final s = dayOf(bill.startsOn);
  if (k == 0) return s;
  return switch (bill.every) {
    BillEvery.weekly => dayAfter(s, 7 * k),
    BillEvery.monthly => _inMonth(s.year, s.month + k * bill.everyN, bill.dueDay),
    BillEvery.yearly => _inMonth(s.year + k, s.month, bill.dueDay),
    BillEvery.once => s,
  };
}

/// How many times a year [bill] comes due. A bill that comes once is no
/// repeating cost.
double timesAYear(Bill bill) => switch (bill.every) {
  BillEvery.weekly => 52,
  BillEvery.monthly => 12 / bill.everyN,
  BillEvery.yearly => 1,
  BillEvery.once => 0,
};

enum BillStatus { overdue, dueToday, due, paid, paused, ended }

/// How a due day shows in the month view.
enum DayMark { paid, skipped, overdue, due }

/// One bill with its payments, and everything worked out from them.
class BillState {
  final Bill bill;

  /// Payments and skips by the due day they settle, oldest first.
  final List<BillPayment> payments;

  /// The start of today, when this was worked out.
  final DateTime today;

  /// The first due day neither paid nor skipped; null once a bill that
  /// comes once is settled.
  final DateTime? nextDue;
  final int _next;
  final Set<String> _settled;

  const BillState._(this.bill, this.payments, this.today, this.nextDue, this._next, this._settled);

  factory BillState.of(Bill bill, List<BillPayment> payments, {DateTime? now}) {
    final settled = {for (final p in payments) dayCode(p.period)};
    DateTime? next;
    var k = 0;
    for (; k < _most; k++) {
      final d = dueAt(bill, k);
      if (!settled.contains(dayCode(d))) {
        next = d;
        break;
      }
      if (bill.every == BillEvery.once) break;
    }
    return BillState._(bill, payments, dayOf(now ?? DateTime.now()), next, k, settled);
  }

  bool isSettled(DateTime day) => _settled.contains(dayCode(day));

  /// Can be marked paid or skipped now.
  bool get payable => bill.active && nextDue != null;

  /// Days from today to [nextDue]: 0 on the day, negative when late.
  int? get daysLeft => nextDue == null ? null : daysBetween(today, nextDue!);

  Iterable<BillPayment> get paid => payments.where((p) => !p.skipped);

  BillPayment? get lastPaid => paid.lastOrNull;

  /// The last due day paid or skipped, of any schedule the bill had.
  DateTime? get lastSettled =>
      payments.isEmpty ? null : payments.map((p) => p.period).reduce((a, b) => a.isAfter(b) ? a : b);

  /// What the next payment should be: the amount, or for a bill that
  /// varies the average of its last three payments.
  double get expected {
    if (!bill.varies) return bill.amount;
    final last = paid.toList().reversed.take(3).toList();
    if (last.isEmpty) return bill.amount;
    return _cents(last.fold(0.0, (s, p) => s + p.amount) / last.length);
  }

  /// What it costs a year and a month, counted by how often it repeats.
  /// Nothing while paused or ended.
  double get perYear => bill.active ? expected * timesAYear(bill) : 0;
  double get perMonth => _cents(perYear / 12);

  /// Paid in all, over its whole history.
  double get paidTotal => paid.fold(0, (s, p) => s + p.amount);

  /// Due days not paid or skipped, from [nextDue] up to [until].
  List<DateTime> unpaid({required DateTime until}) {
    if (!payable) return const [];
    final out = <DateTime>[];
    for (var k = _next; k < _next + _most; k++) {
      final d = dueAt(bill, k);
      if (d.isAfter(until)) break;
      if (!isSettled(d)) out.add(d);
      if (bill.every == BillEvery.once) break;
    }
    return out;
  }

  /// Due days already passed and still unpaid.
  List<DateTime> get overdueDays => unpaid(until: dayAfter(today, -1));

  double get overdueAmount => overdueDays.length * expected;

  /// The due day before [nextDue] was paid, not skipped.
  bool get _paidUp {
    if (_next == 0) return false;
    final before = dayCode(dueAt(bill, _next - 1));
    return paid.any((p) => dayCode(p.period) == before);
  }

  /// A paid bill shows Paid until its reminder comes near.
  int get _soon => math.max(bill.remindDays, 3);

  BillStatus get status {
    if (bill.ended) return BillStatus.ended;
    if (bill.paused) return BillStatus.paused;
    final days = daysLeft;
    if (days == null) return BillStatus.paid;
    if (days < 0) return BillStatus.overdue;
    if (days == 0) return BillStatus.dueToday;
    if (_paidUp && days > _soon) return BillStatus.paid;
    return BillStatus.due;
  }

  /// "Overdue by 3 days", "Due today", "Due in 5 days", "Paid".
  String get statusLabel => switch (status) {
    BillStatus.overdue || BillStatus.dueToday || BillStatus.due => dueIn(daysLeft!),
    BillStatus.paid => 'Paid',
    BillStatus.paused => 'Paused',
    BillStatus.ended => 'Ended',
  };

  /// Every due day from [from] to [to] with how it stands and the amount:
  /// paid or skipped from the history, and the unpaid ones still to come
  /// or late, at what is expected.
  List<(DateTime, DayMark, double)> marks(DateTime from, DateTime to) {
    final out = <(DateTime, DayMark, double)>[
      for (final p in payments)
        if (!p.period.isBefore(from) && !p.period.isAfter(to))
          (p.period, p.skipped ? DayMark.skipped : DayMark.paid, p.amount),
    ];
    for (final d in unpaid(until: to)) {
      if (!d.isBefore(from)) out.add((d, d.isBefore(today) ? DayMark.overdue : DayMark.due, expected));
    }
    return out;
  }

  /// Paid between [from] and before [to], by the day of paying.
  double paidIn(DateTime from, DateTime to) =>
      paid.where((p) => !p.occurredAt.isBefore(from) && p.occurredAt.isBefore(to)).fold(0, (s, p) => s + p.amount);

  /// The bill running again from today, after a pause or once ended, and
  /// the due days to record as skipped: the ones while it was stopped are
  /// not owed. Due days left unpaid before it stopped stay owed, so then
  /// the schedule keeps its start and the stopped ones are skipped;
  /// otherwise it simply starts again from the first due day from today.
  (Bill, List<DateTime>) restarted() {
    final b = bill.copyWith(resume: true, reopen: true);
    if (bill.every == BillEvery.once) return (b, const []);
    final stops = [?bill.pausedOn, ?bill.endedOn]..sort();
    final stop = stops.isEmpty ? today : dayOf(stops.first);
    final owed = nextDue != null && nextDue!.isBefore(stop);
    final skip = <DateTime>[];
    for (var k = _next; k < _next + _most; k++) {
      final d = dueAt(bill, k);
      if (isSettled(d)) continue;
      if (!d.isBefore(today)) return (owed ? b : b.copyWith(startsOn: d), skip);
      if (owed && !d.isBefore(stop)) skip.add(d);
    }
    return (b, skip);
  }

  /// [bill] with a new rule from [from] on, keeping every payment as it
  /// was. With nothing changed the schedule stays as it is. The day of
  /// the month counts only for bills by the month or year.
  Bill rescheduled({required BillEvery every, required int everyN, required DateTime from, required int dueDay}) {
    final n = every == BillEvery.monthly ? everyN : 1;
    final byDay = every == BillEvery.monthly || every == BillEvery.yearly;
    final same =
        every == bill.every &&
        n == bill.everyN &&
        (!byDay || dueDay == bill.dueDay) &&
        (nextDue ?? bill.startsOn).isAtSameMomentAs(dayOf(from));
    if (same) return bill;
    return bill.copyWith(every: every, everyN: n, startsOn: dayOf(from), dueDay: byDay ? dueDay : dayOf(from).day);
  }
}

/// A whole Bills and Subscriptions account: its bills and the totals.
class BillsBook {
  /// Bills that come due, soonest first, then the ones settled, paused
  /// and ended.
  final List<BillState> bills;
  final DateTime today;

  const BillsBook(this.bills, this.today);

  static final empty = BillsBook(const [], DateTime(2000));

  Iterable<BillState> get current => bills.where((b) => b.bill.active);
  Iterable<BillState> get paused => bills.where((b) => b.bill.paused && !b.bill.ended);
  Iterable<BillState> get ended => bills.where((b) => b.bill.ended);
  Iterable<BillState> get payable => bills.where((b) => b.payable);

  BillState? bill(String id) => bills.where((b) => b.bill.id == id).firstOrNull;

  DateTime get _monthStart => DateTime(today.year, today.month);
  DateTime get _monthEnd => DateTime(today.year, today.month + 1, 0);

  /// Owed on due days already passed.
  double get overdue => bills.fold(0, (s, b) => s + b.overdueAmount);

  /// Still to pay from today to the end of the month.
  double get dueThisMonth =>
      bills.fold(0, (s, b) => s + b.unpaid(until: _monthEnd).where((d) => !d.isBefore(today)).length * b.expected);

  /// Paid since the start of the month, by the day of paying.
  double get paidThisMonth => bills.fold(0, (s, b) => s + b.paidIn(_monthStart, DateTime(today.year, today.month + 1)));

  double get perYear => bills.fold(0, (s, b) => s + b.perYear);
  double get perMonth => _cents(perYear / 12);

  /// What bills cost a month, by category, the largest first.
  List<(String, double)> get perMonthByCategory {
    final out = <String, double>{};
    for (final b in bills) {
      if (b.perMonth > 0) out[b.bill.category] = (out[b.bill.category] ?? 0) + b.perMonth;
    }
    return [for (final e in out.entries) (e.key, e.value)]..sort((a, b) => b.$2.compareTo(a.$2));
  }

  /// Every due day of every bill from [from] to [to].
  List<(BillState, DateTime, DayMark, double)> marks(DateTime from, DateTime to) => [
    for (final b in bills)
      for (final (day, mark, amount) in b.marks(from, to)) (b, day, mark, amount),
  ]..sort((a, b) => a.$2.compareTo(b.$2));

  static BillsBook of(List<Bill> bills, List<BillPayment> payments, {DateTime? now}) {
    final byBill = <(String, String), List<BillPayment>>{};
    for (final p in payments) {
      (byBill[(p.accountId, p.billId)] ??= []).add(p);
    }
    final all = [for (final b in bills) BillState.of(b, byBill[(b.accountId, b.id)] ?? const [], now: now)];
    int byName(BillState a, BillState b) => a.bill.name.toLowerCase().compareTo(b.bill.name.toLowerCase());
    final due = all.where((b) => b.payable).toList()
      ..sort((a, b) {
        final c = a.nextDue!.compareTo(b.nextDue!);
        return c != 0 ? c : byName(a, b);
      });
    final settled = all.where((b) => b.bill.active && !b.payable).toList()..sort(byName);
    final paused = all.where((b) => b.bill.paused && !b.bill.ended).toList()..sort(byName);
    final ended = all.where((b) => b.bill.ended).toList()..sort((a, b) => b.bill.endedOn!.compareTo(a.bill.endedOn!));
    return BillsBook([...due, ...settled, ...paused, ...ended], dayOf(now ?? DateTime.now()));
  }
}

/// "Rs 2,500", "about Rs 4,300", or nothing for a bill that varies and has
/// no amount yet.
String billAmountText(BillState s) {
  final v = s.expected;
  if (!s.bill.varies) return Fmt.money(v);
  return v < 0.005 ? '' : 'about ${Fmt.money(v)}';
}

/// "Due in 3 days: Internet, Rs 2,500".
String billReminderText(BillState s, int days) {
  final amount = billAmountText(s);
  return '${dueIn(days)}: ${s.bill.name}${amount.isEmpty ? '' : ', $amount'}';
}

/// The next unpaid due day of every bill running, in the Bills and
/// Subscriptions accounts this person can write to: their [DueSource].
Future<List<DueItem>> billsDue(LedgerRepository repo) async {
  final accounts = {
    for (final a in await repo.accounts())
      if (a.type == AccountType.bills && a.canEdit) a.id: a.name,
  };
  if (accounts.isEmpty) return const [];
  final bills = BillsRepository(repo);
  final mine = [
    for (final b in await bills.bills())
      if (accounts.containsKey(b.accountId) && b.active) b,
  ];
  if (mine.isEmpty) return const [];
  final book = BillsBook.of(mine, await bills.payments());
  return [
    for (final s in book.payable)
      DueItem(
        key: 'bill:${s.bill.id}:${dayCode(s.nextDue!)}',
        due: s.nextDue!,
        title: accounts[s.bill.accountId]!,
        say: (days) => billReminderText(s, days),
        before: s.bill.remindDays,
      ),
  ];
}
