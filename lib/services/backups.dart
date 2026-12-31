import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show Database, SqfliteDatabaseExecutorExt;

import '../data/backup/backup_file.dart';
import '../data/backup/backup_saver.dart';
import '../data/backup/backup_saver_io.dart' if (dart.library.js_interop) '../data/backup/backup_saver_web.dart';
import '../data/db/app_database.dart';
import '../data/models/models.dart';
import '../data/repositories/ledger_repository.dart';
import '../l10n/shared_texts.dart';
import '../state/ledger_controller.dart';
import '../state/settings_controller.dart';

enum BackupKind {
  daily(7),
  update(3),
  restore(3);

  /// How many of the newest stay (decision 48).
  final int keep;

  const BackupKind(this.keep);

  String get label => switch (this) {
    daily => texts.backupDaily,
    update => texts.backupBeforeUpdate,
    restore => texts.backupBeforeRestore,
  };
}

class KeptBackup {
  final String name;
  final BackupKind kind;
  final DateTime at;
  final int size;

  const KeptBackup(this.name, this.kind, this.at, this.size);

  static KeptBackup? parse(String name, int size) {
    final m = RegExp(r'^([a-z]+)_(\d+)\.json$').firstMatch(name);
    final kind = BackupKind.values.where((k) => k.name == m?[1]).firstOrNull;
    return kind == null ? null : KeptBackup(name, kind, DateTime.fromMillisecondsSinceEpoch(int.parse(m![2]!)), size);
  }
}

/// What a backup file says about where it comes from.
BackupMaker backupMaker(SettingsController? settings, {int dbVersion = AppDatabase.version}) => BackupMaker(
  dbVersion: dbVersion,
  userId: settings?.userId,
  signedIn: settings?.cloudUserId != null,
  settings: settings?.forBackup,
);

/// The backups the app makes by itself. They go where the books go: whatever erases the books does it through [forget].
class Backups extends ChangeNotifier {
  static Backups instance = Backups(deviceSaver());

  final BackupSaver _saver;
  SettingsController? _settings;

  Backups(this._saver);

  Future<void> _last = Future.value();

  /// One thing at a time, so that no copy of erased books is written after they are gone.
  Future<T> _inTurn<T>(Future<T> Function() work) {
    final result = _last.then((_) => work());
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Newest first. None may be seen while a removal is still due.
  Future<List<KeptBackup>> list() async {
    if (_settings?.backupsLeft ?? false) await _removeAll();
    return [
      for (final MapEntry(key: name, value: size) in (await _saver.files()).entries) ?KeptBackup.parse(name, size),
    ]..sort((a, b) => b.at.compareTo(a.at));
  }

  Future<void> _removeAll() async {
    await _saver.deleteAll();
    await _settings?.setBackupsLeft(false);
  }

  Future<Uint8List> read(KeptBackup backup) => _saver.read(backup.name);

  Future<void> _keepBooks(BackupKind kind, LedgerRepository repo, BackupFile books) async {
    final data = books.data;
    final name = await _keep(kind, books);
    // Another browser tab may have erased the books meanwhile. A copy written before that is removed by its [forget].
    final live = {for (final a in await repo.accounts()) a.id};
    if (data['accounts']!.every((a) => a['deleted_at'] != null || live.contains(a['id']))) return;
    await _saver.delete(name);
    notifyListeners();
    throw StateError('An account was deleted while its backup was written');
  }

  Future<String> _keep(BackupKind kind, BackupFile books) async {
    final name = '${kind.name}_${books.at.millisecondsSinceEpoch}.json';
    await _saver.write(name, await writeBackupFile(books.data, books.at, books.maker));
    final same = [for (final b in await list()) if (b.kind == kind) b];
    for (final old in same.skip(kind.keep)) {
      await _saver.delete(old.name);
    }
    notifyListeners();
    return name;
  }

  /// At most one a day, and none while the books stay as they were.
  Future<bool> daily(LedgerRepository repo, SettingsController settings, {DateTime? now}) => _inTurn(() async {
    final at = now ?? DateTime.now();
    final kept = [for (final b in await list()) if (b.kind == BackupKind.daily) b];
    if (kept.any((b) => dayCode(b.at) == dayCode(at))) return false;
    // Read before the books: what is written meanwhile makes the next one due.
    final mark = await repo.mark();
    if (kept.isNotEmpty && mark == settings.backupMark || await _blank(repo)) return false;
    await _keepBooks(BackupKind.daily, repo, BackupFile(at, backupMaker(settings), await repo.dump()));
    await settings.setBackupMark(mark);
    return true;
  });

  /// Called inside the upgrade, with the tables as the older version left them. Whatever goes wrong, the app starts.
  Future<void> beforeUpdate(Database old) => _inTurn(() async {
    try {
      final tables = [
        for (final r in await old.rawQuery(
          '''SELECT name FROM sqlite_master WHERE type = 'table'
             AND name NOT LIKE 'sqlite_%' AND name NOT LIKE 'sync_%' AND name != 'android_metadata' ''',
        ))
          r['name'] as String,
      ];
      final settings = SettingsController(await SharedPreferences.getInstance());
      final maker = backupMaker(settings, dbVersion: await old.getVersion());
      await _keep(BackupKind.update, BackupFile(DateTime.now(), maker, await readTables(old, tables)));
    } catch (e) {
      debugPrint('Cash Flow: no backup before the update: $e');
    }
  });

  /// Everything as it is before a restore. Throws when it cannot be kept, and then nothing may be restored.
  Future<BackupFile> beforeRestore(LedgerRepository repo, [SettingsController? settings]) => _inTurn(() async {
    final books = BackupFile(DateTime.now(), backupMaker(settings), await repo.dump());
    if (!await _blank(repo)) await _keepBooks(BackupKind.restore, repo, books);
    return books;
  });

  /// Before the books, so that an app stopped in between never leaves copies of books that are gone, and once more after
  /// them, for one that another browser tab was writing.
  Future<void> forget(SettingsController settings, Future<void> Function() eraseBooks) => _inTurn(() async {
    _settings = settings;
    Future<void> remove() async {
      await settings.setBackupsLeft(true);
      try {
        await _removeAll();
      } catch (e) {
        debugPrint('Cash Flow: the backups are still to be removed: $e');
      }
    }

    await remove();
    await settings.forgetBackups();
    await eraseBooks();
    await remove();
    notifyListeners();
  });

  /// Someone who lost a shared account keeps no copy of it. One that was their own when the backup was made stays: a
  /// backup is then the last place that has it.
  Future<void> leaveOut(Set<String> accounts) => _inTurn(() async {
    try {
      for (final b in await list()) {
        final text = utf8.decode(await read(b));
        if (!accounts.any(text.contains)) continue;
        final books = readBackupFile(text);
        final data = books.data;
        final gone = {
          for (final a in data['accounts'] ?? const [])
            if (accounts.contains(a['id']) && a['role'] != AccountRole.owner.name) a['id'],
        };
        if (gone.isEmpty) continue;
        for (final MapEntry(key: table, value: rows) in data.entries) {
          rows.removeWhere((r) => gone.contains(r[table == 'accounts' ? 'id' : 'account_id']));
        }
        await _saver.write(b.name, await writeBackupFile(data, books.at, books.maker));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Cash Flow: a lost account is still in the backups: $e');
    }
  });

  static Future<bool> _blank(LedgerRepository repo) async {
    for (final a in await repo.accounts()) {
      if (!await repo.isEmpty(a.id)) return false;
    }
    return true;
  }

  /// Looks at each opening, a phone's return to an app still in memory included, once the screen is at rest.
  void start(LedgerController ledger, SettingsController settings) {
    _settings = settings;
    Timer? wait;
    void soon() {
      wait?.cancel();
      wait = Timer(const Duration(seconds: 3), () async {
        try {
          await daily(ledger.repo, settings);
        } catch (e) {
          debugPrint('Cash Flow: no backup today: $e');
        }
      });
    }

    AppLifecycleListener(onResume: soon);
    soon();
    if (kIsWeb && !settings.storageAsked) _askOnceWritten(ledger, settings);
  }

  void _askOnceWritten(LedgerController ledger, SettingsController settings) {
    var looking = false;
    Future<void> look() async {
      if (looking || ledger.writes == 0) return;
      looking = true;
      try {
        if (await _blank(ledger.repo)) return;
        ledger.removeListener(look);
        await settings.setStorageAsked();
        await askToKeepStorage();
      } catch (e) {
        debugPrint('Cash Flow: could not ask to keep the storage: $e');
      } finally {
        looking = false;
      }
    }

    ledger.addListener(look);
  }
}
