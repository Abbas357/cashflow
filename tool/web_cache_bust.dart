import 'dart:convert';
import 'dart:io';

/// Gets a new deploy of the web app ready to load fast and to replace the
/// last one: `dart tool/web_cache_bust.dart <build id>`, after
/// `flutter build web`.
///
/// **A new deploy loads on a plain refresh.** GitHub Pages lets browsers
/// keep every file for 10 minutes, and a plain refresh only re-checks the
/// page itself. So the page asks for its scripts by version
/// (`flutter_bootstrap.js?v=<id>`, `main.dart.js?v=<id>`) and the engine's
/// files live in a folder named after the engine (`canvaskit-<rev>/`): a
/// new build means new addresses, which no browser has cached.
/// `build_id.txt` lets the running app notice a newer deploy.
///
/// **The first visit downloads everything at once.** Left alone, the page
/// loads the bootstrap script, which loads the app and the engine, which
/// load the fonts, and each waits for the one before. The page now names
/// them all up front (`<link rel="preload">`).
///
/// **Later visits open from disk.** `sw.js` is stamped with this build and
/// the page registers it (see web/sw.js).
void main(List<String> args) {
  final id = args.isNotEmpty ? args.first : DateTime.now().millisecondsSinceEpoch.toRadixString(36);
  const dir = 'build/web';
  // It is written into addresses, HTML and scripts as it is.
  if (!RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(id)) {
    stderr.writeln('The build id may hold only letters, digits, dots, dashes and underscores: $id');
    exit(1);
  }

  String edit(String text, String from, String to, String file) {
    if (!text.contains(from)) {
      stderr.writeln('$file: could not find $from');
      exit(1);
    }
    return text.replaceFirst(from, to);
  }

  final boot = File('$dir/flutter_bootstrap.js');
  var js = boot.readAsStringSync();
  js = edit(js, '"mainJsPath":"main.dart.js"', '"mainJsPath":"main.dart.js?v=$id"', 'flutter_bootstrap.js');

  final engine = RegExp(r'"engineRevision":"([0-9a-f]+)"').firstMatch(js)?.group(1);
  if (engine == null) {
    stderr.writeln('flutter_bootstrap.js: no engineRevision');
    exit(1);
  }
  final canvasKit = 'canvaskit-${engine.substring(0, 12)}';
  // A local build/web keeps the folder from an earlier run; CI starts clean.
  final old = Directory('$dir/$canvasKit');
  if (old.existsSync()) old.deleteSync(recursive: true);
  Directory('$dir/canvaskit').renameSync(old.path);
  js = edit(
    js,
    '_flutter.loader.load({',
    '_flutter.loader.load({\n  config: { canvasKitBaseUrl: "$canvasKit/" },',
    'flutter_bootstrap.js',
  );
  boot.writeAsStringSync(js);

  final worker = File('$dir/sw.js');
  var sw = worker.readAsStringSync();
  sw = edit(sw, "'__BUILD_ID__'", "'$id'", 'sw.js');
  sw = edit(sw, "'__ENGINE_DIR__'", "'$canvasKit/'", 'sw.js');
  worker.writeAsStringSync(sw);

  final index = File('$dir/index.html');
  var html = index.readAsStringSync();
  html = edit(html, 'src="flutter_bootstrap.js"', 'src="flutter_bootstrap.js?v=$id"', 'index.html');
  html = edit(html, 'href="manifest.json"', 'href="manifest.json?v=$id"', 'index.html');
  html = edit(html, '<!-- FAST_START -->', fastStart(id, '$canvasKit/', fonts(dir)), 'index.html');
  index.writeAsStringSync(html);

  File('$dir/build_id.txt').writeAsStringSync(id);
  stdout.writeln('Web build $id: scripts versioned, engine files in $canvasKit/, preloads and sw.js ready');
}

/// The addresses of the fonts the engine fetches before the first frame.
List<String> fonts(String dir) {
  final manifest = jsonDecode(File('$dir/assets/FontManifest.json').readAsStringSync()) as List;
  return [
    for (final family in manifest)
      for (final font in (family as Map)['fonts'] as List)
        'assets/${Uri.encodeFull((font as Map)['asset'] as String)}',
  ];
}

/// What goes in the page's `<head>`: the downloads to start straight away,
/// and the script that registers the service worker.
String fastStart(String id, String engineDir, List<String> fonts) {
  final preloads = [
    '<link rel="preload" href="main.dart.js?v=$id" as="script">',
    '<link rel="preload" href="assets/FontManifest.json" as="fetch" crossorigin>',
    for (final font in fonts) '<link rel="preload" href="$font" as="fetch" crossorigin>',
  ].join('\n  ');
  final script = _script.replaceFirst('__BUILD_ID__', id).replaceFirst('__ENGINE_DIR__', engineDir);
  return '$preloads\n  <script>$script  </script>';
}

const _script = r'''

    (() => {
      const build = '__BUILD_ID__', engine = '__ENGINE_DIR__';

      // The engine: Chrome and its relatives take the smaller one. The
      // same test as flutter.js, so this is the file it will ask for.
      const blink = navigator.vendor === 'Google Inc.' || navigator.userAgent.includes('Edg/');
      const small = blink && typeof ImageDecoder !== 'undefined' &&
        typeof Intl.v8BreakIterator !== 'undefined' && typeof Intl.Segmenter !== 'undefined';
      const kit = engine + (small ? 'chromium/' : '');
      const start = (rel, href, as) => {
        const link = document.createElement('link');
        link.rel = rel;
        link.href = href;
        if (as) {
          link.as = as;
          link.crossOrigin = 'anonymous';
        }
        document.head.append(link);
      };
      start('modulepreload', kit + 'canvaskit.js');
      start('preload', kit + 'canvaskit.wasm', 'fetch');

      // The database, which a worker asks for once the app is running:
      // have the browser hold it by then.
      for (const file of ['sqflite_sw.js', 'sqlite3.wasm']) {
        fetch(file, { priority: 'low' }).then((r) => r.arrayBuffer()).catch(() => {});
      }

      const workers = navigator.serviceWorker;

      // "Reload" in the app, when a newer build is live. The new service
      // worker has to take over first, or the old build would load again.
      window.cashFlowReload = async () => {
        try {
          const registration = await workers?.getRegistration();
          if (registration) {
            await Promise.race([
              (async () => {
                await registration.update();
                const next = registration.installing ?? registration.waiting;
                if (!next) return;
                await new Promise((done) => {
                  const check = () => ['activated', 'redundant'].includes(next.state) && done();
                  next.addEventListener('statechange', check);
                  check();
                });
              })(),
              new Promise((done) => setTimeout(done, 8000)),
            ]);
          }
        } catch (_) {
          // Reload anyway.
        }
        location.reload();
      };

      if (!workers) return;
      // A first visit loads without a service worker. Once it is running,
      // tell it what was loaded so it keeps those files too (see sw.js).
      const firstVisit = !workers.controller;
      // After the first frame, so it does not compete with the app's code.
      window.addEventListener('flutter-first-frame', async () => {
        try {
          await workers.register('sw.js');
          if (!firstVisit) return;
          const registration = await workers.ready;
          await new Promise((done) => setTimeout(done, 3000));
          const loaded = performance.getEntriesByType('resource')
            .map((entry) => entry.name)
            .filter((name) => name.startsWith(registration.scope));
          registration.active?.postMessage({ build, seed: [...new Set(loaded)] });
        } catch (_) {
          // No service worker here (private browsing): the app works without.
        }
      }, { once: true });
    })();
''';
