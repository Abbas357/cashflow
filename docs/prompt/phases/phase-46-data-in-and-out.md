# Phase 46: Data in and out

Goal: people can arrive with the history they kept in a paper book, a sheet or another app, and
can leave with everything they wrote, in files that other programs read.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 87 (an Excel file) and
88 (the `archive` package), in `decisions.md`, are ticked before this phase starts. No table, no
migration, and the local database version stays where it is. Reuses the check for a likely
double and the reading of amounts (Phase 37), Undo and Recently deleted (Phase 35), `parseCsv`
(Phase 5), `ReportView` (Phase 17) and the texts of Phase 40.

What changes for the Expense Tracker, and nothing else (rule 1): its three dot menu gets the row
"Import entries" for someone who can edit the book, and Backup and restore gets two buttons. An
imported entry is an ordinary entry. The entry form, the screen, the reports and today's CSV
(`reportCsv`) stay as they are.

### 46.1 Where it stands

- **Out.** Backup and restore (`lib/ui/backup/backup_page.dart`) writes one JSON file with
  `format: cash_flow_backup`, `version`, `created_at` and `data`: every row of every table,
  from `LedgerRepository.dump`. PDF and CSV (`lib/ui/reports/reports_page.dart`) writes the
  entries of chosen cash books with `reportCsv` (`lib/services/report.dart`): the columns
  Account, Date, Time, Type, Amount and Notes, a date as "28 Dec 2026". A type's report
  (`ReportView`) can be saved as a PDF and printed, not as CSV. Shop writes its products as CSV.
- **In.** A restore from a backup file (Phase 35), and Shop's products from a CSV
  (`importProducts` and `parseCsv` in `lib/ui/shop/products_view.dart`). No entry can be
  brought in from a file, and there is no Excel file.
- `archive` is in the app already: `pubspec.lock` has version 4.5.2, brought by `pdf` and
  `image`. It is not named in `pubspec.yaml`, so the app's own code may not use it yet.

### 46.2 Bringing entries in: from what, into what

- A page "Import entries", loaded as its own part (`lib/ui/parts.dart`), opened from the three
  dot menu of an Expense Tracker (`_MoreMenu` in `lib/ui/home/home_page.dart`) and from Backup
  and restore. It writes into one Expense Tracker account that the person can edit: never into
  a Shop or another type, and never for someone who can only view.
- From a file chosen with `FilePicker` (.csv, .txt, .tsv) or from text pasted into a box, which
  is how rows copied from a spreadsheet arrive, with tabs between the cells. `parseCsv` moves
  to a shared place in `lib/core/utils/` and also reads tabs; Shop's import uses it from there.
- Trap: a file from Excel on Windows is often not UTF-8. Read the bytes and try UTF-8, then
  UTF-16 with its mark, then Latin-1. At most 5,000 rows at a time: a larger file is refused
  in plain words that say to split it.

### 46.3 Which columns

- The page guesses whether the first row holds names, and which column is which from words such
  as date, time, amount, in, credit, received, out, debit, paid, type, note, description,
  details, particulars and remarks. The person can change every guess.
- Needed: Date, and either Amount or the two columns Money in and Money out. Optional: Type,
  Note, Time. Any other column, such as a running balance, is not read.
- A file made by Cash Flow's own Export CSV needs no choosing. Its Account column is not read:
  every row goes into the open book. A category column (Phase 39) is not read in this phase.
- In or out comes from the two columns; or from Type (in, out, cash in, cash out, credit, debit,
  cr, dr, income, expense); or from the sign, where a minus or brackets mean out. With one
  amount column, no type and no minus anywhere, the page asks "These amounts are: money in,
  money out" with neither chosen, and waits.

### 46.4 Dates and amounts as other countries write them

- Dates read: `2026-12-28`, `28/12/2026`, `12/28/2026`, `28.12.26`, `28-Dec-2026`, `28 Dec 2026`
  and `Dec 28, 2026`, with or without a time after them. A year of two digits is in the 2000s.
- Day first or month first is settled for the whole column, never row by row: a first number
  above 12 anywhere means day first, a second number above 12 means month first. Where neither
  shows, the country of the device decides (Phase 38), and the page asks. A switch "Day first,
  Month first, Year first" shows what was settled, and the rows below change with it.
- A date before 2000 or more than five years ahead, the limits of the entry form, is not brought
  in. A date after today is marked.
- Amounts read: `1,234.50`, `1.234,50` and `1 234,50` are 1234.50; `12,34,567` is 1234567;
  `(500)` and `-500` are 500 out; letters and signs of a currency (Rs, PKR, $) are dropped.
  Digits of other scripts are read by the reader Phase 37 built.
- The decimal mark is settled for the whole column: where an amount has both marks, the last one
  is the decimal mark; a mark with one or two digits after it at the end is the decimal mark.
  A switch "Decimal mark: point, comma" shows it. `1,234` alone is 1234 with a point as the
  mark and 1.23 with a comma: the switch decides, and the rows below show the result.
- More than two decimals are rounded to two, as the entry form does. Zero is not brought in.
  With no time, a row is at 12:00 and each further row of the same day one second later, so
  that the order of the file is kept.

### 46.5 A look before anything is saved

- Nothing is written until the last button. Before it the page shows the count, "214 rows: 205
  to bring in, 6 already in the book, 3 cannot be read", and each row as it will be saved, with
  a tick. A row that cannot be read says why and cannot be ticked.
- It shows the sums and the balance before and after. Example: the book holds 10,000; the 205
  rows bring 52,000 in and 47,500 out; the page says "Balance after: 14,500".
- **Doubles.** A row is "already in the book" when the book has an entry on the same day, of the
  same kind and amount, with a note alike, by the check Phase 37 built. It is not ticked, and
  the person can tick it. Rows alike inside one file all come in: two teas on a day are real.
- In a shared book the page says that the others will see the entries. Trap: `CloudSync` uploads
  200 rows at a time and asks `notify-changes` for a push after each lot, so 1,000 rows ring
  the others' phones five times. This phase does not change the sync; the page says it.

### 46.6 Saving, and taking it back as one step

- One new method beside `addEntry` in `LedgerRepository` writes every ticked row in one
  transaction: all of them or none. Each is an ordinary row of `entries` with its line in
  `entry_changes`, so history, sync and reports treat it as a typed entry. It only inserts: it
  never changes or removes a row that was there, and a test proves it.
- Each import has an id, and the id of each entry is made from it and the row's place, with
  `Uuid().v5` over `cashflow:import:<import id>:row:<n>`, as `InvoiceRepository.lineId` makes
  ids. So the rows of an import are found again with no table and no new column.
- The device keeps its last imports in `SettingsController`: the id, the account, the file's
  name, the day and the number of rows. The page lists them, each with "Undo this import". After
  saving, the bar Phase 35 built says "205 entries imported" with Undo.
- Undo deletes the entries of that import in one transaction, the way `deleteEntry` does, with
  a line of history for each, and touches no other entry. It works on the device that imported.
  The entries are then in Recently deleted (Phase 35) like any other, and can be put back there.

### 46.7 Taking data out

- **CSV from every report.** `ReportView` (`lib/ui/reports/type_report.dart`) gets a third
  button, Export CSV, beside Save as PDF and Print. It writes the tables of the `ReportDoc` as
  they are on the screen, each under its title, and saves with `ReportActions.saveCsv`. Written
  once, it serves every report of every type.
- A cell holds only its text (`ReportCell.text`). In a number column (`ReportColumn.number`) one
  function beside `Fmt` reads an amount back and writes it plain, so that a sheet can add it:
  "Rs 1,23,456.50" becomes 123456.50. What it cannot read stays as its text. It has a test.
- **Export everything**, one button on Backup and restore. By the default of decision 88 it
  saves one file, `cash_flow_export_<date>.zip`, made with `archive`. In it: `backup.json`, the
  same as Export backup; one CSV for each table that has rows, from `LedgerRepository.dump`,
  with the column names as its first row, rows marked deleted left out, amounts as plain
  numbers and times as they are stored; and `README.txt`, which says what each file holds.
- Photos are not in it (decision 25). It holds what the person can see, shared accounts
  included, as the backup does. The code that makes the zip is in a part. If the user says no
  to `archive`: no zip and no button, and Help explains how to read the backup file.

### 46.8 An Excel file (decision 87)

- By its default no Excel file is written: a CSV opens in Excel, Google Sheets and LibreOffice.
- If the user says yes, it is a second conversation, started with
  `Implement docs/prompt/phases/phase-46-data-in-and-out.md, part b`: "Export Excel" on PDF and
  CSV writes one `.xlsx` with a sheet for each chosen cash book, dates and amounts as real dates
  and numbers. The app writes it itself, as a zip of XML made with `archive`, so decision 88
  must be yes.
- The `excel` package cannot be used: its latest version, 4.0.6, asks for `archive` 3 and `xml`
  below 7, and the app has `archive` 4.5.2 and `xml` 7.0.1, which `pdf` needs
  (https://pub.dev/packages/excel, read on 2026-12-28).

### 46.9 Help, privacy, what is left out, and what the user does

- Help (`lib/ui/help/how_to_use_page.dart`) gets a topic "Your data, in and out": the steps of
  an import, and what the backup file holds when this phase is built: its keys, a table as a
  list of rows, amounts as numbers, times in UTC, a deleted row marked by `deleted_at`.
- Nothing new is stored and nothing is sent. A chosen file is read on the device and goes
  nowhere. The line "Backup, PDF and CSV files are saved or shared only where you choose" in
  `lib/core/legal/privacy_policy.dart` also names the export file, and `web/privacy/index.html`
  is written again from it. The Play Store form does not change.
- Left out: bank statements as PDF, reading of SMS or notifications, Excel files coming in (a
  sheet is saved as CSV or pasted), other types than the Expense Tracker, and categories.
- What a session cannot check: a real file from a bank and a real sheet. The user brings one of
  each into a test book, and opens the exported files in a sheet program.

### 46.10 Tests

- Dates: each form of 46.4; a column where one row has 28 first is day first for every row.
- Amounts: `1.234,50`, `12,34,567`, `(500)` and `1,234` under each decimal mark; in or out from
  two columns, from Type and from the sign.
- A row like an entry in the book is marked; two alike in the file both come in.
- An import of 205 rows into a book with 10,000 gives 14,500, and every row that was in the book
  before is the same to the letter, `updated_at` included.
- Undo takes away exactly the import's rows and the book is at 10,000 again.
- A CSV written by `reportCsv` comes back as the same days, kinds, amounts and notes, and
  Shop's product import still passes its own test.

### Acceptance criteria

- [ ] A CSV with the columns Date, Description, Debit and Credit, dates as 28/12/2026 and amounts
      as 1.234,50, shows its rows before saving and comes into the open cash book right. Rows
      pasted from a spreadsheet come in the same way.
- [ ] The balance after the import is the balance before plus what came in and less what went
      out, and no entry that was there before has changed.
- [ ] The same file brought in a second time shows every row as already in the book.
- [ ] Undo this import removes those entries in one step, and they sync as deletions. Someone
      who can only view a book is not offered Import entries.
- [ ] Every type's report has Export CSV, and a sheet program adds its amount column.
- [ ] By the default of decision 88, Export everything saves one zip with the backup, a CSV
      for every table that has rows and the README; the hand-over gives the Android download
      before and after (rule 14). Help describes the import and the backup file.
- [ ] Typing an entry, the cash book's screen, its reports and its own CSV are unchanged, and
      the import page is not in the first download (rule 1).
