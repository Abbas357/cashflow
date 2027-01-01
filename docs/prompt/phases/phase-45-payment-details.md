# Phase 45: Payment details on papers and reminders

Goal: a business writes once how it wants to be paid, and its invoices, receipts and reminder
messages carry it. The app itself never touches the money.

Proposed on 2026-12-28 and asked for by the user the same day. Decisions 83 to 86, in
`decisions.md`, are ticked before this phase starts. Decision 4 holds: no server sends anything,
the person sends every message from their own apps. Decision 17 holds: nothing about any
country's tax or bank rules. Decision 25 holds: a payment code is kept as its text, never as a
photo. One new table, the next free local database version and the next free migration number.
Reuses "Send a reminder" (Phase 4), the papers of Phases 5 to 26, the camera scanner (Phase 5),
the phone country codes of Phase 38 and the texts of Phase 40; see `CHANGELOG.md`.

The Expense Tracker is not touched: a cash book has no paper that asks anyone for money.

### 45.1 What the app does, and what it never does

- Cash Flow never moves money, never takes a payment and never talks to a bank, a wallet or a
  payment service. It prints the business's own words and the business's own code on that
  business's papers, and puts the words into messages the person sends by hand.
- It checks nothing: it cannot know whether a number is right or whether a customer paid. A
  payment is recorded by hand, as now.
- The page that holds the details says so in one line: "Cash Flow only prints these details. It
  never moves money."

### 45.2 Where it stands

- No field holds payment details today. Some types have a free line at the foot of a paper
  (`footer` in `invoice_settings`, and the like in Shop, Bus Fare, Tailor and Instalment Plans),
  where a bank account can be typed. Those lines stay as they are.
- "Send a reminder" is `showSendReminder` and `showSendReminders`
  (`lib/ui/people/send_reminder.dart`). The type builds the message, and the person can change
  it before it goes to WhatsApp, a text message, email or the clipboard.
- Papers are made through `Pdf` (`lib/ui/reports/pdf_door.dart`): `ReceiptPdf` for a
  `MoneyReceipt` (`lib/services/receipt.dart`), `InvoicePdf`, `BookingPdf`, `ShopPdf`, `BusPdf`,
  and `SheetPdf` for the `Sheet`s of Tailor and Instalment Plans, which `DrawnSheet` also draws
  on the screen and as a picture.
- A QR code is already drawn in a PDF (`pw.BarcodeWidget` in `BusPdf`) and on the screen
  (`QrImageView`), and read by `CameraScanner` (`lib/ui/shop/camera_scanner.dart`). So this
  phase needs no new package.

### 45.3 "How to pay me", for each account

- One new synced table, `pay_details`, with one row for an account whose id is the account's id,
  as `invoice_settings` has: `details` (free text, at most 6 lines and 400 characters),
  `qr_text` (the text of the business's own payment code, at most 1,000 characters) and the
  usual stamps. It joins `AppDatabase.syncedTables` and the backup list in `LedgerRepository`.
- The text is free on purpose, so that it fits any country. The page gives hints, such as
  "Bank, name on the account, account number or IBAN" and "Wallet and its number", and builds
  in no bank, no wallet and no format.
- **The code.** The person scans their own payment code once, from their bank's or wallet's app
  or a printed card, with the camera scanner (`cameraScanner` in `lib/ui/parts.dart`). Where
  there is no camera its text can be pasted. The app keeps the text and draws the code again
  from it. The picture is never kept (decision 25).
- Trap: a payment code ends in a check over every character before it. The text is kept and
  drawn exactly as read: nothing trimmed, no letter changed. `CameraScanner` trims what it reads
  today; for this text it must not.
- The page shows the drawn code and asks the person to scan it once with their own bank's app,
  to see their own name, before they rely on it. Under it, in plain words: "Show this code only
  to be paid. Scanning someone else's code pays money out. It never brings money in."
- The page is "How to pay me" in the three dot menu of the types in 45.4, as a `MoreRow`. It is
  loaded as a part (`lib/ui/parts.dart`), so the first download does not grow by it.
- Who sees and who changes the details is decision 83. By its default every member of the
  account sees them, since they are on its papers, and only the owner changes them: an editor
  who could change an account number could turn customers' payments to another account. So the
  table's read policy mirrors `entries`, and its insert and update policies allow the owner
  only. The others see the page with no Save button, and the device refuses their write too.

### 45.4 Which messages and papers get the details

The rule: the details go where money is asked for or still owed, and nowhere else.

| Type | Messages (the function today) | Papers |
| --- | --- | --- |
| Debt Tracker | `debtReminderMessage`, when the person owes the money | None |
| Shop | `debtReminderMessage`, to a customer on credit | The sale receipt (`ShopPdf.receipt`), when part of the sale is on credit |
| Committee | `memberReminderText`, to a member who has not paid a round | None |
| Bills, To-do and Subscriptions | `todoAskText`, for a thing to collect | None |
| Rent and Tenants | `rentAskText` | The rent receipt, while rent is owed |
| Fee Collection | `feeAskText` | The fee receipt, while fees are owed |
| Invoices | `invoiceAskText`, `invoiceText` | The invoice (not an estimate), the statement, and a receipt while a balance is left |
| Bookings and Rentals | `bookingAskText` | The booking paper and the receipt, while a balance is left |
| Clinic | `duesAskText` | A receipt, while fees are owed |
| Bus Fare | `busReminder`, while something is still to pay | None: a ticket is small and is shown at the door |
| Tailor | `tailorAskText`, `tailorDuesText` | The order receipt and a payment receipt, while a balance is left |
| Instalment Plans | `instalmentAskText`, `guarantorAskText` | The statement and a receipt, for what I collect |

- Not on anything of the Expense Tracker, Savings Goal, Grocery and Ration, Staff and Salary
  (the business pays there) or Group Expenses (its money goes between its members), not on a
  report, and not on a paper or message that only tells something (a next visit, a turn, a list).
- **In a message**: after the type's own text, an empty line, "How to pay:" and the lines of
  `details`. One helper adds it for every type (rule 5). The message stays free to change before
  it is sent. A code cannot go into a text; it is on the paper.
- **On a paper**: a block "How to pay" under the totals, with the lines and, beside them, the
  code at 28 mm or more, so that a phone reads it from paper and from a screen. `MoneyReceipt`,
  `InvoicePaper`, `CustomerStatement` and `BookingPaper` each get one field for it that may be
  empty; a `Sheet` gets one new `SheetPart`, drawn by `SheetPdf` and by `DrawnSheet`. On a roll
  the code takes the roll's width.
- Example: an invoice of 12,000 with 4,000 received prints "Balance 8,000" and the block. Once
  the other 8,000 is received, its receipt prints no block.
- The amount is never put into the code: the code is the person's own, drawn as it was read.
- Trap: the font of a PDF has Latin letters only (`Pdf.writes`). A paper shown through
  `openPaper` (Tailor, Instalment Plans) goes in as a picture when a word has other letters.
  Receipts, invoices, booking papers and the shop receipt do not: there the details must be in
  Latin letters, and the page says so when they are not. Phase 42 decides the rest.
- An account with no details saved prints and sends exactly what it does today.

### 45.5 "Made with Cash Flow"

- Bus tickets and the sheets of Tailor and Instalment Plans already carry the Cash Flow mark and
  name at the top (`BusPdf`, `SheetPdf`, `DrawnSheet`). Receipts, invoices, statements, booking
  papers and the shop receipt carry neither, and no message does.
- Decision 84. By its default nothing is added: a business's papers stay as they are.
- If the user says yes: one small grey line, "Made with Cash Flow", at the foot of `ReceiptPdf`,
  `InvoicePdf`, `BookingPdf` and `ShopPdf.receipt`, with a switch on the "How to pay me" page,
  kept in `pay_details`. No link, and never in a message.

### 45.6 Not built, or built only by a decision

- WhatsApp numbers outside Pakistan: `whatsappNumber` adds a country code only for Pakistan
  today. Phase 38 changes that; this phase reuses it and builds nothing for it.
- Decision 85, a pay link and a code made by the app with the amount in it, for India. By its
  default it is left out: the app prints only what the business gave it.
- Decision 86, "Tell the customer" after a sale on credit or a loan given. By its default it
  is left out. If the user says yes it is a second conversation: after saving, a button "Tell
  Ahmed" opens Send a reminder with "Hello Ahmed, 2,500 was added to your account at Ali
  Traders today. You now owe 7,300." and the lines of 45.4.

### 45.7 Privacy, Help and the store form

- Bank and wallet details are a new kind of data here. One paragraph is added to
  `lib/core/legal/privacy_policy.dart`, and `web/privacy/index.html` is written again from it
  with `dart run tool/make_privacy_html.dart` (`test/privacy_policy_test.dart` compares them):
  "The payment details you enter for an account (a text such as a bank account or wallet
  number, and the text of your own payment code) are stored on your device and, once you sign
  in, in the cloud with that account. Everyone the account is shared with can see them. They
  are printed on the papers and put into the messages you choose to send. Cash Flow does not
  check them, does not pass them to any bank or payment service, and never moves money."
- The line that Cash Flow itself sends no email and no text message stays true and stays.
- The hand-over lists for the Play Store data safety form: financial information (the
  business's own bank or wallet details) is stored, is optional, is not shared with other
  companies, and is deleted with the account. Which line of the form's list it falls under is
  to check when the phase starts: Google's help page could not be opened when this was written.
- A Help topic, "How to pay me", marked with the types of 45.4.

### 45.8 What the user does, and what a session cannot check

- A session has no bank app. The user scans their own code, prints or sends one invoice, and
  pays a small amount to themselves from the paper and from the picture on WhatsApp.
- The user runs the migration, reads the new paragraph of the policy, and fills the store form.

### 45.9 Tests

- The text of a code comes back from the table letter for letter, with a space at its end and
  with letters that are not Latin.
- The helper: with details it adds the block once; with none the message is what it is today.
- A receipt with nothing outstanding carries no details; one with 8,000 outstanding does.
- The database upgrade. A member who is not the owner cannot save the details on the device.

### Acceptance criteria

- [x] The owner types two lines and scans a code once; an invoice with a balance of 8,000 then
      prints both, and its reminder message ends with the two lines.
- [x] The code on the paper, read back by a scanner, gives the saved text letter for letter.
- [x] A receipt for an invoice paid in full, an estimate, a salary slip, a bus ticket and every
      report print no payment details.
- [x] By the default of decision 83 an editor and a viewer see the details and cannot change
      them, on the device and in the cloud.
- [x] No amount is put into a code, and nothing is sent by the app: every message still leaves
      through the person's own apps.
- [x] An account without details prints and sends what it did before. A database from before
      the phase upgrades, and a backup from before it restores.
- [x] Both privacy texts carry the new paragraph, and the hand-over lists the store form.
- [x] The Expense Tracker and every paper of an account without details are unchanged (rule 1).
