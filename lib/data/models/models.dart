import 'dart:convert';

import '../../l10n/shared_texts.dart';
import 'account_type.dart';
import 'pay_details.dart';

export 'account_type.dart';
export 'bill.dart';
export 'booking.dart';
export 'bus.dart';
export 'cash_category.dart';
export 'clinic.dart';
export 'committee.dart';
export 'debt.dart';
export 'fees.dart';
export 'grocery.dart';
export 'group.dart';
export 'instalments.dart';
export 'invoice.dart';
export 'pay_details.dart';
export 'person.dart';
export 'rent.dart';
export 'savings.dart';
export 'shop.dart';
export 'staff.dart';
export 'tailor.dart';
export 'todo.dart';

enum AccountRole {
  owner,
  editor,
  viewer;

  bool get canEdit => this != AccountRole.viewer;
  bool get canManage => this == AccountRole.owner;

  String get label => switch (this) {
    AccountRole.owner => texts.roleOwner,
    AccountRole.editor => texts.roleEditor,
    AccountRole.viewer => texts.viewOnly,
  };

  static AccountRole parse(String? v) =>
      AccountRole.values.firstWhere((r) => r.name == v, orElse: () => owner);
}

/// Nothing was written: the account can only be viewed, or a sync took it off this device ([gone]).
class ViewOnly implements Exception {
  final bool gone;

  /// It is the cash book chosen for the line, not the account on the screen.
  final bool cashBook;

  /// What became of it, for a write that is only the last part of something already saved. Null is that nothing was saved.
  final String? outcome;

  const ViewOnly({this.gone = false, this.cashBook = false, this.outcome});

  ViewOnly but(String? outcome) => ViewOnly(gone: gone, cashBook: cashBook, outcome: outcome);

  @override
  String toString() {
    final outcome = this.outcome ?? texts.nothingSaved;
    if (gone) return cashBook ? texts.cashBookGone(outcome) : texts.accountGone(outcome);
    return cashBook ? texts.cashBookViewOnlyNow(outcome) : texts.accountViewOnlyNow(outcome);
  }
}

enum EntryType {
  cashIn('in'),
  cashOut('out');

  final String code;
  const EntryType(this.code);

  bool get isIn => this == EntryType.cashIn;
  String get label => labelIn(texts);

  String labelIn(SharedTexts t) => isIn ? t.cashIn : t.cashOut;

  static EntryType parse(String v) => v == 'in' ? cashIn : cashOut;
}

/// UTC ISO-8601 text: the same shape works in SQLite and in Postgres `timestamptz`.
String isoNow() => DateTime.now().toUtc().toIso8601String();
String toIso(DateTime d) => d.toUtc().toIso8601String();
DateTime fromIso(String s) => DateTime.parse(s).toLocal();

/// The three letters of its code, and what stands beside an amount.
typedef BookCurrency = ({String code, String symbol});

class Account {
  final String id;
  final String name;
  final String description;
  final String ownerId;

  final AccountRole role;
  final bool isShared;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Kept in its own table, never in `accounts`; null for an Expense Tracker.
  final String? typeCode;

  /// Kept in its own table too; null shows the currency of the device.
  final BookCurrency? currency;

  /// Kept in its own table too; null when nothing is saved.
  final PayDetails? pay;

  const Account({
    required this.id,
    required this.name,
    this.description = '',
    required this.ownerId,
    this.role = AccountRole.owner,
    this.isShared = false,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
    this.typeCode,
    this.currency,
    this.pay,
  });

  bool get canEdit => role.canEdit;

  AccountType? get type => AccountType.fromCode(typeCode);

  /// A type this app no longer has, so no update will open it.
  bool get isProject => typeCode == 'project';

  bool get isCashBook => type?.cashBook ?? false;

  Account copyWith({String? name, String? description, int? sortOrder}) =>
      Account(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        ownerId: ownerId,
        role: role,
        isShared: isShared,
        sortOrder: sortOrder ?? this.sortOrder,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
        typeCode: typeCode,
        currency: currency,
        pay: pay,
      );

  factory Account.fromRow(Map<String, Object?> r) => Account(
    id: r['id'] as String,
    name: r['name'] as String,
    description: (r['description'] as String?) ?? '',
    ownerId: r['owner_id'] as String,
    role: AccountRole.parse(r['role'] as String?),
    isShared: (r['is_shared'] as int? ?? 0) == 1,
    sortOrder: r['sort_order'] as int? ?? 0,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
    typeCode: r['account_type'] as String?,
    currency: switch (r['currency_code']) {
      final String code => (code: code, symbol: r['currency_symbol'] as String),
      _ => null,
    },
    pay: switch (PayDetails(details: r['pay_lines'] as String? ?? '', code: r['pay_code'] as String? ?? '')) {
      PayDetails(isEmpty: true) => null,
      final pay => pay,
    },
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'name': name,
    'description': description,
    'owner_id': ownerId,
    'role': role.name,
    'is_shared': isShared ? 1 : 0,
    'sort_order': sortOrder,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

class Entry {
  final String id;
  final String accountId;
  final EntryType type;
  final double amount;
  final String note;
  final DateTime occurredAt;
  final String? attachment;

  final String? transferId;
  final String createdBy;
  final String updatedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Bumped on every edit, so a sync layer can spot conflicting edits.
  final int version;

  const Entry({
    required this.id,
    required this.accountId,
    required this.type,
    required this.amount,
    this.note = '',
    required this.occurredAt,
    this.attachment,
    this.transferId,
    required this.createdBy,
    required this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
    this.version = 1,
  });

  bool get isIn => type.isIn;
  double get signed => isIn ? amount : -amount;
  bool get wasEdited => version > 1;
  String get title => titleIn(texts);

  String titleIn(SharedTexts t) => note.trim().isEmpty ? type.labelIn(t) : note.trim();

  Entry copyWith({
    EntryType? type,
    double? amount,
    String? note,
    DateTime? occurredAt,
    String? attachment,
    bool clearAttachment = false,
    String? accountId,
  }) => Entry(
    id: id,
    accountId: accountId ?? this.accountId,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    note: note ?? this.note,
    occurredAt: occurredAt ?? this.occurredAt,
    attachment: clearAttachment ? null : (attachment ?? this.attachment),
    transferId: transferId,
    createdBy: createdBy,
    updatedBy: updatedBy,
    createdAt: createdAt,
    updatedAt: updatedAt,
    version: version,
  );

  factory Entry.fromRow(Map<String, Object?> r) => Entry(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    type: EntryType.parse(r['type'] as String),
    amount: (r['amount'] as num).toDouble(),
    note: (r['note'] as String?) ?? '',
    occurredAt: fromIso(r['occurred_at'] as String),
    attachment: r['attachment'] as String?,
    transferId: r['transfer_id'] as String?,
    createdBy: r['created_by'] as String,
    updatedBy: r['updated_by'] as String,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
    version: r['version'] as int? ?? 1,
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'type': type.code,
    'amount': amount,
    'note': note,
    'occurred_at': toIso(occurredAt),
    'attachment': attachment,
    'transfer_id': transferId,
    'created_by': createdBy,
    'updated_by': updatedBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
    'version': version,
  };

  Map<String, Object?> snapshot() => {
    'type': type.code,
    'amount': amount,
    'note': note,
    'occurred_at': toIso(occurredAt),
  };
}

enum ChangeAction {
  created,
  updated,
  deleted;

  static ChangeAction parse(String v) =>
      ChangeAction.values.firstWhere((a) => a.name == v, orElse: () => updated);

  /// What [name] did to a line of a shared cash book. [before] is the amount it had, where that changed.
  String told(String name, {required bool isIn, required String amount, String? before, String note = ''}) {
    final what = switch (this) {
      created => (isIn ? texts.changeAddedIn : texts.changeAddedOut)(name, amount),
      updated when before != null => (isIn ? texts.changeEditedInWas : texts.changeEditedOutWas)(name, amount, before),
      updated => (isIn ? texts.changeEditedIn : texts.changeEditedOut)(name, amount),
      deleted => (isIn ? texts.changeDeletedIn : texts.changeDeletedOut)(name, amount),
    }.trim();
    return note.isEmpty ? what : texts.withNote(what, note);
  }
}

class EntryChange {
  final String id;
  final String accountId;
  final String entryId;
  final ChangeAction action;
  final Map<String, Object?>? before;
  final Map<String, Object?>? after;
  final String changedBy;
  final String changedByName;
  final DateTime changedAt;

  const EntryChange({
    required this.id,
    required this.accountId,
    required this.entryId,
    required this.action,
    this.before,
    this.after,
    required this.changedBy,
    required this.changedByName,
    required this.changedAt,
  });

  factory EntryChange.fromRow(Map<String, Object?> r) {
    Map<String, Object?>? decode(Object? v) =>
        v == null ? null : (jsonDecode(v as String) as Map).cast<String, Object?>();
    return EntryChange(
      id: r['id'] as String,
      accountId: r['account_id'] as String,
      entryId: r['entry_id'] as String,
      action: ChangeAction.parse(r['action'] as String),
      before: decode(r['old_data']),
      after: decode(r['new_data']),
      changedBy: r['changed_by'] as String,
      changedByName: (r['changed_by_name'] as String?) ?? '',
      changedAt: fromIso(r['changed_at'] as String),
    );
  }

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'entry_id': entryId,
    'action': action.name,
    'old_data': before == null ? null : jsonEncode(before),
    'new_data': after == null ? null : jsonEncode(after),
    'changed_by': changedBy,
    'changed_by_name': changedByName,
    'changed_at': toIso(changedAt),
  };

  List<String> get changedFields {
    if (before == null || after == null) return const [];
    return after!.keys.where((k) => before![k] != after![k]).toList();
  }
}

/// Someone without a name is saved as `You` in every language, and so are the lines they write.
const namelessYou = 'You';

String personName(String saved) => saved == namelessYou ? texts.you : saved;

/// Only after accepting an invite does a person see the account and its change history.
enum MemberStatus {
  active,
  pending,
  declined;

  static MemberStatus parse(String? v) =>
      MemberStatus.values.firstWhere((s) => s.name == v, orElse: () => active);
}

class AccountMember {
  final String id;
  final String accountId;

  /// Until the person's user id is known: `email:<address>` or `phone:<number>`.
  final String userId;
  final String displayName;
  final String email;
  final String phone;
  final AccountRole role;
  final MemberStatus status;
  final DateTime joinedAt;

  const AccountMember({
    required this.id,
    required this.accountId,
    required this.userId,
    required this.displayName,
    this.email = '',
    this.phone = '',
    required this.role,
    this.status = MemberStatus.active,
    required this.joinedAt,
  });

  bool get isPending => status == MemberStatus.pending;

  String get label => displayName.isNotEmpty ? personName(displayName) : (email.isNotEmpty ? email : phone);

  factory AccountMember.fromRow(Map<String, Object?> r) => AccountMember(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    userId: r['user_id'] as String,
    displayName: (r['display_name'] as String?) ?? '',
    email: (r['email'] as String?) ?? '',
    phone: (r['phone'] as String?) ?? '',
    role: AccountRole.parse(r['role'] as String?),
    status: MemberStatus.parse(r['status'] as String?),
    joinedAt: fromIso(r['joined_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'user_id': userId,
    'display_name': displayName,
    'email': email,
    'phone': phone,
    'role': role.name,
    'status': status.name,
    'joined_at': toIso(joinedAt),
  };
}

String normalizePhone(String raw, {String defaultCountryCode = '92'}) {
  var d = raw.replaceAll(RegExp(r'[^0-9+]'), '');
  if (d.startsWith('00')) d = '+${d.substring(2)}';
  if (d.startsWith('+')) return '+${d.substring(1).replaceAll('+', '')}';
  if (d.startsWith('0')) return '+$defaultCountryCode${d.substring(1)}';
  return d.isEmpty ? '' : '+$d';
}
