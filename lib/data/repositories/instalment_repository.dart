import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../core/utils/formatters.dart';
import '../../l10n/instalments_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/dues.dart';
import '../../state/instalment_lines.dart';
import '../models/models.dart';
import 'ledger_repository.dart';

/// Refused: something the plan or its money does not allow.
class InstalmentRefused implements Exception {
  final String message;
  const InstalmentRefused(this.message);

  @override
  String toString() => message;
}

typedef PartyDraft = ({String? personId, String name, String phone, String email, String card, String address});

typedef PlanDraft = ({
  PlanSide side,
  PartyDraft person,
  List<PartyDraft> guarantors,
  String item,
  String serial,
  double? cashPrice,
  double price,
  double advance,
  DateTime startOn,
  PlanEvery every,
  List<DayAmount> lines,
  int remindDays,
  String note,
});

typedef PlanMoney = ({DateTime at, PayMethod method, String note, String? cashBook});

typedef InstalmentRows = ({
  InstalmentSettings settings,
  List<Person> people,
  List<InstalmentPlan> plans,
  List<InstalmentPerson> parties,
  List<InstalmentChange> changes,
  List<InstalmentDue> dues,
  List<InstalmentPayment> payments,
});

/// Nothing here writes to `entries`, except the cash book line a payment is asked to write.
class InstalmentRepository {
  final LedgerRepository ledger;

  InstalmentRepository(this.ledger);

  Database get db => ledger.db;

  static double _round(double v) => planCents(v) / 100;

  static Map<String, Object?> get _gone {
    final now = isoNow();
    return {'deleted_at': now, 'updated_at': now};
  }

  static Future<List<Map<String, Object?>>> _rows(DatabaseExecutor ex, String table, String of, String id, [String orderBy = 'created_at, id']) =>
      ex.query(table, where: 'deleted_at IS NULL AND $of = ?', whereArgs: [id], orderBy: orderBy);

  static Future<void> _upsert(DatabaseExecutor txn, String table, Map<String, Object?> row, {bool anew = false}) async {
    final all = {...row, 'deleted_at': null};
    final values = {...all};
    if (!anew) values.remove('created_at');
    final changed = await txn.update(table, values, where: 'id = ?', whereArgs: [row['id']]);
    if (changed == 0) await txn.insert(table, all);
  }

  static Future<void> _patch(DatabaseExecutor ex, String table, String id, Map<String, Object?> values) =>
      ex.update(table, {...values, 'updated_at': isoNow()}, where: 'id = ?', whereArgs: [id]);

  static const _inOrder = 'occurred_at, created_at, id';

  Future<InstalmentRows> read(String accountId) => db.transaction((txn) async {
    Future<List<Map<String, Object?>>> all(String table, [String orderBy = 'created_at, id']) => _rows(txn, table, 'account_id', accountId, orderBy);
    final own = await txn.query('instalment_settings', where: 'id = ? AND deleted_at IS NULL', whereArgs: [accountId]);
    // A person taken away with their last plan on one device may be in a plan made on another: that plan still needs the name.
    final people = await txn.rawQuery(
      'SELECT * FROM people WHERE account_id = ?1 AND (deleted_at IS NULL OR id IN '
      '(SELECT person_id FROM instalment_people WHERE account_id = ?1 AND deleted_at IS NULL)) ORDER BY name COLLATE NOCASE',
      [accountId],
    );
    return (
      settings: own.isEmpty ? InstalmentSettings(accountId: accountId) : InstalmentSettings.fromRow(own.first),
      people: [for (final r in people) Person.fromRow(r)],
      plans: [for (final r in await all('instalment_plans')) InstalmentPlan.fromRow(r)],
      parties: [for (final r in await all('instalment_people')) InstalmentPerson.fromRow(r)],
      changes: [for (final r in await all('instalment_changes')) InstalmentChange.fromRow(r)],
      dues: [for (final r in await all('instalment_dues', 'day, sort_order')) InstalmentDue.fromRow(r)],
      payments: [for (final r in await all('instalment_payments', _inOrder)) InstalmentPayment.fromRow(r)],
    );
  });

  Future<void> saveSettings(InstalmentSettings s) => db.transaction((txn) => _upsert(txn, 'instalment_settings', s.toRow(DateTime.now())));

  static Future<InstalmentPlan> _plan(DatabaseExecutor txn, String id) async {
    final rows = await txn.query('instalment_plans', where: 'id = ? AND deleted_at IS NULL', whereArgs: [id]);
    if (rows.isEmpty) throw InstalmentRefused(instalmentsWords.planGone);
    return InstalmentPlan.fromRow(rows.first);
  }

  static Future<InstalmentPlan> _open(DatabaseExecutor txn, String id) async {
    final p = await _plan(txn, id);
    if (p.stopped) throw InstalmentRefused(instalmentsWords.refuseStopped);
    return p;
  }

  static Future<List<InstalmentPayment>> _payments(DatabaseExecutor txn, String planId) async => [
    for (final r in await _rows(txn, 'instalment_payments', 'plan_id', planId, _inOrder)) InstalmentPayment.fromRow(r),
  ];

  static Future<PlanLines> _lines(DatabaseExecutor txn, String planId) async => PlanLines.of(
    duesNow(
      [for (final r in await _rows(txn, 'instalment_dues', 'plan_id', planId)) InstalmentDue.fromRow(r)],
      [for (final r in await _rows(txn, 'instalment_changes', 'plan_id', planId)) InstalmentChange.fromRow(r)],
    ),
    await _payments(txn, planId),
  );

  static Future<void> _putLines(DatabaseExecutor txn, InstalmentPlan plan, String? changeId, List<DayAmount> lines, DateTime now) async {
    for (final (i, l) in lines.indexed) {
      await txn.insert(
        'instalment_dues',
        InstalmentDue(
          id: LedgerRepository.newId(),
          accountId: plan.accountId,
          planId: plan.id,
          changeId: changeId,
          day: dayOf(l.day),
          amount: _round(l.amount),
          sortOrder: i,
          createdAt: now,
          updatedAt: now,
        ).toRow(),
      );
    }
  }

  Future<String> _change(DatabaseExecutor txn, InstalmentPlan plan, PlanChangeKind kind, DateTime now, {DateTime? day, String what = '', String note = ''}) async {
    final c = InstalmentChange(
      id: LedgerRepository.newId(),
      accountId: plan.accountId,
      planId: plan.id,
      day: dayOf(day ?? now),
      kind: kind,
      what: what,
      note: note,
      createdBy: ledger.actor.id,
      createdAt: now,
      updatedAt: now,
    );
    await txn.insert('instalment_changes', c.toRow());
    return c.id;
  }

  static Future<String> _saveParty(DatabaseExecutor txn, InstalmentPlan plan, String part, PlanRole role, PartyDraft d, DateTime now) async {
    final person = Person(
      id: d.personId ?? LedgerRepository.newId(),
      accountId: plan.accountId,
      name: d.name,
      phone: d.phone,
      email: d.email,
      createdAt: now,
      updatedAt: now,
    );
    await _upsert(txn, 'people', person.toRow());
    await _upsert(
      txn,
      'instalment_people',
      InstalmentPerson(
        id: instalmentPartId(plan.id, part),
        accountId: plan.accountId,
        planId: plan.id,
        personId: person.id,
        role: role,
        card: d.card,
        address: d.address,
        createdAt: now,
        updatedAt: now,
      ).toRow(),
    );
    return person.id;
  }

  /// People that no plan names any more go with the last one that did.
  static Future<void> _sweep(DatabaseExecutor txn, String accountId, Iterable<String> personIds) async {
    for (final id in personIds.toSet()) {
      final named = await txn.query('instalment_people', columns: ['id'], where: 'person_id = ? AND deleted_at IS NULL', whereArgs: [id], limit: 1);
      if (named.isEmpty) await txn.update('people', _gone, where: 'id = ? AND account_id = ?', whereArgs: [id, accountId]);
    }
  }

  /// What is agreed now, or what was before, for the history of a plan: kept in the language of this moment.
  static String _terms(double price, double advance, List<DayAmount> lines, {required bool now}) {
    final w = instalmentsWords;
    final n = lines.length, cost = Fmt.money(price), first = Fmt.dayShort(lines.first.day);
    if (advance < 0.005) return now ? w.historyNow(n, cost, first) : w.historyBefore(n, cost, first);
    final paid = Fmt.money(advance);
    return now ? w.historyNowAdvance(n, cost, paid, first) : w.historyBeforeAdvance(n, cost, paid, first);
  }

  static bool _sameLines(List<DayAmount> a, List<DayAmount> b) =>
      a.length == b.length && a.indexed.every((e) => dayOf(e.$2.day) == dayOf(b[e.$1].day) && planCents(e.$2.amount) == planCents(b[e.$1].amount));

  /// A new plan, or [id] changed. [money] says how the advance was paid; on a plan being changed it is only read when the advance changes.
  Future<String> savePlan(String accountId, PlanDraft d, {String? id, required PlanMoney money, Set<String> cashBooks = const {}}) => db.transaction((txn) async {
    if (d.person.name.trim().isEmpty || d.guarantors.any((g) => g.name.trim().isEmpty)) throw InstalmentRefused(instalmentsWords.refuseNames);
    final price = _round(d.price), advance = _round(d.advance < 0 ? 0 : d.advance);
    if (price <= 0) throw InstalmentRefused(instalmentsWords.refusePrice);
    if (advance >= price) throw InstalmentRefused(instalmentsWords.refuseAdvance);
    final lines = [...d.lines]..sort((a, b) => a.day.compareTo(b.day));
    if (lines.isEmpty || lines.any((l) => planCents(l.amount) <= 0)) throw InstalmentRefused(instalmentsWords.refuseAmounts);
    if (planCents(amountOf(lines)) != planCents(price) - planCents(advance)) throw InstalmentRefused(instalmentsWords.refusePriceSum);

    final now = DateTime.now();
    final old = id == null ? null : await _open(txn, id);
    final paid = old == null ? const <InstalmentPayment>[] : await _payments(txn, old.id);
    final had = old == null ? const <DayAmount>[] : [for (final l in (await _lines(txn, old.id)).lines) if (!l.charge) (day: l.day, amount: l.amount)];
    final newTerms = old == null || planCents(old.price) != planCents(price) || planCents(old.advance) != planCents(advance) || !_sameLines(had, lines);
    if (old != null && (newTerms || old.side != d.side) && paid.any((p) => p.kind != PlanMoneyKind.advance)) {
      throw InstalmentRefused(instalmentsWords.refusePriceFixed);
    }

    final before = old == null
        ? const <String>[]
        : [for (final r in await _rows(txn, 'instalment_people', 'plan_id', old.id)) r['person_id'] as String];
    final otherId = d.person.personId ?? LedgerRepository.newId();
    final plan = InstalmentPlan(
      id: old?.id ?? LedgerRepository.newId(),
      accountId: accountId,
      personId: otherId,
      side: d.side,
      item: d.item,
      serial: d.serial,
      cashPrice: d.cashPrice == null || d.cashPrice! < 0.005 ? null : _round(d.cashPrice!),
      price: price,
      advance: advance,
      startOn: dayOf(d.startOn),
      every: d.every,
      remindDays: d.remindDays,
      note: d.note,
      createdBy: old?.createdBy ?? ledger.actor.id,
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
    );
    await _upsert(txn, 'instalment_plans', plan.toRow());
    await _saveParty(txn, plan, 'other', PlanRole.other, (
      personId: otherId,
      name: d.person.name,
      phone: d.person.phone,
      email: d.person.email,
      card: d.person.card,
      address: d.person.address,
    ), now);
    for (var i = 0; i < 2; i++) {
      final part = 'guarantor:${i + 1}';
      if (d.guarantors.elementAtOrNull(i) case final g?) {
        await _saveParty(txn, plan, part, PlanRole.guarantor, g, now);
      } else {
        await txn.update('instalment_people', _gone, where: 'id = ? AND deleted_at IS NULL', whereArgs: [instalmentPartId(plan.id, part)]);
      }
    }
    await _sweep(txn, accountId, before);

    if (newTerms) {
      final change = old == null
          ? null
          : await _change(txn, plan, PlanChangeKind.edited, now, what: [_terms(price, advance, lines, now: true), _terms(old.price, old.advance, had, now: false)].join(' '));
      await _putLines(txn, plan, change, lines, now);
    }

    if (planCents(old?.advance ?? 0) != planCents(advance) || (old != null && old.side != plan.side && advance > 0)) {
      await _takeBack(txn, [for (final p in paid) if (p.kind == PlanMoneyKind.advance) p], cashBooks);
      if (advance > 0) {
        await _pay(txn, plan, money, {PlanMoneyKind.advance: advance}, name: d.person.name, id: instalmentPartId(plan.id, 'advance'));
      }
    } else if (old != null && old.startOn != plan.startOn) {
      for (final p in paid) {
        if (p.kind == PlanMoneyKind.advance) await _redate(txn, p, plan.startOn, cashBooks);
      }
    }
    return plan.id;
  });

  /// The advance goes with the day of the agreement, and so does its cash book line unless its day was changed there.
  Future<void> _redate(Transaction txn, InstalmentPayment p, DateTime day, Set<String> cashBooks) async {
    final at = DateTime(day.year, day.month, day.day, p.occurredAt.hour, p.occurredAt.minute);
    await _patch(txn, 'instalment_payments', p.id, {'occurred_at': toIso(at)});
    if (p.entryId == null) return;
    final line = await txn.query('entries', where: 'id = ? AND deleted_at IS NULL', whereArgs: [p.entryId]);
    if (line.isEmpty || !cashBooks.contains(line.first['account_id'])) return;
    final entry = Entry.fromRow(line.first);
    if (dayOf(entry.occurredAt) == dayOf(p.occurredAt)) await ledger.updateEntry(entry.copyWith(occurredAt: at), txn: txn);
  }

  /// One act, one receipt: its rows, and one cash book line for the money that moved. Returns the receipt id.
  Future<String> _pay(Transaction txn, InstalmentPlan plan, PlanMoney m, Map<PlanMoneyKind, double> rows, {String? name, String? id}) async {
    final now = DateTime.now();
    final receiptId = id ?? LedgerRepository.newId();
    const moved = [PlanMoneyKind.payment, PlanMoneyKind.advance, PlanMoneyKind.back];
    Entry? entry;
    final (kind, amount) = [for (final k in moved) if (rows[k] case final a? when planCents(a) > 0) (k, a)].firstOrNull ?? (null, 0.0);
    if (m.cashBook != null && kind != null) {
      final found = name ?? (await txn.query('people', columns: ['name'], where: 'id = ?', whereArgs: [plan.personId])).firstOrNull?['name'] ?? '';
      final who = '$found'.trim();
      entry = await ledger.addEntry(
        accountId: m.cashBook!,
        type: plan.side.collecting == (kind != PlanMoneyKind.back) ? EntryType.cashIn : EntryType.cashOut,
        amount: _round(amount),
        note: [
          switch (kind) {
            PlanMoneyKind.advance => instalmentsWords.noteAdvance(who),
            PlanMoneyKind.back => instalmentsWords.noteGivenBack(who),
            _ => instalmentsWords.noteInstalment(who),
          },
          if (plan.item.trim().isNotEmpty) plan.item.trim(),
          if (m.note.trim().isNotEmpty) m.note.trim(),
        ].join(texts.comma),
        occurredAt: m.at,
        txn: txn,
      );
    }
    for (final MapEntry(key: k, value: a) in rows.entries) {
      if (planCents(a) <= 0) continue;
      await _upsert(
        txn,
        'instalment_payments',
        InstalmentPayment(
          id: id ?? LedgerRepository.newId(),
          accountId: plan.accountId,
          planId: plan.id,
          receiptId: receiptId,
          kind: k,
          amount: _round(a),
          occurredAt: m.at,
          method: m.method,
          note: m.note,
          entryId: k == kind ? entry?.id : null,
          createdBy: ledger.actor.id,
          createdAt: now,
          updatedAt: now,
        ).toRow(),
        anew: true,
      );
    }
    return receiptId;
  }

  Future<String> pay(String planId, double amount, PlanMoney m) => db.transaction((txn) async {
    final plan = await _open(txn, planId);
    if (planCents(amount) <= 0) throw InstalmentRefused(instalmentsWords.refuseNoAmount);
    if (planCents(amount) > planCents((await _lines(txn, planId)).left)) throw InstalmentRefused(instalmentsWords.refuseTooMuch);
    return _pay(txn, plan, m, {PlanMoneyKind.payment: amount});
  });

  /// All that is left, less [discount].
  Future<String> finish(String planId, double discount, PlanMoney m) => db.transaction((txn) async {
    final plan = await _open(txn, planId);
    final left = planCents((await _lines(txn, planId)).left), off = planCents(discount < 0 ? 0 : discount);
    if (left <= 0) throw InstalmentRefused(instalmentsWords.refuseNothingLeft);
    if (off > left) throw InstalmentRefused(instalmentsWords.refuseDiscount);
    return _pay(txn, plan, m, {PlanMoneyKind.payment: (left - off) / 100, PlanMoneyKind.discount: off / 100});
  });

  Future<String> charge(String planId, double amount, PlanMoney m) => db.transaction((txn) async {
    final plan = await _open(txn, planId);
    if (planCents(amount) <= 0) throw InstalmentRefused(instalmentsWords.refuseNoCharge);
    return _pay(txn, plan, m, {PlanMoneyKind.charge: amount});
  });

  /// [open] takes the place of every instalment not yet paid. What is paid stays on its own days, and the list before is kept.
  Future<void> move(String planId, List<DayAmount> open, {PlanEvery? every, required String what, String note = ''}) => db.transaction((txn) async {
    final plan = await _open(txn, planId);
    final now = await _lines(txn, planId);
    if (open.isEmpty || open.any((l) => planCents(l.amount) <= 0)) throw InstalmentRefused(instalmentsWords.refuseAmounts);
    if (planCents(amountOf(open)) != planCents(now.instalmentsLeft)) throw InstalmentRefused(instalmentsWords.refuseLeftSum);
    final at = DateTime.now();
    final change = await _change(txn, plan, PlanChangeKind.moved, at, what: what, note: note);
    await _putLines(txn, plan, change, [...now.kept, ...[...open]..sort((a, b) => a.day.compareTo(b.day))], at);
    if (every != null && every != plan.every) await _patch(txn, 'instalment_plans', planId, {'every': every.name});
  });

  Future<void> stop(String planId, {required DateTime day, double givenBack = 0, required PlanMoney money}) => db.transaction((txn) async {
    final plan = await _open(txn, planId);
    final back = planCents(givenBack < 0 ? 0 : givenBack);
    final got = (await _payments(txn, planId)).fold<int>(
      0,
      (s, p) => p.kind == PlanMoneyKind.payment || p.kind == PlanMoneyKind.advance ? s + planCents(p.amount) : s,
    );
    if (back > got) {
      final most = Fmt.money(got / 100);
      throw InstalmentRefused(plan.side.collecting ? instalmentsWords.refuseBackReceived(most) : instalmentsWords.refuseBackPaid(most));
    }
    final now = DateTime.now();
    await _patch(txn, 'instalment_plans', planId, {'stopped_on': dayCode(day)});
    await _change(txn, plan, PlanChangeKind.stopped, now, day: day, what: back == 0 ? '' : instalmentsWords.historyGivenBack(Fmt.money(back / 100)), note: money.note);
    if (back > 0) await _pay(txn, plan, money, {PlanMoneyKind.back: back / 100});
  });

  /// Undoes [stop]: what was given back is taken off again.
  Future<void> resume(String planId, {required Set<String> cashBooks}) => db.transaction((txn) async {
    final plan = await _plan(txn, planId);
    if (!plan.stopped) return;
    await _takeBack(txn, [for (final p in await _payments(txn, planId)) if (p.kind == PlanMoneyKind.back) p], cashBooks);
    await _patch(txn, 'instalment_plans', planId, {'stopped_on': null});
    await _change(txn, plan, PlanChangeKind.resumed, DateTime.now());
  });

  /// Takes back every row of one act, and its cash book line when it is in a cash book this person can change.
  Future<void> takeBack(String planId, String receiptId, {required Set<String> cashBooks}) => db.transaction((txn) async {
    if ((await _plan(txn, planId)).stopped) throw InstalmentRefused(instalmentsWords.refuseStartFirst);
    final rows = [for (final p in await _payments(txn, planId)) if (p.receiptId == receiptId) p];
    if (rows.any((p) => p.kind == PlanMoneyKind.advance)) throw InstalmentRefused(instalmentsWords.refuseAdvancePart);
    await _takeBack(txn, rows, cashBooks);
  });

  Future<void> _takeBack(Transaction txn, List<InstalmentPayment> rows, Set<String> cashBooks) async {
    for (final p in rows) {
      await txn.update('instalment_payments', _gone, where: 'id = ?', whereArgs: [p.id]);
      if (p.entryId == null) continue;
      final line = await txn.query('entries', where: 'id = ? AND deleted_at IS NULL', whereArgs: [p.entryId]);
      if (line.isNotEmpty && cashBooks.contains(line.first['account_id'])) await ledger.deleteEntry(Entry.fromRow(line.first), txn: txn);
    }
  }

  /// Only for one written by mistake: with a payment on it the plan is stopped instead.
  Future<void> deletePlan(String planId, {required Set<String> cashBooks}) => db.transaction((txn) async {
    final plan = await _plan(txn, planId);
    final paid = await _payments(txn, planId);
    if (paid.any((p) => p.kind == PlanMoneyKind.payment)) {
      throw InstalmentRefused(instalmentsWords.refuseDelete);
    }
    await _takeBack(txn, paid, cashBooks);
    final named = [for (final r in await _rows(txn, 'instalment_people', 'plan_id', planId)) r['person_id'] as String];
    for (final t in const ['instalment_people', 'instalment_changes', 'instalment_dues']) {
      await txn.update(t, _gone, where: 'plan_id = ? AND deleted_at IS NULL', whereArgs: [planId]);
    }
    await txn.update('instalment_plans', _gone, where: 'id = ?', whereArgs: [planId]);
    await _sweep(txn, plan.accountId, named);
  });

  Future<String?> lastCashBook(String accountId) async {
    final last = await db.rawQuery(
      '''SELECT e.account_id FROM instalment_payments p LEFT JOIN entries e ON e.id = p.entry_id
         WHERE p.account_id = ? AND p.deleted_at IS NULL AND p.kind IN ('payment', 'advance') ORDER BY p.created_at DESC LIMIT 1''',
      [accountId],
    );
    return last.isEmpty ? null : last.first['account_id'] as String?;
  }

  Future<List<String>> notes(String accountId) async => [
    for (final r in await db.rawQuery(
      '''SELECT note, COUNT(*) AS n FROM instalment_payments
         WHERE account_id = ? AND deleted_at IS NULL AND note != ''
         GROUP BY note ORDER BY n DESC, MAX(occurred_at) DESC LIMIT 500''',
      [accountId],
    ))
      r['note'] as String,
  ];
}
