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

@JS('performance.mark')
external void _mark(String name);

/// Read by tool/measure_start.mjs, and by the page to know when to fetch the rest of the app (tool/web_cache_bust.dart).
void pageMark(String name) => _mark(name);

@JS('history.replaceState')
external void _replaceState(JSAny? state, String title, String url);

/// Takes Google's answer out of the address: it works once, and a reload would ask with it again.
void forgetAnswerInAddress() => _replaceState(null, '', Uri.base.origin + Uri.base.path);

@JS('document')
external _Page get _page;

extension type _Page(JSObject _) implements JSObject {
  external String get visibilityState;
  external _Root get documentElement;
  external void addEventListener(String type, JSFunction listener);
}

extension type _Root(JSObject _) implements JSObject {
  external _Style get style;
}

extension type _Style(JSObject _) implements JSObject {
  external set opacity(String value);
}

@JS('setTimeout')
external void _later(JSFunction what, int milliseconds);

bool _hideWhileAway = false;
bool _listening = false;

/// A browser shows the last picture again before the app has drawn the lock over it.
void hideWhileAway(bool on) {
  _hideWhileAway = on;
  if (!on || _listening) return;
  _listening = true;
  final page = _page, style = page.documentElement.style;
  final show = (() => style.opacity = '').toJS;
  page.addEventListener(
    'visibilitychange',
    (() {
      if (page.visibilityState != 'hidden') {
        _later(show, 150);
      } else if (_hideWhileAway) {
        // Not `visibility`: that takes the focus away from the field being typed in.
        style.opacity = '0';
      }
    }).toJS,
  );
}
