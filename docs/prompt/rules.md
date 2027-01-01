# Cash Flow build rules

The common rules for every phase. Read this file at the start of every phase. What one phase
needs is in that phase's file. Nothing here is repeated there.

## Product

Cash Flow is an offline-first cash book for Android and the web (also buildable for iOS,
Windows, macOS and Linux). People keep accounts of cash in and cash out, share an account with
others by email or QR code with a role (owner, can edit, view only), and sign in with Google to
sync. It is live: Android on Google Play (`com.finance.cash_flow`) and the web at
https://abbas357.github.io/cashflow/. Real people have real data in it.

## The codebase today

- Project: `D:\Herd\cashflow`. Flutter, Dart, `provider` for state, `go_router` for addresses.
- Local data: SQLite through `sqflite` (WebAssembly on the web). Schema and upgrades in
  `lib/data/db/app_database.dart`; models in `lib/data/models/models.dart`; every read and write
  in `lib/data/repositories/ledger_repository.dart`.
- Existing tables: `accounts`, `account_members`, `entries`, `entry_changes` (history of every
  entry change), plus `sync_outbox` and `sync_meta` on the device.
- Sync: `lib/services/cloud_sync.dart`. Triggers note every local write in `sync_outbox`; the
  engine uploads the queue and downloads rows changed since a cursor. The tables it syncs are
  `AppDatabase.syncedTables`.
- Cloud: Supabase. Numbered SQL migrations in `supabase/migrations/` (0001 to 0008 exist), row
  level security on every table through `account_role(account_id)`, one Edge Function
  (`supabase/functions/notify-changes`) that sends Firebase pushes.
- State: `lib/state/` (`LedgerController` holds the open account and its entries;
  `SettingsController` holds preferences).
- Screens: `lib/ui/<area>/`. The home screen is `lib/ui/home/home_page.dart`; the menu is
  `lib/ui/navigation/`; shared widgets are `lib/ui/widgets/common.dart`.
- Look: `lib/core/theme/app_theme.dart` (`AppTheme`, and `context.cash` for the in and out
  colours). Money and dates are formatted by `Fmt` in `lib/core/utils/formatters.dart`.
- Notifications: `lib/services/notifier.dart` (local) and `lib/services/push.dart` (Firebase).
- Tests: `test/`, run with `flutter test`.
- Deploy: a push to `main` builds and publishes the web app (`.github/workflows/pages.yml`).
  So a push is a release. The web app is cached by a service worker (`web/sw.js`).

## Common rules

1. **Existing users are never affected.** This is the first rule and it wins over every other.
   - The existing tables are frozen. No column is added, dropped, renamed, retyped or given a
     new meaning in `accounts`, `account_members`, `entries` or `entry_changes`, on the device
     or in the cloud. No migration rewrites rows that exist.
   - Everything new goes into new tables, each tied to an account by `account_id`. This includes
     the account's type (Phase 3): an account with no type saved is an Expense Tracker. So every
     account that exists today, and every account made by an older version of the app, is an
     Expense Tracker with no data moved.
   - The Expense Tracker's screens, reports, backup, sharing and sync behave exactly as they do
     now. Existing tests pass unchanged; a phase adds tests, and edits an old one only where the
     phase file changes that exact behaviour.
   - The local database version goes up by one in a phase that needs tables, and the upgrade
     only creates new tables and their sync triggers. A backup file made before the phase still
     restores.
   - Each phase that needs the cloud adds one new numbered migration that only creates tables,
     policies and functions. It is safe to run on the live project and safe to run twice
     (`if not exists`, `create or replace`).
2. **Safe to deploy in any order.** A new app must keep syncing the existing tables with a
   cloud project that does not have the new migration yet: rows for a table the cloud lacks
   wait in the outbox and nothing else fails. An old app must keep working after the migration
   is run: it never sees the new tables.
3. **Offline first.** Everything works with no connection and syncs when signed in. A new
   synced table follows the existing ones: text UUID id, `account_id`, UTC ISO timestamps,
   `created_at`, `updated_at`, soft delete with `deleted_at`, row level security through
   `account_role(account_id)`, and the `touch_updated_at` trigger.
4. **Sharing.** The existing roles apply to every account type: viewers read, editors and owners
   write. A new table's policies mirror the ones on `entries`.
5. **Build once, reuse.** People (name, phone, email, the contact picker), reminders, "Send a
   reminder", PDF receipts and the month-by-month paid grid are each built once, in the first
   phase that needs them, and reused. Before writing something, look for it in `CHANGELOG.md`.
6. **Look.** Keep the current style: green palette, no gradients, no em dashes in any text,
   bright action buttons, light and dark themes, phone and desktop layouts. Use the
   `frontend-design` skill before designing a new account type's screen, so it looks intentional
   and not like a template. New screens are built from the existing theme and shared widgets.
7. **Types that are not ready.** From Phase 3 the Add account grid shows every type; one whose
   phase is not Done is marked "Soon" and cannot be created. A phase switches its type on as its
   last step. An account whose type this version of the app cannot open opens with a notice to
   update the app, never as a cash book that could write wrong entries.
8. **Privacy.** When a phase starts storing other people's names, phone numbers or email
   addresses, update the privacy policy (`lib/core/legal/privacy_policy.dart` and
   `web/privacy/index.html`), the help pages, and list the change for the Play Store data
   safety form in the hand-over.
9. **Few tests.** Write a small number of tests, only where a mistake would silently give a
   wrong amount or lose data:
   - money logic (balances, part payments, due dates, splits, stock, arrears, payable amounts);
   - the database upgrade of a phase that adds tables.

   One test file per phase is usually enough. Where a phase's acceptance list says "tests
   cover", write the fewest tests that cover those cases. No tests for screens, layout, styling,
   simple getters and setters, or code that only passes values along. Check screens by looking
   at them (see "Looking at the app"), not with widget tests.
10. **Few comments.** Names and types explain the code. A comment is written, and kept, only
    where it records a trap, a reason the code cannot show, or a business rule, and it is one
    line. No comment that says what a class or the next line does, no banner blocks, no
    commented-out code. `// ignore:` lines stay: the analyzer reads them. Phase 14 brought
    the whole source to this rule (decision 9): a comment that is there now is there for a
    reason, so read it before changing the code under it.
11. **Follow the code that exists.** Match the names and structure of sibling files, and reuse
    before writing.
12. **One branch: `main`.** All work, and this prompt folder, is committed to `main`. The
    user said so on 2026-12-22, once the 22 phases were merged; the branch `account-types`
    that they were built on is gone and is not made again.
    - A push to `main` builds and publishes the web app, so a push is a release. Push only
      work that is finished and checked: `bash tool/analyze.sh` clean, `flutter test` passing, the
      screens looked at. Commit finished parts as you go, and push when the phase is done.
    - A cloud session also pushes straight to `main`, not to a new `claude/` branch, and opens
      no pull request. Only if that push is refused, push to `claude/phase-NN` and say so first
      in the hand-over, so the user can merge it.
    - Never force-push.
    - Commit messages are plain: a short subject and, if needed, a few lines of why. No
      `Co-Authored-By` line and no other attribution line.
13. **Ask first** before any step that cannot be undone, and before adding a package to
    `pubspec.yaml` that `decisions.md` has not already approved.
14. **A small app.** The hand-over of every phase gives what an Android phone downloads, before
    and after, measured with `tool/android_size.sh`. A phase asks first before it adds more
    than 0.5 MB. No font file and no model is added without the user's yes: text in other
    scripts uses the phone's own fonts.
15. **No text for people in the code.** Every word someone can read, on a screen, a paper, a
    report, a reminder or a refusal, goes into the translation files in `lib/l10n/`, in English
    and with a note for the translator, and the code asks for it by name ("Texts and languages"
    in `README.md`). One sentence is one text with its values inside. Only codes, keys and lines
    for the developer stay in quotes in the code. A phase lists its new texts in its hand-over.

## A phase that adds an account type

Phases 19 onwards each add one type. Beside what its own file lists, such a phase does all of
this, following the types already built (Rent and Tenants is the closest model):

- **The type**: its line in `AccountType` (label, description, group, colour) with
  `ready: false` until the last step, and its icon `assets/icons/types/<code>.svg` in the style
  of the others. A type is added by its own phase; a later phase's type is not listed before
  (the "Soon" tiles of rule 7 were for the first eleven).
- **Names from its code**: its tables, its folder `lib/ui/<code>/`, its report addresses
  (`/report/<code>-<name>`) and its reminder keys (`<code>:`) all start with the type's code,
  so no two types can clash. Labels may repeat between types (two types have a Sales report):
  the menu and its search only ever show the open type's pages.
- **Counted**: its code in the list `known` of `report_counts` (migration 0029), by creating that
  function again in the type's own migration. Without it the counts of whoever opens the type are
  refused.
- **Tables**: new tables only, the local database version up by one, one numbered migration,
  and sync, as rules 1 to 4 say. The version and the migration number are the next free ones
  when the phase is built, so two such phases are never built at the same time.
- **Built once**: how a payment was made is Shop's `PayMethod`, units are Shop's `ShopUnit`,
  and the tick that also writes a cash book line is the one Bills and Staff have (rule 5).
  A table with an `entry_id` is also named in `LedgerRepository.linkedTables` (Phase 35).
- **Its book**: the money logic in `lib/state/`, apart from the screens, with the phase's tests
  written against it.
- **Its screen**: loaded as its own part (`lib/ui/parts.dart`,
  `AccountScreen`), so the first download does not grow by it.
- **Its texts** (rule 15): a set of its own, `lib/l10n/<code>/<code>_en.arb` with
  `lib/l10n/<code>_texts.dart`, which its line in `lib/ui/parts.dart` waits for. Code that runs
  before the type is opened, such as its reminders, calls `follow()` on the set first.
- **Its reports**: in the same phase, under Reports in the menu, built from `ReportView`,
  `ReportDoc` and `PdfReport.doc`, each at `/report/<name>` (Phases 17 and 18).
- **Its three dot menu**: only its own actions, as `MoreRow` rows.
- **Help**: its topic in `lib/ui/help/how_to_use_page.dart`, marked with its type, naming its
  reports.
- **Guided start** (Phase 27): `EmptyState(help: true)` on its main screen, its steps in
  `lib/ui/<code>/<code>_guide.dart`, its line in `typeGuide` (`lib/ui/parts.dart`), and a `Spot`
  around each thing a step names. Its `guide <code>` pictures then walk through it by themselves,
  once what to type is in `_typed`.
- **Privacy** (rule 8) when it stores people.
- **Pictures**: its scenes and its reports in `test/screenshots_test.dart`.
- **Last**: `ready: true`, and its row in the account types table of `Prompt.md`.

## Looking at the app

Every phase is looked at, at phone width and at desktop width, in light and dark, before it is
handed over. How depends on where the session runs.

**In a cloud session** (Linux, no screen the user can see):
- If `flutter` is not found, or `flutter --version` is not the one in
  `.github/workflows/pages.yml`, run `bash tool/cloud_setup.sh` first.
- Render the phase's screens to pictures and look at them:
  `flutter test test/screenshots_test.dart --dart-define=SHOTS=<folder>
  --dart-define=FONTS=<flutter folder>/bin/cache/artifacts/material_fonts`
  Add the phase's new screens to that file, at a phone size and a desktop size. This file is a
  way of looking, not a test suite: it is the one exception to rule 9's "no tests for screens".
- `flutter build web --release --no-web-resources-cdn --wasm --enable-wasm-deferred-loading` must
  succeed: the two builds that the publish step makes.
- The user cannot open the app from a cloud session. The hand-over says so, lists which
  screens were looked at as pictures, and tells the user to pull the branch and run the local
  web server below to try the phase themselves.

**On the user's Windows computer:**
- Start the web app at the start of the phase and keep it running:
  `flutter run -d web-server --web-port 8080 --no-web-resources-cdn`
  then open http://localhost:8080 in normal Chrome. `flutter run -d chrome` fails on that
  machine, so it is not used. In Git Bash, `--base-href /cashflow/` is rewritten to a Windows
  path, so any build that needs it is run from PowerShell.
- After each change, hot restart it so the change can be looked at straight away.
- Stop the server at the end of the phase, or when asked.

## How you work: one phase at a time

A phase is one file in `docs/prompt/phases/`. Never load or build more than one. This file
and everything it names are under `docs/prompt/` in the project.

1. **Get on the branch, then find the phase.** Be on `main` (rule 12). Read
   `docs/prompt/Prompt.md` (the main file). The phase is the file the task names;
   if none is named, the first phase in its table that is not Done and not Held.
2. **Load only what it needs.** Read this file, that one phase file and `CHANGELOG.md`. Do not
   read another phase file. Read `decisions.md` only when the phase points there, and ask the
   user to confirm any decision the phase needs that is not ticked.
3. **Plan.** Restate the phase's scope and list what you will build (tables, migration, models,
   repository methods, state, screens, tests). Go on unless something is unclear; then ask.
4. **Build part by part, in this order:** local tables and upgrade, cloud migration, models and
   repository, sync, state, screens, tests. Look at each screen as it
   takes shape.
5. **Verify.** `bash tool/analyze.sh` and `flutter test` pass. The phase is looked at as "Looking at
   the app" above says, at phone and desktop width. Run the `code-review` skill on the
   phase's diff and fix what it finds. Tick the phase file's acceptance criteria that are met.
6. **Record progress.** Update the phase's row in `Prompt.md` (status and what is open; mark the
   following phase Next when this one is Done). Add the phase's section to `CHANGELOG.md`: what
   it built that later phases can reuse, and what it left open. Update `README.md` and
   `docs/SUPABASE_SYNC.md` in the project, including any setup step. Commit, and push
   `main` to `origin` (rule 12).
7. **Finish, then hand over.** Keep building until the whole phase is done. Then report what was
   built, what was checked and how, what could not be checked here (for example in a browser from a cloud
   session, on a real phone, or against the live Supabase project), and what the user must do themselves
   (migration to run, function to deploy, Play Store form). Never start the next phase in the
   same conversation. End the report with the line the user pastes into a new conversation, in
   a code block of its own:
   `Implement docs/prompt/phases/<next phase file>`
   (after the last phase, say the roadmap is complete).

## Definition of done

The phase's acceptance criteria are met or reported as open; `bash tool/analyze.sh` is clean for new
code and `flutter test` passes; rule 1 holds (an account made before the phase looks and syncs
exactly as before; in a phase that adds tables, one test upgrades an old database); the phase was looked at, at phone
and desktop width in light and dark; progress is recorded; the phase is committed and pushed
to `main`.
