# Phase 52: Move to the material_ui package

Goal: the app draws with the Material widgets from their own package, as Flutter now asks, and
looks and behaves exactly as before.

Held. Since Flutter 3.50 the Material and Cupertino libraries inside Flutter are deprecated
and live on as the packages `material_ui` and `cupertino_ui`. Nothing is broken by staying:
Phase 31 left the app on the old libraries, and `tool/analyze.sh` lets their notices pass.
This phase is built when one of these is true:

- a Flutter release says in which version the old libraries are removed;
- the packages the app draws with have all moved to `material_ui`, so no bridge is needed.
  On 2026-12-28 these still used the old library: `fl_chart`, `printing`, `mobile_scanner`,
  `google_mobile_ads`, `webview_flutter`, `qr_flutter` and `supabase_flutter`. `go_router`
  had moved;
- Phase 40 is about to start and the user wants this done first: Phase 40 gives Flutter's
  own widgets their texts through classes of `flutter_localizations` that are deprecated
  too, and that wiring is done a second time once this phase is built.

Decision 99 (the two packages) is ticked before it starts. Both are in the app already:
`go_router` 18.1.0 brings `material_ui` 1.7.0 and `cupertino_ui` 1.1.3, and with them
`flutter_localizations`. No table and no migration.

### 52.1 Read first

- Flutter's own guide, "Migrate to standalone material_ui and cupertino_ui packages", in the
  breaking changes of its documentation. It is the source for every step here.
- The two libraries are separate sets of Dart classes. A `ThemeData` of one is not a
  `ThemeData` of the other. That is the whole difficulty.

### 52.2 The move

- `dart fix --apply --code=migrate_design_widgets` rewrites the imports: 235 files import
  `package:flutter/material.dart` and one, `lib/core/theme/app_theme.dart`, imports
  `package:flutter/cupertino.dart` (counted on 2026-12-28).
- `material_ui` and `cupertino_ui` are named in `pubspec.yaml` at the exact versions the lock
  file holds, not a range, so that the look cannot change by itself between two builds.
- Until every package has moved, the app holds some widgets twice, once from each library.
  That is why the size is measured (52.3).
- A package that still draws with the old library does not see the app's theme. For those,
  the guide gives `MaterialUiCompatibilityBridge` inside `MaterialApp.builder`. It hands the
  theme and the built-in texts down. It cannot help where a package takes or returns a
  Material type in its own interface (a `ColorScheme`, a `TextTheme`): find each such place
  and say in the hand-over how it was solved.
- `flutter_localizations` still exports its own Material classes. If Phase 40 has been
  built, follow the guide's sections on ambiguous imports and on apps that use the
  generator: from Flutter 3.50.2 it takes the classes of `material_ui` once `pubspec.yaml`
  names that package.
- `tool/analyze.sh` goes back to passing only when there is no issue at all, and `rules.md`
  says so again.

### 52.3 How it is checked

- The pictures of `test/screenshots_test.dart`, made before and after, are the same for every
  screen in both themes. A difference is a fault until it is explained.
- Looked at by hand: a chart, the on-screen PDF preview, a QR code, the camera scanner's
  frame, a date picker and a time picker, in light and dark. These come from packages or
  from Flutter's own dialogs and are where a lost theme shows.
- The Android download before and after (rule 14), and the web start times
  (`tool/measure_start.mjs`).

### 52.4 Tests

None are added (rule 9). Every test that exists passes.

### Acceptance criteria

- [ ] No file imports `package:flutter/material.dart` or `package:flutter/cupertino.dart`.
- [ ] `bash tool/analyze.sh` passes with no issue at all.
- [ ] Every picture of `test/screenshots_test.dart` is the same before and after, or the
      hand-over shows and explains the difference.
- [ ] Charts, the PDF preview, QR codes, the scanner and the pickers keep the app's colours
      in both themes.
- [ ] The Android download is not larger by more than 0.5 MB, or the user was asked first.
- [ ] The hand-over names every package still served by the bridge.
- [ ] The Expense Tracker and every type look and behave as before (rule 1).
