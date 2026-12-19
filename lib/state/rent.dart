import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../data/repositories/ledger_repository.dart';
import '../data/repositories/rent_repository.dart';
import '../services/receipt_pdf.dart';
import '../services/reminders.dart';
import 'dues.dart';

export 'dues.dart';

/// Days before the due day of the first reminder about rent.
const rentRemindDays = 3;

/// One tenant in one unit, with what they owe month by month.
class TenancyState {
  final Tenancy tenancy;

  /// Null while the person has not reached this device yet.
  final Person? person;

  /// Oldest month first.
  final List<RentChange> changes;

  /// Oldest first.
  final List<RentPayment> payments;
  final MonthlyDues dues;

  const TenancyState._(this.tenancy, this.person, this.changes, this.payments, this.dues);

  factory TenancyState.of(
    Tenancy t,
    Person? person,
    List<RentChange> changes,
    List<RentPayment> payments, {
    DateTime? now,
  }) {
    final plan = DuePlan(
      start: t.startOn,
      end: t.endOn,
      dueDay: t.dueDay,
      amount: t.rent,
      changes: [for (final c in changes) (c.fromMonth, c.amount)],
    );
    return TenancyState._(
      t,
      person,
      changes,
      payments,
      MonthlyDues.of(plan, [for (final p in payments) (p.id, p.occurredAt, p.amount)], now: now),
    );
  }

  String get id => tenancy.id;
  String get name => person?.name ?? 'Tenant';
  DateTime get today => dues.today;
  DuePlan get plan => dues.plan;

  /// Moved out: the last day has passed.
  bool get left => tenancy.endOn != null && tenancy.endOn!.isBefore(today);

  /// Moving out on a day still to come.
  bool get leaving => tenancy.endOn != null && !left;

  bool get started => !today.isBefore(tenancy.startOn);

  bool get owing => dues.owed >= 0.005;

  /// The rent this month, or in the nearest month the tenancy has.
  double get rentNow {
    final first = plan.firstMonth, last = plan.lastMonth;
    final m = dues.thisMonth.isBefore(first) ? first : (last != null && dues.thisMonth.isAfter(last) ? last : dues.thisMonth);
    return plan.amountIn(m);
  }

  /// A rent change from a month still to come.
  RentChange? get nextChange => changes.where((c) => c.fromMonth.isAfter(dues.thisMonth)).firstOrNull;

  /// What Collect rent fills in: everything owed now, or else the next
  /// month's rent.
  double get toCollect => owing ? dues.owed : (dues.next?.left ?? 0);

  double get paidTotal => payments.fold(0, (s, p) => s + p.amount);

  /// Collected from [from] to before [to], by the day it was paid.
  double paidIn(DateTime from, DateTime to) => payments
      .where((p) => !p.occurredAt.isBefore(from) && p.occurredAt.isBefore(to))
      .fold(0, (s, p) => s + p.amount);

  RentPayment? payment(String id) => payments.where((p) => p.id == id).firstOrNull;

  /// The tenancy as it stood just after [p]: the months it paid and what
  /// was still owed then.
  MonthlyDues after(RentPayment p) {
    final i = payments.indexWhere((x) => x.id == p.id);
    final day = dayOf(p.occurredAt);
    final kept = [
      for (final (j, x) in payments.indexed)
        if (dayOf(x.occurredAt).isBefore(day) || (dayOf(x.occurredAt) == day && j <= i)) x,
    ];
    return MonthlyDues.of(plan, [for (final x in kept) (x.id, x.occurredAt, x.amount)], now: p.occurredAt);
  }
}

/// A unit with its tenant now, the ones before, and its costs.
class UnitState {
  final RentUnit unit;

  /// There now or moving in; null when the unit is empty.
  final TenancyState? tenant;

  /// Everyone else who rented it, the latest first.
  final List<TenancyState> others;

  /// Newest first.
  final List<RentCost> costs;

  const UnitState(this.unit, this.tenant, this.others, this.costs);

  bool get empty => tenant == null;

  List<TenancyState> get all => [?tenant, ...others];

  /// Owed by tenants who left.
  double get owedByOthers => others.fold(0, (s, t) => s + t.dues.owed);

  double collectedIn(int year) =>
      all.fold(0, (s, t) => s + t.paidIn(DateTime(year), DateTime(year + 1)));

  double costsIn(int year) =>
      costs.where((c) => c.occurredAt.year == year).fold(0, (s, c) => s + c.amount);

  /// Rent collected less costs, in [year].
  double earnedIn(int year) => collectedIn(year) - costsIn(year);

  /// Years with rent or costs, newest first, always with this one.
  List<int> get years {
    final out = {
      DateTime.now().year,
      for (final t in all)
        for (final p in t.payments) p.occurredAt.year,
      for (final c in costs) c.occurredAt.year,
    };
    return out.toList()..sort((a, b) => b.compareTo(a));
  }
}

/// A whole Rent and Tenants account: its units and this month's totals.
class RentBook {
  final List<UnitState> units;
  final DateTime today;

  /// Tenancies whose unit is not on this device: kept so their money is
  /// never lost from the totals.
  final List<TenancyState> unplaced;

  const RentBook(this.units, this.today, [this.unplaced = const []]);

  static final empty = RentBook(const [], DateTime(2000));

  Iterable<TenancyState> get tenancies => [for (final u in units) ...u.all, ...unplaced];

  /// Tenants there now, unit by unit.
  Iterable<TenancyState> get current => [for (final u in units) ?u.tenant];

  UnitState? unit(String id) => units.where((u) => u.unit.id == id).firstOrNull;

  TenancyState? tenancy(String id) => tenancies.where((t) => t.id == id).firstOrNull;

  UnitState? unitOf(String tenancyId) => units.where((u) => u.all.any((t) => t.id == tenancyId)).firstOrNull;

  DateTime get _month => DateTime(today.year, today.month);

  /// Rent owed for this month in all.
  double get expected => tenancies.fold(0, (s, t) => s + t.plan.amountIn(_month));

  /// Rent paid this month, by the day it was paid.
  double get collected =>
      tenancies.fold(0, (s, t) => s + t.paidIn(_month, DateTime(today.year, today.month + 1)));

  /// What is left of this month's rent.
  double get outstanding => tenancies.fold(0, (s, t) => s + (t.dues.current?.left ?? 0));

  /// Still owed from earlier months.
  double get arrears => tenancies.fold(0, (s, t) => s + t.dues.arrears);

  /// Who can pay now: the tenants there and anyone who left owing, the
  /// most overdue first.
  List<TenancyState> get payers {
    final out = [
      for (final t in tenancies)
        if (!t.left || t.owing) t,
    ];
    out.sort((a, b) {
      final c = b.dues.lateDays.compareTo(a.dues.lateDays);
      if (c != 0) return c;
      return (b.owing ? 1 : 0).compareTo(a.owing ? 1 : 0);
    });
    return out;
  }

  /// How many units are in each state this month.
  Map<DueStatus, int> get counts {
    final out = <DueStatus, int>{};
    for (final t in current) {
      out[t.dues.status] = (out[t.dues.status] ?? 0) + 1;
    }
    return out;
  }

  static RentBook of({
    required List<RentUnit> units,
    required List<Tenancy> tenancies,
    required List<Person> people,
    required List<RentChange> changes,
    required List<RentPayment> payments,
    required List<RentCost> costs,
    DateTime? now,
  }) {
    final today = dayOf(now ?? DateTime.now());
    final byId = {for (final p in people) p.id: p};
    final changesOf = <String, List<RentChange>>{};
    for (final c in changes) {
      (changesOf[c.tenancyId] ??= []).add(c);
    }
    final paidOf = <String, List<RentPayment>>{};
    for (final p in payments) {
      (paidOf[p.tenancyId] ??= []).add(p);
    }
    final costsOf = <String, List<RentCost>>{};
    for (final c in costs) {
      (costsOf[c.unitId] ??= []).add(c);
    }
    final states = [
      for (final t in tenancies)
        TenancyState.of(
          t,
          byId[t.personId],
          [...?changesOf[t.id]]..sort((a, b) {
            final m = a.fromMonth.compareTo(b.fromMonth);
            return m != 0 ? m : a.createdAt.compareTo(b.createdAt);
          }),
          [...?paidOf[t.id]]..sort((a, b) {
            final d = a.occurredAt.compareTo(b.occurredAt);
            return d != 0 ? d : a.createdAt.compareTo(b.createdAt);
          }),
          now: today,
        ),
    ];
    final unitIds = {for (final u in units) u.id};
    final out = <UnitState>[];
    for (final u in units) {
      final mine = states.where((t) => t.tenancy.unitId == u.id).toList();
      final here = mine.where((t) => !t.left).toList()
        ..sort((a, b) => b.tenancy.startOn.compareTo(a.tenancy.startOn));
      // Two devices offline can each put a tenant in; the one who moved in
      // last shows, the other stays listed with the earlier tenants.
      final tenant = here.firstOrNull;
      final others = mine.where((t) => t != tenant).toList()
        ..sort((a, b) => (b.tenancy.endOn ?? b.tenancy.startOn).compareTo(a.tenancy.endOn ?? a.tenancy.startOn));
      out.add(UnitState(u, tenant, others, costsOf[u.id] ?? const []));
    }
    return RentBook(out, today, [for (final t in states) if (!unitIds.contains(t.tenancy.unitId)) t]);
  }
}

/// "Flat 2", or "Flat 2, Ali Raza" with the tenant.
String unitWithTenant(UnitState? u, TenancyState t) => u == null ? t.name : '${u.unit.name}, ${t.name}';

/// "Due in 3 days: rent of Rs 25,000 from Ali Raza, Flat 2", or once late
/// "Overdue by 4 days: Ali Raza owes Rs 50,000 rent, Flat 2".
String rentReminderText(TenancyState t, String unit, int days) {
  final where = unit.isEmpty ? '' : ', $unit';
  if (days < 0) return '${dueIn(days)}: ${t.name} owes ${Fmt.money(t.dues.owed)} rent$where';
  final m = t.dues.unpaid.firstOrNull ?? t.dues.next;
  return '${dueIn(days)}: rent of ${Fmt.money(t.owing ? t.dues.owed : (m?.left ?? 0))} from ${t.name}$where';
}

/// The message Send a reminder writes to the tenant.
String rentAskText(TenancyState t, String unit) {
  final first = t.name.trim().split(RegExp(r'\s+')).first;
  final unpaid = t.dues.unpaid;
  if (unpaid.isNotEmpty) {
    final months = monthsText([for (final m in unpaid) m.month]);
    final part = unpaid.first.partPaid && unpaid.length == 1 ? 'the rest of the rent' : 'the rent';
    if (t.dues.lateDays > 0) {
      return 'Hello $first, this is a reminder that $part for $unit is overdue: ${Fmt.money(t.dues.owed)} '
          'for $months. Please pay it at your earliest. Thank you.';
    }
    return 'Hello $first, a reminder that $part for $unit, ${Fmt.money(t.dues.owed)} for $months, '
        'is due on ${Fmt.yearDay(unpaid.last.dueOn)}. Thank you.';
  }
  final next = t.dues.next;
  if (next == null) return 'Hello $first, thank you: the rent for $unit is paid in full.';
  return 'Hello $first, a reminder that the rent for $unit, ${Fmt.money(next.left)} for ${Fmt.month(next.month)}, '
      'is due on ${Fmt.yearDay(next.dueOn)}. Thank you.';
}

/// "R-1A2B3C4D": the same on every device, as it comes from the id.
String receiptNumber(String id) => 'R-${id.replaceAll('-', '').substring(0, 8).toUpperCase()}';

/// The receipt for [p]: the months it paid and what was still owed just
/// after it.
MoneyReceipt rentReceipt(
  TenancyState t,
  RentPayment p, {
  required UnitState? unit,
  required String issuer,
  List<String> issuerLines = const [],
}) {
  final after = t.after(p);
  final lines = <(String, double)>[];
  var counted = 0.0;
  for (final (month, amount) in after.covers[p.id] ?? const <(DateTime, double)>[]) {
    final m = after.month(month);
    final whole = m == null || (amount - m.amount).abs() < 0.005;
    final suffix = whole ? '' : (m.settled ? ' (rest)' : ' (part)');
    lines.add(('Rent for ${Fmt.month(month)}$suffix', amount));
    counted += amount;
  }
  if (p.amount - counted >= 0.005) lines.add(('More than the rent owed', p.amount - counted));
  final owedMonths = [for (final m in after.unpaid) m.month];
  final upTo = after.paidUpTo;
  final address = unit?.unit.address ?? '';
  return MoneyReceipt(
    title: 'Rent receipt',
    number: receiptNumber(p.id),
    date: p.occurredAt,
    issuer: issuer,
    issuerLines: issuerLines,
    payer: t.name,
    payerPhone: t.person?.phone ?? '',
    about: [?unit?.unit.name, if (address.isNotEmpty) address].join(', '),
    lines: lines,
    amount: p.amount,
    outstanding: after.owed,
    outstandingFor: monthsText(owedMonths),
    paidUpTo: after.owed < 0.005 && upTo != null ? Fmt.month(upTo) : null,
    note: p.note,
  );
}

/// The next rent due of every tenant, and anyone who left owing, in the
/// Rent and Tenants accounts this person can write to: their [DueSource].
Future<List<DueItem>> rentDue(LedgerRepository repo) async {
  final accounts = {
    for (final a in await repo.accounts())
      if (a.type == AccountType.rent && a.canEdit) a.id: a.name,
  };
  if (accounts.isEmpty) return const [];
  final rent = RentRepository(repo);
  bool mine(String accountId) => accounts.containsKey(accountId);
  final book = RentBook.of(
    units: [for (final u in await rent.units()) if (mine(u.accountId)) u],
    tenancies: [for (final t in await rent.tenancies()) if (mine(t.accountId)) t],
    people: [for (final p in await repo.people()) if (mine(p.accountId)) p],
    changes: [for (final c in await rent.changes()) if (mine(c.accountId)) c],
    payments: [for (final p in await rent.payments()) if (mine(p.accountId)) p],
    costs: const [],
  );
  return [
    for (final t in book.tenancies)
      if ((t.dues.unpaid.firstOrNull ?? (t.left ? null : t.dues.next)) case final m?)
        DueItem(
          key: 'rent:${t.id}:${dayCode(m.month)}',
          due: m.dueOn,
          title: accounts[t.tenancy.accountId]!,
          say: (days) => rentReminderText(t, book.unitOf(t.id)?.unit.name ?? '', days),
          before: rentRemindDays,
        ),
  ];
}
