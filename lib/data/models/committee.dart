import '../../l10n/committee_texts.dart';
import '../../l10n/shared_texts.dart';
import 'models.dart';

enum CommitteeEvery {
  weekly('weekly'),
  monthly('monthly'),
  days('days');

  final String code;
  const CommitteeEvery(this.code);

  static CommitteeEvery parse(String? v) => values.where((e) => e.code == v).firstOrNull ?? monthly;
}

/// Apart from the enum, so that on the web the texts stay out of the first download.
extension CommitteeEveryText on CommitteeEvery {
  String get label => switch (this) {
    CommitteeEvery.weekly => texts.periodWeekly,
    CommitteeEvery.monthly => texts.periodMonthly,
    CommitteeEvery.days => committeeWords.everyNDays,
  };
}

enum CommitteeOrder {
  hand('hand'),
  drawAll('draw_all'),
  drawEach('draw_each');

  final String code;
  const CommitteeOrder(this.code);

  bool get draws => this != hand;

  static CommitteeOrder parse(String? v) => values.where((e) => e.code == v).firstOrNull ?? hand;
}

extension CommitteeOrderText on CommitteeOrder {
  String get label => switch (this) {
    CommitteeOrder.hand => committeeWords.orderHand,
    CommitteeOrder.drawAll => committeeWords.orderDrawAll,
    CommitteeOrder.drawEach => committeeWords.orderDrawEach,
  };

  String get description => switch (this) {
    CommitteeOrder.hand => committeeWords.orderHandText,
    CommitteeOrder.drawAll => committeeWords.orderDrawAllText,
    CommitteeOrder.drawEach => committeeWords.orderDrawEachText,
  };
}

/// One per account: its id is the account's id.
class Committee {
  final String accountId;
  final double amount;
  final CommitteeEvery every;

  final int everyDays;

  final DateTime startOn;
  final CommitteeOrder orderBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Committee({
    required this.accountId,
    required this.amount,
    this.every = CommitteeEvery.monthly,
    this.everyDays = 30,
    required this.startOn,
    this.orderBy = CommitteeOrder.hand,
    required this.createdAt,
    required this.updatedAt,
  });

  String get id => accountId;

  Committee copyWith({
    double? amount,
    CommitteeEvery? every,
    int? everyDays,
    DateTime? startOn,
    CommitteeOrder? orderBy,
  }) => Committee(
    accountId: accountId,
    amount: amount ?? this.amount,
    every: every ?? this.every,
    everyDays: everyDays ?? this.everyDays,
    startOn: startOn ?? this.startOn,
    orderBy: orderBy ?? this.orderBy,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
  );

  factory Committee.fromRow(Map<String, Object?> r) => Committee(
    accountId: r['account_id'] as String,
    amount: (r['amount'] as num).toDouble(),
    every: CommitteeEvery.parse(r['every'] as String?),
    everyDays: (r['every_days'] as num?)?.toInt() ?? 30,
    startOn: parseDay(r['start_on'] as String?)!,
    orderBy: CommitteeOrder.parse(r['order_by'] as String?),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'amount': amount,
    'every': every.code,
    'every_days': everyDays,
    'start_on': dayCode(startOn),
    'order_by': orderBy.code,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

class CommitteeShare {
  final String id;
  final String accountId;
  final String personId;

  final int? position;

  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CommitteeShare({
    required this.id,
    required this.accountId,
    required this.personId,
    this.position,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CommitteeShare.fromRow(Map<String, Object?> r) => CommitteeShare(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    personId: r['person_id'] as String,
    position: (r['position'] as num?)?.toInt(),
    sortOrder: (r['sort_order'] as num?)?.toInt() ?? 0,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'person_id': personId,
    'position': position,
    'sort_order': sortOrder,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

class CommitteeDraw {
  final String id;
  final String accountId;
  final int round;
  final String shareId;

  final bool redraw;
  final DateTime drawnAt;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CommitteeDraw({
    required this.id,
    required this.accountId,
    required this.round,
    required this.shareId,
    this.redraw = false,
    required this.drawnAt,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CommitteeDraw.fromRow(Map<String, Object?> r) => CommitteeDraw(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    round: (r['round'] as num).toInt(),
    shareId: r['share_id'] as String,
    redraw: (r['redraw'] as num? ?? 0) != 0,
    drawnAt: fromIso(r['drawn_at'] as String),
    createdBy: r['created_by'] as String,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'round': round,
    'share_id': shareId,
    'redraw': redraw ? 1 : 0,
    'drawn_at': toIso(drawnAt),
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

class CommitteePayment {
  final String id;
  final String accountId;
  final String shareId;
  final int round;
  final double amount;
  final DateTime occurredAt;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CommitteePayment({
    required this.id,
    required this.accountId,
    required this.shareId,
    required this.round,
    required this.amount,
    required this.occurredAt,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CommitteePayment.fromRow(Map<String, Object?> r) => CommitteePayment(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    shareId: r['share_id'] as String,
    round: (r['round'] as num).toInt(),
    amount: (r['amount'] as num).toDouble(),
    occurredAt: fromIso(r['occurred_at'] as String),
    createdBy: r['created_by'] as String,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'share_id': shareId,
    'round': round,
    'amount': amount,
    'occurred_at': toIso(occurredAt),
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

class CommitteePayout {
  final String id;
  final String accountId;
  final int round;
  final String shareId;
  final double amount;
  final DateTime occurredAt;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CommitteePayout({
    required this.id,
    required this.accountId,
    required this.round,
    required this.shareId,
    required this.amount,
    required this.occurredAt,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CommitteePayout.fromRow(Map<String, Object?> r) => CommitteePayout(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    round: (r['round'] as num).toInt(),
    shareId: r['share_id'] as String,
    amount: (r['amount'] as num).toDouble(),
    occurredAt: fromIso(r['occurred_at'] as String),
    createdBy: r['created_by'] as String,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'round': round,
    'share_id': shareId,
    'amount': amount,
    'occurred_at': toIso(occurredAt),
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}
