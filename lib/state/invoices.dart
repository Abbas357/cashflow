import 'dart:math' as math;

import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../data/repositories/invoice_repository.dart';
import '../data/repositories/ledger_repository.dart';
import '../l10n/invoices_texts.dart';
import '../l10n/shared_texts.dart';
import '../services/receipt.dart';
import '../services/notifier.dart' show thingAddress;
import '../services/reminders.dart';
import 'dues.dart';
import 'how_to_pay.dart';
import 'invoice_paper.dart';

export 'dues.dart';
export 'invoice_paper.dart';

int _cents(num v) => (v * 100).round();

double _money(int cents) => cents / 100;

enum InvoiceStatus {
  estimate,
  unpaid,
  partPaid,
  paid,
  overdue,
  cancelled;

  String get label => switch (this) {
    estimate => invoicesWords.estimate,
    unpaid => invoicesWords.unpaid,
    partPaid => texts.partPaid,
    paid => texts.paid,
    overdue => texts.overdue,
    cancelled => invoicesWords.cancelled,
  };
}

/// How long an unpaid invoice has been late; [notDue] is not late yet.
enum InvoiceAge {
  notDue,
  upTo30,
  upTo60,
  upTo90,
  more;

  String get label => switch (this) {
    notDue => invoicesWords.ageNotDue,
    upTo30 => invoicesWords.ageTo30,
    upTo60 => invoicesWords.ageTo60,
    upTo90 => invoicesWords.ageTo90,
    more => invoicesWords.ageMore,
  };

  static InvoiceAge of(int lateDays) => switch (lateDays) {
    <= 0 => notDue,
    <= 30 => upTo30,
    <= 60 => upTo60,
    <= 90 => upTo90,
    _ => more,
  };
}

class InvoiceState {
  final Invoice invoice;

  /// Null while the person has not reached this device yet.
  final Person? person;

  final List<InvoiceLine> lines;
  final List<InvoicePayment> payments;
  final DateTime today;

  /// Another invoice was given the same number first, on another device.
  final bool clash;

  late final InvoiceSums sums = InvoiceSums.of(
    [for (final l in lines) (what: l.what, quantity: l.quantity, price: l.price)],
    discount: invoice.discount,
    kind: invoice.discountKind,
    taxPercent: invoice.taxPercent,
  );

  InvoiceState(this.invoice, this.person, this.lines, this.payments, this.today, {this.clash = false});

  String get id => invoice.id;
  String get name => person?.name ?? invoicesWords.customer;
  String get number => invoice.numberText;

  /// Issued and not cancelled: only these are in any total.
  bool get counts => invoice.issued && !invoice.cancelled;

  double get total => sums.total;

  double get paid => _money(payments.fold(0, (s, p) => s + _cents(p.amount)));

  double get balance => _money(math.max(0, _cents(total) - _cents(paid)));

  bool get owing => counts && balance >= 0.005;

  /// Paid past the total: the invoice was changed on another device after a payment there.
  double get overpaid => _money(math.max(0, _cents(paid) - _cents(total)));

  int get lateDays => owing && invoice.dueOn.isBefore(dayOf(today)) ? daysBetween(invoice.dueOn, today) : 0;

  InvoiceAge get age => InvoiceAge.of(lateDays);

  InvoiceStatus get status {
    if (invoice.cancelled) return InvoiceStatus.cancelled;
    if (!invoice.issued) return InvoiceStatus.estimate;
    if (!owing) return InvoiceStatus.paid;
    if (lateDays > 0) return InvoiceStatus.overdue;
    return paid >= 0.005 ? InvoiceStatus.partPaid : InvoiceStatus.unpaid;
  }

  String get statusLabel => status == InvoiceStatus.overdue ? dueIn(-lateDays) : status.label;

  /// Paid already, so its lines and money can no longer change.
  bool get locked => invoice.cancelled || payments.isNotEmpty;
}

/// One payment as the customer made it: its rows may pay several invoices.
class InvoiceReceipt {
  final String id;
  final List<(InvoiceState, InvoicePayment)> rows;

  const InvoiceReceipt(this.id, this.rows);

  InvoicePayment get first => rows.first.$2;
  DateTime get at => first.occurredAt;
  PayMethod get method => first.method;
  String get note => first.note;
  String? get entryId => first.entryId;
  String get personId => rows.first.$1.invoice.personId;
  double get amount => _money(rows.fold(0, (s, r) => s + _cents(r.$2.amount)));
}

class CustomerState {
  final Person person;
  final List<InvoiceState> invoices;

  const CustomerState(this.person, this.invoices);

  Iterable<InvoiceState> get _counted => invoices.where((i) => i.counts);

  double get invoiced => _money(_counted.fold(0, (s, i) => s + _cents(i.total)));
  double get paid => _money(_counted.fold(0, (s, i) => s + _cents(i.paid)));
  double get owed => _money(_counted.fold(0, (s, i) => s + _cents(i.balance)));
  bool get owing => owed >= 0.005;
  int get lateDays => _counted.fold(0, (s, i) => math.max(s, i.lateDays));

  /// The due day of the oldest invoice still owed.
  DateTime? get owingSince {
    final days = [for (final i in _counted) if (i.owing) i.invoice.dueOn]..sort();
    return days.firstOrNull;
  }
}

typedef MonthSales = ({DateTime month, double invoiced, double received, double owed, double tax});

class InvoiceBook {
  final InvoiceSettings settings;

  /// Newest first.
  final List<InvoiceState> invoices;

  final List<Person> people;
  final List<InvoiceItem> items;
  final DateTime today;

  const InvoiceBook(this.settings, this.invoices, this.people, this.items, this.today);

  static final empty = InvoiceBook(const InvoiceSettings(accountId: ''), const [], const [], const [], DateTime(2000));

  InvoiceState? invoice(String id) => invoices.where((i) => i.id == id).firstOrNull;

  Iterable<InvoiceState> get counted => invoices.where((i) => i.counts);

  /// Never below one already given, cancelled ones included, whatever their prefix.
  int get nextNumber {
    var top = 0;
    for (final i in invoices) {
      if ((i.invoice.number ?? 0) > top) top = i.invoice.number!;
    }
    return math.max(settings.startNumber, top + 1);
  }

  String get nextNumberText => '${settings.prefix}$nextNumber';

  double invoicedIn(DateTime from, DateTime to) => _money(
    counted.where((i) => !i.invoice.issuedOn.isBefore(from) && i.invoice.issuedOn.isBefore(to)).fold(0, (s, i) => s + _cents(i.total)),
  );

  double receivedIn(DateTime from, DateTime to) => _money(
    counted.fold(
      0,
      (s, i) => s + i.payments.where((p) => !p.occurredAt.isBefore(from) && p.occurredAt.isBefore(to)).fold(0, (t, p) => t + _cents(p.amount)),
    ),
  );

  double get outstanding => _money(counted.fold(0, (s, i) => s + _cents(i.balance)));

  double get overdue => _money(counted.where((i) => i.lateDays > 0).fold(0, (s, i) => s + _cents(i.balance)));

  DateTime get _month => DateTime(today.year, today.month);

  double get invoicedThisMonth => invoicedIn(_month, monthAfter(_month, 1));

  double get receivedThisMonth => receivedIn(_month, monthAfter(_month, 1));

  /// Everyone billed, and anyone in the account with nothing billed yet last.
  List<CustomerState> get customers {
    final byPerson = <String, List<InvoiceState>>{};
    for (final i in invoices) {
      (byPerson[i.invoice.personId] ??= []).add(i);
    }
    return [
      for (final p in people) CustomerState(p, byPerson[p.id] ?? const []),
    ]..sort((a, b) {
      final o = b.owed.compareTo(a.owed);
      return o != 0 ? o : a.person.name.toLowerCase().compareTo(b.person.name.toLowerCase());
    });
  }

  CustomerState? customer(String personId) => customers.where((c) => c.person.id == personId).firstOrNull;

  /// What [amount] from [personId] pays: the oldest invoice still owed first. More than they owe is refused.
  List<(InvoiceState, double)> allocate(String personId, double amount) {
    final open = [
      for (final i in counted)
        if (i.invoice.personId == personId && i.owing) i,
    ]..sort(_oldestFirst);
    var left = _cents(amount);
    final owed = open.fold(0, (s, i) => s + _cents(i.balance));
    if (left > owed) throw ArgumentError.value(amount, 'amount', invoicesWords.refuseOverCustomer);
    final out = <(InvoiceState, double)>[];
    for (final i in open) {
      if (left <= 0) break;
      final take = math.min(left, _cents(i.balance));
      out.add((i, _money(take)));
      left -= take;
    }
    return out;
  }

  static int _oldestFirst(InvoiceState a, InvoiceState b) {
    final d = a.invoice.issuedOn.compareTo(b.invoice.issuedOn);
    if (d != 0) return d;
    final n = (a.invoice.number ?? 0).compareTo(b.invoice.number ?? 0);
    return n != 0 ? n : a.invoice.createdAt.compareTo(b.invoice.createdAt);
  }

  /// Newest first.
  List<InvoiceReceipt> get receipts {
    final rows = <String, List<(InvoiceState, InvoicePayment)>>{};
    for (final i in invoices) {
      for (final p in i.payments) {
        (rows[p.receiptId] ??= []).add((i, p));
      }
    }
    final out = [for (final MapEntry(:key, :value) in rows.entries) InvoiceReceipt(key, value..sort((a, b) => _oldestFirst(a.$1, b.$1)))];
    return out..sort((a, b) {
      final d = b.at.compareTo(a.at);
      return d != 0 ? d : b.first.createdAt.compareTo(a.first.createdAt);
    });
  }

  InvoiceReceipt? receipt(String id) => receipts.where((r) => r.id == id).firstOrNull;

  Map<InvoiceAge, List<InvoiceState>> get byAge {
    final out = {for (final a in InvoiceAge.values) a: <InvoiceState>[]};
    for (final i in counted) {
      if (i.owing) out[i.age]!.add(i);
    }
    for (final list in out.values) {
      list.sort((a, b) => a.invoice.dueOn.compareTo(b.invoice.dueOn));
    }
    return out;
  }

  /// Invoiced and tax by the invoice's date; received by the day it came; owed is what of that month's invoices is still owed.
  MonthSales monthSales(DateTime month) {
    final m = monthOf(month), next = monthAfter(m, 1);
    final made = counted.where((i) => !i.invoice.issuedOn.isBefore(m) && i.invoice.issuedOn.isBefore(next));
    return (
      month: m,
      invoiced: invoicedIn(m, next),
      received: receivedIn(m, next),
      owed: _money(made.fold(0, (s, i) => s + _cents(i.balance))),
      tax: _money(made.fold(0, (s, i) => s + i.sums.tax)),
    );
  }

  bool get taxUsed => counted.any((i) => i.sums.tax > 0);

  DateTime? get firstMonth {
    final days = [for (final i in counted) i.invoice.issuedOn]..sort();
    return days.isEmpty ? null : monthOf(days.first);
  }

  DateTime? get lastMonth {
    final days = [for (final i in counted) i.invoice.issuedOn]..sort();
    return days.isEmpty ? null : monthOf(days.last);
  }

  static InvoiceBook of({
    required InvoiceSettings settings,
    required List<Invoice> invoices,
    required List<InvoiceLine> lines,
    required List<InvoicePayment> payments,
    required List<Person> people,
    List<InvoiceItem> items = const [],
    DateTime? now,
  }) {
    final today = dayOf(now ?? DateTime.now());
    final byId = {for (final p in people) p.id: p};
    final linesOf = <String, List<InvoiceLine>>{};
    for (final l in lines) {
      (linesOf[l.invoiceId] ??= []).add(l);
    }
    final paidOf = <String, List<InvoicePayment>>{};
    for (final p in payments) {
      (paidOf[p.invoiceId] ??= []).add(p);
    }
    // Two devices issuing offline can give one number twice: the one issued first keeps it.
    final firsts = <String, Invoice>{};
    for (final i in invoices) {
      if (i.number == null) continue;
      final key = '${i.prefix}\u0000${i.number}';
      final had = firsts[key];
      if (had == null || _issuedBefore(i, had)) firsts[key] = i;
    }
    final states = [
      for (final i in invoices)
        InvoiceState(
          i,
          byId[i.personId],
          (linesOf[i.id] ?? [])..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
          (paidOf[i.id] ?? [])..sort((a, b) => a.occurredAt.compareTo(b.occurredAt)),
          today,
          clash: i.number != null && firsts['${i.prefix}\u0000${i.number}']!.id != i.id,
        ),
    ]..sort((a, b) {
      final d = b.invoice.issuedOn.compareTo(a.invoice.issuedOn);
      if (d != 0) return d;
      final n = (b.invoice.number ?? 1 << 30).compareTo(a.invoice.number ?? 1 << 30);
      return n != 0 ? n : b.invoice.createdAt.compareTo(a.invoice.createdAt);
    });
    final names = [...people]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return InvoiceBook(settings, states, names, items, today);
  }

  static bool _issuedBefore(Invoice a, Invoice b) {
    final d = a.issuedAt!.compareTo(b.issuedAt!);
    if (d != 0) return d < 0;
    return a.id.compareTo(b.id) < 0;
  }
}

String invoiceAskText(InvoiceState i, String business, {PayDetails? pay}) {
  final first = i.name.trim().split(RegExp(r'\s+')).first;
  final from = business.trim(), owed = Fmt.money(i.balance), due = Fmt.yearDay(i.invoice.dueOn);
  final text = switch ((i.lateDays > 0, from.isEmpty)) {
    (true, true) => invoicesWords.askLate(first, i.number, owed, due),
    (true, false) => invoicesWords.askLateFrom(first, i.number, from, owed, due),
    (false, true) => invoicesWords.askDue(first, i.number, owed, due),
    (false, false) => invoicesWords.askDueFrom(first, i.number, from, owed, due),
  };
  return withHowToPay(text, pay);
}

String invoiceReminderText(InvoiceState i, int days) =>
    invoicesWords.remind(dueIn(days), i.number, i.name, Fmt.money(i.balance));

/// A short text of the invoice, for WhatsApp or a text message.
String invoiceText(InvoiceState i, InvoiceSettings s, String account, {PayDetails? pay, InvoicesTexts? texts, SharedTexts? say}) {
  final words = texts ?? invoicesWords;
  final shared = say ?? sharedTexts.now;
  final line = shared.labelled;
  final day = Fmt.yearDay(i.invoice.issuedOn);
  final b = StringBuffer()
    ..writeln(s.name.trim().isEmpty ? account : s.name.trim())
    ..writeln(i.invoice.issued ? words.invoiceNumbered(i.number) : words.estimate)
    ..writeln(i.invoice.issued ? words.textDateDue(day, Fmt.yearDay(i.invoice.dueOn)) : line(shared.date, day))
    ..writeln(line(words.paperTo, i.name))
    ..writeln();
  for (final l in i.lines) {
    b.writeln(words.textLine(l.what, qtyText(l.quantity), Fmt.money(l.price), Fmt.money(l.quantity * l.price)));
  }
  b.writeln();
  if (i.sums.discount > 0 || i.sums.tax > 0) b.writeln(line(words.subtotal, Fmt.money(i.sums.subtotalAmount)));
  if (i.sums.discount > 0) b.writeln(line(words.discount, '-${Fmt.money(i.sums.discountAmount)}'));
  if (i.sums.tax > 0) b.writeln(line(words.taxPercent(qtyText(i.invoice.taxPercent)), Fmt.money(i.sums.taxAmount)));
  b.writeln(line(shared.total, Fmt.money(i.total)));
  if (i.paid >= 0.005) {
    b
      ..writeln(line(words.paid, Fmt.money(i.paid)))
      ..writeln(line(words.balanceDue, Fmt.money(i.balance)));
  }
  if (s.footer.trim().isNotEmpty) {
    b
      ..writeln()
      ..write(s.footer.trim());
  }
  return withHowToPay(b.toString().trimRight(), i.owing ? pay : null, say: shared);
}

InvoicePaper invoicePaper(InvoiceState i, InvoiceSettings s, {required String business, PayDetails? pay, InvoicesTexts? texts, SharedTexts? say}) {
  final words = texts ?? invoicesWords;
  final inv = i.invoice;
  final pct = inv.discountKind == DiscountKind.percent;
  return InvoicePaper(
    texts: words,
    say: say,
    issuer: business,
    issuerLines: [s.address, s.phone, if (s.taxNumber.trim().isNotEmpty) words.paperTaxNumber(s.taxNumber.trim())],
    estimate: inv.estimate,
    number: inv.estimate ? '' : i.number,
    date: inv.issuedOn,
    due: inv.dueOn,
    customer: i.name,
    customerLines: [?i.person?.phone, ?i.person?.email],
    lines: [for (final l in i.lines) (l.what, l.quantity, l.price, _money(_cents(l.quantity * l.price)))],
    sums: i.sums,
    discountLabel: pct ? words.discountPercent(qtyText(inv.discount)) : words.discount,
    taxLabel: words.taxPercent(qtyText(inv.taxPercent)),
    paid: i.paid,
    balance: i.balance,
    note: inv.note,
    footer: s.footer,
    status: i.statusLabel,
    howToPay: i.owing ? pay : null,
  );
}

CustomerStatement customerStatement(
  CustomerState c, {
  required String issuer,
  List<String> issuerLines = const [],
  DateTime? date,
  PayDetails? pay,
  InvoicesTexts? texts,
  SharedTexts? say,
}) {
  final words = texts ?? invoicesWords;
  final events = <(DateTime, int, String, int, int)>[];
  for (final i in c.invoices) {
    if (!i.counts) continue;
    events.add((i.invoice.issuedOn, 0, words.invoiceNumbered(i.number), _cents(i.total), 0));
    for (final p in i.payments) {
      final note = p.note.trim();
      final what = note.isEmpty ? words.statementPaid(i.number) : words.statementPaidNote(i.number, note);
      events.add((dayOf(p.occurredAt), 1, what, 0, _cents(p.amount)));
    }
  }
  events.sort((a, b) {
    final d = a.$1.compareTo(b.$1);
    return d != 0 ? d : a.$2.compareTo(b.$2);
  });
  var owed = 0;
  final rows = <(DateTime, String, double, double, double)>[];
  for (final (day, _, what, charged, paid) in events) {
    owed += charged - paid;
    rows.add((day, what, _money(charged), _money(paid), _money(owed)));
  }
  return CustomerStatement(
    texts: words,
    say: say,
    issuer: issuer,
    issuerLines: issuerLines,
    customer: c.person.name,
    customerPhone: c.person.phone,
    date: date ?? DateTime.now(),
    rows: rows,
    owed: c.owed,
    pay: pay,
  );
}

MoneyReceipt invoiceReceipt(
  InvoiceReceipt r,
  CustomerState? customer, {
  required String issuer,
  List<String> issuerLines = const [],
  PayDetails? pay,
  InvoicesTexts? texts,
  SharedTexts? say,
}) {
  final words = texts ?? invoicesWords;
  final shared = say ?? sharedTexts.now;
  final person = r.rows.first.$1.person;
  final owed = customer?.owed ?? 0;
  return MoneyReceipt(
    texts: shared,
    title: words.receiptPayment,
    number: receiptNumber(r.id),
    date: r.at,
    issuer: issuer,
    issuerLines: issuerLines,
    payer: r.rows.first.$1.name,
    payerPhone: person?.phone ?? '',
    about: words.receiptInvoices(r.rows.length, [for (final (i, _) in r.rows) i.number].join(shared.comma)),
    lines: [for (final (i, p) in r.rows) (words.invoiceNumbered(i.number), p.amount)],
    amount: r.amount,
    outstanding: owed,
    outstandingFor: owed >= 0.005 ? words.receiptAll : '',
    pay: pay,
    note: [r.method.label, if (r.note.trim().isNotEmpty) r.note.trim()].join(shared.comma),
  );
}

Future<List<DueItem>> invoicesDue(LedgerRepository repo, {DueAsk ask = const DueAsk()}) async {
  await invoicesTexts.follow();
  final accounts = {
    for (final a in await repo.accounts())
      if (a.type == AccountType.invoices && ask.wants(a)) a.id: a.name,
  };
  if (accounts.isEmpty) return const [];
  final store = InvoiceRepository(repo);
  final out = <DueItem>[];
  for (final MapEntry(key: id, value: name) in accounts.entries) {
    final book = InvoiceBook.of(
      settings: InvoiceSettings(accountId: id),
      invoices: await store.invoices(id),
      lines: await store.lines(id),
      payments: await store.payments(id),
      people: await repo.people(accountId: id),
    );
    for (final i in book.counted) {
      if (!i.owing) continue;
      out.add(
        DueItem(
          key: 'invoices:${i.id}',
          due: i.invoice.dueOn,
          title: name,
          account: id,
          say: (days) => invoiceReminderText(i, days),
          before: 0,
          address: ask.today ? thingAddress(id, i.id) : null,
          amount: i.balance,
          side: EntryType.cashIn,
        ),
      );
    }
  }
  return out;
}
