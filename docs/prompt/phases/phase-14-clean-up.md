# Phase 14: Clean-up (comments and tests)

Goal: a leaner source. Fewer comments, and no tests that only check text or layout. Nothing a
person using the app can see or measure changes in this phase.

Decisions 9 and 10 in `decisions.md` apply. No database change, no migration, no new package.

### 14.0 What this does and does not do

Measured on 2026-12-20 on `account-types`:

| Folder | Lines | Comment lines | Comment bytes |
| --- | --- | --- | --- |
| `lib/` | 62,874 | 2,857 | 172 KB of 2,264 KB (7.6%) |
| `test/` | 8,270 | 194 | 13 KB |
| `tool/` | 589 | 97 | 6 KB |

Comments never reach the app. The compiler drops them, so the APK and the web app's
`main.dart.js` are the same size with or without them. Removing them makes the source about
190 KB smaller and quicker to read through. What makes the app itself smaller and faster is
Phase 15.

### 14.1 Comments

- Remove `///` and `//` comments from every Dart file in `lib/`, `test/` and `tool/`.
- Always keep `// ignore:` lines (three, in `lib/services/push.dart`): the analyzer reads them.
- Under decision 9, a comment that records a trap, a reason the code cannot show, or a business
  rule stays, cut to one line. Examples that stay: why the start-up screen has no Navigator
  (it would overwrite the web address), why `/delete-account` is not an app address, why a
  push to `main` is a release.
- Remove Flutter's template comments from `pubspec.yaml`, `analysis_options.yaml` and
  `web/index.html` (the only one of these that is downloaded: about 0.7 KB).
- Leave alone: SQL migrations, the Gradle files, the GitHub workflow, `web/sw.js` (its header
  says how to switch the service worker off for everyone), and everything under `docs/`.
- Do it with the Dart analyzer's own tokens, not with a text search: `//` also appears inside
  strings (`https://`). The script that does it is not committed.
- Do not reformat anything else: the commit shows removed comments and nothing more.
- Replace rule 10 in `rules.md` with the rule that now holds (decision 9), and drop its last
  sentence about not stripping old comments.

### 14.2 Tests

Rule 9 already says: test money logic and database upgrades, not screens. This phase applies it
to the tests written before that rule.

Removed, whole file (44 tests):

| File | Tests | What it checks |
| --- | --- | --- |
| `boot_test.dart` | 3 | The loading screen's icon, bar and error text |
| `empty_state_test.dart` | 1 | An empty message fits a short screen |
| `flow_test.dart` | 2 | Add and edit an entry through the screen |
| `google_button_test.dart` | 2 | The button's text and spinner |
| `routing_test.dart` | 12 | Addresses open the right page, page animations |
| `sidebar_test.dart` | 7 | The sidebar that Phase 16 replaces |
| `system_bars_test.dart` | 4 | Space left for Android's navigation bar |
| `usage_stats_test.dart` | 1 | Text in Settings |
| `welcome_test.dart` | 12 | The welcome popup's fields and buttons |

Trimmed:

| File | Kept | Removed |
| --- | --- | --- |
| `privacy_policy_test.dart` | The public page matches the text in the app; the policy has what Google Play asks for | 3 tests that open the page |
| `delete_account_test.dart` | Deleting removes everything on the device; a refusal by the cloud changes nothing; shared accounts are handled; the public page exists | 3 tests of the button and messages |

Kept as they are (money, data, sync and privacy): `ledger_test`, `sync_outbox_test`,
`account_types_test`, `debt_tracker_test`, `shop_test`, `savings_goal_test`, `committee_test`,
`bills_test`, `group_expenses_test`, `rent_test`, `fees_test`, `staff_test`, `project_test`,
`install_report_test`, `note_search_test`.

`screenshots_test.dart` follows decision 10.

Before deleting `routing_test.dart`: one of its tests checks that a viewer cannot open Cash In
by typing its address. Check that a viewer's write is also refused below the screen (in
`LedgerController` or the repository). If it is not, keep that one test, as a plain test of
that refusal.

### 14.3 What must not change

- No line of code changes in 14.1: only comments go.
- `flutter analyze` is clean and every kept test passes.

### Acceptance criteria

- [x] No `///` or `//` comment is left in `lib/`, `test/` or `tool/` beyond what decision 9
      keeps and the three `// ignore:` lines.
- [x] A release web build made before the comment commit and one made after give the same
      `main.dart.js`, byte for byte. If they differ, the hand-over says why.
- [x] The nine files above are gone, the two are trimmed, and the fifteen kept files pass
      unchanged.
- [x] `rules.md` rule 10 says what now holds.
- [x] `flutter analyze` is clean and `flutter test` passes.

### As built (2026-12-20)

- 1,948 comments were read one by one: 536 stay, each as one line, and 1,408 went (the other
  four are the three `// ignore:` lines and one bare `//`).
- `main.dart.js` before and after: 6,716,986 bytes, the same SHA-256
  (`6f90727e...e64847e2`).
- `routing_test.dart` is gone, but its viewer check stays, as the one test in
  `test/viewer_test.dart`: on the device nothing below the screen refuses an entry from a
  viewer (only the cloud does, on upload), so the address has to. It is a screen test; a plain
  test would need `LedgerController.addEntry` to refuse a viewer, which is a change of code and
  so not part of this phase.
