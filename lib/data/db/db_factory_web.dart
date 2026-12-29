import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show DatabaseFactory;
// ignore: implementation_imports
import 'package:sqflite_common_ffi/src/sqflite_import.dart' show SqfliteDatabaseException;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
// ignore: implementation_imports
import 'package:sqflite_common_ffi_web/src/import.dart' show SqfliteDatabaseFactoryMixin, buildDatabaseFactory;
import 'package:web/web.dart' as web;

Future<(DatabaseFactory, String)> openFactory(String name) async => (_factory, name);

/// All tabs share one worker. Its address must never change: two workers would write over each other's books.
final _worker = databaseFactoryFfiWeb as SqfliteDatabaseFactoryMixin;
final DatabaseFactory _factory = buildDatabaseFactory(tag: 'web', invokeMethod: _ask);

void Function()? _unlock;

/// The worker keeps every tab waiting while one has a transaction open, also when that tab is gone. So a transaction
/// holds a lock, which the browser takes back from a closed tab: who waits long and gets it ends what was left behind.
Future<dynamic> _ask(String method, [Object? arguments]) async {
  final args = arguments is Map ? arguments : const <String, Object?>{};
  final begins = args['inTransaction'] == true;
  if (begins) _unlock = await _lock();
  var waiting = true;
  var over = args['inTransaction'] == false;
  final id = args['id'];
  // Inside this tab's own transaction nothing can be in the way.
  final late = id is int && args['transactionId'] == null
      ? Timer(const Duration(seconds: 1), () => unawaited(_clearTheWay(id, () => waiting, locked: begins)))
      : null;
  try {
    return await _worker.invokeMethod<dynamic>(method, arguments);
  } catch (e) {
    // SQLite may end a transaction by itself, and then no COMMIT or ROLLBACK follows.
    over = over || begins || e is SqfliteDatabaseException && e.transactionClosed;
    rethrow;
  } finally {
    waiting = false;
    late?.cancel();
    if (over) {
      _unlock?.call();
      _unlock = null;
    }
  }
}

/// Null when the browser has no locks, or another tab keeps it too long: its worker may have died. The worker still
/// lets one transaction in at a time.
Future<void Function()?> _lock() async {
  final navigator = web.window.navigator;
  if (!navigator.has('locks')) return null;
  final got = Completer<bool>();
  final done = Completer<void>();
  final stop = web.AbortController();
  final enough = Timer(_patience, () => stop.abort());
  JSPromise<JSAny?> hold(web.Lock? _) {
    enough.cancel();
    got.complete(true);
    return done.future.then<JSAny?>((_) => null).toJS;
  }

  unawaited(
    navigator.locks
        .request('cash_flow.db', web.LockOptions(signal: stop.signal), hold.toJS)
        .toDart
        .then(
          (_) {},
          onError: (Object _) {
            enough.cancel();
            if (!got.isCompleted) got.complete(false);
          },
        ),
  );
  final mine = await got.future;
  // Not as long again at every save while that tab stays open.
  _patience = Duration(milliseconds: mine ? 15000 : 200);
  return mine ? done.complete : null;
}

Duration _patience = const Duration(seconds: 15);

/// A page still open from before the locks holds none, so a transaction that changed a row lately is left alone.
Future<void> _clearTheWay(int id, bool Function() waiting, {required bool locked}) async {
  var unlock = locked ? _unlock : null;
  final borrowed = unlock == null;
  while (unlock == null && waiting()) {
    unlock = await _lock();
    if (unlock == null) await Future<void>.delayed(const Duration(seconds: 1));
  }
  if (unlock == null) return;
  // -1 is let into whatever transaction is open.
  Future<dynamic> inside(String method, String sql, [Map<String, Object?> more = const {}]) =>
      _worker.invokeMethod<dynamic>(method, {'sql': sql, 'id': id, 'transactionId': -1, ...more});
  try {
    String? before;
    while (waiting()) {
      final changes = '${await inside('query', 'SELECT total_changes()')}';
      if (!waiting()) break;
      if (changes == before) {
        try {
          await inside('execute', 'ROLLBACK', {'inTransaction': false});
        } catch (_) {
          // It ended meanwhile.
        }
      }
      before = changes;
      for (var i = 0; i < 25 && waiting(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    }
  } catch (_) {
    // The one who waits gets the worker's own error.
  } finally {
    if (borrowed) unlock();
  }
}

/// The worker answers before its files are on the device, and its own flush does not wait for a write that has begun.
/// So the book is read back from there until it is the same. False when that does not come.
Future<bool> fileSaved(String name) async {
  var looking = true;
  Future<bool> look() async {
    while (looking) {
      if (await _sameOnDevice('/$name')) return true;
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return false;
  }

  try {
    return await look().timeout(const Duration(seconds: 30), onTimeout: () => false);
  } catch (_) {
    return false;
  } finally {
    looking = false;
  }
}

/// Reads what `sqlite3` keeps in the browser (its IndexedDbFileSystem): the files, and their blocks by file and offset.
Future<bool> _sameOnDevice(String path) async {
  final db = await _result(web.window.indexedDB.open('sqflite_databases')) as web.IDBDatabase;
  try {
    final names = db.transaction('files'.toJS).objectStore('files').index('fileName');
    final [id, unfinished] = await Future.wait([
      _result(names.getKey(path.toJS)),
      _result(names.getKey('$path-journal'.toJS)),
    ]);
    if (id == null || unfinished != null) return false;
    final book = await _factory.readDatabaseBytes(path);
    // All of a transaction's requests at once: it ends by itself when it has none left.
    final stores = db.transaction(['files'.toJS, 'blocks'.toJS].toJS);
    final files = stores.objectStore('files');
    final range = web.IDBKeyRange.bound([id, 0.toJS].toJS, [id, book.length.toJS].toJS);
    final [file, journal, keys, blocks] = await Future.wait([
      _result(files.get(id)),
      _result(files.index('fileName').getKey('$path-journal'.toJS)),
      _result(stores.objectStore('blocks').getAllKeys(range)),
      _result(stores.objectStore('blocks').getAll(range)),
    ]);
    // With its journal still there, the next start would go back to the book before.
    if (journal != null || (file as _SavedFile?)?.length != book.length) return false;
    final saved = Uint8List(book.length);
    final parts = (blocks as JSArray<JSAny>).toDart;
    for (final (i, key) in (keys as JSArray<JSArray<JSNumber>>).toDart.indexed) {
      final offset = key.toDart[1].toDartInt;
      final block = parts[i];
      // Blocks from an older version of the package are Blobs.
      final bytes = block.isA<web.Blob>() ? await (block as web.Blob).arrayBuffer().toDart : block as JSArrayBuffer;
      final part = bytes.toDart.asUint8List();
      saved.setRange(offset, min(offset + part.length, saved.length), part);
    }
    return listEquals(saved, book);
  } finally {
    db.close();
  }
}

extension type _SavedFile._(JSObject _) implements JSObject {
  external int get length;
}

Future<JSAny?> _result(web.IDBRequest request) {
  final done = Completer<JSAny?>();
  request.onsuccess = ((web.Event _) => done.complete(request.result)).toJS;
  request.onerror = ((web.Event _) => done.completeError(StateError('${request.error?.message}'))).toJS;
  return done.future;
}
