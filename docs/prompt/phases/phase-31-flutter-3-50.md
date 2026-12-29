# Phase 31: Move to Flutter 3.50

Goal: the app is built with Flutter 3.50.4 in place of 3.47.7, on the web and on Android, and
nothing a person sees or has stored changes.

Asked for by the user on 2026-12-28 (decision 36). Decision 37 (the notices about the
Material library) applies. No table, no migration, no new package, and no change under `lib/`
unless the new version forces one. Phase 32 needs this phase; nothing else does.

3.47.7 came out on 2026-10-08 and 3.50.4 on 2026-12-21. The project has named 3.47.7 since
its publish file was written, in two places: `.github/workflows/pages.yml` and
`tool/cloud_setup.sh`.

### 31.0 Where it stands

Tried on 2026-12-28 at commit `c9ff1e1`, on a copy of the code, with Flutter 3.50.4:

- **Tests**: all pass, the same ones as on 3.47.7.
- **The code check**: no error and no warning, but 236 notices where 3.47.7 gives none. All
  are of one kind: 235 files import `package:flutter/material.dart` and one
  (`lib/core/theme/app_theme.dart`) imports `package:flutter/cupertino.dart`, and Flutter 3.50
  marks both as deprecated, because these libraries now live in packages of their own
  (`material_ui`, `cupertino_ui`).
- **The web app**: builds and starts. A first visit downloads 4.71 MB against 4.65 MB and its
  ledger comes at 25.5 s against 25.3 s on the slowed connection, builds as Flutter makes
  them, before `tool/web_cache_bust.dart`.
- **The Android app**: does not build as the project is. Flutter 3.50.4 stops with "Your
  project's Gradle version (8.14.0) is lower than Flutter's minimum supported version of
  9.3.1". It refuses Gradle below 9.3.1, the Android Gradle plugin below 9.1.1 and Kotlin
  below 2.4.10, and warns below 9.5.0, 9.3.1 and 2.4.20. With the four changes of 31.3 the
  release build for arm64 succeeded. Measured the same way as the build on 3.47.7, it was
  about 0.26 MB smaller to download and 1.1 MB smaller on the phone.
- **Which phones can install it** does not change: the lowest Android version (`minSdk` 24),
  the target (36), the compile version (36) and the NDK come from Flutter
  (`flutter.minSdkVersion` and the rest in `android/app/build.gradle.kts`), and both versions
  give the same four.
- Not tried: the app on a phone, a build signed with the real key, a build on the user's own
  computer.

### 31.1 The version

- `flutter-version` in `.github/workflows/pages.yml` and `VERSION` in `tool/cloud_setup.sh`
  become 3.50.4. `CLAUDE.md` points at the first, so it needs no change.
- `flutter pub get` on the new version moves three packages by a small step (`meta`,
  `test_api`, `vector_math`) and adds one that another package brings (`listen`). The changed
  `pubspec.lock` is committed. The `sdk` line in `pubspec.yaml` stays as it is.
- The tool rewrites two files it keeps under `windows/flutter/`. Commit them as it makes them.
- No package is upgraded on purpose. A package that will not build on the new version is
  raised by the smallest step that builds, and the hand-over names it.

### 31.2 The code check

- The Material and Cupertino libraries stay where they are in this phase (decision 37).
  Moving 235 files to `material_ui` is not a change of version numbers: the two libraries are
  separate sets of classes, and packages the app uses (`fl_chart`, `printing`, `qr_flutter`
  and others) still draw with the old one. That move is Phase 52, which is held.
- So that the check still means something, `tool/analyze.sh` runs `flutter analyze` and
  passes only when every issue it prints is one of those two import notices. It prints how
  many there are. Any other issue, a new deprecation included, fails it as before.
- `rules.md`: where it says `flutter analyze` is clean, it now names `bash tool/analyze.sh`.
  One line each in rule 12, in step 5 of "How you work" and in "Definition of done".
- Do not hide every deprecation notice in `analysis_options.yaml`: that would also hide the
  next one, which may matter.

### 31.3 The Android build

The four changes that made it build on 2026-12-28:

- `android/gradle/wrapper/gradle-wrapper.properties`: Gradle 8.14 becomes 9.5.0.
- `android/settings.gradle.kts`: `com.android.application` 8.11.1 becomes 9.3.1, and
  `org.jetbrains.kotlin.android` 2.2.20 becomes 2.4.20. `com.google.gms.google-services`
  stays at 4.4.2.
- `android/app/build.gradle.kts`: the block `kotlinOptions { jvmTarget = ... }` no longer
  compiles. It goes, and at the end of the file comes
  `kotlin { compilerOptions { jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17) } }`.
- `android/gradle.properties` keeps `android.newDsl=false` and `android.builtInKotlin=false`.

Then:

- Build a release with `tool/android_size.sh` (Phase 30) before the change and after it, and
  give both sizes in the hand-over (rule 14). It must not be larger.
- Trap: that script reads Maven Central through Google's mirror with a Gradle init script.
  With Gradle 9.5 the first try on 2026-12-28 could not fetch the Kotlin plugin (Maven Central
  answered "too many requests" and the mirror was not in the list of places searched); a
  second run passed. Make the init script hold under Gradle 9, so the build passes first time.
- The build prints two warnings that this phase leaves alone and writes down in
  `CHANGELOG.md` as open, because a later Flutter will turn them into failures: the app
  applies the Kotlin plugin itself ("migrate to Built-in Kotlin"), and so does `firebase_core`,
  which `pubspec.yaml` holds at 5.0.0 together with `firebase_messaging` 17.0.0.
- Gradle 9 needs Java 17 or newer to run. The cloud session has 21.

### 31.4 The web app

- `flutter build web --release --no-web-resources-cdn` succeeds, and so does the publish step
  (`dart tool/web_cache_bust.dart`): it looks for exact texts in `flutter_bootstrap.js` and
  `index.html` and stops if the new Flutter has changed one of them.
- `tool/measure_start.mjs` on the build before and the build after, both after the publish
  step. The table goes into `CHANGELOG.md`. A first visit that is more than 0.1 MB larger, or
  a ledger more than 0.5 s later on the slowed connection, is looked into before the push.
- In headless Chromium, on the release build: a book made by the build before opens with the
  same entries and totals; an entry is added, edited and deleted; a PDF is made; a page left
  open on the build before gets the "new version" notice and reloads with no part missing.
- The pictures of `test/screenshots_test.dart` are made before and after and compared. A
  screen that differs by more than the edge of a letter is looked at and explained.

### 31.5 What the user does, and what a session cannot check

A push publishes the web app at once, so the session checks the web build as far as it can
before it pushes. The Android app changes only when the user builds it. The hand-over lists:

- Put Flutter 3.50.4 on your own computer. The first Android build then downloads Gradle 9.5
  and the new plugins, several hundred MB, and takes much longer than usual.
- Build the release and install it over the Play version on a phone that has a book in it.
  Every account, entry and setting must still be there: same app id, same key, same database.
- Try what no session can: a reminder arriving, the camera scanner, a PDF through the share
  sheet, printing, the ad banner, Google sign-in and a first sync, the how-to video player.
- Upload to an internal test track first, not straight to everyone.

### 31.6 Tests

None are added (rule 9). Every test that exists passes, and their number is the same as
before the phase.

### Acceptance criteria

- [ ] `.github/workflows/pages.yml` and `tool/cloud_setup.sh` name 3.50.4, and a fresh cloud
      session shows that version. (Both name it. A fresh session shows it once the user has pasted
      the new script into the environment's settings; until then, running the script there moves
      the session to it, which was tried.)
- [x] `bash tool/analyze.sh` passes: the only issues are the import notices of 31.2, and the
      hand-over gives their number.
- [x] `flutter test` passes with the same number of tests as before the phase.
- [x] The web release builds and publishes, and `CHANGELOG.md` holds the start times before
      and after.
- [x] A book made by the build before opens in the new web build with the same entries and
      totals.
- [x] The Android release builds with Gradle 9.5.0, the Android Gradle plugin 9.3.1 and
      Kotlin 2.4.20, and is not larger than before (rule 14).
- [x] The built app still has `minSdk` 24 and target 36, read from the built file.
- [x] Nothing under `lib/` changed, or each change is named with the reason the new version
      forced it.
- [x] `CHANGELOG.md` records what is left open: Built-in Kotlin, the two Firebase packages,
      and the move to `material_ui` (Phase 52).
- [x] The Expense Tracker and every type look and behave as before (rule 1).
