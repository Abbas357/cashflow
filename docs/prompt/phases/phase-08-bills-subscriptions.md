# Phase 8: Bills and Subscriptions

Goal: no bill is forgotten, and it is clear what all the repeating payments cost.

Reuses reminders from Phase 4 (see `CHANGELOG.md`).

### 8.1 A bill

- Name, amount (fixed, or "varies" for bills like electricity), how often it repeats (weekly,
  monthly, every N months, yearly, or once), the due day, and how many days before to remind.
- An optional category and note.

### 8.2 The main screen

- Bills sorted by due date, each with a status: Due in N days, Due today, Overdue by N days,
  Paid.
- Totals: due this month, paid this month, overdue.
- What all bills cost per month and per year.
- **Add bill** and **Mark paid** as the main buttons.
- Phone: the list. Desktop and web: the list with the chosen bill's history beside it, and a
  month view showing which days bills fall on.

### 8.3 Mark paid

- Amount (already filled in for fixed bills) and date. The next due date moves forward on its
  own.
- A bill can be marked paid early, or skipped for one period.
- An option to also record the payment as Cash Out in an Expense Tracker account of my choice.
  That adds an ordinary row to `entries`; undoing the payment removes it.

### 8.4 Managing bills

- Edit, pause and end a bill. Ending keeps its history.
- Opening a bill shows every payment and how the amount changed over time.
- Changing a bill's amount or day applies from the next period; past payments keep theirs.

### 8.5 Reminders

- The chosen number of days before, on the due day, and while it is overdue: the reminder
  system from Phase 4.

### Key tables

All new: `bills` (name, amount, repeat rule, due day, remind days, paused, ended),
`bill_payments` (bill, period, amount, date, the cash book entry it made, if any).

### Acceptance criteria

- [ ] A monthly bill due on the 5th, marked paid, shows its next due date on the 5th of the
      next month.
- [ ] A bill due on the 31st falls on the last day of shorter months.
- [ ] A yearly bill and an "every 3 months" bill roll forward correctly.
- [ ] An unpaid bill after its due day shows Overdue by N days and I am reminded.
- [ ] "Also record as Cash Out" adds one entry to the chosen account; undoing removes it.
- [ ] Monthly and yearly cost totals count each bill by how often it repeats.
- [ ] Tests cover next due dates for every repeat rule, month ends and leap years.
- [ ] Existing accounts and the Expense Tracker are unchanged (rule 1).
