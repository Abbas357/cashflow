import 'dart:js_interop';

@JS('document.baseURI')
external String get _baseUri;

String pageBase() => _baseUri;

@JS('location.reload')
external void _reload();

/// A plain reload would open the old build again from the files kept on the device; this lets the new service worker take over first.
@JS('cashFlowReload')
external JSFunction? get _reloadIntoNewBuild;

void reloadPage() {
  final viaWorker = _reloadIntoNewBuild;
  if (viaWorker == null) return _reload();
  viaWorker.callAsFunction();
}
