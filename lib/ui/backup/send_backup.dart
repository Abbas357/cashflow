import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../data/backup/backup_file.dart';
import '../../services/backups.dart';
import '../../state/ledger_controller.dart';
import '../widgets/common.dart';
import '../widgets/send_files.dart';

OutFile backupFile(Uint8List bytes, DateTime at) =>
    ('cash_flow_backup_${DateFormat('yyyy-MM-dd_HHmm').format(at)}.json', bytes, 'application/json');

/// Everything as it is now, or the copy given, through the share sheet.
Future<void> sendBackup(BuildContext context, LedgerController ledger, {(Uint8List, DateTime)? copy}) async {
  try {
    final (bytes, at) = copy ?? await newBackup(ledger);
    if (!context.mounted) return;
    final done = await sendFiles(context, [backupFile(bytes, at)], subject: 'Cash Flow backup');
    if (done == SentFiles.no) return;
    await ledger.settings.setCopyOut(at);
    if (done != SentFiles.saved) return;
    await ledger.settings.setBackupSaved();
    if (context.mounted) toast(context, 'Files cannot be shared from here, so it was saved. Keep it somewhere safe.');
  } catch (e) {
    if (context.mounted) toast(context, 'Backup failed: $e');
  }
}

Future<(Uint8List, DateTime)> newBackup(LedgerController ledger) async {
  final at = DateTime.now();
  return (await writeBackupFile(await ledger.repo.dump(), at, backupMaker(ledger.settings)), at);
}
