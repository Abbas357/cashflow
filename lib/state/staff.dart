import 'dart:math' as math;

import 'package:intl/intl.dart';

import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../data/repositories/ledger_repository.dart';
import '../data/repositories/staff_repository.dart';
import '../services/receipt_pdf.dart';
import '../services/reminders.dart';
import 'dues.dart';

export 'dues.dart';

int _cents(num v) => (v * 100).round();

double _sum(Iterable<int> cents) => cents.fold(0, (s, c) => s + c) / 100;

int daysInMonth(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

/// The most months an advance is spread over: 50 years.
const _mostMonths = 600;

/// One part of an advance taken off one month's pay.
class AdvanceTake {
  final StaffAdjustment advance;
  final DateTime month;
  final double amount;

  /// Counted from 1, of [parts].
  final int part;
  final int parts;

  const AdvanceTake(this.advance, this.month, this.amount, this.part, this.parts);
}

/// The months [a] is taken off and how much in each, in cents: from its
/// month (kept within [first] and [last]) [StaffAdjustment.perMonth] at a
/// time, or all at once. The last month someone works takes whatever is
/// still owed.
List<(DateTime, int)> advanceTakes(StaffAdjustment a, DateTime first, DateTime? last) {
  var m = monthOf(a.month);
  if (m.isBefore(first)) m = first;
  if (last != null && m.isAfter(last)) m = last;
  var left = _cents(a.amount);
  final each = a.perMonth == null ? left : math.max(1, _cents(a.perMonth!));
  final out = <(DateTime, int)>[];
  while (left > 0) {
    final end = (last != null && !m.isBefore(last)) || out.length >= _mostMonths - 1;
    final take = end ? left : math.min(each, left);
    out.add((m, take));
    left -= take;
    m = monthAfter(m, 1);
  }
  return out;
}

/// One month of one employee's pay: what the month earns, what comes off
/// it, what was carried in from the month before, and what was paid.
class StaffMonth {
  /// Its first day.
  final DateTime month;

  /// The month's salary, or the day's rate for daily wages.
  final double rate;
  final bool daily;

  /// Days paid for: days worked for daily wages, else the days employed.
  final double days;

  /// Employed every day of a month on a monthly salary.
  final bool whole;
  final double base;
  final List<StaffAdjustment> bonuses;
  final List<StaffAdjustment> deductions;

  /// With what each cuts.
  final List<(StaffAdjustment, double)> absences;

  /// Days worked, for daily wages.
  final List<StaffAdjustment> worked;
  final List<AdvanceTake> advances;

  /// Left from the month before: below zero when more was paid or advanced
  /// than earned.
  final double carried;
  final List<StaffPayment> payments;
  final DateTime payDay;

  const StaffMonth({
    required this.month,
    required this.rate,
    required this.daily,
    required this.days,
    required this.whole,
    required this.base,
    required this.bonuses,
    required this.deductions,
    required this.absences,
    required this.worked,
    required this.advances,
    required this.carried,
    required this.payments,
    required this.payDay,
  });

  int get daysInIt => daysInMonth(month);

  double get bonus => _sum(bonuses.map((a) => _cents(a.amount)));
  double get deduction => _sum(deductions.map((a) => _cents(a.amount)));
  double get absent => _sum(absences.map((a) => _cents(a.$2)));
  double get advance => _sum(advances.map((a) => _cents(a.amount)));
  double get absentDays => absences.fold(0, (s, a) => s + a.$1.days);

  /// What the month itself comes to: its pay and bonuses less what is
  /// taken off.
  double get earned =>
      (_cents(base) + _cents(bonus) - _cents(deduction) - _cents(absent) - _cents(advance)) / 100;

  /// Payable for the month, with what was carried in.
  double get due => (_cents(carried) + _cents(earned)) / 100;

  double get paid => _sum(payments.map((p) => _cents(p.amount)));

  /// Still owed once paid: carried into the next month. Below zero, the
  /// employee owes it.
  double get left => (_cents(due) - _cents(paid)) / 100;

  bool get hasChanges => bonuses.isNotEmpty || deductions.isNotEmpty || absences.isNotEmpty || advances.isNotEmpty;

  /// The day of the last payment.
  DateTime? get paidOn => payments.isEmpty ? null : payments.map((p) => p.occurredAt).reduce((a, b) => a.isAfter(b) ? a : b);
}

/// One employee, with their pay month by month.
class StaffState {
  final StaffMember member;

  /// Null while the person has not reached this device yet.
  final Person? person;

  /// Oldest month first.
  final List<StaffChange> changes;
  final List<StaffAdjustment> adjustments;
  final List<StaffPayment> payments;
  final StaffSettings settings;
  final DateTime today;

  /// The salary or rate month by month, from the start to the month they left.
  final DuePlan plan;

  /// From the month they joined to this month, or to a later month with
  /// something in it, ending with the month they left.
  final List<StaffMonth> months;

  const StaffState._(
    this.member,
    this.person,
    this.changes,
    this.adjustments,
    this.payments,
    this.settings,
    this.today,
    this.plan,
    this.months,
  );

  factory StaffState.of(
    StaffMember m,
    Person? person, {
    List<StaffChange> changes = const [],
    List<StaffAdjustment> adjustments = const [],
    List<StaffPayment> payments = const [],
    StaffSettings? settings,
    DateTime? now,
  }) {
    final today = dayOf(now ?? DateTime.now());
    final own = [...changes]..sort((a, b) {
      final c = a.fromMonth.compareTo(b.fromMonth);
      return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
    });
    final plan = DuePlan(
      start: m.payStart,
      end: m.leftOn,
      dueDay: 1,
      amount: m.salary,
      changes: [for (final c in own) (c.fromMonth, c.salary)],
    );
    final set = settings ?? StaffSettings(accountId: m.accountId);
    var through = monthOf(today);
    for (final x in [for (final a in adjustments) a.month, for (final p in payments) p.month]) {
      if (monthOf(x).isAfter(through)) through = monthOf(x);
    }
    final months = _chain(m, plan, adjustments, payments, set, through);
    return StaffState._(m, person, own, adjustments, payments, set, today, plan, months);
  }

  static List<StaffMonth> _chain(
    StaffMember m,
    DuePlan plan,
    List<StaffAdjustment> adjustments,
    List<StaffPayment> payments,
    StaffSettings settings,
    DateTime through,
  ) {
    final first = plan.firstMonth, last = plan.lastMonth;
    DateTime within(DateTime x) {
      final mo = monthOf(x);
      if (mo.isBefore(first)) return first;
      if (last != null && mo.isAfter(last)) return last;
      return mo;
    }

    final end = within(through);
    final byMonth = <DateTime, List<StaffAdjustment>>{};
    final takes = <DateTime, List<AdvanceTake>>{};
    for (final a in adjustments) {
      if (a.kind == StaffKind.advance) {
        final parts = advanceTakes(a, first, last);
        for (final (i, (mo, c)) in parts.indexed) {
          (takes[mo] ??= []).add(AdvanceTake(a, mo, c / 100, i + 1, parts.length));
        }
      } else if (a.kind != null) {
        (byMonth[within(a.month)] ??= []).add(a);
      }
    }
    final paidIn = <DateTime, List<StaffPayment>>{};
    for (final p in payments) {
      (paidIn[within(p.month)] ??= []).add(p);
    }

    final out = <StaffMonth>[];
    var carried = 0;
    for (var k = first; !k.isAfter(end); k = monthAfter(k, 1)) {
      final rate = plan.amountIn(k);
      final rows = byMonth[k] ?? const <StaffAdjustment>[];
      final worked = [for (final a in rows) if (a.kind == StaffKind.days) a];
      final dim = daysInMonth(k);
      final double days;
      final bool whole;
      final int base;
      if (m.daily) {
        days = worked.fold(0.0, (s, a) => s + a.days);
        whole = false;
        base = (_cents(rate) * days).round();
      } else {
        final from = m.joinedOn.isAfter(k) ? m.joinedOn : k;
        final to = m.leftOn != null && k == last ? m.leftOn! : DateTime(k.year, k.month, dim);
        final n = to.isBefore(from) ? 0 : daysBetween(from, to) + 1;
        days = n.toDouble();
        whole = n >= dim;
        base = whole ? _cents(rate) : (_cents(rate) * n / dim).round();
      }
      final perDay = m.daily ? _cents(rate).toDouble() : _cents(rate) / dim;
      final month = StaffMonth(
        month: k,
        rate: rate,
        daily: m.daily,
        days: days,
        whole: whole,
        base: base / 100,
        bonuses: [for (final a in rows) if (a.kind == StaffKind.bonus) a],
        deductions: [for (final a in rows) if (a.kind == StaffKind.deduction) a],
        absences: [
          for (final a in rows)
            if (a.kind == StaffKind.absence) (a, (perDay * a.days).round() / 100),
        ],
        worked: worked,
        advances: takes[k] ?? const [],
        carried: carried / 100,
        payments: paidIn[k] ?? const [],
        payDay: settings.payDayOf(k),
      );
      out.add(month);
      carried = _cents(month.left);
    }
    return out;
  }

  String get id => member.id;
  String get name => person?.name ?? 'Employee';
  bool get daily => member.daily;
  DateTime get thisMonth => monthOf(today);
  DateTime get firstMonth => plan.firstMonth;
  DateTime? get lastMonth => plan.lastMonth;

  /// Gone: the last day has passed.
  bool get left => member.leftOn != null && member.leftOn!.isBefore(today);

  /// Leaving on a day still to come.
  bool get leaving => member.leftOn != null && !left;

  bool get started => !today.isBefore(member.joinedOn);

  /// [m] kept within the months they work.
  DateTime within(DateTime m) {
    final mo = monthOf(m);
    if (mo.isBefore(firstMonth)) return firstMonth;
    final last = lastMonth;
    return last != null && mo.isAfter(last) ? last : mo;
  }

  /// After the month they left.
  bool after(DateTime m) => lastMonth != null && monthOf(m).isAfter(lastMonth!);

  /// The month [m], or their last month once they left; null before the
  /// month they joined.
  StaffMonth? at(DateTime m) {
    if (monthOf(m).isBefore(firstMonth)) return null;
    final key = within(m);
    final found = months.where((x) => x.month == key).firstOrNull;
    if (found != null) return found;
    return _chain(member, plan, adjustments, payments, settings, key).last;
  }

  /// The month a payment or change made while looking at [m] counts in.
  DateTime countsIn(DateTime m) => within(m);

  /// The salary, or the daily rate, in [m] or their nearest month.
  double salaryIn(DateTime m) => plan.amountIn(within(m));

  double get salaryNow => salaryIn(thisMonth);

  /// The next month the salary changes in, with the new amount.
  (DateTime, double)? get nextRaise {
    final now = salaryNow;
    for (final (m, a) in plan.changes) {
      if (m.isAfter(thisMonth) && plan.covers(m) && (a - now).abs() >= 0.005) return (m, a);
    }
    return null;
  }

  /// What they are owed after [m]: below zero, what they owe.
  double balanceIn(DateTime m) => at(m)?.left ?? 0;

  /// What they are owed now, through this month.
  double get owed => balanceIn(thisMonth);

  /// Payable while looking at [m]: after they left, what is still owed.
  double payableIn(DateTime m) {
    final mo = at(m);
    if (mo == null) return 0;
    return math.max(0, after(m) ? mo.left : mo.due);
  }

  double paidIn(DateTime m) => after(m) ? 0 : (at(m)?.paid ?? 0);

  /// Still to pay while looking at [m]: what Pay salary fills in.
  double toPayIn(DateTime m) => math.max(0, balanceIn(m));

  /// Every advance given by the end of [m] less what was taken off pay by
  /// then.
  double advanceOutIn(DateTime m) {
    final mo = monthOf(m);
    final end = monthAfter(mo, 1);
    var out = 0;
    for (final a in adjustments) {
      if (a.kind != StaffKind.advance || !a.occurredAt.isBefore(end)) continue;
      out += _cents(a.amount);
      for (final (taken, c) in advanceTakes(a, firstMonth, lastMonth)) {
        if (!taken.isAfter(mo)) out -= c;
      }
    }
    return out / 100;
  }

  /// Every advance, newest first, with its parts.
  List<(StaffAdjustment, List<(DateTime, int)>)> get advances => [
    for (final a in adjustments.reversed)
      if (a.kind == StaffKind.advance) (a, advanceTakes(a, firstMonth, lastMonth)),
  ];

  /// On the list for [m]: working in it, or owing or owed after leaving,
  /// or, from this month on, joining later.
  bool listedIn(DateTime m) {
    final mo = monthOf(m);
    if (mo.isBefore(firstMonth)) return !mo.isBefore(thisMonth);
    if (!after(mo)) return true;
    return balanceIn(mo).abs() >= 0.005;
  }

  DueStatus statusIn(DateTime m) {
    final mo = at(m);
    if (mo == null || (!started && !monthOf(m).isBefore(thisMonth))) return DueStatus.notStarted;
    final left = mo.left;
    if (left <= -0.005) return DueStatus.settled;
    if (left < 0.005) return mo.paid >= 0.005 && !after(m) ? DueStatus.paid : DueStatus.settled;
    if (mo.paid >= 0.005) return DueStatus.partPaid;
    return today.isAfter(mo.payDay) ? DueStatus.overdue : DueStatus.notPaid;
  }

  /// "Paid", "Part paid", "Not paid", "Not paid, 4 days late", "Joins 5 May",
  /// "Nothing to pay", "Left".
  String statusLabelIn(DateTime m) {
    final status = statusIn(m);
    final mo = at(m);
    return switch (status) {
      DueStatus.paid => 'Paid',
      DueStatus.partPaid => 'Part paid',
      DueStatus.notPaid => 'Not paid',
      DueStatus.overdue => () {
        final n = daysBetween(mo!.payDay, today);
        return 'Not paid, $n ${n == 1 ? 'day' : 'days'} late';
      }(),
      DueStatus.notStarted => 'Joins ${DateFormat('d MMM').format(member.joinedOn)}',
      DueStatus.settled =>
        balanceIn(m) <= -0.005
            ? 'Owes ${Fmt.money(-balanceIn(m))}'
            : (after(m) || left ? 'Left' : 'Nothing to pay'),
    };
  }

  /// Every month to show in their history, newest first: up to this month,
  /// and any later month with something in it.
  List<StaffMonth> get history => months.reversed.toList();

  double get paidTotal => _sum(payments.map((p) => _cents(p.amount)));
}

/// This month's money for some employees.
class StaffTotals {
  final double payable;
  final double paid;
  final double left;
  final double advances;

  const StaffTotals(this.payable, this.paid, this.left, this.advances);

  factory StaffTotals.of(Iterable<StaffState> staff, DateTime month) {
    var payable = 0, paid = 0, left = 0, advances = 0;
    for (final s in staff) {
      payable += _cents(s.payableIn(month));
      paid += _cents(s.paidIn(month));
      left += _cents(s.toPayIn(month));
      advances += _cents(s.advanceOutIn(month));
    }
    return StaffTotals(payable / 100, paid / 100, left / 100, advances / 100);
  }
}

/// What the employee list can be narrowed to.
enum StaffShow { all, notPaid, partPaid, paid, left }

/// A whole Staff and Salary account.
class StaffBook {
  final StaffSettings settings;

  /// By name.
  final List<StaffState> members;
  final DateTime today;

  const StaffBook(this.settings, this.members, this.today);

  static final empty = StaffBook(const StaffSettings(accountId: ''), const [], DateTime(2000));

  StaffState? member(String id) => members.where((m) => m.id == id).firstOrNull;

  DateTime get thisMonth => monthOf(today);

  /// The month whose pay is next: last month until its pay day in this
  /// one has passed, then this month.
  DateTime get payMonth {
    final last = monthAfter(thisMonth, -1);
    final waiting = settings.payDay != StaffSettings.lastDay && !today.isAfter(settings.payDayOf(last));
    return waiting && members.any((m) => !m.firstMonth.isAfter(last)) ? last : thisMonth;
  }

  /// The months the main screen can show: from the first anyone joined to
  /// the month after this one.
  List<DateTime> get monthRange {
    var from = thisMonth;
    for (final m in members) {
      if (m.firstMonth.isBefore(from)) from = m.firstMonth;
    }
    return [for (var m = from; !m.isAfter(monthAfter(thisMonth, 1)); m = monthAfter(m, 1)) m];
  }

  bool shows(StaffState s, DateTime month, StaffShow show) => switch (show) {
    StaffShow.all => s.listedIn(month),
    StaffShow.notPaid => s.listedIn(month) && const {DueStatus.notPaid, DueStatus.overdue}.contains(s.statusIn(month)),
    StaffShow.partPaid => s.listedIn(month) && s.statusIn(month) == DueStatus.partPaid,
    StaffShow.paid => s.listedIn(month) && s.statusIn(month) == DueStatus.paid,
    StaffShow.left => s.left && s.lastMonth != null && !s.lastMonth!.isAfter(month),
  };

  /// The list for [month], narrowed by status and a search by name, role
  /// or phone.
  List<StaffState> list(DateTime month, {StaffShow show = StaffShow.all, String query = ''}) {
    final q = query.trim().toLowerCase();
    final digits = q.replaceAll(RegExp(r'[^0-9]'), '');
    return [
      for (final s in members)
        if (shows(s, month, show) &&
            (q.isEmpty ||
                s.name.toLowerCase().contains(q) ||
                s.member.role.toLowerCase().contains(q) ||
                (digits.length >= 3 && (s.person?.phone ?? '').replaceAll(RegExp(r'[^0-9]'), '').contains(digits))))
          s,
    ];
  }

  /// Everyone owed something while looking at [month], for Pay everyone.
  List<StaffState> toPay(DateTime month) => [for (final s in list(month)) if (s.toPayIn(month) >= 0.005) s];

  StaffTotals totals(DateTime month) => StaffTotals.of(list(month), month);

  static Map<DueStatus, int> counts(Iterable<StaffState> of, DateTime month) {
    final out = <DueStatus, int>{};
    for (final s in of) {
      final st = s.statusIn(month);
      out[st] = (out[st] ?? 0) + 1;
    }
    return out;
  }

  static StaffBook of({
    StaffSettings? settings,
    required List<StaffMember> members,
    required List<Person> people,
    List<StaffChange> changes = const [],
    List<StaffAdjustment> adjustments = const [],
    List<StaffPayment> payments = const [],
    DateTime? now,
  }) {
    final today = dayOf(now ?? DateTime.now());
    final set = settings ?? StaffSettings(accountId: members.firstOrNull?.accountId ?? '');
    final byId = {for (final p in people) p.id: p};
    final changesOf = <String, List<StaffChange>>{};
    for (final c in changes) {
      (changesOf[c.memberId] ??= []).add(c);
    }
    final adjOf = <String, List<StaffAdjustment>>{};
    for (final a in adjustments) {
      (adjOf[a.memberId] ??= []).add(a);
    }
    final paidOf = <String, List<StaffPayment>>{};
    for (final p in payments) {
      (paidOf[p.memberId] ??= []).add(p);
    }
    final states = [
      for (final m in members)
        StaffState.of(
          m,
          byId[m.personId],
          changes: changesOf[m.id] ?? const [],
          adjustments: adjOf[m.id] ?? const [],
          payments: paidOf[m.id] ?? const [],
          settings: set,
          now: today,
        ),
    ]..sort((a, b) {
      final n = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return n != 0 ? n : a.member.joinedOn.compareTo(b.member.joinedOn);
    });
    return StaffBook(set, states, today);
  }
}

String _days(double d) => '${Fmt.number(d)} ${d == 1 ? 'day' : 'days'}';

/// "Salary", "Salary for 16 of 31 days", "22 days at Rs 1,000".
String baseLabel(StaffMonth mo) {
  if (mo.daily) return '${_days(mo.days)} at ${Fmt.money(mo.rate)}';
  return mo.whole ? 'Salary' : 'Salary for ${Fmt.number(mo.days)} of ${mo.daysInIt} days';
}

String _reason(String label, String reason) => reason.trim().isEmpty ? label : '$label: ${reason.trim()}';

/// "Advance of Rs 12,000, 1 of 3", or "Advance" when taken at once.
String advanceLabel(AdvanceTake t) {
  final a = t.advance;
  final what = t.parts == 1 && (t.amount - a.amount).abs() < 0.005 ? 'Advance' : 'Advance of ${Fmt.money(a.amount)}, ${t.part} of ${t.parts}';
  return _reason(what, a.reason);
}

/// Each line of a month's pay, signed: the pay, then what is added and
/// taken off, then what was carried in.
List<(String, double)> payLines(StaffMonth mo) => [
  (baseLabel(mo), mo.base),
  for (final b in mo.bonuses) (_reason('Bonus', b.reason), b.amount),
  for (final (a, cut) in mo.absences) (_reason('Absent ${_days(a.days)}', a.reason), -cut),
  for (final d in mo.deductions) (_reason('Deduction', d.reason), -d.amount),
  for (final t in mo.advances) (advanceLabel(t), -t.amount),
  if (mo.carried.abs() >= 0.005)
    (
      mo.carried > 0
          ? 'Still owed from ${Fmt.month(monthAfter(mo.month, -1))}'
          : 'Paid ahead in ${Fmt.month(monthAfter(mo.month, -1))}',
      mo.carried,
    ),
];

/// The salary slip of one month: the pay, each addition and deduction,
/// the net payable, what was paid and what carries on.
MoneyReceipt? salarySlip(StaffState s, DateTime month, {required String issuer, List<String> issuerLines = const []}) {
  final mo = s.at(month);
  if (mo == null) return null;
  final next = Fmt.month(monthAfter(mo.month, 1));
  final left = mo.left;
  final paid = mo.payments.toList()..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
  return MoneyReceipt(
    title: 'Salary slip',
    number: 'S-${DateFormat('yyyyMM').format(mo.month)}-${s.id.replaceAll('-', '').substring(0, 4).toUpperCase()}',
    date: mo.paidOn ?? s.today,
    issuer: issuer,
    issuerLines: issuerLines,
    payerLabel: 'Paid to',
    payer: s.name,
    payerPhone: s.person?.phone ?? '',
    about: [Fmt.month(mo.month), if (s.member.role.isNotEmpty) s.member.role].join(', '),
    lines: payLines(mo),
    signed: true,
    net: ('Net payable', mo.due),
    amountLabel: 'Net paid',
    amount: mo.paid,
    outstandingLabel: left >= 0.005
        ? 'Still owed, carried to $next'
        : left <= -0.005
        ? 'Owed by ${s.name}, taken off $next'
        : 'Still owed',
    outstanding: left.abs(),
    note: paid.length < 2
        ? (paid.firstOrNull?.note ?? '')
        : 'Paid ${[for (final p in paid) '${Fmt.money(p.amount)} on ${Fmt.dayShort(p.occurredAt)}'].join(', ')}',
  );
}

/// "Pay day: Ali Raza's salary for March, Rs 27,000 to pay", or for several.
String staffDayText(List<(String, double)> owed, DateTime month) {
  final total = _sum(owed.map((x) => _cents(x.$2)));
  final name = DateFormat('MMMM').format(month);
  if (owed.length == 1) return "Pay day: ${owed.single.$1}'s salary for $name, ${Fmt.money(total)} to pay";
  return 'Pay day: ${owed.length} staff to pay for $name, ${Fmt.money(total)} in all';
}

/// On each pay day still to come, from last month's to next month's, what
/// the Staff and Salary accounts this person can write to still have to
/// pay: their [DueSource]. Each comes once, on the day.
Future<List<DueItem>> staffDue(LedgerRepository repo) async {
  final accounts = {
    for (final a in await repo.accounts())
      if (a.type == AccountType.staff && a.canEdit) a.id: a.name,
  };
  if (accounts.isEmpty) return const [];
  final staff = StaffRepository(repo);
  bool mine(String accountId) => accounts.containsKey(accountId);
  final settings = {for (final s in await staff.settings()) s.accountId: s};
  final people = [for (final p in await repo.people()) if (mine(p.accountId)) p];
  final members = [for (final m in await staff.members()) if (mine(m.accountId)) m];
  final changes = await staff.changes();
  final adjustments = await staff.adjustments();
  final payments = await staff.payments();
  final out = <DueItem>[];
  for (final account in accounts.keys) {
    final book = StaffBook.of(
      settings: settings[account] ?? StaffSettings(accountId: account),
      members: [for (final m in members) if (m.accountId == account) m],
      people: people,
      changes: [for (final c in changes) if (c.accountId == account) c],
      adjustments: [for (final a in adjustments) if (a.accountId == account) a],
      payments: [for (final p in payments) if (p.accountId == account) p],
    );
    for (final month in [for (var k = -1; k <= 1; k++) monthAfter(book.thisMonth, k)]) {
      final day = book.settings.payDayOf(month);
      if (day.isBefore(book.today)) continue;
      final owed = [
        for (final s in book.members)
          if (!s.after(month) && !month.isBefore(s.firstMonth) && s.toPayIn(month) >= 0.005) (s.name, s.toPayIn(month)),
      ];
      if (owed.isEmpty) continue;
      out.add(
        DueItem(
          key: 'staff:$account:${dayCode(day)}',
          due: day,
          title: accounts[account]!,
          say: (_) => staffDayText(owed, month),
          nudge: true,
        ),
      );
    }
  }
  return out..sort((a, b) => a.due.compareTo(b.due));
}
