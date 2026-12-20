# Phase 17: Reports for the personal account types

Goal: Debt Tracker, Savings Goal, Committee, Bills and Subscriptions, and Group Expenses each
have their own pages under Reports in the menu (Phase 16).

Decision 14 in `decisions.md` lists the reports and applies. No new table, no change to the
local database version, no migration: a report only reads.

### 17.1 What every report is

- **One shape, built once and reused (rule 5):** a title, the period where a period makes
  sense, a row of totals, then one table or one chart. On a phone the table becomes a list.
- **The same numbers as the account's own screen.** A report takes its figures from the type's
  existing book (`DebtBook`, `SavingsBook`, `CommitteeBook`, `BillsBook`, `GroupBook` in
  `lib/state/`). It never works an amount out a second way. Where a figure is missing, add it
  to the book, with a test.
- **PDF and print** on every report, through Phase 15's PDF doorway, with one shared builder
  for "a title, totals and a table".
- **Its own address** (`/report/<name>`), so a refresh and Back work. Opened while an account
  of another type is open, it says which type it is for and offers to switch to such an
  account.
- **Viewers** see reports; nothing in a report writes.
- Each type's report pages are part of that type's own download (Phase 15), not of the first
  one.

### 17.2 The reports

| Type | Report | Shows |
| --- | --- | --- |
| Debt Tracker | Balances | Each person: given, taken, settled, balance. Totals to get and to give |
| Debt Tracker | Due dates | Overdue, due this week, due later, by date, with the amounts |
| Savings Goal | Progress | Each goal: target, saved, left, percent, the pace needed, the date it should be reached |
| Savings Goal | Saved by month | Added less withdrawn for each month, as bars, and by person in a shared account |
| Committee | Rounds | Each round: collected, who took the pot, how much, when |
| Committee | Payments | Members against rounds: paid or not, and who is behind by how much |
| Bills and Subscriptions | This month | Due, paid and overdue, with amounts |
| Bills and Subscriptions | Cost per year | Each bill per month and per year, and the total |
| Group Expenses | Balances | Each person: paid, share, balance. Who pays whom to settle |
| Group Expenses | Spending | By person and by title |

### Acceptance criteria

- [x] Each of the five types shows its reports under Reports, and only its own.
- [x] Every total on a report equals the same total on the account's own screen. Tests cover
      any figure added to a book.
- [x] Every report saves as a PDF and prints, and fits a phone and a computer, light and dark.
      (The PDFs were made and looked at; the print dialog was not opened in a browser.)
- [x] A refresh on a report's address reopens it. (Tried in a release web build in headless Chromium.)
- [x] No table, database version or migration was added, and an account made before this phase
      opens and syncs as before.
- [ ] `main.dart.js` has not grown: the reports load with their type. Open: every report page
      loads with its type, but the menu entries, the address and Transfer's move add 6,209
      bytes (see `CHANGELOG.md`).
