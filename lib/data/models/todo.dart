import 'package:uuid/uuid.dart';

import '../../core/utils/days.dart';
import '../../l10n/bills_texts.dart';
import 'models.dart';

/// Something made from another thing has the same id on every device: the next of a repeating one, its steps, the payment that finished it and that payment's cash book line.
String todoPartId(String accountId, String part) => const Uuid().v5(Namespace.url.value, 'cashflow:todo:$accountId:$part');

T _named<T extends Enum>(List<T> values, Object? v, T other) => values.where((e) => e.name == v).firstOrNull ?? other;

bool _flag(Object? v) => (v as num? ?? 0) != 0;

String? _code(DateTime? d) => d == null ? null : dayCode(d);

enum TodoKind {
  buy,
  collect,
  pay,
  other;

  /// Which cash book line it can write; none for [other], which is in no total either.
  EntryType? get entry => switch (this) {
    buy || pay => EntryType.cashOut,
    collect => EntryType.cashIn,
    other => null,
  };
}

/// Apart from the enum, so that on the web the texts stay out of the first download.
extension TodoKindText on TodoKind {
  String get label => switch (this) {
    TodoKind.buy => billsWords.kindBuy,
    TodoKind.collect => billsWords.kindCollect,
    TodoKind.pay => billsWords.kindPay,
    TodoKind.other => billsWords.kindOther,
  };
}

enum TodoRepeat {
  never,
  day,
  week,
  month,
  year
}

extension TodoRepeatText on TodoRepeat {
  String get label => switch (this) {
    TodoRepeat.never => billsWords.repeatNever,
    TodoRepeat.day => billsWords.repeatDay,
    TodoRepeat.week => billsWords.repeatWeek,
    TodoRepeat.month => billsWords.repeatMonth,
    TodoRepeat.year => billsWords.repeatYear,
  };
}

class TodoItem {
  final String id;
  final String accountId;
  final TodoKind kind;
  final String title;

  /// Null when none was given. The steps' amounts, when they have any, stand in its place.
  final double? amount;
  final String? personId;
  final DateTime? dueOn;

  /// Minutes after midnight; only with a day.
  final int? dueTime;
  final bool important;
  final String note;
  final TodoRepeat repeats;

  /// The day its repeats are counted from and their time, so the 31st comes back after February and putting one off moves only that one.
  final DateTime? repeatFrom;

  /// The day of the repeats this one stands for, wherever it was put off to.
  final DateTime? repeatOn;
  final int? repeatTime;
  final bool remind;

  /// Reminded this many days before as well; 0 for only on the day.
  final int remindBefore;
  final DateTime? finishedOn;
  final String? finishedBy;
  final DateTime? droppedOn;

  /// The finished one this follows, when a repeat made it.
  final String? afterId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TodoItem({
    required this.id,
    required this.accountId,
    required this.kind,
    required this.title,
    this.amount,
    this.personId,
    this.dueOn,
    this.dueTime,
    this.important = false,
    this.note = '',
    this.repeats = TodoRepeat.never,
    this.repeatFrom,
    this.repeatOn,
    this.repeatTime,
    this.remind = true,
    this.remindBefore = 0,
    this.finishedOn,
    this.finishedBy,
    this.droppedOn,
    this.afterId,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isOpen => finishedOn == null && droppedOn == null;

  factory TodoItem.fromRow(Map<String, Object?> r) {
    final due = parseDay(r['due_on'] as String?);
    return TodoItem(
      id: r['id'] as String,
      accountId: r['account_id'] as String,
      kind: _named(TodoKind.values, r['kind'], TodoKind.other),
      title: r['title'] as String,
      amount: (r['amount'] as num?)?.toDouble(),
      personId: r['person_id'] as String?,
      dueOn: due,
      dueTime: due == null ? null : parseTime(r['due_time'] as String?),
      important: _flag(r['important']),
      note: (r['note'] as String?) ?? '',
      repeats: _named(TodoRepeat.values, r['repeats'], TodoRepeat.never),
      repeatFrom: parseDay(r['repeat_from'] as String?),
      repeatOn: parseDay(r['repeat_on'] as String?),
      repeatTime: parseTime(r['repeat_time'] as String?),
      remind: _flag(r['remind']),
      remindBefore: (r['remind_before'] as num? ?? 0).toInt(),
      finishedOn: parseDay(r['finished_on'] as String?),
      finishedBy: r['finished_by'] as String?,
      droppedOn: parseDay(r['dropped_on'] as String?),
      afterId: r['after_id'] as String?,
      createdAt: fromIso(r['created_at'] as String),
      updatedAt: fromIso(r['updated_at'] as String),
    );
  }

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'kind': kind.name,
    'title': title.trim(),
    'amount': amount,
    'person_id': personId,
    'due_on': _code(dueOn),
    'due_time': dueOn == null || dueTime == null ? null : timeCode(dueTime!),
    'important': important ? 1 : 0,
    'note': note.trim(),
    'repeats': repeats.name,
    'repeat_from': _code(repeatFrom),
    'repeat_on': _code(repeatOn),
    'repeat_time': repeatTime == null ? null : timeCode(repeatTime!),
    'remind': remind ? 1 : 0,
    'remind_before': remindBefore,
    'finished_on': _code(finishedOn),
    'finished_by': finishedBy,
    'dropped_on': _code(droppedOn),
    'after_id': afterId,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

String timeCode(int minutes) => '${'${minutes ~/ 60}'.padLeft(2, '0')}:${'${minutes % 60}'.padLeft(2, '0')}';

int? parseTime(String? s) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(s ?? '');
  if (m == null) return null;
  final v = int.parse(m[1]!) * 60 + int.parse(m[2]!);
  return v < 24 * 60 ? v : null;
}

class TodoStep {
  final String id;
  final String accountId;
  final String itemId;
  final String title;
  final double? amount;
  final int sortOrder;
  final bool done;

  /// The step of the finished one this was copied from.
  final String? afterId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TodoStep({
    required this.id,
    required this.accountId,
    required this.itemId,
    required this.title,
    this.amount,
    this.sortOrder = 0,
    this.done = false,
    this.afterId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TodoStep.fromRow(Map<String, Object?> r) => TodoStep(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    itemId: r['item_id'] as String,
    title: r['title'] as String,
    amount: (r['amount'] as num?)?.toDouble(),
    sortOrder: (r['sort_order'] as num? ?? 0).toInt(),
    done: _flag(r['done']),
    afterId: r['after_id'] as String?,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'item_id': itemId,
    'title': title.trim(),
    'amount': amount,
    'sort_order': sortOrder,
    'done': done ? 1 : 0,
    'after_id': afterId,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

/// Money collected or paid for one thing: a part of it, or what finished it.
class TodoPayment {
  final String id;
  final String accountId;
  final String itemId;
  final double amount;
  final DateTime day;
  final String? entryId;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TodoPayment({
    required this.id,
    required this.accountId,
    required this.itemId,
    required this.amount,
    required this.day,
    this.entryId,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  static String finishId(String accountId, String itemId) => todoPartId(accountId, 'finish:$itemId');

  /// The one that finished it, which goes when it is opened again.
  bool get finishes => id == finishId(accountId, itemId);

  factory TodoPayment.fromRow(Map<String, Object?> r) => TodoPayment(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    itemId: r['item_id'] as String,
    amount: (r['amount'] as num).toDouble(),
    day: parseDay(r['day'] as String?)!,
    entryId: r['entry_id'] as String?,
    createdBy: r['created_by'] as String,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'item_id': itemId,
    'amount': amount,
    'day': dayCode(day),
    'entry_id': entryId,
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

double _cents(double v) => (v * 100).roundToDouble() / 100;

/// What it should cost: the total of the steps when any has an amount, else its own.
double? todoPlanned(TodoItem item, List<TodoStep> steps) {
  final amounts = [for (final s in steps) ?s.amount];
  return amounts.isEmpty ? item.amount : _cents(amounts.fold(0, (sum, a) => sum + a));
}

/// The first day of the repeats counted from [from] that is after [after]. Counted from the start each time, so the 31st comes back after a short month.
DateTime nextTodoDay(DateTime from, TodoRepeat repeats, DateTime after) {
  DateTime at(int n) => switch (repeats) {
    TodoRepeat.never || TodoRepeat.day => dayAfter(from, n),
    TodoRepeat.week => dayAfter(from, 7 * n),
    TodoRepeat.month => addMonths(from, n),
    TodoRepeat.year => addMonths(from, 12 * n),
  };
  final days = daysBetween(from, after);
  var n = days <= 0
      ? 0
      : switch (repeats) {
          TodoRepeat.never || TodoRepeat.day => days,
          TodoRepeat.week => days ~/ 7,
          TodoRepeat.month => (after.year - from.year) * 12 + after.month - from.month - 1,
          TodoRepeat.year => after.year - from.year - 1,
        };
  if (n < 0) n = 0;
  while (!at(n).isAfter(after)) {
    n++;
  }
  return at(n);
}
