# Phase 44: Today, across all books

Goal: one page answers "what needs me today, and will I be short": the cash in hand and what is
due from every account, in one list. Search finds an entry, a person or an invoice in any account.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 81 (where Today lives)
and 82 (a note at the end of the day), in `decisions.md`, are ticked before part a starts.
Decision 16 is followed, not changed. Part a needs no table and no migration. Part b needs one
new table, the next free local database version and the next free migration number. Reuses the
reminders (Phase 4 and after), "Can I afford it" (Phases 25 and 30), `CashBookChoice` (Phase
19), the menu search (Phase 16), the currency of each account (Phase 38), hidden amounts (Phase
36) and the translated texts (Phase 40).

What changes for the Expense Tracker, and nothing else (rule 1): its menu gets the row Today, as
every type's menu does; the menu search also finds entries, people and invoices; Settings gets
the reminder times and the note. The cash book's screen, entry form, reports and start are not
touched, and the app still opens on the account it was left on.

### Parts

Part a is sections 44.1 to 44.3, the Today page. Part b is 44.4 and 44.5, search and the tick.
Each part is one conversation and ends with its own hand-over. The line that starts part b:

`Implement docs/prompt/phases/phase-44-today.md, part b`

### 44.1 What each type gives

- The app already gathers what is due: `dueSources` (`lib/services/due_sources.dart`) maps a
  type to a function in its book in `lib/state/` that returns `DueItem`s, and `Reminders`
  (`lib/services/reminders.dart`), started in `lib/boot.dart` after the first screen, turns them
  into notifications. No screen lists them: the bell lists changes made by others.
- Today works out no due day and no amount: it shows what each type's own book says. A `DueItem`
  has a key, a day, the account's name, the words to say and, for things to do, an address. It
  gets three fields that may be left empty: the account's id, the amount, and whether it is to
  pay or to collect. Each type fills them with the figure it already puts in its words.

| Type | What Today gets (the function today) | Amount |
| --- | --- | --- |
| Expense Tracker | Its balance, as cash in hand | |
| Shop | Its balance, as cash in hand; a sale or purchase on credit with a due day (`shopDue`) | What is left: to collect from a customer, to pay to a supplier |
| Debt Tracker | Each loan with a due day (`debtsDue`) | What is left: to collect or to pay |
| Savings Goal | The days to save (`savingsDue`) | None |
| Committee | Each round not paid in full: the late ones and the next (`committeeDue`) | What is missing, to collect |
| Bills, To-do and Subscriptions | Each bill's next due day (`billsDue`); each thing to do that has a day (`todoDueOf`) | A bill: its amount, to pay. A thing: what is left, to pay for Buy and Pay, to collect for Collect, none for Other |
| Rent and Tenants | Each tenancy's oldest unpaid month, or the next (`rentDue`) | What is left, to collect |
| Fee Collection | Each due day, with who has not paid (`feesDue`) | The sum left, to collect |
| Staff and Salary | Each pay day, with who is to be paid (`staffDue`) | The sum, to pay |
| Invoices | Each invoice still owing (`invoicesDue`) | Its balance, to collect |
| Bookings and Rentals | A booking that starts tomorrow, a thing due back, a booking returned and not paid (`bookingsDue`) | The last only: its balance, to collect |
| Clinic | A patient's next visit (`clinicDue`) | None |
| Bus Fare | A trip with seats reserved and not paid (`busDue`) | None |
| Tailor | Each open order's delivery day, and its trial (`tailorDueOf`) | None |
| Instalment Plans | What I collect, one line a day; what I pay, each plan's late and next instalment (`instalmentsDueOf`) | The sums, to collect; what is left, to pay |
| Group Expenses, Grocery and Ration | Nothing: neither has a due day | |

- 14 of the 17 types give something due, each only as far ahead as it looks today (Fee
  Collection: this month and the next; Instalment Plans: 31 days). Today looks no further. What
  is late it shows in full, however old: unpaid fees of months before, a pay day gone by, every
  unpaid day of a bill, a booking never handed over. Rent of this month is not late before its day.
- Every source skips an account the person can only view, and a thing to do whose reminder is
  off. Each source gets one way to be asked "for Today", which gives those too. `Reminders`
  asks as before and does not read the new fields, so no reminder changes.
- Trap: a paused or ended bill is in no source and stays on its own screen. Do not write a
  second way of reading any type's tables for Today.

### 44.2 The Today page

- Its address is `/today`, in `Routes` and the router (`lib/core/routing/app_router.dart`). It is
  loaded as its own part (`Part` in `lib/ui/parts.dart`, as the report pages are), with its
  reading in `lib/state/`, so the first download does not grow (Phase 15).
- Where it is reached is decision 81. By its default it is the first row of the menu
  (`menuFor` in `lib/ui/navigation/menu_items.dart`) for every type, and in the menu search.
  If the user chooses the first screen: `homeRedirect` sends the start to `/today` only when an
  account gives something due. With cash books only, the app opens and reads as it does today.
- **Cash in hand.** The balance of every cash book (a type with `cashBook`: Expense Tracker and
  Shop) from `LedgerRepository.accountTotals`, each book on its own line, the sum above, and
  today's Cash In and Cash Out under it. Books in different currencies are summed apart, as
  Phase 38 shows totals. They are never added together.
- **Due.** Four groups: Late, Today, Next 7 days, Next 30 days; with none, "Nothing is due in
  the next 30 days". A row shows the type's icon (`TypeIcon`), the account's name, the type's
  own words (`DueItem.say`) and the amount, in the colour of money in or out (`context.cash`).
  Each group has its sums to pay and to collect.
- **Short or not.** When what is to pay, late and in the next 7 days, is more than the cash in
  hand, one plain line says so. Example: cash in hand 12,000; a bill of 5,000 late; salaries of
  13,500 in 4 days; rent of 9,000 to collect in 2 days. The line reads "To pay in the next 7
  days: 18,500. Cash in hand: 12,000. Short by 6,500." and under it "To collect by then: 9,000".
  Money to collect is never added to the cash: it may not come. An amount in another currency
  than the cash is left out of the line, and the line says so.
- **Can I afford it** is a link, not a second box. It opens the Bills, To-do and Subscriptions
  account, where the box is (`AffordRow`, which after Phase 30 counts bills too); with several,
  the person chooses one. With none it offers to add such an account.
- A tap on a row opens its account (`openAccount`). Where the row has an address the thing itself
  opens, through `openThing` (`lib/state/open_thing.dart`); today only things to do have one.
  This phase gives an address to a row that stands for one thing (a loan, a bill, a tenancy, an
  invoice, a booking, an order, a plan I pay) and makes that type's main screen read `openThing`
  as the to-do screen does. A row that stands for a whole day opens the account.
- It reads when it opens and when the books change (`LedgerController.revision`), only the types
  that have an account. A type that cannot be read is left out with one line. On a phone the
  cash in hand is above the groups, on a desktop beside them. Where Phase 36 is built, Today
  hides amounts when its switch is on.
- Nothing on Today writes. A viewer sees the rows of an account shared with them, and what they
  may do there is decided on the account's own screen, as now.

### 44.3 Reminder times, and a note at the end of the day

- The hours are fixed in `Reminders.times` today: 10:00 the day before, 9:00, 13:00 and 18:00 on
  the day, 10:00 on the days late and for a nudge. Settings, under Reminders, gets **Reminder
  times**: Morning, Midday and Evening for the day itself, of which Midday and Evening can be
  switched off, and one time for the rest, kept in `SettingsController`. The defaults are
  today's hours, so nobody's reminders move. A thing to do keeps its own time (`DueItem.at`).
- By the default of decision 82: **A note at the end of the day**, off until the person turns
  it on, at a time they pick (21:00 at first). It says "Today: in 4,200, out 3,100", over all
  cash books, or "Nothing was written today". It is planned through `Reminders`, so it is
  written again whenever the books change; in a browser it is said only while the page is open.
  With Phase 36's hidden amounts on it says "Your totals for today are ready". It is not a
  reminder to write entries, and nothing counts days in a row.
- Asked for by the user on 2027-01-02, while part a was built: **Remind me to track my
  expenses**, on Android, at 13:00 at first, when the app was not opened for three days, then
  every three days, ten times at most. It is on for everyone and can be turned off. Opening the
  app puts it off for three more days.
- Both notes are set by the phone itself, as the reminders are. No server sends them.

### 44.4 Search across all books (part b)

- The menu search (`lib/ui/navigation/menu_search.dart`) finds the open type's pages, Cash In
  and Cash Out, light or dark, and accounts by name. From two letters on it also finds entries
  of every cash book, by note or amount, newest first; people of every account (`people`), by
  name or phone; and invoices, by number or customer.
- A tap on an entry opens its account with the note in its search and the period on All
  (`LedgerController.applyQuery`). A tap on a person opens the account, and the person where
  the type's screen reads `openThing`. A tap on an invoice opens the invoice.
- Written as plain queries in `LedgerRepository`, at most 20 results of each kind, so that no
  type's part is fetched to search and a book of 10,000 entries stays quick. It searches after a
  short pause in typing. Each result names its account. Only the device is searched, which
  holds what the person may see.

### 44.5 "Also record in a cash book" where it is missing (part b)

- The tick is there for Bills, Staff, Invoices, Grocery, Bus Fare, Tailor, Instalment Plans,
  things to do, and the payments of Bookings and of Clinic: their rows have an `entry_id`. It
  is added with `CashBookChoice` (`lib/ui/dues/cash_book_choice.dart`), off unless ticked, to:

| Type | Where | Line |
| --- | --- | --- |
| Rent and Tenants | Collect rent (`rent_payments`) | Cash In |
| Rent and Tenants | A cost of a unit (`rent_costs`) | Cash Out |
| Fee Collection | Collect fee (`fee_payments`) | Cash In |
| Clinic | A cost (`clinic_costs`), a payment to a doctor (`clinic_payouts`) | Cash Out |
| Bookings and Rentals | A deposit taken (`booking_payments`, kind `deposit`) | Cash In |
| Bookings and Rentals | A deposit given back (kind `deposit_back`) | Cash Out |

- `booking_payments` has `entry_id` already. The other five tables have none and no column is
  added to a table that exists, so one new synced table, `cash_book_links`, holds the link:
  `id`, `account_id` (the account of the payment), `source` (the payment's table), `source_id`,
  `entry_id` and the usual stamps. Its policies mirror `entries`. It joins
  `AppDatabase.syncedTables` and the backup list in `LedgerRepository`.
- The payment, the line and the link are written in one transaction. Example: collecting rent of
  25,000 with the tick writes one Cash In line of 25,000 in the chosen cash book, with the
  tenant and the month in its note. Taking the payment back takes the line away too. A line
  deleted in the cash book leaves the payment, which then says so
  (`LedgerRepository.entryAccounts`). A deposit that is kept writes no line.
- Trap: an older version of the app does not know the new table, so a payment taken back there
  leaves its line in the cash book. The hand-over says so. Debt Tracker, Savings Goal, Committee
  and Group Expenses get no tick in this phase.

### 44.6 Help, privacy, and what a session cannot check

- A topic Today in `lib/ui/help/how_to_use_page.dart`; the page in `test/screenshots_test.dart`
  at a phone and a desktop size, with and without anything due; `README.md`.
- Nothing new is stored about anyone and nothing is sent, in either part: the privacy texts and
  the Play Store form do not change.
- A reminder at a changed time, the note and a tap on either need a real Android phone: the
  user tries them. For part b the user runs the new migration in Supabase.

### 44.7 Tests

- Part a: for each type with an amount in 44.1, its item carries the figure and the side its
  book gives; the example of 44.2 gives "Short by 6,500" and 9,000 to collect; two currencies
  are not added; an account that can only be viewed is in Today's list and has no reminder;
  with the default times `Reminders.times` gives the hours it gives today.
- Part b: the database upgrade; each row of 44.5 with the tick writes one line of the right
  amount and kind, and taking it back removes the line; with the tick off nothing is written.

### Acceptance criteria

- [x] Today lists what is late, due today, in 7 days and in 30 days from every type of 44.1,
      with the type's own words, and a tap opens the account or the thing.
- [x] With 12,000 in the cash books and 18,500 to pay within 7 days, the line says "Short by
      6,500"; 9,000 to collect is shown apart and not added. Can I afford it opens Bills, To-do
      and Subscriptions, and Today has no box of its own.
- [x] Someone who can only view an account sees its rows in Today and gets no reminder for it.
      With the reminder times left alone, every reminder comes when it came before.
- [x] `main.dart.js` grows only by the menu row and the address (and the reminder times and the
      two notes, which start with the app), and the hand-over says by how much. Opening the app on a cash book reads nothing it did not read before.
- [x] Part b: search finds an entry of a cash book that is not open, a person and an invoice,
      and a tap opens each.
- [x] Part b: rent of 25,000 collected with the tick is one Cash In line of 25,000, taken away
      when the payment is taken back. Without the tick the cash book is not written. A database
      from before the phase upgrades, and a backup from before it restores.
- [x] The cash book's screen, entry form and reports, and every type's own screens and
      reminders, are unchanged but for what this file names (rule 1).
