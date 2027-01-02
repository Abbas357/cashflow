# Cash Flow

All in one finance and expense management solution.

An offline-first cash book for Android, iOS, Windows, macOS, Linux and the web.
Record money in and money out across separate accounts, see where it goes,
print reports, and sign in with Google to keep the same books on every phone
and browser.

## Running and building

**Live web app:** https://abbas357.github.io/cashflow/ (rebuilt and published
by `.github/workflows/pages.yml` on every push to `main`).


Run these from this folder, in any terminal.

| Command | What it does |
|---|---|
| `dart tool/dev.dart` | Runs the debug build on whichever phone is connected (USB or wireless debugging). Hot reload: `r` reload, `R` restart, `q` quit. |
| `dart tool/dev.dart R5CT51XZF3H` | The same, on a phone you name (the id from `adb devices`). |
| `dart tool/build.dart` | Builds the signed production APKs, one per processor type, and saves them as `build/app/outputs/flutter-apk/CashFlow-v<version>-<type>.apk`. `arm64-v8a` is the one nearly every phone takes. A phone that has one of these takes only these from then on (their build number is 1000 or more higher), never a single APK for all processors again. |
| `dart tool/build.dart dev` | Builds the dev APK as `build/app/outputs/flutter-apk/CashFlow-Dev-v<version>.apk`, to copy to a phone without a cable. |
| `adb install -r build/app/outputs/flutter-apk/CashFlow-v<version>-arm64-v8a.apk` | Installs the production APK you already built on the connected phone, no rebuild. `-r` updates it in place and keeps its data. |
| `adb install -r build/app/outputs/flutter-apk/CashFlow-Dev-v<version>.apk` | The same for the dev APK (**Cash Flow Dev**). |
| `flutter run -d chrome` | Runs the web app live in Chrome, with hot reload. |
| `flutter run -d web-server --web-port 8080` | The same, for any browser: open http://localhost:8080. |
| `flutter build web --release --no-web-resources-cdn` then `python tool/serve_web.py` | Builds the release web app and serves it on http://127.0.0.1:8080. See [Open the web app](#open-the-web-app). |
| `python tool/serve_web.py` | Opens the web app you already built (in `build/web`) on http://127.0.0.1:8080, no rebuild. |
| `flutter test` | Runs the tests. |
| `bash tool/analyze.sh` | Checks the code with `flutter analyze`. It lets the notices that Flutter's Material and Cupertino libraries have moved to packages pass, and fails on anything else. On Windows, from Git Bash. |
| `node tool/measure_start.mjs` | Measures how fast the web app in `build/web` starts, on a fast and on a slowed connection. `--engine js` or `--engine wasm` chooses the build. See [Fast loading](#web). Needs Node and Playwright. |
| `bash tool/android_size.sh` | Measures what an Android phone downloads and what the app takes on it, on Linux (a cloud session). The first run also downloads the Android build tools and takes about ten minutes. |

- The dev build installs as **Cash Flow Dev** (`com.finance.cash_flow.dev`)
  and the production build as **Cash Flow** (`com.finance.cash_flow`). Both
  can sit on the phone together, each with its own data, so trying a change
  never touches your real books.
- To install, copy the APK to the phone and open it (allow installs from
  that app when asked), or with a cable:
  `adb install -r build/app/outputs/flutter-apk/CashFlow-v<version>.apk`.
- Before a release, raise `version:` in `pubspec.yaml` (for example
  `1.0.0+1` to `1.0.1+2`). The number after the `+` must go up, or phones
  will not take the APK as an update.
- Signing uses `android/key.properties` and `android/cashflow-release.jks`.
  Both are git-ignored, so **keep a backup**: without them, an update cannot
  be signed and phones will refuse to install it over the existing app.
- The first Android build after a change of the Android toolchain (now Gradle
  9.5.0, Android Gradle Plugin 9.3.1, Kotlin 2.4.20) downloads several hundred
  MB into the Gradle cache (`GRADLE_USER_HOME`, here `E:\dev\gradle`). Builds
  after it need no internet. Plugins that pin other Android Gradle Plugin
  versions are built with these too (`android/build.gradle.kts`).
- On Windows, Android and Windows builds need Developer Mode on
  (`start ms-settings:developers`) so Flutter can link plugins. Windows
  desktop builds also need Visual Studio with "Desktop development with C++".

## Features

* **Ledger**: entries grouped by day, newest first, with running balance.
  Filter by All, Daily, Weekly, Monthly, Yearly or any date range. Search
  notes and amounts. Sort by date or notes. Show only Cash In or Cash Out, or
  an amount range, named in a line under the period while it is on.
* **Big Cash In / Cash Out buttons** with totals for the period on screen.
* **Entry form**: amount with built-in calculator (type `250+120` or use the
  keypad), a Notes field that lists earlier notes as soon as it is tapped
  and narrows them as you type (words in any order; arrow keys and Enter
  pick one), receipt photo, date stepper and time. Save & continue for quick entry.
  The amount takes commas (`12,5` is 12.5, `1,500` is 1500, `1.250,50` is 1250.50)
  and Urdu, Arabic, Hindi and Bengali digits.
* **Faster entry**: worked out on the device from the book's own entries
  (`lib/state/entry_memory.dart`), with nothing stored or sent. A picked note
  switches to the direction it always had, its usual amount and the entries
  made often are there to tap, and Repeat on an entry starts a new one like it.
  A question comes before a likely duplicate and before an amount five times
  the usual or more.
* **Categories**: one optional row under the note, never asked for. The app
  remembers which one a note had last time and shows it before the entry is saved.
  A book starts with twelve (Food, Transport, Bills and so on), and who may write in it
  can rename, add and remove them. Insights then has one line for each category and the
  PDF and CSV a column. An entry without one is grouped by its note, as before.
* **Monthly limit and Insights in plain words**: one amount for a cash book,
  set at the top of Insights, with what is left of it there and in one line on the
  main screen. Insights says the month in a few sentences, compares it with last
  month by the same day and the last 7 days with a usual week, and lists what
  comes back every month. All of it is worked out on the device by fixed rules.
* **Quick line**: the keyboard button beside Cash In and Cash Out takes an
  entry as one line, such as `500 petrol`, `in 2000 salary` or `5 hazar kiraya`,
  and shows how it was read before it is saved.
* **Cash In and Cash Out from the app's icon**: a long press on it, on Android
  and in the installed web app, opens the form in a cash book you can write in.
* **Undo**: deleting an entry shows a bar with Undo for 8 seconds, and Recently
  deleted in the cash book's three dot menu keeps it for 30 days with Put back.
  A transfer comes back in both accounts.
* **History on every entry**: each add, edit and delete is kept with the old
  and new values. The Activity log lists them all.
* **Accounts**: switch, search, add, rename, reorder and delete. Adding one
  starts from a grid of account types under Personal and Business, each with
  its own icon. Expense Tracker (the cash book), Debt Tracker, Shop,
  Savings Goal, Committee, Bills, To-do and Subscriptions, Group Expenses, Rent and Tenants, Fee Collection, Staff and Salary, Invoices, Grocery and Ration, Bookings and Rentals, Clinic, Bus Fare, Tailor and Instalment Plans are all ready. An account made by a
  newer version of the app opens to a notice asking for an update, and its
  data is left as it is. Project was a type until December 2026: an account of it opens to a
  notice, and its owner can delete it there.
* **Debt Tracker**: money given and taken, person by person. Give, Take and
  Settle (a part payment pays the oldest debt first), due dates with 1 week,
  2 weeks and 1 month shortcuts, names from the phone's contacts. The list
  shows You will get or You will give and Due in N days, Due today, Overdue
  by N days or Settled, most urgent first, with filters, search and totals.
  Send a reminder by WhatsApp, text message, email or copy. Reminders to you
  the day before, on the day and while overdue (scheduled on Android, shown
  while the app is open on the web), and a push to the other person when
  they use Cash Flow with the email you saved.
* **Shop**: a point of sale with tabs for Sell, Products, Sales, Customers,
  Overview and the shop's cash book. Tap products or scan barcodes (the
  camera, or a USB or Bluetooth scanner anywhere on the sell screen); an
  unknown code offers to add the product. Quantities, discount, wholesale
  prices, loose goods by amount, quick sale by category, hold and resume
  tickets, and an instant sale switch. Charge by cash (with change), card,
  bank transfer, mobile wallet or credit to a customer. Stock is worked out
  from movements, so two devices selling at once both count; low and out of
  stock alerts, a reorder list, stock bought from suppliers (paid or on
  credit), expiry dates (oldest sold first) and stock counts with a reason.
  Receipts with the shop's details to print, save as PDF or send; returns
  and undo put stock back. Customers and suppliers with credit, payments,
  due dates and reminders. Till open and close with cash counted. The
  Overview shows sales, profit, payment methods, hours, categories, best
  sellers, stock value, dead stock and staff. Barcode labels as PDF, and
  products to and from CSV. Every paid sale, payment and purchase is an
  ordinary cash book line, so reports and PDF export work for shops.
* **Savings Goal**: goals with a target, an optional date, a picture and a
  colour. Add and Withdraw with a date and a note; any line can be changed or
  deleted. Each card shows what is saved, the percentage, what is left and the
  days left, with On track, Behind or Reached, and what to save each month to
  make the date (with no date, the average a month and when you get there).
  A goal opens to its history, a chart of saved against the pace, and who
  added what in a shared account. Optional weekly or monthly reminders to
  save, and a notice at 25%, 50%, 75% and when a goal is reached. Mark a goal
  finished to keep it as it is. A list on the phone, a grid with the chosen
  goal beside it on a computer.
* **Committee**: group savings (a BC) where everyone pays each round and one
  share takes the pot. The amount per share, weekly, monthly or every few
  days, and the members (a member can hold more than one share). The order by
  hand, all drawn at once, or drawn each round on a spinning wheel; the pick is
  saved the moment Start is pressed, and a redraw asks first and is recorded.
  Collect with part payments, Pay out, the current round, a timeline of rounds
  and each member's payments, with a grid of members and rounds on a computer.
  Reminders around each collection day while anyone has not paid, and Send a
  reminder to a member or the result to the group.
* **Bills, To-do and Subscriptions**: bills that come again, and things to buy,
  collect or pay, in one list by day: Late, Today, This week, Later and Some
  day. Add asks which of the two it is, and Mark done is Mark paid for a bill
  and Finish for a thing to do. On top is what there is to pay, to buy and to
  collect, what is overdue, what was paid this month and what the bills cost a
  month and a year. Filters by kind and by person, a search, and Done and paid.
  Can I afford it: what is in a cash book you choose, plus what is to collect,
  less what is to buy and pay and the bills that fall due, up to a day. A month
  view shows the days of both. On a computer the chosen one is beside the list.
  * A **bill** is fixed or varying, weekly, monthly, every few months, yearly
    or once, with the day it is due (the 31st falls on the last day of shorter
    months). Mark paid moves the due day on; pay early, Skip one time, and undo
    any payment. Also record as Cash Out writes the payment in an Expense
    Tracker as an ordinary line, and undo takes it away. A bill shows every
    payment and how the amount changed; edits apply from the next due day;
    Pause and End keep the history. Reminders the chosen days before, on the
    day and while overdue.
  * A **thing to do** needs only a title; an amount, a person, a day and time,
    steps with their own amounts, a repeat, Important and a note can be added.
    One tap on its circle finishes it: with an amount, a small form asks what it
    really came to, and can record it as Cash Out or Cash In when you tick that.
    Money that comes or goes in parts shows what is left. Undo opens it again
    and takes the cash book line away; something that will not be done is
    dropped. A repeating one makes the next when it is finished, also only once
    when two phones finish it offline. You are reminded at its time or that
    morning, and the days before if you choose; Later puts it off in one tap,
    and tapping the reminder opens it. In a shared account you are told when
    someone else finishes one.
* **Group Expenses**: split costs on a trip, in a shared flat or at a dinner.
  The people in the group, typed or from contacts, with you always one of
  them; add people later, and mark someone as left (a person with expenses is
  never removed). Each expense has what it was, the amount, the day and who
  paid, one person or several. Split equally, by exact amounts, by shares or
  by percent, with each part shown as you type; a split that does not add up
  cannot be saved, and the cents always add up. The main screen shows the
  total spent, what each person paid against their share, and who owes whom
  in as few payments as possible. Settle up starts from the suggested amount,
  and Record on a suggestion settles it in one step. Expenses newest first,
  each one opens to who paid and every part, to edit or delete. Balances
  first and expenses below on a phone; expenses on the left and balances on
  the right on a computer. Shared with the group as editors, each person
  picks which one they are and sees their own side. Send a summary or a
  reminder by WhatsApp, text message, email or copy.
* **Rent and Tenants**: houses, flats and shops rented out, month by month.
  Each unit has a name, an address and a tenant (name, phone, monthly rent,
  due day, advance or security, the day they moved in), or is empty. The main
  screen shows this month for each unit (Paid, Part paid, Not paid, Overdue by
  N days) with filters, and expected this month, collected, outstanding and
  arrears at the bottom. Collect rent starts from what is owed and shows the
  months a payment covers: it always pays the oldest unpaid month first, and a
  part payment leaves the rest outstanding. Each payment has a receipt (tenant,
  unit, months, amount, still outstanding) to print, save as a PDF or send. A
  month-by-month grid per tenant; a rent raised from a chosen month leaves the
  months before at the old amount; Tenant leaving closes the tenancy with the
  advance returned or kept, keeps the history and frees the unit. Costs on a
  unit, and what it earned in a year. Reminders three days before the due day,
  on the day and while overdue, and Send a reminder to the tenant. Rent
  collected and a cost of a unit can also be a line in an Expense Tracker or
  Shop, taken away again when the payment is deleted. Units on
  the left and the chosen tenant beside them on a computer.
* **Fee Collection**: an academy, tuition centre or gym with monthly fees.
  Groups (classes, batches or plans) each have a fee and a due day, or the
  day each member joined. Members are added one at a time or by pasting a
  list of names, with a phone (theirs or a parent's) and the day they
  joined; nothing is owed before it. The main screen shows this month for
  each member (Paid, Part paid, Not paid, Overdue) by group and status, with
  search, and expected, collected, outstanding and arrears at the bottom.
  Collect fee pays one month or several, oldest first, with one-time charges
  such as admission or an exam fee, and gives a receipt to print, save as a
  PDF or send, and an optional Cash In line in a cash book. A discount or a group's new fee counts from a chosen month; a
  member can move to another group or leave and keep their history. A
  reminder on each due day says how many have not paid, and Send a reminder
  goes to everyone who owes, one after another. Groups on the left, members
  in the middle and the chosen member on the right on a computer.
* **Staff and Salary**: employees on a monthly salary or a daily wage, with
  a phone, role and the day they joined. Advances come off one month's pay
  or a fixed amount each month; bonuses, deductions and days absent (or days
  worked, for a daily wage) change a month with a reason. Payable is the
  salary less advances, deductions and absences plus bonuses, and joining or
  leaving mid-month pays for the days worked. Pay salary pays one employee,
  Pay everyone all who are owed; a part payment carries the rest to the next
  month. A salary slip (salary, each addition and deduction, net payable, net
  paid) to print, save as a PDF or send. A raise counts from a chosen month;
  leaving keeps the history and shows what is owed either way. Each payment
  and advance can also be a Cash Out line in an Expense Tracker or Shop, taken
  away again when it is taken back. A pay day for the account, with a
  reminder on it. Employees on the left and the chosen one's month and
  history beside them on a computer.
* **Invoices**: bills to customers, with payments and who is late. Business
  details (name, address, phone, tax number, a footer), a prefix and the
  next number, days until due and a tax percent for new invoices, and saved
  items. An invoice has a customer, a date and due date, lines (what,
  quantity, unit price; saved items and anything billed before are offered
  as you type), a discount as an amount or a percent, one tax percent worked
  out after the discount, and a note. It starts as an estimate with no
  number and is issued with the next one; it can be changed until money is
  received on it, and cancelling keeps its number out of every total.
  Receive payment on an invoice, or from a customer, paying their oldest
  invoice first and never more than they owe, with a receipt and an
  optional Cash In line in a cash book. The invoice as a PDF, printed or
  sent as text; a customer's page with a statement PDF; Send a reminder,
  and a reminder to you while an invoice is overdue. Two phones that issued
  the same number offline are told, with one tap to renumber. The list
  filters by Unpaid, Overdue, Paid and Estimates and searches by customer or
  number; from 900 px the chosen invoice is beside it.
* **Grocery and Ration**: the month's ration list, bought against a budget.
  A household list of items (name, unit, usual quantity a month, category,
  price), set up from a starter list of common items that can be changed,
  trimmed or skipped. Each month starts from the usual quantities at the
  latest prices with nothing ticked, and a budget (last month's, or what the
  list costs). Buy ticks an item as it goes in the basket, in parts across
  trips; something not on the list counts as an extra. The shopping view
  shows what is still to buy by category, with the trip's total, the month's
  spending and what is left of the budget, and writes one Cash Out line for
  the trip when asked. Each item keeps its price history: the latest price,
  the change since last month and three months ago, the cheapest shop. The
  list can be sent as text. Earlier months are kept and can be looked at.
* **Bookings and Rentals**: what you hire out by date, such as a hall,
  tents, chairs, a generator or a car. Each thing is charged per day, per
  hour or a fixed price per booking, with how many you have and a security
  deposit. A booking has the customer, whole days or times, the place, the
  things with their quantity and rate, extra charges and a discount; it is
  never more than is free on those dates (the form says how many are free),
  and two phones booking the last ones offline both keep theirs, marked
  Overbooked. Receive payment takes an advance, more later or the balance,
  and a deposit kept apart from income, with a receipt each time and an
  optional Cash In line for the payment and another for the deposit (a Cash
  Out line when it is given back). Hand over, Returned (late days
  charged at the booking's rate, damage, the deposit given back less what is
  kept) and Cancel (the advance given back or kept in part, what is given
  back taken out of the cash book it went into). The main screen shows
  today (going out, coming back, to collect), what is coming and a month
  calendar; from 900 px the calendar is on the left and the day and booking
  on the right. A booking slip and a final bill as PDF, printed or sent, and
  reminders the day before, on the day things are due back and while money
  is owed after the return.
* **Clinic**: the money side of a clinic, with no medical records: patients
  by day, the fees collected and each doctor's share. Set up once with the
  clinic's name, address and phone for receipts, each doctor's share (a
  percent of what their patients are charged, a fixed amount per patient,
  or none for the owner) and each service with its fee and whether the
  doctor's share applies. New visit takes the patient (found by name or
  phone, with an optional age), the doctor, the services with fees that can
  change for that visit, a discount or a free visit with its reason, and
  what is paid now. Tokens run from 1 each day for each doctor, worked out
  from the order patients came, and a tap marks a patient seen. A patient
  seen within the follow up days is offered the follow up fee. Receive
  payment pays the oldest visit first, with a receipt each time and an
  optional Cash In line. Doctors and shares shows each doctor's share for a
  period and what is still owed to them, with Pay doctor; Costs keeps rent,
  staff and supplies, and both can be a Cash Out line in a cash book; Close the day gives the cash that should be in the
  drawer. The main screen shows a day's numbers and tokens; from 900 px the
  tokens are on the left and the chosen visit and the patient's earlier
  visits on the right. A next visit date reminds you on that day.
* **Bus Fare**: the seats of each day's trips, sold one by one. Set up once
  with a bus and its number of seats (the rows are worked out and drawn, up
  to 120, as 2 and 2, 2 and 1, 1 and 1 or a van, or a two level sleeper),
  a route with its stops and fares, and a timetable if the times are fixed.
  A trip opens as the bus itself: green seats are free, orange ones chosen
  or reserved, red ones booked, with the passenger's initials. Tap seats,
  type a name (mobile, email and identity card number are optional), and
  issue the ticket or reserve, which holds the seats until a time before the
  trip leaves. The ticket has the company, the bus and its photo, the seats,
  the money and a QR code that holds only its number; it is sent as a
  picture or a PDF, printed (also on receipt paper) or sent as text. It can
  be changed, given another seat, moved to another trip or cancelled with
  money given back, and scanned when boarding. Each trip has its costs, what
  is left and the cash that should be in hand, and closing it can write one
  Cash In and one Cash Out line. A passenger list prints for the driver. A
  day that is over is final. Two phones that sold one seat offline both keep
  their ticket, and the seat shows as booked twice until one is moved. From
  780 px the trips are on the left and the bus beside them, from 1080 px
  with the form or ticket on the right. You are reminded on the day of a
  trip that has seats reserved and not paid.
* **Tailor**: customers' measurements, orders and delivery days. Set up once
  with the garments you make and their prices; each garment has its own list
  of measurements, all of which can be renamed, switched off, reordered or
  added to. A customer needs only a name and gets a number to write on the
  cloth. Measurements are taken one at a time with a picture of a man, a
  woman or a child that shows where the tape goes, on a pad with ¼, ½ and ¾,
  in inches or centimetres; on a wide screen the list is on the left and the
  large picture on the right. A new set starts from the last one, never
  replaces it, and shows what changed. An order has its garments, prices,
  style, cloth, an optional trial, the delivery day (each day shows the
  pieces already promised for it), a discount and an advance, and keeps the
  measurements it was made with. Each garment goes from Taken to Cutting,
  Stitching, Ready and Delivered with one tap, and clothes can be given with
  a balance left. The receipt has no measurements, and the work slip for the
  one who sews has no price or phone number; both, and a measurement card,
  are sent as a picture or a PDF, printed (also on receipt paper) or saved.
  A payment pays the oldest order first and can also be written as Cash In.
  The main screen shows what is to deliver today, late, on trial and ready;
  from 900 px the orders are on the left and the chosen order or customer on
  the right. You are reminded the day before a delivery or a trial, on the
  day, and while an order is late.
* **Instalment Plans**: goods or money paid for by instalments (qist), both
  what you collect and what you pay, with their totals always apart. A plan
  needs a name, a price and a number of instalments; a phone, an identity
  card, an address, up to two guarantors, the thing and its serial number are
  optional. You type the instalment price: there is no interest and no
  percent, and with a cash price the difference is shown as the profit. Type
  how many instalments or how much each one is, every month, every week or
  every two weeks; amounts are whole and the last one takes the rest. Every
  due day is shown before saving and can be changed. A payment pays the
  oldest instalment first, never more than is left, and can also be written
  in a cash book. A plan can be finished early with a discount, take a late
  charge typed by hand, have its days moved (what was agreed before stays in
  its history) or be stopped. The main screen shows this month's due,
  received, late and still to come, then the plans, late first, each with a
  bar; from 900 px the chosen plan is on the right with a grid of its
  instalments. There is an agreement to sign (the only paper with identity
  card numbers), a receipt for each payment (A5 or receipt paper) and a
  statement, sent as a picture or a PDF, printed or saved. Remind everyone
  due today or everyone late one after another, and a late one's guarantor.
  You are reminded once on each due day for all you collect, and before, on
  and after the day for each plan you pay.
* **Transfers** between cash book accounts as a linked pair, from where money
  moves: Transfer money in a cash book's More menu, in a cash book's Options
  in Accounts, and on a shop's Sales tab. Other account types have none.
* **Reports**: Insights (monthly in/out chart, balance trend, where the money
  went, spending by weekday, largest expenses), Account summary, Transactions
  across all accounts, PDF and CSV export, printing with your name, address
  and the app icon in the header. The personal types have their own:
  Debt Tracker (Balances, Due dates), Savings Goal (Progress, Saved by
  month), Committee (Rounds, Payments), Bills, To-do and Subscriptions (This month,
  Cost per year, Coming up month by month, and Planned and real, what each finished
  thing cost against its plan) and Group Expenses (Balances, Spending). So have the
  business types: Shop (Sales, Stock, Customer dues, and the cash book
  reports for its cash book), Rent and Tenants (Collection, Arrears, Units),
  Fee Collection (Collection, Unpaid, By group), Staff and Salary (Payroll,
  Advances) and Invoices (Sales, Outstanding by
  age, By customer, Tax). Grocery and Ration has This month (by category,
  and what was not on the list), Price changes and By month. Bookings and
  Rentals has Bookings (month by month), Use (each thing's days booked and
  what it earned), Dues and Deposits. Clinic has Daily summary
  (each day of a month), By doctor (share, paid and owed), By service and
  Patient dues. Bus Fare has Day (a trip opens to its seats), Destinations,
  By month, Routes and buses, Coming days and Dues. Tailor has Orders (month
  by month), Work (pieces to make by delivery day and state), Garments and
  Dues. Instalment Plans has Collection
  (month by month), Late (with phone and guarantor), Coming months and Plans (with
  the profit). Each is a title, the period where
  one makes sense, a row of totals and a table or chart (a list on a phone),
  with Save as PDF and Print, and the same figures as the account's own
  screen. Where the type already shows a thing, the report links to it: a
  shop's tabs, a salary slip (tap an employee in Payroll).
* **Three dot menus** hold only the open screen's own actions, in short
  rows (`MoreRow` in `lib/ui/widgets/common.dart`). A cash book's has sort
  and order as two rows of choices, the date range, Print, Transfer money
  and Recently deleted; backup and your name and address are in the side menu and Settings.
* **Sharing** (signed in): invite someone by their Gmail address or show a
  QR code, as Can edit or View only. They accept in the app and see every
  entry from then on. The Sharing page shows who accepted and how many
  entries each person made.
* **Notifications**: a bell beside the light/dark switch when someone you
  share with adds, edits or deletes an entry; mark one or all as read.
  Android gets Firebase push notifications even with the app closed (setup
  in [docs/SUPABASE_SYNC.md](docs/SUPABASE_SYNC.md#turning-on-firebase-push)),
  the web app browser notifications.
* **Sign in with Google** (web and Android, no passwords): the books sync to
  Supabase in the background and appear on every device signed in to the
  same Google account. Works offline; changes upload when back online.
* **Delete account** (signed in, web and Android): removes the books, the
  Google details held in Supabase and everything on the device. Public page
  for Google Play: https://abbas357.github.io/cashflow/delete-account/ (see
  [docs/SUPABASE_SYNC.md](docs/SUPABASE_SYNC.md#deleting-an-account)).
* **Backup and restore**: the app keeps backups by itself, at most one a day
  when something changed (the newest 7, and 3 each from before an update and
  before a restore). They stay in the app's own storage. Send a backup to
  myself and Export give everything as one JSON file, a few settings
  included. Someone who is not signed in is reminded every 14 days that the
  books are nowhere else. Restore shows each account in a file beside the
  one on the device; the ticked ones are put back, a copy is kept first, and
  Undo takes it back. Android's own backup keeps the database only
  (`android/app/src/main/res/xml/`).
* **App lock** (off until it is turned on in Settings): a PIN of 4 to 8 digits, and on Android
  the fingerprint, face or lock of the phone too, at every start and after a time away. A
  forgotten PIN never erases anything: the phone's own lock or the same Google account opens
  it. It closes the screen; it does not encrypt the books.
* **Hide amounts**: the eye in the top bar puts dots in place of the amounts on the first
  screen of every account. Opened pages, papers and files still show them.
* **Light and dark** themes (toggle on the main screen). Over 60 currencies
  to pick from, each with its usual number grouping (4,78,940 / 478,940 /
  478.940 / 478 940 / 478'940), which can be changed on its own.
* **Right for each country**: in Settings the symbol goes before or after the amount, times
  are in 12 or 24 hours, and the week starts on Monday, Saturday or Sunday. A new install takes
  the clock and the week of its country. The year can start in any month, for Yearly, This year
  and the yearly reports. A phone number saved without a country code gets the one of the
  chosen country when WhatsApp opens.
* **A currency for an account**: Accounts, the three dots, Currency. Everyone who opens the
  account sees it, and only its owner sets it; an account without one shows the currency of the
  device. Nothing is converted and no exchange rate is used: books in two currencies have a
  total each, never one sum, and money is transferred only between books in one currency.
* **How to pay me**: in the three dot menu of the types that ask customers for money (in a Shop,
  on the Sell tab). The owner writes up to six lines, such as a bank account or a wallet number,
  and scans or pastes their own payment code once; its text is kept to the letter and drawn again.
  A reminder ends with the lines, and an invoice, a receipt or a statement prints both, only
  while something is left to pay. Everyone who shares the account sees them, only its owner
  changes them. The app checks nothing in them and never moves money.
* **Today**: the first row of the menu in every type. One page with the cash in hand of every
  cash book, what came in and went out today, and what is due from every account: late, today,
  in 7 days and in 30 days, each line in the words of its own account. A tap opens the thing
  itself or its account. When more is to pay within 7 days than there is cash, one line says how
  much is short; money to collect is told apart and never added. Two currencies are never added
  together. Nothing is written on this page.
* **Search in every account**: the search of the menu (`Ctrl+K`) also finds entries of every cash
  book by notes or amount, people by name or phone, and invoices by number or customer, from two
  letters on. Each result names its account, and a tap opens the entry, the invoice or the
  person (in types that show one thing at a time; in the others, the account). It reads only
  this device.
* **Reminder times and two notes** (Settings, Reminders; all set by the phone itself, with no
  server): the times of the day's reminders, and one time for the others. A note at the end of
  the day with what came in and went out, off until it is turned on. On Android a note to track
  your expenses when the app was not opened for three days, then every three days up to ten
  times, on until it is turned off.
* **Responsive**: phone layout with a drawer and menu search. On desktop and
  web, a sidebar that stays beside every page: drag its edge to resize,
  fold it to icons (`Ctrl+B`), search every page and account (`Ctrl+K`). Folded, the
  logo at its top turns into the button that opens it when the pointer is
  over it. Wide screens add an overview panel.
* **One menu that knows the account**: its first section is named after the
  open account's type and holds that type's pages (Home, a Reports group,
  the Activity log for cash books); Manage and App are the same everywhere.
  Help opens on the guide for the open account's type, with a link to every topic.
* **Guided start**: the first account of each type opens with a walkthrough that
  darkens the page but for the button to press now, and leads through a real first
  entry up to Save. Skip ends it; Show me around on the Help page starts it again. It
  writes nothing by itself. An empty account also has a How to use it button,
  and Watch the video, which plays the type's how-to video inside the app. Help has them all. The code is in
  `lib/ui/guide/`, and each type's steps are in its own `*_guide.dart`.
  A type's reports are declared in `lib/ui/navigation/menu_items.dart`
  (`typeReports`: a label, an icon and an address each). Shortcuts: `Ctrl+I` Cash In, `Ctrl+O` Cash Out,
  `Ctrl+F` search, `Ctrl+Enter` save.

## Project layout

```
lib/
  core/        theme, formatting, currencies, cloud config, routing
  data/        SQLite schema, models, LedgerRepository
  state/       settings, ledger state, periods, analytics
  services/    cloud sync and Google sign-in, PDF and CSV reports
  ui/          screens (home, entry, accounts, reports, settings, help, guide)
assets/brand/  the logo (logo.svg), the app icon and its generated variants
supabase/      cloud schema with RLS, sync stamps, contact matching
docs/          SUPABASE_SYNC.md: how sync works and how to turn it on; videos.md: the how-to
               videos on YouTube; prompt/: how each phase is built; checklists/: what to walk on
               real phones, and release.md, the routine before each Android update
tool/          build.dart, dev.dart, make_icons.dart, inline_logo.dart, serve_web.py,
               web_cache_bust.dart, measure_start.mjs, android_size.sh, videos/ (the how-to videos)
test/          money, data, sync and privacy tests, screenshot harness
```

## Web

### Open the web app

**Live, while working on it** (hot reload, debug build):

```
flutter run -d chrome
```

Chrome opens on its own. To use another browser, start a plain server
instead and open the address it prints:

```
flutter run -d web-server --web-port 8080
```

then go to http://localhost:8080. In the terminal, `r` reloads after a code
change, `R` restarts, `q` stops the server.

**The release build, as it will be deployed:**

```
flutter build web --release --no-web-resources-cdn
python tool/serve_web.py
```

then go to http://127.0.0.1:8080. `--no-web-resources-cdn` serves
everything from the app's own host, so it works offline. For another port,
`python tool/serve_web.py 9000`. Press `Ctrl+C` to stop. After changing
code, run the build again and refresh the page (no restart needed). To have
the WebAssembly build in it as well, as the published app does, add
`--wasm --enable-wasm-deferred-loading` (see [Two builds](#web)).

**A release build you already made:** skip the build and just run

```
python tool/serve_web.py
```

then go to http://127.0.0.1:8080. It serves whatever is in `build/web`
from the last build. Keep the terminal open while you use it. Opening
`build/web/index.html` directly from the folder does not work.

`serve_web.py` listens on this computer only. To open the app from a phone
on the same Wi-Fi, use the live server with
`flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080` and go
to `http://<this computer's IP>:8080` (find it with `ipconfig`). Windows may
ask to allow it through the firewall.

**Addresses.** Every page has a real address (`/insights`, `/reports`,
`/settings`, ...). A report of another account type is at `/report/<name>`
(`/report/debt-balances`, ...); opened while an account of another type is
open, it says which type it is for and offers to switch. The ledger lives at `/account/<uuid>`, with the Cash In
and Cash Out popups at `/account/<uuid>/cash-in` and `/account/<uuid>/cash-out`.
How the account is being viewed rides in the query, for example
`/account/<uuid>?period=monthly&date=2026-10-01&q=milk`, so a refresh, Back
or a bookmark lands on the same screen. `/` opens the current account. A
half-typed Cash In or Cash Out survives a refresh.

Because the addresses are real paths, the web host must send unknown paths
to `index.html`:

* Local preview: `python tool/serve_web.py` does this
* Firebase Hosting: `"rewrites": [{"source": "**", "destination": "/index.html"}]`
* Nginx: `try_files $uri $uri/ /index.html;`
* Netlify: a `_redirects` file with `/* /index.html 200`

**Loading screen.** While the app starts, `web/index.html` shows the app's
own frame, in the theme the person chose: the menu where it will be (or the
top bar on a phone), with the logo and a progress bar where the page will
be. The logo is written into the page as SVG, so it shows with the page's
first bytes and no image is downloaded. `web/flutter_bootstrap.js` moves the
bar at each startup stage (code downloaded, engine started, app running).
The app's first frame (`lib/boot.dart`) is the same frame in the same
place, so nothing jumps; the ledger replaces the bar once the database is
open. The sizes in the page are those of `SidebarSize` and `AppSidebar`
(`lib/ui/navigation/app_shell.dart`): change them together.

**Fast loading.** The first download holds only what a cash book needs.
Every other account type, PDFs, charts and report pages, the scanner, QR
codes, Help, How to use and the privacy policy are parts fetched when first
used (`lib/ui/parts.dart` lists them; `PartView` and `loadPart` in
`lib/ui/widgets/part.dart` show a loader, and Try again if a part cannot
arrive). Phones and desktops have every part inside the app. Anything from
`pdf` or `printing` goes through `Pdf` in `lib/ui/reports/pdf_door.dart`
and is imported nowhere else.

The published app (not a local build) also does this, set up by
`tool/web_cache_bust.dart` after the build:

* On a first visit the page names its big files up front (the app's code,
  the engine, the fonts), so the browser downloads them all at once instead
  of one after another. The database's files follow once those are in.
* The parts go into a folder named after the build (`parts-<build>/`), and
  the app asks for them there, so a page never gets another build's part.
* A service worker (`web/sw.js`) keeps the files on the device. Once the
  ledger is up it also fetches every part and every file that is only
  needed later, so from the second visit any account type opens with no
  connection. Later visits open from disk without waiting on the network.
  After a new deploy the kept build opens first, the new one is fetched in
  the background, and the app offers **Reload**.

**Two builds.** The published folder holds the app as JavaScript and as
WebAssembly. `web/index.html` says which browsers get which, and for now
every browser gets JavaScript. `?engine=wasm` in the address chooses
WebAssembly for that visit and `?engine=js` JavaScript, and the version
line at the end of Settings names the one that is running. Both keep the
same books on the device. The page names, fetches and keeps the files of
the running build only.

The on-screen PDF preview works offline too. The `printing` package draws
its pages with pdf.js, which it would fetch from unpkg.com; the two files are
in `web/pdfjs/` instead, and are fetched in the background after the first
screen. They have to be of the version the package names. The publish step
compares the two and stops when an upgrade of `printing` has moved it: then
take both files from `pdfjs-dist` of the new version on npm.

`node tool/measure_start.mjs` opens `build/web` in headless Chromium and
prints, for a first and a repeat visit on a fast and on a slowed
connection, the bytes downloaded and the time to the loading screen, the
app's frame and a ledger that can be used. Run it before and after a change
that could slow the start. `--engine wasm` measures the WebAssembly build.

**Storage.** The web build keeps its data in SQLite compiled to WebAssembly
(`web/sqlite3.wasm`, `web/sqflite_sw.js`). If the `sqflite_common_ffi_web`
package is upgraded, refresh them with
`dart run sqflite_common_ffi_web:setup --force`. All open tabs share the one
worker, so its address never changes. `lib/data/db/db_factory_web.dart` frees
the others when a tab is closed in the middle of a save; it reads the
package's own messages, so try two tabs again after an upgrade.

## Texts and languages

What the app says is not in the code. The texts stand in `lib/l10n/`, one
folder for each set, in English (`lib/l10n/shared/shared_en.arb`), and the code
asks for one by its name: `texts.save`, or `texts.memberRemoveTitle(name)` for one with
a value. The set `shared` is what the first screen and all account types
share. Every other account type has a set of its own, asked for as `debtWords.<name>`,
`feesWords.<name>` and so on, and so has Help. Bills and the things to do share one.

To add or change a text, edit the `.arb` file and run:

```
dart run tool/texts.dart
```

It writes `lib/l10n/gen/`, which is committed: a build does not make it, and
`test/texts_test.dart` fails when it is old. A text with a value, and a short one that
could mean two things, has a note (`description`) for whoever translates it. A sentence
is one text with its values inside, never put together from pieces, and a count is a plural.

`lib/l10n/language.dart` lists the languages. There is only English so far, so Settings shows no
choice. What another language needs is in `docs/prompt/CHANGELOG.md` under Phase 40.

## Logo and app icon

The logo is `assets/brand/logo.svg`: a flat redraw of the app icon. The app
draws it everywhere the brand shows (menu, startup screen, Help, welcome),
and the plain web pages carry a copy inline. After changing it, run:

```
dart run tool/inline_logo.dart
dart run tool/make_privacy_html.dart
```

The first writes it into `web/index.html` and `web/delete-account/index.html`;
the second rebuilds `web/privacy/index.html`, which takes it too.

The launcher icons, the favicon, the Apple touch icon, the icons in
`web/manifest.json` and the logo in PDF reports stay PNG, as phones,
browsers and the PDF need. Their source is `assets/brand/app_icon.png`. To
change them, replace that file and run:

```
dart run tool/make_icons.dart
dart run flutter_launcher_icons
dart run tool/make_icons.dart
```

The first run makes the platform variants (Android adaptive foreground, iOS
square, macOS margin, web maskable, and the Android launch picture: the
small icon with an empty progress bar, matching the app's startup screen); `flutter_launcher_icons` places them on
every platform; the second run restores the web favicon and maskable icons
that it overwrites.

## Screenshots for review

```
flutter test test/screenshots_test.dart --dart-define=SHOTS=build/shots
```

renders the main screen, Notes, the logo, account types, the Debt Tracker
(`debts_*`), the Shop (`shop_*`), the Savings Goal (`savings_*`), the Committee (`committee_*`), Bills, To-do
and Subscriptions (`bills_*`), Group Expenses (`group_*`), Rent and Tenants (`rent_*`), Fee Collection (`fees_*`), Staff and Salary (`staff_*`), Invoices (`invoices_*`), Grocery and Ration (`grocery_*`), Bookings and Rentals (`bookings_*`), Clinic (`clinic_*`), Bus Fare (`bus_*`), Tailor (`tailor_*`), Instalment Plans (`instalments_*`), every step of each type's walkthrough (`guide_*`) and the welcome popup (phone and desktop, light and dark) and
Insights to PNG. Pass `--dart-define=FONTS=<flutter>/bin/cache/artifacts/material_fonts`
on Linux.
`--dart-define=LANG=<code>` draws them in another language.

To see what a change did to them, draw them before and after it into two folders and run
`dart run tool/compare_pictures.dart <before> <after>`. It names those that are not the
same to the byte; one that shows the time of day differs by itself.

## How-to videos

```
bash tool/videos/make.sh rent        # one account type, or several
bash tool/videos/make.sh cashflow    # the general one, on the whole app
bash tool/videos/make.sh all         # all 18
```

makes a short video for each account type, and one for the whole app: its real screens, a calm
voice, the same words above the screen, and a red frame round what is spoken of. It runs on Linux
and takes about five minutes for one type. The first run also downloads the voice (about 390 MB). Everything is kept outside
the project, in `/tmp/cashflow-videos` or the folder named in `WORK`: the finished `<code>.mp4`
and its subtitles `<code>.srt` are in `out/`. The app does not hold the videos.

What each video says and shows is in `tool/videos/tour_app.dart`, `tours_personal.dart` and
`tours_business.dart`: one `say` for each scene, with what is pressed after it. After changing one,
`DRAFT=1 bash tool/videos/capture.sh rent` and then `python3 tool/videos/sheet.py` (its first lines
say how) put all its scenes on one picture, to look at before the video is made. While a video is
made, every line the voice says is written back to text, and each one that differs from the script
is shown: listen to those. A word said wrongly is spelled for the voice in `SOUND` in
`tool/videos/say.py`, or the line is tried again with another number in `TRY`.

The voice and its pace are `SPEAKER` and `PACE` in `tool/videos/film.py`; changing one speaks
every line again.

The titles, descriptions and tags for YouTube are in `docs/videos.md`. The address of each video is
in Supabase, table `how_to_videos`: a type offers its video in the app (on the empty screen of a new
account and in Help) once a real YouTube address is there, with no new version of the app.

## Cloud sync

Sign in with Google and sync through Supabase. It stays off until a
Supabase project is set in `lib/core/config/cloud_config.dart`. See
[docs/SUPABASE_SYNC.md](docs/SUPABASE_SYNC.md) for how it works and the
setup steps (Supabase project, migrations, Google OAuth client, redirect
URLs).

## Users per country

The first time the app opens, it works out the country on the device and
uses it to preselect the currency, the first day of the week, the clock and
where phone numbers are from:

- Android: the SIM's country, then the mobile network's, then the time zone.
- Web: the browser's time zone.
- Anywhere, as a last resort: the region in the language setting.

Once the welcome popup is finished, each install reports to the `installs`
table in Supabase (`supabase/migrations/0007_installs.sql`), signed in or not.
Count people per country in the Supabase SQL editor:

```sql
select country, count(*) as installs
  from public.installs
 group by country
 order by installs desc;
```

This counts installs, not people: reinstalling, or using another phone or
browser, adds a row. Settings, Usage statistics shows what the install sends
and can delete it (`supabase/migrations/0008_delete_install.sql`), after which
that install reports nothing more until its switch is turned on again.

## Crash reports and usage counts

An error that nothing in the app caught becomes one row in `crash_reports`, and
each install has one row of counts in `install_counts`
(`supabase/migrations/0029_crash_reports.sql`). A crash report holds the kind of
error and the places in the code, never the error's text, and no ID. A count is
a value from a fixed list. One switch in Settings, Usage statistics, turns both
off. People who used the app before are told once, and nothing is sent before.

Read both in the Supabase SQL editor. Crash reports, the newest first:

```sql
select version, platform, error,
       array_to_string((string_to_array(stack, E'\n'))[1:3], E'\n') as top,
       count(*) as times, max(created_at) as last, min(id) as first_id
  from public.crash_reports
 group by 1, 2, 3, 4
 order by last desc;
```

The whole of one, by its `first_id`:

```sql
select * from public.crash_reports where id = 1;
```

Each count as a share of the installs that sent counts:

```sql
with c as (select * from public.install_counts),
told as (
  select 'version' as count, version as value from c
  union all select 'language', language from c
  union all select 'signed in', signed_in::text from c
  union all select 'first entry', first_entry::text from c
  union all select 'type opened', unnest(string_to_array(types, ',')) from c
  union all select 'walkthrough', unnest(string_to_array(guides, ',')) from c
  union all select 'backup saved', backup::text from c
  union all select 'icon shortcut', shortcut::text from c
)
select count, value, count(*) as installs,
       round(100.0 * count(*) / nullif((select count(*) from c), 0), 1) as percent
  from told
 where value is not null
 group by 1, 2
 order by 1, 3 desc;
```

An Android report can be read as it is, as long as the release is built without
`--obfuscate`. One from the web names places in the shortened code, such as
`main.dart.js:4021:118`. Its `build` is the commit it was published from: open
that commit's run under Actions on GitHub, download the artifact
`source-maps-<build>` (kept for 90 days), and give the report's `error` and
`stack` to `node tool/read_crash.mjs <folder of maps>`.

These see errors of the app's own code. A crash below it, or a screen that stops
answering, is in Play Console under Android vitals.

## Privacy policy

The text lives in `lib/core/legal/privacy_policy.dart`. It appears in the app
(Help, Settings and the welcome popup, at `/privacy-policy`) and on
the public page https://abbas357.github.io/cashflow/privacy/, which is
`web/privacy/index.html`. After changing the text, run
`dart run tool/make_privacy_html.dart`; a test fails if the two differ.

For Google Play, in Play Console, App content:

- **Privacy policy:** https://abbas357.github.io/cashflow/privacy/
- **Account deletion:** https://abbas357.github.io/cashflow/delete-account/
- **Data safety:** declare what the policy lists, including Approximate location
  and Device or other IDs for usage statistics (purpose: Analytics), and answer
  Yes to data deletion requests. For crash reports and usage counts: Crash logs,
  Diagnostics and App interactions.
