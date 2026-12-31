import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/platform.dart';
import '../../data/backup/backup_file.dart';
import '../../l10n/shared_texts.dart';
import '../../services/backups.dart';
import '../../services/cloud_sync.dart';
import '../../services/restore.dart';
import '../../state/app_lock.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../navigation/profile_footer.dart';
import '../widgets/common.dart';
import '../widgets/google_button.dart';
import '../widgets/send_files.dart';
import 'restore_page.dart';
import 'send_backup.dart';

class BackupPage extends StatefulWidget {
  const BackupPage({super.key});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  final _backups = Backups.instance;
  bool _busy = false;
  List<KeptBackup> _kept = const [];

  @override
  void initState() {
    super.initState();
    _backups.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    _backups.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final kept = await _backups.list();
      if (mounted) setState(() => _kept = kept);
    } catch (e) {
      debugPrint('Cash Flow: could not list the backups: $e');
    }
  }

  Future<void> _run(String Function(String error) failed, Future<void> Function(LedgerController ledger) work) async {
    if (_busy) return;
    final ledger = context.read<LedgerController>();
    setState(() => _busy = true);
    try {
      await work(ledger);
    } catch (e) {
      if (mounted) toast(context, failed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export() => _run(texts.backupFailed, (ledger) async {
    final (bytes, at) = await newBackup(ledger);
    // On the web it goes to the browser, which never says where it went.
    if (!mounted || !await saveFiles(context, [backupFile(bytes, at)])) return;
    await ledger.settings.setBackupSaved();
    await ledger.settings.setCopyOut(at);
    if (!kIsWeb && mounted) toast(context, texts.backupSaved);
  });

  Future<void> _send([KeptBackup? kept]) => _run(texts.backupFailed, (ledger) async {
    final copy = kept == null ? null : (await _backups.read(kept), kept.at);
    if (mounted) await sendBackup(context, ledger, copy: copy);
  });

  Future<void> _import() async {
    AppLock.errand();
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (file != null && mounted) await _restore(file.xFile.readAsString);
  }

  Future<void> _restore(Future<String> Function() read) => _run(texts.restoreFailed, (ledger) async {
    final cloud = context.read<CloudSync?>();
    final restore = Restore(ledger, cloud, readBackupFile(await read()));
    if (!mounted) return;
    if (restore.refusal case final why?) {
      return showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(why.title),
          content: Text(why.message),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(texts.ok))],
        ),
      );
    }
    unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RestorePage(restore))));
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final settings = context.watch<SettingsController>();
    // Also when the sign in ran out by itself: the next one goes on with the same books.
    final signedIn = (context.watch<CloudSync?>()?.signedIn ?? false) || settings.cloudUserId != null;
    final out = settings.copyOut;

    return Scaffold(
      appBar: AppBar(title: Text(texts.backupAndRestore)),
      body: PageBody(
        maxWidth: 640,
        children: [
          if (!signedIn && settings.copyIsOld(DateTime.now())) ...[
            const _Warning(),
            const SizedBox(height: 12),
          ],
          SectionCard(
            title: texts.backupLast,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Last(
                  icon: kIsWeb ? Icons.language_rounded : (isDesktopLike ? Icons.computer_rounded : Icons.smartphone_rounded),
                  label: texts.here(deviceKind),
                  value: _kept.isEmpty ? texts.never : texts.dayAndTime(Fmt.dayAgo(_kept.first.at), Fmt.time(_kept.first.at)),
                ),
                const SizedBox(height: 10),
                _Last(
                  icon: Icons.ios_share_rounded,
                  label: texts.backupOut,
                  value: out == null ? texts.never : Fmt.dayAgo(out),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _busy ? null : _send,
                  icon: const Icon(Icons.send_rounded),
                  label: Text(texts.backupSendMyself),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: texts.onThisDevice,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  texts.backupFileText,
                  style: t.bodySmall,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _export,
                  icon: const Icon(Icons.download_rounded),
                  label: Text(texts.backupExport),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _import,
                  icon: const Icon(Icons.upload_rounded),
                  label: Text(texts.restoreFromFile),
                ),
                if (_busy) ...[
                  const SizedBox(height: 16),
                  LinearProgressIndicator(color: AppTheme.brandColor),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          _KeptCard(
            _kept,
            onSend: _busy ? null : _send,
            onRestore: _busy ? null : (b) => _restore(() async => utf8.decode(await _backups.read(b))),
          ),
          const SizedBox(height: 12),
          const _CloudCard(),
        ],
      ),
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning();

  @override
  Widget build(BuildContext context) {
    final tone = warnColor(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: tone.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: tone),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              texts.backupWarning(deviceKind),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _Last extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Last({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: '$label: ',
              children: [TextSpan(text: value, style: const TextStyle(fontWeight: FontWeight.w600))],
            ),
            style: t.bodyMedium,
          ),
        ),
      ],
    );
  }
}

/// The copies the app made by itself.
class _KeptCard extends StatelessWidget {
  final List<KeptBackup> kept;
  final void Function(KeptBackup)? onSend;
  final void Function(KeptBackup)? onRestore;

  const _KeptCard(this.kept, {required this.onSend, required this.onRestore});

  static String _size(int bytes) =>
      bytes < 1000000 ? texts.sizeKb('${(bytes / 1000).ceil()}') : texts.sizeMb((bytes / 1000000).toStringAsFixed(1));

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final hairline = context.cash.hairline;
    return SectionCard(
      title: texts.backupsAutomatic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (kept.isEmpty)
            Text(
              texts.backupsNone,
              style: t.bodyMedium,
            )
          else ...[
            for (final (i, b) in kept.indexed) ...[
              if (i > 0) Divider(height: 1, color: hairline),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(Fmt.stamp(b.at), style: t.bodyLarge),
                          const SizedBox(height: 2),
                          Text('${b.kind.label}  ·  ${_size(b.size)}', style: t.bodySmall),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: texts.send,
                      onPressed: onSend == null ? null : () => onSend!(b),
                      icon: const Icon(Icons.send_rounded, size: 20),
                    ),
                    TextButton(
                      onPressed: onRestore == null ? null : () => onRestore!(b),
                      child: Text(texts.restore),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              texts.backupsKeptHere(deviceKind),
              style: t.bodySmall,
            ),
          ],
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ...[
            const SizedBox(height: 8),
            Text(
              texts.backupAndroid,
              style: t.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _CloudCard extends StatelessWidget {
  const _CloudCard();

  @override
  Widget build(BuildContext context) {
    final cloud = context.watch<CloudSync?>();
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final on = cloud?.signedIn ?? false;

    final lines = on
        ? [
            (Icons.cloud_done_outlined, texts.cloudOnKept),
            (Icons.devices_outlined, texts.cloudOnDevices),
            (Icons.wifi_off_rounded, texts.cloudOffline),
            (Icons.history_rounded, texts.cloudHistory),
          ]
        : [
            (Icons.cloud_upload_outlined, texts.cloudOffKept),
            (Icons.devices_outlined, texts.cloudOffDevices),
            (Icons.wifi_off_rounded, texts.cloudOffline),
          ];

    return SectionCard(
      title: texts.cloudSync,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: on ? scheme.primary.withValues(alpha: 0.12) : scheme.onSurface.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          on ? texts.on : texts.off,
          style: t.labelSmall?.copyWith(color: on ? scheme.primary : scheme.onSurface.withValues(alpha: 0.7)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(line.$1, size: 20, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(line.$2, style: t.bodyMedium)),
                ],
              ),
            ),
          if (cloud != null && on) ...[
            const SizedBox(height: 4),
            Text(texts.cloudSignedIn(cloud.email ?? cloud.name, _status(cloud)), style: t.bodySmall),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: cloud.status == SyncState.syncing ? null : cloud.sync,
              icon: const Icon(Icons.sync_rounded),
              label: Text(texts.syncNow),
            ),
          ] else if (cloud != null) ...[
            const SizedBox(height: 6),
            GoogleButton(onPressed: () => signInWithGoogle(context, cloud)),
          ],
        ],
      ),
    );
  }

  static String _status(CloudSync c) => switch (c.status) {
    SyncState.syncing => texts.cloudSyncing,
    SyncState.offline => c.pending > 0 ? texts.cloudOfflineWaiting(c.pending) : texts.cloudOfflineNow,
    SyncState.failed => texts.cloudPaused,
    _ => c.pending > 0 ? texts.cloudToSend(c.pending) : texts.cloudSaved,
  };
}
