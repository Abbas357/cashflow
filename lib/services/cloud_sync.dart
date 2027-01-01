import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../core/config/cloud_config.dart';
import '../core/utils/formatters.dart';
import '../data/db/app_database.dart';
import '../data/models/models.dart';
import '../data/repositories/ledger_repository.dart';
import '../data/repositories/restore_repository.dart';
import '../l10n/shared_texts.dart';
import '../state/app_lock.dart';
import '../state/ledger_controller.dart';
import '../state/settings_controller.dart';
import 'auth_popup_io.dart' if (dart.library.js_interop) 'auth_popup_web.dart';
import 'backups.dart';
import 'install_report.dart';
import 'notifier.dart';
import 'push.dart';

enum SyncState {
  unavailable,
  signedOut,
  syncing,
  synced,

  offline,

  failed,
}

/// The device is the source of truth: every read and write goes to local SQLite, and this class syncs behind it.
class CloudSync extends ChangeNotifier with WidgetsBindingObserver {
  final LedgerController ledger;
  final SettingsController settings;

  CloudSync(this.ledger, this.settings);

  static const _pageSize = 500;

  static const _uploadDelay = Duration(seconds: 10);

  static const _checkEvery = Duration(minutes: 5);

  /// A request that gets no answer would leave the sync running for ever.
  Duration get _patience => Duration(seconds: _slow ? 180 : 45);

  /// Asking for a push is not worth a long wait.
  static const _pushPatience = Duration(seconds: 15);

  /// How many tables are asked for at the same time. One by one after a request took too long: on a slow line each then
  /// has the whole line, and what has come down is kept.
  int get _atOnce => _slow ? 1 : 12;
  bool _slow = false;
  static const _nilId = '00000000-0000-0000-0000-000000000000';

  /// Postgres errors that mean the cloud will never take this row; it is skipped so it cannot hold back everything queued after it.
  static const _rejectCodes = {'42501', '23503', '23505', '23514', '23502', '22P02', '22003'};

  SyncState status = SyncState.unavailable;
  DateTime? lastSynced;

  bool signingIn = false;

  int pending = 0;

  int rejected = 0;
  String? error;

  List<Invitation> invitations = const [];

  final _news = <Map<String, dynamic>>[];

  late final Push _pushes = Push(_client);

  void Function(String accountId)? _onOpenAccount;
  String? _openPending;

  set onOpenAccount(void Function(String accountId)? open) {
    _onOpenAccount = open;
    final waiting = _openPending;
    if (open != null && waiting != null) {
      _openPending = null;
      open(waiting);
    }
  }

  void _openFromPush(String accountId) {
    final open = _onOpenAccount;
    if (open == null) {
      _openPending = accountId;
    } else {
      open(accountId);
    }
  }

  StreamSubscription<AuthState>? _auth;
  RealtimeChannel? _channel;
  RealtimeChannel? _inviteChannel;
  Timer? _ringing;
  bool _rangAgain = false;
  final _tableChannels = <String, RealtimeChannel>{};

  /// Tables the cloud reports changes of right now. Every other one is asked for at each sync.
  final _live = <String>{};

  /// Tables with something new in the cloud since the last download, unless [_everything] is to be asked for.
  final _changed = <String>{};
  bool _everything = true;

  /// Tables the cloud project does not have yet (a migration still to be run). Their rows wait in the outbox.
  final _cloudLacks = <String, DateTime>{};
  static const _askAgainAfter = Duration(minutes: 30);
  Timer? _debounce;
  Timer? _periodic;
  String? _uid;
  int _seenRevision = 0;
  AuthPopup? _popup;
  Timer? _signInBackedOut;
  bool _running = false;
  Future<void>? _run;
  int _holding = 0;
  Future<void> _held = Future.value();
  bool _missed = false;
  bool _showingArrivals = false;
  bool _again = false;

  Database get _db => ledger.repo.db;
  SupabaseClient get _client => client;

  @protected
  SupabaseClient get client => Supabase.instance.client;

  bool get available => CloudConfig.enabled;
  User? get user => available ? _client.auth.currentUser : null;
  bool get signedIn => user != null;

  String get name {
    final meta = user?.userMetadata ?? const {};
    final n = (meta['full_name'] ?? meta['name'] ?? '') as String;
    return n.trim().isNotEmpty ? n.trim() : (user?.email ?? namelessYou);
  }

  String? get email => user?.email;
  String? get avatarUrl {
    final meta = user?.userMetadata ?? const {};
    return (meta['avatar_url'] ?? meta['picture']) as String?;
  }

  /// Call once, after the ledger has loaded.
  Future<void> start() async {
    if (!available) return;
    status = SyncState.signedOut;
    _seenRevision = ledger.revision;
    ledger.addListener(_onLedger);
    WidgetsBinding.instance.addObserver(this);
    await _countPending();
    _auth = _client.auth.onAuthStateChange.listen(
      (s) => unawaited(_onAuth(s.session?.user)),
      onError: (Object e) {
        error = '$e';
        notifyListeners();
      },
    );
    try {
      await _onAuth(_client.auth.currentUser);
    } catch (e) {
      status = SyncState.failed;
      error = '$e';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _auth?.cancel();
    _signInBackedOut?.cancel();
    _debounce?.cancel();
    _periodic?.cancel();
    _channel?.unsubscribe();
    _inviteChannel?.unsubscribe();
    _ringing?.cancel();
    _stopTableChannels();
    ledger.removeListener(_onLedger);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The window must open straight from the tap, so nothing here waits first.
  Future<void> signIn() async {
    if (signingIn) {
      _popup?.focus();
      return;
    }
    _setSigningIn(true);
    AppLock.errand();
    try {
      if (kIsWeb) {
        await _signInOnWeb();
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        await _signInOnAndroid();
      } else {
        await _client.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: CloudConfig.redirectUrl,
          queryParams: _signInQuery,
        );
      }
    } catch (_) {
      _setSigningIn(false);
      rethrow;
    }
  }

  static const _signInQuery = {'prompt': 'select_account'};

  Future<void> _signInOnWeb() async {
    final popup = AuthPopup.open();
    // Blocked: the whole tab goes to Google and comes back instead.
    if (popup == null) {
      await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: CloudConfig.redirectUrl,
        queryParams: _signInQuery,
      );
      return;
    }
    _popup = popup;
    try {
      final OAuthResponse start;
      try {
        start = await _client.auth.getOAuthSignInUrl(
          provider: OAuthProvider.google,
          redirectTo: '${CloudConfig.redirectUrl}${AuthPopup.callbackPage}',
          queryParams: _signInQuery,
        );
      } catch (_) {
        popup.close();
        rethrow;
      }
      popup.go(start.url);
      final result = await popup.result;
      final code = result.code;
      if (code != null) {
        await _client.auth.exchangeCodeForSession(code);
      } else if (result.error != null && result.error != 'access_denied') {
        throw AuthException(result.error!);
      }
    } finally {
      _popup = null;
      _setSigningIn(false);
    }
  }

  /// Not `signInWithOAuth`: on Android it always sends Google sign-in out to the browser app.
  Future<void> _signInOnAndroid() async {
    final start = await _client.auth.getOAuthSignInUrl(
      provider: OAuthProvider.google,
      redirectTo: CloudConfig.redirectUrl,
      queryParams: _signInQuery,
    );
    final tab = await supportsLaunchMode(LaunchMode.inAppBrowserView);
    await launchUrl(
      Uri.parse(start.url),
      mode: tab ? LaunchMode.inAppBrowserView : LaunchMode.externalApplication,
    );
  }

  void _setSigningIn(bool on) {
    _signInBackedOut?.cancel();
    if (signingIn == on) return;
    signingIn = on;
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      // While something holds the sync, it would return at once with nothing sent.
      await _held;
      await sync();
    } catch (_) {}
    await hold(() => _leave(settings.forgetCloudUser));
  }

  /// Runs [work] with no sync alongside, one at a time. A sync asked for meanwhile follows it.
  Future<T> hold<T>(Future<T> Function() work) {
    _holding++;
    final result = _held
        .then((_) async {
          while (_running) {
            await Future<void>.delayed(const Duration(milliseconds: 50));
          }
          return work();
        })
        .whenComplete(() {
          _holding--;
          if (_holding > 0 || !_missed) return;
          _missed = false;
          if (signedIn) _schedule(Duration.zero);
        });
    // Counted down by then, or whoever waits for this would still find the sync held.
    _held = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Throws with nothing changed if the cloud cannot be reached or refuses. A sync that finished after the wipe would
  /// write downloaded rows back to the device.
  Future<void> deleteAccount() => hold(() async {
    _debounce?.cancel();
    await deleteFromCloud();
    // Before the wipe, which takes the only id that can find this record.
    try {
      await InstallReport.delete(settings);
    } catch (_) {
      // The account is already gone, and this record has no link to it.
    }
    _news.clear();
    rejected = 0;
    error = null;
    await _leave(settings.eraseAll);
  });

  @protected
  Future<void> deleteFromCloud() => _client.rpc<void>('delete_my_account');

  Future<void> _leave(Future<void> Function() forget) async {
    // While still signed in, so the server forgets this phone.
    await _pushes.stop();
    try {
      await _client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
    await _onAuth(null);
    invitations = const [];
    await settings.setUnreadChanges({});
    await _wipeLocal();
    await forget();
    await ledger.reload();
    _seenRevision = ledger.revision;
    await _countPending();
    notifyListeners();
  }

  Future<void> _onAuth(User? u) async {
    if (u != null) _setSigningIn(false);
    if (u?.id == _uid) return;
    _uid = u?.id;
    _cloudLacks.clear();
    if (u == null) {
      unawaited(_pushes.stop());
      _periodic?.cancel();
      await _channel?.unsubscribe();
      _channel = null;
      await _inviteChannel?.unsubscribe();
      _inviteChannel = null;
      _ringing?.cancel();
      _rangAgain = false;
      _stopTableChannels();
      status = SyncState.signedOut;
      notifyListeners();
      return;
    }
    await hold(() => _adopt(u));
    if (_uid != u.id) return;
    _listenForChanges();
    _periodic?.cancel();
    _periodic = Timer.periodic(_checkEvery, (_) => _scheduleAll());
    await sync();
    await updatePush();
  }

  Future<void> updatePush() async {
    if (!Push.available) return;
    if (signedIn && settings.notifyChanges) {
      await _pushes.start(
        // Android shows nothing for a push while the app is open.
        onArrived: (title, body) {
          unawaited(Notifier.show(title, body));
          _scheduleAll();
        },
        onOpened: _openFromPush,
      );
    } else {
      await _pushes.stop();
    }
  }

  /// Books left by someone who never signed out are removed first, so one person's entries never upload into another's account.
  Future<void> _adopt(User u) async {
    final tied = settings.cloudUserId;
    if (tied == u.id) {
      if (await _meta(_db, 'user') != u.id) await _setMeta(_db, 'user', u.id);
      // Android's own backup brings the books without the settings.
      if ((await RestoreRepository.broughtIn(_db)).isNotEmpty) await _takeName(u);
      return;
    }
    if (tied != null) await _wipeLocal();

    final old = settings.userId;
    await _db.transaction((txn) async {
      await LedgerRepository.movePerson(txn, old, u.id);
      await _setMeta(txn, 'user', u.id);
      await _setMeta(txn, 'fresh', '1');
    });
    await settings.setCloudUser(u.id);
    await _takeName(u);
    await ledger.reload();
    _seenRevision = ledger.revision;
  }

  Future<void> _takeName(User u) async {
    if (settings.name.trim().isEmpty && name != (u.email ?? namelessYou)) await settings.setName(name);
  }

  void _onLedger() {
    if (ledger.revision == _seenRevision) return;
    _seenRevision = ledger.revision;
    // The screen refreshing with downloaded rows is not a change to upload.
    if (_showingArrivals) return;
    unawaited(_countPending());
    if (signedIn) _schedule(_uploadDelay);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && signedIn) {
      // A migration may have been run meanwhile.
      _cloudLacks.clear();
      _scheduleAll();
    }
    // A phone may stop the app here, and the wait for the next upload with it.
    if (state == AppLifecycleState.hidden && signedIn && (pending > 0 || (_debounce?.isActive ?? false))) {
      _schedule(Duration.zero);
    }
    // Back from the Custom Tab with no session on its way: they closed it without signing in.
    if (state == AppLifecycleState.resumed && signingIn && _popup == null) {
      _signInBackedOut?.cancel();
      _signInBackedOut = Timer(const Duration(seconds: 5), () => _setSigningIn(false));
    }
    if (state == AppLifecycleState.paused) _signInBackedOut?.cancel();
  }

  void _schedule(Duration after) {
    _debounce?.cancel();
    _debounce = Timer(after, () => unawaited(_sync()));
  }

  void _scheduleAll() {
    _everything = true;
    _schedule(Duration.zero);
  }

  /// The message itself is not used: the download fetches everything newer in that table than the last one.
  void _heard(String table) {
    _changed.add(table);
    _schedule(const Duration(milliseconds: 600));
  }

  /// What changed while a channel was not open was not reported, so its tables are asked for once more.
  void Function(RealtimeSubscribeStatus, Object?) _following(List<String> tables) {
    var lost = false;
    return (status, _) {
      if (status != RealtimeSubscribeStatus.subscribed) {
        _live.removeAll(tables);
        lost = true;
        return;
      }
      _live.addAll(tables);
      _changed.addAll(tables);
      if (lost) _schedule(const Duration(seconds: 1));
      lost = false;
    };
  }

  void _listenForChanges() {
    unawaited(_channel?.unsubscribe());
    unawaited(_inviteChannel?.unsubscribe());
    _stopTableChannels();
    _live.clear();
    var channel = _client.channel('cash-flow-${_uid ?? ''}');
    for (final t in AppDatabase.baseTables) {
      channel = channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: t,
        callback: (_) => _heard(t),
      );
    }
    _channel = channel.subscribe(_following(AppDatabase.baseTables));
    final address = email;
    _inviteChannel = address == null
        ? null
        : _client
              .channel(_inviteTopic(address))
              .onBroadcast(event: 'invited', callback: (_) => _rung())
              .subscribe();
  }

  /// The cloud shows a waiting invitation to its owner only, so the owner's app rings here. It says nothing but "look".
  static String _inviteTopic(String email) => 'invited-${const Uuid().v5(Namespace.url.value, 'mailto:${email.trim().toLowerCase()}')}';

  /// A failure costs only the speed: they still see it at the next full check.
  Future<void> _ring(Iterable<String> emails) async {
    for (final address in {for (final e in emails) if (e.trim().isNotEmpty) e.trim().toLowerCase()}) {
      final channel = _client.channel(_inviteTopic(address));
      try {
        await channel.httpSend(event: 'invited', payload: const <String, dynamic>{}, timeout: const Duration(seconds: 10));
      } catch (e) {
        debugPrint('Cash Flow: could not ring about an invitation: $e');
      } finally {
        await _client.removeChannel(channel);
      }
    }
  }

  /// Anybody who knows the address can ring, so many rings make one request every few seconds at most.
  void _rung() {
    if (_ringing?.isActive ?? false) {
      _rangAgain = true;
      return;
    }
    unawaited(_lookForInvitations());
    _ringing = Timer(const Duration(seconds: 5), () {
      if (!_rangAgain) return;
      _rangAgain = false;
      _rung();
    });
  }

  Future<void> _lookForInvitations() async {
    try {
      await _refreshInvitations();
    } catch (e) {
      debugPrint('Cash Flow: could not look for invitations: $e');
    }
  }

  /// A newer table gets a channel of its own: a table the cloud lacks fails the whole channel it is in.
  void _listenTo(String table) {
    final uid = _uid;
    if (uid == null || _tableChannels.containsKey(table)) return;
    _tableChannels[table] = _client
        .channel('cash-flow-$uid-$table')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: table,
          callback: (_) => _heard(table),
        )
        .subscribe(_following([table]));
  }

  void _stopTableChannels() {
    for (final c in _tableChannels.values) {
      unawaited(c.unsubscribe());
    }
    _tableChannels.clear();
    _live.removeWhere((t) => !AppDatabase.baseTables.contains(t));
  }

  bool _lacks(String table) {
    final at = _cloudLacks[table];
    return at != null && DateTime.now().difference(at) < _askAgainAfter;
  }

  /// Only a table newer than [AppDatabase.baseTables] may be missing; it is left alone for a while, with no error shown.
  bool _waitsForCloud(String table, PostgrestException e) {
    if (AppDatabase.baseTables.contains(table)) return false;
    // PostgREST's "not in the schema cache", or Postgres's own "no such relation".
    if (e.code != 'PGRST205' && e.code != '42P01') return false;
    _cloudLacks[table] = DateTime.now();
    debugPrint('Cash Flow sync: the cloud has no "$table" table yet; its changes wait on this device');
    return true;
  }

  /// Sends what waits and asks for everything new. Safe to call any time: a call during a run makes that run go round once more.
  Future<void> sync() {
    _everything = true;
    return _sync();
  }

  /// Sends what waits at once, such as a change of who may edit, and asks only for what the cloud reported.
  Future<void> syncNow() => _sync();

  Future<void> _sync() {
    if (!signedIn) return Future.value();
    if (_holding > 0) {
      _missed = true;
      return Future.value();
    }
    if (_running) {
      _again = true;
      return _run ?? Future.value();
    }
    return _run = _syncRounds();
  }

  Future<void> _syncRounds() async {
    _running = true;
    status = SyncState.syncing;
    notifyListeners();
    try {
      do {
        _again = false;
        final all = _everything;
        final named = {..._changed};
        _everything = false;
        _changed.clear();
        try {
          var arrived = await _dropStarterBooks();
          final older = await _yieldToNewer();
          await _push();
          arrived = await _pull(all: all, named: named, older: older) || arrived;
          if (older.isNotEmpty) await RestoreRepository.metTheCloud(_db);
          // After each round, so nobody waits for the next one to see what came.
          if (arrived) await _showArrivals();
        } catch (_) {
          _everything = _everything || all;
          _changed.addAll(named);
          rethrow;
        }
        await _tellOthersDaily();
        await _remember();
        await _announce();
        await _refreshInvitations();
      } while (_again);
      status = SyncState.synced;
      lastSynced = DateTime.now();
      error = null;
      _slow = false;
    } on PostgrestException catch (e) {
      status = SyncState.failed;
      error = e.message;
    } on AuthException catch (e) {
      status = SyncState.failed;
      error = e.message;
    } on TimeoutException catch (e) {
      status = SyncState.offline;
      error = '$e';
      if (!_slow) _schedule(const Duration(seconds: 5));
      _slow = true;
    } catch (e) {
      status = SyncState.offline;
      error = '$e';
    } finally {
      _running = false;
      // Asked for during a run that failed, as when the app comes back and finds the connection gone.
      if (_again) _schedule(const Duration(seconds: 1));
      await _countPending();
      notifyListeners();
    }
  }

  Future<void> _showArrivals() async {
    _showingArrivals = true;
    try {
      await ledger.syncArrived();
    } finally {
      _showingArrivals = false;
    }
  }

  /// The empty "Personal" account made at first launch goes if nothing was written to it and the cloud has books.
  Future<bool> _dropStarterBooks() async {
    if (await _meta(_db, 'fresh') == null) return false;
    final cloud = await _client.from('accounts').select('id').limit(1).timeout(_patience);
    final untouched = await _count('SELECT COUNT(*) FROM entries') == 0 &&
        await _count("SELECT COUNT(*) FROM account_members WHERE role != 'owner'") == 0 &&
        await _count('SELECT COUNT(*) FROM accounts') <= 1;
    final drop = cloud.isNotEmpty && untouched;
    await _db.transaction((txn) async {
      if (drop) {
        await _applying(txn, () async {
          await txn.delete('account_members');
          await txn.delete('accounts');
          await txn.delete('sync_outbox');
        });
      }
      await txn.delete('sync_meta', where: 'key = ?', whereArgs: ['fresh']);
    });
    return drop;
  }

  /// An account that came from a file or from Android's own backup is as old as that copy. Where the cloud has it, only
  /// what was changed here since it came, or is newer than the cloud's, is sent. Returns those accounts: they have to
  /// come down whole.
  Future<Set<String>> _yieldToNewer() async {
    final brought = await RestoreRepository.broughtIn(_db);
    if (brought.isEmpty) return const {};
    final there = await _client.from('accounts').select('id, deleted_at').timeout(_patience);
    final both = [
      for (final r in there)
        // Deleted since, one that somebody chose to restore comes back, and one that came with a whole database does not.
        if (brought[r['id']] case final b? when r['deleted_at'] == null || !b.chosen) r['id'] as String,
    ];
    for (final table in AppDatabase.syncedTables) {
      if (both.isEmpty) break;
      final account = table == 'accounts' ? 'id' : 'account_id';
      // Who shares it is the cloud's to say.
      if (table == 'account_members') {
        await _db.delete(
          'sync_outbox',
          where: 'tbl = ? AND row_id IN (SELECT id FROM $table WHERE $account IN (${_marks(both.length)}))',
          whereArgs: [table, ...both],
        );
        continue;
      }
      final here = {
        for (final r in await _db.rawQuery(
          '''SELECT id, $account AS account, ${table == 'entry_changes' ? 'changed_at' : 'updated_at'} AS at FROM $table
             WHERE $account IN (${_marks(both.length)}) AND id IN (SELECT row_id FROM sync_outbox WHERE tbl = ?)''',
          [...both, table],
        ))
          r['id'] as String: (account: r['account'] as String, at: DateTime.parse(r['at'] as String)),
      };
      if (here.isEmpty || _lacks(table)) continue;
      var after = _nilId;
      while (true) {
        final List<Map<String, dynamic>> rows;
        try {
          rows = await _client
              .from(table)
              .select('id, updated_at')
              .inFilter(account, both)
              .gt('id', after)
              .order('id', ascending: true)
              .limit(_pageSize)
              .timeout(_patience);
        } on PostgrestException catch (e) {
          if (_waitsForCloud(table, e)) break;
          rethrow;
        }
        final batch = _db.batch();
        for (final r in rows) {
          final h = here[r['id']];
          if (h == null || h.at.isAfter(brought[h.account]!.at) || h.at.isAfter(DateTime.parse(r['updated_at'] as String))) continue;
          batch.delete('sync_outbox', where: 'tbl = ? AND row_id = ?', whereArgs: [table, r['id']]);
        }
        await batch.commit(noResult: true);
        if (rows.length < _pageSize) break;
        after = rows.last['id'] as String;
      }
    }
    await RestoreRepository.foundInCloud(_db, {...both});
    return {...both};
  }

  Future<void> _push() async {
    final debtsUp = <String>{};
    final invited = <String>{};
    for (final table in AppDatabase.syncedTables) {
      if (_lacks(table)) continue;
      while (true) {
        final queued = await _db.query(
          'sync_outbox',
          where: 'tbl = ?',
          whereArgs: [table],
          orderBy: 'seq',
          limit: 200,
        );
        if (queued.isEmpty) break;

        final upserts = [for (final q in queued) if (q['op'] == 'upsert') q['row_id'] as String];
        final deletes = [for (final q in queued) if (q['op'] == 'delete') q['row_id'] as String];

        if (upserts.isNotEmpty) {
          final rows = await _db.query(table, where: 'id IN (${_marks(upserts.length)})', whereArgs: upserts);
          final owned = const {'accounts', 'account_members', 'account_types', 'account_currencies', 'pay_details'}.contains(table)
              ? await _ownedAccounts()
              : const <String>{};
          final payload = [
            for (final r in rows) ?_toCloud(table, r, owned),
          ];
          if (table == 'account_members') {
            await _uploadMembers(payload);
            invited.addAll([for (final r in payload) if (r['status'] == MemberStatus.pending.name) r['email'] as String? ?? '']);
          } else if (!await _upload(table, payload)) {
            break;
          }
          if (table == 'entry_changes') await _pushToOthers([for (final r in rows) r['id'] as String]);
          // An email saved later on a person tells them too.
          if (table == 'debt_entries' || table == 'people') {
            debtsUp.addAll([
              for (final r in rows)
                if (table == 'debt_entries' || (r['email'] as String? ?? '').isNotEmpty) r['account_id'] as String,
            ]);
          }
        }
        // Accounts and entries are only soft-deleted in the cloud; people removed from an account are really removed.
        if (deletes.isNotEmpty && table == 'account_members') {
          await _guard(() => _client.from(table).delete().inFilter('id', deletes).timeout(_patience));
        }

        final seqs = [for (final q in queued) q['seq']];
        await _db.delete('sync_outbox', where: 'seq IN (${_marks(seqs.length)})', whereArgs: seqs);
      }
    }
    unawaited(_ring(invited));
    await _tellOthers(debtsUp);
  }

  /// Not as whole rows: the cloud lets an owner add an invitation that waits, but refuses one who has joined as a new
  /// row, and a copy from before they joined would put them back among the invited.
  Future<void> _uploadMembers(List<Map<String, Object?>> rows) async {
    final members = _client.from('account_members');
    for (final r in rows) {
      final id = r['id']!;
      await _guard(() async {
        if (r['status'] == MemberStatus.pending.name) {
          await members.upsert(r, ignoreDuplicates: true).timeout(_patience);
          // Invited again after they declined.
          await members.update({'status': r['status']}).eq('id', id).eq('status', MemberStatus.declined.name).timeout(_patience);
        }
        await members.update({'role': r['role']}).eq('id', id).neq('role', r['role']!).timeout(_patience);
      });
    }
  }

  /// The next of a repeating thing to do, just as this device made it. One already in the cloud may have been finished since, and must not be replaced.
  /// History is never changed: a row whose answer was lost is in the cloud already, which refuses it as a change.
  /// The starter categories have the same ids on every device: another member may have renamed or removed one since.
  static bool _asMade(String table, Map<String, Object?> row) =>
      table == 'entry_changes' ||
      (table == 'cash_categories' || (table == 'todo_items' || table == 'todo_steps') && row['after_id'] != null) &&
          row['created_at'] == row['updated_at'];

  /// False when the cloud has no such table yet: the rows stay queued for when it does.
  Future<bool> _upload(String table, List<Map<String, Object?>> all) async {
    for (final made in [false, true]) {
      final rows = [for (final r in all) if (_asMade(table, r) == made) r];
      if (rows.isEmpty) continue;
      try {
        await _client.from(table).upsert(rows, ignoreDuplicates: made).timeout(_patience);
      } on PostgrestException catch (e) {
        if (_waitsForCloud(table, e)) return false;
        if (!_rejectCodes.contains(e.code)) rethrow;
        // One row is refused: send them one by one so the rest still go.
        for (final r in rows) {
          await _guard(() => _client.from(table).upsert(r, ignoreDuplicates: made).timeout(_patience));
        }
      }
    }
    return true;
  }

  Future<void> _guard(Future<void> Function() call) async {
    try {
      await call();
    } on PostgrestException catch (e) {
      if (!_rejectCodes.contains(e.code)) rethrow;
      rejected++;
      error = e.message;
      debugPrint('Cash Flow sync: refused by the cloud: ${e.message}');
    }
  }

  Future<Set<String>> _ownedAccounts() async => {
    for (final r in await _db.query('accounts', columns: ['id'], where: "role = 'owner'")) r['id'] as String,
  };

  Map<String, Object?>? _toCloud(String table, Map<String, Object?> row, Set<String> owned) {
    final r = Map<String, Object?>.of(row);
    switch (table) {
      case 'accounts':
        if (!owned.contains(r['id'])) return null;
        r.remove('role');
        r['is_shared'] = r['is_shared'] == 1;
      case 'account_members':
        // The cloud adds each account's owner itself.
        if (r['role'] == AccountRole.owner.name || !owned.contains(r['account_id'])) return null;
        // An invite has no user until the person accepts it.
        final user = r['user_id'] as String;
        if (user.startsWith('phone:') || user.startsWith('email:')) r['user_id'] = null;
      case 'account_types' || 'account_currencies' || 'pay_details':
        // The type, the currency and how to pay are the owner's, like the account.
        if (!owned.contains(r['account_id'])) return null;
      case 'entry_changes':
        for (final k in ['old_data', 'new_data']) {
          final v = r[k];
          if (v is String) r[k] = jsonDecode(v);
        }
    }
    return r;
  }

  /// Asks for the [named] tables and those whose changes the cloud is not reporting, or for [all]. The [older] accounts
  /// come down whole.
  Future<bool> _pull({required bool all, required Set<String> named, required Set<String> older}) async {
    var arrived = false;
    final first = await _meta(_db, 'cursor:accounts') == null;
    final tables = [
      for (final t in AppDatabase.syncedTables)
        if (t != 'account_members' && !_lacks(t) && (all || named.contains(t) || !_live.contains(t))) t,
    ];
    for (final some in _inParts(tables)) {
      final since = [for (final t in some) await _since(t)];
      final pages = await Future.wait([for (final (i, t) in some.indexed) _page(t, since[i], _nilId)]);
      for (final (i, t) in some.indexed) {
        arrived = await _takeTable(t, since[i], pages[i], first: first) || arrived;
      }
    }
    // Last: whatever was passed over above belongs to an account that shows here.
    var (visible, changed) = await _pullMembers();
    arrived = arrived || changed;
    final rows = await _db.query('accounts', columns: ['id', 'role']);
    final here = {for (final r in rows) r['id'] as String};
    // Accounts not finished the last time. Not known on a device from before 2026-12-30: it may lack what was written
    // in an account before it was shared, so those come down whole once more.
    final marked = await _meta(_db, 'getting');
    final unfinished = marked == null && !first
        ? {for (final r in rows) if (r['role'] != AccountRole.owner.name) r['id'] as String}
        : {...?marked?.split(',')};
    // Accounts shared with this user since the last time come down whole.
    final missing = {...visible.difference(here), ...unfinished.intersection(visible), if (!first) ...older.intersection(visible)};
    if (missing.isNotEmpty) {
      await _setMeta(_db, 'getting', missing.join(','));
      await _pullAccounts(missing);
      (visible, _) = await _pullMembers();
      arrived = true;
    }
    if (missing.isNotEmpty || marked == null) await _setMeta(_db, 'getting', '');
    await _db.transaction((txn) => _applying(txn, () async => arrived = await _fixRoles(txn) || arrived));
    arrived = await _dropLost(visible) || arrived;
    return arrived;
  }

  Iterable<List<T>> _inParts<T>(List<T> all) sync* {
    final size = _atOnce;
    for (var i = 0; i < all.length; i += size) {
      yield all.sublist(i, min(i + size, all.length));
    }
  }

  Future<void> _pullAccounts(Set<String> ids) async {
    final list = ids.toList();
    Future<List<Map<String, dynamic>>> page(String table, String after) async {
      try {
        return await _client
            .from(table)
            .select()
            .inFilter(table == 'accounts' ? 'id' : 'account_id', list)
            .gt('id', after)
            .order('id', ascending: true)
            .limit(_pageSize)
            .timeout(_patience);
      } on PostgrestException catch (e) {
        if (_waitsForCloud(table, e)) return const [];
        rethrow;
      }
    }

    final tables = [for (final t in AppDatabase.syncedTables) if (t != 'account_members' && !_lacks(t)) t];
    for (final some in _inParts(tables)) {
      final firsts = await Future.wait([for (final t in some) page(t, _nilId)]);
      for (final (i, table) in some.indexed) {
        final columns = await _columns(table);
        var rows = firsts[i];
        while (rows.isNotEmpty) {
          final waiting = await _waiting(table);
          await _db.transaction((txn) => _applying(txn, () async {
            for (final r in rows) {
              if (!waiting.contains(r['id'])) await _write(txn, table, _toLocal(table, r, columns));
            }
          }));
          if (rows.length < _pageSize) break;
          rows = await page(table, rows.last['id'] as String);
        }
      }
    }
  }

  /// Accounts this user can no longer see (removed, or left) leave this device too.
  Future<bool> _dropLost(Set<String> visible) async {
    final lost = [
      for (final r in await _db.query('accounts', columns: ['id'], where: "role != 'owner'"))
        if (!visible.contains(r['id'])) r['id'] as String,
    ];
    if (lost.isEmpty) return false;
    await Backups.instance.leaveOut({...lost});
    final marks = _marks(lost.length);
    await _db.transaction((txn) => _applying(txn, () async {
      for (final t in AppDatabase.syncedTables.reversed) {
        if (t == 'accounts') continue;
        await txn.delete(t, where: 'account_id IN ($marks)', whereArgs: lost);
      }
      await txn.delete('accounts', where: 'id IN ($marks)', whereArgs: lost);
    }));
    return true;
  }

  /// A row stamped just before the last download may be committed just after it; looking back a little catches it.
  Future<String?> _since(String table) async {
    final since = await _meta(_db, 'cursor:$table');
    return since == null ? null : DateTime.parse(since).toUtc().subtract(const Duration(seconds: 5)).toIso8601String();
  }

  /// Null when the cloud has no such table yet.
  Future<List<Map<String, dynamic>>?> _page(String table, String? afterTime, String afterId) async {
    var query = _client.from(table).select();
    if (afterTime != null) {
      query = query.or('updated_at.gt."$afterTime",and(updated_at.eq."$afterTime",id.gt.$afterId)');
    }
    try {
      return await query.order('updated_at', ascending: true).order('id', ascending: true).limit(_pageSize).timeout(_patience);
    } on PostgrestException catch (e) {
      if (_waitsForCloud(table, e)) return null;
      rethrow;
    }
  }

  Future<bool> _takeTable(String table, String? since, List<Map<String, dynamic>>? page, {required bool first}) async {
    if (page != null && !AppDatabase.baseTables.contains(table)) _listenTo(table);
    final columns = await _columns(table);
    var arrived = false;
    var rows = page;

    while (rows != null && rows.isNotEmpty) {
      final waiting = await _waiting(table);
      late String afterTime;
      final last = rows.last;
      await _db.transaction((txn) async {
        await _applying(txn, () async {
          // An account not on this device yet comes down whole (see _pullAccounts), so it and its rows are passed over here.
          final here = {for (final r in await txn.query('accounts', columns: ['id'])) r['id'] as String};
          for (final r in rows!) {
            // A newer change on this device wins; it uploads next and comes back down afterwards.
            if (waiting.contains(r['id'])) continue;
            if (table == 'accounts' ? !first && !here.contains(r['id']) : !here.contains(r['account_id'])) continue;
            // History already here is not news.
            final isNew = table == 'entry_changes' &&
                (await txn.query(table, columns: ['id'], where: 'id = ?', whereArgs: [r['id']])).isEmpty;
            if (await _write(txn, table, _toLocal(table, r, columns))) {
              arrived = true;
              if (isNew && since != null && r['changed_by'] != _uid) _news.add(r);
            }
          }
        });
        afterTime = _utc(last['updated_at'] as String);
        await _setMeta(txn, 'cursor:$table', afterTime);
      });
      if (rows.length < _pageSize) break;
      rows = await _page(table, afterTime, last['id'] as String);
    }
    return arrived;
  }

  /// All members come down each time, so people removed from an account disappear here too.
  Future<(Set<String> visible, bool changed)> _pullMembers() async {
    var changed = false;
    final rows = await _client.from('account_members').select().timeout(_patience);
    final columns = await _columns('account_members');
    final waiting = await _waiting('account_members');
    final ids = {for (final r in rows) r['id'] as String};
    final accounts = {for (final r in rows) r['account_id'] as String};

    await _db.transaction((txn) async {
      await _applying(txn, () async {
        final known = {for (final r in await txn.query('accounts', columns: ['id'])) r['id'] as String};
        for (final r in rows) {
          if (waiting.contains(r['id']) || !known.contains(r['account_id'])) continue;
          final row = _toLocal('account_members', r, columns);
          // The cloud's copy of a person replaces the one made here.
          await txn.delete(
            'account_members',
            where: 'account_id = ? AND user_id = ? AND id != ?',
            whereArgs: [row['account_id'], row['user_id'], row['id']],
          );
          changed = await _write(txn, 'account_members', row) || changed;
        }
        for (final local in await txn.query('account_members', columns: ['id', 'account_id'])) {
          final id = local['id'] as String;
          if (accounts.contains(local['account_id']) && !ids.contains(id) && !waiting.contains(id)) {
            await txn.delete('account_members', where: 'id = ?', whereArgs: [id]);
            changed = true;
          }
        }
      });
    });
    return (accounts, changed);
  }

  /// Each account's role here is this user's role in it.
  /// True when a role changed: it may be all that a sync brings, and the screens must hear of it.
  Future<bool> _fixRoles(Transaction txn) async {
    const role = '''COALESCE(
         (SELECT m.role FROM account_members m
          WHERE m.account_id = accounts.id AND m.user_id = ? AND m.status = 'active'),
         CASE WHEN owner_id = ? THEN 'owner' ELSE 'viewer' END)''';
    return await txn.rawUpdate('UPDATE accounts SET role = $role WHERE role IS NOT $role', [_uid, _uid, _uid, _uid]) > 0;
  }

  Map<String, Object?> _toLocal(String table, Map<String, dynamic> row, Set<String> columns) {
    final r = <String, Object?>{};
    for (final MapEntry(:key, :value) in row.entries) {
      if (!columns.contains(key) || key == 'role' && table == 'accounts') continue;
      r[key] = switch (value) {
        bool b => b ? 1 : 0,
        Map<String, dynamic> m => jsonEncode(m),
        String s when key.endsWith('_at') => toIso(DateTime.parse(s)),
        _ => value,
      };
    }
    if (table == 'account_members' && r['user_id'] == null) {
      final phone = r['phone'] as String? ?? '';
      r['user_id'] = phone.isNotEmpty ? 'phone:$phone' : 'email:${(r['email'] as String? ?? '').toLowerCase()}';
    }
    return r;
  }

  /// Not INSERT OR REPLACE: that deletes first, and deleting an account cascades to its entries.
  Future<bool> _write(Transaction txn, String table, Map<String, Object?> row) async {
    final existing = await txn.query(table, where: 'id = ?', whereArgs: [row['id']]);
    if (existing.isEmpty) {
      await txn.insert(table, row);
      return true;
    }
    final old = existing.first;
    if (row.entries.every((e) => old[e.key] == e.value)) return false;
    await txn.update(table, row, where: 'id = ?', whereArgs: [row['id']]);
    return true;
  }

  Future<void> _refreshInvitations() async {
    final rows = await _client.rpc('my_invitations').timeout(_patience) as List;
    final list = [for (final r in rows) Invitation._(r as Map<String, dynamic>)];
    if (list.length != invitations.length ||
        list.indexed.any((e) => e.$2.memberId != invitations[e.$1].memberId || e.$2.role != invitations[e.$1].role)) {
      invitations = list;
      notifyListeners();
    }
  }

  Future<String> acceptInvitation(Invitation i) async {
    final id = await _client.rpc('accept_invitation', params: {'p_member': i.memberId}) as String;
    invitations = [for (final x in invitations) if (x.memberId != i.memberId) x];
    notifyListeners();
    await sync();
    return id;
  }

  Future<void> declineInvitation(Invitation i) async {
    await _client.rpc('decline_invitation', params: {'p_member': i.memberId});
    invitations = [for (final x in invitations) if (x.memberId != i.memberId) x];
    notifyListeners();
  }

  /// A code lasts a day. Needs the internet; the account uploads first.
  Future<InviteCode> createInviteCode(String accountId, AccountRole role) async {
    await sync();
    final row = await _client
        .from('account_invites')
        .insert({'account_id': accountId, 'role': role.name})
        .select('id, expires_at')
        .single();
    return InviteCode(row['id'] as String, DateTime.parse(row['expires_at'] as String).toLocal());
  }

  Future<void> stopInviteCode(String code) => _client
      .from('account_invites')
      .update({'stopped_at': DateTime.now().toUtc().toIso8601String()})
      .eq('id', code);

  Future<CodeDetails?> codeDetails(String code) async {
    final rows = await _client.rpc('invite_code_details', params: {'p_code': code}) as List;
    return rows.isEmpty ? null : CodeDetails._(rows.first as Map<String, dynamic>);
  }

  Future<String> joinWithCode(String code) async {
    final id = await _client.rpc('join_with_code', params: {'p_code': code}) as String;
    await sync();
    return id;
  }

  int get unread => settings.unreadChanges.length + invitations.length;

  bool isUnread(String changeId) => settings.unreadChanges.contains(changeId);

  Future<void> markRead(String changeId) async {
    final ids = settings.unreadChanges;
    if (!ids.remove(changeId)) return;
    await settings.setUnreadChanges(ids);
    notifyListeners();
  }

  Future<void> markAllRead() async {
    await settings.setUnreadChanges({});
    notifyListeners();
  }

  Future<void> _remember() async {
    if (_news.isEmpty) return;
    await settings.setUnreadChanges({...settings.unreadChanges, for (final n in _news) n['id'] as String});
  }

  /// A failure only costs the push: the change is in.
  Future<void> _pushToOthers(List<String> changeIds) async {
    if (changeIds.isEmpty) return;
    final shared = await _db.rawQuery(
      '''SELECT c.id FROM entry_changes c
         WHERE c.id IN (${_marks(changeIds.length)})
           AND EXISTS (SELECT 1 FROM account_members m
                       WHERE m.account_id = c.account_id AND m.role != 'owner' AND m.status = 'active')''',
      changeIds,
    );
    if (shared.isEmpty) return;
    try {
      await _client.functions.invoke('notify-changes', body: {
        'change_ids': [for (final r in shared) r['id']],
      }).timeout(_pushPatience);
    } catch (e) {
      debugPrint('Cash Flow: could not ask for pushes: $e');
    }
  }

  /// Not deployed, it only costs the push: Send a reminder still works.
  Future<bool> _tellOthers(Iterable<String> accounts) async {
    if (!settings.tellOthers || _lacks('debt_entries')) return false;
    final ids = accounts.toSet().toList();
    if (ids.isEmpty) return true;
    final withEmail = await _db.rawQuery(
      '''SELECT DISTINCT account_id FROM people
         WHERE deleted_at IS NULL AND email != '' AND account_id IN (${_marks(ids.length)})''',
      ids,
    );
    if (withEmail.isEmpty) return true;
    try {
      await _client.functions.invoke('notify-debts', body: {
        'account_ids': [for (final r in withEmail) r['account_id']],
        'today': dayCode(DateTime.now()),
      }).timeout(_pushPatience);
    } catch (e) {
      debugPrint('Cash Flow: could not ask for debt pushes: $e');
    }
    return true;
  }

  Future<void> _tellOthersDaily() async {
    final today = dayCode(DateTime.now());
    if (await _meta(_db, 'debts_told') == today) return;
    final debts = [
      for (final a in ledger.accounts)
        if (a.type == AccountType.debt && a.canEdit) a.id,
    ];
    if (await _tellOthers(debts)) await _setMeta(_db, 'debts_told', today);
  }

  /// On a phone with Firebase, the server's push already said it.
  Future<void> _announce() async {
    if (_news.isEmpty) return;
    final news = [..._news];
    _news.clear();
    if (!settings.notifyChanges || _pushes.active) return;
    final names = {for (final a in ledger.accounts) a.id: a.name};
    final byAccount = <String, List<Map<String, dynamic>>>{};
    for (final n in news) {
      (byAccount[n['account_id'] as String] ??= []).add(n);
    }
    String who(Map<String, dynamic> n) {
      final name = (n['changed_by_name'] as String? ?? '').trim();
      return name.isEmpty ? texts.someone : personName(name);
    }

    for (final MapEntry(key: id, value: list) in byAccount.entries) {
      final account = names[id] ?? texts.sharedAccount;
      if (list.length == 1) {
        final n = list.single;
        final data = (n['new_data'] ?? n['old_data']) as Map<String, dynamic>? ?? const {};
        final did = switch (n['action']) {
          'created' => ChangeAction.created,
          'updated' => ChangeAction.updated,
          _ => ChangeAction.deleted,
        };
        final said = did.told(
          who(n),
          isIn: data['type'] == 'in',
          amount: data['amount'] is num ? Fmt.money(data['amount'] as num, symbol: ledger.symbolOf(id)) : '',
          note: (data['note'] as String? ?? '').trim(),
        );
        await Notifier.show(account, said);
      } else {
        final people = {for (final n in list) who(n)}.join(texts.comma);
        await Notifier.show(account, texts.changesMany(people, list.length));
      }
    }
  }

  /// Runs [work] with the outbox triggers off, for rows from the cloud.
  static Future<void> _applying(Transaction txn, Future<void> Function() work) async {
    await _setMeta(txn, 'applying', '1');
    await work();
    await txn.delete('sync_meta', where: 'key = ?', whereArgs: ['applying']);
  }

  Future<void> _wipeLocal() => Backups.instance.forget(settings, () async {
    await _db.transaction((txn) async {
      await _applying(txn, () async {
        for (final t in AppDatabase.syncedTables.reversed) {
          await txn.delete(t);
        }
      });
      await txn.delete('sync_outbox');
      await txn.delete('sync_meta');
    });
  });

  /// Rows waiting for a table the cloud lacks are not counted: they are not late. Nor are those of Project, which the
  /// app no longer syncs.
  Future<void> _countPending() async {
    final going = [for (final t in AppDatabase.syncedTables) if (!_lacks(t)) "'$t'"];
    final n = await _count('SELECT COUNT(*) FROM sync_outbox WHERE tbl IN (${going.join(', ')})');
    if (n != pending) {
      pending = n;
      notifyListeners();
    }
  }

  Future<int> _count(String sql) async {
    final rows = await _db.rawQuery(sql);
    return (rows.first.values.first as num? ?? 0).toInt();
  }

  Future<Set<String>> _waiting(String table) async => {
    for (final r in await _db.query('sync_outbox', columns: ['row_id'], where: 'tbl = ?', whereArgs: [table]))
      r['row_id'] as String,
  };

  final _columnCache = <String, Set<String>>{};
  Future<Set<String>> _columns(String table) async => _columnCache[table] ??= {
    for (final r in await _db.rawQuery('PRAGMA table_info($table)')) r['name'] as String,
  };

  static Future<String?> _meta(DatabaseExecutor ex, String key) async {
    final rows = await ex.query('sync_meta', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  static Future<void> _setMeta(DatabaseExecutor ex, String key, String value) =>
      ex.insert('sync_meta', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);

  /// Keeps the microseconds: a DateTime on the web would drop them, and the next page would repeat.
  static String _utc(String s) => s.endsWith('+00:00') ? '${s.substring(0, s.length - 6)}Z' : toIso(DateTime.parse(s));

  static String _marks(int n) => List.filled(n, '?').join(', ');
}

class Invitation {
  final String memberId;
  final String accountId;
  final String accountName;
  final AccountRole role;
  final String invitedBy;
  final DateTime invitedAt;

  Invitation._(Map<String, dynamic> r)
    : memberId = r['member_id'] as String,
      accountId = r['account_id'] as String,
      accountName = r['account_name'] as String? ?? '',
      role = AccountRole.parse(r['role'] as String?),
      invitedBy = r['invited_by_name'] as String? ?? '',
      invitedAt = DateTime.parse(r['invited_at'] as String).toLocal();
}

class InviteCode {
  final String code;
  final DateTime expiresAt;
  const InviteCode(this.code, this.expiresAt);
}

class CodeDetails {
  final String accountId;
  final String accountName;
  final AccountRole role;
  final String invitedBy;
  final bool usable;
  final bool alreadyMember;

  CodeDetails._(Map<String, dynamic> r)
    : accountId = r['account_id'] as String,
      accountName = r['account_name'] as String? ?? '',
      role = AccountRole.parse(r['role'] as String?),
      invitedBy = r['invited_by_name'] as String? ?? '',
      usable = r['usable'] as bool? ?? false,
      alreadyMember = r['already_member'] as bool? ?? false;
}
