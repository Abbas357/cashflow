import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/data/backup/backup_file.dart';
import 'package:cash_flow/data/backup/backup_saver_io.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/services/backups.dart';
import 'package:cash_flow/services/cloud_sync.dart';
import 'package:cash_flow/services/restore.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _owner = '00000000-0000-4000-8000-00000000000a';
const _guest = '00000000-0000-4000-8000-00000000000b';

/// The parts of the cloud that sharing needs, with its rules for who may see an account and who may be added to it.
class _FakeCloud {
  final HttpServer server;
  final tables = <String, Map<String, Map<String, dynamic>>>{};
  final refused = <String>[];
  var _clock = DateTime.utc(2026, 12, 20);

  /// Requests still answered before the connection goes; null keeps it.
  int? left;

  _FakeCloud(this.server) {
    server.listen(_answer);
  }

  Map<String, Map<String, dynamic>> of(String table) => tables[table] ??= {};
  Iterable<Map<String, dynamic>> get members => of('account_members').values;
  Map<String, dynamic> get guest => members.singleWhere((m) => m['role'] != 'owner');

  void _put(String table, Map<String, dynamic> row) =>
      of(table)[row['id'] as String] = {...row, 'updated_at': (_clock = _clock.add(const Duration(minutes: 1))).toIso8601String()};

  Future<void> _answer(HttpRequest req) async {
    final body = await utf8.decoder.bind(req).join();
    final res = req.response..headers.contentType = ContentType.json;
    final path = req.uri.pathSegments;
    final table = path.last;
    final q = req.uri.queryParameters;
    if (path.first != 'rest' || left == 0) {
      res.statusCode = 500;
      res.write('{"message": "no connection", "code": "XX000"}');
      return res.close();
    }
    if (left != null) left = left! - 1;
    final me = req.headers.value('authorization')!.endsWith('owner') ? _owner : _guest;
    final mine = {for (final m in members) if (m['user_id'] == me && m['status'] == 'active') m['account_id']};
    if (path.contains('rpc')) {
      final waiting = [for (final m in members) if (me == _guest && m['status'] == 'pending') m];
      if (table == 'my_invitations') {
        res.write(jsonEncode([
          for (final m in waiting) {'member_id': m['id'], 'account_id': m['account_id'], 'role': m['role'], 'invited_at': '2026-12-20T00:00:00Z'},
        ]));
      } else {
        _put('account_members', {...waiting.single, 'user_id': me, 'status': 'active'});
        res.write(jsonEncode(waiting.single['account_id']));
      }
    } else if (req.method == 'POST') {
      res.statusCode = 201;
      final sent = jsonDecode(body);
      final rows = (sent is List ? sent : [sent]).cast<Map<String, dynamic>>();
      if (table == 'account_members' && rows.any((r) => r['status'] != 'pending' || r['user_id'] != null)) {
        refused.add(table);
        res.statusCode = 403;
        res.write('{"code": "42501", "message": "new row violates row-level security policy"}');
      } else {
        final keep = req.headers.value('prefer')!.contains('ignore-duplicates');
        for (final r in rows) {
          if (keep && of(table).containsKey(r['id'])) continue;
          _put(table, {...?of(table)[r['id']], ...r});
          if (table == 'accounts' && !members.any((m) => m['account_id'] == r['id'])) {
            _put('account_members', {
              'id': 'owner-of-${r['id']}', 'account_id': r['id'], 'user_id': me, 'role': 'owner', 'status': 'active',
              'phone': '', 'email': '', 'display_name': '', 'joined_at': '2026-12-01T00:00:00Z',
            });
          }
        }
      }
    } else if (req.method == 'PATCH') {
      final row = of(table)[q['id']!.substring(3)];
      final only = {for (final k in ['role', 'status']) if (q.containsKey(k)) k: q[k]!};
      if (row != null && only.entries.every((e) => e.value.startsWith('neq.') ? row[e.key] != e.value.substring(4) : row[e.key] == e.value.substring(3))) {
        _put(table, {...row, ...jsonDecode(body) as Map<String, dynamic>});
      }
      res.statusCode = 204;
    } else {
      final after = RegExp(r'updated_at\.gt\."([^"]+)"').firstMatch(q['or'] ?? '')?.group(1);
      final among = req.uri.queryParametersAll[table == 'accounts' ? 'id' : 'account_id']?.first;
      res.write(jsonEncode([
        for (final r in of(table).values)
          if (mine.contains(table == 'accounts' ? r['id'] : r['account_id']) &&
              (after == null || DateTime.parse(r['updated_at'] as String).isAfter(DateTime.parse(after))) &&
              (among == null || among.contains((table == 'accounts' ? r['id'] : r['account_id']) as String)))
            r,
      ]));
    }
    await res.close();
  }
}

class _Device extends CloudSync {
  @override
  final SupabaseClient client;

  _Device(super.ledger, super.settings, this.client);

  @override
  bool get available => true;

  Account? named(String name) => ledger.accounts.where((a) => a.name == name).firstOrNull;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The test binding answers every request with 400; this suite talks to its own fake of the cloud.
  HttpOverrides.global = null;
  sqfliteFfiInit();

  late Directory dir;
  late _FakeCloud cloud;
  late _Device a, b;
  late Account shared;
  final more = <_Device>[];

  Future<_Device> device(String id, String token, {String? file}) async {
    final client = SupabaseClient(
      'http://127.0.0.1:${cloud.server.port}',
      'test',
      authOptions: const AuthClientOptions(autoRefreshToken: false, authFlowType: AuthFlowType.implicit),
    );
    await client.auth.recoverSession(jsonEncode({
      'access_token': token,
      'token_type': 'bearer',
      'user': {
        'id': id,
        'aud': 'authenticated',
        'email': '$token@test.dev',
        'app_metadata': <String, Object>{},
        'user_metadata': <String, Object>{},
        'created_at': '2026-12-01T00:00:00Z',
      },
    }));
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController(await SharedPreferences.getInstance());
    final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/${file ?? token}.db');
    final ledger = LedgerController(LedgerRepository(db, Actor(settings.userId, token)), settings);
    await claimBooks(ledger);
    await ledger.load();
    final made = _Device(ledger, settings, client);
    if (file != null) more.add(made);
    return made;
  }

  /// A new phone of the owner's, not signed in to the app yet, with the database that Android brought from another one.
  Future<_Device> arrival(String from) async {
    await File('${dir.path}/$from.db').copy('${dir.path}/arrived.db');
    return device(_owner, 'owner', file: 'arrived');
  }

  String sorted(Iterable<num> amounts) => ([for (final a in amounts) a.toInt()]..sort()).join(' ');
  Future<String> amounts(_Device d, String account) async =>
      sorted([for (final e in await d.ledger.repo.entries(accountId: account)) e.amount]);
  String inCloud(String account) => sorted([
    for (final e in cloud.of('entries').values)
      if (e['account_id'] == account && e['deleted_at'] == null) e['amount'] as num,
  ]);

  Future<void> setRole(AccountRole role) async {
    final member = (await a.ledger.repo.members(shared.id)).singleWhere((m) => m.role != AccountRole.owner);
    await a.ledger.repo.setMemberRole(member.id, role);
    await a.syncNow();
  }

  // The owner's entry is in the cloud before the guest's own, and the invitation comes after both.
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('cash_flow_sharing');
    cloud = _FakeCloud(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));
    a = await device(_owner, 'owner');
    shared = await a.ledger.createAccount('Shared');
    await a.ledger.addEntry(account: shared.id, type: EntryType.cashIn, amount: 1000, at: DateTime(2026, 12, 1));
    await a.start();
    b = await device(_guest, 'guest');
    await b.ledger.addEntry(type: EntryType.cashOut, amount: 5, at: DateTime(2026, 12, 2));
    await b.start();
    await b.sync();
    await a.ledger.repo.inviteByEmail(accountId: shared.id, email: 'guest@test.dev', role: AccountRole.editor);
    await a.syncNow();
    await b.sync();
  });

  tearDown(() async {
    cloud.left = null;
    for (final d in [a, b, ...more]) {
      await d.syncNow();
      d.dispose();
      await d.client.dispose();
      await d.ledger.repo.db.close();
    }
    more.clear();
    await cloud.server.close(force: true);
    await dir.delete(recursive: true);
  });

  test('a shared account comes with what is older than the last download, also when the connection drops on the way', () async {
    cloud.left = 20;
    await b.acceptInvitation(b.invitations.single);
    expect(b.status, isNot(SyncState.synced));
    cloud.left = null;
    await b.sync();
    expect((b.status, b.error), (SyncState.synced, null));
    expect((await b.ledger.repo.entries(accountId: shared.id)).single.amount, 1000);
    expect(b.named('Shared')!.canEdit, isTrue);
  });

  test('an entry goes up when the app is left, without the wait', () async {
    await a.ledger.addEntry(account: shared.id, type: EntryType.cashIn, amount: 70, at: DateTime(2026, 12, 3));
    a.didChangeAppLifecycleState(AppLifecycleState.hidden);
    for (var i = 0; i < 40 && cloud.of('entries').length < 3; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect([for (final e in cloud.of('entries').values) e['amount']], contains(70));
  });

  test('a sync asked for while another one fails is made up for', () async {
    cloud.left = 0;
    final failing = b.syncNow();
    unawaited(b.sync());
    await failing;
    expect(b.status, SyncState.failed);
    cloud.left = null;
    for (var i = 0; i < 60 && b.status != SyncState.synced; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(b.status, SyncState.synced);
  });

  test('a new role of somebody who has joined stays, and reaches them', () async {
    await b.acceptInvitation(b.invitations.single);
    await a.sync();
    for (final role in [AccountRole.viewer, AccountRole.editor, AccountRole.viewer]) {
      await setRole(role);
      expect(cloud.guest['role'], role.name);
      expect((await a.ledger.repo.members(shared.id)).singleWhere((m) => m.role != AccountRole.owner).role, role);
      await b.sync();
      expect(b.named('Shared')!.role, role);
    }
    expect(cloud.refused, isEmpty);
  });

  test('a new role chosen before hearing that they joined does not put them out', () async {
    await b.acceptInvitation(b.invitations.single);
    await setRole(AccountRole.viewer);
    expect((cloud.guest['status'], cloud.guest['user_id'], cloud.guest['role']), ('active', _guest, 'viewer'));
  });

  test('two members who start the categories of a book at the same time make one list, and a change to it stays', () async {
    await b.acceptInvitation(b.invitations.single);
    await b.sync();
    CashCategory named(_Device d, String name) => d.ledger.categories.singleWhere((c) => c.name == name);
    Future<Entry> file(_Device d, double amount) async {
      await d.ledger.selectAccount(d.named('Shared')!);
      return d.ledger.addEntry(type: EntryType.cashOut, amount: amount, at: DateTime(2026, 12, 4), category: named(d, 'Food'));
    }

    // The guest starts without having heard of the owner's list.
    final (mine, theirs) = (await file(a, 120), await file(b, 250));
    await a.ledger.changeCategory(named(a, 'Food'), name: 'Kitchen', icon: 'food');
    await a.ledger.removeCategory(named(a, 'Rent'));
    await a.syncNow();
    await b.syncNow();
    await a.syncNow();
    expect((a.error, b.error, a.rejected + b.rejected), (null, null, 0));
    expect(cloud.of('cash_categories'), hasLength(12));
    for (final d in [a, b]) {
      expect(d.ledger.categories, hasLength(11));
      expect([for (final e in [mine, theirs]) d.ledger.filed[e.id]?.name], ['Kitchen', 'Kitchen']);
    }
  });

  test('the monthly limit of a shared book is one for both, and who may only view cannot change it', () async {
    await b.acceptInvitation(b.invitations.single);
    await b.sync();
    for (final d in [a, b]) {
      await d.ledger.selectAccount(d.named('Shared')!);
    }
    // The guest sets one without having heard of the owner's.
    await a.ledger.setMonthlyLimit(shared.id, 20000);
    await b.ledger.setMonthlyLimit(shared.id, 15000);
    await a.syncNow();
    await b.syncNow();
    await a.syncNow();
    expect((a.error, b.error, a.rejected + b.rejected), (null, null, 0));
    expect(cloud.of('cash_limits'), hasLength(1));
    expect((a.ledger.monthlyLimit, b.ledger.monthlyLimit), (15000, 15000));
    await setRole(AccountRole.viewer);
    await b.sync();
    await expectLater(b.ledger.setMonthlyLimit(shared.id, 0), throwsA(isA<ViewOnly>()));
    expect(b.ledger.monthlyLimit, 15000);
  });

  Future<Future<void> Function()> restored(_Device d, BackupFile file, String id, {required bool settingsToo}) async {
    final restore = Restore(d.ledger, d, file);
    return restore.run({id}, seen: await restore.look(), settingsToo: settingsToo);
  }

  test('a restore puts nobody out, and what it takes away goes in the cloud too', () async {
    Backups.instance = Backups(FolderSaver(() async => Directory('${dir.path}/backups')));
    await b.acceptInvitation(b.invitations.single);
    await a.sync();
    final then = BackupFile(DateTime.now(), backupMaker(a.settings), await a.ledger.repo.dump());
    await a.ledger.addEntry(account: shared.id, type: EntryType.cashIn, amount: 70, at: DateTime(2026, 12, 3));
    await a.syncNow();
    await b.sync();
    expect(await amounts(b, shared.id), '70 1000');
    final members = jsonEncode([...cloud.members]);

    final undo = await restored(a, then, shared.id, settingsToo: false);
    final waiting = await a.ledger.repo.db.query('sync_outbox');
    expect({for (final w in waiting) w['tbl']}, {'entries', 'entry_changes'});
    await a.syncNow();
    await b.sync();
    expect((inCloud(shared.id), await amounts(b, shared.id)), ('1000', '1000'));
    expect(jsonEncode([...cloud.members]), members);

    await undo();
    await a.syncNow();
    await b.sync();
    expect(await amounts(b, shared.id), '70 1000');
  });

  test('signing out while the Undo of a restore is still at work sends what that brings back', () async {
    Backups.instance = Backups(FolderSaver(() async => Directory('${dir.path}/backups')));
    final then = BackupFile(DateTime.now(), backupMaker(a.settings), await a.ledger.repo.dump());
    await a.ledger.addEntry(account: shared.id, type: EntryType.cashIn, amount: 70, at: DateTime(2026, 12, 3));
    await a.syncNow();
    final undo = await restored(a, then, shared.id, settingsToo: false);
    await a.syncNow();
    expect(inCloud(shared.id), '1000');
    await Future.wait([undo(), a.signOut()]);
    expect((inCloud(shared.id), a.signedIn), ('70 1000', false));
  });

  test("Android's own backup of signed in books goes on after the sign in, and what is newer in the cloud stays", () async {
    final entry = (await a.ledger.repo.entries(accountId: shared.id)).single;
    await a.ledger.repo.updateEntry(entry.copyWith(amount: 1100));
    await a.ledger.repo.addEntry(accountId: shared.id, type: EntryType.cashIn, amount: 50, occurredAt: DateTime(2026, 12, 3));
    final c = await arrival('owner');
    expect((c.settings.cloudUserId, await amounts(c, shared.id)), (_owner, '50 1100'));
    cloud._clock = DateTime.now().toUtc().add(const Duration(hours: 1));
    cloud._put('entries', {...cloud.of('entries')[entry.id]!, 'amount': 1200});
    await c.start();
    expect((c.status, c.error, c.pending), (SyncState.synced, null, 0));
    expect((inCloud(shared.id), await amounts(c, shared.id)), ('50 1200', '50 1200'));
  });

  test("Android's own backup of books that were never signed in is this phone's, and doubles nothing", () async {
    final first = await device(_owner, 'owner', file: 'first');
    final flat = await first.ledger.createAccount('Flat');
    final gone = await first.ledger.createAccount('Gone');
    final entry = await first.ledger.addEntry(account: flat.id, type: EntryType.cashIn, amount: 700, at: DateTime(2026, 12, 3));
    final other = await first.ledger.addEntry(account: flat.id, type: EntryType.cashIn, amount: 40, at: DateTime(2026, 12, 3));
    final c = await arrival('first');
    expect(c.settings.cloudUserId, isNull);
    final owners = await c.ledger.repo.db.rawQuery('SELECT DISTINCT owner_id FROM accounts UNION SELECT DISTINCT created_by FROM entries');
    expect(owners.single.values, [c.settings.userId]);
    await c.ledger.repo.addEntry(accountId: flat.id, type: EntryType.cashIn, amount: 30, occurredAt: DateTime(2026, 12, 4));
    await c.ledger.repo.updateEntry(other.copyWith(amount: 45));

    // The other phone goes up later, with what is older here, and with changes of its own.
    cloud._clock = DateTime.now().toUtc().add(const Duration(hours: 1));
    await first.start();
    await first.ledger.updateEntry(entry.copyWith(amount: 900));
    await first.ledger.deleteAccount(gone);
    await first.syncNow();
    await c.start();
    expect((c.status, c.error, c.pending), (SyncState.synced, null, 0));
    expect((inCloud(flat.id), await amounts(c, flat.id)), ('30 45 900', '30 45 900'));
    expect(c.named('Gone'), isNull);
    expect(cloud.of('accounts')[gone.id]!['deleted_at'], isNotNull);
  });

  test('somebody who restored the file of an account shared with them can still sign in', () async {
    Backups.instance = Backups(FolderSaver(() async => Directory('${dir.path}/backups')));
    await b.acceptInvitation(b.invitations.single);
    await a.sync();
    final file = BackupFile(DateTime.now(), backupMaker(a.settings), await a.ledger.repo.dump());
    final c = await device(_guest, 'guest', file: 'second');
    final own = await c.ledger.createAccount('Own');
    await c.ledger.addEntry(account: own.id, type: EntryType.cashIn, amount: 8, at: DateTime(2026, 12, 3));
    await restored(c, file, shared.id, settingsToo: false);
    await c.start();
    await c.sync();
    expect((c.status, c.error, c.named('Shared')!.role), (SyncState.synced, null, AccountRole.editor));
    expect((await amounts(c, shared.id), cloud.guest['status']), ('1000', 'active'));
    expect((c.settings.cloudUserId, c.named('Own')?.role, inCloud(own.id)), (_guest, AccountRole.owner, '8'));
  });

  test('a book that came by file is in the cloud after the sign in, and still on the phone', () async {
    Backups.instance = Backups(FolderSaver(() async => Directory('${dir.path}/backups')));
    final first = await device(_owner, 'owner', file: 'first');
    final flat = await first.ledger.createAccount('Flat');
    await first.ledger.addEntry(account: flat.id, type: EntryType.cashIn, amount: 700, at: DateTime(2026, 12, 3));
    final c = await device(_owner, 'owner', file: 'second');
    final file = BackupFile(DateTime.now(), backupMaker(first.settings), await first.ledger.repo.dump());
    await restored(c, file, flat.id, settingsToo: true);
    await c.start();
    await c.sync();
    expect((c.named('Flat')!.role, await amounts(c, flat.id), inCloud(flat.id)), (AccountRole.owner, '700', '700'));
    expect((cloud.of('entries').values.last['created_by'], cloud.refused.length), (_owner, 0));
  });

  test('a device from before 2026-12-30 gets the older entries it was not sent', () async {
    await b.acceptInvitation(b.invitations.single);
    final db = b.ledger.repo.db;
    await db.insert('sync_meta', {'key': 'applying', 'value': '1'});
    await db.delete('entries', where: 'account_id = ?', whereArgs: [shared.id]);
    await db.delete('sync_meta', where: "key IN ('applying', 'getting')");
    await b.sync();
    expect(await b.ledger.repo.entries(accountId: shared.id), hasLength(1));
    expect(b.pending, 0);
  });
}
