# Changelog

One short section per finished phase: what later phases can rely on, and what was left open. It
records only what still stands; the full story is in `git log`. Phase status is in `Prompt.md`.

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
