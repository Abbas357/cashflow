# Changelog

One short section per finished phase: what later phases can rely on, and what was left open. It
records only what still stands; the full story is in `git log`. Phase status is in `Prompt.md`.

## Phase 3: Account types (2026-12-19)

Database version 3: new table `account_types` (device and cloud). Cloud migration
`supabase/migrations/0009_account_types.sql`.

- **`AccountType`** (`lib/data/models/account_type.dart`): the one list of all eleven types,
  in grid order, each with label, description, `AccountSection` (Personal or Business),
  colour, `ready` and `cashBook`. A phase switches its type on by setting `ready: true`.
  `code` is the word saved (null for Expense Tracker); `fromCode` returns null for a word
  this version does not know.
- **Storing the type.** `account_types` holds one row per account that is not an Expense
  Tracker; no row means Expense Tracker, so old accounts need nothing written. The type is
  fixed at creation. `Account.typeCode`, `Account.type` (null when unknown) and
  `Account.isCashBook`, read by a join in `LedgerRepository.accounts()`, which keeps
  reading a type row marked deleted so an account never falls back to a cash book.
  `LedgerRepository.createAccount(name, type:)` writes it; `deleteAccount` soft-deletes it;
  backups include it, and a backup without it still restores.
- **`LedgerController.canEdit`** is true only for a cash book the person may write to, so
  Cash In, Cash Out, the new-entry route, menu search actions and Transfer stay off for
  every other type. Transfers and the report pages (`AllDataBuilder`) list cash books only.
- **`AccountScreen`** (`lib/ui/home/account_screen.dart`) picks the screen by type: a new
  type's phase adds its line to the switch. **`UpdateNotice`** shows for a type that is not
  ready or not known ("Update Cash Flow to open this account"), with Reload on the web and
  Open another account. It writes nothing.
- **`addAccount(context)`** (`lib/ui/accounts/new_account_page.dart`) opens the type grid
  (help text, Personal and Business, 3 columns on a phone up to 6 on desktop, "Soon" on
  types not ready, description on hover or touch and hold), then the name step. Used by
  the account switcher, the Accounts page and Transfer.
- **`TypeIcon(type, size:)`** and **`typeLabel(account)`** (`lib/ui/accounts/type_icon.dart`).
  Icons are `assets/icons/types/<code>.svg`: a tile in `currentColor` with a white glyph,
  no gradients, coloured by `SvgTheme`. An unknown type gets a grey question mark.
- **Sync of newer tables** (`lib/services/cloud_sync.dart`): `AppDatabase.baseTables` are
  the four original tables; any table after them may be missing in the cloud. A missing
  table (`PGRST205` or `42P01`) leaves its rows queued with no error and no "to sync" count,
  and is asked about again after 30 minutes, on sign-in or on resume. Its Realtime channel
  opens only after a download of it worked. Rows of a newer table whose account is not on
  the device yet come down with that account. A later table only needs adding to
  `AppDatabase.syncedTables`, its own create step and migration.
- Account types in the cloud: members read, the owner inserts and marks deleted, a trigger
  keeps `account_id`, `type` and `created_at`, no hard delete.
- Welcome popup (asked for during this phase): every field is optional, and Google and
  Continue offline sit above the note about what signing in adds.
- Tests: `test/account_types_test.dart` (upgrade from version 2, unknown types, backups, and
  sync against a fake cloud without and then with the table). `test/screenshots_test.dart`
  renders the icons, grid, name step, lists, notices and welcome popup (`types_*`,
  `type_icons`, `welcome_*`).
- Open: seen only as pictures from a cloud session, not in a browser or on a phone.
  Migration 0009 is not run yet: until it is, a typed account reaches other devices without
  its type and shows there as a cash book (matters from Phase 4). Only the owner can set or
  delete a type, so an editor cannot create a typed account inside someone else's
  sharing; that suits the type belonging to the account.

## Phase 2: Logos as SVG (2026-12-19)

No database change.

- **`assets/brand/logo.svg`**: the one source of the logo, a flat redraw of the app icon
  (2.3 KB, no gradients, no text elements). Accepted by the user beside the PNG.
- **`BrandMark`** (`lib/ui/navigation/app_menu.dart`) draws it with `flutter_svg`:
  `BrandMark.svg` is the asset, `BrandMark.png` the PNG still used by the PDF report.
  Account type icons (Phase 3) can follow the same pattern with `SvgPicture.asset`.
- **`tool/inline_logo.dart`** writes the SVG inline into `web/index.html` and
  `web/delete-account/index.html` (it replaces the `<svg class="logo">` element);
  `tool/make_privacy_html.dart` takes it from there for the privacy page. The loading screen
  now requests no image.
- Unchanged: launcher icons, favicon, Apple touch icon, manifest icons, `web/sw.js` and
  `tool/web_cache_bust.dart`.
- `test/screenshots_test.dart` renders the logo at 30, 44, 72 and 96 px and the Help page
  (`logo_*` shots).
- Open: seen only as pictures from a cloud session, not in your own browser or on a phone.

## Phase 1: Notes field (2026-12-18)

No database change.

- **`NoteField`** (`lib/ui/widgets/note_field.dart`): a text field with a list of previous notes
  that opens on focus, narrows on each key, shows the matched parts in bold, and is picked by
  tap or by arrow keys and Enter (Esc closes). Nothing is highlighted until an arrow key is
  pressed, so Enter never replaces typed text by surprise. Picking moves focus to the next
  field, past buttons inside the field. Takes `controller`, `focusNode`, `notes`, and
  optional `label`, `hint`, `suffixIcon`. Reuse it for the notes of every account type.
- **`matchNotes`** (`lib/core/utils/note_search.dart`): the loose search and ranking, no
  widgets. Tested in `test/note_search_test.dart`.
- `LedgerRepository.noteSuggestions` now returns up to 2000 notes (was 200).
- `test/screenshots_test.dart` renders the open list (`notes_*` shots) and now finds the
  fonts whatever their capitals, so it runs on Linux too.
- Open: tried only as rendered pictures and in tests, not in a browser or on a phone.

## Before Phase 1 (2026-12-19)

No phase was built yet.

### An earlier attempt, set aside

Before this prompt was approved, part of the account types and the Debt Tracker was written and
then set aside. It is kept as one patch file, `docs/prompt/draft/debt-tracker.patch` (a diff
against `main`, 22 files). Only Phases 3 and 4 need it. Read the parts you need from it; never
apply it whole.

- **Do not reuse its data layer.** It added columns to the existing tables (`accounts.type`,
  `entries.party_id`, `entries.due_at`, `entries.kind`). Rule 1 now forbids that: the type and
  the debt entries go in new tables.
- **Worth reusing, after adapting to the new tables:**
  - `lib/state/debts.dart`: balances per person, oldest debt paid first, due status, reminder
    wording.
  - `lib/services/debt_reminders.dart` and the scheduling added to `lib/services/notifier.dart`
    (it needs the `timezone` package and two receivers in `AndroidManifest.xml`).
  - `lib/services/contact_picker*.dart` and the contact picker in `MainActivity.kt` (the phone's
    own picker, no contacts permission).
  - `lib/ui/accounts/new_account_dialog.dart` (name and type cards).
  - `lib/ui/debt/` (people list, person screen, Give, Take and Settle form, reminder sheet).
  - In `lib/services/cloud_sync.dart`: uploads that wait when the cloud has no such table yet.
- None of it was run in the app or tested. Treat it as a draft.
