import 'package:flutter/foundation.dart';

import '../data/backup/backup_file.dart';
import '../data/db/app_database.dart';
import '../data/repositories/restore_repository.dart';
import '../state/ledger_controller.dart';
import '../state/settings_controller.dart';
import 'backups.dart';
import 'cloud_sync.dart';

/// Why nothing of a backup can be restored here.
enum RestoreRefusal {
  newer('Update Cash Flow first', 'This backup was made with a newer version of Cash Flow. Update the app, then restore it.'),
  otherAccount(
    'Another Google account',
    'This backup belongs to another Google account. Sign in with that one to restore it.\n\n'
        'If you deleted your Cash Flow account after making it, sign out, restore it, then sign in again.',
  );

  final String title;
  final String message;

  const RestoreRefusal(this.title, this.message);
}

class Restore {
  final LedgerController ledger;
  final CloudSync? cloud;
  final BackupFile file;

  const Restore(this.ledger, this.cloud, this.file);

  SettingsController get _settings => ledger.settings;
  RestoreRepository get _repo => RestoreRepository(ledger.repo);

  /// Also when the sign in ran out by itself: the books still belong to that account.
  bool get signedIn => _settings.cloudUserId != null;

  RestoreRefusal? get refusal {
    if ((file.maker.dbVersion ?? 0) > AppDatabase.version) return RestoreRefusal.newer;
    if (signedIn && file.maker.signedIn && file.maker.userId != _settings.cloudUserId) return RestoreRefusal.otherAccount;
    return null;
  }

  Future<List<AccountLook>> look() => _repo.look(file);

  /// Returns the way back.
  Future<Future<void> Function()> run(Set<String> accounts, {required bool settingsToo}) => _alone(() async {
    if (refusal != null) throw StateError(refusal!.message);
    final before = await Backups.instance.beforeRestore(ledger.repo, _settings);
    await _repo.write(file, accounts);
    // It is restored from here on: whatever fails now must not take the way back away.
    try {
      await _show(file, settingsToo: settingsToo);
      // On a new phone the empty book it starts with would hide what came back.
      final back = ledger.accounts.where((a) => accounts.contains(a.id)).firstOrNull;
      if (back != null && await ledger.repo.isEmpty(ledger.current!.id)) await ledger.selectAccount(back);
    } catch (e) {
      debugPrint('Cash Flow: restored, but not shown: $e');
    }
    return () => _alone(() async {
      await _repo.write(before, accounts, undoes: file);
      await _show(before, settingsToo: settingsToo);
    });
  });

  Future<T> _alone<T>(Future<T> Function() work) => cloud?.hold(work) ?? work();

  Future<void> _show(BackupFile from, {required bool settingsToo}) async {
    if (from.maker.settings case final saved? when settingsToo) await _settings.takeFromBackup(saved);
    await ledger.reload();
  }
}

/// Android's own backup may have brought the books of another install: whose are they? Called at start, before they are read.
Future<void> claimBooks(LedgerController ledger) async {
  final settings = ledger.settings;
  if (settings.cloudUserId != null) return;
  final tied = await RestoreRepository(ledger.repo).claim();
  // As when a sign in ran out: the same person goes on with these books, and for another one they are removed.
  if (tied != null) await settings.setCloudUser(tied);
}
