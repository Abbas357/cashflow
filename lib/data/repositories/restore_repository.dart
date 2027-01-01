import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../backup/backup_file.dart';
import '../db/app_database.dart';
import '../models/models.dart';
import 'ledger_repository.dart';

typedef _Row = Map<String, Object?>;

/// How an account in a backup stands to the same one on this device.
enum AccountState { missing, same, newer, older, deleted }

/// An account as one side has it. Only a cash book has a balance.
typedef AccountSide = ({int records, double? balance, DateTime? last});

/// An account that came from elsewhere: when, and whether the person chose it or it came with a whole database.
typedef Brought = ({DateTime at, bool chosen});

class AccountLook {
  final String id;
  final String name;
  final String? typeCode;
  final AccountState state;

  /// Only its owner may restore it.
  final bool mine;
  final AccountSide file;

  /// Null when it is not here, or deleted here.
  final AccountSide? here;

  /// What a restore does to the records here: how many go, change back and come back.
  final int gone;
  final int changed;
  final int back;

  /// Its name here, when a restore changes it.
  final String? nameHere;

  /// Its own currency after a restore, and the one it has here. Null is that of the device.
  final BookCurrency? currency;
  final BookCurrency? currencyHere;

  /// By id, the other accounts that have the other half of a transfer that changes. One that is view only keeps its own.
  final Map<String, ({String name, int transfers, bool viewOnly})> alongside;

  /// A payment that goes or comes has its line in a cash book, which is another account and stays as it is.
  final bool leavesLines;

  /// The other way round: by name, the accounts whose payments wrote lines that change here.
  final Map<String, int> linesOf;

  const AccountLook({
    required this.id,
    required this.name,
    required this.typeCode,
    required this.state,
    required this.mine,
    required this.file,
    required this.here,
    required this.gone,
    required this.changed,
    required this.back,
    required this.nameHere,
    required this.currency,
    required this.currencyHere,
    required this.alongside,
    required this.leavesLines,
    required this.linesOf,
  });

  AccountType? get type => AccountType.fromCode(typeCode);
  bool get isCashBook => type == AccountType.expense;
  bool get canRestore => mine && state != AccountState.same;

  /// A restore would still do what this says. Times do not count: a sync stamps rows anew.
  bool holds(AccountLook now) =>
      (here?.records, here?.balance) == (now.here?.records, now.here?.balance) &&
      gone == now.gone &&
      changed == now.changed &&
      back == now.back &&
      nameHere == now.nameHere &&
      (currency, currencyHere) == (now.currency, now.currencyHere) &&
      mapEquals(alongside, now.alongside) &&
      mapEquals(linesOf, now.linesOf);
}

/// Puts accounts back as a backup has them. What is on the device changes only the way an edit does, so that it syncs.
class RestoreRepository {
  final LedgerRepository ledger;

  const RestoreRepository(this.ledger);

  Database get db => ledger.db;
  String get _me => ledger.actor.id;

  static bool _live(_Row? r) => r != null && r['deleted_at'] == null;

  static BookCurrency? _currency(_Row? r) => _live(r) ? (code: r!['code'] as String, symbol: r['symbol'] as String) : null;

  static const _linkColumns = ['entry_id', 'cash_in_id', 'cash_out_id'];

  static bool _isRecord(String table) => !table.endsWith('_settings') && !const {'clinic_details', ..._later}.contains(table);

  static const _currencies = 'account_currencies';

  /// What an account can have beside its records. These tables came late: a file without one says nothing about it.
  static const _later = {_currencies, ...AppDatabase.cashTables, AppDatabase.linkTable};

  /// All but the account itself, who shares it, its type and its history, which follow rules of their own.
  static final _rowTables = [
    for (final t in AppDatabase.syncedTables)
      if (!const {'accounts', 'account_members', 'account_types', 'entry_changes'}.contains(t)) t,
  ];

  /// Reads only. In the order of the backup, without the accounts that were deleted when it was made.
  Future<List<AccountLook>> look(BackupFile file) => db.transaction((txn) async {
    final books = _Books.of(file, _me);
    final others = {for (final r in await txn.query('accounts', where: 'deleted_at IS NULL')) r['id'] as String: r};
    final writers = await _writers(txn);
    final live = books.accounts.values.where(_live).toList()
      ..sort((a, b) => (a['sort_order'] as int? ?? 0).compareTo(b['sort_order'] as int? ?? 0));
    final out = <AccountLook>[];
    for (final account in live) {
      final id = account['id'] as String;
      final plan = await _plan(txn, books, id);
      final type = AccountType.fromCode(plan.typeCode);
      final cash = type == AccountType.expense;
      final (then, now) = (plan.then.side(cash), plan.now.side(cash));
      int count(bool Function(_Step s) of) => plan.steps.where((s) => _isRecord(s.table) && of(s)).length;
      final (gone, changed, back) = (count((s) => s.goes), count((s) => s.changes), count((s) => s.comes));
      final renamed = plan.here != null && !_same(plan.here!, account);
      final alongside = <String, int>{};
      for (final s in await _halves(txn, books, {id}, plan.steps, viewOnlyToo: true)) {
        alongside.update(s.row['account_id'] as String, (n) => n + 1, ifAbsent: () => 1);
      }
      final linesOf = <String, int>{};
      for (final s in plan.steps) {
        final writer = plan.here == null || s.table != 'entries' || s.quiet ? null : others[writers[s.row['id']]];
        if (writer == null || writer['id'] == id) continue;
        linesOf.update(writer['name'] as String, (n) => n + 1, ifAbsent: () => 1);
      }
      out.add(
        AccountLook(
          id: id,
          name: account['name'] as String,
          typeCode: plan.typeCode,
          state: plan.here == null
              ? AccountState.missing
              : !_live(plan.here)
              ? AccountState.deleted
              : !renamed && plan.steps.every((s) => s.quiet)
              ? AccountState.same
              : (then.last ?? DateTime(0)).isAfter(now.last ?? DateTime(0))
              ? AccountState.older
              : AccountState.newer,
          mine: plan.mine,
          file: then,
          here: _live(plan.here) ? now : null,
          gone: gone,
          changed: changed,
          back: back,
          nameHere: _live(plan.here) && plan.here!['name'] != account['name'] ? plan.here!['name'] as String : null,
          currency: plan.currency,
          currencyHere: _live(plan.here) ? plan.currencyHere : null,
          alongside: {
            for (final MapEntry(key: other, value: n) in alongside.entries)
              other: (name: others[other]!['name'] as String, transfers: n, viewOnly: others[other]!['role'] == AccountRole.viewer.name),
          },
          linesOf: linesOf,
          leavesLines:
              plan.here != null &&
              !(type?.cashBook ?? false) &&
              plan.steps.any((s) => !s.quiet && (_linkColumns.any((c) => s.row[c] != null) || plan.linked.contains(s.row['id']))),
        ),
      );
    }
    return out;
  });

  /// The [accounts] as the backup has them, all or nothing. Undo passes the copy from before the restore, and the file
  /// it [undoes]: what is not as that left it was written since, and stays. An account the copy does not have goes.
  Future<void> write(BackupFile file, Set<String> accounts, {BackupFile? undoes}) => db.transaction((txn) async {
    final books = _Books.of(file, _me);
    final undone = undoes == null ? null : _Books.of(undoes, _me);
    final plans = [for (final id in accounts) await _plan(txn, books, id, undone: undone)];
    if (plans.any((p) => !p.mine)) throw const ViewOnly();
    final halves = await _halves(txn, books, accounts, [for (final p in plans) ...p.steps], undone: undone);
    final brought = await broughtIn(txn);
    final inCloud = await _meta(txn, _inCloud) ?? const {};
    for (final p in plans) {
      if (p.account == null && inCloud.containsKey(p.id)) {
        // The restore did not make it: it came by itself too.
        continue;
      } else if (p.account == null && brought.remove(p.id) != null) {
        await _erase(txn, p.id);
      } else if (!_live(p.account)) {
        if (_live(p.here)) await ledger.deleteAccount(p.id, txn: txn);
      } else if (p.here == null) {
        await _insert(txn, p.account!, books.rows[p.id] ?? const {});
        brought[p.id] = (at: DateTime.now(), chosen: true);
      } else {
        await _makeEqual(txn, p, books.rows[p.id] ?? const {});
      }
    }
    await _apply(txn, halves);
    await _setBrought(txn, brought);
  });

  static const _brought = 'brought_in';
  static const _inCloud = 'brought_in_cloud';

  /// The accounts that came from a file or from Android's own backup and have not met the cloud since. What it has of
  /// them may be newer.
  static Future<Map<String, Brought>> broughtIn(DatabaseExecutor ex) async => {
    for (final MapEntry(key: id, :value) in (await _meta(ex, _brought) ?? const {}).entries)
      if (value case [final String at, final bool chosen]) id: (at: DateTime.parse(at), chosen: chosen),
  };

  static Future<void> _setBrought(Transaction txn, Map<String, Brought> all) =>
      _setMeta(txn, _brought, jsonEncode({for (final MapEntry(key: id, :value) in all.entries) id: [toIso(value.at), value.chosen]}));

  /// Before the first of them goes up: only [there] were in the cloud already. The others are this device's from here on.
  static Future<void> foundInCloud(Database db, Set<String> there) => db.transaction((txn) async {
    await _setBrought(txn, (await broughtIn(txn))..removeWhere((id, _) => !there.contains(id)));
    await _setMeta(txn, _inCloud, jsonEncode({...?await _meta(txn, _inCloud), for (final id in there) id: true}));
  });

  static Future<void> metTheCloud(DatabaseExecutor ex) => ex.delete('sync_meta', where: 'key = ?', whereArgs: [_brought]);

  static Future<Map<String, dynamic>?> _meta(DatabaseExecutor ex, String key) async {
    final rows = await ex.query('sync_meta', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : jsonDecode(rows.first['value'] as String) as Map<String, dynamic>;
  }

  static Future<void> _setMeta(Transaction txn, String key, String value) =>
      txn.insert('sync_meta', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);

  /// Runs [work] with nothing of it waiting for upload.
  static Future<void> _quietly(Transaction txn, Future<void> Function() work) async {
    await _setMeta(txn, 'applying', '1');
    await work();
    await txn.delete('sync_meta', where: 'key = ?', whereArgs: ['applying']);
  }

  /// Without a trace: marked deleted, it would be deleted in the cloud too, where it may be alive.
  static Future<void> _erase(Transaction txn, String account) => _quietly(txn, () async {
    for (final t in AppDatabase.syncedTables.reversed) {
      final column = t == 'accounts' ? 'id' : 'account_id';
      await txn.rawDelete('DELETE FROM sync_outbox WHERE tbl = ? AND row_id IN (SELECT id FROM $t WHERE $column = ?)', [t, account]);
      await txn.delete(t, where: '$column = ?', whereArgs: [account]);
    }
  });

  /// Android's own backup brings the database alone, with the ids of the install that wrote it. Books that were synced
  /// are tied to their Google account again, which is returned; the others are this install's from here on. The queue
  /// stays as it is: what did not wait there is in the cloud, maybe newer.
  Future<String?> claim() async {
    final [found] = await db.rawQuery(
      '''SELECT (SELECT value FROM sync_meta WHERE key = 'user') AS user,
                EXISTS (SELECT 1 FROM accounts WHERE role = 'owner' AND owner_id != ?) AS strange''',
      [_me],
    );
    if (found['user'] == null && found['strange'] == 0) return null;
    return db.transaction((txn) async {
      final owners = {
        for (final r in await txn.rawQuery("SELECT DISTINCT owner_id FROM accounts WHERE role = 'owner' AND owner_id != ?", [_me]))
          r['owner_id'] as String,
      };
      const cursors = "key LIKE 'cursor:%'";
      final synced = (await txn.query('sync_meta', where: cursors, limit: 1)).isNotEmpty;
      // Books synced by an app that did not write down whose they are.
      final tied = found['user'] as String? ?? (synced && owners.length == 1 ? owners.single : null);
      if (tied != null) {
        await _setMeta(txn, 'user', tied);
        // The copy may be old, so everything is asked for once more.
        await txn.delete('sync_meta', where: cursors);
      } else {
        await _quietly(txn, () async {
          for (final o in owners) {
            await LedgerRepository.movePerson(txn, o, _me);
          }
        });
      }
      final now = DateTime.now();
      await _setBrought(txn, {for (final r in await txn.query('accounts', columns: ['id'])) r['id'] as String: (at: now, chosen: false)});
      return tied;
    });
  }

  /// What has to change for an account to be as the backup has it.
  Future<_Plan> _plan(Transaction txn, _Books books, String id, {_Books? undone}) async {
    final rows = books.rows[id] ?? const {};
    final here = (await txn.query('accounts', where: 'id = ?', whereArgs: [id])).firstOrNull;
    final type = [
      ...?rows['account_types'],
      ...await txn.query('account_types', where: 'account_id = ?', whereArgs: [id]),
    ].firstOrNull;
    final plan = _Plan(id, books.accounts[id], here, type?['type'] as String?);
    final left = undone?.accounts[id];
    plan.keepsName = left != null && here != null && !_same(here, left);
    final own = (await txn.query(_currencies, where: 'account_id = ?', whereArgs: [id])).firstOrNull;
    plan.currencyHere = _currency(own);
    // A book whose list was not written yet had the starters, which only show where there are no rows.
    bool told(String table) =>
        books.has(table) && (undone?.has(table) ?? true) && (table != 'cash_categories' || (rows[table]?.isNotEmpty ?? false));
    // The file says nothing about it: the account keeps its rows, or gets back those that were deleted with it.
    for (final t in _later) {
      if (told(t) || here == null || _live(here)) continue;
      final gone = await txn.query(t, where: 'account_id = ? AND deleted_at = ?', whereArgs: [id, here['deleted_at']]);
      plan.steps.addAll([for (final r in gone) _Step(t, r, {...r, 'deleted_at': null})]);
    }
    plan.currency = told(_currencies)
        ? _currency(rows[_currencies]?.firstOrNull)
        : _currency(plan.steps.where((s) => s.table == _currencies).firstOrNull?.then ?? own);
    if (!told(AppDatabase.linkTable)) {
      final links = await txn.query(AppDatabase.linkTable, columns: ['source_id'], where: 'account_id = ?', whereArgs: [id]);
      plan.linked.addAll([for (final r in links) r['source_id'] as String]);
    }
    for (final t in _rowTables) {
      if (_later.contains(t) && !told(t)) continue;
      final then = {for (final r in rows[t] ?? const <_Row>[]) r['id'] as String: r};
      then.values.forEach(plan.then.add(t));
      if (here != null) {
        for (final now in await txn.query(t, where: 'account_id = ?', whereArgs: [id])) {
          plan.now.add(t)(now);
          final to = then.remove(now['id']);
          if (_differ(now, to) && !(undone?.changedSince(t, now) ?? false)) plan.steps.add(_Step(t, now, to));
        }
      }
      plan.steps.addAll([for (final r in then.values) _Step(t, null, r)]);
    }
    return plan;
  }

  /// The other half of each transfer that changes, where it is in none of the [accounts]: it is taken from the backup too.
  Future<List<_Step>> _halves(
    Transaction txn,
    _Books books,
    Set<String> accounts,
    List<_Step> steps, {
    _Books? undone,
    bool viewOnlyToo = false,
  }) async {
    final transfers = {
      for (final s in steps)
        if (s.table == 'entries' && !s.quiet) ?s.row['transfer_id'] as String?,
    }.toList();
    if (transfers.isEmpty) return const [];
    final editable = {
      for (final r in await txn.query('accounts', where: 'deleted_at IS NULL'))
        if (!accounts.contains(r['id']) && (viewOnlyToo || r['role'] != AccountRole.viewer.name)) r['id'] as String,
    };
    final here = <String, List<_Row>>{};
    for (var i = 0; i < transfers.length; i += 500) {
      final some = transfers.sublist(i, min(i + 500, transfers.length));
      for (final r in await txn.query('entries', where: 'transfer_id IN (${List.filled(some.length, '?').join(', ')})', whereArgs: some)) {
        if (editable.contains(r['account_id'])) (here[r['transfer_id'] as String] ??= []).add(r);
      }
    }
    final out = <_Step>[];
    for (final t in transfers) {
      final halves = books.transfers[t] ?? const <_Row>[];
      final then = {
        for (final h in halves)
          if (editable.contains(h['account_id']) && _live(books.accounts[h['account_id']])) h['id'] as String: h,
      };
      for (final now in here[t] ?? const <_Row>[]) {
        final to = then.remove(now['id']);
        // The transfer was there, but the backup has no such account: it cannot say how its half was.
        if (to == null && halves.any(_live) && !_live(books.accounts[now['account_id']])) continue;
        if (_differ(now, to) && !(undone?.changedSince('entries', now) ?? false)) out.add(_Step('entries', now, to));
      }
      out.addAll([for (final h in then.values) if (_live(h)) _Step('entries', null, h)]);
    }
    return out;
  }

  /// Not on this device: as the backup has it, history included.
  Future<void> _insert(Transaction txn, _Row account, Map<String, List<_Row>> rows) async {
    await txn.insert('accounts', account);
    for (final t in AppDatabase.syncedTables) {
      final some = rows[t] ?? const <_Row>[];
      await _inBatches(txn, some, (batch, r) {
        // A line or a person that is here already stays as it is.
        final ignore = t == 'entry_changes' || t == 'account_members';
        batch.insert(t, r, conflictAlgorithm: ignore ? ConflictAlgorithm.ignore : null);
      });
    }
    await _keepOthersLines(txn, account['id'] as String);
  }

  /// The cloud takes history only from the one who wrote it: what somebody else did stays on this device.
  Future<void> _keepOthersLines(Transaction txn, String account) => txn.rawDelete(
    '''DELETE FROM sync_outbox WHERE tbl = 'entry_changes'
       AND row_id IN (SELECT id FROM entry_changes WHERE account_id = ? AND changed_by != ?)''',
    [account, _me],
  );

  /// The account whose payment wrote each cash book line.
  static Future<Map<String, String>> _writers(Transaction txn) async => {
    for (final (table, column) in [
      for (final t in LedgerRepository.linkedTables) (t, 'entry_id'),
      ('bus_trips', 'cash_in_id'),
      ('bus_trips', 'cash_out_id'),
    ])
      for (final r in await txn.query(table, columns: [column, 'account_id'], where: '$column IS NOT NULL'))
        r[column] as String: r['account_id'] as String,
  };

  Future<void> _makeEqual(Transaction txn, _Plan p, Map<String, List<_Row>> rows) async {
    final at = isoNow();
    final account = p.account!;
    if (!_live(p.here) || !_same(p.here!, account) && !p.keepsName) {
      await txn.update(
        'accounts',
        {for (final c in _ownColumns) c: account[c], 'deleted_at': null, 'updated_at': at},
        where: 'id = ?',
        whereArgs: [p.id],
      );
    }
    // The type of an account never changes; it only went with the account.
    await txn.update(
      'account_types',
      {'deleted_at': null, 'updated_at': at},
      where: 'account_id = ? AND deleted_at IS NOT NULL',
      whereArgs: [p.id],
    );
    for (final r in rows['account_types'] ?? const <_Row>[]) {
      await txn.insert('account_types', r, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    final known = {
      for (final r in await txn.query('entry_changes', columns: ['id'], where: 'account_id = ?', whereArgs: [p.id])) r['id'],
    };
    final lines = [for (final r in rows['entry_changes'] ?? const <_Row>[]) if (!known.contains(r['id'])) r];
    await _inBatches(txn, lines, (batch, r) => batch.insert('entry_changes', r, conflictAlgorithm: ConflictAlgorithm.ignore));
    if (lines.isNotEmpty) await _keepOthersLines(txn, p.id);
    await _apply(txn, p.steps);
  }

  /// Each row changes as an edit, a deletion or an undo would change it, and a cash book entry gets its line.
  Future<void> _apply(Transaction txn, List<_Step> steps) {
    final at = isoNow();
    return _inBatches(txn, steps, (batch, s) {
      final _Step(:table, :now, :then) = s;
      final entry = table == 'entries';
      if (now == null) {
        batch.insert(table, s.quiet ? then! : {...then!, 'updated_at': at, if (entry) 'updated_by': _me});
      } else {
        batch.update(
          table,
          {
            if (_live(then))
              for (final MapEntry(key: column, :value) in then!.entries)
                if (!_stamps.contains(column)) column: value,
            'deleted_at': _live(then) ? null : at,
            'updated_at': at,
            if (entry) ...{'updated_by': _me, 'version': max(now['version'] as int, then?['version'] as int? ?? 0) + 1},
          },
          where: 'id = ?',
          whereArgs: [now['id']],
        );
      }
      if (!entry || s.quiet) return;
      final before = _live(now) ? Entry.fromRow(now!).snapshot() : null;
      final after = _live(then) ? Entry.fromRow({...?now, ...then!}).snapshot() : null;
      final action = before == null ? ChangeAction.created : (after == null ? ChangeAction.deleted : ChangeAction.updated);
      // Only its photo differs, which has no line at an edit either.
      if (action == ChangeAction.updated && before!.entries.every((e) => after![e.key] == e.value)) return;
      batch.insert('entry_changes', ledger.historyLine(Entry.fromRow(s.row), action, before, after));
    });
  }

  static Future<void> _inBatches<T>(Transaction txn, List<T> all, void Function(Batch batch, T one) add) async {
    for (var i = 0; i < all.length; i += 500) {
      final batch = txn.batch();
      for (final one in all.sublist(i, min(i + 500, all.length))) {
        add(batch, one);
      }
      await batch.commit(noResult: true);
    }
  }

  /// Who shares an account and its place in the list are not the backup's to say.
  static const _ownColumns = ['name', 'description'];

  static bool _same(_Row here, _Row file) => _ownColumns.every((c) => here[c] == file[c]);

  /// When a row was written and by whom says nothing about what is in it.
  static const _stamps = {
    'id', 'account_id', 'created_at', 'updated_at', 'deleted_at', 'created_by', 'updated_by', 'version', //
  };

  static bool _differ(_Row now, _Row? then) {
    if (_live(now) != _live(then)) return true;
    if (!_live(now)) return false;
    return then!.entries.any((e) => !_stamps.contains(e.key) && !_equal(e.key, now[e.key], e.value));
  }

  /// A time that went through a browser has lost its microseconds.
  static bool _equal(String column, Object? a, Object? b) {
    if (a == b) return true;
    if (a is! String || b is! String || !column.endsWith('_at')) return false;
    final (x, y) = (DateTime.tryParse(a), DateTime.tryParse(b));
    return x != null && y != null && x.millisecondsSinceEpoch == y.millisecondsSinceEpoch;
  }
}

/// A backup, account by account, with what its maker wrote as this install's own.
class _Books {
  final accounts = <String, _Row>{};
  final rows = <String, Map<String, List<_Row>>>{};
  final transfers = <String, List<_Row>>{};

  final Set<String> _tables;

  /// False for a file that an app made which did not have the [table] yet.
  bool has(String table) => _tables.contains(table);

  late final _byId = {
    for (final of in rows.values)
      for (final MapEntry(key: table, value: list) in of.entries)
        for (final r in list) (table, r['id']): r,
  };

  /// Whether a row is not as a restore of this backup left it.
  bool changedSince(String table, _Row now) => RestoreRepository._differ(now, _byId[(table, now['id'])]);

  _Books.of(BackupFile file, String me) : _tables = {...file.data.keys} {
    final all = file.data['accounts'] ?? const <_Row>[];
    // An account with the role owner is the maker's own, also where an older app brought it from one more install.
    final makers = {
      ?file.maker.userId,
      for (final a in all)
        if (AccountRole.parse(a['role'] as String?) == AccountRole.owner) a['owner_id'] as String,
    }..remove(me);
    // A backup from before an update can hold tables this app no longer reads.
    for (final table in AppDatabase.syncedTables) {
      final people = LedgerRepository.personColumns[table] ?? const [];
      for (final r in file.data[table] ?? const <_Row>[]) {
        final moved = [for (final c in people) if (makers.contains(r[c])) c];
        final row = moved.isEmpty ? r : {...r, for (final c in moved) c: me};
        if (table == 'accounts') {
          accounts[row['id'] as String] = row;
          continue;
        }
        ((rows[row['account_id'] as String] ??= {})[table] ??= []).add(row);
        if (table == 'entries') {
          if (row['transfer_id'] case final String t) (transfers[t] ??= []).add(row);
        }
      }
    }
  }
}

/// What becomes of one row: [now] on the device, [then] in the backup.
class _Step {
  final String table;
  final _Row? now;
  final _Row? then;

  const _Step(this.table, this.now, this.then);

  _Row get row => (now ?? then)!;

  static bool _live(_Row? r) => RestoreRepository._live(r);

  /// It was deleted before the backup, and only its row is not here.
  bool get quiet => now == null && !_live(then);
  bool get goes => _live(now) && !_live(then);
  bool get comes => !_live(now) && _live(then);
  bool get changes => _live(now) && _live(then);
}

class _Plan {
  final String id;
  final _Row? account;
  final _Row? here;
  final String? typeCode;
  final steps = <_Step>[];
  final now = _Tally();
  final then = _Tally();

  BookCurrency? currency;
  BookCurrency? currencyHere;

  /// The payments here that have a line in a cash book, when the backup cannot say which of its own have.
  final linked = <String>{};

  /// It was renamed after the restore that is undone.
  bool keepsName = false;

  _Plan(this.id, this.account, this.here, this.typeCode);

  bool get mine {
    final row = here ?? account;
    return row == null || AccountRole.parse(row['role'] as String?) == AccountRole.owner;
  }
}

class _Tally {
  int _records = 0;
  double _balance = 0;
  String _last = '';

  void Function(_Row r) add(String table) => (r) {
    // A deletion is a change too.
    if (r['updated_at'] case final String at when at.compareTo(_last) > 0) _last = at;
    if (!RestoreRepository._live(r) || !RestoreRepository._isRecord(table)) return;
    _records++;
    if (table == 'entries') _balance += (r['type'] == 'in' ? 1 : -1) * (r['amount'] as num);
  };

  AccountSide side(bool cashBook) =>
      (records: _records, balance: cashBook ? _balance : null, last: _last.isEmpty ? null : fromIso(_last));
}
