import 'dart:convert';
import 'dart:typed_data';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const backupFormat = 'cash_flow_backup';

typedef BackupData = Map<String, List<Map<String, Object?>>>;

/// Who made a backup, and with which app. A file from before 2026-12-30 says none of it.
class BackupMaker {
  /// The version of the local database it was read from.
  final int? dbVersion;
  final String? userId;

  /// The books were tied to a Google account, and [userId] is that account's.
  final bool signedIn;
  final Map<String, Object?>? settings;

  const BackupMaker({this.dbVersion, this.userId, this.signedIn = false, this.settings});
}

class BackupFile {
  final DateTime at;
  final BackupMaker maker;
  final BackupData data;

  const BackupFile(this.at, this.maker, this.data);
}

/// A part at a time, so that a large book does not hold up the screen.
Future<BackupData> readTables(DatabaseExecutor db, Iterable<String> tables) async {
  const page = 1000;
  final out = <String, List<Map<String, Object?>>>{};
  for (final t in tables) {
    final rows = <Map<String, Object?>>[];
    while (true) {
      final some = await db.query(t, limit: page, offset: rows.length);
      rows.addAll(some);
      if (some.length < page) break;
    }
    out[t] = rows;
  }
  return out;
}

/// The one writer of a backup file. It is written row by row with room for the screen in between, and reads as
/// `JsonEncoder.withIndent(' ')` would write it whole. `version` stays 1: the app before [BackupMaker] restores it too.
Future<Uint8List> writeBackupFile(BackupData data, DateTime at, [BackupMaker by = const BackupMaker()]) async {
  const json = JsonEncoder.withIndent(' ');
  final out = BytesBuilder(copy: false);
  final text = StringBuffer();
  final busy = Stopwatch()..start();

  final head = json.convert({
    'format': backupFormat,
    'version': 1,
    'created_at': at.toUtc().toIso8601String(),
    'db_version': ?by.dbVersion,
    if (by.userId != null) ...{'made_by': by.userId, 'signed_in': by.signedIn},
    'settings': ?by.settings,
  });
  text.write('${head.substring(0, head.length - 2)},\n "data": {');
  for (final (i, MapEntry(key: table, value: rows)) in data.entries.indexed) {
    text.write('${i == 0 ? '' : ','}\n  ${jsonEncode(table)}: [');
    for (final (j, row) in rows.indexed) {
      text.write('${j == 0 ? '' : ','}\n   ${json.convert(row).replaceAll('\n', '\n   ')}');
      if (busy.elapsedMilliseconds < 8) continue;
      out.add(utf8.encode('$text'));
      text.clear();
      await Future<void>.delayed(Duration.zero);
      busy.reset();
    }
    text.write(rows.isEmpty ? ']' : '\n  ]');
  }
  text.write(data.isEmpty ? '}\n}' : '\n }\n}');
  out.add(utf8.encode('$text'));
  return out.takeBytes();
}

BackupFile readBackupFile(String text) {
  final root = jsonDecode(text);
  if (root is! Map<String, dynamic> || root['format'] != backupFormat) throw const FormatException('Not a Cash Flow backup');
  return BackupFile(
    DateTime.parse(root['created_at'] as String).toLocal(),
    BackupMaker(
      dbVersion: root['db_version'] as int?,
      userId: root['made_by'] as String?,
      signedIn: root['signed_in'] as bool? ?? false,
      settings: root['settings'] as Map<String, dynamic>?,
    ),
    {
      for (final MapEntry(:key, :value) in (root['data'] as Map<String, dynamic>).entries)
        key: [for (final r in value as List) (r as Map).cast<String, Object?>()],
    },
  );
}
