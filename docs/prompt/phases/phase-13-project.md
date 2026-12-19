# Phase 13: Project

Goal: on any day of a job, know what it has cost, what the client has paid, and whether it is
making money.

Reuses the PDF work from Phase 10 (see `CHANGELOG.md`). This is the last phase.

### 13.1 Setting one up

- One project per account: a name, the client (name and optional phone), the agreed price, a
  start date and optional end date.
- An optional budget split into headings (materials, labour, transport, other), each with a
  planned amount. Headings can be added and renamed.

### 13.2 Actions

- **Add cost**: amount, heading, date, note (the Notes field from Phase 1) and an optional
  photo of the bill.
- **Receive payment**: money from the client, against the agreed price, with date and note.
- Any entry can be edited or deleted.

### 13.3 The main screen

- Agreed price, received so far, and still to come from the client.
- Spent so far against the budget, per heading and in total, with a warning when a heading
  goes over.
- Profit so far (received less spent) and expected profit (agreed price less budget).
- **Add cost** and **Receive payment** as the main buttons.
- The history, newest first, with a filter by heading.
- Phone: the numbers first, the history under them. Desktop and web: the history on the left,
  the numbers and a bar per heading on the right.

### 13.4 Changes to the job

- The agreed price can change (extra work agreed with the client); each change is kept with
  its date and reason.

### 13.5 Finishing

- A project can be marked finished; it stays readable with its final profit and nothing more
  can be added until it is reopened.
- A summary as PDF: the client, the price, payments received, costs by heading, and profit.
- A statement for the client as PDF: the price, payments received, and the balance due.

### Key tables

All new: `projects` (client, agreed price, dates, finished), `project_headings` (name, planned
amount), `project_price_changes`, `project_costs` (heading, amount, date, note, photo),
`project_receipts` (amount, date, note).

### Acceptance criteria

- [x] Agreed 500,000, received 200,000, spent 150,000: 300,000 still to come, profit so far
      50,000.
- [x] A heading planned at 100,000 with 110,000 spent shows as over by 10,000.
- [x] Raising the agreed price changes "still to come" and expected profit, and is listed with
      its reason.
- [x] A finished project refuses new entries until reopened.
- [x] The client statement shows the price, each payment and the balance due.
- [x] Tests cover the totals, per-heading budget and profit.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
- [x] This is the last phase: the hand-over says the roadmap is complete.
