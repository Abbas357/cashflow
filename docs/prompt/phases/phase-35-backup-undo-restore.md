# Phase 35: Automatic backup, undo and a restore to trust

Goal: it is hard to lose a book. The app keeps backups by itself, a deleted entry comes back with
one tap, and a restore shows what it will do before it changes anything.

Proposed on 2026-12-28 and asked for by the user the same day. On that day 38 of 114 installs
had signed in, so most books are on one phone and nowhere else. Decisions 47 to 50
(`decisions.md`) are ticked before it starts. No table, no migration, and the local database
version stays. No new package: files are sent with `share_plus`, as Phase 23 does.

This phase changes the Expense Tracker, so it names what rule 1 lets it change: a bar with Undo
after an entry is deleted, a row "Recently deleted" in the cash book's three dot menu, the page
"Backup and restore", two Help texts, and a bar that reminds people who are not signed in.
Undo is built here once; Phase 37 reuses it.

### Parts

Part a is sections 35.1 to 35.4, part b is 35.5 to 35.7; 35.8 and 35.9 apply to both. Each part
is one conversation and ends with its own hand-over. The line that starts part b:
`Implement docs/prompt/phases/phase-35-backup-undo-restore.md, part b`

### 35.1 What is there today

- `BackupPage` (`lib/ui/backup/backup_page.dart`) exports one readable JSON file through the
  save dialog: `format` `cash_flow_backup`, `version` 1, `created_at`, and in `data` every row
  of every table in `LedgerRepository._tables`. Settings, photos and the sync queue are not in
  it. Restore asks once, then `LedgerRepository.restore` empties every table and writes the
  file's rows: nothing is kept of what was replaced.
- Read in the code on 2026-12-28, not tried. The plan step proves each with a test first:
  - Signed in, a restore uploads the file's older rows over newer ones, entries made since stay
    in the cloud and vanish from this device, and people invited since lose the account (a
    deleted `account_members` row is really deleted in the cloud).
  - A file from another install that never signed in keeps that install's id as `owner_id`.
    After a later sign in the cloud refuses those accounts, and `_fixRoles` and `_dropLost`
    in `lib/services/cloud_sync.dart` remove them from the device.
- Entries are never erased: `LedgerRepository.deleteEntry` sets `deleted_at` and writes a
  `deleted` line in `entry_changes`. `ActivityPage` shows it; nothing puts the entry back.
- `ProfileFooter` in the menu already shows the sync state. No second line for it is built.

### 35.2 Backups the app makes by itself (part a)

- When: after the first screen is up (`_afterFirstScreen` in `lib/boot.dart`), if the newest
  is older than a day and the books have changed since (decision 48). It must not slow the
  start: measure with `tool/measure_start.mjs` and a book of 10,000 entries.
- What: the file Export writes, by the same writer. Where: two savers behind one doorway, as
  `db_factory_io.dart` and `db_factory_web.dart` are.

| Where the app runs | Where the file is | When it is gone |
| --- | --- | --- |
| Android, and the other installed apps | A folder `backups` in the app's private storage (`getApplicationSupportDirectory`). No permission; other apps and the file manager cannot see it | When the app is removed or its data is cleared, and with a lost or broken phone |
| The web | The browser's storage for the site, beside the database | When the browser clears the site's data |

- How many: the newest 7 (decision 48), and apart from them the newest 3 of each of two kinds:
  "Before an update" and "Before a restore" (35.5).
- Before an update: when the saved database has a lower version than `AppDatabase.version`,
  its tables are written to a backup before the upgrade runs. If that fails, the app starts.
- Backups go where the books go: Delete all data, signing out, deleting the account and a
  second person signing in (`SettingsPage._wipe`, `CloudSync._wipeLocal`) remove them too.
- On the web, after the first entry is saved, the app asks the browser once to keep the site's
  storage (`navigator.storage.persist()`, through `web`).

### 35.3 What people see (part a)

- The Backup page starts with "Last backup": "On this phone: today, 09:12" and "Sent or saved
  outside the app: 3 December", or "never". The Cloud sync card stays as it is.
- Not signed in, and nothing sent or saved outside for 14 days, a warning at the top: "Your
  books are only on this phone. If it is lost, broken or reset, they are gone. Sign in with
  Google, or send a backup to yourself."
- **Send a backup to myself** opens the share sheet with the file, as `PaperPage` sends a file
  (`lib/ui/reports/paper_page.dart`), with its fall back to a download. Export stays.
- The automatic backups are listed with date, kind and size, each with Restore (35.5) and Send.
  Under the list: "These copies are on this phone. They bring back a wrong restore, a bad
  update or a deleted account. A lost, broken or reset phone needs a copy that left it."
- The reminder is a bar like "A new version of Cash Flow is ready" (`_offerReload` in
  `lib/app.dart`): "Your books are only on this phone." with **Send a backup**. Only when
  nobody is signed in, the device holds 20 entries or more, and neither a copy left the phone
  nor the bar was shown in the last 14 days. Never during the welcome or the walkthrough.

### 35.4 Undo, built once (part a)

- Undo is for one action: deleting a cash book entry, in `EntryFormPage` and `EntryDetails`
  (`lib/ui/entry/`). A bar says "Entry deleted" with **Undo** for 8 seconds. A transfer is one
  action: both halves come back. The question before it follows decision 49.
- Putting back is a new change, not a step back in the history. `LedgerRepository` gets
  `restoreEntry`: it clears `deleted_at`, raises `version`, stamps `updated_at` and
  `updated_by`, and writes a line in `entry_changes` in the same transaction. The line's action
  is `created`: the cloud takes only `created`, `updated` and `deleted`
  (`supabase/migrations/0001_init.sql`). The history then reads Added, Deleted, Added.
- The id, amount, note, day and photo are as they were, so a row of another type that points
  at the entry with `entry_id` finds it again. Read in the migrations on 2026-12-28: nothing
  in the cloud refuses a row whose `deleted_at` is cleared. The user tries it (35.8).
- **Recently deleted**: a row in the cash book's three dot menu (`_MoreMenu` in
  `lib/ui/home/home_page.dart`) for someone who can edit. It lists the open account's entries
  deleted in the last 30 days, newest first, with who deleted each, and **Put back**.
- The bar is one helper beside `toast` in `lib/ui/widgets/common.dart`, shown by the app's own
  messenger so that it outlives the form that closes. Phase 37 uses it and `restoreEntry` and
  builds no second undo. Bills, Shop and the others keep the undo they have.
- Not undone here: an edit (its history shows the old value), deleting an account (a backup
  brings it back), and anything in another account type.
- Help: "I deleted an entry by mistake." in `lib/ui/help/help_page.dart` names Undo and
  Recently deleted. The Backup topic in `lib/ui/help/how_to_use_page.dart` follows each part.

### 35.5 A restore to trust (part b)

- A restore starts from a file or from a listed backup. Nothing is written before step 3.
  1. **The look.** When the backup was made, and for each account in it: "In the backup: 214
     entries, balance 12,500, last change 3 December" beside "On this phone: 251 entries,
     balance 9,300, last change 27 December" (other types: their number of records), marked
     Not on this phone, The same, Newer on this phone or Deleted on this phone.
  2. **The choice.** A tick for each account; only "Not on this phone" starts ticked. Ticking
     a newer one says what goes: "37 entries written since 3 December will be removed. They
     can be put back from Recently deleted."
  3. **The copy, then the restore.** A "Before a restore" backup of everything is written
     first; if that fails, nothing is restored. The ticked accounts are then restored in one
     transaction, all or nothing. A bar says "2 accounts restored" with **Undo**, which
     restores that copy the same way.
- An account that is not on the device is written as the file has it, history included.
- An account that is on the device is made equal to the file by ordinary changes, so that it
  syncs like any edit: its rows in the file are written back; a row the file lacks is marked
  deleted (`deleted_at`), never erased; each cash book entry that changes gets its line in
  `entry_changes`. Its `account_members` rows are not touched, so sharing stays as it is.
- Accounts not ticked, or not in the file, are not touched. The page no longer calls
  `LedgerRepository.restore` or `wipe`. `restore` itself stays: about twenty older tests call
  it to prove that old backups restore, and they pass unchanged.
- Only an account this person owns can be ticked. One that someone else shares is shown with
  "It comes back by itself when you sign in". A transfer has a half in each of two accounts:
  both are taken from the file together, and the look names the other account.
- No sync runs while a restore writes: it waits, as `CloudSync.deleteAccount` does.

### 35.6 What a backup file holds (part b)

- New keys beside `format`, `version`, `created_at` and `data`: `db_version`, `made_by` (the
  maker's `SettingsController.userId`), `signed_in` and `settings`. `data` keeps its shape, so
  the released app still restores a new file.
- `settings` is an exact list: currency and symbol, number grouping, decimals, week start,
  name, address, phone and theme. No id, nothing of sign in or sync. The look offers "Settings
  too", ticked when this device has no name saved.
- Whose books: after a restore, an account whose `role` is `owner` belongs to this install.
  The maker's id is moved to this install's in every column `CloudSync._adopt` moves; without
  `made_by` the maker is the `owner_id` of those accounts. So a book moved to a new phone by
  file still uploads after a later sign in.
- Signed in, a file made under another Google account is refused: "This backup belongs to
  another Google account." Not signed in, a file made while signed in gets a line first:
  "Sign in with Google and your books come back by themselves."
- A file made before this phase restores, and so does one from before account types, with
  only the four base tables. A file whose `db_version` is above this app's is refused before
  the look, "Update Cash Flow first": its newer tables would be lost.
- No password on the file (decision 50). The page says: "Anyone who has this file can read
  your books."

### 35.7 Android's own backup (part b, decision 47)

- When backup is on in a phone's settings, Android copies an app's data to the person's own
  Google account: at most 25 MB, about once a day, only the newest copy, put back when the app
  is installed again. Over 25 MB nothing is copied. It is on unless the app says no
  (https://developer.android.com/identity/data/autobackup, read on 2026-12-28).
  `AndroidManifest.xml` says nothing, so this has probably been happening unchecked, with the
  photos and the settings (which hold the sign in) in it.
- With the default of decision 47 the app says so and narrows it: `android:allowBackup="true"` and
  the rules in both forms Android asks for (`android:fullBackupContent` up to Android 11,
  `android:dataExtractionRules` from 12, the same for a copy to the cloud and a move between
  phones). They name `cash_flow.db` and the files SQLite keeps beside it, and nothing else:
  not the settings, not the photos (decision 25, and the 25 MB), not the app's own backups.
- A database that arrives this way carries another install's ids, its `sync_outbox` and its
  `cursor:` rows in `sync_meta`. At start, with nobody signed in, the "whose books" step of
  35.6 runs. The plan step says, with a test, what a later sign in does with the rest.
- The app cannot know whether the phone's backup is on. The page says only: "If backup is on in
  this phone's settings, Android also keeps a copy in your Google account."
- Privacy: the sentence of decision 47 in `lib/core/legal/privacy_policy.dart`, and under "What
  stays on your device" one on the app's own backup files and when they go. `web/privacy/index.html`
  is rebuilt with `tool/make_privacy_html.dart`. Nothing new reaches the developer, so the Play
  Store data safety form should stay: the hand-over says so after reading the form's help.

### 35.8 What the user does, and what a session cannot check

- On two phones with one Google account in the phone's settings: write entries on the first,
  force a backup, install on the second and find the book, once never signed in to Cash Flow
  and once signed in. Then sign in on the second: nothing lost, nothing doubled. The commands
  are on https://developer.android.com/identity/data/testingbackup (read on 2026-12-28).
- On two phones signed in: delete an entry, Undo, and see it again on the other phone.
- On a phone: the share sheet with a backup file, the save dialog, and a restore from a file.
- In Safari and Firefox: whether the browser agrees to keep the storage. Safari is said to
  clear a site after seven days without a visit unless it is on the Home Screen
  (https://webkit.org/?p=14403, to check when the phase starts).

### 35.9 Tests

Only for data that could be lost (rule 9). Where the cloud matters, with a stand-in for it as
in `test/delete_account_test.dart`:

- automatic backups: not twice in a day; the eighth removes the oldest; the two other kinds
  are not pushed out; Delete all data and signing out remove all;
- an older database, opened: a backup from before the upgrade holds every row it had;
- Undo: the entry is back with its id, amount, note, day and photo, the balance is as before,
  the history reads created, deleted, created, and the row waits in `sync_outbox`; a transfer;
- a file as the released app writes it, and one from before account types, restored onto an
  empty device: every account, entry, history line and row of another type is there;
- a file from another install: its accounts carry this install's id where `_adopt` moves one;
- a newer account put back: the file's balance, the newer entries in Recently deleted, every
  other account's rows as before, and Undo gives the newer balance again;
- signed in: no `account_members` row is deleted, and a row the file lacks waits for upload
  marked deleted; a restore that fails on one row changes nothing; a newer file is refused;
- `settings` holds the listed settings and nothing else.

### Acceptance criteria

- [x] After the app was opened on 8 days, each with a new entry, there are 7 automatic backups,
      and a "Before an update" copy made in between is still there.
- [x] In a book with a balance of 2,000, a Cash In of 500 is deleted: the balance is 1,500. Undo
      makes it 2,000 with the same note, day and photo, and the history reads Added, Deleted,
      Added. A deleted transfer of 1,000 comes back in both accounts.
- [x] Recently deleted lists that entry for 30 days with Put back. A viewer does not see it.
- [x] A book of 251 entries and 9,300 is put back from a backup of 214 entries and 12,500:
      nothing is written before the look is confirmed; then it shows 12,500, the 37 newer
      entries are in Recently deleted, every other account is as it was, and Undo shows 9,300.
- [x] A backup file of the released app restores, and so does one with only the four base
      tables. One from a newer version is refused with nothing changed.
- [x] A book moved to another phone by file is still there, and in the cloud, after signing in.
- [x] Signed in, a restore removes nobody from a shared account, and no entry stays alive in the
      cloud that this device shows as gone.
- [ ] Not signed in, the Backup page shows the warning, and Send a backup to myself opens the
      share sheet. Delete all data and signing out leave no backup on the device.
- [ ] With the default of decision 47 a second phone gets the book back from Android's own backup,
      signed in and not, and both privacy texts carry the new sentence.
- [x] Apart from what this file names, the Expense Tracker and every other type are unchanged
      (rule 1).
