import '../core/utils/formatters.dart';
import '../core/utils/phone_search.dart';
import '../data/models/models.dart';
import '../data/repositories/instalment_repository.dart';
import '../data/repositories/ledger_repository.dart';
import '../l10n/instalments_texts.dart';
import '../l10n/shared_texts.dart';
import '../services/notifier.dart' show thingAddress;
import '../services/reminders.dart' show DueAsk, DueItem;
import 'dues.dart';
import 'how_to_pay.dart';
import 'instalment_lines.dart';

export 'dues.dart' show MonthMark, dayAfter, dayOf, daysBetween, dueIn, monthAfter, monthOf;
export 'instalment_lines.dart';

double _sum(Iterable<double> values) => values.fold(0, (s, v) => s + planCents(v)) / 100;

enum PlanStatus {
  late,
  running,
  finished,
  stopped;

  String get label => labelIn(instalmentsWords, texts);

  String labelIn(InstalmentsTexts words, SharedTexts say) => switch (this) {
    late => say.late,
    running => words.running,
    finished => words.finished,
    stopped => words.stopped,
  };
}

/// The other person of a plan, or a guarantor.
class PartyState {
  final Person? person;
  final InstalmentPerson? row;

  const PartyState(this.person, this.row);

  String get name => (person?.name.trim().isEmpty ?? true) ? texts.someone : person!.name.trim();
  String get first => name.split(RegExp(r'\s+')).first;
  String get phone => person?.phone ?? '';
  String get email => person?.email ?? '';
  String get card => row?.card ?? '';
  String get address => row?.address ?? '';
}

/// What was agreed before a change, still readable.
typedef PlanHistory = ({InstalmentChange change, List<InstalmentDue> before});

class PlanState {
  final InstalmentPlan plan;
  final PartyState other;
  final List<PartyState> guarantors;

  /// Newest first.
  final List<PlanHistory> history;

  /// Oldest first, as they pay.
  final List<InstalmentPayment> payments;
  final List<InstalmentDue> dues;
  final DateTime today;
  final PlanLines money;

  PlanState(this.plan, this.other, this.guarantors, this.history, this.payments, this.dues, this.today) : money = PlanLines.of(dues, payments);

  String get id => plan.id;
  PlanSide get side => plan.side;
  bool get collecting => side.collecting;
  String get name => other.name;
  String get title => plan.item.trim().isEmpty ? instalmentsWords.planNoItem : plan.item.trim();

  List<PlanLine> get lines => money.lines;
  List<PlanLine> get instalments => [for (final l in lines) if (!l.charge) l];

  double _of(PlanMoneyKind kind) => _sum([for (final p in payments) if (p.kind == kind) p.amount]);
  double get discount => _of(PlanMoneyKind.discount);
  double get charges => _of(PlanMoneyKind.charge);
  double get givenBack => _of(PlanMoneyKind.back);
  double get moved => _sum([plan.advance, _of(PlanMoneyKind.payment)]);

  /// The price with what was agreed since: late charges added, a discount taken off.
  double get total => _sum([plan.price, charges, -discount]);
  double get progress => total < 0.005 ? 1 : (moved / total).clamp(0, 1).toDouble();

  /// Nothing once stopped: what was left leaves every total.
  double get left => plan.stopped ? 0 : money.left;
  bool get finished => !plan.stopped && money.left < 0.005;
  bool get open => !plan.stopped && !finished;

  List<PlanLine> get unpaid => open ? [for (final l in lines) if (!l.settled) l] : const [];
  List<PlanLine> get lateLines => [for (final l in unpaid) if (l.late(today)) l];
  int get lateCount => lateLines.where((l) => !l.charge).length;
  double get lateAmount => _sum([for (final l in lateLines) l.left]);
  DateTime? get lateSince => lateLines.firstOrNull?.day;
  int get lateDays => lateSince == null ? 0 : daysBetween(lateSince!, today);

  PlanStatus get status => plan.stopped
      ? PlanStatus.stopped
      : finished
      ? PlanStatus.finished
      : lateDays > 0
      ? PlanStatus.late
      : PlanStatus.running;

  /// "Late" with how many, how much and how long, or when the next one is.
  String get statusText => statusIn(instalmentsWords, texts);

  String statusIn(InstalmentsTexts words, SharedTexts say) => switch (status) {
    PlanStatus.late => lateCount > 0 ? words.statusLate(lateCount, lateDays, Fmt.money(lateAmount)) : words.statusLateCharge(lateDays, Fmt.money(lateAmount)),
    PlanStatus.running => switch (daysBetween(today, next!.day)) {
      0 => say.dueToday,
      1 => say.dueTomorrow,
      final days => say.dueInDays(days),
    },
    PlanStatus.finished => finishedOn == null ? words.statusAllPaid : words.statusAllPaidOn(Fmt.dayShort(finishedOn!)),
    PlanStatus.stopped => words.statusStoppedOn(Fmt.dayShort(plan.stoppedOn!)),
  };

  PlanLine? get next => unpaid.firstOrNull;
  PlanLine? get ahead => unpaid.where((l) => !l.day.isBefore(today)).firstOrNull;
  double get dueNow => _sum([for (final l in unpaid) if (!l.day.isAfter(today)) l.left]);

  /// What the payment form starts with.
  double get suggested => dueNow >= 0.005 ? dueNow : (next?.left ?? 0);

  DateTime? get finishedOn => finished ? [for (final p in payments) if (p.kind != PlanMoneyKind.charge) p.occurredAt].lastOrNull : null;

  /// Null where no cash price is known, or the plan was stopped before it was earned.
  double? get profit => plan.cashPrice == null || plan.stopped ? null : _sum([total, -plan.cashPrice!]);

  /// Of a stopped plan only what was paid counts as ever due.
  double _dueOn(PlanLine l) => plan.stopped ? l.paid : l.amount;

  double dueInMonth(DateTime month) => _sum([for (final l in lines) if (monthOf(l.day) == month) _dueOn(l)]);
  double lateInMonth(DateTime month) => _sum([for (final l in lateLines) if (monthOf(l.day) == month) l.left]);
  double comingInMonth(DateTime month) => _sum([for (final l in unpaid) if (!l.day.isBefore(today) && monthOf(l.day) == month) l.left]);

  double paidOfMonth(DateTime month) => _sum([for (final l in lines) if (monthOf(l.day) == month) l.paid]);

  /// All the money that came in the month, also for an earlier or a later instalment, and the advance.
  double movedInMonth(DateTime month) => _sum([
    if (monthOf(advanceOn) == month) plan.advance,
    for (final p in payments) if (p.kind == PlanMoneyKind.payment && monthOf(p.occurredAt) == month) p.amount,
  ]);
  double backInMonth(DateTime month) => _sum([for (final p in payments) if (p.kind == PlanMoneyKind.back && monthOf(p.occurredAt) == month) p.amount]);

  DateTime get advanceOn => payments.where((p) => p.kind == PlanMoneyKind.advance).firstOrNull?.occurredAt ?? plan.startOn;

  /// Newest first.
  late final List<PlanReceipt> receipts = () {
    final rows = <String, List<InstalmentPayment>>{};
    for (final p in payments) {
      (rows[p.receiptId] ??= []).add(p);
    }
    return [for (final r in rows.values.toList().reversed) PlanReceipt(this, r)];
  }();

  /// The days as they were agreed at [at], which moving them later does not change.
  List<InstalmentDue> duesAt(DateTime at) {
    for (final h in history.reversed) {
      if (h.before.isNotEmpty && h.change.createdAt.isAfter(at)) return h.before;
    }
    return dues;
  }

  PlanReceipt? receipt(String id) => receipts.where((r) => r.id == id).firstOrNull;
}

/// One act as it was written: a payment, perhaps with its discount, an advance, a late charge, or money given back.
class PlanReceipt {
  final PlanState plan;
  final List<InstalmentPayment> rows;

  PlanReceipt(this.plan, this.rows);

  InstalmentPayment get first => rows.first;
  String get id => first.receiptId;
  DateTime get at => first.occurredAt;
  PlanMoneyKind get kind => rows.where((r) => r.kind != PlanMoneyKind.discount).firstOrNull?.kind ?? PlanMoneyKind.discount;
  String? get entryId => rows.map((r) => r.entryId).nonNulls.firstOrNull;
  double get amount => _sum([for (final r in rows) if (r.kind != PlanMoneyKind.discount) r.amount]);
  double get discount => _sum([for (final r in rows) if (r.kind == PlanMoneyKind.discount) r.amount]);

  /// As it stood when it was written, so a receipt printed again after the days were moved or an older payment was added says the same.
  late final PlanLines _after = PlanLines.of(plan.duesAt(first.createdAt), [
    for (final p in plan.payments) if (p.receiptId != id && !p.createdAt.isAfter(first.createdAt)) p,
    ...rows,
  ]);

  double get leftAfter => _after.left;
  PlanLine? get nextAfter => _after.lines.where((l) => !l.settled).firstOrNull;

  /// Each line it paid, and how much of it.
  List<(PlanLine, double)> get paid {
    final by = <int, int>{};
    for (final r in rows) {
      for (final (i, a) in _after.covers[r.id] ?? const <(int, double)>[]) {
        by[i] = (by[i] ?? 0) + planCents(a);
      }
    }
    return [for (final MapEntry(key: i, value: a) in by.entries) (_after.lines[i], a / 100)];
  }

  /// "Instalments 3 and 4", with a part said as a part.
  String get paidText => paidIn(instalmentsWords, texts);

  String paidIn(InstalmentsTexts words, SharedTexts say) => switch (kind) {
    PlanMoneyKind.advance => words.paysAdvance,
    PlanMoneyKind.charge => words.paysCharge,
    PlanMoneyKind.back => words.paysBack,
    _ => _linesText(paid, words, say),
  };
}

String _linesText(List<(PlanLine, double)> paid, InstalmentsTexts words, SharedTexts say) {
  final whole = [for (final (l, _) in paid) if (l.settled && !l.charge) l.number!];
  final part = [for (final (l, _) in paid) if (!l.settled && !l.charge) l.number!];
  final run = whole.length > 2 && whole.last - whole.first == whole.length - 1;
  return [
    if (whole.isNotEmpty)
      switch (whole.length) {
        1 => words.instalmentNumber(whole.first),
        2 => words.paysTwo(whole.first, whole.last),
        _ => run ? words.paysRun(whole.first, whole.last) : words.paysList(whole.join(say.comma)),
      },
    for (final (i, n) in part.indexed) whole.isEmpty && i == 0 ? words.paysPart(n) : words.paysPartInside(n),
    if (paid.any((p) => p.$1.charge)) whole.isEmpty && part.isEmpty ? words.lateCharge : words.lateChargeInside,
  ].join(say.comma);
}

class PersonPlans {
  final PartyState person;
  final List<PlanState> plans;
  final List<PlanState> guaranteed;

  const PersonPlans(this.person, this.plans, this.guaranteed);

  double left(PlanSide side) => _sum([for (final p in plans) if (p.side == side) p.left]);
}

/// Of one side only: what I collect and what I pay are never added together.
class SideTotals {
  final PlanSide side;
  final List<PlanState> plans;
  final DateTime today;

  SideTotals(this.side, Iterable<PlanState> all, this.today) : plans = [for (final p in all) if (p.side == side) p];

  DateTime get _month => monthOf(today);
  double dueInMonth(DateTime month) => _sum(plans.map((p) => p.dueInMonth(month)));
  double movedInMonth(DateTime month) => _sum(plans.map((p) => p.movedInMonth(month)));
  double paidOfMonth(DateTime month) => _sum(plans.map((p) => p.paidOfMonth(month)));
  double backInMonth(DateTime month) => _sum(plans.map((p) => p.backInMonth(month)));
  double lateInMonth(DateTime month) => _sum(plans.map((p) => p.lateInMonth(month)));
  double comingInMonth(DateTime month) => _sum(plans.map((p) => p.comingInMonth(month)));

  double get due => dueInMonth(_month);
  double get moved => movedInMonth(_month);

  /// How much of what is due this month is paid, whenever that was.
  double get progress => due < 0.005 ? 0 : (paidOfMonth(_month) / due).clamp(0, 1).toDouble();
  double get late => _sum(plans.map((p) => p.lateAmount));
  int get lateCount => plans.fold(0, (n, p) => n + p.lateCount);
  double get left => _sum(plans.map((p) => p.left));
  double get toCome => _sum([left, -late]);

  /// Still to pay on the days from today to [days] later.
  double dueWithin(int days) => _sum([
    for (final p in plans)
      for (final l in p.unpaid)
        if (!l.day.isBefore(today) && !l.day.isAfter(dayAfter(today, days))) l.left,
  ]);

  double get movedToday => _sum([
    for (final p in plans) ...[
      if (p.advanceOn case final d when dayOf(d) == today) p.plan.advance,
      for (final m in p.payments) if (m.kind == PlanMoneyKind.payment && dayOf(m.occurredAt) == today) m.amount,
    ],
  ]);

  List<PlanState> get dueToday => [for (final p in plans) if (p.unpaid.any((l) => l.day == today)) p];
  List<PlanState> get latePlans => [for (final p in plans) if (p.lateDays > 0) p];

  /// From the first plan to this month.
  List<DateTime> get pastMonths {
    final days = [for (final p in plans) ...[p.plan.startOn, ...p.lines.map((l) => l.day), for (final m in p.payments) m.occurredAt]]..sort();
    if (days.isEmpty) return const [];
    final from = monthOf(days.first);
    return [for (var m = from; !m.isAfter(_month); m = monthAfter(m, 1)) m];
  }

  DateTime? get lastMonth {
    final days = [for (final p in plans) ...p.unpaid.map((l) => l.day)]..sort();
    return days.isEmpty ? null : monthOf(days.last);
  }
}

enum PlanFilter {
  all,
  today,
  week,
  late,
  finished,
  collect,
  pay;

  String get label => switch (this) {
    all => texts.all,
    today => texts.dueToday,
    week => instalmentsWords.thisWeek,
    late => texts.late,
    finished => instalmentsWords.finished,
    collect => instalmentsWords.collectSide,
    pay => instalmentsWords.paySide,
  };
}

class InstalmentBook {
  final InstalmentSettings settings;

  /// Late first by the oldest day, then by the next due day, then finished and stopped ones, newest first.
  final List<PlanState> plans;

  /// By name.
  final List<Person> people;
  final DateTime today;

  InstalmentBook(this.settings, this.plans, this.people, this.today);

  static final empty = InstalmentBook(const InstalmentSettings(accountId: ''), const [], const [], DateTime(2000));

  late final Map<String, PlanState> _plan = {for (final p in plans) p.id: p};
  late final SideTotals collect = SideTotals(PlanSide.collect, plans, today);
  late final SideTotals pay = SideTotals(PlanSide.pay, plans, today);

  SideTotals side(PlanSide side) => side.collecting ? collect : pay;
  PlanState? plan(String id) => _plan[id];
  Iterable<PlanState> get open => plans.where((p) => p.open);

  /// The newest details written for someone, to start another plan with.
  InstalmentPerson? lastDetails(String personId) {
    final rows = [
      for (final p in plans)
        for (final party in [p.other, ...p.guarantors])
          if (party.row case final r? when r.personId == personId && (r.card.isNotEmpty || r.address.isNotEmpty)) r,
    ]..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    return rows.lastOrNull;
  }

  PersonPlans? person(String personId) {
    final own = [for (final p in plans) if (p.plan.personId == personId) p];
    final other = [for (final p in plans) if (p.guarantors.any((g) => g.person?.id == personId)) p];
    final party = own.firstOrNull?.other ?? other.firstOrNull?.guarantors.firstWhere((g) => g.person?.id == personId);
    return party == null ? null : PersonPlans(party, own, other);
  }

  List<PlanState> shown(PlanFilter filter, [String search = '']) {
    final week = dayAfter(today, 7);
    bool due(PlanState p, bool Function(DateTime day) when) => p.unpaid.any((l) => when(l.day));
    return [
      for (final p in plans)
        if (switch (filter) {
              PlanFilter.all => true,
              PlanFilter.today => due(p, (d) => d == today),
              PlanFilter.week => due(p, (d) => !d.isBefore(today) && d.isBefore(week)),
              PlanFilter.late => p.lateDays > 0,
              PlanFilter.finished => p.finished,
              PlanFilter.collect => p.collecting,
              PlanFilter.pay => !p.collecting,
            } &&
            _finds(p, search))
          p,
    ];
  }

  static bool _finds(PlanState p, String search) {
    final q = search.trim().toLowerCase();
    if (q.isEmpty || [p.name, p.plan.item, p.plan.serial].any((t) => t.toLowerCase().contains(q))) return true;
    final digits = q.replaceAll(RegExp(r'\D'), '');
    // Only a search that is a number: the 125 of a Honda 125 is not a phone.
    return digits.length >= 3 && digits.length == q.replaceAll(RegExp(r'[\s+()-]'), '').length && phoneHas(p.other.phone, digits);
  }

  static InstalmentBook of(InstalmentRows rows, {DateTime? now}) {
    final today = dayOf(now ?? DateTime.now());
    final persons = {for (final p in rows.people) p.id: p};
    Map<String, List<T>> by<T>(List<T> all, String Function(T) id) {
      final out = <String, List<T>>{};
      for (final x in all) {
        (out[id(x)] ??= []).add(x);
      }
      return out;
    }

    final parties = by(rows.parties, (p) => p.planId);
    final changes = by(rows.changes, (c) => c.planId);
    final dues = by(rows.dues, (d) => d.planId);
    final payments = by(rows.payments, (p) => p.planId);
    PlanState state(InstalmentPlan p) {
      final own = parties[p.id] ?? const <InstalmentPerson>[];
      final all = dues[p.id] ?? const <InstalmentDue>[], changed = changes[p.id] ?? const <InstalmentChange>[];
      return PlanState(
        p,
        PartyState(persons[p.personId], own.where((x) => x.role == PlanRole.other).firstOrNull),
        [for (final i in const [1, 2]) for (final g in own) if (g.id == instalmentPartId(p.id, 'guarantor:$i')) PartyState(persons[g.personId], g)],
        _history(all, changed),
        payments[p.id] ?? const [],
        duesNow(all, changed),
        today,
      );
    }

    return InstalmentBook(rows.settings, [for (final p in rows.plans) state(p)]..sort(_order), rows.people, today);
  }

  static List<PlanHistory> _history(List<InstalmentDue> dues, List<InstalmentChange> changes) {
    final lists = duesByChange(dues);
    var now = lists[null] ?? const <InstalmentDue>[];
    final out = <PlanHistory>[];
    for (final c in changes) {
      final next = lists[c.id];
      out.add((change: c, before: next == null ? const [] : now));
      now = next ?? now;
    }
    return out.reversed.toList();
  }

  static int _order(PlanState a, PlanState b) {
    final g = a.status.index.compareTo(b.status.index);
    if (g != 0) return g;
    final d = switch (a.status) {
      PlanStatus.late || PlanStatus.running => a.next!.day.compareTo(b.next!.day),
      PlanStatus.finished => (b.finishedOn ?? b.plan.startOn).compareTo(a.finishedOn ?? a.plan.startOn),
      PlanStatus.stopped => b.plan.stoppedOn!.compareTo(a.plan.stoppedOn!),
    };
    return d != 0 ? d : b.plan.createdAt.compareTo(a.plan.createdAt);
  }
}

/// What was sold, or null when nothing is written.
String? _item(PlanState p) => p.plan.item.trim().isEmpty ? null : p.plan.item.trim();

String _hello(String name, String shop) =>
    shop.trim().isEmpty ? instalmentsWords.askHelloOnly(name) : instalmentsWords.askHello(name, shop.trim());

/// To the customer: the amount, the day and what is left. Never an identity card number.
String instalmentAskText(PlanState p, String shop, {PayDetails? pay}) =>
    withHowToPay(_ask(p, shop), p.collecting && (p.lateDays > 0 || p.next != null) ? pay : null);

String _ask(PlanState p, String shop) {
  final w = instalmentsWords;
  final hello = _hello(p.other.first, shop), item = _item(p);
  if (p.lateDays > 0) {
    final late = Fmt.money(p.lateAmount), since = Fmt.day(p.lateSince!);
    final today = [for (final l in p.unpaid) if (l.day == p.today) l.left];
    return [
      hello,
      if (p.lateCount > 0)
        item == null ? w.askLate(p.lateCount, late, since) : w.askLateFor(p.lateCount, item, late, since)
      else
        item == null ? w.askLateCharge(late, since) : w.askLateChargeFor(item, late, since),
      if (today.isNotEmpty) w.askAlsoToday(Fmt.money(_sum(today))),
      w.askPay,
      w.askLeft(Fmt.money(p.left)),
    ].join(' ');
  }
  final next = p.next;
  if (next == null) return [hello, item == null ? w.askPaid : w.askPaidFor(item)].join(' ');
  final amount = Fmt.money(next.left), day = Fmt.day(next.day);
  return [
    hello,
    switch (daysBetween(p.today, next.day)) {
      0 => item == null ? w.askDueToday(amount, day) : w.askDueTodayFor(amount, item, day),
      1 => item == null ? w.askDueTomorrow(amount, day) : w.askDueTomorrowFor(amount, item, day),
      _ => item == null ? w.askDueOn(amount, day) : w.askDueOnFor(amount, item, day),
    },
    w.askLeft(Fmt.money(p.left)),
  ].join(' ');
}

/// To a guarantor, only while the customer is late.
String guarantorAskText(PlanState p, PartyState guarantor, String shop, {PayDetails? pay}) {
  final w = instalmentsWords;
  final item = _item(p), late = Fmt.money(p.lateAmount), since = Fmt.day(p.lateSince!);
  final text = [
    _hello(guarantor.first, shop),
    if (p.lateCount > 0)
      item == null ? w.guarantorLate(p.lateCount, p.name, late, since) : w.guarantorLateFor(p.lateCount, p.name, item, late, since)
    else
      item == null ? w.guarantorCharge(p.name, late, since) : w.guarantorChargeFor(p.name, item, late, since),
    w.guarantorAsk,
    w.askLeft(Fmt.money(p.left)),
  ].join(' ');
  return withHowToPay(text, pay);
}

/// How far ahead each day's own reminder is planned; the set is made again whenever the app is opened.
const _planned = 31;

/// For what I collect, one a day at most: what is due that day, and while any is late, how many and how much.
/// For what I pay, each plan before its day, on it, and while it is late.
/// For the page [today], what I collect is one line of all that is late and one for each day to come, so that no sum is in two of them.
List<DueItem> instalmentsDueOf(InstalmentBook book, String accountId, String account, {bool today = false}) {
  final unpaid = [for (final p in book.collect.plans) for (final l in p.unpaid) l];
  final out = <DueItem>[];
  if (today) {
    final days = <DateTime, List<PlanLine>>{};
    for (final l in unpaid) {
      days.putIfAbsent(l.day.isBefore(book.today) ? DateTime(0) : l.day, () => []).add(l);
    }
    for (final MapEntry(key: day, value: lines) in days.entries) {
      final late = day == DateTime(0);
      out.add(
        DueItem(
          key: 'instalments:collect:$accountId:${late ? 'late' : dayCode(day)}',
          due: late ? lines.map((l) => l.day).reduce((a, b) => a.isBefore(b) ? a : b) : day,
          title: account,
          account: accountId,
          say: (days) => days < 0 ? _collectText(const [], lines) : _collectText(lines, const [], days: days),
          amount: _sum(lines.map((l) => l.left)),
          side: EntryType.cashIn,
        ),
      );
    }
  }
  for (var i = 0; i < _planned && !today; i++) {
    final day = dayAfter(book.today, i);
    final due = [for (final l in unpaid) if (l.day == day) l], late = [for (final l in unpaid) if (l.day.isBefore(day)) l];
    if (due.isEmpty && late.isEmpty) continue;
    if (due.isEmpty) {
      final newest = late.map((l) => l.day).reduce((a, b) => a.isAfter(b) ? a : b);
      if (!_lateDays.contains(daysBetween(newest, day))) continue;
    }
    out.add(
      DueItem(key: 'instalments:collect:$accountId:${dayCode(day)}', due: day, title: account, account: accountId, say: (_) => _collectText(due, late), once: true),
    );
  }
  for (final p in book.pay.plans) {
    for (final l in {?p.lateLines.firstOrNull, ?p.ahead}) {
      double owed(int days) => days < 0 && l == p.next ? _owedBefore(p, dayAfter(l.day, -days)) : l.left;
      out.add(
        DueItem(
          key: 'instalments:pay:${p.id}:${dayCode(l.day)}',
          due: l.day,
          title: account,
          account: accountId,
          before: p.plan.remindDays,
          say: (days) => _payText(p, days, owed(days)),
          address: today ? thingAddress(accountId, p.id) : null,
          amount: owed(daysBetween(book.today, l.day)),
          side: EntryType.cashOut,
        ),
      );
    }
  }
  return out..sort((a, b) => a.due.compareTo(b.due));
}

/// As the reminders of the other types: every day for a week, then less often.
final _lateDays = {1, 2, 3, 4, 5, 6, 7, 10, 14, 21, for (var d = 30; d <= 720; d += 30) d};

String _collectText(List<PlanLine> due, List<PlanLine> late, {int days = 0}) {
  final w = instalmentsWords;
  String text(List<PlanLine> lines, String Function(int, String) instalments, String Function(int, String) charges) {
    final n = lines.where((l) => !l.charge).length, amount = Fmt.money(_sum(lines.map((l) => l.left)));
    return n > 0 ? instalments(n, amount) : charges(lines.length, amount);
  }

  String today() => days == 0
      ? text(due, w.dueItemDue, w.dueItemDueCharges)
      : text(due, (n, amount) => w.dueItemAhead(dueIn(days), n, amount), (n, amount) => w.dueItemAheadCharges(dueIn(days), n, amount));
  String before() => text(late, w.dueItemLate, w.dueItemLateCharges);
  return late.isEmpty ? today() : (due.isEmpty ? before() : w.dueItemBoth(today(), before()));
}

String _payText(PlanState p, int days, double amount) {
  final when = dueIn(days), money = Fmt.money(amount), item = _item(p);
  return item == null ? instalmentsWords.dueItemPay(when, money, p.name) : instalmentsWords.dueItemPayFor(when, money, p.name, item);
}

double _owedBefore(PlanState p, DateTime day) => _sum([for (final l in p.unpaid) if (l.day.isBefore(day)) l.left]);

Future<List<DueItem>> instalmentsDue(LedgerRepository ledger, {DueAsk ask = const DueAsk()}) async {
  await instalmentsTexts.follow();
  final repo = InstalmentRepository(ledger);
  return [
    for (final a in await ledger.accounts())
      if (a.type == AccountType.instalments && ask.wants(a))
        ...instalmentsDueOf(InstalmentBook.of(await repo.read(a.id)), a.id, a.name, today: ask.today),
  ];
}
