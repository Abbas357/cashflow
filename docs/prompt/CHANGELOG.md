# Changelog

One short section per finished phase: what later phases can rely on, and what was left open. It
records only what still stands; the full story is in `git log`. Phase status is in `Prompt.md`.

## Phase 44, part b: Search across all books, and the tick that writes the cash book (2027-01-02)

44.4 and 44.5. One table (`cash_book_links`), local version 25, migration `0033_cash_book_links.sql`, no package. It closes
Phase 44. What later phases can rely on:

- **`CashBookLinks`** (`lib/data/repositories/cash_book_links.dart`) writes the payment, its cash book line and the link in one
  transaction, for a payment whose table has no `entry_id`: `write`, `takeBack`, `follow` (a payment that was changed) and
  `bookOf`. A new payment that needs a tick uses it with its table's name as `source`. For fees the source id is the receipt.
- **`CashBookLines`** (`lib/state/cash_book_lines.dart`) is the same for a controller: `linked` says in which cash book a
  payment's line is and whether it was deleted there, `linkedElsewhere` that it is in a book that is not on this device.
- **`CashBookPick`** (`lib/ui/dues/cash_book_choice.dart`) is what a form holds for the tick. It starts as the last payment of
  that kind was left: on with the same cash book, or off. The first time it is off.
- **A deposit given back** starts ticked only when the whole deposit went into one cash book. Of a part, more would come out
  than went in, so the person decides.
- **Deleting a tenant, a unit or a member** leaves the lines in the cash book, as what was received was received. The question
  says so when there are any.
- **`LedgerRepository.find`** is the search: entries by note or amount, people by name or phone (with 0 or the code of the
  country, whichever way it was saved), invoices by number or customer, 20 of each. 30,000 entries take under 30 ms.
- **`showThing`** of Rent, Invoices, Bookings, Tailor, Instalment Plans and Bills also takes the id of a person. A type that gets
  a screen for one person joins `_opensThings` in `menu_search.dart`. The other types open their account only.
- **The search box of a cash book** follows `LedgerController.search` when it was set elsewhere.
- **Known**: an app older than this one that takes a payment back leaves its line in the cash book.
- **Android download**: 22.27 MB (22,266,949 bytes) after 22.23 MB (22,226,075 bytes), 41 KB more; 45.35 MB on the phone
  after 45.22 MB.
- **Web**: `main.dart.js` 5,048,626 bytes after 5,036,274 (1,466,134 packed after 1,462,832), `main.dart.wasm` 5,066,080
  after 5,043,094. Searching fetches no part of a type.
- **Tests**: `test/cash_book_links_test.dart` (6) and `test/menu_search_test.dart` (1).
- **Checked**: pictures of the search, the forms with the tick, a receipt and a payment at 320, 412 and 1500 wide, light and dark; the release web
  build in Chromium (rent collected with the tick, found by the tenant and by the amount, and deleted again); the migration
  twice on a local Postgres after all the others, as owner, editor, viewer and stranger.
- **Not tried**: a real phone, the live Supabase project, and a shared account on two devices. The steps are in
  `docs/checklists/`: `whole-app.md`, `rent.md`, `fees.md`, `clinic.md` and `bookings.md`.

## Phase 44, part a: The page Today, reminder times and two notes (2027-01-02)

44.1 to 44.3. No table, no migration, no package, no new local version. Decisions 81 and 82 with their defaults, and a second
note the user asked for while this was built. Part b is above. What later phases can rely on:

- **One question to each type's book.** A `DueSource` takes `ask`: `DueAsk(today: true)` is Today, the default is the
  reminders. For Today a source also gives accounts that can only be viewed and things whose reminder is off, and fills
  `DueItem.account`, `amount`, `side` and `address`. A new type that has due days fills them too. `Reminders` reads none of these.
- **Today and the reminders may differ on purpose.** Today says a sum once: a salary carried into the next month, two late
  instalments of one person, and rent of this month before its day are not counted twice or too early. It shows all that is
  late, however old; the reminders say what they said before.
- **`TodayBook.of`** (`lib/state/today.dart`) makes the groups, the sums, the cash in hand and the line that says short, from
  plain values. Currencies are kept apart by `LedgerController.byCurrency`. `inAndOut` leaves out money moved between two of
  the books it is given.
- **`openAccount`** (`lib/ui/navigation/open_account.dart`) is the one way to an account or a thing in it, for a tap on a
  notification and for Today. Seven types besides the things to do open a thing by its address, through the mixin
  `OpensThing`. A page of a single thing that is pushed needs the route name `thingPageRoute`, or it stays on top of the next one.
- **Times** are `SettingsController.reminderTimes`; the defaults are the hours from before.
- **Notes of the app itself** go through `Reminders` and `Notifier.schedule(notes:)`, with ids after the 48 of the reminders.
  The day note is planned for 7 evenings and written again whenever the books change. On a later evening a signed in phone
  says only that the totals are ready, since another device may have written. The track note is planned from the last time
  the app was opened, ten times, three days apart.
- **No server sends them.** They are local notifications, as the reminders are. In a browser the day note comes only while the
  page is open, and the track note does not exist there.
- **Android 13 and later**: a person with only a cash book was never asked to allow notifications. They are asked once now,
  after something was written.
- **Android download**: 22.23 MB (22,226,075 bytes) after 22.15 MB (22,146,632 bytes), 79 KB more; 45.22 MB on the phone
  after 45.48 MB.
- **Web**: `main.dart.js` 5,036,274 bytes after 5,026,945 (1,462,832 packed after 1,460,011), `main.dart.wasm` 5,043,094
  after 5,030,346. The page is a part of its own (`todayPart`), and the day note is fetched only once it is on.
- **Tests**: `test/today_test.dart`, 7 tests. One test of the backups has a taller window, because Settings is longer.
- **Checked**: pictures of Today at 320, 412, 1100 and 1500 wide, light and dark, empty, with something due in 14 types and with hidden amounts, a tap
  on a row of seven types at phone and desktop width, Settings and its times; the release web build in Chromium.
- **Not tried**: a real Android phone. The steps are in `docs/checklists/whole-app.md`.

## Phase 45: Payment details on papers and reminders (2027-01-01)

Built before Phase 44, as the user asked. A business writes once how it wants to be paid, and its reminders, invoices, receipts
and statements carry it while something is owed. One table (`pay_details`), local version 24, migration
`0032_pay_details.sql`, no package. Decisions 83 to 86 with their defaults. What later phases can rely on:

- **`PayDetails`** (`lib/data/models/pay_details.dart`) is the lines and the text of the payment code. It is read with the
  account (`Account.pay`). `LedgerController.payOf(accountId)` gives it, always by the id of the account, never the open one.
  `setPay` is refused for anyone but the owner, on the device and by the table's policies.
- **`withHowToPay(message, pay)`** (`lib/state/how_to_pay.dart`) is the one place that adds "How to pay:" to a message. Each type
  passes null when its message asks for no money: a trial at the tailor's, a book to get back, a month that is paid.
- **On papers**: `howToPay` of `MoneyReceipt`, `InvoicePaper`, `CustomerStatement` and `BookingPaper` is null unless something
  is owed, and the sheets have a `SheetPay` part. `payBlock` draws it in a PDF and `PayBlock` on the screen.
- **The code is its text, to the letter.** `CameraScanner` has `exactQr`: only QR codes, and nothing trimmed. A code is drawn 28 mm
  wide, and 38 or 48 when its text is long, since its squares would be too small to read.
- **A receipt with the block may take a second page**; one without it is drawn by the same code as before.
- **The page** is a part of its own (`payPart`) with its own set (`payWords`). `payMenuItem` is its row in a three dot
  menu, and `PayMenu` the whole menu of a type that had none. Bills and Instalment Plans now show theirs to viewers too.
- **The box of a reminder** shows 10 lines in place of 6.
- **Privacy**: a section "Your payment details" in both texts.
- **The data safety form**: Google calls "Information about a user's financial accounts" User payment info, under Financial
  info. Its page does not name a bank account number, so this line is a reading of it.
- **Android download**: 22.15 MB (22,146,632 bytes) after 22.12 MB (22,123,798 bytes), 23 KB more; 45.48 MB on the phone
  after 45.42 MB.
- **Web**: `main.dart.js` 5,026,945 bytes after 5,024,583 (1,460,011 packed after 1,459,559), `main.dart.wasm` 5,030,346
  after 5,032,552.
- **Tests**: the code letter for letter through the table and a backup, the refusal of an editor and a viewer, the upgrade
  from version 23, and the block on a message and a receipt; a thing to collect without money gets none.
- **Checked**: 56 PDFs (receipt, invoice, statement, booking, shop, sheets on A5 and a roll) with four codes, one with a space at each
  end, one in Urdu and Japanese, one of 1,000 characters: a scanner read back every one letter for letter. 14 papers without
  details are the same to the pixel as before. The migration run twice on a local Postgres after 0001 to 0031: an editor,
  a viewer and a stranger cannot write, members read, a stranger reads nothing. Pictures of the page, its menu and a
  reminder at phone and desktop width, light and dark. The release web build in Chromium, as JavaScript (390 and
  1440 wide) and as WebAssembly (390): an invoice made by the build before reads the same after the update, and the details
  are saved, are there after a reload, and are on the reminder and on the PDF.
- **Not tried**: a bank's app on a printed code or on a picture from WhatsApp, a phone's camera, and the live cloud.

## Phase 40, part d: The words of Fees, Staff, Invoices, Bookings, Clinic and Instalments out of the code (2027-01-01)

40.3 to 40.6 for the last six types: 1,671 texts in 6 sets (Fees 245, Staff 259, Invoices 214, Bookings 288, Clinic 305,
Instalments 360) and 1 more in the shared one. No table, no migration, no package, no new local version. With it Phase 40 is
done: 5,901 texts in 18 sets. All that parts a to c wrote still stands; what is new:

- **English only for now.** The user chose it on the day this part was built, so Phases 41 to 43 are held. Nothing of
  the frame is taken out: with one language the app shows no choice of one, and a later phase only adds files.
- **The sets are `feesWords`, `staffWords`, `invoicesWords`, `bookingsWords`, `clinicWords` and `instalmentsWords`.**
  No type has its words in the code now: `rules.md` has a rule for it (15), and a new type brings its own set.
- **The six types' reminders** (`feesDue`, `staffDue` and so on) call `follow()` on their set first, as the others do.
- **Papers carry `texts` and `say`**, as in part c: the invoice, the booking slip and final bill, the visit receipt,
  the salary slip, the papers of an instalment plan, and the receipts of all six. The name of a customer who was
  removed and the way to pay on some of them still follow the app's language and not the paper's.
- **Ids made from a name**: the clinic's starter services and first doctor have a key that is never translated
  (`clinicServiceKey`, `clinicDoctorKey`), so two phones in two languages still make one list.
- **Real flags in place of words that were compared or put in small letters**: `PlanSide.collecting`, `late` for a
  heading of the plans, `VisitPay` in the clinic, `finalBill` of a booking's paper, and the place of a line on a
  salary slip.
- **A refusal is a whole sentence** with its full stop, so a message shows `e.message` and adds nothing to it.
- **Saved in the language of the moment**, and the user's own text from then on: notes of cash book lines, an extra
  charge of a booking without a name ("Extra"), what was changed in an instalment plan (`InstalmentChange.what`), and
  the charges that Fees suggests (Admission, Exam fee).
- **Mended by the way**: the payroll report of Staff wrote "joins 5 dec"; it reads "joins 5 Dec".
- **Kept as it was in English**, though it is wrong for one. Mending it is a word in the `.arb` file: "1 invoices", "1
  days absent", "1 days worked", "1 patients", "with 1 more visits", "Within 1 days", "Each of the 1 member", "1 of
  these are booked", "Only 1 of Chairs is free", "1 late charge late", "now in 1 instalment from ... to ...", and
  "Joining on the 15:".
- **What is left in quotes in `lib/`** (40.6): the name Cash Flow and those of others (Netflix, WhatsApp, JavaScript);
  keyboard shortcuts and the calculator's OK; the page that says the app could not start, which comes before any text
  is read; debug lines and errors no screen shows; currency and country names; the privacy policy (decision 67); date
  patterns in `Fmt` and the placeholder `INV-`; the saved words `You` and "From the advance"; the Pakistani words
  beside a measurement; the words a quick line is read by; and codes, keys, SQL and patterns.
- **How the words were checked**: as in part c, over 25 days (about 92,800 lines, none different), and by putting the
  English back into the new code and reading what differed. New: a test pressed the buttons of each type one after
  another in the old code and the new, two levels deep, and compared every text that came up, which reaches the
  questions, refusals and messages that no picture shows. Three traps in it: a row's id must be the same in both, a
  press that saves needs a rest before the page is read, and a plugin must be answered.
- **Found, not mended**: in the WebAssembly build, with the screen reader layer on, a form with a box of several lines (the
  note of an invoice) stops with an error of Flutter's own. The build before does the same. It is with the faults of Phase 47.
- **Android download**: 22.12 MB (22,123,798 bytes) after 22.06 MB (22,064,077 bytes), 60 KB more; 45.42 MB on the phone
  after 45.22 MB.
- **Web**: `main.dart.js` 5,024,583 bytes after 5,024,644 (1,459,559 packed after 1,460,003), `main.dart.wasm` 5,032,552
  after 5,029,763.
- **Checked**: all 2,644 pictures and 55 PDFs at the commit before and after: the same to the pixel, and the same
  pages. 122 pictures show numbers made up at each run, and were drawn again with fixed ones. The 4 `videos` scenes
  fail in both, as before. The scenes, guides and reports of the six types in the try-out language: what is left in
  English is names, dates, what the seeds save and Flutter's own words. The release web build in Chromium, JavaScript
  and WebAssembly, 1440 wide, and 390 wide in light and dark: a new install, an account of each of the six types with
  a first record, its reports, then no network. (The first invoice in JavaScript only, for the fault above.) Then
  accounts of the six types made by the build before, which read word for word the same after the update.

## Phase 40, part c: The words of Shop, Bus Fare, Tailor and Rent out of the code (2027-01-01)

40.3 to 40.5 for the four types: 1,583 texts in 4 sets (Shop 406, Bus Fare 507, Tailor 476, Rent 194) and 16 more in the
shared one. No table, no migration, no package, no new local version. All that parts a and b wrote still stands; what is new:

- **The sets are `shopWords`, `busWords`, `tailorWords` and `rentWords`.** `Part` takes a second set, which Shop uses for
  the texts of the Debt Tracker.
- **Units and ways to pay are shared texts** (`ShopUnit.label`, `PayMethod.label`), since several types show them. A sentence
  with one inside selects on its name (`paidBy(method.name)`) and never lower-cases a label.
- **What wrote a cash book line of a shop** is asked of `shopMadeBy` in a file of its own, `shop_made_by.dart`, so the entry
  page does not bring the whole Shop into the first download.
- **A paper carries its language** (`texts` and `say`): a PDF is drawn apart from the app, and Phase 41 can print one in
  the language of the customer. So do `receiptText`, `rentReceipt`, `tailorPayment`, `orderReceipt`, `workSlips`.
- **Real flags in place of words that were compared**: `bold` and `owed` in `PaperSum`, `late` for a heading of the Tailor's
  list, and the payment itself in place of the note "Returned" on a shop customer's page.
- **Saved in one language and shown in another**: `RentPayment.fromAdvance` stays "From the advance" in the database, where
  the app looks for it, and `shownNote()` translates it. Notes of cash book lines, reasons of a stock count and the
  garments of a new tailor shop (`tailorStart`) are written in the language of the moment and are the user's from then on.
- **For Phase 41**: the small Pakistani words beside a measurement (`localWord`) are found by the English name of the field.
  With garments started in another language none is found.
- **Mended by the way**, in Bus Fare, where whole lines were made lower case: seat 1A was shown as "1a" on the page that
  moves a ticket and when a ticket is scanned, and an amount as "rs 500 left" on a seat booked twice. They read 1A and Rs.
- **Kept as it was in English**: "Seats 1, 2 was just taken.", "1 products" and "1 measurements".
- **How the words were checked** (worth doing again in part d): every reminder, receipt, ticket, slip and report of the
  seeded accounts was written over 25 days by the old code and the new and compared, and so was every row the seeds save.
  That found a slip the pictures could not show ("In 1 days"). Then the English was put back into the new code
  by a script and the result compared with the old code, file by file, read by eye.
- **A test that stood on the calendar**: "with the lock on a notification names nothing" set a reminder for 1 January 2027
  and failed from that day on, which would have stopped every deploy. It now takes the next day.
- **To try an update in Chromium** with two builds on one port: the files of the newer build must have the later time, or
  Python's server answers "not changed" and the page stays on the old one. See that `?v=` names the new build.
- **Android download**: 22.06 MB (22,064,077 bytes) after 21.99 MB (21,989,798 bytes), 74 KB more; 45.22 MB on the phone
  after 44.96 MB.
- **Web**: `main.dart.js` 5,024,641 bytes after 5,057,969 (1,460,223 packed after 1,468,617), `main.dart.wasm` 5,029,762
  after 5,024,457.
- **Checked**: all 2,644 pictures and 55 PDFs at the commit before and after: the same to the pixel, but for the random ID
  in Settings, which is new in every run, and the same pages. The 4 `videos` scenes fail in both, as before. The scenes,
  guides and reports of the four types in the try-out language: what is left in English is names, dates, what the seeds
  save and Flutter's own words. The release web build in Chromium, JavaScript and WebAssembly, 390 and 1440 wide, light and
  dark: a new install, an account of each of the four types, then the server gone, and there a cash book and all four.
  Then accounts of the four types made by the build before, which read word for word the same after the update.

## Phase 40, part b: The words of the personal types and Help out of the code (2026-12-31)

40.3 to 40.5 for Debt Tracker, Savings Goal, Committee, Bills with the things to do, Group Expenses, Grocery and Help: 1,521
texts in 7 sets and 28 more in the shared one. No table, no migration, no package, no new local version. All that part a
wrote about sets stands; what is new:

- **A set is asked for as `debtWords`, `savingsWords`, `committeeWords`, `billsWords`, `groupWords`, `groceryWords`,
  `helpWords`**; its `TextGroup` is `debtTexts` and so on. Bills and the things to do share one.
- **The label of an enum in `lib/data/models/` is an extension** (`extension DebtKindText on DebtKind`), not a member. A
  class goes whole into the file of the web where it is first used, so a member that reads the texts of a type brings them
  all into `main.dart.js`. A library with an extension can only be imported `deferred` with a `show`: see `due_sources.dart`.
- **Code of a type that runs before its part was opened** calls `follow()` on the set first: `debtsDue`, `savingsDue`,
  `committeeDue`, `billsDue`, `todoDue`, `shopDue`, `GoalNotices.check` and `TodoNotices.check`.
- **The Shop shows screens of the Debt Tracker** (its customers), so its part waits for `debtTexts`. In part c it needs two
  sets: `Part` takes one, so give it a list then.
- **Ids made from a name**: a grocery item offered at the start has a `key` that is never translated, and its id is made
  from that (`groceryStarterKey`), so two phones in two languages still make one list. The clinic's starter services
  (`ClinicRepository.starterId`) have the same trap in part d.
- **Real flags in place of words that were compared**: `payOut` and `spin` in `committee_home.dart`, `kind` in `MonthLine`,
  `TodoController.isMe`, and an empty name for a person who was removed (`GroupPerson.name`, `initial`).
- **`Fmt.weekdayShort` and `Fmt.dayNoYear`** are new.
- **Mended by the way**: when two phones paid out one committee round offline, the round without a taker read "null took
  50,000"; it reads "Someone removed took 50,000".
- **Still in the code, for part c**: the units (kg, pack) that Grocery shows are in
  `lib/data/models/shop.dart`.
- **Kept as it was in English**: "1 item at their usual quantities".
- **How the words were checked** (worth doing again in parts c and d): every text between quotes in the old code was looked
  up in the new files, each form of a plural by itself, and what had no exact match was read by eye, both ways. The
  pictures alone do not show it: button labels, page titles and small lines are drawn as boxes in them.
- **To compare pictures**, one more thing than part a says: `StaffRepository.lastCashBook` takes the payment made last, and
  those of a scene are made in the same moment, so give that query a fixed order in both trees too.
- **Android download**: 21.99 MB (21,989,798 bytes) after 21.92 MB (21,917,151 bytes), 73 KB more; 44.96 MB on the phone
  after 44.76 MB.
- **Web**: `main.dart.js` 5,057,937 bytes after 5,056,941 (1,468,637 packed after 1,467,358), `main.dart.wasm` 5,024,420
  after 5,021,701. No text of a type is in it: the 1 KB is the shared ones that two types use.
- **Checked**: all 2,644 pictures and 55 PDFs at the commit before and after: the same to the pixel, and the same pages. The
  4 `videos` scenes fail in both, as before. The scenes, guides and reports of the seven folders in the try-out
  language: what is left in English is names, dates, units and Flutter's own words. The release web build in Chromium,
  JavaScript and WebAssembly, 390 and 1440 wide, light and dark: a new install, an account of each type of this part and a
  Shop, with its guide, Help, then no network, and there a cash book, three of the types and their reports.
  Then accounts made by the build before (a debt, a goal, a thing to do, a household list and its month), which read word
  for word the same after the update.

## Phase 40, part a: The words of the cash book out of the code (2026-12-31)

40.1 to 40.5 for the folders of part a and what all types share, decisions 65 to 68 with their defaults. No table, no
migration, no new local version. `flutter_localizations` is named in `pubspec.yaml`; it was in the app already. 1,081
texts.

- **Where a text is**: `lib/l10n/shared/shared_en.arb`, asked for as `texts.<name>` (`lib/l10n/shared_texts.dart`). It
  works with no screen and with no set-up: unset, it is English.
- **The generator is run by `dart run tool/texts.dart`**, once for each folder of `lib/l10n/`, since Flutter's own knows
  one set at a time. `lib/l10n/gen/` is committed, so a fresh clone and `pages.yml` build as before. There is no
  `l10n.yaml`: with one, every build would run the generator for one set. `test/texts_test.dart` fails when the files are
  old.
- **A set for a type (parts b to d)**: a folder named by the type's code, a file beside `shared_texts.dart` with its
  `TextGroup`, exported by the file that `lib/ui/parts.dart` loads, and `Part(debt.loadLibrary, () => debt.debtTexts)`.
  The part is then shown only once its texts are in the language of the app. Tried with two texts of the Debt Tracker, not
  committed. What the type makes outside its part (reminders, its papers) reads the same set, so look at which file the
  web puts it in, and call `follow()` on the set there first.
- **A set joins the others when it is first read**, as every top-level value in Dart. At a start nothing has read one yet,
  so `Language.speak` names `sharedTexts`: without that a saved language was put on an empty list and the app came up in
  English.
- **A language (Phase 41)**: its `.arb` file in each folder, a line in each `TextGroup` that loads it as a part, and a
  line in `Language.all` with its name, direction, whose month names it uses (`dates`), its texts of Flutter's widgets,
  and `ready` once it is offered. The row Language in Settings shows with the second one that is ready. For Flutter's
  widgets take the three classes of the one language and not `GlobalMaterialLocalizations.delegate`, which brings all 82.
- **For Roman Urdu (41.2)**, tried with Flutter 3.50.4: the generator refuses `ur_Latn` without a file for `ur` beside it,
  writes the two into one Dart file, so they come as one part, and refuses a code that is not registered (`qaa`, `rur`).
  The code in `Language` is the app's own and need not be the one in the file's name.
- **`SettingsController.language`** is what was chosen, `Language.current` what the app is in. They differ when the part
  of the chosen one could not be fetched at the start: the app is then in English until the next start. The choice stays
  after "Delete all data" and is not in a backup.
- **A change is seen at once** because `_Formats` in `lib/app.dart` draws every open page again, as it does for the
  currency. All sets are fetched first and switched together. The two notification channels, the shortcuts on the icon and
  the waiting reminders follow.
- **Dates**: every pattern is in `Fmt`, with the month names of the language and the digits 0 to 9. For Urdu `intl` writes
  AM and PM as `a` and `p` (Phase 42). `Language.start` comes after `initializeDateFormatting`, which Flutter's own
  widgets need for any language but English.
- **Papers**: `ReportDoc`, `MoneyReceipt` and `Sheet` hold their `texts`, `PdfReport.build` and `reportCsv` take `say`.
  The dates in them still come from the language of the screen: Phase 42.
- **Words that are saved**: `namelessYou` is saved as `You` in every language and shown through `personName`. The ids of
  the starter categories come from their English names, in every language.
- **Traps.** A list that was `const` is a getter now, and gives new objects each time: `GuideStep` got an `==` for that. A
  sentence with a bold or coloured value uses `mark` and `marked` (`common.dart`), so the value can stand anywhere in it.
  `Analytics.topSpending` says `noNote` instead of a word that was compared.
- **Kept as it was in English**, though it is wrong for one: "1 entries" in Accounts, the Overview, Transactions and
  Account summary, "1 unread notifications" and "Wait 1 seconds". Each is a plural now, so mending it is one word in the
  `.arb` file.
- **Android download**: 21.92 MB (21,917,151 bytes) after 21.86 MB (21,857,470 bytes), 60 KB more; 44.76 MB on the phone
  after 44.57 MB.
- **Web**: `main.dart.js` 5,056,941 bytes after 5,024,954 (1,467,358 packed after 1,458,918), `main.dart.wasm` 5,021,701
  after 4,988,805.
- **What a language costs**, measured with a copy of the English: 83 KB of the Android download for 1,083 texts with
  Flutter's own, so **77 KB for each 1,000 texts**. Letters outside Latin take two bytes, so expect about twice for Urdu
  and Arabic. On the web it is a part of 63 KB (17 KB packed) and one of 11 KB for Flutter's widgets, and `main.dart.js`
  grows by 39 KB when there is a second language at all.
- **Two limits are near.** With the 5,901 texts there are after part d, a language in Latin letters comes to about 0.45 MB,
  just under the 0.5 MB of rule 14, and one in Arabic letters to about twice that: Phase 42 asks first. A second language
  adds its 39 KB to `main.dart.js`, which then is about 46 KB under its limit of 5.11 MB.
- **`tool/compare_pictures.dart`** names the pictures that differ between two folders, and `--dart-define=LANG=<code>`
  draws them in a language. The scenes of the folders of part a were drawn that way in the try-out language; those of a
  type follow with its part. A button of Flutter's own is found through `_flutter(tester)`, since `tester.pageBack` looks
  for the English word. A test has no letters but those of Roboto: Arabic ones are boxes until Phase 42 gives it a font.
- **To compare pictures that hold a random id or the clock**, fix both in the two trees first (`LedgerRepository.newId`,
  the `Random.secure()` of `CommitteeController`): 286 of the 2,644 differ from run to run by themselves.
- **Checked**: all 2,644 pictures at the commit before and after, with a fixed clock and fixed ids: the same to the pixel,
  and so is every word a screen reader gets. The 4 `videos` scenes fail in both, as before. The release web build in
  Chromium, JavaScript and WebAssembly, 390 and 1440 wide, light and dark: a new install, an entry, a reload, no network
  and then a new Shop; and a book and a Shop made by the build before, which read word for word the same after the update.
  With the try-out language: chosen in Settings it changes the cash book at once, stays after a reload, and works without
  a connection and without signing in, with a Debt Tracker that had two texts of its own. When its part cannot come the
  app starts in English, after 6 seconds at most if the network only hangs.
- **Not tried**: a phone. The names of the notification channels and of the icon's shortcuts after a change of language,
  and reminders that waited on a phone before the update, were read in the code only.

## Phase 39, part b: A monthly limit, and Insights in plain words (2026-12-30)

39.5 to 39.8, with decisions 63 and 64 at their defaults. No table, no migration, no package and no picture file: the limit is
the `cash_limits` of part a, and the local version stays 23.

- **`InWords`** (`lib/state/in_words.dart`) writes every sentence of Insights, each as one whole `Sentence` with the part to colour
  beside it (`mark`, `more`). The sums are in `Analytics`: `MonthlyLimit`, `spent`, `byThisDay`, `week`, `daysRecorded`,
  `comesBack`. Phase 40 translates the first and leaves the second.
- **Transfers** are left out of the limit, the four figures and every sentence, and are still in the two charts. "Out this
  month" in the Overview at home still counts them, because the phase does not name it.
- **An amount inside a sentence** goes through `Fmt.moneyInText`, which keeps the symbol and the number on one line.
- **`LimitLine`** (text and ten blocks) is used by the card on Insights and by `HomeLimit` under `PeriodBar`. At home it is always the
  current month, whichever period is open. With Hide amounts the blocks stay and the amounts are dots.
- **With no limit** Insights shows an owner or an editor one row, "Set a monthly limit", since there has to be a way in. A viewer
  sees nothing, and the home screen shows nothing to anybody.
- **Removing a limit saves 0 in the same row** (`CategoryRepository.setLimit`). A limit is always written, also when it is the same
  as before, so the last one saved wins between two devices.
- **"Comes back every month"** goes by book: the same note in two books is two lines, with the book's name when all accounts
  are chosen. It is hidden when nothing comes back.
- **`closeDialog`** (`common.dart`) closes a dialog that waited for a save. `Navigator.pop` closed whatever was on top: when a save
  was refused, that was the "Not saved" message and the form stayed, and after a quick Back it was the page below. The
  category form and the currency of an account had the same fault and are mended.
- **Android download**: 21.86 MB (21,857,470 bytes) after 21.84 MB (21,843,164 bytes), 14 KB more; 44.57 MB on the phone after
  44.50 MB.
- Tests: `insights_test.dart`, 6, and one in `sharing_sync_test.dart` with two devices on the pretend cloud. Scenes
  `limit <size>_<look>` and `limit shop`.
- **Checked**: the release web build in Chromium, as JavaScript and as WebAssembly, 390 and 1440 wide, light and dark, without a
  connection: a backup written by the app of part a is restored, then a limit is set, read again after a reload and at home,
  passed and removed, and the sums are compared with ones made by hand. 502 pictures of the cash book, its form, the menu,
  help, Hide amounts and a Shop beside those of part a: only the clock and the Insights page differ. The whole picture run
  passes but the 4 `videos` scenes, as before.
- **Not tried**: two signed in devices, a shared book opened with an app from before, and a phone. Nobody has read the sentences in
  a book of their own yet (39.9). The steps are under "Monthly limit and Insights" in `docs/checklists/expense.md`.
- **Found, for Phase 47**: the types on the Add account page are 10 pixels too tall for their boxes at 320 wide with text at
  1.5 times. It is older than this phase.

## Phase 39, part a: Categories in the cash book (2026-12-30)

39.1 to 39.4, decisions 61 to 64 with their defaults (63 and 64 are for part b). Tables `cash_categories`,
`cash_entry_categories` and `cash_limits` (`AppDatabase.cashTables`), local version 23, migration `0031_cash_categories.sql`.
No package and no picture file.

- **`CategoryRepository`** writes only these tables, never `entries` or its history. `LedgerController` holds `categories` and
  `filed` (by entry, the one saved last at the end) of the open book, and `AllData.categories` those of every book.
- **For part b**: the id of a limit is the v5 uuid of `cashflow:cash:<account>:limit` (`cash_limit_id` in SQL), which the
  migration checks. `Analytics.topSpending` takes the `categories` and gives a `Spending`.
- **The starters are written with the first category that is saved in a book**, with ids made from the name. One that is
  still as it was made does not go over the row in the cloud (`CloudSync._asMade`), which may have been renamed since.
- **A book whose categories were all removed has rows, and does not get the starters again.** A backup from before a book had
  any row therefore leaves the list alone in a restore; without that rule the list came back empty.
- **`cash_entry_categories` is not in `LedgerRepository.linkedTables`**, though it has an `entry_id`: an entry whose category was
  taken off would else be missing from Recently deleted.
- **The three tables are not counted as records**, and do not make an account written in (`isEmpty`).
- **When only the category of an entry changes**, the form calls `setCategory` and not `updateEntry`.
- **The suggestions of Notes leave the category row free when it says something** (`NoteField.leave`), so "Food, as last time" is
  seen before saving. The row keeps its place in the tree: moved into the field, it made a screen reader in the browser
  lose what was typed.
- **The quick line saves no category**, because the phase does not name it. Neither do lines that another account writes.
- **Android download**: 21.84 MB (21,843,164 bytes) after 21.82 MB (21,819,443 bytes); 44.50 MB on the phone, as before.
- Tests: `categories_test.dart`, 7, and one in `sharing_sync_test.dart` with two devices on the pretend cloud. The upgrade
  tests of the types drop the new tables too. Scenes `categories <size>_<look>` and `categories insights <size>_<look>`.
- **Checked**: the migration on a local Postgres 16 after 0001 to 0030, twice, with the rules for owner, editor, viewer and
  stranger, and the ids against those of the app. The release web build in Chromium, as JavaScript and as WebAssembly: a
  book written with the app from before this phase, opened with this one, then a category chosen, offered again and
  cleared, and Insights after a reload. The whole picture run passes but the 4 `videos` scenes, as before.
- **Not tried**: two signed in devices, a shared book opened with an app from before, a phone, and the migration on the live
  cloud. The steps are under "Categories" in `docs/checklists/expense.md`.

## Phase 38, part b: A currency for a book (2026-12-30)

38.7 to 38.9, with decision 59 as it stood: a total for each currency, never one sum. Table `account_currencies`, local version
22, migration `0030_account_currencies.sql`. No package, nothing is fetched, and there is no exchange rate anywhere.

- **What an amount is written in** is decided by `Fmt.currency`: the open book's symbol, else the device's. `LedgerController`
  sets the first (`current`), `SettingsController` the second, and neither touches the other.
- **An amount of a book that need not be the open one** takes a symbol: `Fmt.money(symbol:)`, `AmountText(symbol:)`,
  `BalanceText(symbol:)`, from `LedgerController.symbolOf(accountId)`. `EntryTile`, `EntryDetails` and `ChangeTile` ask for it
  themselves. A text that is made elsewhere, such as a reminder, is wrapped in `Fmt.inBook`.
- **A `DueItem` names its `account`**, so that a reminder has that account's currency whichever is open. A new type passes it too.
- **Never add up books without `LedgerController.byCurrency`** (a list for each currency, the open one first) or
  `AllData.inOpenCurrency` with `ReportNotice.leftOut`. Phase 39 has sums over all accounts: these are for it.
- **Two currencies are told apart by their code, not their symbol**: Rs is Pakistani, Nepalese and Sri Lankan. A symbol typed by
  hand in Settings that belongs to no single currency counts as one of its own (`SettingsController.currencyKey`).
- **`cashBooks` of a type is `LedgerController.cashBooksFor`**: only books in the account's currency. A line can still be taken
  back from any book this person may write to (`writableIds`), also when a currency changed since. Bills still offer no Shop.
- **A transfer made before one of its books got a currency** stays one: its date follows on both sides, but a corrected amount
  no longer goes to the other half when the two are in different currencies.
- **A backup from before this phase** leaves the currency an account has, and brings back one that was deleted with the account.
  A later file restores the currency too, and the list before a restore says so.
- **`CurrencyPicker` hands the choice back** (`value`, `onPicked`) and writes no setting.
- **The CSV file has a Currency column only when the chosen books differ**; the PDF then names the code beside each account.
- **Android download**: 21.82 MB after 21.81 MB, 12 KB more; 44.50 MB on the phone after 44.37 MB.
- Tests: `book_currency_test.dart`, 11. The upgrade tests of the types drop the new table too. Scenes `currency <size>_<look>`.
- **Checked**: the migration on a local Postgres 16 after 0001 to 0029, twice, with the rules for owner, editor, viewer and
  stranger. The release web build in Chromium, as JavaScript and as WebAssembly: a book written with the app from before this
  phase, opened with this one, then a second book in AED through the summary, the transfer, the insights and a reload. As
  JavaScript also a restore that brings the currency back.
- **Not tried**: two signed in devices, a phone, and the migration on the live cloud. The steps are under "A currency for an
  account" in `docs/checklists/whole-app.md`.

## Phase 38, part a: Formats on one device (2026-12-30)

Decisions 59 and 60 with their defaults (59 is for part b). 38.1 to 38.6: no table, no migration, no package, and the local
version stays 21. Nothing is fetched, and no amount is stored differently.

- **`country_formats.dart`** (`weekStartIn`, `clock24In`) and **`phone_countries.dart`** (`PhoneCountry`), both in
  `lib/core/utils/`, are the two tables, with the day and the place they were read. `PhoneCountry.international` makes the number
  that WhatsApp wants, for Phase 45; `whatsappNumber` handles + and 00 before it.
- **The table also holds how long a number is in each country**, which the phase did not ask for. Without it a second code went
  before 65 9123 4567 in Singapore, and two numbers in one field became one. What fits no number of the country gives none, and
  WhatsApp asks who to send to, as before. Argentina gets the 9 that WhatsApp wants there.
- **`showSendReminder` and `showSendReminders` take no country any more**: the sheet reads `SettingsController.phoneCountry`.
- **A `Period` is made by `SettingsController.period`**, so that it has the week and the year of Settings. `Period.months` are
  the months in it, for a report month by month; `Period.at` is another period of the same week and year.
- **`SettingsController.chosenClock` is null where nobody chose**: the time pickers then follow the phone. `_Formats` in
  `lib/app.dart` tells them otherwise, and draws the open pages again when a format changes. Before, a page under
  Settings showed the old symbol beside the new one until it was opened again.
- **`keepFormats`** (`keepCurrency` before) writes the currency, the week and the clock when the Welcome is saved, and also for
  someone who comes in by an invitation and never sees it.
- **An install that was welcomed before and never chose a currency does not turn to MMK, GNF or XOF** (`currencyInfo`).
- **A backup file carries the four new settings only when they were chosen**, and Undo of a restore takes them back.
- **The quick line in kyat or kwacha**: with the symbol after the amount "1,500 K" is 1,500, and "5k" is still 5,000.
- **Who had chosen Saturday or Sunday sees one difference**: All transactions and the reports of the types started their weeks
  on Monday whatever Settings said, and now follow it.
- **Left as it was, because the phase does not name it**: This week in Shop (always from Monday), the weekday columns in Bus Fare
  and Bookings, and What it earns in Rent (the calendar year).
- **Android download**: 21.81 MB (21,806,972 bytes) after 21.80 MB (21,795,403 bytes); 44.37 MB on the phone, as before.
- Tests: `each_country_test.dart`, 8. One window in `backup_undo_test.dart` is taller, because Settings is. Scenes
  `country <size>_<look>` and `country year <report>` in the picture run.
- **Checked** on a release build in Chromium with the cloud blocked, JavaScript and WebAssembly: fresh installs in the time zones
  of India, Indonesia, Myanmar and Ivory Coast and one that comes in by an invitation address, an install from before, the
  time picker in 12 and 24 hours, the symbol changed under an open Debt Tracker, and the address WhatsApp is opened with. "1,500 Rs"
  and "15:05" were read in a PDF and in a CSV file. The whole picture run passes but `videos`, 4 scenes, which want a web view
  that the test runner does not have; they fail in the same way on the code of Phase 37.
- **Not tried**: a phone set to India, a reminder that WhatsApp really opens, and a phone set to 24 hours. The steps are under
  "Formats of a country" in `docs/checklists/whole-app.md`.

## Phase 37, part b: The quick line and the icon shortcuts (2026-12-30)

37.7 and 37.8: no table, no migration, one package (`quick_actions`), and the local version stays 21.

- **`QuickLine.read`** (`lib/state/quick_line.dart`) reads a line such as "5 hazar kiraya" by the rules of 37.7 into a
  direction, an amount and a note, for Phase 51. Added to those rules: the money's own mark beside a number ("Rs 500",
  "500/-", "$50", the currency of the book) is dropped, so it is not in the note either. Zero is not an amount.
- **`openQuickLine`** (`lib/ui/entry/quick_line_sheet.dart`) shows the reading before it saves. The keyboard button beside
  Cash In and Cash Out opens it. The number a person picked is followed while the line changes
  (`QuickLine.follow`), and a line replaced as a whole is read from the start.
- **`askIfSure`** (`lib/ui/entry/entry_questions.dart`) asks the two questions of 37.4, for the form and the line.
- **`account/open/cash-in` and `account/open/cash-out`** are addresses that name no account: the router sends them to
  `LedgerController.bookToAdd`, the open cash book or the first one the person may write in. `web/manifest.json` and
  `IconShortcuts` (Android, `lib/services/icon_shortcuts.dart`) use them. Before the welcome is done they only open the app.
- **A shortcut over an open form keeps what is in it**, a photo and a chosen date too. When it turns the direction, the
  form says so, with Change back. A half typed entry that is opened again inside the app has the direction it was typed in.
- **A shortcut waits for the lock**, does nothing during a walkthrough, and a walkthrough does not start over a Cash Out form.
- **Traps of `quick_actions` on Android**: a start delivers one tap twice, which `_openShortcut` in `lib/app.dart` joins;
  Android repeats the old tap when it brings the app back from the recent apps, which `MainActivity` stops; and the two
  pictures are found by name, so `res/raw/keep.xml` keeps them in a release.
- **`DialogPage` shows the page of now**: before, a routed dialog did not see a change of its address.
- **One count more**, "Icon shortcut" (`p_shortcut`), under the rules and the switch of Phase 34. Migration 0029 takes it already.
- **Checked** on a release build in Chromium, JavaScript at 390 wide and WebAssembly at 1440: both addresses on a first
  visit, with a walkthrough due and with no connection, a half typed entry turned round, and the line with its number
  chips, its question and Undo. Chrome reads both shortcuts from the manifest without an error. The two pictures are in
  the release APK.
- **On a web start that opens a form at once**, by a shortcut or a reload, the amount has to be tapped before typing. It
  is so for every form address, and was not changed.
- **Android download**: 21.80 MB (21,795,305 bytes) after 21.77 MB (21,769,512 bytes); 44.37 MB on the phone after 44.36 MB.
- Tests: 5 more in `faster_entry_test.dart` and a line in `guide_test.dart`. Scenes `quick line <size>_<look>` and
  `shortcut <size>_<look>` in the picture run, at 320 wide too.
- **Not tried**: a long press on a real phone, with the app closed and open and the lock on and off; speaking into the
  line in Urdu and in English; the icon of the installed web app. The steps are in `docs/checklists/`.

## Phase 37, part a: Faster entry in the cash book (2026-12-30)

Decisions 55 to 58 with their defaults. 37.1 to 37.6: no table, no migration, no package, and the local version stays 21.
Nothing new is stored and nothing is sent.

- **`EntryMemory`** (`lib/state/entry_memory.dart`) is what a book's own entries say about a note: `usualType`,
  `usualAmount`, `onlyType`, `often` and `farAbove`. It is made in one pass, when a form opens and after each save in it,
  and not on a key. **`likelyDuplicate`** beside it is the duplicate rule, for Phase 46. Two notes are the same when `noteKey` is.
- **The usual amount is that of the form's direction**: a note that was only ever Cash In offers none on Cash Out.
- **`readAmount`** and `plainAmount` (`lib/core/utils/calculator.dart`) read a comma and the digits of other keyboards;
  `amountInput` (`lib/ui/widgets/amount_input.dart`) is what a field needs to let them through. The entry form and the
  amount range use them, and the quick line of part b will. `evaluateExpression` and every other form are as before.
- **A direction that a picked note changed goes away with the note**: `_own` in the form is the direction the person
  chose, and it is back when the note is cleared or replaced, and after Save & continue. "Salary May" keeps it.
- **`EntryFormPage(repeat:)`** starts a new entry with the values of another; `entry:` still changes that entry. The form of a
  Repeat asks nothing about a duplicate until its first save.
- **`confirm` takes a `cancelLabel`**, and `NoteField` an `onPicked`, called only for a note taken from its list.
- **The filter** is `onlyType`, `minAmount` and `maxAmount` of `LedgerController`, in the address as `only`, `min` and `max`.
  They are null for who may only view, as the phase says that a viewer sees none of it. `FilterLine` names them.
- **Checked** on a release build in Chromium with real text and no connection, JavaScript and WebAssembly: the chips, both
  questions, a comma and Urdu digits, Salary and Change back, the filter and a reload with it, and Repeat, at 390 and 1440
  wide, light and dark, and at 320. What each of them saves, and clearing the filter, is checked in the scenes and tests.
  The walkthrough and Hide amounts pass their scenes as before.
- **Android download**: 21.77 MB (21,769,512 bytes) after 21.75 MB (21,746,437 bytes); 44.36 MB on the phone after 44.30 MB.
- Tests: `faster_entry_test.dart`, 5. Scenes `faster <size>_<look>` in the picture run.
- **Not tried**: a real phone, and there an Urdu or Arabic keyboard. The steps are under "Faster entry" in
  `docs/checklists/expense.md`.

## Phases 35 and 36 joined (2026-12-30)

Phase 35 was built on a branch of its own because its session could not push to `main`, and Phase 36 on `main`
without it. The two sections below were written apart; this one is what is different with both.

- **What would be missed behind the lock waits for it**: `AppLock.whenOpen`. The bar of `offerUndo` and the reminder to
  send a backup show once the lock is open, because the messenger is above the lock and would let them run out unseen.
- **A file that is ready only after the app has locked is not sent or saved before the PIN**: `sendFiles` and
  `saveFiles` wait, and call `AppLock.errand()`, so a page that uses them needs neither. `saveFiles` takes a context.
- **Recently deleted shows its amounts with Hide amounts on** (`EntryTile(veil: false)`): its rows do not open.
- **A restore does what the look said or nothing**: `Restore.run` takes the look that was `seen` and stops with
  `BooksChanged` when a sync or another tab has changed the account since. The page then shows the new look.
- **The lock is not in a backup file**, seen in an exported file with the lock on.
- **Checked** on a release build in Chromium, both engines: a newer file refused, a file with the four base tables onto a
  new device, a reload, Undo, Recently deleted, all of it under Hide amounts, Export, and with the lock on a start that
  shows nothing before the PIN.
- **Android download**: 21.75 MB (21,746,401 bytes), 44.30 MB on the phone. Phase 36 alone was 21.66 MB and 44.10 MB.
- Tests: one new in `restore_test.dart`; the one for a row that cannot be written now fails in the middle of the write.

## Phase 35, part b: A restore to trust and Android's own backup (2026-12-30)

35.5 to 35.7: no table, no migration, no package, and the local version stays 21.

- **`RestoreRepository`** (`lib/data/repositories/restore_repository.dart`): `look` compares a file with the books
  account by account, `write` puts accounts back in one transaction. An account that is here changes by ordinary
  edits; one that is not is written as the file has it. **`Restore`** (`lib/services/restore.dart`) is what a page
  uses: the refusals, the look, the copy first, and `run`, which returns the way back. `LedgerRepository.restore` is
  called by tests only.
- **Undo of a restore takes back only what the restore did**: what was written or changed after it, here or by
  somebody else, stays. An account that the restore brought goes without a trace while the cloud has not seen it,
  and is marked deleted after that.
- **`CloudSync.hold(work)`** runs work while no sync does. Restore, signing out, deleting the Cash Flow account and
  taking over the books at a sign in all go through it.
- **A new table needs nothing here** as long as it is in `AppDatabase.syncedTables`. A new column that names a person
  goes in `LedgerRepository.personColumns` (a test fails otherwise): both a restore and a sign in move people
  through `movePerson`.
- **The file** has `db_version`, `made_by`, `signed_in` and `settings` beside the old keys (`BackupMaker`). A new
  setting that should travel is added to `forBackup` and `takeFromBackup` of `SettingsController`; nothing else does.
- **New keys in `sync_meta`**, `brought_in`, `brought_in_cloud` and `user`: see "A restored account" in
  `docs/SUPABASE_SYNC.md`. Of books that came from elsewhere, only what was changed on this device since, or is newer
  than the cloud's, goes up over what the cloud has.
- **A line in a cash book that another account wrote** (a bill, a sale) is only warned about: the look says which
  account it belongs to, on both sides, and that account stays as it is.
- **Android's own backup** is narrowed to `cash_flow.db` and the files SQLite keeps beside it, in
  `android/app/src/main/res/xml/`. `claimBooks`, at the start, makes such books this install's, or ties them to the
  Google account they were synced with.
- **Mended on the way**: "Delete all data" left the sync queue behind, and a later sign in could then have removed
  the people of a shared account in the cloud. `wipe` now empties it.
- **Known and left**: a new phone's empty "Personal" account stays beside the restored ones (the first restored one
  opens). A file made while signed in, restored while signed out and then signed in under another Google account
  cannot be saved online; the look says so first. History that other people wrote does not go up again to a cloud
  that lost it.
- **Checked** on release builds in Chromium, both engines, phone light and desktop dark: a newer file refused, a file
  of the released app onto a new device, a newer account put back, Undo, and the balance after a reload.
- **The start** on the slowed connection, JavaScript, beside part a on the same machine (4 runs each, by turns): first
  visit 23.43 s (23.48 s before), repeat 1.90 s (1.98 s). `main.dart.js` is 68,792 bytes larger, 21,937 packed;
  `main.dart.wasm` 87,646, 29,738 packed.
- **Android download**: 21.41 MB (21,410,215 bytes), 49,544 bytes more than part a; 43.74 MB on the phone, 43.68 MB
  before. The release APK carries `allowBackup` and both sets of rules.
- Tests: `restore_test.dart`, 10, and 6 new in `sharing_sync_test.dart`. Scenes `restore <size>_<look>`.
- **Not tried**: Android's own backup on real phones (the commands are at the end of `docs/checklists/whole-app.md`),
  a restore against the live cloud, Safari and Firefox. The help of Google Play's data safety form could not be
  opened from here.

## Phase 35, part a: Automatic backup and undo (2026-12-30)

Decisions 47 to 50 with their defaults. 35.1 to 35.4: no table, no migration, no package, and the local version
stays 21.

- **`Backups`** (`lib/services/backups.dart`), one instance: `daily`, `beforeUpdate`, `beforeRestore`, `list`, `read`.
  The files are kept by a `BackupSaver` (`lib/data/backup/`): a folder on the device, an IndexedDB database
  `cash_flow_backups` on the web. A file's name holds its kind and time. `writeBackupFile` and `readBackupFile`
  are the one writer and reader, for Export too; the writer gives the screen room every 8 ms.
- **"Older than a day" is a calendar day**, and it is looked at again when a phone returns to the app, or an app
  that is never closed would make none. Books without a single record are not backed up. "Changed" is
  `LedgerRepository.mark`: the last number of the sync queue, and how far the sync has read.
- **Before an update**: `AppDatabase.open(beforeUpgrade:)` runs inside `onUpgrade`, before the first step, with the
  tables as they were. A normal start pays nothing.
- **Whatever erases the books goes through `Backups.forget`** (Delete all data, sign out, account deleted, a second
  person). A removal that fails is tried again at the next look, and no backup is shown until then. When a
  shared account is taken away, `leaveOut` takes it out of the backups as well.
- **`offerUndo`** (`lib/ui/widgets/common.dart`) is the bar with Undo, on a messenger taken before the form closes.
  **`LedgerRepository.restoreEntry`** puts an entry back, for a transfer both halves; `LedgerController.restoreEntry`
  asks first whether this person may. Phase 37 uses both. An entry that came back shows as Edited: that mark
  counts versions.
- **A new type whose rows point at a cash book line with `entry_id` adds its table to
  `LedgerRepository.linkedTables`** (a test fails otherwise). Recently deleted leaves out a line that went because its
  sale or payment was undone. A bus trip that is opened again keeps no such pointer; its lines are known by
  their note.
- **`sendFiles` and `saveFiles`** (`lib/ui/widgets/send_files.dart`) came out of `PaperPage`. No browser passes a
  .json file on, so on the web Send a backup downloads it. `warnColor` moved to `common.dart`; `shop_widgets.dart`
  still exports it.
- **"Sent or saved outside the app"** is the day that backup was made, not the day it was sent. Who exported one
  before this version reads "never": no date was kept.
- **Checked** on release builds in Chromium, both engines: a new device, a restore from a file, the backup after the
  next start and none after the one after it, Undo, Recently deleted, a restore from the list, Send, Export,
  Delete all data in one tab with a second one open, and the update of a book made by the app of version 20.
- **A book of 10,000 entries** makes a backup of 10.6 MB. With the processor slowed four times the page was held up
  once, for 57 ms, and its start took 2.65 s (2.52 s before, within the spread). **The start** on the slowed
  connection, JavaScript: first visit 23.46 s (23.37 s before), repeat 2.07 s (2.26 s); the middle of 3 runs each.
  `main.dart.js` is 39,562 bytes larger, 9,942 packed; `main.dart.wasm` 144,218, 45,300 packed.
- **Android download**: 21.36 MB (21,360,671 bytes), 29,925 bytes more than before; 43.68 MB on the phone, 43.55 MB
  before.
- Tests: `backup_undo_test.dart`, 13. Scenes `backup <size>_<look>` in the picture run.
- **Not tried**: a real phone (the share sheet, the folder, an update installed over an older app), the live cloud (an
  entry put back that shows on a second phone), and whether Safari and Firefox agree to keep the storage.

## Phase 36: App lock and hidden amounts (2026-12-30)

Built without Phase 35, which was not on `main` yet, with the defaults of decisions 51 to 54. No table, no migration. New
packages: `local_auth`, and `crypto`, which was there already through others.

- **The lock's settings are in a file of their own on Android**, in the folder that Android never backs up
  (`LockFile` in `lib/services/lock_phone.dart`, `MainActivity.kt`). So Phase 35 needs no rule for them, and the
  rest of what Android backs up is as before. In a browser they are in `SharedPreferences`; another tab may
  change them, so `rereadLock` comes before every write.
- **`AppLock`** (`lib/state/app_lock.dart`) decides, `LockHost` in the `builder` of `app.dart` draws. The app
  under it stays as it was and is neither drawn nor read out. There is no Overlay above it: nothing on the lock
  screen may use a text field, a tooltip or a dialog.
- **`AppLock.errand()` before anything that sends the person out of the app** and brings them back: camera,
  files, share, print, contacts, WhatsApp, sign in. With "At once" the app then stays open for one minute. A new
  place of this kind needs the call.
- **A question to the phone may never be answered** when Android stops the app under it. Two seconds after coming
  back it is given up and a late yes counts for nothing, or the app would never lock again.
- **Forgot PIN does not use Supabase's client** (`lib/services/google_check.dart`): it asks for the id over plain
  HTTP and ends that session again. Another account so never reaches `CloudSync._adopt`, which empties the device.
- **In a browser the page is made see-through while it is away**, so that its last picture is not seen before the
  lock is drawn. `opacity`, not `visibility`: the second takes the keyboard away from the field in use.
- **Hidden amounts**: `AccountScreen` puts an `AmountVeil` around the first screen of a type, and `veiled(context, text)`
  gives dots under it. A new first screen writes its amounts with `veiled`, or with `AmountText`, `BalanceText` or
  `StatTile`. Pages, dialogs and sheets open outside the veil and show amounts. On a wide screen the page beside
  a list is covered by `BesideList` until a row is tapped. Shop is veiled in all its tabs, prices and cart too;
  in Bus Fare the seats stay and only their amounts go. The scenes `hidden <type> <size>_<look>` fail when an
  amount is left on a first screen: run them for a new type.
- **`SettingsController.plainNotices`** is true with the lock on or amounts hidden. `Notifier` then swaps every
  text of the app's own notifications in one place. Whatever shows amounts outside the app reads it too.
- **The buttons of the top bar are narrower on a narrow phone** (`CompactActions`: under 360, or 400 signed in), so that the account's name
  has the room it had before the eye. At 320, signed in, only the plus is left of it, as before this phase.
- **Signing out turns the lock off** where the phone's own lock is no way back in.
- **Checked** on a release build in Chromium, both engines, with a stand-in for Google: the lock at a start with
  nothing shown before it, a half filled form, the wait after five wrong PINs over a reload, Forgot PIN with
  another account and with the right one, in a window and in the same tab.
- **Android download**: 21.66 MB (21,664,267 bytes) after 21.33 MB (21,330,703 bytes), 0.33 MB more, most of it
  `local_auth`; 44.10 MB on the phone after 43.55 MB.
- **Known limits**: who moves the clock of the phone forward skips the wait after five wrong PINs. Google may not
  ask for its password again on a device where that account is signed in, so Forgot PIN is as safe as the device
  itself; Help says so. A push while the app is closed still names the account, the amount and the note.
- Tests: `app_lock_test.dart`, 6. Scenes `hidden`, `lock` and `bar` in the picture run.
- **Not tried**: a real phone (fingerprint, the recent apps picture, the camera, files, ads and sign in now that
  the activity is a `FlutterFragmentActivity`), the live Google sign in, Safari and Firefox. The steps are in
  `docs/checklists/whole-app.md`.

## Phase 34: Crash reports and anonymous counts (2026-12-29)

Decisions 42 to 46 with their defaults. One migration, `0029_crash_reports.sql`, still to be run on the live
cloud: until then the app works as before, a crash report is dropped and the counts are tried again. No local
table, no package.

- **`CrashReport`** (`lib/services/crash_report.dart`): `main.dart` starts the app inside `watch`. Reports wait
  in memory until the first screen is up and the person has read what is sent (`SettingsController.mayReport`).
  `_fields` is the only place that builds what leaves the device; the error's text never does. An error that the
  code catches is not reported. `ViewOnly` is left out, and so is what Flutter itself marks as silent.
- **The web is caught by a zone**: its engine never calls `PlatformDispatcher.onError`. The same error is the
  same kind at the same top three places, not one: on the web the first place is often Dart's own helper.
- **`start` can be called again**: Try again after a failed start makes new settings, and what waits follows
  them.
- **`InstallReport` sends the counts** after the install record, at the start and when the app is left, only
  when they differ. `usageCounts` makes the values, for sending and for Settings alike. A new count needs a line
  there, in Settings, in the privacy texts and in `report_counts`; `shortcut` and `app_language` are in that
  function already.
- **A new account type needs its code in `report_counts`** (rules.md). `test/crash_report_test.dart` does not
  look at the SQL.
- **`_tellUsage` in `app.dart`** shows the notice once to who used the app before, on the page of an account and
  never over a walkthrough, a form or another dialog. Who had deleted what the app sent before starts with the
  switch off and sees no notice. A next notice of this kind should wait for `_guide.busy` too.
- **`phoneInfo()`** gives the phone's model and Android version, over a channel of the app's own.
- **Reading a report from the web**: `pages.yml` builds with `--source-maps` and keeps the maps with its run for
  90 days, never published. `tool/read_crash.mjs` turns the places back into code lines, for both engines, and a
  shortened kind of error into its name. Keep Android without `--obfuscate`, or its reports cannot be read.
- `--dart-define=CRASH_TEST=true` throws one error after the first screen, to try the whole way. Never for a
  release.
- **Checked** on release builds in Chromium, with a stand-in for the cloud that ran each call on a local
  Postgres 16 as `anon`: a new installation, an upgrade from the build before with the notice, the switch,
  Delete this information and on again, both engines, a start that fails, and a cloud without the two functions.
  A report without places is possible: the database's package throws some errors without any.
- **The start**: as before. JavaScript, the ledger on the slowed connection: first visit 23.40 s (23.44 s
  before), repeat 2.07 s (2.19 s); the middle of 3 runs each. `main.dart.js` is 15,834 bytes larger, 4,871
  packed.
- **Android download**: 21.33 MB (21,330,703 bytes), 13,396 bytes more than before, all of it the app's own
  code; 43.55 MB on the phone, as before.
- **Found, not mended** (`findings.md`): on the web, when the database's worker file cannot be fetched at the
  start, Try again stays at "Opening your books" until the page is reloaded. It was so before this phase.
- Tests: `crash_report_test.dart`, 5. Scenes `usage <size>_<look>` in the picture run.
- **Not tried**: the live cloud, a real phone (so neither a report from one nor its model), Play Console, Safari
  and Firefox. Google's page on the data safety form could not be opened, so its own list was not read.

## Phase 33: Prove the app on real phones (part b, three recorded faults, 2026-12-29)

`findings.md` had no new line when part b was started again, so the user chose to have three faults mended
that were known already. The user then closed the phase without the walk: no checklist is ticked, nothing was
tried on a real phone, and a fault that shows later is mended then. No table, no migration, no package.

- **A closed tab no longer holds up the others** (Phase 32, "Stuck at Opening your books"). In
  `lib/data/db/db_factory_web.dart` every message to the shared worker goes through `_ask`. A transaction
  holds the Web Lock `cash_flow.db`, which the browser takes back from a tab that is gone. Who waits longer
  than 1 s and gets that lock ends the transaction that was left behind, once it has changed nothing for 5 s;
  what it had half written is undone. A tab that is only busy keeps its lock and is left alone. A tab that
  never gives the lock back is not waited for longer than 15 s.
- **The worker's address must never change** (`sqflite_sw.js`, no version in it): two workers would each keep
  the books in memory and write over each other. That is why this is mended in the page, not in the worker.
- **"Backup restored" is said when it is true** (Phase 32, "A restore can be lost"). `AppDatabase.saved()` reads
  the book back from the browser's storage until it is the same as the one in use; after 30 s the message
  says that it is not saved yet. The `flush` of `sqlite3` 3.5.2 cannot be used: it returns at once while a write
  runs. A new place that must not lose what it wrote can ask `saved()` too; it reads the whole book, so not after
  every entry.
- **An entry goes up when the app is left**, not only 10 s after it was saved: `CloudSync` sends what waits on
  `AppLifecycleState.hidden`. A sync asked for during one that fails now runs a second later; before, it was
  dropped, so coming back to a phone that had stopped the app could show Offline until the next check.
- After an upgrade of `sqflite_common_ffi_web`, try two tabs again: `_ask` reads the package's own messages, and
  `saved()` how `sqlite3` keeps its files.
- **Checked** on a release build in Chromium, both engines; the build before in JavaScript only:
  - One of two tabs closed or reloaded in the middle of a save: a new tab never opened (20 s limit), now it
    opens after about 7 s with nothing half written. Two closed tabs in a row: 12 s. Busy tabs, with the lock
    and without it (a page still open from the build before), are left alone and their save is kept.
  - A backup of 15,000 entries restored and the only tab closed at once: 2 of 4 came back empty, now 10 of 10
    came back whole. The message comes 1 to 2 s later for that. The tab closed in the middle of the restore:
    the old book, whole.
  - Storage that takes nothing for 30 s gives the second message. A lock that is never given back: another tab
    still restores, after 17 to 20 s.
  - The start is not slower: middle 1,183 and 1,340 ms in two rounds of 13 or 14 openings, against 1,477 and
    1,474 ms before.
- Tests: two in `sharing_sync_test.dart` (sent when the app is left; a sync asked for during a failing one).
- **Android download**: 21.32 MB (21,317,253 bytes), 116 bytes more than before; 43.55 MB on the phone.
- **Not tried**: real phones, the live cloud, Safari and Firefox, a phone that stops the app before the entry
  is sent (it is then sent when the app is opened again, as before).

## Phase 33: Prove the app on real phones (part b, first findings, 2026-12-29)

The user tried sharing between two devices in the web app; `findings.md` has what they saw. The rest of
the walk is still to be done, so part b stays open. No table, no migration, no package.

- **A new role stays.** People of an account go up through `CloudSync._uploadMembers`: a waiting invitation
  is inserted, a role is a plain `update`. Sent as a whole row, the cloud refused it for someone who had
  joined, and the old role came back. The Share page sends at once and follows what a sync brings.
- **An invitation shows by itself.** The cloud hides it from the guest, so the owner's app rings a public
  Realtime channel named after a hash of the address (`_ring`). It carries nothing but "look". Who knows an
  address could ring or listen too, so rings are bundled; a private channel would need a migration.
- **A sync is short.** It asks 12 tables at a time, and only for tables that Realtime reported or does not
  follow (`_changed`, `_live`). Everything is asked for on sign-in, on coming back to the front and every 5
  minutes. Every request of a sync has a time limit; after one runs out, tables are asked for one by one.
- **A shared account comes down whole** (`_pullAccounts`), also after a dropped connection (`getting` in
  `sync_meta`). A device from before gets its shared accounts whole once more, which mends wrong balances.
- `sync()` during a running sync now waits for its end. `syncNow()` sends and asks only for what was reported.
- Tests: `sharing_sync_test.dart`, two devices and a made-up cloud. Also tried on a local Postgres with all
  migrations and an imitation of Realtime. Not tried: the live Realtime and real phones.

## Phase 33: Prove the app on real phones (before part b, 2026-12-29)

`findings.md` was still empty when part b was started: the phones are not walked yet, so part b stays
open. The user had two faults mended that part a had left open. No table, no migration, no package.

- **An entry stays with its account.** The entry form and the debt form keep the account they were opened
  in, by its id. When a sync takes that account away and the app opens another one, the form stays with
  its account's name and what was typed, and Save says "This account is no longer here. Nothing was
  saved." Before, the entry was saved in the account that had opened. `CashFlowApp._mirror` leaves the
  address alone meanwhile, and no walkthrough opens over the form.
- **A viewer is refused in every type.** `LedgerController.write` checks the role that is saved now and
  then runs the work. The `_write` of all 16 controllers goes through it, and so do the debts. A new
  type does the same: `ledger.write(accountId, work)`.
- **How it is said**: refused, `write` calls `onRefused`, where the app shows a dialog (a bar would lie
  under the sheets much is saved from), and throws `ViewOnly`, so the lines after it, such as closing
  the form, do not run. No screen has to catch it. Phase 34 leaves `ViewOnly` out of its reports.
- **A line in a cash book** is refused inside the same transaction when that book has become view only
  (`_mustTakeLine`), so the payment it belongs to is not saved without it. `CashBookChoice` then
  switches itself off, and another book can be chosen.
- **A sync that brings only a new role now tells the screens** (`CloudSync._fixRoles`). Before, the
  buttons stayed until something else arrived or the app was started again, which is what made the
  second fault likely.
- `ViewOnly` moved to `models.dart`. A few small dialogs close before they save (a unit or a cost in
  Rent, a charge in Fees, a customer's payment in Shop): the message shows, but what was typed there is gone.
- Leaving Shopping (Grocery) with Back writes the trip's Cash Out line after the page has closed. Refused
  there, the message says that the purchases are saved and the line is not; the line is then added by hand.
- Tests: 20 more in `viewer_test.dart`, among them one write of every type as an editor and then as a
  viewer. Scenes `taken away` and `refused` in the picture run.
- For Phase 34: in Flutter 3.50.4 the web engine keeps `PlatformDispatcher.onError` but never calls it.
- Not tried, because no session can: two real devices and the live cloud. `expense.md` has the steps.

## Phase 33: Prove the app on real phones (part a, 2026-12-29)

Part a of two: the recorded faults and the checklists. The walk with the phones is the user's
(33.8), and part b mends what it finds. No table, no migration, no package.

- **A viewer is refused on the device.** `LedgerController.addEntry`, `updateEntry`, `deleteEntry` and
  `transfer` read the role that is saved now (`_mustEdit`), so a role changed by a sync under an open
  form counts, and throw `ViewOnly` before anything is written. For a transfer both accounts must be
  ones that can be edited, also when only one half is changed or deleted. An account that a sync took
  off the device is refused too (`ViewOnly.gone`). The entry form, the entry's details and the transfer
  page show the message and keep what was typed.
- **The walkthrough's two old faults** (dead keys after it, "Null check" in the log) were seen in builds
  of Flutter 3.47.7 with the screen reader layer on. The error came from Flutter's own focus code.
  **On 3.50.4 neither could be made to happen**: at the end, by Skip, by Back, on a change of account,
  on becoming a viewer, on a slow connection, with and without a screen reader. So nothing in
  `lib/ui/guide/` was changed. The picture run now fails if the main screen of any type has no keys
  after its walkthrough.
- **Three layouts**: `ViewOnlyNote` says "View only" where the sentence does not fit; an invoice line
  under 420 px has its amount on a line of its own; the pane that overflowed by 57 px was the Shop's
  empty ticket, which now scrolls. Scenes `shop viewer`, `invoice line` and `invited <type>` keep them.
- **`appVersion`** in `lib/core/config/brand.dart` is what Settings and Help show, and a test fails when
  it differs from `pubspec.yaml`: raise both. On the web, Settings adds seven letters of the build.
- **A push is not always a release now**: `pages.yml` runs `tool/analyze.sh` and `flutter test` first,
  and either failing publishes nothing. Look at the run after a push.
- **pdf.js 6.2.108 is in `web/pdfjs/`** (decision 40), 0.5 MB compressed, fetched after the first screen
  and kept for offline use. `window.dartPdfJsBaseUrl` in `web/index.html` points `printing` to it. After
  an upgrade of `printing`, `tool/web_cache_bust.dart` stops the build if it asks for another version.
- **`minSdk` is 24**, written out in `android/app/build.gradle.kts`.
- **`docs/checklists/`**: `README.md` says how, `whole-app.md`, one list for each type, `findings.md`, and
  `release.md`, the routine before every Android update (decision 41). A phase that changes a type
  changes its list.

**16 KB memory pages** (Google Play asks for them from 1 February 2027): every library passes, in arm64 and
in x86_64, and `zipalign -c -P 16` passes for both APKs.

| Library | Brought by | LOAD alignment | End of the read-only part |
| --- | --- | --- | --- |
| `libapp.so` | the app's own code | 64 KB | none |
| `libflutter.so` | Flutter 3.50.4 | 64 KB | with its segment |
| `libsqlite3.so` | `sqlite3` 3.5.2 | 16 KB | with its segment |
| `libdartjni.so` | `jni` 1.1.0 | 16 KB | on a 16 KB page |
| `libbarhopper_v3.so` | ML Kit 17.3.0, by `mobile_scanner` | 16 KB | on a 16 KB page, or with its segment |
| `libimage_processing_util_jni.so`, `libsurface_util_jni.so` | CameraX 1.6.1, by `mobile_scanner` | 16 KB | on a 16 KB page, or with its segment |
| `libdatastore_shared_counter.so` | DataStore 1.1.7, by `shared_preferences_android` | 16 KB | see below |

`libdatastore_shared_counter.so` meets none of Google's three tests for the read-only part to the letter:
it ends 3 KB after its segment. Nothing that is written to shares its last page (the next segment starts
on a later one), which is what the tests are for. Play Console has the last word at the first upload.

- **Android download**: 21.30 MB (21,297,176 bytes), 4,578 bytes more than before; 43.48 MB on the phone,
  as before. Measured before the refusal for an account that is gone was added, a few lines.
- Checked: `flutter test`, 264 pass; `tool/analyze.sh`; 97 scenes of the picture run (every walkthrough,
  the three layouts, transfer, help); the published folder in headless Chromium in both builds: a PDF
  preview online and with the server stopped, with no request to another site, and the version line.
- Not tried, because no session can: a phone, Google sign-in, a push message, the ad banner, TalkBack,
  a printer, WhatsApp, Play Console. The two Play Console Help pages could not be opened from here;
  `release.md` follows what a web search showed of them.
- Open:
  - At 320 px an invoice price of seven digits with paisa scrolls inside its field.
  - In the Shop's ticket the total is not in line with the amounts above it.

## Phase 32: WebAssembly again (2026-12-29)

The published web app now holds two builds from one commit: JavaScript, as before, and WebAssembly in
parts. **Every browser still gets JavaScript.** WebAssembly met every number of the bar (decision 38);
only the user's own try and yes are missing. No table, no migration, no package, and Android is unchanged.

- **The switch** is `allowed` in the head of `web/index.html`: `blink` (Chrome and Edge), `webkit`,
  `gecko`, all `false`. `?engine=wasm` or `?engine=js` in the address chooses for one visit and is not
  saved. The app replaces the address of its first page, so a refresh there is a normal visit again.
- **To switch it on** after the user's yes: `blink: true`, in a commit of its own, and one line in
  `rules.md`, "Looking at the app": a phase that changes a screen tries it once in each build, through
  the switch. **If the answer is no**, 32.5 of the phase says what goes back.
- **Settings**: on the web the version line ends with "WebAssembly" or "JavaScript" (`kIsWasm`).
- **`tool/web_cache_bust.dart`** does for WebAssembly what it did for JavaScript: addresses by build,
  `main.dart_module*.wasm` in `parts-<build>/`, and preloads. The page's script asks what `flutter.js`
  asks (allow list, browser, WebAssembly features, WebGL) and preloads one build only. After a Flutter
  upgrade compare the two; the tool stops if it cannot find what it reads. It needs a build with
  both flags, and it takes the app's own files out of `wasmHashes`: 24 KB that nothing reads.
- **`web/sw.js`** did not change. The page sends it the parts of the build that is running, never both.
- **`node tool/measure_start.mjs --engine js|wasm`** measures one build, and stops if the other one ran.

**Measured** on the published folder of one commit (three runs, the middle one; slowed as in Phase 15).
"Today" is Phase 31, before this phase.

| | Today | JavaScript | WebAssembly |
| --- | --- | --- | --- |
| Downloaded to open, first visit | 4.70 MB | 4.70 MB | 4.42 MB |
| The same with what follows in the background | 6.08 MB | 6.09 MB | 6.72 MB |
| Fast, first visit: frame, ledger | 0.46 s, 1.19 s | 0.48 s, 1.33 s | 0.24 s, 0.81 s |
| Fast, repeat visit: frame, ledger | 0.36 s, 0.81 s | 0.39 s, 0.86 s | 0.13 s, 0.53 s |
| Slowed, first visit: frame, ledger | 20.67 s, 23.36 s | 20.64 s, 23.28 s | 19.04 s, 21.53 s |
| Slowed, repeat visit: frame, ledger | 1.49 s, 2.29 s | 1.18 s, 1.83 s | 0.66 s, 1.19 s |

- On the slowed connection a first visit reaches the ledger **1.75 s sooner** and downloads 0.28 MB less
  to open. The price: 0.63 MB more in the background afterwards, once for each new version.
- JavaScript is not slower than today: nine runs of each in turn gave 1.19 s for both on a first
  visit on the fast connection, and 1.12 s against 1.14 s today on a repeat visit.
- A book of 10,000 entries, scrolled to its end (four runs each, about 765 frames): 335 to 375 frames
  slower than 32 ms in JavaScript, 184 to 195 in WebAssembly. A computer without a graphics card, so
  only the comparison counts.
- Android download 21.29 MB (21,292,598 bytes) and 43.48 MB on the phone: as in Phase 31.
- Tests: none added; 261 pass, the same number as before.
- Checked in both builds in headless Chromium, on the published folder: a book of 20 accounts of all 17
  types made in one build reads the same in the other, both ways (76 pages, over 5,300 lines, word for
  word); an entry added, edited and deleted, with the totals; a PDF preview (with pdf.js served in
  unpkg's place), a CSV, a backup made and restored; after one visit and with no network, every type
  and six more pages; a part that cannot arrive says so, and Try again opens it; a page left open on
  the build before gets the notice, still opens a new part, and reloads whole; a refresh on three report
  pages. With the switch off the 361 requests of a first visit are the same as before. Turning the
  switch on and off again over an open page keeps the book and its totals. With WebGL blocked,
  `?engine=wasm` runs and fetches JavaScript only.
- Not tried, because no session can: Google sign-in and the first sync, the camera scanner, the share
  sheet, printing, notifications, a how-to video, the app on the home screen, a real phone.
- **Two old faults of the web app** found on the way. Both happened in the build before too, so they
  were not touched here. Mended in Phase 33, part b:
  - *Stuck at "Opening your books".* With two tabs open, a tab that is closed or reloaded in the middle
    of a database transaction leaves it open in the shared worker of `sqflite_common_ffi_web`. Every tab
    then waits until all of them are closed. Tailor and Instalment Plans read inside a transaction
    (`TailorRepository.read`, `InstalmentRepository.read`), so for them opening is enough.
  - *A restore can be lost.* When the only tab is closed at once after "Backup restored", the book may
    not have reached the device: 4 of 9 tries at 0 ms, none after half a second.

## Phase 31: Move to Flutter 3.50 (2026-12-29)

The app is built with Flutter 3.50.4 in place of 3.47.7. Nothing under `lib/` or `test/` changed. No
table, no migration, and no package was added or raised on purpose.

- **The version** is named in `.github/workflows/pages.yml` and `tool/cloud_setup.sh`. That script now
  also moves a Flutter that is already installed to its version: before, it left any it found.
- **`pubspec.lock`**: `meta`, `test_api` and `vector_math` moved a small step and `listen` came in, all
  brought by Flutter. Nothing had to be raised to build.
- **The code check is `bash tool/analyze.sh`** (decision 37). It runs `flutter analyze` and passes only
  when every issue is a notice that `package:flutter/material.dart` or `cupertino.dart` is deprecated.
  There are 230: 229 and 1. A new deprecation, an error, or an analysis that broke off fails it.
- **Android**: Gradle 9.5.0, the Android Gradle plugin 9.3.1, Kotlin 2.4.20. The last two are named
  twice, in `android/settings.gradle.kts` and in `android/build.gradle.kts` (for the plugins that pin
  their own): change them together.
- **`EnableHcpp` is `false` in `AndroidManifest.xml`**: Flutter 3.50 has a new way to draw what Android
  itself draws (ads, the video player, the scanner). It is off on the stable channel, but a Flutter
  fetched by its tag, as `tool/cloud_setup.sh` does, counts as master, where it is on. The line keeps
  the drawing as it was for both. Taking it out is a change to try on phones first.
- **`tool/android_size.sh`** builds at the first try. Flutter's own Gradle build asks only the plugin
  portal, which sends whatever is Maven Central's on to Maven Central, and that answers a cloud session
  with "too many requests". The init script now puts the mirror and Google before the portal.
- Android download: 21.55 MB before (21,553,589 bytes), 21.29 MB after (21,292,592 bytes); on the phone
  44.12 MB before, 43.48 MB after. Read from the two built files: the same `minSdk` 24, target 36,
  app id and permissions, and the same manifest but for the line above.
- `main.dart.js`: 4,643,351 bytes before, 4,708,551 after (1,355,666 and 1,378,846 with `gzip -c`).

**Measured** with `node tool/measure_start.mjs` on both builds after the publish step (three runs, the
middle one). Slowed is as in Phase 15.

| | 3.47.7 | 3.50.4 |
| --- | --- | --- |
| Downloaded to open, first visit | 4.67 MB (6.05 MB in all) | 4.70 MB (6.08 MB in all) |
| Fast, first visit: frame, ledger | 0.55 s, 1.43 s | 0.57 s, 1.45 s |
| Fast, repeat visit: frame, ledger | 0.48 s, 1.07 s | 0.47 s, 0.96 s |
| Slowed, first visit: frame, ledger | 20.66 s, 23.34 s | 20.83 s, 23.45 s |
| Slowed, repeat visit: frame, ledger | 1.55 s, 2.41 s | 1.61 s, 2.50 s |

- Tests: none added; 261 pass, the same number as before.
- The 1,947 pictures and 52 PDFs of `test/screenshots_test.dart`, made on both versions: 1,808 pictures
  are the same to the pixel. In 110 only a clock time or a random receipt number differs, and 29 show a
  random draw or order (Committee, Group Expenses) that differs as much between two runs of the old
  version. The text of the PDFs is the same but for the time and those numbers.
- Checked in release web builds in headless Chromium: a cash book and a Debt Tracker made in the build
  before. With that page open the new build went live: a part it had not used yet still opened, the
  notice came, and Reload opened the new build with no file missing and the same entries and totals.
  There an entry was added, one edited and one deleted, and the PDF was previewed and made for
  printing (no print dialog opens there).
- Six scenes of the picture run stop half way, on both versions: `videos` (4) expects a computer
  without internet, and `tailor phone` (2) does not find the field Amount received. Not looked into.
- Open, because a later Flutter turns these warnings into failures: the app applies the Kotlin plugin
  itself ("migrate to Built-in Kotlin"), and so does `firebase_core`, held at 5.0.0 together with
  `firebase_messaging` 17.0.0.
- Open: the move to `material_ui` and `cupertino_ui` is Phase 52. Not tried: the app on a phone, a
  build signed with the real key, a build on the user's own computer.

## Phase 30: Fewer account types (2026-12-28)

The type with the code `bills` is now **Bills, To-do and Subscriptions**: bills and things to do in
one list. Financial To-do is no longer a type, and Project is gone. The grid has 17 types. No table,
no migration, no package, and the local database version stays 21.

- **Saved as `todo`**: `AccountType.fromCode` opens it as `bills`. Its row in `account_types` is
  never rewritten, so an older version still opens it. Anything that asks for an account's type
  gets `bills` for both; only `Account.typeCode` tells them apart.
- **Two books, joined on the way to the screen**: `BillsAndTodo` in `lib/state/bills_and_todo.dart`
  takes a `BillsBook` and a `TodoBook`, each with its own rules as before, and gives the one list
  (`open`, `closed`), the totals, `afford` (now less the bills due up to the day), the marks of the
  month view and the lines of the reports. `Listed` is a sealed row: a bill, a thing to do, or a
  payment under Done and paid. The controllers stay two.
- **The totals**: nothing is in two of them. To pay is the bills due this month and the things to
  pay; what is late to be paid is under Overdue and not in To pay. A Bills account without things
  to do shows the numbers it had. Paid this month counts what was bought and paid, not what was
  collected.
- **Screens** (`lib/ui/bills/`): `BillsHome`, `BillsList` with `Showing` (what the chips, the search
  and a day pressed in the month view leave), `BillsTotals`, `chooseAdd`, `MonthPage`. From 900 px
  the chosen one is beside the list, from 980 px the month view and the cost too. `lib/ui/todo/`
  keeps the form, the pane, Finish and Can I afford it; its home, guide and reports are gone. Add is
  Ctrl+I, Mark done Ctrl+O. A page opened over the list has the route name `todoPageRoute`, or a
  tapped reminder opens its thing behind it.
- **Reports**: `bills-this-month`, `bills-cost-per-year`, `bills-coming`, `bills-real`. The old
  addresses `todo-coming` and `todo-real` say that there is no such report.
- **Guided start**: `GuideLayer` can lead through more than one form. Each ends at a step with
  `saves`, and the next begins at the first `press` after it. A type with one form goes as before.
- **Reminders**: `dueSources` is a list, so a type can have two sources and one that cannot be read
  does not silence the other. The keys are as they were (`bill:` and `todo:`).
- **Project**: an account saved as `project` has no `type`; `Account.isProject` opens the notice,
  where its owner can delete it. Its five tables stay where they are and are not read, written,
  synced or backed up; a new install does not make them. A row of theirs in `sync_outbox` waits for
  ever, is not counted as waiting, and stops nothing (`_countPending`). Migration 0019 stays.
- **Privacy**: the texts use the new name, and now also say that bills are kept, which they had
  left out. The Play Store data safety form does not change.
- **`tool/android_size.sh`** (rule 14) measures what a phone downloads. It counts the libraries of
  arm64 only: the barcode reader brings those of other processors into the APK.
- Android download (`tool/android_size.sh`): 21.63 MB before (21,632,929 bytes), 21.55 MB after
  (21,553,601 bytes); on the phone 44.39 MB before, 44.12 MB after. The phase file's 21.3 and 46.9 MB
  were measured by hand in another way and do not compare with these.
- `main.dart.js`: 4,643,880 bytes before, 4,641,715 after (1,356,058 and 1,354,843 with `gzip -c`):
  2,165 bytes less.
- Tests: `test/fewer_types_test.dart` (6). `todo_test.dart` makes its account with `bills`, and the
  upgrade tests no longer drop the tables of Project; nothing else in them changed.
- `test/screenshots_test.dart`: `bills <size>_<theme>` walks through both kinds, and `types` has the
  notice of a Project account.
- Checked in release web builds in headless Chromium: a Financial To-do, a Project and a Bills
  account made in the build before this phase were opened in the new one. The to-do and the bill were
  there, a bill was added beside the to-do and paid with its Cash Out line, the month view and Coming
  up were read, and the Project account showed its notice and was deleted.
- Open: not tried on a phone (a reminder that was waiting before the update, and tapping one), and a
  sync with the cloud was not tried. The videos of Bills and of the whole app show the old names
  until the user makes them again; their tours are drawn and checked, and Bills is estimated at
  169 seconds.

## Phase 29: Videos in the app (2026-12-25)

**Watch the video** on the empty screen of a new account, beside How to use it, and in Help: the
video of the open type, the general one, and All videos. It plays on the page `/video/<code>`. No
table and no migration. `webview_flutter` and `web` are named in `pubspec.yaml`; other packages
brought both before.

- **The list** is `lib/services/how_to_videos.dart`: it reads the table `how_to_videos` after the
  first screen and when the app comes back, once a day, or once an hour while a row has no real
  address. `SettingsController.howToVideos` keeps the YouTube id of each, by code. A code without
  one has no button, and any error leaves the list as it was.
- **The player** is `video_frame_web.dart` (a YouTube frame) and `video_frame_io.dart` (the same
  frame in a web view, given the address of the web app, or YouTube refuses with "Error 153").
  Windows, macOS and Linux open the browser.
- **A frame takes every press in its place**, also one on a dialog drawn over it. `pageCovered` in
  `app_router.dart` tells when something lies over the page, and the frame then lets presses
  through. Anything else that is ever drawn over a frame needs the same.
- `topicsFor(null)` gives the topics every type has.
- The video pauses when its tab or the app goes out of sight, so Open in YouTube is not heard twice.
  `eraseAll` keeps the list, which is the app's and not the person's.
- Looked at in a browser with a stand-in for the cloud, and with YouTube's own player and sample
  video: it opens, starts and pauses. Open: the web view on a real phone (sound at once, full
  screen, Back), which cannot be tried in a cloud session.

## Phase 28: How-to videos (2026-12-25)

Twenty videos, one for each account type and one for the whole app (`cashflow`), 1080 x 1920, each
under three minutes, with subtitles. They are not in the repository: the user has them and puts
them on YouTube. Nothing in `lib/` and no package changed.

- **For the next phase**: the address of each video is in the table `how_to_videos`, by the code of
  its type; `cashflow` is the general one. They are upright, so the player in the app has to be
  too (9:16).
- **Making them again** (`README.md`, "How-to videos"): `tool/videos/make.sh <code>` or `all`. It
  copies the app to a work folder (`app_copy.py`: Roboto where a style names no font, no real name,
  number or brand), draws the screens from the test harness (`capture.sh`), speaks (`say.py`),
  writes the speech back to text and shows what differs (`listen.py`), and draws the video
  (`draw.py`). A line is only spoken again when its words or the pace change.
- **The voice and its pace** are `SPEAKER` and `PACE` (letters a second) in `film.py`, with the
  pauses in `say.py` and `draw.py`. It is `F4` of Supertonic 3, which the user chose by ear from
  twelve short samples after not liking three voices of Kokoro. It hurries short lines, so
  `say.py` gives each line the time its letters need. Its licence (OpenRAIL-M) asks that people
  are told the voice is made by a computer: every description in `docs/videos.md` says so, and the
  app must say so too where it shows the videos.
- **They start as the viewer does** (the user's wish): `fresh()` in `tour.dart` makes a new account,
  the tour puts the first entry in it, and `later()` gives its name to the full account of the
  examples and takes its place. No video is longer than the first set.
- **What each one says**: `tour_app.dart`, `tours_personal.dart` and `tours_business.dart`, one
  `say` for each scene, on the examples of `_seed` in `test/screenshots_test.dart`. They are `part` files of that test,
  so `flutter analyze` reports their errors only when that file is analysed too. A button that is
  renamed in the app shows up as `PROBLEM <type> <scene>` when the screens are drawn.
- **To know before changing them**: a dialog sits on the outer navigator, so `close()` pops that one
  first. Typing gives a field a cursor that blinks, so it is let go before the last picture. A
  finder that searches again for every element runs out of memory on long pages (`_Block` does it
  once). A line of more than about 76 letters takes three rows and touches the screen below it. A script named `copy.py` hides Python's own `copy`.
- Mended after it, in the app: twelve month names lay over each other under the charts of a phone
  (`charts.dart` now names as many as fit, always with the last), and three forms of
  `grocery_forms.dart` let go of a text field while their dialog was still closing.
- The addresses of the videos are in Supabase, not in the repository: table `how_to_videos`,
  migration `0028_videos.sql`, by the code of the type, with placeholders that open nothing until
  the user replaces them there. Tried on Postgres 16 with Supabase's auth stubbed: it runs after
  0001 to 0027 and runs twice, everyone reads, nobody writes, and a replaced address stays.
- Open: the voice was compared with the script by a program; nobody has listened to all of it.

## Phase 26: Instalment Plans (2026-12-24)

Database version 21: new tables `instalment_settings`, `instalment_plans`, `instalment_people`,
`instalment_changes`, `instalment_dues` and `instalment_payments` (device and cloud,
`AppDatabase.instalmentTables`). Cloud migration `supabase/migrations/0027_instalments.sql`, tried
on Postgres 16 with Supabase's auth stubbed: it runs after 0001 to 0026, runs twice, lets an editor
write, shows a viewer the rows but refuses their writes, and hides them from a non-member. The
Instalment Plans type (code `instalments`) is `ready`. Nothing is written outside its own tables
and `people`, except the cash book line the user asks for. No new package.

- **For later phases to reuse**: `Sheet` papers have three new parts, `SheetBeside` (blocks side by
  side), `SheetTable` (goes on to the next page row by row) and `SheetSign` (lines to sign), and
  `wide: true` makes an A4 page. `DueItem.once` is a reminder that comes on its day only and is
  never overdue. `phoneHas` moved from the Tailor to `lib/core/utils/phone_search.dart`.
  `LedgerRepository.updateEntry` takes a `txn`, as `addEntry` and `deleteEntry` do.
- **The days** (`lib/state/instalment_lines.dart`): `splitPrice` (whole amounts rounded up, the
  last takes the rest), `splitByAmount`, `instalmentDays` (counted from the first day, so the 31st
  comes back) and `PlanLines.of`, which pays the oldest first. A due row's `change_id` names the
  change that made its list; the newest list counts whole and the older ones are the history. So
  two devices that both move the days never leave two lists added together.
- **Rules** (`lib/state/instalments.dart`): late, finished and stopped plans, totals for one side at
  a time (`SideTotals`; collect and pay are never added). Finished is worked out, not stored. A
  receipt says what was left when it was written, also after the days are moved. Received in a
  month is the money that came in it, with advances; money given back is shown apart. Still to come
  is all that is left and not late.
- **Changed from the phase file**: the role in `instalment_people` is `other` (it is the seller
  when I pay), `instalment_settings` also has my own identity card number, for the agreement only,
  and a stopped plan can be started again. A plan's price and days are locked once a payment is
  written; Move the days is the way to change them.
- **Papers** (`lib/state/instalment_paper.dart`): agreement and statement on A4, receipt on A5 or
  an 80 mm roll. Only the agreement has identity card numbers; a test reads every other text.
- **Screens** (`lib/ui/instalments/`): `InstalmentsHome` (from 900 px the chosen plan or person on
  the right; Ctrl+I takes a payment, Ctrl+N writes a plan), the plan form with `ScheduleEditor`,
  `PlanPane`, `PersonPane`, four reports, the guide and the Help topic. Typing another name over a
  picked person clears that person's phone, identity card and address, so they never go on someone
  else's plan; Still them brings them back.
- **Reminders** (`instalmentsDue`): one each day for all I collect (due today and late), and one for
  each plan I pay, before, on and after the day.
- Tests: `test/instalments_test.dart` (11). Older upgrade tests also drop `instalmentTables`.
  `test/screenshots_test.dart`: `instalments <size>_<theme>`, `reports instalments` and
  `guide instalments`.
- `main.dart.js`: 4,627,138 bytes before, 4,637,176 after (1,353,723 with `gzip -c`): 10,038 bytes
  more (0.2 %). The screens are not in it.
- Built beside Phase 25 and merged after it, so it is database version 21 and migration 0027. In a
  browser, a database made by the published version 20 with a to-do in it upgraded with the to-do
  kept, then took a plan and a payment.
- Checked in a release web build in headless Chromium: the guide, a plan of 60,000 with 12,000 in
  advance over 12 months, a restart, a payment also written as Cash In, the receipt, the agreement
  and the statement saved as PDF and picture, a known person picked and changed, and the reports.
- Open: not tried on a phone (the contact picker, the share sheet with WhatsApp, a receipt printer,
  the notification itself), and the print dialog was not opened. Migration 0027 was run in Supabase
  on 2026-12-25; a sync with it was not tried. In a browser with a screen reader's layer on, the field being typed in was emptied when
  it was scrolled out of sight, and the list of known names took the focus after one letter; with
  the layer off neither happens. Other forms were not tried for it.

## Phase 25: Financial To-do (2026-12-24)

Database version 20: new tables `todo_items`, `todo_steps` and `todo_payments` (device and cloud,
`AppDatabase.todoTables`). Cloud migration `supabase/migrations/0026_todo.sql`, tried on Postgres 16
with Supabase's auth stubbed: it runs after 0001 to 0025, runs twice, gives the same part ids as the
app and refuses writes by a viewer or a non-member. The Financial To-do type (code `todo`) is
`ready`. Nothing is written outside its own tables and `people`, except the cash book line the user
asks for. No new package and no server function.

- **For later phases to reuse**: `DueItem` has `at`, a time of its own in minutes (one reminder at
  that time in place of the three on the day; without it the times are as before), and `address`,
  which the notification carries. `thingAddress(accountId, id)` writes one, and a tap sets
  `openThing` (`lib/state/open_thing.dart`) after opening the account; a main screen that reads it
  can open the thing. Only the to-do does so today. `DuesBar(labels: null)` leaves its totals out.
  `LedgerRepository.addEntry` takes an `id`, for a line two devices may both write.
- **Rules** (`lib/state/todo.dart`): `TodoBook` works out the groups, totals, `afford`,
  `comingUp` and `finishedIn`. This week is the next six days. Other is in no total. What repeats is
  counted on each of its days. An item has the day its repeats are counted from (`repeat_from`) and
  the one of those days it stands for (`repeat_on`), so putting one off, or bringing it forward,
  moves only that one.
- **Two devices offline** (`lib/data/repositories/todo_repository.dart`): the next one, its steps,
  the payment that finished it and that payment's cash book line take made ids (`todoPartId`).
  `CloudSync` uploads a next one just made only when the cloud has none with its id, so it never
  opens again what someone finished.
- **Told when someone else finishes one** (`lib/services/todo_notices.dart`): by the app itself after
  a sync, under the setting Changes in shared accounts.
- **Screens** (`lib/ui/todo/`): `TodoHome` (from 900 px the chosen one on the right; Ctrl+I
  finishes, Ctrl+N adds), `openTodoForm`, `finishTodo`, `TodoPane`, `AffordRow`, two reports, the
  guide and the Help topic.
- Tests: `test/todo_test.dart` (12). Older upgrade tests also drop `todoTables`.
  `test/screenshots_test.dart`: `todo <size>_<theme>`, `reports todo` and `guide todo`. In a cloud
  session its button and chip text is drawn as blocks, and `tailor phone_light` stops near its end;
  both were so before this phase.
- `main.dart.js`: 4,617,307 bytes before, 4,627,138 after (1,350,536 with `gzip -c`): 9,831 bytes
  more (0.2 %). The screens are not in it.
- Checked in a release web build in headless Chromium: a new account with its guide, a thing with two
  steps, finishing it at 16,200 with the cash book line, undo, a reminder at its set time, and its tap
  from Settings and from another thing, at phone and desktop width.
- Open: not tried on a phone (the reminder itself, tapping it with the app closed, the contact
  picker). Migration 0026 was run in Supabase on 2026-12-25; a sync with it was not tried. Android may show a reminder some minutes
  after its time: an exact alarm needs a permission this app does not ask for. Read in the code, not
  tried: if one person finishes a repeating thing and undoes it while another, offline, finishes it
  too, the cloud keeps the next one deleted, and it has to be added again by hand.

## Phase 24: Tailor (2026-12-24)

Database version 19: new tables `tailor_settings`, `tailor_customers`, `tailor_garments`,
`tailor_fields`, `tailor_sets`, `tailor_values`, `tailor_orders`, `tailor_items` and
`tailor_payments` (device and cloud, `AppDatabase.tailorTables`). Cloud migration
`supabase/migrations/0025_tailor.sql`, tried on Postgres 16 with Supabase's auth stubbed: it runs
after 0001 to 0024, runs twice, gives the same part ids as the app and refuses writes by a viewer
or a non-member. The Tailor type (code `tailor`) is `ready`. Nothing is written outside its own
tables and `people`, except the Cash In line the user asks for. No new package.

- **For later phases to reuse**: `Sheet` (`lib/state/sheet.dart`) describes a paper in parts
  (head, facts, sums, figures in boxes, note, rule). `sheetPaper(title, sheets, by:)`
  (`lib/ui/reports/drawn_sheet.dart`) gives the `Paper` that `openPaper` of Phase 23 shows, sends,
  prints and saves; `SheetPdf` prints the same parts on A5 or an 80 mm roll.
- **The pictures** (`assets/tailor/`, 84 small SVGs) are made by `tool/make_tailor_pictures.dart`:
  three figures, front and back, and a tape line for each measurement laid over them. Change the
  drawing there and run it, never the files. `FigurePicture(figure, code)` and
  `FigureThumb` (`lib/ui/tailor/figure_picture.dart`) show them. On the web they are fetched when a
  Tailor is opened, not with the app (`tool/web_cache_bust.dart` leaves them out of the list).
- **The starting list** (`lib/data/models/tailor_start.dart`): eight garments, 26 pictures with a
  line each on how to take it, and `localWord(field, country)`. Garments and fields take ids made
  from the account and their code (`tailorPartId`).
- **Rules** (`lib/state/tailor.dart`): `TailorBook` works out what is due, late, ready and owed.
  A set of measurements is never changed, only added; an order's garment names its set, also one
  deleted on another device. `TailorUnit` reads and writes 40½, 40 1/2 and 40.5, and turns inches
  to centimetres; each set keeps the unit it was taken in. Money received on an order that
  another device cancelled still counts as received, and the order says so. Numbers given twice
  offline are marked on the later one (`clash`) and mended with one tap.
- **Papers** (`lib/state/tailor_paper.dart`): the receipt never has a measurement, the work slip
  never a price or a phone number, and the identity card number is on no paper at all.
- **Screens** (`lib/ui/tailor/`): `TailorHome` (from 900 px the chosen order or customer on the
  right; Ctrl+I receives, Ctrl+N takes an order, Ctrl+M measures), `MeasurePage`, `OrderForm`,
  `OrderPane`, `CustomerPane`, the garments pages, four reports, the guide and the Help topic.
- **Reminders** (`tailorDue`): the day before a delivery or a trial, on the day, and while late.
- Tests: `test/tailor_test.dart` (11). Older upgrade tests also drop `tailorTables`.
  `test/screenshots_test.dart`: `tailor <size>_<theme>`, `tailor pictures`, `reports tailor` and
  `guide tailor`.
- `main.dart.js`: 4,601,132 bytes before, 4,617,307 after (1,347,830 with `gzip -c`): 16,175 bytes
  more (0.4 %). The screens and the pictures are not in it.
- Checked in a release web build in headless Chromium: the setup, a customer, measuring with the
  keyboard, an order of 6,000 with 2,000 in advance, the receipt as a picture and a PDF, the work
  slip as a PDF, a part payment, delivery with the rest, a restart, and the Orders report.
- Open: not tried on a phone (the camera for the cloth, the share sheet with WhatsApp, a receipt
  printer, the notification itself), and the print dialog was not opened. Migration 0025 was run in
  Supabase on 2026-12-25; a sync with it was not tried. A browser keeps Ctrl+N for a new window, so on the web that key (also of
  Invoices, Clinic and Grocery) works only where the app is installed.

## Phase 23: Bus Fare (2026-12-24)

Database version 18: new tables `bus_settings`, `bus_vehicles`, `bus_photos`, `bus_routes`,
`bus_fares`, `bus_timetable`, `bus_trips`, `bus_tickets`, `bus_ticket_seats`, `bus_payments` and
`bus_costs` (device and cloud, `AppDatabase.busTables`). Cloud migration
`supabase/migrations/0024_bus.sql`, tried on Postgres 16 with Supabase's auth stubbed: it runs
after 0001 to 0023, runs twice, takes the rows the app sends, gives the same part ids as the app
and refuses writes by a viewer or a non-member. The Bus Fare type (code `bus`) is `ready`. Nothing
is written outside its own tables and `people`, except the two cash book lines the user asks for
when closing a trip. New package: `share_plus` (decision 24).

- **For later phases to reuse**: `openPaper(context, Paper)` (`lib/ui/reports/paper_page.dart`)
  shows a paper drawn as widgets and sends it as a picture or a PDF, prints it (`PaperSize`: A4,
  half page or receipt roll) or saves it. It shares files with `share_plus`, and downloads them
  where the browser cannot share. A paper whose text is not all Latin
  letters becomes a PDF of drawn pages (`PicturePdf`), so an Urdu name reads right; the PDF
  reports of every type still have Latin letters only. `IdCardField` (`lib/ui/people/`) and
  `lib/core/utils/id_card.dart` (`idCardEnd` for the last four) are the identity card number.
  `TypeReport(above:)` puts a widget between the totals and the tables; the camera scanner takes a
  title and a hint; `CashBookChoice(words:)` takes its own text.
- **Seats** (`lib/data/models/bus_seats.dart`): `SeatPlan.make(count, stand:, style:)` works out
  the rows (`SeatStand`: 2 and 2, 2 and 1, 1 and 1, van; `SeatStyle`: standard, executive, and
  sleeper with a lower and an upper level; at most 120 seats), with `renamed`, `without` and
  `beside`. `lib/ui/bus/seat_map.dart` draws it: flat shades, no gradient.
- **Rules** (`lib/state/bus.dart`): a trip keeps its own copy of the route, fares, bus and seats.
  `TripState` works out each seat (`SeatLook`; `twice` when two phones sold one offline; `toPlace`
  for a seat a changed bus no longer has), the money (`fares`, `collected`, `toCollect`,
  `cashInHand`, `leftOver`) and `toSettle` of a cancelled trip. `TicketSums` spreads a discount over
  the seats in whole cents. A trip is final once `trip.lastDay` (the day it arrives) is over; the
  repository refuses below the screen (`BusLocked`), the cloud does not, so what was done offline
  in time still uploads. Money that comes later is a new line on its own day (`BusDay.later`).
- **Tickets** (`BusRepository`): `saveTicket(reserve:)` takes no money with a reservation; money
  confirms it. Changing a reservation leaves it reserved. One that ran out frees its seat, and
  booking that seat cancels it. `cancelTicket(refund:)` keeps the rest as income; `moveTicket`
  takes the money along; a payment stays while money given back depends on it. A timetable trip's
  id is made from its timetable row and day (`BusRepository.tripId`), so it is added once.
- **Papers** (`lib/state/bus_paper.dart`): the QR code holds the ticket number only. The full
  identity card number is on the passenger list and nowhere else.
- **Screens** (`lib/ui/bus/`): `BusHome` (from 780 px the bus beside the trips, from 1080 px the
  form or ticket on the right; Ctrl+I issues, Ctrl+O reserves), `TripBoard`, `BookingForm`,
  `TicketPane`, `TripMoney`, the setup pages, six reports, the guide and the Help topic. The day
  bar's calendar shows how full each day is. Bookings and Rentals now says it is for whole hires.
- **Reminders** (`busDue`): in the morning of a trip with seats reserved and not paid.
- Tests: `test/bus_test.dart` (14). Older upgrade tests also drop `busTables`.
  `test/screenshots_test.dart`: `bus <size> <theme>`, `reports bus` and `guide bus`.
- `main.dart.js`: 4,479,003 bytes before, 4,601,132 after (1,343,765 with `gzip -c`): 122,129
  bytes more (2.7 %), shared parts and `share_plus`. The screens are not in it.
- Checked in a release web build in headless Chromium: the walkthrough, a trip, two seats sold to
  a name in Urdu with an identity card number, the ticket and passenger list as PDF and picture, a
  restart, closing with a cash book line, and the Day report.
- Open: not tried on a phone (the camera scan, the share sheet with WhatsApp, a receipt printer,
  the photo picker), and the print dialog was not opened. Migration 0024 was run in Supabase on
  2026-12-25; a sync with it was not tried. The two faults of the
  walkthrough that were written down here are gone since Flutter 3.50.4 (Phase 33).

## Phase 27: Guided start (2026-12-24)

No database change, no migration and no package. Built before phases 23 to 26.

- **`Spot(id, {of, ready, child})`** (`lib/ui/guide/spot.dart`) names a button, a field or a row
  the walkthrough can point at. `of` is the item of a row, so the one just saved is found among
  older ones. `ready` is for a place with more than one field, or a choice beside a field. It
  must not stand around an `Expanded`.
- **`GuideStep`**: `.press` (goes on when the button is pressed), `.fill` (goes on with Next,
  Enter or when a filled field is left), `.look` (Next, or a press) and `.help`, the last step of
  every type. The step with `saves: true` is the gate: before it the form, after it the main
  screen. Each type's steps are a const list, `<code>Guide`, in `lib/ui/<code>/<code>_guide.dart`,
  exported from its home file so they arrive with the type's own part. `typeGuide` in
  `lib/ui/parts.dart` finds them.
- **`GuideController`** decides when it opens. An account made on this device is put in
  `SettingsController.guideDue`; one that came by sync, a backup or an invitation is not. It
  opens if the type is not in `guideSeen`, the account is empty (`LedgerRepository.isEmpty`), can
  be written to, the welcome is over and the first sync is done. Asked again once its part has
  arrived, as an entry may be saved by then. `finish()` marks the type as seen; `show()` is Show
  me around.
- **`GuideHost`** stands around the app in `MaterialApp.router(builder:)`. **`GuideLayer`** is a
  part of its own (`guidePart`): after each frame it finds the step's spot, asks the app what a
  touch there would reach, scrolls to it, and draws the dark, the hole, the arrow and the box. A
  spot that is not there for 0.7 seconds is passed over. `LedgerController.writes` tells it that
  something was saved.
- **Traps**: `Spot.guiding` keeps a field's own Enter from saving while the walkthrough leads to
  the first save, because on the web Enter in a field acts even when a key handler has taken it.
  A field's list of suggestions lies over the page, so whether a page is on top is asked at five
  heights and not only in the middle. `clearSnackBars` drops a bar still in line without
  completing its `closed`, so `app.dart` offers the new version again after the walkthrough.
- **`EmptyState(help: true)`** adds **How to use it**. **Show me around** is first on the Help
  page when the open account can be written to. `Ads.covered` takes the banner away.
- The budget dialog of Grocery scrolls now: with the keyboard up at 320 px its field was hidden.
- Tests: `test/guide_test.dart` (starts after the welcome and again while empty; not over an entry
  saved meanwhile; the first account of a type only, not after Skip; not a second one, one from
  elsewhere or a viewer's; the form, a tap in the dark, Back and Skip on the screen).
  `test/screenshots_test.dart`: `guide <code> <phone|desktop> <light|dark>` walks a type from the
  first step to the last, checks that the box never lies over the bright place, and keeps a
  picture of every step.
- `main.dart.js`: 4,460,666 bytes before, 4,479,003 after (1,308,259 with `gzip -c`): 18,337 bytes
  more (0.4 %): `Spot`, the controller, the host, the loader and the settings. The overlay and the
  steps are not in it.
- Checked in a release web build in headless Chromium: the cash book on a computer by keyboard
  alone and on a phone by touch, the Shop up to Charge, Grocery, a restart in the middle, and a
  first entry saved before the walkthrough's part had arrived. Also walked with text twice as
  large at 360 x 640, and at 320 x 568.
- Open: not tried on a phone (its keyboard, Back, TalkBack, the banner) nor with a real first
  sync. In Committee and Group Expenses, with very large text or at 320 px, the box lies over Add
  until the keyboard is closed. A screen reader can reach the rest of a form while a field is
  filled in.

## Small changes asked for between phases (2026-12-24)

- **`AccountActions`** (`lib/ui/home/widgets/account_actions.dart`): the right of every account's
  top bar, written once: the bell, **?** (Help, the open type's topics first), light or dark,
  then the screen's own buttons as `children`. A new type's main screen uses it. The buttons
  come first: they are all shown at every width, and the name gives way.
- **`AccountTitle`**: under 600 px the name alone, without the account's type: as many letters as
  fit, 7 at most, then three dots (a name of 8 is whole). Under 2 letters it goes and only the
  plus stays (the cash book, signed in, at 320 px), which then opens the account switcher; Add
  account is in there.
  From 600 px the whole name, and on the web the type above it; never in the Android app. An
  account that can only be viewed has an eye before its name. The pill is 34 px high, 38 with the
  type, and its plus is drawn at 24 px with a tap area of 32.
- **Search** in the cash book and the Debt Tracker now takes the focus, and the keyboard opens.
  The trap: `autofocus` does nothing where a `Focus(autofocus: true)` around the page already has
  the focus. A field that appears later on such a page must be given it with `requestFocus`.
- Checked: `flutter test`; pictures of every type's bar at 320, 340, 360 and 384 px, light, and
  the cash book and Bills in dark; a release web build in headless Chromium at phone size (search
  tapped and typed into, ? opens Help). Not tried on a phone.

## Phase 22: Clinic (2026-12-21)

Database version 17: new tables `clinic_details`, `clinic_doctors`, `clinic_services`,
`clinic_visits`, `clinic_visit_lines`, `clinic_payments`, `clinic_costs` and `clinic_payouts`
(device and cloud, `AppDatabase.clinicTables`). Cloud migration
`supabase/migrations/0023_clinic.sql`, tried on Postgres 16 with Supabase's auth stubbed: it
runs after 0001 to 0022, runs twice, gives the same line ids as the app, and its rules refuse a
visit for another account's doctor, a line with a made up version 5 id, a flag other than 0 or
1, a payment to another account's doctor, and reads of another user's rows. The
Clinic type (code `clinic`) is `ready`. Nothing is written outside its own tables and
`people`, except the Cash In lines the user asks for. Decision 19 holds: no column, screen,
report or PDF has a diagnosis, a prescription or a test result.

- **Shares** (`lib/state/clinic.dart`): `ShareKind` percent, fixed (per patient) or none. A
  visit keeps the doctor's rule as it was when taken (`share_kind`, `share_value`) and each line
  whether the share applied, so a later change to a doctor or a service does not alter what was
  earned. `VisitSums` in whole cents: a discount is spread over the services by their fees, and
  the share is on the shareable services after their part of it; `shareCents` never gives more
  than that base; a free visit charges nothing and earns no share. A doctor's owed amount is
  everything earned on visits up to now less everything paid to them, whatever the period.
- **Tokens**: never stored. `ClinicBook.of` numbers each doctor's visits of a day by time, then
  when they were made, then id, so visits taken offline on two phones take their place.
- **Money**: `VisitState` (charged, paid, owed, overpaid after an edit), `ClinicDay` (patients,
  per doctor, charged, discounts, owed, collected by `PayMethod`, and `drawer` = cash collected
  less costs and doctor payments marked as from the cash), `PatientDue`, `DoctorShare`,
  `ClinicReceipt` (one receipt over several visits). `allocate` pays the oldest visit first and
  refuses more than is owed. `followUp` is true when the patient was seen within
  `follow_up_days` before this visit (0 turns it off).
- **Repository and controller**: `ClinicRepository` (`setUp`, `saveDetails`, `saveDoctor`,
  `setDoctorLeft`, `deleteDoctor`, `saveService`, `deleteService`, `saveVisit`, `setSeen`,
  `setNext`, `deleteVisit`, `receive`, `deleteReceipt`, `addCost`, `deleteCost`, `payDoctor`,
  `deletePayout`, `partId`, `starterId`) and `ClinicController`. A visit with payments cannot be
  deleted, nor edited below what was paid (`ClinicLocked`); a doctor with visits or payments is
  marked left instead of deleted. Age is kept on the visit (`people` is not changed); `ageOf`
  gives the last.
- **Receipts**: `visitReceipt` and `paymentReceipt` give a `MoneyReceipt`, so the PDF door is
  unchanged.
- **Reminders** (`clinicDue`): the morning of a patient's next visit date (nudge at 10:00), from
  their latest visit only, so it stops once they come. Key `clinic:next:<visit id>`.
- **Screens** (`lib/ui/clinic/`): `ClinicHome` (setup first; a day bar to open another day; the
  day's numbers; doctor chips; due back today; the tokens with a tick to mark seen; from 900 px
  the tokens on the left and `VisitPane` with the patient's earlier visits on the right; Receive
  payment and New visit with Ctrl+I and Ctrl+N). `VisitFormPage` (patient by name or phone, the
  follow up offer, services with fees for that visit, free visit, discount and reason, next
  visit, paid now with a cash book choice). The receive form and receipt sheets, setup and the
  details, doctor and service forms, and `money_pages.dart`: Doctors and shares with Pay doctor,
  Costs, Close the day and Patients who owe. `PersonNameField` takes `byPhone`.
- **Reports** (`clinic_reports.dart`): Daily summary (each day of a month with a visit or money,
  up to today), By doctor (patients, charged, share, paid to them in the period, owed to them
  now), By service (times and fees before discount), Patient dues.
- Tests: `test/clinic_test.dart` (12 visits at 40% give 4,800 and 3,000 paid leaves 1,800; 1,800
  less 300 with 1,000 paid is 1,500 charged and 500 owed, the share 333.33; fixed and no share
  and the cap; tokens per doctor per day; a free visit; a day closing at 7,800; the follow up
  offer; dues oldest first; the visit receipt; on the device: a part paid visit with its Cash In
  line, a payment over two visits, taking it back, the refusals, seen, a share kept after a
  rule change, Pay doctor and the drawer; reminders; upgrade from version 16 and old backups;
  sync waiting for 0023 and a visit from another phone taking token 1).
  `test/screenshots_test.dart` renders Clinic (`clinic_*`) and its reports. The older upgrade
  tests drop the clinic tables too.
- `main.dart.js`: 4,447,707 bytes before (1,298,772 with `gzip -c`), 4,457,259 after
  (1,301,273): 9,552 bytes more: the tables' SQL, the type, its four menu entries, its due
  source, the Help topic and the privacy lines. No clinic screen or report is in it.
- Open: tried in a release web build in headless Chromium (a Clinic account made and set up, a
  visit owed, a payment with Ctrl+I and its receipt, the Daily summary by its address), not on a
  phone; printing, the PDF share sheet and WhatsApp are not tried. Migration 0023 is not run in
  Supabase: until then the clinic waits on the device. Costs and doctor payments are not written
  in a cash book. The privacy policy now lists a Clinic account's patients' names, phone numbers
  and optional age; the Play data safety form may need "Name" and "Phone number" under personal
  info if they are not already declared: check it.

## Phase 21: Bookings and Rentals (2026-12-20)

Database version 16: new tables `booking_items`, `bookings`, `booking_lines`, `booking_charges`
and `booking_payments` (device and cloud, `AppDatabase.bookingTables`). Cloud migration
`supabase/migrations/0022_bookings.sql`, tried on Postgres 16 with Supabase's auth stubbed: it
runs after 0001 to 0021, runs twice, gives the same line and charge ids as the app, and its rules
refuse a booking for another account's person, an end before the start, a line or charge id made
for another place or kind, a payment of nothing or of an unknown kind, a payment or line on
another account's booking or thing, and writes by a viewer or a non-member. The Bookings and
Rentals type (code `bookings`) is `ready`. Nothing is written outside its own tables and
`people`, except the Cash In and Cash Out lines the user asks for.

- **Dates**: a whole-day booking keeps its calendar days as midnight UTC (`Booking.toRow`), so
  it reads the same day in every time zone; a booking with times keeps real moments. A span is
  `[from, to)`: whole days run to the start of the day after the last. `bookingLength` gives
  days and hours (hours round up, at least one).
- **Free and overbooked** (`lib/state/bookings.dart`): `heldAt` sweeps the holds of an item (at
  the same moment one hire ends before the next starts); `BookingBook.free(item, span, except:)`.
  A booking holds nothing once cancelled, up to its return once back, and through today while it
  is out past its end. Saving refuses more than is free (`BookingFull`, with how many are free);
  lowering a thing's count below what is booked is refused too. Bookings that came in by sync
  over the count all show "Overbooked by N", every booking sharing that time, not only the two.
- **Money**: `BookingSums` (things, charges, discount, total) in whole cents; `lateCharge` at the
  booking's rate (a price per booking adds nothing). `BookingState`: paid is payments less money
  given back plus a deposit kept; the deposit held is apart and is income only when kept, on the
  day the booking closes; a cancelled booking's value is what was kept. One receipt can hold a
  payment and a deposit (`BookingReceipt`); only the payment is written as Cash In. Cancelling
  gives the rest back and writes a Cash Out line in the cash book the payments went into, as far
  as they went in. Payments on a cancelled booking cannot be taken back.
- **Repository and controller**: `BookingRepository` (`saveItem`, `deleteItem`, `save`,
  `handOver`, `returned`, `cancel`, `receive`, `deleteReceipt`, `partId`) and
  `BookingController`. Editing a booking keeps each line's own charge and name.
- **Papers**: `BookingPaper` in `lib/state/booking_paper.dart` (kept apart so the PDF door does
  not pull the bookings logic into the first download), `BookingPdf` (slip, and the final bill
  once returned), `bookingReceipt` for `MoneyReceipt`.
- **Reminders** (`bookingsDue`): the day before a booking starts, on the day things are due back
  and every day after while not back, and while money is owed after the return. Keys
  `bookings:start:<id>`, `bookings:back:<id>`, `bookings:owed:<id>`.
- **Screens** (`lib/ui/bookings/`): `BookingsHome` (phone: today, overbooked notices, going out,
  coming back, to collect, out now, coming up, the calendar one tap away; from 900 px the
  calendar, today and notices on the left and the chosen day's bookings and booking on the right;
  Receive payment and New booking with Ctrl+I and Ctrl+N), `BookingFormPage`, the receive form
  and receipt sheet, the return and cancel forms, `BookingItemsPage`, `BookingPane`.
  `BookingCalendar`, `BookingTile` and `BookingStatusPill` are in `booking_widgets.dart`.
  `DuesBar` takes an optional `lastColor` for its fourth total.
- **Reports** (`booking_reports.dart`): Bookings (month by month for a year, from the first
  month with a booking or money), Use (each thing for a month or a year: bookings, days booked,
  use and what its lines earned), Dues (by customer and by booking), Deposits (held now, and
  given back or kept in a period).
- Tests: `test/bookings_test.dart` (54,000 less 20,000 leaves 34,000; 50 free of 200 and a
  refusal offering 50; two offline bookings both overbooked by 50; a day late adds 2,000 and the
  late chairs stay held; a 10,000 deposit with 1,500 damage gives 8,500 back and only 1,500 is
  income; a cancellation keeping 5,000; the slip and final bill; on the device: payments with a
  Cash In line, a return, a cancellation with its Cash Out line, the refusals; reminders; upgrade
  from version 15 and old backups; sync waiting for 0022 and a booking from another device).
  `test/screenshots_test.dart` renders Bookings (`bookings_*`) and its reports. The older upgrade
  tests drop the booking tables too.
- `main.dart.js`: 4,438,280 bytes before (1,296,663 with `gzip -c`), 4,447,707 after
  (1,298,772): 9,427 bytes more: the tables' SQL, the type, its four menu entries, its due
  source, the Help topic and the privacy lines. No bookings screen or report is in it.
- Open: tried in a release web build in headless Chromium (a Bookings account made, a thing
  added, two bookings on one day, a payment with Ctrl+I and its receipt, the Bookings report by
  its address), not on a phone; printing, the PDF share sheet and WhatsApp are not tried.
  Migration 0022 is not run in Supabase: until then bookings wait on the device. A deposit is
  never written in a cash book, so a deposit kept counts as income in the reports without a
  Cash In line. The privacy policy now lists a Bookings account's things, customers and
  bookings; the Play data safety form needs no new data type, but check it.

## Phase 20: Grocery and Ration (2026-12-20)

Database version 15: new tables `grocery_items`, `grocery_months`, `grocery_lines` and
`grocery_purchases` (device and cloud, `AppDatabase.groceryTables`). Cloud migration
`supabase/migrations/0021_grocery.sql`, tried on Postgres 16 with Supabase's auth stubbed: it
runs after 0001 to 0020, runs twice, gives the same month and line ids as the app, and its rules
refuse a month id that is not its account's and month, a month not on the 1st, an item line id
made for another month or item, a purchase of nothing, a line or purchase naming another
account's month or line, and writes by a viewer or a non-member. The Grocery and Ration type
(code `grocery`) is `ready`. Nothing is written outside its own tables, except the Cash Out line
a trip is asked to write.

- **Stable ids**: `GroceryRepository.monthId(account, month)` and `lineId(month, item)` (uuid v5;
  `grocery_month_id` and `grocery_line_id` in SQL give the same), so a month started on two
  devices is one month and an item has one line in it. The starter list's items take
  `starterId(account, name)`, so setting up on two devices before a sync gives one list. A line
  with no item is something bought that was not on the list. Money is kept to the cent and
  quantities to a thousandth.
- **Purchases**: each is its own row with a `trip_id`, so two people ticking one item offline
  both count (more bought than planned shows as over). A trip writes at most one Cash Out line
  (`finishTrip`, note "Grocery at <shop>: a, b, c and N more"), also when the shopping view is
  left by Back or by closing it; taking a purchase back deletes that line and writes it again
  for the rest of the trip, when the cash book can be changed, and says so when it cannot. A
  line removed on one device while bought on another still counts, as an extra. A line planned
  with no price takes the first price paid.
- **Prices** (`lib/state/grocery.dart`): `GroceryBook` (`latestPrice`: the last paid, or a price
  typed after it; `priceAt` the end of a month; `changeSinceLastMonth`, `changeSince`,
  `cheapestShop`, `plan` for a new month at the usual quantities and latest prices,
  `suggestedBudget`, `shops`), `GroceryMonthState` (budget, planned, spent, left, over budget,
  to buy, bought, extras, by category), `GroceryLineState` (done, partly, over, extra, the
  change). Each line keeps its own unit; prices bought in another unit are never compared with
  today's. `priceChangeText` gives "up 8%", "down 5%" or "no change".
- **Repository and controller**: `GroceryRepository` (items, `startMonth`, `setBudget`,
  `addToMonth`, `setPlanned`, `removeLine`, `buy`, `finishTrip`, `undo`, `lastCashBook`) and
  `GroceryController`, with the cash books for the tick, the trip and the Cash Out lines.
- **Screens** (`lib/ui/grocery/`): `GroceryHome` (the month's numbers, still to buy and bought
  by category, earlier months with the arrows; from 900 px the list on the left and the numbers
  and categories on the right; Buy and Add item with Ctrl+O and Ctrl+N; the menu has Household
  items, Send the list, Change the budget and Start the new month), `GrocerySetupPage` (the
  starter list, editable, or Skip), `ShoppingPage` (still to buy first, large rows, the trip's
  total, spent and left of the budget always in sight, the date kept inside the month, the Cash
  Out tick), `BuyFormPage`, `AddToMonthPage`, `ItemsPage`, `ItemPage` (latest price, changes,
  cheapest shop, a price line, every purchase) and the line sheet.
- **Reports** (`grocery_reports.dart`): This month (by category, and what was not on the list),
  Price changes (since three months ago and since last month; a row opens the item), By month
  for a year.
- Tests: `test/grocery_test.dart` (the 2,400 and 1,300 and up 8% example, over budget by 1,500
  with an extra, two trips and two people over the plan, price changes and the cheapest shop, a
  new month and starting it twice, a trip's Cash Out line and taking one back, the starter list
  twice, a line removed while bought elsewhere, a new unit, upgrade from version 14 and old
  backups, sync waiting for 0021 and a purchase coming down). `test/screenshots_test.dart`
  renders Grocery (`grocery_*`) and its reports. The older upgrade tests drop the grocery
  tables too.
- `main.dart.js`: 4,430,722 bytes before (1,293,733 with `gzip -c`), 4,438,280 after
  (1,296,663): 7,558 bytes more: the tables' SQL, the type and its three menu entries. No grocery
  screen or report is in it.
- Open: tried in a release web build in headless Chromium (a Grocery account made, the starter
  list used, December started with a budget, flour bought in the shopping view with the Cash Out
  tick and the view left by Back, the line's Cash Out shown, This month opened by its address),
  not on a phone; Send the list, the PDF share sheet and printing are not tried. Migration 0021
  is not run in Supabase: until then the list waits on the device. Two devices that both start
  the same month offline write the same rows, and the later upload wins for the budget and the
  quantities. A purchase is filed under the latest month started and dated inside it. The
  privacy policy now lists a Grocery account's items, prices and shop names; the Play data
  safety form needs no new data type, but check it.

## Phase 19: Invoices (2026-12-20)

Database version 14: new tables `invoice_settings`, `invoice_items`, `invoices`, `invoice_lines`
and `invoice_payments` (device and cloud, `AppDatabase.invoiceTables`). Cloud migration
`supabase/migrations/0020_invoices.sql`, tried on Postgres 16 with Supabase's auth stubbed: it
runs after 0001 to 0019, runs twice, and its rules refuse settings whose id is not its account's,
an invoice for another account's person, an estimate with a number, a line or payment on another
account's invoice, a line id made for another invoice, a payment of nothing and writes by a
viewer. The Invoices type (code `invoices`) is `ready`. Nothing is written outside its own tables
and `people`, except the Cash In lines the user asks for.

- **Rules for a new type**: `rules.md` has "A phase that adds an account type": names from the
  type's code, one table set and migration, the book apart from the screens, its own part,
  reports in the same phase, Help, privacy, pictures, then `ready: true`. Phases 20 to 22 follow
  it.
- **Numbers without a counter**: the next number is the larger of `start_number` and one past the
  highest number given, cancelled ones included (`InvoiceRepository._nextNumber`,
  `InvoiceBook.nextNumber`), so devices only add invoices. Two devices issuing offline can give
  one number twice: `InvoiceState.clash` marks the one issued later, `renumber` gives it the next.
- **Lines with stable ids**: `InvoiceRepository.lineId(invoice, n)` (uuid v5, and
  `invoice_line_id` in SQL gives the same), so two devices changing one invoice offline write
  the same rows. Money is kept to the cent and quantities to a thousandth when saved, as the
  cloud keeps them. `InvoiceState.overpaid` shows when a change on another device left more paid
  than the total.
- **Money rules** (`lib/state/invoices.dart`, `lib/state/invoice_paper.dart`, whole cents):
  `InvoiceSums` (each line, then the discount, never past the subtotal, then tax on what is
  left), `InvoiceState` (total, paid, balance, `lateDays`, `InvoiceStatus`: estimate, unpaid,
  part paid, paid, overdue, cancelled; only issued and not cancelled ones count), `InvoiceBook`
  (this month's invoiced and received, outstanding, overdue, `allocate` paying a customer's
  oldest invoice first and refusing more than they owe, `receipts` grouped by `receipt_id`,
  `byAge` in `InvoiceAge` groups, `monthSales`), `CustomerState`, `invoicePaper`,
  `customerStatement`, `invoiceText`, `invoiceReceipt`, `invoiceAskText` and the `invoicesDue`
  reminder source (on the due day and while overdue).
- **Repository and controller**: `InvoiceRepository.save` (an estimate or invoice with a new or
  known customer; refused with `InvoiceLocked` once money is on it or it is cancelled), `issue`,
  `renumber`, `cancel` (not with money on it), `deleteEstimate`, `receive` (one receipt id, one
  Cash In line), `deleteReceipt` (takes the line back), saved items and settings.
  `InvoiceController` wraps it, with the cash books for the tick.
- **Shared**: `CashBookChoice` (`lib/ui/dues/cash_book_choice.dart`) is "Also record as Cash In
  or Cash Out"; Staff's `CashOutChoice` now uses it. `MoneyReceipt` and `ReceiptCard` are reused
  for payment receipts.
- **PDFs** (`lib/services/invoice_pdf.dart` through `Pdf.invoice` and `Pdf.invoiceStatement`):
  the invoice or estimate (business, Bill to, number and dates, lines, subtotal, discount, tax,
  total, paid, balance due, note, footer) and a customer's statement (invoices and payments in
  date order with what is owed after each).
- **Screens** (`lib/ui/invoices/`): `InvoicesHome` (what is owed and overdue, search, filters
  All, Unpaid, Overdue, Paid, Estimates; from 900 px the chosen invoice beside the list; Receive
  payment and New invoice with Invoiced, Received, Outstanding and Overdue, Ctrl+I and Ctrl+N;
  the menu has Customers, Business details and Saved items), `InvoicePane` and `InvoicePage`
  (Issue, Edit, PDF, Print, Send, Send a reminder, Cancel or Delete, the payments),
  `openInvoiceForm` (customer, date and due date with On receipt, 7, 15 and 30 days, lines with
  suggestions, discount, tax, note, totals as you type, Save as estimate or Issue),
  `openReceiveForm` (one invoice or a customer's oldest first, the split shown as you type, how
  it was paid, the Cash In tick) then `showInvoiceReceipt`, `CustomersPage`, `CustomerPage`
  (billed, paid, owed, statement, reminder), `InvoiceSettingsPage` and `SavedItemsPage`.
- **Reports** (`invoice_reports.dart`): Sales and Tax month by month for a year, Outstanding in
  age groups, By customer; a row opens the invoice or the customer.
- Tests: `test/invoices_test.dart` (the 4,725 example with part paid and paid, cents, overdue by
  N days and the age groups, oldest first and never more than owed, estimates and cancelled
  numbers, a number given twice, month sales and tax, the paper, statement, receipt and PDFs,
  numbers and payments with the Cash In line on the device, stable line ids and rounding, paid
  past the total, the reminder, upgrade from version 13 and old backups, sync waiting for 0020).
  `test/screenshots_test.dart` renders Invoices (`invoices_*`) and its reports. The older
  upgrade tests drop the invoice tables too.
- `main.dart.js`: 4,422,137 bytes before (1,292,069 with `gzip -c`), 4,430,722 after
  (1,293,733): 8,585 bytes more: the tables' SQL, which the app needs on start, the type, its four menu entries and
  the reminder hook. No invoice screen or report is in it.
- Open: tried in a release web build in headless Chromium (an Invoices account made, an invoice
  issued, a part payment and its receipt, the Sales report opened and refreshed), not on a
  phone; printing, the PDF share sheet, the contact picker and WhatsApp are not tried. Migration
  0020 is not run in Supabase: until then invoices wait on the device. The Tax report is always
  in the menu (the menu is the same for every account of a type) and says when no invoice has
  tax yet. An invoice cannot be dated after today. The privacy policy now lists an Invoices
  account's customers and invoices; the Play data safety form needs no new data type, but check
  it.

## Phase 18: Reports for the business types (2026-12-20)

No table, no database version, no migration, no package: a report only reads.

- **The reports**, each at `/report/<name>` with Phase 17's `ReportView`, `ReportDoc` and
  `PdfReport.doc`: Shop Sales (by day or by month, `shop_reports.dart`), Stock and Customer
  dues, with the five cash book reports after them in the menu; Rent and Tenants Collection,
  Arrears and Units (`rent_reports.dart`); Fee Collection Collection, Unpaid and By group
  (`fee_reports.dart`); Staff and Salary Payroll and Advances (`staff_reports.dart`); Project
  Budget and Profit (`project_reports.dart`). Each home file exports its reports, and
  `typeReport` in `parts.dart` names them, so they come with the type's download.
- **Collection** (`lib/ui/dues/collection_report.dart`): one page for any type with monthly
  dues, a year month by month: expected, collected (by the day the money came) and still owed.
  Rent and fees both use it.
- **Links, not copies**: `ReportView.links` holds buttons to what the type already has (a
  shop's tab through `openShopTab`, a project's statement and summary PDF), and
  `ReportTable.onTap` makes a row open something on screen only (a Payroll row opens that
  month's salary slip). The PDF ignores both.
- **Added to the books** (tested in `test/reports_business_test.dart`):
  `RentBook.monthTotals(month)` (`RentMonth`; `expected`, `collected` and `outstanding` now read
  it), `FeeTotals.of(..., month:)` and `FeeBook.totals(groupId, month)`,
  `FeeBook.inGroupAt(groupId, month)` with `MemberState.groupIdIn` and `memberIn` (a member who
  moved counts in the group of that month), `MemberState.owingSince`, `ShopStats.uncosted` (sold
  with no cost price, all counted as profit) and `statsBy(sales, months:)`,
  `StaffState.advancesGivenIn(month)`, `ProjectBook.budgetLeft`.
- A PDF with eight or more columns is printed on its side (it was more than eight).
- **Three dot menus** (asked for during the phase): every menu row that was a `ListTile` is now
  `MoreRow` at `menuRowHeight` (44), in `lib/ui/widgets/common.dart`. The cash book's More menu
  has Sort by (Date, Notes) and Order (Newest, Oldest, or A to Z, Z to A) as two rows of
  choices, then Select date range, Print and Transfer money; Backup and restore and Your name
  and address left it (they are in the side menu and Settings).
- Help: each business type's topic names its reports.
- `main.dart.js`: 4,417,898 bytes before (1,290,370 with `gzip -c`), 4,422,131 after
  (1,291,956): 4,233 bytes more. No report page is in it; what grew is the 13 menu entries and
  the new More menu.
- Checked: `flutter test` (162 pass); pictures (`reports_*` for every report at phone and
  computer width in light and dark, with each report's PDF; `transfer_*` and `group_*_more` for
  the menus); a release web build in headless Chromium: `/report/rent-collection` opened and
  refreshed. The code review's six findings were fixed.
- Open: not tried on a phone; the print dialog was not opened; the reports were not opened in a
  browser with real data of each type (the pictures were).

## Phase 17: Reports for the personal types (2026-12-20)

No table, no database version, no migration, no package: a report only reads.

- **One report shape** (`lib/ui/reports/type_report.dart`): `ReportView` takes a `ReportDoc`
  (title, account, period, `ReportTotal`s, `ReportTable`s; `lib/services/report_table.dart`)
  and shows the totals as tiles, then the tables, or a chart in their place (`chart`, with
  `below` under it). Each table is a grid on a computer (the first column takes what is left,
  the others their text's width, scrolling sideways when too wide) and a list on a phone, where
  the first cell is the line's title and the last its figure. `ReportTone` colours a figure
  (good, bad, warn, muted). `ReportPeriodBar` chooses and steps a `Period`. Save as PDF and
  Print are in the top bar. Phase 18 builds its reports from these.
- **One PDF builder**: `PdfReport.doc` (`lib/services/pdf_report.dart`) through
  `Pdf.doc(doc, profile)`: the header with your name, totals four to a row, then the tables;
  on its side when a table has more than eight columns.
- **Addresses**: `/report/<name>` (`Routes.report`). `typeReports` in `menu_items.dart` holds
  each report's label, icon and address, written out. The route loads `typeReportPart`
  (`type_report_page.dart`), which finds the type from `typeReports`, shows "No such report"
  for an unknown name, and for an account of another type says which type the report is for
  and lists those accounts to switch to. Otherwise it shows `typeReport(type, name)`
  (`parts.dart`) from the type's own part: each type's home file exports its
  `<type>_reports.dart`, so the pages come in that type's download. A Phase 18 type adds its
  line to `typeReports` and to `typeReport`, and a `<type>Report(name)` beside its home.
- **The reports**: Debt Tracker Balances and Due dates (`debt_reports.dart`), Savings Goal
  Progress and Saved by month (`savings_reports.dart`, `NetBarChart` in `charts.dart`, by
  person in a shared account), Committee Rounds and Payments (`committee_reports.dart`,
  twelve rounds to a table), Bills and Subscriptions This month and Cost per year
  (`bills_reports.dart`), Group Expenses Balances (with who pays whom) and Spending (by
  person and by title, all time, a month or a year; `group_reports.dart`). Each reads its
  type's controller as its home does, so the totals are the home's own.
- **Added to the books** (tested in `test/reports_test.dart`): `PersonDebt.given`, `taken`,
  `settled`; `DebtBook.dueLots` with `DueWhen` (overdue, this week = today and six days on,
  later); `SavingsBook.byMonth` (`SavedMonth`, with `byWho`); `BillsBook.monthLines`
  (`BillLine`: the same days and amounts as Overdue, Due this month and Paid this month);
  `GroupBook.spending` (`GroupSpending`, a period or all time); `CommitteeBook.behind`.
- **Transfer** (asked for during the phase): it left the Manage menu. Transfer money is in a
  cash book's More menu, in a cash book's Options in Accounts (`/transfer?from=<id>`,
  `Routes.transferFrom`) and on a shop's Sales tab; other types have none. `/transfer` still
  opens it.
- **Help** (asked for during the phase): the menu's Help and about is now Help, and How to use
  the app left the menu (Help links to it). Help shows the open account type's own topics
  first (`topicsFor` in `how_to_use_page.dart`; each `HelpTopic` names its types), and hides
  the questions that are about a cash book in other types. The five types above each got a
  step naming their reports. The welcome popup no longer says "(optional)" after name and
  address.
- `main.dart.js`: 4,412,401 bytes before (1,288,172 with `gzip -c`), 4,418,610 after
  (1,290,765): 6,209 bytes more. No report page is in it: what grew is the ten menu entries,
  which the menu shows before any type is loaded, the `/report/<name>` route, the loader of
  `typeReportPart`, and the Transfer move in screens that were already there.
- Checked: `flutter test` (157 pass); pictures (`reports_*`, `transfer_*` and `help_*` in
  `test/screenshots_test.dart`, every report at phone and computer width in light and dark,
  a report of another type with and without such an account, an unknown address, and each
  report's PDF drawn from the same `ReportDoc`); a release web build in headless Chromium: a
  Debt Tracker made there, `/report/debt-due-dates` opened and refreshed.
- Open: not tried on a phone; the print dialog and the on-screen PDF preview were not opened
  in a browser. The `frontend-design` skill is not available in a cloud session; the look follows the
  existing report pages.

## Phase 16: The menu (2026-12-20)

No table, no migration, no package. Decision 13: closed, the sidebar is a rail of icons.
The user saw the pictures and said yes, and asked for one change: the plus in the account
title (`AccountTitle` in `lib/ui/home/widgets/account_switcher.dart`, Add account) is now an
outlined circle with a green plus, no longer a filled one.

- **The menu of a type** (`lib/ui/navigation/menu_items.dart`): `menuFor(type)` gives the three
  sections. The first is named after the open account's type and holds Home, a Reports group
  when the type has reports, and the Activity log for cash books; Manage and App are the same
  everywhere. **`typeReports`** is the one place a type declares its reports: a `MenuItem`
  each (outlined icon, filled icon, label, address, search words). Only Expense Tracker and
  Shop are in it, with the four cash book pages (Insights, Account summary, Transactions, PDF
  and CSV). Phases 17 and 18 add a type's line there and its route in `app_router.dart`;
  nothing else in the menu changes. The file imports no screen, so a type's menu costs the
  first download nothing. `menuItems(type)` is the flat list the search (Ctrl+K) uses.
- **`MenuButton`** and **`SidebarIcon`** (`lib/ui/navigation/menu_button.dart`, also exported by
  `app_menu.dart`): the sidebar button, drawn in code at the icon size and colour, and the
  button that opens the drawer. All twelve top bars use `MenuButton`; a new account screen
  does too.
- **Rows** (`MenuRow` in `app_menu.dart`): 40 px, round ends, the current page filled with the
  primary colour at low strength, its icon filled and green, its label heavier. `MenuList`
  draws sections (a small capital label, a thin line between them), `_GroupRows` the Reports
  group (arrow, its pages beside an upright line) and `_RailGroup` the same group in the rail
  as a small menu beside its icon. The group opens by itself on arriving at one of its pages;
  only what the person chose is saved (`SettingsController.menuGroupOpen`).
- **The rail** (`AppSidebar` in `app_shell.dart`): `_LogoButton` at its top is the logo, which
  gives way to the sidebar button under the pointer or keyboard focus (120 ms fade, none with
  less motion) and opens the sidebar on a click or tap. The logo no longer goes home from the
  rail, so Home is a row. Ctrl+B, Ctrl+K, resize, reset and the remembered width and state
  are untouched (`_Sidebared`).
- **Before the ledger is read**: `SettingsController.lastTypeCode` is the type of the account
  open last time, saved by `LedgerController` whenever an account is loaded. `MenuList` uses
  it while there is no account yet, and the frame at start-up (`_Frame` in `lib/boot.dart`)
  marks the page of the address it starts on. `web/index.html` draws the sidebar button in
  the phone top bar and the logo where the rail has it.
- **A cash book report with another type open** (`lib/ui/reports/report_data.dart`):
  `cashBookOpen(context)` and `AllCashBooksNotice`. Insights and the Activity log then show
  every cash book in place of the open account, and all five pages say so in a notice. Their
  addresses are unchanged.
- `main.dart.js`: 4,404,673 bytes before (1,275,395 compressed), 4,414,325 after (1,278,168):
  9,652 bytes more, the menu's own code.
- Checked: `flutter test` (151 pass); pictures (`menu_*` in `test/screenshots_test.dart`:
  computer open, group closed, on a report, rail, rail with the pointer on the logo, rail's
  Reports menu, a Debt Tracker open and in the rail, Insights and Activity with it open;
  phone bar and drawer; tablet; each light and dark); and a release web build in headless
  Chromium: the same views, a Debt Tracker and a Shop made there, Ctrl+B, Ctrl+K, Tab to the
  logo then Enter, drag to resize, two clicks to reset, width, rail and group kept over a
  reload, `/insights`, `/account-summary`, `/transactions`, `/reports` and `/activity`
  opening their pages, less motion, and the logo in the page's own loading frame on the same
  pixels as in the app. `--dart-define=SCALE=2` now draws the pictures twice as sharp.
- Open: not tried on a phone or a real tablet (the tablet menu was looked at as a picture).
  From the keyboard the rail is reached only after tabbing through the page, as before. The
  `frontend-design` skill is not available in a cloud session; the look follows the phase
  file. The ten other types have Home alone in their section until Phases 17 and 18.

## Phase 15: Fast start (2026-12-20)

No table, no migration. `flutter_svg` left `pubspec.yaml`; `vector_graphics` is a direct
package and `vector_graphics_compiler` a build-time one (decision 12).

**Measured** with `node tool/measure_start.mjs` (headless Chromium, release builds made as the
deploy makes them, five runs, the middle one). Slowed is 1.6 Mbps down, 750 kbps up, 150 ms
delay, processor slowed four times, at phone width. Before is the branch as Phase 14 left it.

| | Before | After |
| --- | --- | --- |
| `main.dart.js` | 6.72 MB, 1.96 MB compressed | 4.40 MB, 1.28 MB compressed |
| Downloaded to open, first visit | 5.26 MB | 4.58 MB (5.41 MB once the rest is fetched in the background) |
| Fast, first visit: frame, ledger | 1.29 s, 1.29 s | 0.41 s, 1.03 s |
| Fast, repeat visit: frame, ledger | 1.16 s, 1.16 s | 0.37 s, 0.78 s |
| Slowed, first visit: frame, ledger | 28.29 s, 28.29 s | 20.30 s, 22.85 s |
| Slowed, repeat visit: frame, ledger | 2.99 s, 2.99 s | 1.30 s, 2.17 s |

The page's own loading screen shows as early as before (0.03 s fast, 0.26 s slowed). The
released app's `main.dart.js` is 5.11 MB, 1.51 MB compressed.

- **Parts** (`lib/ui/parts.dart`): every `import ... deferred as` of the screens is in this
  one file, with a `Part` and a builder for each: the ten account types (`typeParts`,
  `typeHome`), report pages, charts, Help, How to use, the privacy policy, the invitation QR
  code, the invitation scanner and the shop's camera scanner. `Part`, `PartView` (a loader in
  the centre, Try again if it cannot arrive, an optional `frame` around them) and `loadPart`
  (for a button) are in `lib/ui/widgets/part.dart`. A new screen that should not be in the
  first download gets its line in `parts.dart` and in `warmParts`, which makes every part ready
  at start on phones and desktops, where they are inside the app. 154 part files, 2.28 MB.
- **PDF doorway** (`lib/ui/reports/pdf_door.dart`): `Pdf.print` and `Pdf.preview` take a
  `PdfMaker` from `Pdf.report`, `Pdf.receipt`, `Pdf.shopReceipt`, `Pdf.shopLabels`,
  `Pdf.projectSummary` or `Pdf.projectStatement`. Nothing else imports `pdf` or `printing`
  (`pdf_room.dart` is the library behind the door). A new PDF gets a maker there.
  `MoneyReceipt` and `receiptNumber` moved to `lib/services/receipt.dart`, `ReportProfile`,
  `ReportSection` and `reportCsv` to `lib/services/report.dart`, `receiptText` to
  `lib/state/shop.dart`; `ReportActions.previewPdf` is now `Pdf.preview`.
- **Reminders**: `Reminders` takes `dueSources` (`lib/services/due_sources.dart`), a map from
  account type to its source, and reads only the types that have an account. A phase with a
  new due source adds its line there. The delay that restarts on each change was already
  there (2 seconds). `GoalNotices` starts when there is a Savings Goal account.
- **Start-up** (`lib/boot.dart`): the database opens beside dates and sign-in; the country
  gets 0.8 seconds on the first run and still lands when it comes later; the 250 ms pause is
  gone. After the first screen: the italic font (web), Firebase, then sync, notifications,
  reminders, ads. The first frame waits for the settings and the logo, then draws `_Frame`:
  the real `AppSidebar` (or the top bar under 1080 px) in the chosen theme, not pressable,
  with the loading bar or the failure notice where the page will be. `AppSidebar` and
  `AppMenu` take `footer: false` for it, `MenuList` takes whoever signed in last time as
  signed in until sync exists, and `SidebarSize` holds the sidebar's sizes.
  `web/index.html` draws the same frame from `localStorage` (theme, sidebar width, rail).
  Phase 16 changes the menu: keep `_Frame` and the page's CSS in step with it.
- **SVG**: `pubspec.yaml` compiles `assets/brand/logo.svg` and `assets/icons/types/` when
  the app is built, with the optimisers off, so they are drawn pixel for pixel as before.
  Each type icon file now holds its type's colour (no `currentColor`): change it together
  with `AccountType.color`. `BrandMark.preload` decodes the logo before the first frame.
- **Fonts**: on the web italic is taken off the list of fonts fetched before the first frame
  (`lateFont` in `tool/web_cache_bust.dart`) and read after the first screen. Phones are
  unchanged. The three other weights are all drawn on the first screen, so they stay.
- **Deploy** (`tool/web_cache_bust.dart`, `web/sw.js`): parts move to `parts-<build>/` and
  are asked for through `dartDeferredLibraryLoader`. Once the ledger is up the page sends
  the service worker every part and every asset; it keeps them, six at a time. A new
  worker keeps the build it replaces until the build after, for the page still running it.
  The database's files are fetched once the app's code and the engine are in. Tried with
  two builds on a local server: a page of the first asked only for `parts-<first>/`, got them
  from the device with the worker, and "not found" with Try again without it.
- **Lists and rebuilds**: `LazyList` and `CardRow` (`lib/ui/widgets/lazy_rows.dart`) build
  rows as they scroll, with widgets above and below, and draw rows that look like one Card.
  16 lists use them (entries by notes, activity, notifications, debt, goal, bill and project
  history, fee members, rent units, employees, Pay everyone, group expenses, shop sales,
  credit lines, the customer picker, labels). 17 of the 23
  `context.watch<LedgerController>()` are now `context.select`; six stay (the filtered
  entries, their totals, a history that reloads on every change).
- **APK**: `dart tool/build.dart` builds one APK per processor type.
- **WebAssembly (decision 11): left out.** It builds, and the database and PDFs work in it,
  but it does not split into parts: the app is one file of 2.11 MB compressed against
  1.28 MB, so a first visit downloads 4.91 MB against 4.58 MB and its ledger comes at 23.97 s
  against 22.85 s on the slowed connection. Repeat visits are faster (slowed: 0.86 s and
  1.50 s against 1.30 s and 2.17 s). Google sign-in and the scanner could not be tried here.
- `LedgerController.load` with 10,000 entries: 83.5 ms here, 84.1 ms on `main` (the middle
  of 31 runs each, a timing that is not kept as a test).
- Checked in headless Chromium on release builds: after one visit and with the network off,
  a cash book, an account of each of the ten other types, Insights and a PDF preview open; a
  refresh on `/insights` and on `/account/<uuid>?period=monthly` stays there; with dark
  chosen on a light system no frame is light; a database that cannot open shows the step,
  the error, Try again and Copy details inside the frame. `flutter test`: 151 pass, and the
  523 pictures render (the picture run calls `warmParts` first: inside a scene a part would
  wait for ever on an earlier scene's fake clock).
- Open: not built or measured here:
  the APK (no Android SDK), so its size and the start on a real phone are for the user.
  A phone that installs a per-processor APK takes only those afterwards. A type opens with
  30 to 55 small part files; the compiler offers no way to merge them from `flutter build`.
  In 32 pictures one or two pixels on a card's side border differ by at most 6 in 255 from
  before (rows drawn one by one). Not tried against the live Supabase project.

## Phase 14: Clean-up (2026-12-20)

No code changed and nothing a person can see changed: a release web build gives the same
`main.dart.js` before and after (6,716,986 bytes, the same SHA-256). No table, migration or
package.

- **Comments** (decision 9): every comment in `lib/`, `test/` and `tool/` was read. 536 stay,
  each one line, where it records a trap, a reason the code cannot show or a business rule;
  1,408 went, with every class description, banner and "what the next line does". The three
  `// ignore:` lines stay. `lib/` went from 62,874 lines (2,264 KB) to 60,448 (2,127 KB).
  Flutter's template comments left `pubspec.yaml`, `analysis_options.yaml` and
  `web/index.html` (6,440 to 5,585 bytes, the only one of these that is downloaded).
- **Rule 10** in `rules.md` now says this: a comment that is in the code is there for a reason,
  so read it before changing the code under it. The long explanations that went (how each
  type's tables work, the money rules) are still in this file, phase by phase.
- **Tests**: nine screen-test files went (`boot`, `empty_state`, `flow`, `google_button`,
  `routing`, `sidebar`, `system_bars`, `usage_stats`, `welcome`), and the screen tests inside
  `privacy_policy_test` and `delete_account_test`. `flutter test` now runs 151 tests in 18
  files, plus `screenshots_test.dart`, which decision 10 keeps as the way to look at screens.
- **`test/viewer_test.dart`** is new. Since Phase 33 it is plain tests of the refusal below the
  screens.
- Phase 15 rebuilds the start-up screen: the trap its deleted test
  guarded (no Navigator before the real router, or the web address is overwritten) is now a
  one-line comment on `_BootShell` in `lib/boot.dart` and a line in `phase-15-fast-start.md`.

## Phase 13: Project (2026-12-19)

Database version 13: new tables `projects`, `project_headings`, `project_price_changes`,
`project_costs` and `project_receipts` (device and cloud, `AppDatabase.projectTables`). Cloud
migration `supabase/migrations/0019_project.sql`, tried on Postgres 16 with Supabase's auth
stubbed: it runs after 0001 to 0018, runs twice, and its rules refuse a project whose id is not
its account's, a client or heading of another account, a starting heading id taken from another
account, a price change of nothing and writes by a viewer. The Project type is `ready`, so every
type in the grid is now ready. Nothing is written outside its own tables and `people`.

- **One project per account**: the `projects` row has the account's id as its own, like
  `staff_settings`. The four starting headings (Materials, Labour, Transport, Other) have ids
  derived from the account id (`ProjectRepository.headingId`, uuid v5; `project_heading_ids` in
  SQL gives the same ids), so two devices setting up one project offline write the same rows.
- **Money rules** (`lib/state/project.dart`, whole cents): the agreed price is the first price
  plus every `project_price_changes` amount (signed), so offline changes on two devices both
  count. `ProjectBook`: agreed, received, still to come, spent, budget, over budget, profit so
  far (received less spent), expected profit (agreed less budget, none without a budget),
  `byHeading` (`HeadingState` with planned, spent, left, over by; costs under no heading or a
  removed one in a "No heading" bucket), `agreedAt`, `priceSteps`, `lines` (newest first, by kind
  and heading) and `daysLeft`. `ProjectStatement` and `projectStatement` (price, changes,
  payments, balance due, and its text); `projectReceipt` gives a `MoneyReceipt` per payment.
- **Finished**: `ProjectRepository` refuses any add, change or delete with `ProjectFinished`
  while `finished_on` is set, inside the write's transaction; `reopen` clears it. Updates and
  deletes match the account and skip deleted rows.
- **PDFs** (`lib/services/project_pdf.dart`): `ProjectPdf.summary` (client, price and its
  changes, payments, costs by heading with planned and left or over, profit) and
  `ProjectPdf.statement` (price, payments, balance due), A4 and many pages when long.
- **Shared**: `DuesBar` gained `instead`, shown in place of the two buttons (a finished
  project's notice). The default is as before.
- **Screens** (`lib/ui/project/`): `ProjectHome` (phone: the job, profit and budget cards, then
  the history with chips; from 900 px the history on the left and the numbers on the right;
  Receive payment and Add cost, Ctrl+I and Ctrl+O; Statement at the top; the menu has Project
  details, Change the price, Summary as PDF and Mark finished or Reopen), `openProjectForm`
  (client, price, days, budget rows; a heading with costs cannot be removed), `openCostForm`
  (heading chips with New heading, the budget effect as you type, bill photo on Android),
  `openReceiveForm` then the receipt, `openPriceForm` (raise or lower, reason required, the
  before and after of agreed, still to come and expected profit), the statement page, and the
  cost and receipt sheets.
- Tests: `test/project_test.dart` (the acceptance totals, a heading over by 10,000, a raised
  price with its reason, the statement, receipts and PDFs, finished refusing until reopened,
  starting heading ids the same on two devices, upgrade from version 12 and old backups, sync
  waiting for 0019). `test/screenshots_test.dart` renders Project (`project_*`); the `types_*`
  scenes no longer have a type that is "Soon". The older upgrade tests drop the project tables
  too.
- Open: tried in a release web build in headless Chromium (set up, a cost over budget, a
  payment and its receipt, the statement, finishing, Ctrl+O refused), not on a phone;
  printing, the PDF share sheet, the contact picker, WhatsApp and bill photos are not tried.
  Typing into multiline fields (a note, the reason) could not be automated there, as before.
  Migration 0019 is not run in Supabase: until then projects wait on the device. Bill photos
  stay on the device. A project marked finished on one device does not stop a cost added
  offline on another: both stand after sync. Costs and payments are not Cash In or Cash Out
  lines in a cash book. The frontend-design skill is not available in a cloud session; the
  look follows the existing types. The privacy policy now lists a project's client, price,
  budget, costs and payments; the Play data safety form needs no new data type, but check it.

## Phase 12: Staff and Salary (2026-12-19)

Database version 12: new tables `staff_settings`, `staff_members`, `staff_changes`,
`staff_adjustments` and `staff_payments` (device and cloud, `AppDatabase.staffTables`). Cloud
migration `supabase/migrations/0018_staff.sql`, tried on Postgres 16 with Supabase's auth
stubbed: it runs after 0001 to 0017, runs twice, and its rules refuse rows of another account,
a month not on the 1st and writes by a viewer. The Staff and Salary type is `ready`. Nothing is
written outside its own tables and `people`, except the Cash Out lines the user asks for.

- **Pay rules** (`lib/state/staff.dart`): a month earns the salary (prorated by calendar days
  when joining or leaving in it) or, for a daily wage, the rate times the days worked; plus
  bonuses, less deductions, days absent (salary / days in month, or the daily rate) and
  advances. What is left after payments carries into the next month, below zero when paid
  ahead. `advanceTakes` spreads an advance a fixed amount a month from its month, the last
  month (or the month they leave) taking the rest. `pay_from` starts the count later than
  joining, for someone who worked before the account. Payments name a month, kept within
  the months worked. `StaffMonth`, `StaffState`, `StaffTotals`, `StaffBook` (pay month,
  list, filters, totals, `toPay`), `payLines`, `salarySlip` and the `staffDue` reminder (on
  the pay day, who is still to be paid). The pay day is one row per account in
  `staff_settings`: 0 the last day of the month, 1 to 28 that day of the next month.
- **Cash Out**: `StaffRepository.pay` and an advance can write an ordinary Cash Out line in an
  Expense Tracker or Shop (`entry_id`); taking it back takes the line away when it is in a
  cash book this person can change. `entryAccounts` moved to `LedgerRepository`.
- **Shared**: `MoneyReceipt` gained `payerLabel`, `signed`, `net`, `amountLabel` and
  `outstandingLabel` (defaults keep rent and fee receipts as they were); `DuesBar` gained
  `labels`.
- **Screens** (`lib/ui/staff/`): `StaffHome` (month bar, the month's card with Pay everyone,
  search and status chips, the list; from 900 px the chosen employee beside it; Pay salary
  and Give advance, Ctrl+O, Ctrl+G, Ctrl+M), `EmployeePane` and `EmployeePage` (the month line
  by line with take back, advances, month by month, raises), `openEmployeeForm`,
  `openPaySalary` then `showSalarySlip`, `openPayAll`, `openAdvance`, and dialogs for a bonus,
  deduction, days absent or worked, a raise, leaving and the pay day.
- Tests: `test/staff_test.dart` (27,000 payable, spread and odd advances, carried and paid
  ahead balances, mid-month joining and leaving, absence, daily wage, raises, pay day and the
  list, the slip with its PDF, Cash Out written and taken back, upgrade from version 11 and old
  backups, sync waiting for 0018). `test/screenshots_test.dart` renders Staff and Salary
  (`staff_*`); the `types_*` scenes now use Project for "Soon". The older upgrade tests drop
  the staff tables too.
- Open: tried in a release web build in headless Chromium (a recording was made), not on a
  phone; printing, the PDF share sheet, the contact picker and WhatsApp are not tried.
  Typing into multiline fields (the reason) could not be automated there, the same as the
  cash book's Notes. Migration 0018 is not run in Supabase: until then staff wait on the
  device. The privacy policy now lists employees and their pay; the Play data safety form
  needs no new data type, but check it.

## Phase 11: Fee Collection (2026-12-19)

Database version 11: new tables `fee_groups`, `fee_members`, `fee_changes`, `fee_charges` and
`fee_payments` (device and cloud, `AppDatabase.feeTables`). Cloud migration
`supabase/migrations/0017_fees.sql`, tried on Postgres 16 with Supabase's auth stubbed: it runs
after 0001 to 0016, runs twice, and its rules refuse rows of another account and writes by a
viewer. The Fee Collection type is `ready`. Nothing is written outside its own tables and
`people`.

- **Fee rules** (`lib/state/fees.dart`): a group has a fee and a due day (0 is the day each
  member joined). `fee_changes` from a month: a group's new fee (for everyone on the group's
  fee), a member's own fee (a discount), back to the group's fee (no amount), or a move to
  another group, which keeps an own fee. `FeeRules`, `groupIn`, `memberFeeIn`, `onGroupFee`
  and `feePlan` turn these into a `DuePlan` for the shared `MonthlyDues`; nothing is owed
  before the month a member joined, and nothing after the month they left.
- **Charges and receipts**: a one-time charge is owed from its day until paid; it is paid only
  by a payment row with `charge_id`. One collection writes rows that share `receipt_id`.
  `feeSplit` shares an amount out by due day across the open months and the ticked charges.
  `MemberState` (owed, status with charges, `toCollect`, `monthsAmount(n)`, receipts,
  `after(receipt)`), `FeeTotals`, `FeeBook` (list by group, status and search; `toRemind`),
  `feeReceipt`, `feeAskText`, `parseMemberList` (pasted names with phones) and the `feesDue`
  reminder source (on each due day, how many have not paid). `FeeController` wraps
  `FeeRepository`.
- **Shared with Rent and Tenants, moved out of `lib/ui/rent/`**: `lib/ui/dues/due_widgets.dart`
  (status colours, icons and pill, `dueDayText`, `dayMonth`, `dueColors`),
  `lib/ui/dues/receipt_card.dart` (`ReceiptCard`, `ReceiptButtons`: print, PDF, send),
  `lib/ui/dues/dues_bar.dart` (`DuesBar`: the two big buttons over Expected, Collected,
  Outstanding and Arrears). `MonthlyDues.open` (months not paid, then months to come) is new;
  `receiptNumber` moved to `lib/services/receipt_pdf.dart`. `showSendReminders` in
  `lib/ui/people/send_reminder.dart` walks a list one after another (N of M, Skip, Stop).
- **Screens** (`lib/ui/fees/`): `FeesHome` (this month's card with Send a reminder to all who
  owe, search, group and status chips, the member list; from 900 px the chosen member beside
  it and from 1150 px the groups on the left too; Collect fee and Add member, Ctrl+I and
  Ctrl+M), `GroupPane` and `openGroups`, `MemberPane` and `MemberPage`, `openFeeCollect`
  (month chips, charges to tick, what it pays as you type, then the receipt),
  `showFeeReceipt`, `openMemberForm` (one member, or paste a list), and the dialogs for a
  group, its fee, a member's fee, a move, leaving and a charge (one member or a whole group).
- Cloud: members read; owners and editors insert and update. A member names a group and a
  person of its account; a change names a member or group, a charge a member, a payment a
  member and, when set, a charge (`fee_group_in_account`, `fee_member_in_account`,
  `fee_charge_in_account`). `CloudSync` adopts `created_by` on charges and payments.
- Tests: `test/fees_test.dart` (joining mid-year and on the joining day, several months at
  once, discounts, a group raise, back to the group fee, moves, leaving, charges and the
  receipt with its PDF, the list, filters, totals and reminder texts, the pasted list, the
  flow on a device with the reminder, upgrade from version 10 and old backups, sync waiting
  for 0017). `test/screenshots_test.dart` renders Fee Collection (`fees_*`); the `types_*`
  scenes now use Staff and Salary for "Soon". The older upgrade tests drop the fee tables too.
- Open: seen only as pictures from a cloud session, not in a browser or on a phone; printing,
  the PDF share sheet, the contact picker and sending reminders one after another on WhatsApp
  are not tried on a real device. Migration 0017 is not run in Supabase: until then fees wait
  on the device. No Cash In line is written to a cash book when a fee is collected. A group's
  totals count a member under the group they are in now. The privacy policy now lists
  members, groups, charges and fees; the Play data safety form needs no new data type, but
  check it.

## Phase 10: Rent and Tenants (2026-12-19)

Database version 10: new tables `rent_units`, `rent_tenancies`, `rent_changes`, `rent_payments`
and `rent_costs` (device and cloud, `AppDatabase.rentTables`). Cloud migration
`supabase/migrations/0016_rent.sql`. The Rent and Tenants type is `ready`. Nothing is written
outside its own tables and `people`.

- **Monthly dues, generic** (`lib/state/dues.dart`, for Fee Collection and Staff and Salary
  too): `DuePlan` (start, end, due day, amount, `changes` as (from month, amount); the first
  month is owed in full and, when it starts after the due day, is due on the start day; 31 is
  the last day of a shorter month). `MonthlyDues.of(plan, payments, now)` gives each month's
  due, paid and left, paying the oldest unpaid month first, in whole cents; money beyond the
  end is `extra`. It gives `covers` (the months each payment paid), `thisMonth`, `current`,
  `arrears`, `owed`, `unpaid`, `lateDays`, `next`, `paidUpTo`, `status` (`DueStatus`) and
  `statusLabel`. Payments name no month, so devices offline add up the same. `MonthMark` per
  month for grids; `monthOf`, `monthAfter`, `monthSpan`, `dayInMonth` and `monthsText`
  ("January to April 2027").
- **Receipt, generic** (`lib/services/receipt_pdf.dart`): `MoneyReceipt` (title, number, date,
  issuer and lines, payer and phone, what it is for, lines, amount, still outstanding, paid up
  to, note; `text` for sending) and `ReceiptPdf.build` (one A5 page). `ReceiptCard` in
  `lib/ui/rent/rent_receipt.dart` draws it on screen.
- **Month grid, generic** (`lib/ui/dues/month_grid.dart`): `MonthGrid(dues)`, a year to a row,
  newest first, part paid filled in part, late in red, this month outlined, a tooltip per month.
- **Models** (`lib/data/models/rent.dart`): `RentUnit`, `Tenancy` (unit, person, rent, due day,
  advance, start, end, `advanceBack` returned or kept), `RentChange` (from the 1st of a month),
  `RentPayment`, `RentCost`. `RentRepository`: units, `addTenancy` (a new unit and a new person
  in one transaction), `leave` (with advance used for rent written as a payment), `stay`,
  `changeRent` (one change per month), `collect`, costs, deletes that take their rows along.
- **Rent logic** (`lib/state/rent.dart`): `TenancyState` (dues, rent now, next change,
  `toCollect`, `after(payment)` for a receipt as of that day), `UnitState` (tenant, tenants
  before, what it earned in a year), `RentBook.of` (expected, collected by payment date,
  outstanding this month, arrears, payers most overdue first). `rentReceipt`, `receiptNumber`,
  `rentReminderText`, `rentAskText` and the `rentDue` reminder source (3 days before).
  `RentController` wraps the repository.
- **Screens** (`lib/ui/rent/`): `RentHome` (this month's card with filters and the unit list;
  from 900 px units on the left and the chosen unit beside them; Collect rent and Add tenant
  with Expected, Collected, Outstanding and Arrears at the bottom; Ctrl+I and Ctrl+T),
  `UnitPane` and `TenancyCard`, `openCollectForm` (the months a payment covers as you type,
  then the receipt), `showRentReceipt`, `openTenantForm`, `openUnitForm`, `openChangeRent`,
  `openLeave` and `openCostForm`.
- Reused: `PersonNameField`, `ContactPicker`, `showSendReminder`, `showCalculator`,
  `DebtButton`, `NoteField`, `openAdaptive`, `ReportActions.previewPdf`, `moneyStyle`.
- Cloud: members read; owners and editors insert and update. A tenancy names a unit and a
  person of its account, a cost a unit, a change or payment a tenancy
  (`rent_unit_in_account`, `rent_tenancy_in_account`). `CloudSync` adopts `created_by` on
  payments and costs after sign in.
- Tests: `test/rent_test.dart` (three months with two paid is one month of arrears, statuses,
  the first month and the 31st, oldest month first, cents and money ahead, a rent raise, a
  tenant leaving and a new one in the unit, the account totals, the receipt and its PDF, the
  reminder texts, a tenancy on the device with the reminder, upgrade from version 9 and old
  backups, sync waiting for 0016). `test/screenshots_test.dart` renders Rent and Tenants
  (`rent_*`); the `types_*` scenes now use Fee Collection for "Soon". The older upgrade tests
  drop the rent tables too.
- Open: seen only as pictures from a cloud session, not in a browser or on a phone; printing,
  the PDF share sheet, the contact picker and sending on WhatsApp are not tried on a real
  device. Migration 0016 is not run: until then rent waits on the device. No Cash In line is
  written to a cash book when rent is collected. The reminder comes 3 days before, with no
  setting. In the screenshot pictures the labels inside buttons and chips are drawn as boxes
  (a test font matter). The `frontend-design` skill was not available in the cloud session, so
  the screens follow the existing ones. The privacy policy now lists tenants and units; the
  Play data safety form needs no new data type (names and phone numbers of other people were
  already declared), but check it.

## Phase 9: Group Expenses (2026-12-19)

Database version 9: new tables `group_members`, `group_expenses`, `group_expense_payers`,
`group_expense_shares` and `group_settlements` (device and cloud, `AppDatabase.groupTables`).
Cloud migration `supabase/migrations/0015_group_expenses.sql`. The Group Expenses type is
`ready`. Nothing is written outside its own tables and `people`.

- **Models** (`lib/data/models/group.dart`): `GroupSplit` (equal, exact, shares, percent),
  `GroupMember` (its id is the person's id; `userId` is the app user that person is, `leftOn`
  the day they left), `GroupExpense` (what, amount, split, `rev`, note, a local photo path,
  day, `createdBy`), `GroupPart` (a payer or a share of an expense under one `rev`, with the
  shares or percentage typed as `weight`) and `GroupSettlement` (from, to, amount).
  `GroupRepository` reads and writes them: `addPeople` (new people and their member rows in
  one transaction), `setLeft`, `link`, `remove`, `saveExpense` (a new `rev`, the old parts
  soft-deleted), `deleteExpense`, `settle`, `deleteSettlement`.
- **Money logic** (`lib/state/group.dart`): all in whole cents. `apportion` splits by weights
  with the largest remainders (the earlier person first on a tie), so parts always add up.
  `splitExpense` and `exactParts` give each part or the reason it cannot be saved.
  `fewestPayments` finds the most groups that add up to zero (exact up to 16 people with a
  balance, then one group) and settles each with the largest debtor paying the largest
  creditor, never more than people minus one. `GroupBook.of` counts only expenses whose
  payers and parts of the current `rev` add up, and gives people, me, the lines newest first,
  balances, suggestions, total spent, `busy` and earlier titles. `groupSummary` and
  `settleReminder` write the messages.
- **Controller** (`lib/state/group_controller.dart`): `GroupController` with set up (me first,
  tied to my user), add people, add me, link me, edit, left, remove (only someone not busy),
  save and delete expenses (refused when the split does not add up) and settlements.
  `ExpenseDraft` is the form's expense.
- **Screens** (`lib/ui/group/`): `GroupHome` (balances first and expenses below on a phone;
  from 900 px expenses on the left and balances and who owes whom on the right; Add expense
  and Settle up at the bottom with Total spent, Your share and To settle up, Ctrl+O and
  Ctrl+I), `YourSideCard`, `WhoAreYouCard`, `SettleCard` (Remind and Record), `BalanceList`,
  `ActivityList`, `showExpenseSheet`, `openExpenseForm` (payers, several payers, the four
  splits with each part shown), `openSettleForm` (from the suggested amount, with the
  balances after it) and `openGroupPeople` (set up and manage people).
- Reused: `PersonNameField`, `ContactPicker`, `editPerson`, `showSendReminder`,
  `showCalculator`, `DebtButton`, `NoteField`, `Attachments`, `readAmount`, `moneyStyle`.
- Cloud: members read; owners and editors insert and update. A member, payer, share or
  settlement must name people of its account, and a payer or share an expense of it
  (`group_expense_in_account`). `CloudSync` adopts `created_by` and `group_members.user_id`
  after sign in.
- Tests: `test/group_expenses_test.dart` (3,000 split by three, every split and its refusals,
  rounding over many random amounts, balances adding to zero, suggestions never more than
  people minus one, also above 16 people, recording them settles everyone, stale `rev` parts
  ignored, my side, the summary and reminder text, set up, leave, remove, link, upgrade from
  version 8 and old backups, sync waiting for 0015). `test/screenshots_test.dart` renders
  Group Expenses (`group_*`). The older upgrade tests drop the group tables too.
- Open: seen only as pictures from a cloud session, not in a browser or on a phone; the
  contact picker, bill photos and sending a summary are not tried on a real device. Migration
  0015 is not run: until then the group waits on the device. A bill photo stays on the device
  that took it and does not show elsewhere or on the web. Someone the group is shared with as
  view only sees it without a side of their own. Two devices editing one expense offline: the
  last upload wins, each edit whole. In the screenshot pictures the labels inside buttons and
  chips are drawn as boxes (a test font matter). The `frontend-design` skill was not available
  in the cloud session, so the screens follow the existing ones. The privacy policy now lists
  the people in a group; the Play data safety form needs no new data type (names, phone
  numbers and emails of other people were already declared), but check it.

## Phase 8: Bills and Subscriptions (2026-12-19)

Database version 8: new tables `bills` and `bill_payments` (device and cloud,
`AppDatabase.billsTables`). Cloud migration `supabase/migrations/0014_bills.sql`. The Bills
and Subscriptions type is `ready`. The only write outside its own tables is the optional Cash
Out line: an ordinary `entries` row in an Expense Tracker, written with
`LedgerRepository.addEntry` in the same transaction as the payment.

- **Models** (`lib/data/models/bill.dart`): `Bill` (name, amount, `varies`, `BillEvery`
  weekly, monthly with `everyN` months, yearly or once, `startsOn` the first due day of the
  schedule, `dueDay` the day of the month, `remindDays`, category code, note, `pausedOn`,
  `endedOn`; `newerEvery` keeps a rule only a newer app knows and writes it back unchanged)
  and `BillPayment` (`BillPaymentKind` paid or skipped, the `period` it settles, amount, day,
  note, `entryId` of its Cash Out line, `createdBy`). `BillsRepository` reads and writes them:
  `pay` (with the Cash Out line), `skip`, `restart` (the bill and its skipped due days in one
  transaction), `undo` (takes the line away only from a cash book this person can change),
  `lastCashBook` (where the bill's last payment went; none when it was not recorded).
- **Money logic** (`lib/state/bills.dart`): `dueAt(bill, k)` works out each due day from the
  start, never from the day before, so the 31st is the 31st again after February.
  `BillState.of` gives the next due day (the first not paid or skipped), status and its label,
  days left, overdue days and amount, `expected` (a bill that varies: the average of its last
  three payments, to the cent), `perYear` and `perMonth` by `timesAYear`, the day marks for the
  month view, `rescheduled` (a new rule from the next due day; payments keep their days) and
  `restarted` (after a pause or end: due days owed before it stay owed, the ones while stopped
  are not). `BillsBook` sorts by due day and sums overdue, due this month, paid this month and
  the costs, also by category. `billsDue` is its `DueSource`.
- **Controller** (`lib/state/bills_controller.dart`): `BillsController` with add, edit,
  pause, end, start again, delete, pay, skip and undo, the cash books a payment can go to,
  and where each Cash Out line is.
- **Screens** (`lib/ui/bills/`): `BillsHome` (a cost card and the list on a phone, with a
  month view page; from 900 px the month view and the costs by category over the list and the
  chosen bill beside it; Add bill and Mark paid at the bottom with Overdue, Due this month and
  Paid this month, Ctrl+I and Ctrl+O), `BillPane` and `BillPage` (figures, advice, how the
  amount changed, every payment; tap one to undo), `openBillForm` (quick starts, fixed or
  varies, repeats, the due day, the last day of the month, remind days, category),
  `openPayForm` (amount, day, note, Also record as Cash Out and the cash book, Skip),
  `MonthView` and the shared bits in `bills_widgets.dart`.
- Reused and added: `DueItem.before` (days before the due day of the first reminder;
  `Reminders.times` takes it, the web shows reminders from then on), `Fmt.yearDay`
  ("5 March"), `BillAmountChart` in `lib/ui/reports/charts.dart`, `MonthView` for any later
  calendar of due days.
- Cloud: members read; owners and editors insert and update. A payment must name a bill of
  its account (`bill_in_account`). `CloudSync` adopts `created_by` on payments after sign in.
- Tests: `test/bills_test.dart` (next due days for every rule, the 31st, leap years, every 3
  months, early pay, skip and undo, overdue and its label, costs by how often, varying bills,
  this month's totals, rescheduling, pause and start again with and without arrears,
  reminders; on the device the Cash Out line added and undone, a view-only cash book keeping
  its line, upgrade from version 7 and old backups, sync without and then with migration
  0014). `test/screenshots_test.dart` renders Bills and Subscriptions (`bills_*`); the
  `types_*` scenes now use Group Expenses for "Soon". The older upgrade tests drop the bills
  tables too.
- Open: seen only as pictures from a cloud session, not in a browser or on a phone; reminders
  on Android are not tried on a real device. Migration 0014 is not run: until then bills wait
  on the device, while their Cash Out lines upload with the cash book as usual. Two devices
  paying the same due day offline both keep their payment (two rows, two Cash Out lines if
  both recorded one); undo one. Undo cannot take away a Cash Out line in a cash book that is
  not on this device or that this person can only view: the dialog says so and the line
  stays. In the screenshot pictures the labels inside buttons, chips and some list lines are
  drawn as boxes (a test font matter). The `frontend-design` skill was not available in the
  cloud session, so the screens follow the existing ones. No other people's details are
  stored, so the privacy policy is unchanged.

## Phase 7: Committee (2026-12-19)

Database version 7: new tables `committees`, `committee_shares`, `committee_draws`,
`committee_payments` and `committee_payouts` (device and cloud,
`AppDatabase.committeeTables`). Cloud migration `supabase/migrations/0013_committee.sql`. The
Committee type is `ready`. Members are `people` of the account (Phase 4). Nothing is written to
`entries`.

- **Models** (`lib/data/models/committee.dart`): `Committee` (one per account, its id is the
  account id; amount per share, `CommitteeEvery` weekly, monthly or every N days, start day,
  `CommitteeOrder` hand, draw all or draw each), `CommitteeShare` (a person's place; `position`
  is the round it takes the pot in, empty until drawn), `CommitteeDraw` (round, share,
  `redraw`, when, by whom), `CommitteePayment` (part payments are several rows) and
  `CommitteePayout` (its id is a uuid v5 of the account and round, so two devices paying out a
  round write one row). `CommitteeRepository` reads and writes them: `setUp` saves the
  committee, its people and shares in one transaction; `draw` saves the pick (a redraw swaps
  the two shares); `removeShare` closes the gap only for the order by hand.
- **Money logic** (`lib/state/committee.dart`): `collectionDay`, `pickShare` (fair pick from a
  `Random`), `CommitteeBook.of` with rounds (day, taker, collected, missing, state), the pool
  the wheel shows, `paidIn`, `missingIn`, `stateIn` (`PayState` paid, part paid, not paid),
  `lateIn`, totals per member, current round and finished. The last share left takes the last
  round with no spin. `committeeDue` is the Committee's `DueSource`: a reminder for each round
  not fully paid. Message texts for reminders, the turn and the draw result are here too.
- **Controller** (`lib/state/committee_controller.dart`): `CommitteeController` with set up,
  members and shares, `setOrder` (a map of round to share), `draw` (`Random.secure()`, saved
  before any spin), collect, pay out and undo. `live` is a draw made by someone else in the
  last two minutes, so viewers see the wheel spin.
- **Screens** (`lib/ui/committee/`): `CommitteeHome` (current round, round timeline and
  members on a phone; members beside a round grid from 900 px; Collect and Pay out or Spin the
  wheel at the bottom, Ctrl+I and Ctrl+O), `showDrawWheel` (`DrawWheelPage` and `WheelPainter`:
  full screen on a phone, a large dialog on a computer, reduce motion shows the result at
  once, confetti, Send the result), `openCommitteeForm`, `openCollect` and `openPayOut`,
  `openOrder` (drag to reorder; refuses to save if the rounds changed meanwhile), `openRound`
  (`RoundPage`) and the shared bits in `committee_widgets.dart` and `committee_views.dart`.
- Reused: `showSendReminder` now takes an optional `person` and a `title`, for messages to the
  whole group. `addMonths` moved to `lib/core/utils/days.dart`. In the screenshot test
  `_shot` takes `settle: false` for pictures in the middle of an animation.
- Cloud: members read; owners and editors insert and update. A share must name a person of
  its account, and a draw, payment or payout a share of its account
  (`committee_share_in_account`). A committee's id must be its account id and a payout's id
  `committee_payout_id(account, round)`, so no other account can take those ids first.
  `CloudSync` adopts `created_by` on draws, payments and payouts after sign in.
- Tests: `test/committee_test.dart` (schedule, shares and part payments, the draw pool and
  fairness, finished, the draw saved before the spin and after reopening, redraw, last share,
  removing a member after the draw, the order, late and reminders, upgrade from version 6 and
  old backups, sync without and then with migration 0013). `test/screenshots_test.dart`
  renders the Committee (`committee_*`). The older upgrade tests drop the committee tables too.
- Open: seen only as pictures from a cloud session, not in a browser or on a phone; the spin,
  haptics, a viewer watching a live spin and reminders are not tried on a real device.
  Migration 0013 is not run: until then the committee waits on the device. The payout id
  check in 0013 was tried on a local Postgres, not on Supabase. `created_by` is set by the
  app, as on the other tables. In the screenshot pictures the labels inside buttons, chips
  and some list lines are drawn as boxes (a test font matter). The `frontend-design` skill
  was not available in the cloud session, so the screens follow the existing ones.

## Phase 6: Savings Goal (2026-12-19)

Database version 6: new tables `savings_goals` and `savings_entries` (device and cloud,
`AppDatabase.savingsTables`). Cloud migration `supabase/migrations/0012_savings_goal.sql`. The
Savings Goal type is `ready`. Nothing is written to `entries`.

- **Models** (`lib/data/models/savings.dart`): `SavingsGoal` (name, target, optional
  `targetOn` day, icon code, colour, `RemindEvery` none, weekly or monthly with `remindDay`,
  `finishedAt`) and `SavingsEntry` (`SavingsKind` add or withdraw, amount, note, day,
  `createdBy`). `SavingsRepository` (`lib/data/repositories/savings_repository.dart`) reads and
  writes them; deleting a goal marks its lines deleted too.
- **Money logic** (`lib/state/savings.dart`): `GoalProgress.of` gives saved, percent (floored,
  so 99.9% is not 100%), left, over, days left, `perMonth` (left over the monthly savings that
  fit before the day, `savingMonths`; `perMonthShown` rounds it up to a whole amount),
  `averagePerMonth` and `eta` with no date, `pace` (a month's share for each whole month since
  the goal was made, so money dated earlier is a head start), `status` On track, Behind or
  Reached, `mark` (0, 25, 50, 75, 100), `byWho` and `balance` for the chart. `SavingsBook`
  orders open goals, then finished ones, and sums the totals. `addMonths` keeps the last day
  of a short month.
- **Milestones** (`lib/services/goal_notices.dart`): `newMarks` and `GoalNotices` show a
  notice when a goal passes 25%, 50%, 75% or is reached, also for money added on another
  device. Marks told are kept in preferences (`SettingsController.goalMarks`) under
  `markKey` (goal and target), so a new target starts them again; a goal seen for the first
  time is only noted. Money added on this device is `claim`ed and told on screen instead
  (a snackbar, or a dialog with Mark finished at 100%).
- **Reminders** (`lib/services/reminders.dart`): `DueItem.nudge` is a reminder that comes
  once on its day at 10:00 and is never overdue. `Reminders.plan` fills the 48 Android slots
  with money that is due first and nudges after. `savingsDue` is the Savings Goal's
  `DueSource`: 8 weekly or 3 monthly nudges per open goal not yet reached. The settings
  switch is now "Reminders" and covers both.
- **Screens** (`lib/ui/savings/`): `SavingsHome` (cards, a grid with the goal beside it from
  900 px, Add and Withdraw at the bottom with Ctrl+I and Ctrl+O, Total saved, Still to save,
  This month), `GoalPane` / `GoalPage` (figures, advice, history, who added what),
  `openGoalForm` (quick start chips, date shortcuts, the plan as you type, 16 pictures, 10
  colours, the reminder) and `openSavingsForm` (Add or Withdraw; no line can take a goal
  below nothing). Shared bits in `savings_widgets.dart` (`GoalCard`, `GoalBar` with the pace
  mark, `GoalStatusPill`, `GoalBadge`, `goalIcons`). `GoalChart` in
  `lib/ui/reports/charts.dart` draws saved against the pace and the target.
- Cloud: members read; owners and editors insert and update, and a line must belong to a
  goal of the same account (`savings_goal_in_account`). `CloudSync` adopts `created_by` on
  savings lines after sign in.
- Tests: `test/savings_goal_test.dart` (progress, the monthly amount, status, average and
  when, milestones, reminder days and the nudge plan, adding on the device, upgrade from
  version 5 and old backups, sync without and then with migration 0012).
  `test/screenshots_test.dart` renders the Savings Goal (`savings_*`); the `types_*` scenes
  now use Committee for "Soon". The Debt Tracker and Shop upgrade tests also drop the
  savings tables before going back to their versions.
- Open: seen only as pictures from a cloud session, not in a browser or on a phone; saving
  reminders and milestone notices are not tried on a real phone. Migration 0012 is not run:
  until then goals and lines wait on the device. `created_by` is set by the app, as on the
  other tables, so a member could write a line under another name. In the screenshot
  pictures the labels inside buttons and chips are drawn as boxes (a test font matter). The
  `frontend-design` skill was not available in the cloud session, so the screens follow the
  existing ones.

## Phase 5: Shop (2026-12-19)

Database version 5: new tables `shop_settings`, `shop_categories`, `shop_products`,
`shop_purchases`, `shop_sales`, `shop_sale_lines`, `shop_stock_moves`, `shop_payments` and
`shop_shifts` (device and cloud, `AppDatabase.shopTables`). Cloud migration
`supabase/migrations/0011_shop.sql`. The Shop type is `ready` and `cashBook`. Built from the
phase file plus the additions the user asked for after research (5.9 in the phase file).

- **Models** (`lib/data/models/shop.dart`): `ShopUnit` (piece, kg, litre, pack), `PayMethod`
  (cash, card, bank, wallet, credit), `ShopProduct` (price, cost, wholesale, barcode, minimum,
  `priceFor`), `ShopSale` with `SaleLine` (a copy of name, price and cost), `StockMove`
  (`StockKind` opening, restock, correction, returned; optional expiry), `ShopPurchase`,
  `ShopPayment`, `ShopShift`, `ShopDetails` and `qtyText`.
- **Stock from movements** (`lib/data/repositories/shop_repository.dart`): stock is the sum of
  `shop_stock_moves` (returns only while their sale stands) less the lines of sales not
  deleted, never one stored number, so two devices selling offline both count. `lots` and
  `expiringStock` sell the oldest expiry first. `correct` records a count with a reason.
- **Money**: `sell`, `pay`, `purchase` and `returnItems` write ordinary `entries` rows with
  `LedgerRepository.addEntry(txn:)` and keep the `entry_id`; `undoSale` and `undoPurchase`
  delete them again (`deleteEntry` now takes a `txn`). A return first comes off what the
  customer still owes on that sale (`StockMove.credited`, `creditLeft`), and the rest is paid
  back as a Cash Out line. Credit is worked out from shop sales,
  returns and payments (`credit`) and shown with the Debt Tracker's own `DebtBook` and
  `PersonDebt` (`creditBook` in `lib/state/shop.dart`), so due dates, status and Send a
  reminder are shared. Customers and suppliers are `people` rows of the shop account.
  `shopDue` is a `DueSource` in `lib/boot.dart`. `madeBy` tells entry details that a cash book
  line belongs to the shop, which then hides Edit and Delete there.
- **Ticket** (`lib/state/shop.dart`, `lib/state/shop_controller.dart`): `Ticket` and
  `TicketLine` (quantity, price, wholesale, discount, quick sale, loose goods by amount with
  `quantityFor`), saved in preferences per account (`shop_ticket_`, `shop_held_`,
  `shop_instant_`) so it survives a refresh. `ShopController` (one per shop, from
  `ShopHome`) holds products, stock, the ticket, held tickets, the till and `scan`.
  `ShopStats` gives the Overview numbers. `StockLevel` low at or under the minimum, out at zero.
- **Scanning** (`lib/ui/shop/scanner.dart`, `lib/services/scan_feedback.dart`): `ScanCatcher`
  catches a USB or Bluetooth scanner (3 or more characters then Enter) wherever the focus is;
  `openCameraScanner` uses `mobile_scanner`. A beep on the web, a vibration on phones.
- **Printing** (`lib/services/shop_pdf.dart`): `ShopPdf` receipts and barcode labels
  (EAN-13 only when `isEan13` says the check digit is right, else Code 128), `receiptText`
  for sending a receipt as text.
- **Days**: `dayAfter` in `lib/core/utils/days.dart` moves by calendar days, safe across
  clock changes.
- **Screens** (`lib/ui/shop/`): `ShopHome` with `ShopTabBar` (Sell, Products, Sales,
  Customers, Overview, Cash book); `SellView` (categories, grid and ticket side by side on
  desktop with `TodayStrip` and keys: / search, + and - quantity, Del, F4 hold, F9 or
  Ctrl+Enter charge; grid and ticket bar on the phone), `openCharge`, `ProductsView`
  (`openProductForm`, `openRestock`, `countStock`, `printLabels`, CSV), `SalesView`
  (`ReceiptView`, `openReturn`, `editShopDetails`), `CustomersView` (`pickPerson`,
  `addShopPerson`), `OverviewView` (`openTillDialog`). Shared bits in `shop_widgets.dart`
  (`Kpi`, `StockPill`, `AmountField`, `ShopScaffold`). `HomePage` takes an optional `bottom`
  so the cash book tab keeps the shop's tabs.
- Cloud: members read; owners and editors insert and update; nothing is hard-deleted.
  `CloudSync` adopts `created_by` on shop rows after sign in.
- Tests: `test/shop_test.dart` (ticket totals, discount, wholesale, quick sale; stock from
  movements; scanning twice, unknown code, instant sale; charge and undo with the Cash In
  line; credit, payments and returns; purchases on credit, expiry order; the till; upgrade
  from version 4 and old backups; sync without and then with migration 0011, and two devices
  offline). `test/screenshots_test.dart` renders the Shop (`shop_*`) with a USB scanner
  typed in by key events, an unknown barcode and every tab.
- Open: seen only as pictures from a cloud session, not in a browser or on a phone; the
  camera scanner, a real USB scanner, the beep, vibration and printing are not tried on real
  hardware. Migration 0011 is not run: until then shop rows wait on the device, while their
  cash book lines sync. Receipt numbers count up per device, so two devices selling offline
  can print the same number (the sales themselves stay apart). A product photo is a file on
  the phone and is not shown on the web or on other devices. In the screenshot pictures the
  labels inside buttons and chips are drawn as boxes (a test font matter, also in the
  `debts_*` pictures). The `frontend-design` skill was not available in the cloud session,
  so the screens follow the existing ones.

## Phase 4: Debt Tracker (2026-12-19)

Database version 4: new tables `people` and `debt_entries` (device and cloud), and the
cloud-only `debt_notices`. Cloud migration `supabase/migrations/0010_debt_tracker.sql`, Edge
Function `supabase/functions/notify-debts`. Nothing is written to `entries`.

- **People** (`lib/data/models/person.dart`): `Person` (name, phone, email, `initial`) and
  `looksLikeEmail`. A person belongs to one account (`people.account_id`); later phases with
  people (Group Expenses, Rent, Fee Collection, Staff) can keep their own in the same table.
  `LedgerRepository.people/addPerson/updatePerson/deletePerson` (delete also marks the
  person's debt lines deleted). Phone and email are trimmed, the email lowercased.
- **Debt lines** (`lib/data/models/debt.dart`): `DebtKind` give, take, settle; `DebtEntry`
  with `type` in or out (give is out, take is in, a settle goes against what is owed, decided
  when it is recorded by `LedgerController.addDebt`). `due_on` is a calendar day
  (`YYYY-MM-DD`, `dayCode` and `parseDay`), a `date` in the cloud, never a time.
- **Money logic** (`lib/state/debts.dart`): `PersonDebt.of` sums out minus in (above zero
  they owe me) and pays the oldest debt first, so each debt keeps its own due date and what
  is left (`open`, `lotOf`). `DebtStatus` overdue, due today, due soon (3 days), open,
  settled; `dueIn(days)` gives "Overdue by N days", "Due today", "Due in N days".
  `DebtBook` sorts the most urgent first and gives You will get, You will give and Net.
- **Days** (`lib/core/utils/days.dart`): `dayOf` and `daysBetween`, safe across clock changes.
- **Reminders to me** (`lib/services/reminders.dart`): reusable by every phase with due
  dates. A phase gives a `DueSource` (a function returning `DueItem`s: key, due day, title,
  text for N days) and adds it to the list in `lib/boot.dart`. `Reminders.times` is the day
  before at 10:00, the day at 9:00, 13:00 and 18:00, daily for the first week overdue, then
  less often up to two years. On Android the next 48 are scheduled ahead with
  `Notifier.schedule` (ids from 700000, channel `reminders`, set again after a restart). On
  the web each due item shows once a day while the app is open. Settings switch
  "Reminders" (`SettingsController.remindMe`).
- **Telling the other person**: `showSendReminder` and `whatsappNumber`
  (`lib/ui/people/send_reminder.dart`) open WhatsApp, a text message, the email app or copy
  the text; nothing to set up. `notify-debts` pushes to a Cash Flow user whose email is on
  the person: when recorded (within 3 days), the day before, on the day, and 1, 3, 7, 14
  and 30 days late, each once (`debt_notices`, unique per line and stage), at most 3 a day
  from one sender and 6 in all. It answers the same whatever it found and never sends
  email. The app asks after uploading debt lines or a person with an email, and once a day
  on sync. Settings switch "Tell the other person" (`SettingsController.tellOthers`).
- **Contacts** (`lib/services/contact_picker.dart`): `ContactPicker.pick` opens the phone's
  own picker (Android intent, no permission) or the browser Contact Picker where there is
  one. **`PersonNameField`**, **`PersonContactFields`**, **`editPerson`** and
  **`PersonAvatar`** (`lib/ui/people/person_fields.dart`) are the name, phone and email
  fields any phase can use.
- **Screens** (`lib/ui/debt/`): `DebtHome` (filters, search, Ctrl+G, Ctrl+T, Ctrl+F, list
  and person side by side from 900 px), `PersonPane` / `PersonPage`, `openDebtForm` (Give,
  Take, Settle, edit, with 1 week, 2 weeks, 1 month due shortcuts, the calculator and
  `NoteField`). `LedgerController.canEditDebts` is false for view-only members.
- Cloud: members read; owners and editors insert and update, and a debt line must name a
  person of the same account (`person_in_account`). `users_by_email` is for the service role
  only. `debt_notices` has row level security and no policies: only the function reads it.
- Tests: `test/debt_tracker_test.dart` (part payments, oldest first, take then settle, status
  and sorting, reminder times, upgrade from version 3, old backups, sync without and then
  with migration 0010, and a missing Edge Function). `test/screenshots_test.dart` renders
  the list, person, Give, Settle, Send a reminder, the Overdue filter and view only
  (`debts_*`).
- Open: seen only as pictures from a cloud session, not in a browser or on a phone; the
  contact picker and scheduled reminders are not tried on a real phone. Migration 0010 is
  not run and `notify-debts` is not deployed yet: until then debt lines stay on the device
  and wait to upload, with no error. Pushes to the other person go out only when the
  lender's app syncs that day, so one can be late or skipped. The `frontend-design` skill
  was not available in the cloud session, so the screens follow the existing ones.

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
