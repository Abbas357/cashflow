# Phase 19: Invoices

Goal: a small business bills its customers, sees who has paid and who is late, and sends an
invoice that looks proper.

A new Business account type. `rules.md`, "A phase that adds an account type", lists what every
such phase does. Decisions 15, 16 and 17 in `decisions.md` apply. Reuses people, reminders and
Send a reminder (Phase 4), the PDF receipt (Phase 10) and the report shape (Phase 17); see
`CHANGELOG.md`.

The type's code is `invoices`. In the grid: "Bills for work or goods, with payments and who is
late".

### What it is not

- Not a Shop: no stock, no barcodes, no till. Selling over a counter stays in Shop, whose
  customers on credit it already keeps.
- Not Fee Collection: a fee that repeats every month belongs there. An invoice is made once.
- Not a Project: a project is one job with its costs. Invoices bill many customers and keep no
  costs.

### 19.1 Setting one up

- The business, for the top of every invoice: name, address, phone, an optional tax number, and
  a footer (bank details or terms).
- How invoices are numbered: an optional prefix and the next number.
- Defaults for a new invoice: days until it is due, and a tax percent (none unless set).
- Customers are people: name, phone, email, picked from contacts or typed.
- Saved items (a name and a unit price), offered while a line is typed.

### 19.2 An invoice

- The customer, the date, the due date, and lines: what, quantity, unit price.
- A discount, as an amount or a percent, and a tax percent. Tax is worked out on the amount
  after the discount.
- A note the customer reads.
- It starts as an **estimate**: no number, printed as "Estimate", free to change. **Issue**
  gives it the next number and makes it an invoice.
- An issued invoice can be changed while nothing has been paid on it. It can be cancelled: it
  keeps its number, leaves every total, and its number is never used again.
- Its state: Estimate, Unpaid, Part paid, Paid, Overdue by N days, Cancelled.
- Two devices that each issue an invoice while offline can give the same number. After the
  sync the later one is marked "Same number as another invoice", with one tap to give it the
  next number. Nothing is renumbered without that tap.

### 19.3 Receiving money

- **Receive payment** on an invoice: the amount (filled in with the balance), the date, how it
  was paid (Shop's `PayMethod`) and a note. A part payment leaves the rest outstanding.
- Receive payment from a customer with several unpaid invoices pays the oldest first.
- A payment is never more than what the customer owes.
- A receipt as PDF for each payment, to print or send.
- With the tick "Also record in a cash book" a payment also writes a Cash In line there
  (decision 16).

### 19.4 The main screen

- Totals: invoiced this month, received this month, outstanding, overdue.
- The invoices, newest first, with a filter (All, Unpaid, Overdue, Paid, Estimates) and a
  search by customer or number.
- **New invoice** and **Receive payment** as the main buttons.
- A customer's page: what they owe, their invoices and payments, and a statement as PDF.
- Phone: the totals, then the list. Desktop and web: the list on the left, the chosen invoice
  with its payments on the right.

### 19.5 The invoice on paper

- A PDF: the business at the top, "Bill to", the number and both dates, the lines, subtotal,
  discount, tax, total, paid so far, balance due, the note and the footer.
- Print, save, or send: the PDF through the share sheet, or a short text of it through
  WhatsApp.

### 19.6 Reminders

- To me when an invoice passes its due date.
- **Send a reminder** to the customer, with the number, the balance and the due date.

### 19.7 Reports

| Report | Shows |
| --- | --- |
| Sales | Month by month: invoiced, received, still owed |
| Outstanding | Unpaid invoices by age: not yet due, 1 to 30 days late, 31 to 60, 61 to 90, more |
| By customer | Each customer's invoiced, paid and owed |
| Tax | Tax charged, month by month; shown only when a tax percent has been used |

### Key tables

All new, named from the code: `invoice_settings` (the business, prefix, next number, defaults), `invoice_items`
(name, unit price), `invoices` (person, number, date, due date, discount, tax percent, note,
issued, cancelled), `invoice_lines` (what, quantity, unit price), `invoice_payments` (invoice,
amount, date, method, note, the cash book line if any). People come from `people`.

### Acceptance criteria

- [x] Lines of 2 at 1,500 and 1 at 2,000, a 10% discount and 5% tax give a subtotal of 5,000, a
      discount of 500, tax of 225 and a total of 4,725.
- [x] A payment of 2,000 on it leaves 2,725 and shows Part paid; the rest paid shows Paid.
- [x] An invoice past its due date shows Overdue by N days and I am reminded.
- [x] A customer owing 4,725 on an older invoice and 3,000 on a newer one pays 6,000: the older
      is paid, the newer has 1,725 left.
- [x] An estimate has no number and is in no total; issuing it gives it the next number.
- [x] A cancelled invoice keeps its number, is in no total, and the next invoice takes the next
      number.
- [x] Two invoices issued offline on two devices with the same number are both kept after the
      sync, the later one is marked, and one tap gives it the next number.
- [x] The invoice PDF shows the business, the customer, the lines, discount, tax, total, paid
      and balance due.
- [x] The Outstanding report puts each unpaid invoice in the right age group.
- [x] Tests cover the totals, discount and tax, part payments, oldest first, the states and the
      age groups, and the database upgrade.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
