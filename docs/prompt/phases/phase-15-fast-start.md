# Phase 15: Fast start (web and phone)

Goal: the web app's page appears quickly and its first download is no bigger than the released
single cash book's, and the phone app starts and scrolls at least as fast as the released one.

Decisions 11 and 12 in `decisions.md` apply. No database change, no migration.

### 15.0 Where it stands

Measured on 2026-12-20 with Flutter 3.47.7, release builds, the same flags as the deploy:

| File (first visit, Chrome) | Released app (`main`) | `account-types` |
| --- | --- | --- |
| `main.dart.js`, the app's code | 5.11 MB, 1.51 MB compressed | 6.72 MB, 1.96 MB compressed |
| `canvaskit.wasm`, the drawing engine | 5.43 MB, 2.06 MB compressed | the same |
| `sqlite3.wasm` and `sqflite_sw.js`, the database | 1.01 MB, 0.44 MB compressed | the same |
| Four Roboto fonts | 0.69 MB | the same |

The ten new account types added 1.6 MB of code, which every visitor downloads and the browser
has to read before anything shows, even to open a plain cash book.

What is inside the 6.72 MB:

| Part | Size | Needed to open a cash book |
| --- | --- | --- |
| Flutter itself | 1.82 MB | Yes |
| Dart's own libraries | 0.98 MB | Yes |
| The ten new account types (screens, state, data) | about 1.0 MB | No |
| Making PDFs: `pdf`, `printing`, `image`, `archive`, `barcode` and their font tables | about 0.8 MB | No |
| Reading SVG files while running (`vector_graphics_compiler`, `xml`, `petitparser`) | about 0.12 MB | No |
| Charts (`fl_chart`) and the report pages | about 0.11 MB | No |
| The barcode scanner (`mobile_scanner`) | 0.04 MB | No |
| Everything else (cash book, sync, sign-in, menu, settings) | the rest | Yes |

Already done before this phase, and kept: the loading screen drawn by the page itself with the
logo inside it, every download started at once (`<link rel="preload">`), files named by build
so a refresh loads a new deploy, and a service worker (`web/sw.js`) that opens repeat visits
from the device and works offline.

### 15.1 Measure before and after

A short script in `tool/` opens a release build in headless Chromium and records, for a first
visit and for a repeat visit: bytes downloaded, time until the page's loading screen shows,
until the app's frame shows, and until the ledger can be used. Run it on a fast connection and
on a slowed one (4G speed, processor slowed four times, which is close to a mid-range phone).
The numbers before and after go into `CHANGELOG.md`.

### 15.2 Load later what is not needed to open

Dart can split the app into parts that are fetched when first used (`import ... deferred as`).
Split off, each as its own part:

- **Each account type other than Expense Tracker.** `AccountScreen` loads a type's screens the
  first time an account of that type opens, with a loader in the centre for that moment.
  What reads due dates for reminders at start-up (`debtsDue`, `shopDue` and the rest, in
  `lib/boot.dart`) loads after the first screen is up, not before it.
- **Making PDFs.** One doorway that every Print, Preview and PDF button goes through. Nothing
  from `pdf`, `printing` or `image` is imported outside it.
- **Charts and report pages, the scanner, QR codes, Help, How to use, the privacy policy.**
- One small shared helper shows the centred loader while a part arrives and, if it cannot
  arrive, says so with a Try again button. Never a blank page, never an endless spinner.

Target: `main.dart.js` no larger than the released app's (5.11 MB, 1.51 MB compressed). About
4.7 MB should be within reach.

Three things must hold, because the app is offline first:

- **Nothing is missing offline.** After the first screen is up, the page fetches every part in
  the background and the service worker keeps them. From the second visit on, any account type
  and any PDF open with no connection, as today. `tool/web_cache_bust.dart` writes the list of
  parts into the page.
- **A part always belongs to the same build as the page that asks for it.** Parts keep their
  file names from build to build, and GitHub Pages lets browsers keep a file for 10 minutes, so
  a page from yesterday's build must never be handed today's part. Ask for parts by build
  (`?v=<id>`, through dart2js's own hook for loading parts, or a folder named after the build),
  and check it by deploying two builds one after the other in a local server.
- **Android, iOS and desktop are not changed by this.** There the parts are compiled into the
  app as before and open at once.

### 15.3 SVG drawn without a parser (decision 12)

The logo and the eleven type icons are parsed from SVG text each time the app starts. Compile
them when the app is built and ship the compiled form, so the parser and the XML reader leave
the download. The pictures look the same.

### 15.4 Fonts

Four Roboto files (regular, italic, medium, bold, about 170 KB each) are all fetched before the
first frame. Italic is used in one place. Fetch before the first frame only what the first
screen draws, and the others after it. Do not cut letters out of the fonts: names and notes
are typed in many languages.

### 15.5 Start-up order (web and phone)

Today the steps in `lib/boot.dart` run one after another: settings, country, dates, push,
sign-in, database, accounts, then a 250 ms pause.

- Start opening the database at once, alongside dates and sign-in, not after them.
- Firebase (push) and the reminders start after the first screen is up, not before it. Push is
  still ready before sync starts, since sync registers the phone.
- Finding the country on the very first run gets a short time limit and never holds up the
  screen.
- Remove the 250 ms pause.

### 15.6 The page appears, then the loading is in the centre

Today a logo with a progress bar fills the window until everything is ready. Change it so the
app's frame shows as soon as settings are read (a few milliseconds): the sidebar or top bar, in
the theme the person chose (today the loading screen follows the system theme, so someone who
chose the other one sees a flash), with a loader in the centre of the page area while the
database opens and the accounts load. The page's own loading screen in `web/index.html`
matches, so nothing jumps when Flutter takes over.

A trap that stays: until the real router is running, nothing may tell the browser it is at `/`,
or a refresh on `/insights` or `/account/<uuid>` lands on the wrong page. A start-up failure
still shows which step failed, the error, Try again and Copy details.

### 15.7 A WebAssembly build (decision 11)

`flutter build web --wasm` gives browsers that support it an app compiled to WebAssembly with a
smaller drawing engine (1.54 MB compressed, against 2.06 MB), and gives the others today's
build. Try it. Keep it only if every package builds, the database, Google sign-in, PDFs and the
scanner all work in it, 15.2's three rules still hold, and 15.1's numbers are better. If any of
that fails, leave it out and say what failed.

### 15.8 Phone speed

The phone app is compiled ahead of time, so download size matters less there. What costs time
is work done at start-up and after every change.

- 15.5 applies as it is: the first screen no longer waits for Firebase or reminders.
- `Reminders` rebuilds its whole set, reading eight account types across every account, each
  time anything in the books changes. Make it wait for a quiet moment (a short delay that
  restarts on each change), and read only the types that have an account.
- Screens that rebuild wholly on every change (`context.watch<LedgerController>()`, 23 places):
  where one value is all a widget needs, watch that value (`context.select`).
- Lists that can grow long (people, products, sales, members, tenants, history) are built row
  by row as they scroll (`ListView.builder`), not all at once. 72 lists are built all at once
  today; check each and change the ones that can be long.
- `tool/build.dart`: one APK per processor type (`--split-per-abi`), so a phone installs only
  its own. Report the APK size beside the released one.
- A plain timing test, not committed as a test: open a database with 10,000 entries and time
  `LedgerController.load` on `main` and on this branch. It must not be slower.

A cloud session has no phone. The start-up time on a real phone is checked by the user, with
an APK from this branch beside the released app.

### 15.9 Not in this phase

GitHub Pages compresses with gzip only. A host that uses Brotli and longer caching (Cloudflare
Pages, Firebase Hosting) would cut every download by a further 15 to 20 percent. That means
moving the site, so it is the user's call and a task of its own.

### Acceptance criteria

- [x] The before and after numbers of 15.1 are in `CHANGELOG.md`.
- [x] `main.dart.js` is no larger than 5.11 MB (1.51 MB compressed).
- [x] On the slowed connection, the app's frame shows sooner than before, and the ledger can be
      used sooner than before.
- [ ] After one visit, with the network off: a cash book, one account of every other type, a
      PDF preview and the Insights page all open.
      Met but for one thing: the preview draws its pages with pdf.js, which the `printing`
      package fetches from unpkg.com the first time (`CHANGELOG.md`, Phase 15, Open).
- [x] With two builds deployed one after the other, a page from the first never loads a part
      from the second.
- [x] A refresh on `/insights` and on `/account/<uuid>?period=monthly` lands on the same page.
- [x] Someone who chose the dark theme on a light system sees no light flash at start.
- [x] A start-up failure still shows the step, the error, Try again and Copy details.
- [x] Decision 11's result is reported either way.
- [x] The timing of 15.8 on this branch is not slower than on `main`.
- [x] Existing accounts open, sync and look exactly as before (rule 1).
