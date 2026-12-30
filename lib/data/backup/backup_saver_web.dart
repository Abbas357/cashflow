import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import '../db/idb_web.dart';
import 'backup_saver.dart';

BackupSaver deviceSaver() => const _BrowserSaver();

/// Asks the browser not to clear the site's storage when it runs short of room.
Future<void> askToKeepStorage() async {
  final navigator = web.window.navigator;
  if (navigator.has('storage')) await navigator.storage.persist().toDart;
}

/// The sizes are kept apart, so that a list of the backups does not read them all.
class _BrowserSaver implements BackupSaver {
  const _BrowserSaver();

  static const _files = 'files';
  static const _sizes = 'sizes';
  static final _both = [_files.toJS, _sizes.toJS].toJS;

  /// With an end to the wait: Delete all data and the start of the app stand behind it.
  static Future<T> _with<T>(Future<T> Function(web.IDBDatabase db) work) =>
      _open(work).timeout(const Duration(seconds: 20));

  static Future<T> _open<T>(Future<T> Function(web.IDBDatabase db) work) async {
    final open = web.window.indexedDB.open('cash_flow_backups', 1);
    open.onupgradeneeded = ((web.Event _) {
      final db = open.result as web.IDBDatabase;
      for (final name in [_files, _sizes]) {
        db.createObjectStore(name);
      }
    }).toJS;
    final db = await idbResult(open) as web.IDBDatabase;
    try {
      return await work(db);
    } finally {
      db.close();
    }
  }

  static Future<void> _change(void Function(web.IDBObjectStore files, web.IDBObjectStore sizes) work) => _with((db) async {
    final transaction = db.transaction(_both, 'readwrite');
    work(transaction.objectStore(_files), transaction.objectStore(_sizes));
    await idbDone(transaction);
  });

  @override
  Future<Map<String, int>> files() => _with((db) async {
    final sizes = db.transaction(_sizes.toJS).objectStore(_sizes);
    final [names, values] = await Future.wait([idbResult(sizes.getAllKeys()), idbResult(sizes.getAll())]);
    final all = (values as JSArray<JSNumber>).toDart;
    return {for (final (i, name) in (names as JSArray<JSString>).toDart.indexed) name.toDart: all[i].toDartInt};
  });

  @override
  Future<void> write(String name, Uint8List bytes) => _change((files, sizes) {
    files.put(bytes.toJS, name.toJS);
    sizes.put(bytes.length.toJS, name.toJS);
  });

  @override
  Future<Uint8List> read(String name) => _with((db) async {
    final bytes = await idbResult(db.transaction(_files.toJS).objectStore(_files).get(name.toJS));
    if (bytes == null) throw StateError('This backup is no longer here');
    return (bytes as JSUint8Array).toDart;
  });

  @override
  Future<void> delete(String name) => _change((files, sizes) {
    files.delete(name.toJS);
    sizes.delete(name.toJS);
  });

  @override
  Future<void> deleteAll() => _change((files, sizes) {
    files.clear();
    sizes.clear();
  });
}
