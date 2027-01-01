import 'package:uuid/uuid.dart';

import '../../l10n/instalments_texts.dart';
import '../../l10n/shared_texts.dart';
import 'models.dart';

double _num(Object? v) => (v as num? ?? 0).toDouble();

T _named<T extends Enum>(List<T> values, Object? v) => values.where((e) => e.name == v).firstOrNull ?? values.first;

/// The same on every device: two that write one plan's advance or guarantor while offline write one row.
String instalmentPartId(String planId, String part) => const Uuid().v5(Namespace.url.value, 'cashflow:instalments:$planId:$part');

enum PlanSide {
  collect,
  pay;

  bool get collecting => this == collect;
}

/// Extensions, here and below, so that on the web the texts stay out of the first download.
extension PlanSideText on PlanSide {
  String get label => collecting ? instalmentsWords.sideCollect : instalmentsWords.sidePay;

  /// What was done with money that has moved.
  String get done => doneIn(instalmentsWords, texts);
  String doneIn(InstalmentsTexts words, SharedTexts say) => collecting ? words.received : say.paid;
}

enum PlanEvery { month, week, fortnight }

extension PlanEveryText on PlanEvery {
  String get label => switch (this) {
    PlanEvery.month => instalmentsWords.everyMonth,
    PlanEvery.week => instalmentsWords.everyWeek,
    PlanEvery.fortnight => instalmentsWords.everyFortnight,
  };

  /// After a number of them.
  String get many => switch (this) {
    PlanEvery.month => instalmentsWords.scheduleMonths,
    PlanEvery.week => instalmentsWords.scheduleWeeks,
    PlanEvery.fortnight => instalmentsWords.scheduleInstalments,
  };
}

enum PlanRole { other, guarantor }

/// Only [payment], [advance] and [back] are money that moved.
enum PlanMoneyKind { payment, advance, discount, charge, back }

extension PlanMoneyKindText on PlanMoneyKind {
  String get label => labelIn(instalmentsWords);
  String labelIn(InstalmentsTexts words) => switch (this) {
    PlanMoneyKind.payment => words.kindPayment,
    PlanMoneyKind.advance => words.advance,
    PlanMoneyKind.discount => words.discount,
    PlanMoneyKind.charge => words.lateCharge,
    PlanMoneyKind.back => words.givenBack,
  };
}

enum PlanChangeKind { moved, edited, stopped, resumed }

extension PlanChangeKindText on PlanChangeKind {
  String get label => switch (this) {
    PlanChangeKind.moved => instalmentsWords.changeMoved,
    PlanChangeKind.edited => instalmentsWords.changeEdited,
    PlanChangeKind.stopped => instalmentsWords.changeStopped,
    PlanChangeKind.resumed => instalmentsWords.changeResumed,
  };
}

/// Who gives the papers. One per account: its id is the account's.
class InstalmentSettings {
  final String accountId;
  final String name;
  final String address;
  final String phone;
  final String footer;

  /// Mine, printed only on the agreement.
  final String card;
  final DateTime? createdAt;

  const InstalmentSettings({
    required this.accountId,
    this.name = '',
    this.address = '',
    this.phone = '',
    this.footer = '',
    this.card = '',
    this.createdAt,
  });

  factory InstalmentSettings.fromRow(Map<String, Object?> r) => InstalmentSettings(
    accountId: r['account_id'] as String,
    name: (r['name'] as String?) ?? '',
    address: (r['address'] as String?) ?? '',
    phone: (r['phone'] as String?) ?? '',
    footer: (r['footer'] as String?) ?? '',
    card: (r['card'] as String?) ?? '',
    createdAt: fromIso(r['created_at'] as String),
  );

  Map<String, Object?> toRow(DateTime now) => {
    'id': accountId,
    'account_id': accountId,
    'name': name.trim(),
    'address': address.trim(),
    'phone': phone.trim(),
    'footer': footer.trim(),
    'card': card.trim(),
    'created_at': toIso(createdAt ?? now),
    'updated_at': toIso(now),
  };
}

class InstalmentPlan {
  final String id;
  final String accountId;
  final String personId;
  final PlanSide side;
  final String item;
  final String serial;

  /// Nothing when it is not known, and then no profit is shown.
  final double? cashPrice;
  final double price;
  final double advance;
  final DateTime startOn;
  final PlanEvery every;
  final int remindDays;
  final String note;
  final DateTime? stoppedOn;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const InstalmentPlan({
    required this.id,
    required this.accountId,
    required this.personId,
    this.side = PlanSide.collect,
    this.item = '',
    this.serial = '',
    this.cashPrice,
    required this.price,
    this.advance = 0,
    required this.startOn,
    this.every = PlanEvery.month,
    this.remindDays = 1,
    this.note = '',
    this.stoppedOn,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get stopped => stoppedOn != null;

  factory InstalmentPlan.fromRow(Map<String, Object?> r) => InstalmentPlan(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    personId: r['person_id'] as String,
    side: _named(PlanSide.values, r['side']),
    item: (r['item'] as String?) ?? '',
    serial: (r['serial'] as String?) ?? '',
    cashPrice: (r['cash_price'] as num?)?.toDouble(),
    price: _num(r['price']),
    advance: _num(r['advance']),
    startOn: parseDay(r['start_on'] as String?)!,
    every: _named(PlanEvery.values, r['every']),
    remindDays: (r['remind_days'] as num? ?? 1).toInt(),
    note: (r['note'] as String?) ?? '',
    stoppedOn: parseDay(r['stopped_on'] as String?),
    createdBy: r['created_by'] as String,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'person_id': personId,
    'side': side.name,
    'item': item.trim(),
    'serial': serial.trim(),
    'cash_price': cashPrice,
    'price': price,
    'advance': advance,
    'start_on': dayCode(startOn),
    'every': every.name,
    'remind_days': remindDays,
    'note': note.trim(),
    'stopped_on': stoppedOn == null ? null : dayCode(stoppedOn!),
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

/// The other person of a plan or one of its guarantors, with what is asked of them for this plan.
class InstalmentPerson {
  final String id;
  final String accountId;
  final String planId;
  final String personId;
  final PlanRole role;
  final String card;
  final String address;
  final DateTime createdAt;
  final DateTime updatedAt;

  const InstalmentPerson({
    required this.id,
    required this.accountId,
    required this.planId,
    required this.personId,
    this.role = PlanRole.other,
    this.card = '',
    this.address = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory InstalmentPerson.fromRow(Map<String, Object?> r) => InstalmentPerson(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    planId: r['plan_id'] as String,
    personId: r['person_id'] as String,
    role: _named(PlanRole.values, r['role']),
    card: (r['card'] as String?) ?? '',
    address: (r['address'] as String?) ?? '',
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'plan_id': planId,
    'person_id': personId,
    'role': role.name,
    'card': card.trim(),
    'address': address.trim(),
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

/// One line of a whole list of due days. The list of the latest change counts; the lists before it stay to be read.
class InstalmentDue {
  final String id;
  final String accountId;
  final String planId;

  /// The change this list was made by; none for the days agreed at first.
  final String? changeId;
  final DateTime day;
  final double amount;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  const InstalmentDue({
    required this.id,
    required this.accountId,
    required this.planId,
    this.changeId,
    required this.day,
    required this.amount,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InstalmentDue.fromRow(Map<String, Object?> r) => InstalmentDue(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    planId: r['plan_id'] as String,
    changeId: r['change_id'] as String?,
    day: parseDay(r['day'] as String?)!,
    amount: _num(r['amount']),
    sortOrder: (r['sort_order'] as num? ?? 0).toInt(),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'plan_id': planId,
    'change_id': changeId,
    'day': dayCode(day),
    'amount': amount,
    'sort_order': sortOrder,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

class InstalmentChange {
  final String id;
  final String accountId;
  final String planId;
  final DateTime day;
  final PlanChangeKind kind;

  /// What was changed, in words.
  final String what;
  final String note;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const InstalmentChange({
    required this.id,
    required this.accountId,
    required this.planId,
    required this.day,
    required this.kind,
    this.what = '',
    this.note = '',
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InstalmentChange.fromRow(Map<String, Object?> r) => InstalmentChange(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    planId: r['plan_id'] as String,
    day: parseDay(r['day'] as String?)!,
    kind: _named(PlanChangeKind.values, r['kind']),
    what: (r['what'] as String?) ?? '',
    note: (r['note'] as String?) ?? '',
    createdBy: r['created_by'] as String,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'plan_id': planId,
    'day': dayCode(day),
    'kind': kind.name,
    'what': what.trim(),
    'note': note.trim(),
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

/// Names no instalment: which ones it paid is worked out, oldest first, so payments from two devices both count.
class InstalmentPayment {
  final String id;
  final String accountId;
  final String planId;

  /// The same on every row of one act, such as the last payment and its discount.
  final String receiptId;
  final PlanMoneyKind kind;
  final double amount;
  final DateTime occurredAt;
  final PayMethod method;
  final String note;
  final String? entryId;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const InstalmentPayment({
    required this.id,
    required this.accountId,
    required this.planId,
    required this.receiptId,
    this.kind = PlanMoneyKind.payment,
    required this.amount,
    required this.occurredAt,
    this.method = PayMethod.cash,
    this.note = '',
    this.entryId,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InstalmentPayment.fromRow(Map<String, Object?> r) => InstalmentPayment(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    planId: r['plan_id'] as String,
    receiptId: r['receipt_id'] as String,
    kind: _named(PlanMoneyKind.values, r['kind']),
    amount: _num(r['amount']),
    occurredAt: fromIso(r['occurred_at'] as String),
    method: PayMethod.parse(r['method'] as String?),
    note: (r['note'] as String?) ?? '',
    entryId: r['entry_id'] as String?,
    createdBy: r['created_by'] as String,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'plan_id': planId,
    'receipt_id': receiptId,
    'kind': kind.name,
    'amount': amount,
    'occurred_at': toIso(occurredAt),
    'method': method.name,
    'note': note.trim(),
    'entry_id': entryId,
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}
