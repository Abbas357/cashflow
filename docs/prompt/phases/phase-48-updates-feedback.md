# Phase 48: Updates, feedback and being found

Goal: people learn that a newer app is out, can rate it and can see what is known and what is
next. The steps that bring new people to the app are written down for the user.

Proposed on 2026-12-28 and asked for by the user the same day. Decision 92 (asking for ratings)
applies: see "Decisions" in `decisions.md`. No table, no migration, no new local database
version, and no package unless decision 92 brings one. It reuses the version constant and the
release routine of Phase 33 and the Send feedback row of Phase 34, and builds none of them
again. A translated store listing waits for Phase 41. The words this phase adds go into the
translation files of Phase 40, in every language that has shipped by then.

This phase does not change the Expense Tracker. Help gets rows, and the Android app gets one notice
of the kind the web app already shows. Only with the other choice of decision 92 would Google's
rating card appear once after an entry is saved.

### 48.1 What exists today

- **The web app** knows when a newer build is live. `UpdateCheck`
  (`lib/services/update_check.dart`) reads `build_id.txt` beside the app 20 seconds after the
  start, every 5 minutes and when the app comes back to the front. `_offerReload` in
  `lib/app.dart` then shows "A new version of Cash Flow is ready" with Reload, held back while
  a walkthrough is open. `UpdateCheck.enabled` is true on the web only.
- **`build_id.txt` is not a version.** `tool/web_cache_bust.dart` writes the commit id of the
  web build into it (`BUILD_ID` in `.github/workflows/pages.yml`), so it changes with every
  push to `main`. The Android app changes only when the user uploads one. The Android notice
  cannot read this file: it needs a second small file (48.2).
- **The Android app** is never told. Its version is typed by hand in `help_page.dart` and
  `settings_page.dart` until Phase 33 puts it in one constant (its file calls it
  `appVersion`). `pubspec.yaml` holds `2.0.0+4`; the id on Google Play is `com.finance.cash_flow`.
- **Rating, the public page and the iPhone guide** do not exist. `url_launcher` is in
  `pubspec.yaml`, so a link to Google Play needs no package. Help (`HelpPage`) is a list of
  rows in `SectionCard`s, and the web has two plain pages, `web/privacy/` and
  `web/delete-account/`, which `web/sw.js` leaves alone (`NETWORK_ONLY`).
- **That a new web build replaces the old one** was tried by hand in Phase 15, with two builds
  on a local server. No script does it. `docs/SUPABASE_SYNC.md` describes the steps.

### 48.2 The notice on Android

- A new file, `web/android_version.txt`, holds one line: the version of the Android app that
  everyone can get on Google Play, such as `2.1.0`. It is published with the web app. It joins
  `NETWORK_ONLY` in `web/sw.js`, so no browser keeps an old copy.
- It is changed by hand, in its own commit, once a release has reached everyone (48.7). Trap:
  the build must not write it from `pubspec.yaml`. A push is live in minutes, while a release
  waits for Google's review and then rolls out in steps, and a notice for a version that a
  phone cannot get yet sends people to a Play page with no Update button.
- The Android app, in a release build only, reads `CloudConfig.webAppUrl` plus the file name
  with `http`: 20 seconds after the start, and at most once a day (the day of the last check is
  kept with the device's settings, `SettingsController`). No connection, an answer that is not
  200, or a body that is not two or three numbers with dots: nothing is shown and nothing is
  logged as a fault. Trap: a web host may answer a missing file with a page of HTML.
- The versions are compared number by number (2.10.0 is newer than 2.9.0). Only a version
  newer than `appVersion` gives the notice. So a release that people should hear about raises
  the version itself, not only the build number after the plus.
- The notice is the web's own bar with another button: "A new version of Cash Flow is ready"
  and Update, which opens `https://play.google.com/store/apps/details?id=com.finance.cash_flow`
  with `launchUrl` and `LaunchMode.externalApplication`. It is shown once for each new version
  and not during a walkthrough. After that Help shows a row "Update to 2.1.0" under the
  version, for as long as the phone is behind.
- The request carries nothing about the person. The privacy text already says that GitHub
  Pages can see an IP address "when you open" the web app: that sentence in
  `lib/core/legal/privacy_policy.dart` now names the Android app's check too, and
  `web/privacy/index.html` is made again with `tool/make_privacy_html.dart`. Nothing changes
  in the Play Store form: no data is collected.

### 48.3 Rate the app

- Decision 92. The default: a row "Rate Cash Flow" in Help, on Android only, which opens the
  same Play page. No package, nothing asked on its own.
- The other choice is Google's own rating card, with the package `in_app_review` (2.0.12 on
  pub.dev on 2026-12-28). Its size is not known: it is measured first with
  `tool/android_size.sh` and asked again if it is over 0.5 MB (rule 14). Google's rules for
  the card, read on 2026-12-28 at https://developer.android.com/guide/playcore/in-app-review :
  it comes after the person has used the app enough, never from a button, with no question
  before it, and Google limits how often it shows without saying how often. So it would be
  asked for once, after the tenth entry saved on that phone and not on the day of the install,
  and at most once for each version. The Help row stays as the button. The rating goes to
  Google from Google's own card, so the app's privacy text gains one sentence and the Play
  Store form stays as it is (to check when the phase starts).

### 48.4 Add to Home Screen on iPhone

- Safari on iPhone shows no install button: a person adds a site through Share, then "Add to
  Home Screen" (to check on an iPhone when the phase starts).
- In Safari on an iPhone or iPad, when the app was not opened from the Home Screen, Help shows
  a row "Add Cash Flow to your Home Screen" with the three steps in words and small pictures
  drawn by the app. The same is offered once as a note, at the third start in that browser,
  never during a walkthrough. The detection lives in a web-only file beside
  `lib/core/config/page_base_web.dart`, with the package `web` that the app already has. Trap:
  an iPad calls itself a Mac, so the touch screen is asked about too.
- Trap, to check on an iPhone when the phase starts: the app on the Home Screen keeps its own
  storage, apart from Safari's. A book made in Safari by someone who is not signed in would
  stay behind. So the guide's first line, for a person who is not signed in, is to sign in or
  to make a backup first (Phase 35).

### 48.5 A check that a new web build replaces the old one

- A script in `tool/`, beside `measure_start.mjs` and with the same headless browser: it
  serves one release build with `tool/serve_web.py`, opens the app and waits for
  `cashflow-ready`; puts a second build with another `BUILD_ID` in its place; calls the page's
  `cashFlowReload`; and then holds that the page runs the second build, that it starts again
  with the server stopped, and that the database made under the first build is still there
  (read from the browser's storage: the app draws on a canvas, so no text can be read).
- It is run before a push that changes `web/sw.js`, `web/index.html`,
  `tool/web_cache_bust.dart` or the Flutter version, and its result goes into the hand-over.
- A headless browser is a tab, not an installed web app: the installed case is in 48.7.

### 48.6 The public page and the release record

- `web/status/index.html`, in the look of `web/privacy/index.html`: "Known issues", in plain
  words, taken from what `CHANGELOG.md` lists as open and a person would notice; "What is
  next", the next two or three phases by name, with no dates; and how to reach the user, as
  the privacy page gives it. Its folder joins `NETWORK_ONLY`. Help gets the row "Known issues
  and what is next", which opens it with `launchUrl`.
- The release routine of Phase 33 (`release.md` in `docs/checklists/`) gains three lines:
  bring the status page up to date; change `web/android_version.txt` once the release has
  reached everyone; add a line to the release record.
- The release record is a table beside that routine, one line for each Android release: date,
  version, the Android download by `tool/android_size.sh`, the cold start the user timed on a
  phone, and for the web build of that day the bytes sent and the time to `cashflow-ready` on
  the slowed first visit, by `tool/measure_start.mjs`. Its first line is written in this phase.

### 48.7 What the user does, and what a session cannot check

A session cannot see Google Play, a phone with an older release, or an iPhone.

- **After each Android release**, once Play Console shows it at 100%: tell a session the
  version, or change `web/android_version.txt` and push. Then open the older app on a phone:
  the notice shows within a minute, once, and Update opens the Play page.
- **The status page**: read it before it is pushed. It is public.
- **The store listing**, in Play Console under Store presence, Main store listing. People
  search for khata, hisab, udhaar and committee (also written kameti). Each word goes once or
  twice into the short description (80 letters) and the full description (4,000), in
  sentences a person would say: Play may reject a listing that only piles up search words
  (lengths and rule to check in Play Console Help when the phase starts). The pictures come
  from the picture run. Phase 41 drafts the listing in Roman Urdu; a listing in each later
  language is added the same way, under "Manage translations", when that language ships.
- **Videos in Urdu and Hindi**: the English ones exist (Phases 28 and 29), and their scripts
  are in `tool/videos/`. The voice of decision 31 speaks English only, so these need the
  user's own voice or another one. They go into the translated listings. The app keeps the
  English videos: `how_to_videos` holds one address for each type, and a second language there
  is a later, small phase of its own.
- **Every August**: read https://developer.android.com/google/play/requirements/target-sdk .
  On 2026-12-28 it said: from 31 August 2026 a new app or an update must target Android 16
  (API 36), and an app that targets less than API 35 is no longer offered to new people on
  newer phones. The app's target comes from Flutter (`targetSdk = flutter.targetSdkVersion` in
  `android/app/build.gradle.kts`; Flutter 3.47.7 gave 36). If the page asks for more than the
  Flutter in use gives, a session upgrades Flutter, as Phase 31 did. The same day, in Play
  Console under App content: read the Data safety form against the privacy policy.
- **On real devices**, once: the web app installed from Chrome on an Android phone takes a new
  build after a push; the guide of 48.4 on an iPhone, and where the book is afterwards.

### 48.8 Tests

Few (rule 9), and no screen test:

- the comparison of versions: 2.0.0 against 2.0.0, 2.0.1, 2.1 and 2.10.0; an empty answer; a
  page of HTML. A wrong answer here would send every person to Google Play for nothing;
- the script of 48.5 is a tool, not a test in `test/`. It is the one that guards data.

### Acceptance criteria

- [ ] `web/android_version.txt` is published, is never kept by the service worker, and holds
      the version that is live on Google Play on the day of the hand-over.
- [ ] An Android release build older than that version shows the notice once, and Help shows
      the Update row. With no connection, a missing file or a wrong body, nothing is shown.
- [ ] It shows neither during a walkthrough nor in a debug build. The web's own notice works
      as before.
- [ ] Help on Android has "Rate Cash Flow", and it opens the app's page on Google Play.
- [ ] In Safari on an iPhone the guide is in Help, and it warns a person who is not signed in.
- [ ] The script of 48.5 passes with two builds, and its output is in the hand-over.
- [ ] The status page is live, linked from Help, and was read by the user before the push.
- [ ] The release routine has its three new lines and the release record its first line.
- [ ] The privacy text and its web page say the same. The hand-over gives the Android download
      before and after (rule 14).
- [ ] The Expense Tracker and every type are unchanged: no screen of an account, no saved row
      and no table differs (rule 1).
