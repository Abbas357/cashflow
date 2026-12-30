import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'backup_saver.dart';

BackupSaver deviceSaver() => _DeviceSaver(
  () async => Directory(p.join((await getApplicationSupportDirectory()).path, 'backups')),
);

class _DeviceSaver extends FolderSaver {
  const _DeviceSaver(super._folder);

  @override
  Future<void> deleteAll() async {
    await super.deleteAll();
    // A phone app has a temporary folder of its own; elsewhere it is everyone's.
    if (!Platform.isAndroid && !Platform.isIOS) return;
    try {
      await deletePassedOn(await getTemporaryDirectory());
    } catch (e) {
      debugPrint('Cash Flow: could not clear the files that were passed on: $e');
    }
  }
}

/// The share sheet and the file picker each leave a copy of the file they passed on.
Future<void> deletePassedOn(Directory temporary) async {
  await for (final f in temporary.list(recursive: true, followLinks: false)) {
    if (f is File && RegExp(r'^cash_flow_backup.*\.json$').hasMatch(p.basename(f.path))) await f.delete();
  }
}

/// Only a browser clears what a site keeps by itself.
Future<void> askToKeepStorage() async {}

class FolderSaver implements BackupSaver {
  final Future<Directory> Function() _folder;

  const FolderSaver(this._folder);

  @override
  Future<Map<String, int>> files() async {
    final dir = await _folder();
    if (!await dir.exists()) return const {};
    return {
      await for (final f in dir.list())
        if (f is File) p.basename(f.path): await f.length(),
    };
  }

  /// Under another name until it is complete: the phone may stop the app in the middle.
  @override
  Future<void> write(String name, Uint8List bytes) async {
    final dir = await _folder();
    await dir.create(recursive: true);
    final half = File(p.join(dir.path, 'writing.tmp'));
    try {
      await half.writeAsBytes(bytes, flush: true);
      await half.rename(p.join(dir.path, name));
    } catch (_) {
      // On a full phone it would hold the last of the room, which an upgrade needs.
      if (await half.exists()) await half.delete();
      rethrow;
    }
  }

  @override
  Future<Uint8List> read(String name) async => File(p.join((await _folder()).path, name)).readAsBytes();

  @override
  Future<void> delete(String name) async => File(p.join((await _folder()).path, name)).delete();

  @override
  Future<void> deleteAll() async {
    final dir = await _folder();
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}
