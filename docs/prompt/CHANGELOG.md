# Changelog

One short section per finished phase: what later phases can rely on, and what was left open. It
records only what still stands; the full story is in `git log`. Phase status is in `Prompt.md`.

## Before Phase 1 (2026-12-19)

No phase is built yet.

### An earlier attempt, set aside

Before this prompt was approved, part of the account types and the Debt Tracker was written and
then set aside. It is on GitHub as the branch `draft/debt-tracker`: one commit on top of `main`.
Read a file from it with `git show origin/draft/debt-tracker:<path>`, or see everything it
changed with `git diff main origin/draft/debt-tracker`. Never merge it or build on it.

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
