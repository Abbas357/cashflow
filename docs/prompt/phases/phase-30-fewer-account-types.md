# Phase 30: Fewer account types

Goal: the list of account types is shorter and clearer. One type holds bills, subscriptions and
things to do, and Project is removed. Nobody loses a bill or a thing to do they wrote.

Asked for by the user on 2026-12-28 (decision 33 in `decisions.md`): Financial To-do and Bills
and Subscriptions do the same job in two places, and Project confuses people. It is the first
phase of the round after Phase 29. Decision 34 (Project is deleted completely) and decision 35
(a rule for the size of the app) were answered the same day.

No new table, no migration, and the local database version stays where it is: every table is
used as it is today. Reuses everything Phases 8 and 25 built; see `CHANGELOG.md`.

This phase changes what earlier phases built, so it names what rule 1 lets it change. The
Expense Tracker is not touched. What changes is the main screen, the reports, the Help topic
and the guided start of Bills and Subscriptions (30.1 to 30.4), the Financial To-do type (30.2)
and Project, which goes (30.5). For Project the user set rule 1 aside with decision 34: an
account of that type can no longer be opened. An old test is edited only for those.

### 30.1 One type: Bills, To-do and Subscriptions

- The type with the code `bills` is called **Bills, To-do and Subscriptions**. In the grid:
  "Bills that come again, and things to buy, collect or pay, with a reminder". Its icon, its
  colour and its place under Personal stay.
- It holds two kinds of thing, each exactly as it is today:
  - a **bill** (Phase 8): it comes again and again, has a cost per month and per year, and has
    Mark paid, Skip, Pause and End;
  - a **thing to do** (Phase 25): Buy, Collect, Pay or Other, with steps, parts, a person, a
    time, Important, a repeat, Finish, Later and Drop.
- Nothing is rewritten. Bills stay in `bills` and `bill_payments`, things to do stay in
  `todo_items`, `todo_steps` and `todo_payments`, all under the one account. The forms, the
  money rules, "Also record in a cash book" and the reminders stay as they are, with their keys
  (`bills:` and `todo:`), so a reminder already waiting on a phone still comes.
- The code of the two is not merged into one model: that would mean rewriting rows (rule 1).
  What goes is the second account type around it: its home screen, its guide, its Help topic,
  its tile, its video and its own report pages.

### 30.2 Financial To-do is no longer a type of its own

- `AccountType.todo` leaves the list, so it is not in the Add account grid.
- An account saved with the code `todo` opens as Bills, To-do and Subscriptions, with its
  things to do and no bills. Its row in `account_types` is not changed, so an older version of
  the app still opens it as a Financial To-do.
- An older version that opens a `bills` account shows its bills and not its things to do, which
  wait in their tables. Nothing is lost on either side.

### 30.3 The one screen

- One list by day, bills and things to do together: Late, Today, This week, Later, and Some day
  (things to do with no day). Each row keeps the words it has today (Due in N days, Overdue by N
  days, Paid; what is left of a thing paid in parts) and says what it is by its icon.
- Totals: to pay (bills due this month and things to pay), to buy, to collect, overdue, and
  paid or done this month. What all the bills cost a month and a year stays, counting bills only.
- **Can I afford it** also takes off the bills that fall due up to the chosen day. Until now it
  read things to do only.
- Filters: All, Bills, To buy, To collect, To pay, Other; by person; a search; Done and paid.
- The main buttons are **Add** and **Mark done**, with the keys Bills has today. Add asks which:
  "A bill or subscription: comes again and again, with what it costs a year" or "A thing to do:
  buy, collect or pay, once or now and then". Mark done is Mark paid for a bill and Finish for a
  thing to do, on the chosen row; on a phone, on the first that is due.
- Phone: the totals, then the list. Desktop and web: the list on the left and the chosen one on
  the right (a bill's payments and how its amount changed, or a thing's steps and parts), with
  the month view showing the days of both.
- The three dot menu has the actions of both, each once.

### 30.4 Reports, Help, the guided start, the videos, privacy

- Reports of the one type: This month (bills and things to do), Cost per year (bills), Coming
  up (month by month, now with the bills that fall due) and Planned and real. Their addresses
  start with `bills-`.
- Help: one topic for the type. The Financial To-do topic goes.
- Guided start: one walkthrough, a first bill and then a first thing to do. `todoGuide` goes.
- The notice in a shared account ("Sara finished: Buy school shoes, 4,500") watches accounts
  saved as `bills` and as `todo`.
- Videos: the tour of Bills in `tool/videos/` shows both; the tours of Financial To-do and
  Project go, and the tour of the whole app names the types that are left. Making the videos
  again and putting them on YouTube is for the user; until then the Bills video that is there
  now plays. The rows `todo` and `project` in `how_to_videos` are no longer read.
- Privacy: the paragraph on things to do and the people named in them moves under the new name,
  in `lib/core/legal/privacy_policy.dart` and `web/privacy/index.html`. Nothing new is stored,
  so the Play Store data safety form does not change.
- `README.md`, the account types table in `Prompt.md` and the pictures in
  `test/screenshots_test.dart` follow.

### 30.5 Project is removed

- The type `project` goes completely (decision 34): its line in `AccountType`, its icon, its
  screens in `lib/ui/project/`, its book and controller in `lib/state/`, its model, its
  repository, `lib/services/project_pdf.dart`, its reports and their rows in the menu, its
  guide, its Help topic, its tour in `tool/videos/`, its tests and its pictures. The grid then
  has 17 types. Nothing is turned into a cash book.
- An account saved as `project` can no longer be opened. It opens to a notice, "Project
  accounts are no longer part of Cash Flow", in place of the one that asks for an update, and
  its owner can delete the account from there. It never opens as a cash book (rule 7).
- No row is deleted by the app. The five `project` tables stay in the cloud, and in the
  database of a phone that has them. The app no longer reads, writes or syncs them, and a new
  install does not make them. Trap: a row of theirs that still waits in `sync_outbox` must not
  stop the sync of the other tables.
- A backup file made before this phase, with a Project account in it, still restores; the
  Project rows in it are left out.
- Checked on 2026-12-28: the cloud held no Project account in use. The only one was the user's
  own, made on 2026-12-25 and already deleted, with nothing in it. A phone that never signed in
  could still hold one; the user accepted that.

### 30.6 A small app

- Rule 14 goes into `rules.md` as decision 35 words it.
- `tool/android_size.sh` does what was done by hand on 2026-12-28, so that any cloud session
  can measure the app. It installs the Android command line tools, the platform and the build
  tools; builds a release for arm64 with `--analyze-size`, using a throwaway key and a
  placeholder `google-services.json` (both in paths git ignores, both removed afterwards); and
  prints what a phone downloads (each library compressed) and what the app takes on the phone.
  Two traps: from a cloud session Maven Central answers "too many requests", so the build reads
  Google's mirror (`maven-central.storage-download.googleapis.com/maven2`) through a Gradle init
  script; and the APK keeps its libraries uncompressed, so the size of the file is not the
  download.
- Measured that day, at commit `cd796b9`: about 21.3 MB to download and 46.9 MB on the phone.
  The app's own code is 2.7 MB of the download; Financial To-do is about 0.1 MB of it and
  Project about 0.1 MB.
- This phase makes the download a little smaller, not larger.

### 30.7 Tests

Few, and only for money and for data that could be lost (rule 9):

- the totals of one account that has bills and things to do;
- Can I afford it with a bill due before the chosen day and one due after it;
- an account saved as `todo` opens as the one type, every thing to do, step and part is read,
  and its row in `account_types` still says `todo`;
- the reminders of a bill and of a thing to do keep the keys and the times they had;
- a database that holds a Project account and its rows opens, every other account in it is as
  before, and the sync goes on;
- a backup file with a Project account in it restores.

The tests of Phases 8 and 25 pass, edited only where a screen they name has moved.

### Acceptance criteria

- [ ] The Add account grid shows 17 types, without Financial To-do and without Project, and
      Bills is called Bills, To-do and Subscriptions.
- [ ] A Bills account made before this phase shows the same bills, payments, statuses and
      totals as before, and a thing to do can be added to it.
- [ ] A Financial To-do account made before this phase opens under the new name with every
      thing to do, step, part and Done as before, and its reminders still come.
- [ ] With 60,000 in the cash book, 20,000 to collect, 45,000 to buy and pay, and a bill of
      5,000 due before the end of the month, Can I afford it shows 30,000 left.
- [ ] Finishing a thing to do with the tick writes one cash book line and undo takes it away;
      Mark paid on a bill does the same. Both as before.
- [ ] Project is nowhere in the app. An account saved as `project` shows the notice and can be
      deleted by its owner; the other accounts beside it, and their sync, are as before.
- [ ] Help, the guided start, the reports, `README.md` and both privacy texts use the new name,
      and none offers Financial To-do or Project as a type to choose.
- [ ] The hand-over gives the Android download before and after, and it is smaller.
- [ ] The Expense Tracker and every other type are unchanged (rule 1).
