# Phase 39: Categories, one simple budget and insights in plain words

Goal: people see where their money went, how much of the month's money is left, and whether
this month is going better or worse than usual, with no new step when adding an entry.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 61 (a category row on
the entry form), 62 (the starter list), 63 (where the money left is shown) and 64 (transfers in
the figures) apply: see "Decisions" in `decisions.md`. Three new tables in one step: the next
free local database version and the next free migration number. No package and no picture file
(rule 14). It reuses the memory of notes of Phase 37 and the currency of a book of Phase 38.
Everything is worked out on the device by fixed rules: no model, no network.

Two things are left out on purpose. The cash book gets no repeating entry and no reminder:
Bills, To-do and Subscriptions does that, and 39.8 only points there. And the limit of 39.6 is
the cash book's own: Grocery and Ration keeps its budget (`grocery_months`), and the two are
never added or shared.

This phase touches the Expense Tracker, and a Shop's Cash book tab, which is the same screen
and form. Rule 1 allows what is named here and nothing more: one optional row on the entry form
(39.2), one line on an entry's details, the category in two lists and two papers (39.4), one
line on the home screen when a limit is set (39.6), and the wording of Insights (39.7, 39.8).
An entry with no category, and a book with no limit, are shown exactly as today. `entries` and
`entry_changes` are not touched: a category is not part of an entry's history.

### Parts

Part a is sections 39.1 to 39.4: the tables and categories. Part b is 39.5 to 39.8: the limit
and Insights. 39.9, 39.10 and the acceptance list belong to both. Each part is one conversation
and ends with its own hand-over. Part a was built on 2026-12-30: its three criteria below are
ticked, and the others wait for part b or for two devices. The line that starts part b:
`Implement docs/prompt/phases/phase-39-categories-budget-insights.md, part b`

### 39.1 Tables

All three are made in part a, so the phase raises the version once and has one migration.

- `cash_categories`: a book's list. `id`, `account_id`, `name`, `icon` (a word from a fixed
  list in the code), `sort_order`, `created_at`, `updated_at`, `deleted_at`.
- `cash_entry_categories`: which category an entry has. `id`, `account_id`, `entry_id`,
  `category_id`, and the same three dates. The id is worked out from the entry's id, as
  `GroceryRepository.lineId` is, so an entry has one row on every device and the later change
  wins.
- `cash_limits`: a book's monthly limit. `id` worked out from the account's id, `account_id`,
  `monthly` (0 or more; 0 means no limit), and the same three dates. Used from part b.
- Rules 2 to 4 apply: members read, editors and owners write, as with `entries`.
- A list like `AppDatabase.groceryTables` holds the three and goes into
  `AppDatabase.syncedTables`, the list in `LedgerRepository.deleteAccount` and `_tables`, so
  sync, sharing, deleting an account and backup carry them. A backup made before this phase
  restores. An older app never asks for the tables, shows every entry as today, and may change
  or delete an entry: the row beside it stays.
- Deleting an entry leaves its row, so an entry brought back from "Recently deleted" (Phase
  35) has its category again. Reports read only rows whose entry is not deleted.
- Trap: saving a category alone writes one row in `cash_entry_categories` and nothing else.
  `updateEntry` is not called, or the history would gain a change with nothing in it.
- The privacy texts gain a few words in both lists of `lib/core/legal/privacy_policy.dart`
  ("the categories and monthly limit of a cash book, if you set them"). `web/privacy/index.html`
  is made from it and a test compares the two. The user checks the Play Store form: no new
  kind of data, and nothing about other people.

### 39.2 The category on the entry form (decision 61)

- With decision 61 ticked at its default: one row under the note in `EntryFormPage`,
  "Category (optional)". Empty, it is one quiet line. A tap opens the list of 39.3 as a sheet.
- The memory of notes (Phase 37) also gives the category last saved with a note in this book.
  When the note of a new entry has one, the row shows it with "as last time", for example
  "Food, as last time". The person sees it before saving, and can change it or clear it with
  one tap. It is saved only with the entry.
- Never required. **Save & exit**, **Save & continue** and the keys work as today with the row
  empty. It is not a step of the walkthrough (`expenseGuide`), and no `Spot` key moves.
- A transfer has no category. A line the form cannot change, such as one written by a Shop,
  has none. **Repeat** (Phase 37) carries the category over.
- `EntryDetails` shows one more line, "Category", only for an entry that has one. `EntryTile`
  and the list are not changed.

### 39.3 The list and its starter (decision 62)

- The sheet shows the book's categories as pictures with names, then **New category** and
  **Edit the list**. Editing renames, changes the picture, adds and removes. Two names that
  differ only in capitals are refused: "There is already a Food".
- Removing a category marks it deleted. Its entries go back to having none and are grouped by
  their note again. Nothing else about them changes.
- The pictures are Material icons that the app's icon font already holds: about 30 to choose
  from, named by a word in `icon`. An unknown word shows a plain tag. No colour for a category.
- The starter list is decision 62. Its default is twelve: Food, Transport, Bills, Rent,
  Phone, Health, School, Clothes, Family, Charity, Work, Other.
- Until someone first saves a category in a book, the sheet shows the starter list from the
  code and the book has no rows. On that first save the starter rows are written, with ids
  worked out from the account's id and the name, as `GroceryRepository.starterId` does. Two
  members who start at the same time then make one list, not two.
- Trap: `LedgerRepository.isEmpty` decides whether the walkthrough still shows. The three
  tables are left out of it, as the settings tables are.

### 39.4 Reports and papers by category

- `Analytics.topSpending` groups Cash Out by the note in small letters. It gains the
  categories: an entry with one is grouped by it, an entry without one by its note, as today.
  So "Milk" and "milk 2 litres" become one line, Food, once both are Food.
- "Where the money went" on `InsightsPage` and "Top spending this month" in `SummaryPanel`
  follow. A category line shows its picture. The small "by note" becomes "by category and
  note" when at least one counted entry has a category. With none, both lists are as today.
- With all accounts chosen, categories of the same name in different books are one line.
- `reportCsv` gains a last column, `Category`, and `PdfReport` a column "Category" between
  Notes and Cash In. Each appears only when an entry in that file has a category, so a book
  without categories gives the same file as today. `ReportSection` carries the names.

### 39.5 What the reports show today

- `InsightsPage`: a choice of this account or all accounts, and of 6 or 12 months. Four
  figures: "Spent this month" with "Up 23% on last month"; "Daily average spend"; "Kept this
  month" as a percent of cash in; "Monthly average". Two charts: cash in and out by month, and
  the balance at each month's end. Three lists: "Where the money went" by note, "Spending by
  weekday" and "Largest expenses".
- The other reports of a cash book are Account summary, All transactions, and PDF and CSV.
  Part b changes none of them.
- There is no category, no limit and no sentence anywhere. The comparison sets the month so
  far against the whole of last month, so on the 5th it nearly always says "Down". The four
  figures count a transfer to another book as spending; the lists leave transfers out.

### 39.6 One monthly limit (decision 63)

- One figure for a cash book: what the person means to spend in a month. Set, changed and
  removed on a card at the top of Insights, by an owner or an editor. It has no categories and
  no parts. A new month starts from zero spent, and nothing is carried over.
- Spent is the Cash Out of the calendar month in that book, with transfers left out (decision
  64). With all accounts chosen on Insights, the card is not shown.
- The line: "Rs 6,500 left of Rs 20,000" with ten small blocks, one filled for each full tenth
  spent. Over the limit, all ten are filled and the line reads "Rs 1,200 over the limit of
  Rs 20,000" in the colour of Cash Out. No percent is shown.
- Where it shows is decision 63. Its default: the card on Insights, and one line under
  `PeriodBar` on the home screen that opens Insights. A book with no limit shows neither.
- No message or notification is sent when the limit is near or passed.

### 39.7 Insights in plain words (decision 64)

The sums are new functions in `Analytics`, tested with numbers. Each sentence is one whole
text with placeholders, so Phase 40 can translate it. Amounts are written with `Fmt.money`.

- With decision 64 ticked at its default, the four figures, the limit and every sentence
  below leave transfers out, as the lists already do. The two charts keep them: a balance is
  only true with them.
- A card, "This month in short", above the four figures, with up to three sentences:
  1. Always, when the month has an entry: "In December you received Rs 60,000 and spent
     Rs 45,500. Rs 14,500 is left over." When more went out: "... and spent Rs 65,500. That is
     Rs 5,500 more than came in." Rule: Cash In and Cash Out of the calendar month.
  2. "Most went to Food: Rs 12,400." Rule: the first line of "Where the money went", worked
     out for this month alone. Left out when there is no spending or that line is "No note".
  3. "By this day last month you had spent Rs 41,300. This month is Rs 4,200 more." Or "less",
     or "the same". Rule: Cash Out from the 1st up to today's day number, in this month and
     in the last one; a shorter last month counts to its end. Left out when last month has
     nothing by that day. "More" is in the colour of Cash Out and "less" in the colour of
     Cash In, and the word always stands beside the colour.
- "Spent this month" keeps its amount. Its note changes from "Up 23% on last month" to the
  amount of sentence 3: "Rs 4,200 more than by this day last month".
- "Kept this month" shows an amount in place of a percent: "Rs 14,500", with "Of Rs 60,000
  cash in". When more went out: "Rs 5,500 short". "Daily average spend" and "Monthly average"
  stay.
- One more line, the week: "Last 7 days: Rs 3,100. A usual week: Rs 2,400. That is Rs 700
  more." Rule: Cash Out of today and the six days before, against the Cash Out of the 28 days
  before those, divided by 4. Shown only when the book's first entry is 35 days old or more.

### 39.8 Entries that come back, and days recorded

- A list on Insights, "Comes back every month". Rule: the same note, capitals ignored, in the
  same direction, once in each of the last three whole calendar months, transfers left out.
  A line reads "Rent, about Rs 25,000, around the 5th": the latest amount and its day.
- Under it: "To be reminded of one, keep it in a Bills, To-do and Subscriptions account." and
  a button that opens the person's account of that type, or `addAccount` when there is none.
  Nothing is carried over, no reminder is made here, no entry is ever added by itself, and no
  row is written. Adding one again with one tap is **Repeat** and the chips of Phase 37.
- The last line of the card: "You recorded on 18 days this month." Rule: the days of this
  calendar month that have at least one entry. It is never a streak. Nothing counts or names
  the days missed, and nothing is said when a day passes without an entry.

### 39.9 What the user does, and what a session cannot check

- Ticks decisions 61 to 64. Runs the migration before the build of part a is uploaded.
- On two signed in devices: gives an entry a category on one and reads it on the other; opens
  the same shared book with an app from before this phase and sees every entry and total.
- Reads the sentences of 39.7 in their own book and says whether a person with little schooling
  would understand each. No study has tried these exact sentences, so this reading decides.
- A session cannot sign in or use two devices. The hand-over lists what was not tried.

### 39.10 Tests

Few (rule 9): the upgrade from the version before makes the three tables and keeps every row;
a backup with categories restores, and one from before this phase restores; `topSpending` with
and without categories; the limit with a transfer in the month; each rule of 39.7 and 39.8
with the numbers of the examples; saving a category alone adds no row to `entry_changes`.

### Acceptance criteria

- [ ] An entry is saved with no category in the same taps as today, and its row in `entries`
      is the same. A book where nobody uses categories or a limit looks exactly as before.
- [x] After "Milk" was saved once as Food, a new entry with the note "Milk" shows "Food, as
      last time"; one tap clears it; the entry is then saved with none.
- [x] With Milk 120 and "milk 2 litres" 250 both Food, "Where the money went" shows one line,
      Food, Rs 370. With no category on either, it shows two lines, as today.
- [x] The CSV and the PDF of a book with categories have a Category column; those of a book
      with none are the same files as before this phase.
- [ ] A category set on one device shows on another, for an editor and for a viewer. An app
      from before this phase shows the same entries, totals and balance.
- [ ] Limit 20,000, Cash Out 13,500 this month and a transfer out of 5,000: the line reads
      "Rs 6,500 left of Rs 20,000" with six blocks filled. With Cash Out 21,200 it reads
      "Rs 1,200 over the limit of Rs 20,000". A Grocery and Ration budget is unchanged.
- [ ] Cash In 60,000 and Cash Out 45,500 in December give sentence 1 with "Rs 14,500 is left
      over". With 41,300 spent by the same day of November, sentence 3 says "Rs 4,200 more".
- [ ] Rs 3,100 in the last 7 days and Rs 9,600 in the 28 days before give "A usual week:
      Rs 2,400. That is Rs 700 more." A book 20 days old shows no week line.
- [ ] No percent is left in the four figures. No screen shows a streak or a count of days
      missed. Rent saved in three months running is listed, and no entry is added by itself.
- [ ] The hand-over gives the Android download before and after (rule 14).
- [ ] `entries` and `entry_changes` hold the same rows as without this phase, and the Expense
      Tracker and every type are otherwise unchanged (rule 1).
