import 'dart:convert';
import 'dart:typed_data';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const backupFormat = 'cash_flow_backup';

typedef BackupData = Map<String, List<Map<String, Object?>>>;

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
/// `JsonEncoder.withIndent(' ')` would write it whole.
Future<Uint8List> writeBackupFile(BackupData data, DateTime at) async {
  const json = JsonEncoder.withIndent(' ');
  final out = BytesBuilder(copy: false);
  final text = StringBuffer();
  final busy = Stopwatch()..start();

  final head = json.convert({'format': backupFormat, 'version': 1, 'created_at': at.toUtc().toIso8601String()});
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

BackupData readBackupFile(String text) {
  final root = jsonDecode(text);
  if (root is! Map<String, dynamic> || root['format'] != backupFormat) throw const FormatException('Not a Cash Flow backup');
  return {
    for (final MapEntry(:key, :value) in (root['data'] as Map<String, dynamic>).entries)
      key: [for (final r in value as List) (r as Map).cast<String, Object?>()],
  };
}
