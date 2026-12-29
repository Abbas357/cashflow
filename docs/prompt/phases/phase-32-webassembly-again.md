# Phase 32: WebAssembly again (web app only)

Goal: find out by measurement whether the web app should be served as WebAssembly, and switch
it on only if it opens clearly sooner and nothing breaks. The Android app is not touched.

Asked for by the user on 2026-12-28 (decision 38), which opens decision 11 again. Phase 15
tried it and left it out for one reason: the build could not be split into parts. Flutter 3.50
can split it, and Phase 31 moved the project to that version. Decision 39 (Safari and
Firefox) applies. No table, no migration, no new package.

Nothing depends on this phase. If the bar of 32.5 is not met, WebAssembly is left out again,
the numbers are recorded, and the phase is Done.

### 32.0 Where it stands

Measured on 2026-12-28 at commit `c9ff1e1`: release builds, `tool/measure_start.mjs`, headless
Chromium 159, three runs each, the middle one. A new visitor's first screen:

| Build | Flutter | First visit | Ledger, fast | Ledger, slowed | Repeat, slowed |
| --- | --- | --- | --- | --- | --- |
| JavaScript | 3.47.7 | 4.65 MB | 1.25 s | 25.3 s | 1.92 s |
| WebAssembly, one file | 3.47.7 | 5.55 MB | 0.97 s | 28.7 s | 1.83 s |
| JavaScript | 3.50.4 | 4.71 MB | 1.22 s | 25.5 s | 1.93 s |
| WebAssembly in parts | 3.50.4 | 4.42 MB | 0.90 s | 23.3 s | 1.82 s |
| JavaScript after `tool/web_cache_bust.dart` | 3.47.7 | 4.67 MB | 1.35 s | 23.3 s | 2.22 s |

- The first four rows are builds as Flutter makes them. The last is what visitors get today.
- Build against build, WebAssembly in parts downloads 0.29 MB less and its ledger comes 2.1 s
  sooner on the slowed connection. Against what visitors get it is a draw there, because the
  publish step already wins two seconds for JavaScript. Whether that step can win as much for
  WebAssembly is what this phase finds out.
- It is lighter at the start because its engine is smaller (`skwasm.wasm`, 1.54 MB compressed,
  against `chromium/canvaskit.wasm`, 2.08 MB), although its main file is larger
  (`main.dart.wasm`, 1.59 MB, against `main.dart.js`, 1.37 MB).
- The whole app is heavier: 610 part files of 2.25 MB compressed against 342 of 1.33 MB.
- Seen working that day: the app starts and draws its first screen, and Help, Insights and a
  report page load their parts (12, 34 and 4 files) with no error.
- Not tried that day: Google sign-in, the scanner, PDFs, sync, a start with the network off,
  Safari, Firefox, a real phone, a long ledger.

### 32.1 Build both ways

- One build line makes both: `flutter build web --wasm --enable-wasm-deferred-loading` with
  the flags `.github/workflows/pages.yml` has today. The folder then holds `main.dart.js` with
  its `*.part.js` files, and `main.dart.wasm`, `main.dart.mjs` and the files
  `main.dart_module<N>.wasm`. `flutter_bootstrap.js` chooses by the browser.
- Trap: the flag for parts cannot be used together with `--web-content-hash`. The project does
  not use that flag and must not start to: it names its files by build itself.
- Trap: Flutter draws WebAssembly on several threads only when the page is sent with two
  headers (`Cross-Origin-Opener-Policy` and `Cross-Origin-Embedder-Policy`). GitHub Pages sets
  no headers, so drawing stays on one thread, as in the table above. Do not add a service
  worker that fakes the headers: it would break the Google sign-in window and the video player.
- Numbers behave in WebAssembly as they do on Android, not as in JavaScript: a whole number and
  a decimal number are two kinds. Code that only ever ran right in the browser by luck (a cast
  of a whole number read from JSON to `double`) fails. The tests run on the same kind of
  numbers, so this is a thing to watch, not to expect.
- The published folder grows by about 10 MB. A visitor downloads one build, never both.

### 32.2 The switch

- Until the bar of 32.5 is met, WebAssembly is off for everyone: `wasmAllowList` in the
  `config` that `web/flutter_bootstrap.js` hands to `_flutter.loader.load`, with `blink`,
  `webkit` and `gecko` all `false`. A visitor then gets exactly the files they get today.
- A private switch for trying it at the live address: `?engine=wasm` turns it on for that visit
  only, by setting the allow list from the address before the loader runs. Nothing is saved, so
  the next normal visit is JavaScript again. `?engine=js` forces JavaScript in the same way,
  and stays useful after the switch is flipped.
- So that the user can tell which one is running on a phone: on the web, the version line in
  Settings ends with "WebAssembly" or "JavaScript"
  (`bool.fromEnvironment('dart.tool.dart2wasm')`). Nothing changes there on Android.

### 32.3 The publish step and the service worker

`tool/web_cache_bust.dart` and `web/sw.js` were written in Phase 15 for the JavaScript build.
Each of their promises must hold for WebAssembly too:

- **Files named by build.** `main.dart.wasm` and `main.dart.mjs` get the build's `?v=` like
  `main.dart.js` (`mainWasmPath` and `jsSupportRuntimePath` in the build config).
- **Parts in the build's own folder.** The `main.dart_module<N>.wasm` files move into
  `parts-<build>/` beside the JavaScript parts, and a `wasmDeferredModulesLoader` in the
  `config` fetches them from there, the twin of `dartDeferredLibraryLoader`. A page of one
  build must get "not found" for another build's part, never the wrong file.
- **Preloads.** The script in `index.html` already tests for Chrome to preload the right
  engine. It now also knows which build will run (the allow list and the switch) and preloads
  that build's main file and engine only: `main.dart.wasm`, `main.dart.mjs`, `skwasm.wasm` and
  `skwasm.js`, or today's list. Preloading both would throw away the gain.
- **Kept for offline use.** Once the ledger is up, the page sends the service worker every
  part and asset to keep. It sends the parts of the build that is running, never both sets: a
  visitor would otherwise fetch 3.6 MB of parts for nothing. The engine folder rule in
  `web/sw.js` (`canvaskit-<revision>/`) already covers `skwasm.*`.
- **The database is shared.** `sqflite_sw.js` and `sqlite3.wasm` belong to neither build. A
  book made in one build must open in the other, on the same device, with nothing moved.
- `.github/workflows/pages.yml`: the build line gets the two flags. `404.html` is still a copy
  of `index.html`.

### 32.4 Measure and try

- `tool/measure_start.mjs` gets an option that chooses the build through the switch. Both
  builds are measured after the publish step, from one commit, on one machine, one after the
  other: first and repeat visit, fast and slowed. The table goes into `CHANGELOG.md`.
- Also measured, because smoother drawing is the other gain that is claimed: a book of 10,000
  entries, restored from a backup file that the script writes, opened on a repeat visit and
  scrolled to its end, with the frames slower than 32 ms counted. If this cannot be made to
  work in the sitting, say so and decide on the start times alone.
- Tried in both builds in headless Chromium, on release builds after the publish step:
  - a book made in the JavaScript build opens in WebAssembly with every entry and total the
    same, and the other way round;
  - an entry is added, edited and deleted, and the totals follow;
  - an account of each of the 17 types opens, so each type's part loads;
  - a PDF is made and its preview opens; a CSV is saved; a backup is made and restored;
  - after one visit, with the network off, the app starts and a part not used before opens;
  - a page left open on the build before gets "A new version of Cash Flow is ready"
    (`lib/services/update_check.dart`) and reloads into the new build with no part missing;
  - a refresh on the address of a report page opens that page.
- What no session can try, and the user tries through `?engine=wasm` on a computer and on an
  Android phone: Google sign-in and the first sync, the camera scanner, the share sheet,
  printing, notifications, a how-to video, the web app added to the home screen, and how fast
  it feels on a real phone. The hand-over lists these as steps.

### 32.5 The bar, and what follows

WebAssembly is switched on for Chrome and Edge only when all of this holds (decision 38):

- after the publish step, on the slowed connection, a first visit reaches a usable ledger at
  least 1.0 s sooner than the JavaScript build of the same commit;
- that first visit downloads no more, and the repeat visit is no slower;
- on the fast connection neither visit is slower;
- everything in 32.4 works in both builds;
- the user has tried their list and said yes.

Then:

- **Met:** the allow list gets `blink: true`, in a commit of its own that can be taken back.
  Safari and Firefox stay on JavaScript (decision 39). `rules.md`, "Looking at the app",
  gets one line: the web build is made with the two flags, and a phase that changes a screen
  tries it once in each build, through the switch. That is the lasting cost of saying yes.
- **Not met:** the build line, `tool/web_cache_bust.dart`, `web/sw.js` and
  `web/flutter_bootstrap.js` go back to what they were before this phase, so the folder and
  the build time do not grow for nothing. The option in `tool/measure_start.mjs` stays. The
  numbers and the reason go into `CHANGELOG.md` and under decision 38.

### 32.6 Tests

None are added (rule 9): no money logic and no stored data changes. Every test that exists
passes.

### Acceptance criteria

- [x] `CHANGELOG.md` holds the table: both builds after the publish step, first and repeat
      visit, fast and slowed, from one commit.
- [x] With the switch off, a visitor's requests are the ones of today's build: the JavaScript
      main file, its preloads and its parts, and no WebAssembly file of the app.
- [x] With `?engine=wasm` the app runs as WebAssembly and Settings says so; a book made in the
      JavaScript build shows the same entries and totals; each of the 17 types opens.
- [x] After one visit and with the network off, the app starts in the build that is running,
      and a part not used before opens from the device.
- [x] The service worker keeps the parts of one build only.
- [x] A page left open on the build before reloads into the new build with no part missing.
- [ ] Either the bar is met and Chrome and Edge get WebAssembly, or it is not met and the
      publish step is as it was before the phase. The row in `Prompt.md` says which, with the
      numbers. (Every number of the bar is met. The last point of 32.5, the user's try and yes,
      is still to come, so it is off for everyone until then.)
- [x] The Android app is unchanged, and so is its size (rule 14). The Expense Tracker and
      every type behave the same in both builds (rule 1).
