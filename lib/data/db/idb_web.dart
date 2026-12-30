import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<JSAny?> idbResult(web.IDBRequest request) {
  final done = Completer<JSAny?>();
  request.onsuccess = ((web.Event _) => done.complete(request.result)).toJS;
  request.onerror = ((web.Event _) => done.completeError(StateError('${request.error?.message}'))).toJS;
  return done.future;
}

/// A write is on the device only when its whole transaction is done, not when its request is answered.
Future<void> idbDone(web.IDBTransaction transaction) {
  final done = Completer<void>();
  transaction.oncomplete = ((web.Event _) => done.complete()).toJS;
  transaction.onabort = ((web.Event _) => done.completeError(StateError('${transaction.error?.message}'))).toJS;
  return done.future;
}
