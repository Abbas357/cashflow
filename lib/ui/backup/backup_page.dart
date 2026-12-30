import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/platform.dart';
import '../../data/backup/backup_file.dart';
import '../../data/db/app_database.dart';
import '../../services/backups.dart';
import '../../services/cloud_sync.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../navigation/profile_footer.dart';
import '../widgets/common.dart';
import '../widgets/google_button.dart';
import '../widgets/send_files.dart';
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

  Future<void> _run(String what, Future<void> Function(LedgerController ledger) work) async {
    if (_busy) return;
    final ledger = context.read<LedgerController>();
    setState(() => _busy = true);
    try {
      await work(ledger);
    } catch (e) {
      if (mounted) toast(context, '$what failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export() => _run('Backup', (ledger) async {
    final (bytes, at) = await newBackup(ledger);
    // On the web it goes to the browser, which never says where it went.
    if (!await saveFiles([backupFile(bytes, at)])) return;
    await ledger.settings.setBackupSaved();
    await ledger.settings.setCopyOut(at);
    if (!kIsWeb && mounted) toast(context, 'Backup saved');
  });

  Future<void> _send([KeptBackup? kept]) => _run('Backup', (ledger) async {
    final copy = kept == null ? null : (await _backups.read(kept), kept.at);
    if (mounted) await sendBackup(context, ledger, copy: copy);
  });

  Future<void> _import() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (file != null) await _restore(file.xFile.readAsString);
  }

  Future<void> _restore(Future<String> Function() read) async {
    if (!mounted) return;
    final ok = await confirm(
      context,
      title: 'Restore this backup?',
      message: 'Everything currently in the app is replaced by the backup. '
          'A copy of what is here now is kept first, under Automatic backups.',
      confirmLabel: 'Restore',
    );
    if (!ok) return;
    await _run('Restore', (ledger) async {
      final data = readBackupFile(await read());
      await _backups.beforeRestore(ledger.repo);
      await ledger.repo.restore(data);
      await ledger.reload();
      final saved = await AppDatabase.saved();
      if (!mounted) return;
      toast(context, saved ? 'Backup restored' : 'Backup restored, but not saved yet. Keep this page open for now.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final settings = context.watch<SettingsController>();
    // Also when the sign in ran out by itself: the next one goes on with the same books.
    final signedIn = (context.watch<CloudSync?>()?.signedIn ?? false) || settings.cloudUserId != null;
    final out = settings.copyOut;

    return Scaffold(
      appBar: AppBar(title: const Text('Backup and restore')),
      body: PageBody(
        maxWidth: 640,
        children: [
          if (!signedIn && settings.copyIsOld(DateTime.now())) ...[
            const _Warning(),
            const SizedBox(height: 12),
          ],
          SectionCard(
            title: 'Last backup',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Last(
                  icon: kIsWeb ? Icons.language_rounded : (isDesktopLike ? Icons.computer_rounded : Icons.smartphone_rounded),
                  label: '${onThisDevice.characters.first.toUpperCase()}${onThisDevice.substring(1)}',
                  value: _kept.isEmpty ? 'never' : '${_day(_kept.first.at)}, ${Fmt.time(_kept.first.at)}',
                ),
                const SizedBox(height: 10),
                _Last(
                  icon: Icons.ios_share_rounded,
                  label: 'Sent or saved outside the app',
                  value: out == null ? 'never' : _day(out),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _busy ? null : _send,
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Send a backup to myself'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'On this device',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Save every account, entry and change history to a single file. '
                  'Keep it on a USB drive, email it to yourself, or move it to a new phone.',
                  style: t.bodySmall,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _export,
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('Export backup'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _import,
                  icon: const Icon(Icons.upload_rounded),
                  label: const Text('Restore from file'),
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
            // Not signed in only: today's restore also overwrites the cloud, and can take an account from people it is shared with.
            onRestore: _busy || signedIn ? null : (b) => _restore(() async => utf8.decode(await _backups.read(b))),
            canRestore: !signedIn,
          ),
          const SizedBox(height: 12),
          const _CloudCard(),
        ],
      ),
    );
  }
}

String _day(DateTime d) {
  final now = DateTime.now();
  final ago = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(d.year, d.month, d.day)).inDays;
  return switch (ago) {
    0 => 'today',
    1 => 'yesterday',
    _ => d.year == now.year ? Fmt.yearDay(d) : Fmt.dayShort(d),
  };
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
              'Your books are only $onThisDevice. '
              '${kIsWeb ? 'If its data is cleared' : 'If it is lost, broken or reset'}, they are gone. '
              'Sign in with Google, or send a backup to yourself.',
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
  final bool canRestore;

  const _KeptCard(this.kept, {required this.onSend, required this.onRestore, required this.canRestore});

  static String _size(int bytes) =>
      bytes < 1000000 ? '${(bytes / 1000).ceil()} KB' : '${(bytes / 1000000).toStringAsFixed(1)} MB';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final hairline = context.cash.hairline;
    return SectionCard(
      title: 'Automatic backups',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (kept.isEmpty)
            Text(
              'None yet. The app makes one a day by itself, when you open it and something has changed.',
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
                      tooltip: 'Send',
                      onPressed: onSend == null ? null : () => onSend!(b),
                      icon: const Icon(Icons.send_rounded, size: 20),
                    ),
                    if (canRestore)
                      TextButton(
                        onPressed: onRestore == null ? null : () => onRestore!(b),
                        child: const Text('Restore'),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'These copies are $onThisDevice. They bring back a wrong restore, a bad update or a deleted account. '
              '${kIsWeb ? 'When the browser clears its data they go too: that needs a copy kept outside it.' : 'A lost, broken or reset ${isDesktopLike ? 'computer' : 'phone'} needs a copy that left it.'}',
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
            (Icons.cloud_done_outlined, 'Your books are saved online, so they are not lost if this phone is lost, broken or replaced.'),
            (Icons.devices_outlined, 'Sign in with the same Google account on another phone or the web and the same books appear.'),
            (Icons.wifi_off_rounded, 'Keeps working offline. Changes are saved here first and go online when there is internet.'),
            (Icons.history_rounded, 'Every change is kept with the value it replaced.'),
          ]
        : [
            (Icons.cloud_upload_outlined, 'Sign in with Google to save your books online, so they are not lost if this phone is lost, broken or replaced.'),
            (Icons.devices_outlined, 'Then sign in on another phone or the web and the same books appear.'),
            (Icons.wifi_off_rounded, 'Keeps working offline. Changes are saved here first and go online when there is internet.'),
          ];

    return SectionCard(
      title: 'Cloud sync',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: on ? scheme.primary.withValues(alpha: 0.12) : scheme.onSurface.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          on ? 'On' : 'Off',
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
            Text('Signed in as ${cloud.email ?? cloud.name}. ${_status(cloud)}', style: t.bodySmall),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: cloud.status == SyncState.syncing ? null : cloud.sync,
              icon: const Icon(Icons.sync_rounded),
              label: const Text('Sync now'),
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
    SyncState.syncing => 'Syncing now.',
    SyncState.offline => c.pending > 0
        ? 'Offline: ${c.pending} ${c.pending == 1 ? 'change waits' : 'changes wait'} on this device.'
        : 'Offline right now.',
    SyncState.failed => 'Sync paused; it tries again on the next change.',
    _ => c.pending > 0
        ? '${c.pending} ${c.pending == 1 ? 'change' : 'changes'} to upload.'
        : 'Everything is saved online.',
  };
}
