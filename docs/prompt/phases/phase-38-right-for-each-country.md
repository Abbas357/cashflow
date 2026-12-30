# Phase 38: Right for each country

Goal: the clock, the week, the year, the currency and phone numbers are written the way each
country writes them, and a book can keep its own currency on every device. The words of the
app stay English.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 59 (totals of books in
different currencies) and 60 (the week for new installs) apply: see "Decisions" in
`decisions.md`. Decision 17 holds: nothing here follows a country's tax law. No exchange rate is
fetched, stored or asked for: as with the prices of decision 18, no figure comes from anywhere
but the person. Part a needs no table. Part b adds one: the next free local database version and
the next free migration number. No package. What each country writes was read on 2026-12-28 in
the Unicode data:
https://github.com/unicode-org/cldr/blob/main/common/supplemental/supplementalData.xml

This phase touches the Expense Tracker and, through `Fmt`, how every type writes an amount and
a time. Rule 1 allows what is named here and nothing more. An install that exists keeps every
format it shows today (38.2). A book with no currency of its own behaves exactly as today
(38.7). Amounts are stored as now.

### Parts

Part a is sections 38.1 to 38.6: formats on one device. Part b is 38.7 to 38.9: a currency for
a book. 38.10, 38.11 and the acceptance list belong to both. Each part is one conversation and
ends with its own hand-over. Part a was built on 2026-12-30: its six criteria below are ticked, and
the others wait for part b. The line that starts part b:
`Implement docs/prompt/phases/phase-38-right-for-each-country.md, part b`

### 38.1 Where it stands

- **Money.** `Fmt.money` writes the sign, the symbol, a space and the number: the symbol is
  always in front. With "Always show decimals" off, which is the default, decimals show only
  when an amount has them, at most two. So the currencies with no decimals in the Unicode data
  (AFN, IQD, IDR, MMK, UGX, GNF, XOF, COP and others) are already written right.
- **Currencies.** `currencies` in `lib/core/utils/currencies.dart` has 63. The kyat of Myanmar
  (MMK), the franc of Guinea (GNF) and the West African franc (XOF: Ivory Coast, Senegal, Mali,
  Burkina Faso, Benin, Togo, Niger, Guinea-Bissau) are missing, though people there use the
  app. A first start there falls back to the language setting's region, then to dollars.
- **Clock.** `Fmt.time` and `Fmt.stamp` are 12 hour with AM and PM, fixed. The six
  `showTimePicker` calls follow the phone's own setting, so a picker and the time beside it
  can disagree. The Unicode data prefers 24 hours in Indonesia, Afghanistan, Nigeria, Nepal,
  Kenya, Uganda, Myanmar, the United Kingdom and most of the world, and 12 hours in Pakistan,
  India, Bangladesh, Colombia, Egypt, Iraq, Saudi Arabia and the Philippines.
- **Dates.** `Fmt` writes the day, the month by its English name and the year ("28 Dec 2026").
  No country can misread that, so dates do not change. Other calendars are not in this phase.
- **Week.** `SettingsController.weekStart` is Monday unless changed. The Unicode data starts
  the week on Sunday in Pakistan, India, Bangladesh, Nepal, Indonesia, the Philippines,
  Myanmar, Kenya and Colombia, and on Saturday in Afghanistan, Iraq and Egypt. `Period` uses it
  for Weekly and Bills for its month (`MonthView`).
- **Year.** `Period.bounds` makes Yearly the calendar year. There is no other year.
- **Phone.** `whatsappNumber` in `lib/ui/people/send_reminder.dart` adds a country code only in
  Pakistan, through `normalizePhone` and its fixed 92. Anywhere else a number saved as
  098765 43210 gives no number, and WhatsApp asks who to send to. About 37 places open that
  sheet (`showSendReminder`, `showSendReminders`).
- **One currency for a device.** `SettingsController` keeps the currency in the device's own
  settings, which do not sync. Two members of a shared book each see their own symbol, and
  someone with a book in dirhams and a book in rupees sees one symbol on both.

### 38.2 Who gets a new default

The week and the clock each follow one rule:

- A saved value wins.
- With none saved, an install that was welcomed before (`onboarded`) is exactly as today: the
  week from Monday, times in 12 hours, and time pickers that follow the phone.
- With none saved, an install not yet welcomed shows its country's values. The country is the
  one `currencyInfo` already uses: the detected one, else the region of the language setting.
  The welcome popup (`showWelcome`) writes them down when it is saved, where it calls
  `keepCurrency()`, so a country found later moves nothing.
- The values sit in a small constant table in the code, made from the Unicode data: for each
  country its first day and its clock. No package, and no file is fetched.

### 38.3 Money

- `currencies` gains MMK, GNF and XOF with their countries, so a first start there picks them.
  The kyat's symbol is "K" in the Unicode data. The symbols of the two francs and the grouping
  of the kyat are to check when the phase starts. The two francs group the French way
  (`NumberGrouping.spaceComma`).
- A new row in Settings, group "Numbers": **Symbol**, "Before the amount" or "After the
  amount". Before is the default for everyone. In the Unicode data the place follows the
  language, not the country: English, Urdu, Hindi and Indonesian write it before, and French,
  Spanish, Russian and Arabic after. So before is right while the app is English, and a
  language of Phase 40 or later brings its own default:
  https://github.com/unicode-org/cldr/tree/main/common/main
- Only `Fmt.money` changes for it: "Rs 1,500" becomes "1,500 Rs". In an amount field the
  symbol stays in front as a label; the 46 places in 39 files that set it are not touched.
- **Three decimals are left out.** Five currencies of the list have three (KWD, BHD, OMR, JOD,
  TND), and a third decimal is rounded away on saving. It cannot be kept: the cloud column
  `entries.amount` is `numeric(16, 2)` and `entries` is frozen (rule 1), so the device and the
  cloud would disagree. The switch "Always show decimals" and the rounding to two stay.

### 38.4 The clock

- A switch in Settings, group "Numbers", beside "Week starts on": **24 hour clock**. A new
  install gets its country's clock (38.2). `Fmt.time` and `Fmt.stamp` follow the saved value:
  five past three in the afternoon is "03:05 PM" or "15:05".
- Once a value is saved, the six time pickers follow it too, with no change of their own: set
  `alwaysUse24HourFormat` once, where `CashFlowApp` in `lib/app.dart` builds
  `MaterialApp.router`. With none saved they follow the phone, as today.
- The name of a backup file keeps its own fixed pattern.

### 38.5 The week and the year

- **Week.** With decision 60 ticked at its default, a new install starts the week on its
  country's day. Settings offers Monday, Saturday and Sunday, as today. The Maldives, the one
  country that starts on Friday, keeps Monday.
- **Year.** A new row in Settings: **Year starts in**, a month, January for everyone. It is
  not set from the country: when a tax year starts is tax law (decision 17).
- `Period.bounds` and `Period.label` take the month as they take `weekStart`. With July, the
  year around 28 Dec 2026 is 1 Jul 2026 to 30 Jun 2027, and its label is "Jul 2026 to Jun
  2027". With January the label stays "2026".
- Everything that builds a `Period` follows: the cash book (`LedgerController.period`,
  `PeriodBar`), All transactions, PDF and CSV, and the reports of the types through
  `ReportPeriodBar` in `lib/ui/reports/type_report.dart`. The Shop's "This year" in
  `lib/ui/shop/overview_view.dart` works its year out by itself and moves to the same rule.
  With January, all of them are as today.

### 38.6 Phone numbers

- A second constant table: for each country of the currency list, its calling code and the
  digit a local number starts with, if any. Read on 2026-12-28 in Google's phone number data:
  https://github.com/google/libphonenumber/blob/master/resources/PhoneNumberMetadata.xml
  A leading 0 is dropped in Pakistan 92, India 91, Bangladesh 880, Afghanistan 93, Iraq 964,
  Indonesia 62, Myanmar 95, Uganda 256, Nigeria 234, Kenya 254, Nepal 977 and Colombia 57.
  Ivory Coast 225 and Guinea 224 have none: in Ivory Coast the 0 is part of the number.
- `whatsappNumber`: a number with + or 00 is used as it is, as today. Otherwise that first
  digit is dropped if the number starts with it, and the code goes in front. A country that is
  not in the table adds nothing, as today.
- A new row in Settings: **Phone numbers are from**, for example "Pakistan (+92)". It starts
  as the detected country (`SettingsController.country`) and the person can correct it.
- Trap: a number typed with the code but no plus, such as 923001234567. When the digits start
  with the country's code and are eleven or more, no second code is added. The sheet already
  shows the number it will use before anything is sent; that stays.
- This is the one change that reaches installs that exist, outside Pakistan: it mends a fault
  and no format the person chose. `normalizePhone` keeps its 92: its other caller is
  `LedgerRepository.invite`, which no screen uses now. Phase 45 builds its links on this.

### 38.7 A currency for a book

- New table `account_currencies`, made like `account_types` (`_createAccountTypes` in
  `lib/data/db/app_database.dart`, with `_outboxTriggers`): `id`, `account_id` (one row for
  an account), `code` (three capital letters), `symbol` (what is shown), `created_at`,
  `updated_at`, `deleted_at`. The id is worked out from the account's id, as
  `GroceryRepository.monthId` is, so two devices make the same row. Rules 2 and 3 apply.
- Members read the row. Only the owner writes it, as with `account_types`: it belongs to the
  account like its name. This is the one departure from rule 4. In `CloudSync` the table
  joins the three that only an owner uploads (`_push`, `_toCloud`).
- It goes into `AppDatabase.syncedTables`, the list in `LedgerRepository.deleteAccount` and
  `_tables`, so backup and restore carry it. Trap: `LedgerRepository.isEmpty` decides whether
  the walkthrough still shows; a currency row must not count there.
- **No row, no change.** An account with no row, or with a row marked deleted, uses the
  device's currency exactly as today. The app never makes a row by itself, not for accounts
  that exist and not for a new one. An older app never asks for the table.
- Where it is set: **Currency** in an account's menu on `AccountsPage`, for the owner, for
  every account type: "Same as this device", or one from the list of `CurrencyPicker`. Trap:
  `CurrencyPicker` writes into the settings today; here it must hand the choice back.
  Settings then says under its own Currency: "For books with no currency of their own."
- While a book with a row is open, `Fmt.currency` is that book's symbol. One place decides it
  (the open book's row, else the device's), when the open account changes and when a sync
  brings a row. `SettingsController` must not set it back. Number grouping, the clock and the
  rest stay the reader's own.
- Trap: texts made for a book that is not open, which are the reminders built through
  `dueSources` and the push text in `CloudSync`. `Fmt` needs a way to write in another book's
  currency for one call, without touching the 1,268 calls of `Fmt.money`. The plan says how.
- `lib/core/legal/privacy_policy.dart` gains a few words where it lists what is stored in the
  cloud ("each account's currency if you set one"); `web/privacy/index.html` is made from it.
  The user checks the Play Store form: no new kind of data is collected.

### 38.8 Screens that show more than one book (decision 59)

Books in different currencies are never added together, and no rate is asked for. With every
book in one currency, which is everyone today, each screen below is exactly as today.

- The account switcher (`showAccountSwitcher`) and the Activity log: each amount in its
  book's currency.
- `AccountSummaryPage`: each card in its book's currency. "Net balance across N accounts"
  follows decision 59. Its default: one line for each currency, "Rs 12,000" and "AED 300".
- PDF and CSV (`ReportsPage`): the 'Total' row of `PdfReport._summaryTable` follows decision
  59 too. `reportCsv` gains a `Currency` column only when the chosen books differ.
- `InsightsPage` and `AllTransactionsPage` with all accounts: sums and charts take the books
  in the open book's currency and say how many are left out.
- Papers need no change of their own: `PdfReport`, `reportCsv` and every type's paper (`Pdf`
  in `lib/ui/reports/pdf_door.dart`) write amounts, dates and times through `Fmt`.

### 38.9 Money between books

- **Transfer money** (`lib/ui/transfer/transfer_page.dart`) offers only books in the currency
  of the book the money leaves. Between two currencies the person writes a Cash Out in one book
  and a Cash In in the other, each with its own amount.
- The tick "Also record in a cash book" (decision 16): each type's list of cash books, such as
  `BillsController.cashBooks`, leaves out a book whose currency differs from the account's.
- Nothing changes in either while no book has a row.

### 38.10 What the user does, and what a session cannot check

- Ticks decisions 59 and 60. Runs the migration of part b before its build is uploaded.
- On a phone: sets the phone's region to India, installs fresh and reads the week and the
  clock; sends one reminder by WhatsApp to a number saved without a code.
- With two signed in devices: sets a book's currency on one and reads it on the other.
- A session can do none of these three. The hand-over says so.

### 38.11 Tests

Few (rule 9): the upgrade from the version before makes the table and keeps every row;
`Period` with a year from July, and from January as today; `whatsappNumber` for the examples
below; a total of two currencies is two lines and never one sum; an install with `onboarded`
set and nothing saved keeps Monday and 12 hour times.

### Acceptance criteria

- [x] An install that exists shows every amount, time, week and year as before the update.
- [x] A fresh install with the country India starts its week on Sunday with a 12 hour clock;
      with Indonesia, on Sunday with a 24 hour clock; with Myanmar its currency is the kyat.
- [x] With **Symbol** set to after, Rs 1,500 reads "1,500 Rs" on the screen and in a PDF.
- [x] With **24 hour clock** on, an entry of 3:05 in the afternoon reads "15:05" in the list,
      in the PDF and in the CSV, and the time picker has no AM and PM.
- [x] With **Year starts in** July, Yearly on 28 Dec 2026 holds 1 Jul 2026 to 30 Jun 2027.
- [x] WhatsApp opens with 919876543210 for "098765 43210" in India, with 2250712345678 for
      "07 12 34 56 78" in Ivory Coast, and with 923001234567 for "0300 1234567" in Pakistan.
- [ ] A book set to AED shows "AED" on every device that syncs it, whatever the device's own
      currency. A book with no row shows the device's currency, as today.
- [ ] With a book at Rs 12,000 and a book at AED 300, Account summary shows two lines and
      never 12,300. **Transfer money** from the rupee book does not offer the dirham book.
- [ ] An app from before this phase syncs the same account, shows its own currency and loses
      nothing. A backup made before this phase restores.
- [ ] Nothing is fetched, and the app holds no exchange rate. The hand-over
      gives the Android download before and after (rule 14).
- [ ] No amount is stored differently, and the Expense Tracker and every type are otherwise
      unchanged (rule 1).
