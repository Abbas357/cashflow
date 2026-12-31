import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../core/utils/days.dart';
import '../../l10n/bills_texts.dart';
import '../../l10n/shared_texts.dart';
import '../models/models.dart';
import 'ledger_repository.dart';

/// Refused: the thing to do is no longer in a state that allows it.
class TodoRefused implements Exception {
  final String message;
  const TodoRefused(this.message);

  @override
  String toString() => message;
}

/// [id] is set on a step the thing already has. Those in [TodoDraft.removed] were taken off the form; one that somebody added meanwhile stays.
typedef TodoStepDraft = ({String? id, String title, double? amount});

typedef TodoDraft = ({
  TodoKind kind,
  String title,
  double? amount,
  String? personId,
  DateTime? dueOn,
  int? dueTime,
  bool important,
  String note,
  TodoRepeat repeats,
  bool remind,
  int remindBefore,
  List<TodoStepDraft> steps,
  Set<String> removed,
});

typedef TodoRows = ({List<TodoItem> items, List<TodoStep> steps, List<TodoPayment> payments});

/// Nothing here writes to `entries`, except the one line a payment is asked to write.
class TodoRepository {
  final LedgerRepository ledger;

  TodoRepository(this.ledger);

  Database get db => ledger.db;

  static double? _money(double? v) {
    final c = v == null ? 0.0 : (v * 100).roundToDouble() / 100;
    return c > 0 ? c : null;
  }

  static int _cents(double v) => (v * 100).round();

  static Map<String, Object?> get _gone {
    final now = isoNow();
    return {'deleted_at': now, 'updated_at': now};
  }

  /// Also brings back a row taken away before: the ids of what a repeat or a finish makes are always the same.
  static Future<void> _upsert(DatabaseExecutor txn, String table, Map<String, Object?> row) async {
    final changed = await txn.update(
      table,
      {...row, 'deleted_at': null}..remove('created_at'),
      where: 'id = ?',
      whereArgs: [row['id']],
    );
    if (changed == 0) await txn.insert(table, row);
  }

  static Future<void> _patch(DatabaseExecutor ex, String table, String id, Map<String, Object?> values) =>
      ex.update(table, {...values, 'updated_at': isoNow()}, where: 'id = ?', whereArgs: [id]);

  static Future<List<Map<String, Object?>>> _of(DatabaseExecutor ex, String table, String itemId, String orderBy) =>
      ex.query(table, where: 'item_id = ? AND deleted_at IS NULL', whereArgs: [itemId], orderBy: orderBy);

  static Future<List<TodoStep>> _steps(DatabaseExecutor ex, String itemId) async => [
    for (final r in await _of(ex, 'todo_steps', itemId, 'sort_order, created_at')) TodoStep.fromRow(r),
  ];

  static Future<List<TodoPayment>> _payments(DatabaseExecutor ex, String itemId) async => [
    for (final r in await _of(ex, 'todo_payments', itemId, 'day, created_at')) TodoPayment.fromRow(r),
  ];

  Future<TodoRows> read(String accountId) async {
    Future<List<Map<String, Object?>>> rows(String table, String orderBy) =>
        db.query(table, where: 'deleted_at IS NULL AND account_id = ?', whereArgs: [accountId], orderBy: orderBy);
    return (
      items: [for (final r in await rows('todo_items', 'created_at')) TodoItem.fromRow(r)],
      steps: [for (final r in await rows('todo_steps', 'sort_order, created_at')) TodoStep.fromRow(r)],
      payments: [for (final r in await rows('todo_payments', 'day, created_at')) TodoPayment.fromRow(r)],
    );
  }

  static Future<TodoItem> _item(DatabaseExecutor ex, String id, {bool? open}) async {
    final rows = await ex.query('todo_items', where: 'id = ? AND deleted_at IS NULL', whereArgs: [id]);
    if (rows.isEmpty) throw TodoRefused(billsWords.refusedGone);
    final item = TodoItem.fromRow(rows.first);
    if (open != null && item.isOpen != open) {
      throw TodoRefused(
        open ? (item.finishedOn == null ? billsWords.refusedDropped : billsWords.refusedFinished) : billsWords.refusedOpen,
      );
    }
    return item;
  }

  Future<String> save(String accountId, String? id, TodoDraft d) => db.transaction((txn) async {
    final old = id == null ? null : await _item(txn, id, open: true);
    final now = DateTime.now();
    final due = d.dueOn == null ? null : dayOf(d.dueOn!);
    final time = due == null ? null : d.dueTime;
    final repeats = due == null ? TodoRepeat.never : d.repeats;
    // One put off keeps the days its repeats fall on, unless its day is changed here.
    final keep = old?.repeatFrom != null && old!.repeats == repeats && old.dueOn == due;
    if (old != null && old.kind.entry != d.kind.entry && (await _payments(txn, old.id)).isNotEmpty) {
      throw TodoRefused(
        old.kind == TodoKind.collect
            ? billsWords.refusedCollected(d.kind.label)
            : billsWords.refusedPaid(d.kind.label),
      );
    }
    final steps = [for (final s in d.steps) if (s.title.trim().isNotEmpty) s];
    final item = TodoItem(
      id: old?.id ?? LedgerRepository.newId(),
      accountId: accountId,
      kind: d.kind,
      title: d.title,
      amount: steps.any((s) => _money(s.amount) != null) ? null : _money(d.amount),
      personId: d.personId,
      dueOn: due,
      dueTime: time,
      important: d.important,
      note: d.note,
      repeats: repeats,
      repeatFrom: repeats == TodoRepeat.never ? null : (keep ? old.repeatFrom : due),
      repeatOn: repeats == TodoRepeat.never ? null : (keep ? old.repeatOn : due),
      repeatTime: repeats == TodoRepeat.never ? null : (keep && old.dueTime == time ? old.repeatTime : time),
      remind: d.remind,
      remindBefore: d.remindBefore,
      afterId: old?.afterId,
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
    );
    await _upsert(txn, 'todo_items', item.toRow());

    final before = {if (old != null) for (final s in await _steps(txn, old.id)) s.id: s};
    for (final (i, s) in steps.indexed) {
      final was = before[s.id];
      // Somebody took this one away while the form was open.
      if (s.id != null && was == null) continue;
      if (was == null) {
        await txn.insert(
          'todo_steps',
          TodoStep(
            id: LedgerRepository.newId(),
            accountId: accountId,
            itemId: item.id,
            title: s.title,
            amount: _money(s.amount),
            sortOrder: i,
            createdAt: now,
            updatedAt: now,
          ).toRow(),
        );
      } else if (was.title != s.title.trim() || was.amount != _money(s.amount) || was.sortOrder != i) {
        await _patch(txn, 'todo_steps', was.id, {'title': s.title.trim(), 'amount': _money(s.amount), 'sort_order': i});
      }
    }
    for (final id in d.removed) {
      if (before.containsKey(id)) await txn.update('todo_steps', _gone, where: 'id = ?', whereArgs: [id]);
    }
    return item.id;
  });

  Future<void> tick(String stepId, bool done) => db.transaction((txn) async {
    final rows = await txn.query('todo_steps', where: 'id = ? AND deleted_at IS NULL', whereArgs: [stepId]);
    if (rows.isEmpty) throw TodoRefused(billsWords.refusedStep);
    await _item(txn, rows.first['item_id'] as String, open: true);
    await _patch(txn, 'todo_steps', stepId, {'done': done ? 1 : 0});
  });

  /// The lines that finishing [itemId] wrote in [book]. Their ids are always the same, so two devices that finish it offline write one line, not two.
  /// The id after the last one is free: a line that Undo took away is not written again.
  static Future<(List<String>, String free)> _lines(Transaction txn, String accountId, String itemId, String book) async {
    final there = <String>[];
    while (true) {
      final id = todoPartId(accountId, 'line:$itemId:$book:${there.length}');
      if ((await txn.query('entries', columns: ['id'], where: 'id = ?', whereArgs: [id])).isEmpty) return (there, id);
      there.add(id);
    }
  }

  Future<void> _pay(Transaction txn, TodoItem item, double amount, DateTime day, String? cashBook, {required bool finishes}) async {
    final now = DateTime.now();
    final type = item.kind.entry;
    final person = item.personId == null ? const [] : await txn.query('people', where: 'id = ?', whereArgs: [item.personId]);
    final name = person.isEmpty ? '' : person.first['name'] as String;
    final entry = cashBook == null || type == null
        ? null
        : await ledger.addEntry(
            id: finishes ? (await _lines(txn, item.accountId, item.id, cashBook)).$2 : null,
            accountId: cashBook,
            type: type,
            amount: amount,
            note: name.isEmpty || item.title.toLowerCase().contains(name.toLowerCase()) ? item.title : texts.labelled(item.title, name),
            occurredAt: dayOf(day) == dayOf(now) ? now : DateTime(day.year, day.month, day.day, 12),
            txn: txn,
          );
    await _upsert(
      txn,
      'todo_payments',
      TodoPayment(
        id: finishes ? TodoPayment.finishId(item.accountId, item.id) : LedgerRepository.newId(),
        accountId: item.accountId,
        itemId: item.id,
        amount: amount,
        day: dayOf(day),
        entryId: entry?.id,
        createdBy: ledger.actor.id,
        createdAt: now,
        updatedAt: now,
      ).toRow(),
    );
  }

  /// The day of the next one, when it repeats.
  Future<DateTime?> _finish(Transaction txn, TodoItem item, DateTime day) async {
    await _patch(txn, 'todo_items', item.id, {'finished_on': dayCode(day), 'finished_by': ledger.actor.id});
    return _makeNext(txn, item, day);
  }

  static Future<DateTime?> _makeNext(Transaction txn, TodoItem item, DateTime day) async {
    if (item.repeats == TodoRepeat.never) return null;
    final steps = await _steps(txn, item.id);
    final (next, copies) = _next(item, steps, day);
    final there = await txn.query('todo_items', where: 'id = ? AND deleted_at IS NULL', whereArgs: [next.id]);
    // Someone who finished it too has made it already, and may have changed it since.
    if (there.isNotEmpty) return TodoItem.fromRow(there.first).dueOn;
    await _upsert(txn, 'todo_items', next.toRow());
    for (final s in copies) {
      await _upsert(txn, 'todo_steps', s.toRow());
    }
    return next.dueOn;
  }

  static (TodoItem, List<TodoStep>) _next(TodoItem item, List<TodoStep> steps, DateTime day) {
    final now = DateTime.now();
    final from = item.repeatFrom ?? item.dueOn ?? dayOf(day);
    final on = item.repeatOn ?? item.dueOn;
    final next = nextTodoDay(from, item.repeats, on != null && on.isAfter(day) ? on : dayOf(day));
    final id = todoPartId(item.accountId, 'next:${item.id}');
    return (
      TodoItem(
        id: id,
        accountId: item.accountId,
        kind: item.kind,
        title: item.title,
        amount: item.amount,
        personId: item.personId,
        dueOn: next,
        dueTime: item.repeatTime,
        important: item.important,
        note: item.note,
        repeats: item.repeats,
        repeatFrom: from,
        repeatOn: next,
        repeatTime: item.repeatTime,
        remind: item.remind,
        remindBefore: item.remindBefore,
        afterId: item.id,
        createdAt: now,
        updatedAt: now,
      ),
      [
        for (final s in steps)
          TodoStep(
            id: todoPartId(item.accountId, 'step:$id:${s.id}'),
            accountId: item.accountId,
            itemId: id,
            title: s.title,
            amount: s.amount,
            sortOrder: s.sortOrder,
            afterId: s.id,
            createdAt: now,
            updatedAt: now,
          ),
      ],
    );
  }

  /// [amount] is what is paid or collected with it, on top of the parts before.
  Future<DateTime?> finish(String itemId, {double amount = 0, required DateTime day, String? cashBook}) => db.transaction((txn) async {
    final item = await _item(txn, itemId, open: true);
    final money = _money(amount);
    if (money != null) await _pay(txn, item, money, day, cashBook, finishes: true);
    return _finish(txn, item, day);
  });

  /// A part of the money. It finishes the thing when nothing is left.
  Future<({bool finished, DateTime? next})> payPart(String itemId, {required double amount, required DateTime day, String? cashBook}) =>
      db.transaction((txn) async {
        final item = await _item(txn, itemId, open: true);
        final money = _money(amount);
        if (money == null) throw TodoRefused(texts.amountAboveZeroStop);
        final planned = todoPlanned(item, await _steps(txn, itemId));
        final paid = [for (final p in await _payments(txn, itemId)) _cents(p.amount)].fold(0, (sum, a) => sum + a);
        final last = planned != null && paid + _cents(money) >= _cents(planned);
        await _pay(txn, item, money, day, cashBook, finishes: last);
        return (finished: last, next: last ? await _finish(txn, item, day) : null);
      });

  /// Its cash book line goes too, when that is in one of [cashBooks], the ones this person can change. When two devices finished it, each may have written one.
  Future<void> _takeBack(Transaction txn, TodoPayment p, Set<String> cashBooks) async {
    await txn.update('todo_payments', _gone, where: 'id = ?', whereArgs: [p.id]);
    final ids = {
      ?p.entryId,
      if (p.finishes)
        for (final book in cashBooks) ...(await _lines(txn, p.accountId, p.itemId, book)).$1,
    };
    for (final id in ids) {
      final rows = await txn.query('entries', where: 'id = ? AND deleted_at IS NULL', whereArgs: [id]);
      if (rows.isEmpty || !cashBooks.contains(rows.first['account_id'])) continue;
      await ledger.deleteEntry(Entry.fromRow(rows.first), txn: txn);
    }
  }

  Future<void> takeBackPart(TodoPayment payment, {required Set<String> cashBooks}) => db.transaction((txn) async {
    await _item(txn, payment.itemId, open: true);
    await _takeBack(txn, payment, cashBooks);
  });

  /// Opens a finished or a dropped one again. The parts paid before stay; what finished it goes, and so does the next one while nobody has touched it.
  Future<void> reopen(String itemId, {required Set<String> cashBooks}) => db.transaction((txn) async {
    final item = await _item(txn, itemId, open: false);
    final done = item.finishedOn ?? item.droppedOn!;
    for (final p in await _payments(txn, itemId)) {
      if (p.finishes) await _takeBack(txn, p, cashBooks);
    }
    await _patch(txn, 'todo_items', itemId, {'finished_on': null, 'finished_by': null, 'dropped_on': null});
    if (item.repeats == TodoRepeat.never) return;

    final (made, copies) = _next(item, await _steps(txn, itemId), done);
    final rows = await txn.query('todo_items', where: 'id = ? AND deleted_at IS NULL', whereArgs: [made.id]);
    if (rows.isEmpty) return;
    Map<String, Object?> bare(Map<String, Object?> r) => {...r}..removeWhere((k, _) => const {'created_at', 'updated_at', 'deleted_at'}.contains(k));
    bool same(Map<String, Object?> a, Map<String, Object?> b) => bare(a).entries.every((e) => '${bare(b)[e.key]}' == '${e.value}');
    final steps = await _steps(txn, made.id);
    final untouched =
        same(TodoItem.fromRow(rows.first).toRow(), made.toRow()) &&
        (await _payments(txn, made.id)).isEmpty &&
        steps.length == copies.length &&
        steps.every((s) => copies.any((c) => same(s.toRow(), c.toRow())));
    if (untouched) await _delete(txn, made.id);
  });

  /// It will not be done. [goOn] still makes the next one of something that repeats.
  Future<DateTime?> drop(String itemId, {bool goOn = false}) => db.transaction((txn) async {
    final item = await _item(txn, itemId, open: true);
    final today = dayOf(DateTime.now());
    await _patch(txn, 'todo_items', itemId, {'dropped_on': dayCode(today)});
    return goOn ? _makeNext(txn, item, today) : null;
  });

  /// Only this one moves: the days its repeats fall on stay.
  Future<void> move(String itemId, DateTime? day, int? time) => db.transaction((txn) async {
    await _item(txn, itemId, open: true);
    await _patch(txn, 'todo_items', itemId, {
      'due_on': day == null ? null : dayCode(day),
      'due_time': day == null || time == null ? null : timeCode(time),
    });
  });

  static Future<void> _delete(Transaction txn, String itemId) async {
    await txn.update('todo_items', _gone, where: 'id = ?', whereArgs: [itemId]);
    for (final t in ['todo_steps', 'todo_payments']) {
      await txn.update(t, _gone, where: 'item_id = ? AND deleted_at IS NULL', whereArgs: [itemId]);
    }
  }

  /// Lines it wrote stay in their cash books: that money moved.
  Future<void> delete(String itemId) => db.transaction((txn) => _delete(txn, itemId));

  Future<String?> lastCashBook(String accountId) async {
    final last = await db.rawQuery(
      '''SELECT e.account_id FROM todo_payments p JOIN entries e ON e.id = p.entry_id
         WHERE p.account_id = ? AND p.deleted_at IS NULL ORDER BY p.updated_at DESC LIMIT 1''',
      [accountId],
    );
    return last.isEmpty ? null : last.first['account_id'] as String?;
  }
}
