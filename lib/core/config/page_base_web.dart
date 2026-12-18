import 'dart:js_interop';

@JS('document.baseURI')
external String get _baseUri;

/// The address the web app is served from, from the page's `<base href>`:
/// `https://example.github.io/cashflow/` when hosted in a sub-folder.
String pageBase() => _baseUri;

@JS('location.reload')
external void _reload();

/// Set by the deployed page (tool/web_cache_bust.dart): lets the new
/// build's service worker take over, then reloads. A plain reload before
/// that would open the old build again from the files kept on the device.
@JS('cashFlowReload')
external JSFunction? get _reloadIntoNewBuild;

/// Loads the page again, picking up a newly published build.
void reloadPage() {
  final viaWorker = _reloadIntoNewBuild;
  if (viaWorker == null) return _reload();
  viaWorker.callAsFunction();
}
