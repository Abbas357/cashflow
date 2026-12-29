import 'dart:convert';
import 'dart:io';

/// After `flutter build web --wasm --enable-wasm-deferred-loading`: `dart tool/web_cache_bust.dart <build id>` versions the scripts, names the engine folder and the folder of parts, adds preloads and stamps sw.js.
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
  for (final (key, file) in [
    ('mainJsPath', 'main.dart.js'),
    ('mainWasmPath', 'main.dart.wasm'),
    ('jsSupportRuntimePath', 'main.dart.mjs'),
  ]) {
    js = edit(js, '"$key":"$file"', '"$key":"$file?v=$id"', 'flutter_bootstrap.js');
  }

  // The loader reads the hashes of the engine's files only; those of the app's 550 modules would be 24 KB more for every visitor.
  final hashes = RegExp(r'"wasmHashes":(\{[^{}]*\})').firstMatch(js)?.group(1);
  if (hashes == null) {
    stderr.writeln('flutter_bootstrap.js: no wasmHashes');
    exit(1);
  }
  final engineHashes = (jsonDecode(hashes) as Map)..removeWhere((file, _) => '$file'.startsWith('main.dart'));
  js = js.replaceFirst(hashes, jsonEncode(engineHashes));

  // The page tells from it which build the loader will take (see _script).
  final canRun = RegExp(r'_flutter\.supportsDart2Wasm = (.+);').firstMatch(js)?.group(1);
  if (canRun == null || !js.contains(_runningWasm)) {
    stderr.writeln('flutter_bootstrap.js: cannot tell which build will run');
    exit(1);
  }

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
    '    wasmAllowList: ',
    '    canvasKitBaseUrl: "$canvasKit/",\n    wasmAllowList: ',
    'flutter_bootstrap.js',
  );
  boot.writeAsStringSync(js);

  // The parts of the app fetched when first used keep their names from build to build. In a folder named after the build, a page of another build gets "not found" for them, never another build's file.
  final partsDir = 'parts-$id';
  for (final old in Directory(dir).listSync().whereType<Directory>()) {
    if (old.uri.pathSegments.lastWhere((s) => s.isNotEmpty).startsWith('parts-')) old.deleteSync(recursive: true);
  }
  Directory('$dir/$partsDir').createSync();
  final parts = <String>[], modules = <String>[];
  for (final file in Directory(dir).listSync().whereType<File>()) {
    final name = file.uri.pathSegments.last;
    final module = name.startsWith('main.dart_module') && name.endsWith('.wasm');
    if (!module && !name.endsWith('.part.js')) continue;
    file.renameSync('$dir/$partsDir/$name');
    (module ? modules : parts).add(name);
  }
  if (parts.isEmpty || modules.isEmpty) {
    stderr.writeln('${parts.length} JavaScript parts and ${modules.length} WebAssembly modules: build with --wasm --enable-wasm-deferred-loading');
    exit(1);
  }
  parts.sort();
  modules.sort();
  final viewer = pdfViewer(dir);
  // What the app asks for only when it is needed (a type's icon, the logo on a PDF, the italic font) is kept for offline use too. Not the licences text, which no screen shows, and not a tailor's pictures: opening a Tailor fetches them.
  final later = [
    for (final file in Directory('$dir/assets').listSync(recursive: true).whereType<File>())
      if (!file.path.endsWith('NOTICES') && !file.path.replaceAll(r'\', '/').contains('/assets/tailor/')) Uri.encodeFull(file.path.substring(dir.length + 1).replaceAll(r'\', '/')),
    ...viewer,
  ]..sort();

  // Italic is drawn in one place: the app reads it after the first screen (lib/boot.dart), so the engine must not fetch it before the first frame.
  final fontList = File('$dir/assets/FontManifest.json');
  final families = jsonDecode(fontList.readAsStringSync()) as List;
  for (final family in families) {
    ((family as Map)['fonts'] as List).removeWhere((font) => (font as Map)['asset'] == lateFont);
  }
  fontList.writeAsStringSync(jsonEncode(families));

  final worker = File('$dir/sw.js');
  var sw = worker.readAsStringSync();
  sw = edit(sw, "'__BUILD_ID__'", "'$id'", 'sw.js');
  sw = edit(sw, "'__ENGINE_DIR__'", "'$canvasKit/'", 'sw.js');
  worker.writeAsStringSync(sw);

  final index = File('$dir/index.html');
  var html = index.readAsStringSync();
  html = edit(html, 'src="flutter_bootstrap.js"', 'src="flutter_bootstrap.js?v=$id"', 'index.html');
  html = edit(html, 'href="manifest.json"', 'href="manifest.json?v=$id"', 'index.html');
  html = edit(html, '<!-- FAST_START -->', fastStart(id, '$canvasKit/', fonts(dir), '$partsDir/', later, parts, modules, canRun), 'index.html');
  index.writeAsStringSync(html);

  File('$dir/build_id.txt').writeAsStringSync(id);
  stdout.writeln(
    'Web build $id: scripts versioned, engine files in $canvasKit/, ${parts.length} parts and ${modules.length} modules in $partsDir/, preloads and sw.js ready',
  );
}

const lateFont = 'assets/fonts/roboto-italic.ttf';

/// What flutter.js puts on the window when it starts the WebAssembly build, and only then.
const _runningWasm = '_flutter_skwasmInstance';

/// The files of the PDF viewer. A viewer of another version than `printing` was made for may not open a preview, so that stops the build.
List<String> pdfViewer(String dir) {
  final config = jsonDecode(File('.dart_tool/package_config.json').readAsStringSync()) as Map;
  final printing = (config['packages'] as List).cast<Map>().firstWhere((p) => p['name'] == 'printing')['rootUri'] as String;
  final source = File.fromUri(Uri.parse('$printing/lib/printing_web.dart')).readAsStringSync();
  final asked = RegExp(r"_pdfJsVersion = '([^']+)'").firstMatch(source)?.group(1);
  final files = ['pdfjs/pdf.min.mjs', 'pdfjs/pdf.worker.min.mjs'];
  for (final file in files) {
    final here = RegExp(r'pdfjsVersion = (\S+)').firstMatch(File('$dir/$file').readAsStringSync())?.group(1);
    if (here == null || here != asked) {
      stderr.writeln('web/$file is pdf.js $here and the package printing asks for $asked: take both files from pdfjs-dist $asked');
      exit(1);
    }
  }
  return files;
}

List<String> fonts(String dir) {
  final manifest = jsonDecode(File('$dir/assets/FontManifest.json').readAsStringSync()) as List;
  return [
    for (final family in manifest)
      for (final font in (family as Map)['fonts'] as List)
        'assets/${Uri.encodeFull((font as Map)['asset'] as String)}',
  ];
}

String fastStart(
  String id,
  String engineDir,
  List<String> fonts,
  String partsDir,
  List<String> later,
  List<String> parts,
  List<String> modules,
  String canRun,
) {
  final preloads = [
    '<link rel="preload" href="assets/FontManifest.json" as="fetch" crossorigin>',
    for (final font in fonts) '<link rel="preload" href="$font" as="fetch" crossorigin>',
    '<link rel="preload" href="assets/assets/brand/logo.svg" as="fetch" crossorigin>',
  ].join('\n  ');
  final script = _script
      .replaceFirst('__BUILD_ID__', id)
      .replaceFirst('__ENGINE_DIR__', engineDir)
      .replaceFirst('__PARTS_DIR__', partsDir)
      .replaceFirst("'__LATER__'", jsonEncode(later))
      .replaceFirst("'__PARTS__'", jsonEncode(parts))
      .replaceFirst("'__MODULES__'", jsonEncode(modules))
      .replaceFirst("'__CAN_RUN__'", canRun)
      .replaceFirst('__RUNNING__', _runningWasm);
  return '$preloads\n  <script>$script  </script>';
}

const _script = r'''

    (() => {
      const build = '__BUILD_ID__', engine = '__ENGINE_DIR__';
      const partsDir = '__PARTS_DIR__', later = '__LATER__';
      const parts = '__PARTS__', modules = '__MODULES__';

      // The app as JavaScript or as WebAssembly, each with its own engine,
      // of which Chrome and its relatives take the smaller one. The same
      // tests as flutter.js, so these are the files it will ask for.
      const blink = navigator.vendor === 'Google Inc.' || navigator.userAgent.includes('Edg/');
      const browser = blink ? 'blink' : navigator.vendor === 'Apple Computer, Inc.' ? 'webkit' :
        navigator.userAgent.includes('Firefox') ? 'gecko' : 'unknown';
      const oldFirefox = /firefox\/(\d+)/i.exec(navigator.userAgent)?.[1] < 147;
      const draws = () => ['webgl2', 'webgl'].some((kind) => document.createElement('canvas').getContext(kind));
      const wasm = window.cashFlowWasm[browser] && !oldFirefox && ('__CAN_RUN__') && draws();
      const small = blink && typeof ImageDecoder !== 'undefined' &&
        typeof Intl.v8BreakIterator !== 'undefined' && typeof Intl.Segmenter !== 'undefined';
      const kit = engine + (wasm ? (small ? 'skwasm' : 'skwasm_heavy') : (small ? 'chromium/' : '') + 'canvaskit');
      const start = (rel, href, as) => {
        const link = document.createElement('link');
        link.rel = rel;
        link.href = href;
        if (as) link.as = as;
        if (as === 'fetch') link.crossOrigin = 'anonymous';
        document.head.append(link);
        return new Promise((done) => {
          link.addEventListener('load', done);
          link.addEventListener('error', done);
        });
      };
      if (wasm) {
        start('modulepreload', 'main.dart.mjs?v=' + build);
        start('preload', 'main.dart.wasm?v=' + build, 'fetch');
      } else {
        start('preload', 'main.dart.js?v=' + build, 'script');
      }
      start('modulepreload', kit + '.js');
      // flutter_bootstrap.js fetches the database's files after this.
      window.cashFlowEngineFetched = start('preload', kit + '.wasm', 'fetch');

      // The app asks here for each part it fetches when first used
      // (dart2js's own hook). They are in this build's folder.
      window.dartDeferredLibraryLoader = (uri, loaded, failed) => {
        const script = document.createElement('script');
        script.src = new URL(partsDir + uri.slice(uri.lastIndexOf('/') + 1), document.baseURI).href;
        script.addEventListener('load', () => loaded());
        script.addEventListener('error', (e) => failed(e));
        document.head.append(script);
      };
      // The same for WebAssembly, handed over in flutter_bootstrap.js. All
      // are here before one starts: Try again would start those twice.
      window.cashFlowModules = async (names, run) => {
        const files = await Promise.all(names.map(async (name) => {
          const response = await fetch(partsDir + name);
          if (!response.ok) throw new Error(name + ': ' + response.status);
          return response.arrayBuffer();
        }));
        await Promise.all(files.map((file, i) => run(names[i], file)));
      };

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
      // The app marks the moment the ledger can be used (lib/boot.dart).
      const ledgerUp = new Promise((done) => {
        try {
          new PerformanceObserver((list, observer) => {
            if (!list.getEntriesByName('cashflow-ready').length) return;
            observer.disconnect();
            done();
          }).observe({ type: 'mark', buffered: true });
        } catch (_) {
          // A browser that cannot watch for marks: long enough for most starts.
          setTimeout(done, 15000);
        }
      });
      // After the first frame, so it does not compete with the app's code.
      window.addEventListener('flutter-first-frame', async () => {
        try {
          await workers.register('sw.js');
          const registration = await workers.ready;
          await ledgerUp;
          await new Promise((done) => setTimeout(done, 1500));
          const loaded = !firstVisit ? [] : performance.getEntriesByType('resource')
            .map((entry) => entry.name)
            .filter((name) => name.startsWith(registration.scope));
          // And every file the app asks for only when it is needed, so
          // any account type and any PDF open with no connection from the
          // next visit on. Those already kept are not fetched again. Only
          // the parts of the build that is running.
          const own = '__RUNNING__' in window ? modules : parts;
          const rest = [...later, ...own.map((name) => partsDir + name)]
            .map((file) => new URL(file, document.baseURI).href);
          registration.active?.postMessage({ build, seed: [...new Set([...loaded, ...rest])] });
        } catch (_) {
          // No service worker here (private browsing): the app works without.
        }
      }, { once: true });
    })();
''';
