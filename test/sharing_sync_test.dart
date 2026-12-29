import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/services/cloud_sync.dart';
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

  Future<_Device> device(String id, String token) async {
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
    final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/$token.db');
    final ledger = LedgerController(LedgerRepository(db, Actor(settings.userId, token)), settings);
    await ledger.load();
    return _Device(ledger, settings, client);
  }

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
    for (final d in [a, b]) {
      await d.syncNow();
      d.dispose();
      await d.client.dispose();
      await d.ledger.repo.db.close();
    }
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
