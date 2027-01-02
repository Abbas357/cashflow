import 'dart:math' as math;

import '../core/utils/formatters.dart';
import '../core/utils/phone_search.dart';
import '../data/models/models.dart';
import '../data/repositories/ledger_repository.dart';
import '../data/repositories/tailor_repository.dart';
import '../l10n/shared_texts.dart';
import '../l10n/tailor_texts.dart';
import '../services/receipt.dart';
import '../services/notifier.dart' show thingAddress;
import '../services/reminders.dart';
import 'dues.dart';
import 'how_to_pay.dart';

export '../data/models/tailor_start.dart';
export '../services/receipt.dart' show receiptNumber;
export 'dues.dart';

int _cents(num v) => (v * 100).round();

double _money(int cents) => cents / 100;

String piecesText(int n) => tailorWords.piecesCount(n);

String lateText(int days) => tailorWords.lateBy(days);

/// More than a fifth away from the last one: asked about once, never refused.
bool farFrom(double now, double last) => (now - last).abs() > last / 5 + 1e-9;

typedef MeasureChange = ({TailorField field, double? was, double? now});

/// What changed from [last] to [now], both read in the unit of [now].
List<MeasureChange> changesFrom(TailorSet? last, TailorSet now, TailorGarment garment) {
  if (last == null) return const [];
  return [
    for (final f in garment.fields)
      // Switched off since: it is not asked for, so it was not left empty.
      if (!f.hidden || now.values.containsKey(f.id))
        if ((last.valueIn(now.unit, f.id), now.values[f.id]) case (final was, final v) when was != v) (field: f, was: was, now: v),
  ];
}

String changeText(MeasureChange c, TailorUnit unit) => switch ((c.now, c.was)) {
  (final now?, final was?) => tailorWords.measureWas(c.field.name, unit.text(now), unit.text(was)),
  (final now?, _) => tailorWords.measureIsNew(c.field.name, unit.text(now)),
  (_, final was?) => tailorWords.measureLeftEmpty(c.field.name, unit.text(was)),
  _ => c.field.name,
};

class OrderState {
  final TailorOrder order;

  /// Null while the person has not reached this device yet.
  final Person? person;
  final TailorCustomer? customer;
  final List<TailorItem> items;
  final List<TailorPayment> payments;
  final DateTime today;

  /// Another order was given the same number first, on another device.
  final bool clash;

  const OrderState(this.order, this.person, this.customer, this.items, this.payments, this.today, {this.clash = false});

  String get id => order.id;
  String get name => person?.name ?? tailorWords.customer;
  String get number => '${order.number}';
  bool get counts => !order.cancelled;

  double get subtotal => _money(items.fold(0, (s, i) => s + _cents(i.price) * i.quantity));
  double get total => _money(math.max(0, _cents(subtotal) - _cents(order.discount)));
  double get paid => _money(payments.fold(0, (s, p) => s + _cents(p.amount)));
  double get balance => counts ? _money(math.max(0, _cents(total) - _cents(paid))) : 0;
  bool get owing => balance >= 0.005;

  /// Paid past the total: the order was changed on another device after a payment there.
  double get overpaid => _money(math.max(0, _cents(paid) - _cents(total)));

  int get pieces => items.fold(0, (n, i) => n + i.quantity);

  Iterable<TailorItem> get left => items.where((i) => i.stage != TailorStage.delivered);

  int get piecesLeft => left.fold(0, (n, i) => n + i.quantity);

  /// The garment that is least far; an order is Ready only when all of them are.
  TailorStage get stage => items.isEmpty ? TailorStage.taken : TailorStage.values[items.map((i) => i.stage.index).reduce(math.min)];

  bool get delivered => counts && items.isNotEmpty && left.isEmpty;

  /// Still to be made or collected.
  bool get open => counts && !delivered;

  bool get ready => open && stage == TailorStage.ready;

  int get lateDays => open && order.deliveryOn.isBefore(today) ? daysBetween(order.deliveryOn, today) : 0;

  /// When the last of it was given.
  DateTime? get deliveredAt {
    if (!delivered) return null;
    final days = [for (final i in items) ?i.deliveredAt]..sort();
    return days.lastOrNull;
  }

  String get garments => [for (final i in items) i.quantity == 1 ? i.name : '${i.quantity} ${i.name}'].join(', ');
}

/// One payment as the customer made it: its rows may pay several orders.
class TailorReceipt {
  final String id;
  final List<(OrderState, TailorPayment)> rows;

  const TailorReceipt(this.id, this.rows);

  TailorPayment get first => rows.first.$2;
  DateTime get at => first.occurredAt;
  PayMethod get method => first.method;
  String get note => first.note;
  String? get entryId => first.entryId;
  String get personId => rows.first.$1.order.personId;
  double get amount => _money(rows.fold(0, (s, r) => s + _cents(r.$2.amount)));
}

class ClientState {
  final Person person;

  /// Null for a person whose own row has not reached this device yet.
  final TailorCustomer? customer;

  /// Newest first.
  final List<OrderState> orders;

  /// Newest first.
  final List<TailorSet> sets;

  /// Another customer was given the same number first, on another device.
  final bool clash;

  const ClientState(this.person, this.customer, this.orders, this.sets, {this.clash = false});

  String get id => person.id;
  String get name => person.name;
  String get number => customer == null ? '' : '${customer!.number}';
  TailorFigure get figure => customer?.figure ?? TailorFigure.man;
  double get owed => _money(orders.fold(0, (s, o) => s + _cents(o.balance)));
  bool get owing => owed >= 0.005;

  /// The day the oldest order still owed was taken.
  DateTime? get owingSince {
    final days = [for (final o in orders) if (o.owing) o.order.takenOn]..sort();
    return days.firstOrNull;
  }

  Iterable<TailorSet> setsFor(String garmentId) => sets.where((s) => s.garmentId == garmentId);

  TailorSet? latest(String garmentId) => setsFor(garmentId).firstOrNull;
}

enum OrderFilter {
  all,
  late,
  today,
  week,
  ready,
  delivered;

  String get label => switch (this) {
    all => tailorWords.filterAll,
    late => texts.late,
    today => texts.today,
    week => tailorWords.filterWeek,
    ready => tailorWords.ready,
    delivered => tailorWords.delivered,
  };
}

typedef MonthOrders = ({DateTime month, int orders, int pieces, int delivered, double value, double received});
typedef WorkDay = ({DateTime day, Map<TailorStage, int> pieces});
typedef GarmentSales = ({String name, int orders, int pieces, double value});

class TailorBook {
  final TailorSettings settings;

  /// In the shop's order, hidden ones included.
  final List<TailorGarment> garments;

  /// By name.
  final List<ClientState> customers;

  /// The ones to make by delivery day, urgent first on a day, then delivered, then cancelled, newest first.
  final List<OrderState> orders;

  /// Every set an order may name, deleted ones included.
  final Map<String, TailorSet> sets;
  final DateTime today;

  TailorBook(this.settings, this.garments, this.customers, this.orders, this.sets, this.today);

  static final empty = TailorBook(const TailorSettings(accountId: ''), const [], const [], const [], const {}, DateTime(2000));

  late final Map<String, OrderState> _order = {for (final o in orders) o.id: o};
  late final Map<String, ClientState> _customer = {for (final c in customers) c.id: c};
  late final Map<String, TailorGarment> _garment = {for (final g in garments) g.id: g};

  OrderState? order(String id) => _order[id];
  ClientState? customer(String personId) => _customer[personId];
  TailorGarment? garment(String id) => _garment[id];

  List<TailorGarment> get made => [for (final g in garments) if (!g.hidden) g];

  /// The set of the same customer and garment before [s].
  TailorSet? before(TailorSet s) {
    final own = customer(s.personId)?.setsFor(s.garmentId).toList() ?? const <TailorSet>[];
    final i = own.indexWhere((x) => x.id == s.id);
    return i < 0 ? null : own.elementAtOrNull(i + 1);
  }

  Iterable<OrderState> get counted => orders.where((o) => o.counts);
  Iterable<OrderState> get open => orders.where((o) => o.open);
  Iterable<OrderState> get late => open.where((o) => o.lateDays > 0);
  Iterable<OrderState> get toDeliverToday => open.where((o) => o.order.deliveryOn == today);
  Iterable<OrderState> get trialsToday => open.where((o) => o.order.trialOn == today);
  Iterable<OrderState> get ready => open.where((o) => o.ready);

  double get toCollect => _money(counted.fold(0, (s, o) => s + _cents(o.balance)));

  /// Owed on clothes the customer already has.
  double get owedOnDelivered => _money(counted.where((o) => o.delivered).fold(0, (s, o) => s + _cents(o.balance)));

  double takenIn(DateTime from, DateTime to) => _money(counted.where((o) => _within(o.order.takenOn, from, to)).fold(0, (s, o) => s + _cents(o.total)));

  /// Money on an order that was cancelled on another device was still received, until it is taken back.
  double receivedIn(DateTime from, DateTime to) => _money(
    orders.fold(0, (s, o) => s + o.payments.where((p) => _within(p.occurredAt, from, to)).fold(0, (t, p) => t + _cents(p.amount))),
  );

  DateTime get _month => monthOf(today);
  double get takenThisMonth => takenIn(_month, monthAfter(_month, 1));
  double get receivedThisMonth => receivedIn(_month, monthAfter(_month, 1));

  int get nextCustomerNumber => customers.fold(0, (n, c) => math.max(n, c.customer?.number ?? 0)) + 1;

  /// Pieces still to give on [day], leaving out the order being changed.
  int promisedOn(DateTime day, {String? except}) =>
      open.where((o) => o.order.deliveryOn == dayOf(day) && o.id != except).fold(0, (n, o) => n + o.piecesLeft);

  List<OrderState> shown(OrderFilter filter, [String search = '']) {
    final week = dayAfter(today, 7);
    return [
      for (final o in orders)
        if (switch (filter) {
              OrderFilter.all => true,
              OrderFilter.late => o.lateDays > 0,
              OrderFilter.today => o.open && (o.order.deliveryOn == today || o.order.trialOn == today),
              OrderFilter.week => o.open && !o.order.deliveryOn.isBefore(today) && o.order.deliveryOn.isBefore(week),
              OrderFilter.ready => o.ready,
              OrderFilter.delivered => o.delivered,
            } &&
            _finds(search, o.name, o.person?.phone ?? '', ['${o.customer?.number ?? ''}', o.number]))
          o,
    ];
  }

  List<ClientState> find(String search) => [
    for (final c in customers)
      if (_finds(search, c.name, c.person.phone, [c.number])) c,
  ];

  /// What [amount] from [personId] pays: the oldest order still owed first. More than they owe is refused.
  List<(OrderState, double)> allocate(String personId, double amount) {
    final owing = [for (final o in counted) if (o.order.personId == personId && o.owing) o]..sort(_oldestFirst);
    var left = _cents(amount);
    if (left > owing.fold(0, (s, o) => s + _cents(o.balance))) throw TailorRefused(tailorWords.refuseMoreThanOwed);
    final out = <(OrderState, double)>[];
    for (final o in owing) {
      if (left <= 0) break;
      final take = math.min(left, _cents(o.balance));
      out.add((o, _money(take)));
      left -= take;
    }
    return out;
  }

  static int _oldestFirst(OrderState a, OrderState b) {
    final d = a.order.takenOn.compareTo(b.order.takenOn);
    if (d != 0) return d;
    final n = a.order.number.compareTo(b.order.number);
    return n != 0 ? n : a.order.createdAt.compareTo(b.order.createdAt);
  }

  /// Newest first.
  late final List<TailorReceipt> receipts = () {
    final rows = <String, List<(OrderState, TailorPayment)>>{};
    for (final o in orders) {
      for (final p in o.payments) {
        (rows[p.receiptId] ??= []).add((o, p));
      }
    }
    return [for (final MapEntry(:key, :value) in rows.entries) TailorReceipt(key, value..sort((a, b) => _oldestFirst(a.$1, b.$1)))]..sort((a, b) {
      final d = b.at.compareTo(a.at);
      return d != 0 ? d : b.first.createdAt.compareTo(a.first.createdAt);
    });
  }();

  TailorReceipt? receipt(String id) => receipts.where((r) => r.id == id).firstOrNull;

  // Reports

  DateTime? get firstMonth {
    final days = [
      for (final o in orders) ...[if (o.counts) o.order.takenOn, for (final p in o.payments) p.occurredAt],
    ]..sort();
    return days.isEmpty ? null : monthOf(days.first);
  }

  /// Taken and its value by the day an order was taken; delivered and received by the day it happened.
  MonthOrders monthOrders(DateTime month) {
    final m = monthOf(month), next = monthAfter(m, 1);
    final taken = counted.where((o) => _within(o.order.takenOn, m, next));
    return (
      month: m,
      orders: taken.length,
      pieces: taken.fold(0, (n, o) => n + o.pieces),
      delivered: counted.fold(
        0,
        (n, o) => n + o.items.where((i) => i.deliveredAt != null && _within(i.deliveredAt!, m, next)).fold(0, (s, i) => s + i.quantity),
      ),
      value: takenIn(m, next),
      received: receivedIn(m, next),
    );
  }

  /// Pieces not yet given, by the day they were promised for.
  List<WorkDay> get work {
    final days = <DateTime, Map<TailorStage, int>>{};
    for (final o in open) {
      final day = days[o.order.deliveryOn] ??= {};
      for (final i in o.left) {
        day[i.stage] = (day[i.stage] ?? 0) + i.quantity;
      }
    }
    return [for (final MapEntry(:key, :value) in days.entries) (day: key, pieces: value)]..sort((a, b) => a.day.compareTo(b.day));
  }

  /// By the day the order was taken, before any discount. Most pieces first.
  List<GarmentSales> garmentSales(DateTime from, DateTime to) {
    final names = <String, String>{}, orders = <String, Set<String>>{}, pieces = <String, int>{}, value = <String, int>{};
    for (final o in counted) {
      if (!_within(o.order.takenOn, from, to)) continue;
      for (final i in o.items) {
        names[i.garmentId] = garment(i.garmentId)?.name ?? i.name;
        (orders[i.garmentId] ??= {}).add(o.id);
        pieces[i.garmentId] = (pieces[i.garmentId] ?? 0) + i.quantity;
        value[i.garmentId] = (value[i.garmentId] ?? 0) + _cents(i.price) * i.quantity;
      }
    }
    return [
      for (final MapEntry(key: id, value: name) in names.entries) (name: name, orders: orders[id]!.length, pieces: pieces[id]!, value: _money(value[id]!)),
    ]..sort((a, b) => a.pieces == b.pieces ? b.value.compareTo(a.value) : b.pieces.compareTo(a.pieces));
  }

  /// Everyone who owes, the oldest debt first.
  List<ClientState> get dues => [for (final c in customers) if (c.owing) c]..sort((a, b) => a.owingSince!.compareTo(b.owingSince!));

  static TailorBook of(TailorRows rows, List<Person> people, {DateTime? now}) {
    final today = dayOf(now ?? DateTime.now());
    final persons = {for (final p in people) p.id: p};
    final customers = {for (final c in rows.customers) c.personId: c};
    final itemsOf = <String, List<TailorItem>>{};
    for (final i in rows.items) {
      (itemsOf[i.orderId] ??= []).add(i);
    }
    final paidOf = <String, List<TailorPayment>>{};
    for (final p in rows.payments) {
      (paidOf[p.orderId] ??= []).add(p);
    }
    // Two devices working offline can give one number twice: the one made first keeps it.
    final orderFirst = _first([for (final o in rows.orders) (o.id, o.number, o.createdAt)]);
    final customerFirst = _first([for (final c in rows.customers) (c.id, c.number, c.createdAt)]);
    final orders = [
      for (final o in rows.orders)
        OrderState(o, persons[o.personId], customers[o.personId], itemsOf[o.id] ?? const [], paidOf[o.id] ?? const [], today, clash: orderFirst[o.number] != o.id),
    ]..sort(_byDelivery);
    final ordersOf = <String, List<OrderState>>{};
    for (final o in orders) {
      (ordersOf[o.order.personId] ??= []).add(o);
    }
    final setsOf = <String, List<TailorSet>>{};
    for (final s in rows.sets.reversed) {
      (setsOf[s.personId] ??= []).add(s);
    }
    return TailorBook(
      rows.settings,
      rows.garments,
      [
        for (final p in people)
          ClientState(
            p,
            customers[p.id],
            [...?ordersOf[p.id]]..sort((a, b) => _oldestFirst(b, a)),
            setsOf[p.id] ?? const [],
            clash: customers[p.id] != null && customerFirst[customers[p.id]!.number] != p.id,
          ),
      ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
      orders,
      {for (final s in [...rows.usedSets, ...rows.sets]) s.id: s},
      today,
    );
  }

  static Map<int, String> _first(List<(String, int, DateTime)> given) {
    final first = <int, (String, int, DateTime)>{};
    for (final g in given) {
      final had = first[g.$2];
      final d = had == null ? -1 : g.$3.compareTo(had.$3);
      if (d < 0 || (d == 0 && g.$1.compareTo(had!.$1) < 0)) first[g.$2] = g;
    }
    return {for (final MapEntry(:key, :value) in first.entries) key: value.$1};
  }

  static int _byDelivery(OrderState a, OrderState b) {
    int group(OrderState o) => o.open ? 0 : (o.delivered ? 1 : 2);
    final g = group(a).compareTo(group(b));
    if (g != 0) return g;
    if (!a.open) {
      final d = (b.deliveredAt ?? b.order.deliveryOn).compareTo(a.deliveredAt ?? a.order.deliveryOn);
      return d != 0 ? d : _oldestFirst(b, a);
    }
    final d = a.order.deliveryOn.compareTo(b.order.deliveryOn);
    if (d != 0) return d;
    if (a.order.urgent != b.order.urgent) return a.order.urgent ? -1 : 1;
    return _oldestFirst(a, b);
  }
}

bool _within(DateTime d, DateTime from, DateTime to) => !d.isBefore(from) && d.isBefore(to);

bool _finds(String search, String name, String phone, List<String> numbers) {
  final q = search.trim().toLowerCase();
  if (q.isEmpty || name.toLowerCase().contains(q) || numbers.contains(q.replaceFirst('#', ''))) return true;
  final digits = q.replaceAll(RegExp(r'\D'), '');
  // Three digits or more, so that a customer's number is not lost among the phones.
  return digits.length >= 3 && digits.length == q.replaceAll(RegExp(r'[\s+()-]'), '').length && phoneHas(phone, digits);
}

/// 0300 1234567 and +92 300 1234567 are one number.
String _first(String name) => name.trim().split(RegExp(r'\s+')).first;

/// "Your clothes are ready" with the balance, or that the trial is near, or what is owed on delivered ones. [pay] goes where a balance is named.
String tailorAskText(OrderState o, String shop, {PayDetails? pay}) {
  final t = tailorWords;
  final name = _first(o.name), at = shop.trim(), from = at.isEmpty ? 'none' : 'shop', day = Fmt.day(o.order.deliveryOn);
  final owes = o.owing ? t.askOwes(Fmt.money(o.balance)) : null;
  final List<String?> said;
  var asks = owes != null;
  if (o.delivered) {
    said = [t.askOwed(from, name, Fmt.money(o.balance), o.number, at), t.askThanks];
  } else if (o.ready) {
    said = [t.askReady(from, name, at, o.number), owes, t.askThanks];
  } else if (o.order.trialOn case final trial? when !trial.isBefore(o.today)) {
    asks = false;
    said = [
      switch (daysBetween(o.today, trial)) {
        0 => t.askTrialToday(from, name, at, o.number),
        1 => t.askTrialTomorrow(from, name, at, o.number),
        _ => t.askTrialOn(from, name, at, Fmt.day(trial), o.number),
      },
      t.askThanks,
    ];
  } else if (o.lateDays > 0) {
    said = [t.askLate(from, name, at, o.number, day), owes];
  } else {
    said = [t.askWillBeReady(from, name, at, day, o.number), owes, t.askThanks];
  }
  return withHowToPay(said.nonNulls.join(' '), asks ? pay : null);
}

/// For everything a customer owes, over all their orders.
String tailorDuesText(ClientState c, String shop, {PayDetails? pay}) {
  final t = tailorWords;
  final at = shop.trim();
  final orders = [for (final o in c.orders.reversed) if (o.owing) t.orderInside(o.number)].join(texts.comma);
  return withHowToPay('${t.askDues(at.isEmpty ? 'none' : 'shop', _first(c.name), Fmt.money(c.owed), at, orders)} ${t.askThanks}', pay);
}

String trialSay(OrderState o, int days) => switch (days) {
  0 => tailorWords.dueTrialToday(o.number, o.name),
  1 => tailorWords.dueTrialTomorrow(o.number, o.name),
  _ => tailorWords.dueTrialIn(days, o.number, o.name),
};

String deliverySay(OrderState o, int days) {
  final when = switch (days) {
    < 0 => lateText(-days),
    0 => tailorWords.dueToday,
    1 => tailorWords.dueTomorrow,
    _ => tailorWords.dueInDays(days),
  };
  final say = o.ready ? tailorWords.dueDeliverReady : tailorWords.dueDeliver;
  return say(when, o.number, o.name, piecesText(o.piecesLeft));
}

MoneyReceipt tailorPayment(TailorReceipt r, TailorBook book, {required String shop, PayDetails? pay, TailorTexts? texts, SharedTexts? say}) {
  final t = texts ?? tailorWords;
  final shared = say ?? sharedTexts.now;
  final owed = book.customer(r.personId)?.owed ?? 0;
  final s = book.settings;
  return MoneyReceipt(
    texts: shared,
    title: t.receiptPayment,
    number: receiptNumber(r.id),
    date: r.at,
    issuer: shop,
    issuerLines: [for (final l in [s.address, s.phone]) if (l.trim().isNotEmpty) l.trim()],
    payer: r.rows.first.$1.name,
    payerPhone: r.rows.first.$1.person?.phone ?? '',
    about: t.receiptOrders(r.rows.length, [for (final (o, _) in r.rows) o.number].join(shared.comma)),
    lines: [for (final (o, p) in r.rows) (t.orderNumbered(o.number), p.amount)],
    amount: r.amount,
    outstanding: owed,
    outstandingFor: owed >= 0.005 ? t.receiptAllOrders : '',
    pay: pay,
    note: [r.method.label, if (r.note.trim().isNotEmpty) r.note.trim()].join(shared.comma),
  );
}

/// A delivery the day before, on the day, and while it is late; a trial the day before and on the day only.
List<DueItem> tailorDueOf(TailorBook book, Account account, {bool today = false}) => [
  for (final o in book.open) ...[
    DueItem(
      key: 'tailor:delivery:${o.id}',
      due: o.order.deliveryOn,
      title: account.name,
      account: account.id,
      say: (days) => deliverySay(o, days),
      address: today ? thingAddress(account.id, o.id) : null,
    ),
    if (o.order.trialOn case final trial? when !today || !trial.isBefore(book.today))
      for (final ahead in today ? const [0] : const [1, 0])
        DueItem(
          key: 'tailor:trial$ahead:${o.id}',
          due: dayAfter(trial, -ahead),
          title: account.name,
          account: account.id,
          say: (days) => trialSay(o, today ? days : ahead),
          nudge: true,
          address: today ? thingAddress(account.id, o.id) : null,
        ),
  ],
];

Future<List<DueItem>> tailorDue(LedgerRepository ledger, {DueAsk ask = const DueAsk()}) async {
  await tailorTexts.follow();
  final repo = TailorRepository(ledger);
  return [
    for (final a in await ledger.accounts())
      if (a.type == AccountType.tailor && ask.wants(a))
        ...tailorDueOf(TailorBook.of(await repo.read(a.id), await ledger.people(accountId: a.id)), a, today: ask.today),
  ];
}
