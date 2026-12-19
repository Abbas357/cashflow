# Phase 10: Rent and Tenants

Goal: a landlord sees at a glance which rents are in for the month and which are late, and can
give a receipt on the spot.

Reuses people, reminders and Send a reminder from Phase 4 (see `CHANGELOG.md`).

This phase builds two things Phase 11 reuses: the **monthly dues system** (what is due each
month, part payments, arrears, the month-by-month grid) and the **PDF receipt**. Build them so
they are not tied to rent.

### 10.1 Setting one up

- Units (a house, a flat, a shop), each with a name and optional address.
- Each unit has a tenant: name, phone, monthly rent, the day rent is due, the advance or
  security held, and the start date.
- A unit can be empty.

### 10.2 The main screen

- This month for every unit: Paid, Part paid, Not paid, Overdue by N days.
- Totals: expected this month, collected, outstanding, and arrears from earlier months.
- **Collect rent** and **Add tenant** as the main buttons.
- Phone: the list of units. Desktop and web: units on the left, the chosen tenant's
  month-by-month grid and history beside it.

### 10.3 Collect rent

- Amount (already filled in with what is due) and date; a part payment leaves the rest
  outstanding, and a payment covers the oldest unpaid month first.
- A receipt as PDF, to print or send to the tenant.

### 10.4 Over time

- A month-by-month grid per tenant, so missed months stand out.
- Rent can be raised from a chosen month; earlier months keep the old amount.
- A tenant leaving closes their record and keeps the history; the advance is shown as returned
  or kept. The unit can take a new tenant.
- Costs on a unit (repairs, tax) can be recorded, to see what it really earns over a year.

### 10.5 Reminders

- To me before the due day and while rent is overdue.
- **Send a reminder** to the tenant through WhatsApp or text message.

### Key tables

All new: `rent_units`, `rent_tenancies` (unit, person, rent, due day, advance, start, end),
`rent_changes` (tenancy, new amount, from which month), `rent_payments` (tenancy, amount, date),
`rent_costs` (unit, what, amount, date). People come from the `people` table of Phase 4.

### Acceptance criteria

- [x] A tenant who started 3 months ago and paid twice shows one month of arrears.
- [x] A payment larger than one month covers the oldest unpaid month first, then the next.
- [x] A rent raised from next month leaves this month and earlier at the old amount.
- [x] A tenant who leaves stops owing from the month after; their history stays.
- [x] The receipt PDF shows the tenant, unit, month, amount and what is still outstanding.
- [x] Rent unpaid after the due day shows Overdue by N days and I am reminded.
- [x] Tests cover dues by month, part payments, arrears, rent changes and a tenant leaving.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
