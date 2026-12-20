# Phase 21: Bookings and Rentals

Goal: someone who rents out a hall, tents, a generator or a car sees what is booked on which
day, takes an advance, and collects the balance.

A new Business account type. `rules.md`, "A phase that adds an account type", lists what every
such phase does. Decisions 15 and 16 in `decisions.md` apply. Reuses people, reminders and
Send a reminder (Phase 4), the PDF receipt (Phase 10) and the report shape (Phase 17); see
`CHANGELOG.md`.

The type's code is `bookings`. In the grid: "Short hires by date: a hall, tents, a car".

### What it is not

- Not Rent and Tenants: that is a tenant who stays and pays every month. This is a hire with a
  start and an end, charged by the day, the hour or the booking. The two descriptions in the
  grid and the two Help topics say which is which.
- Not a Project: a booking has no costs or budget of its own.

### 21.1 What is rented out

- Each thing: a name, how it is charged (per day, per hour, or a fixed price per booking), its
  rate, how many there are (1 hall, 200 chairs), and an optional security deposit.

### 21.2 A booking

- The customer (a person), from and to (dates, with times when charged per hour), the place of
  the event, and a note.
- The things booked, each with a quantity and a rate (filled in, can be changed for this
  booking).
- Extra charges (delivery, decoration) and a discount.
- The app never books more of a thing than is free on those dates: it refuses, and says how
  many are free.
- Two devices that each take the last ones while offline cannot be refused. After the sync
  both bookings stay and both are marked "Overbooked by N", until one is changed or cancelled.
- Its state: Booked, Out (handed over), Returned, Cancelled.

### 21.3 Money

- **Receive payment**: the advance when booking, more later, the balance at the end. A receipt
  as PDF each time.
- A security deposit is held apart from income. On return it goes back, less any charge for
  damage or missing things.
- Returned late: the extra days or hours are charged at the booking's rate.
- Cancelled: the dates are free again, and the advance is given back or kept, in whole or in
  part. What is kept stays as income.
- With the tick "Also record in a cash book" a payment also writes a Cash In line there
  (decision 16).

### 21.4 The main screen

- Today: going out, coming back, and balances to collect.
- A month calendar with booked days marked; a day shows its bookings.
- Totals: this month's bookings, received, still to collect, deposits held.
- **New booking** and **Receive payment** as the main buttons.
- Phone: today, then what is coming, with the calendar one tap away. Desktop and web: the
  calendar on the left, the chosen day's bookings and the chosen booking on the right.

### 21.5 Papers

- A booking slip as PDF: the customer, dates, place, each thing with its quantity and rate,
  charges, total, paid so far and balance.
- A final bill after the return, with late and damage charges and the deposit given back.
- Print, save or send.

### 21.6 Reminders

- To me: the day before a booking starts, on the day something is due back and not returned,
  and while a balance is unpaid after the return.
- **Send a reminder** to the customer.

### 21.7 Reports

| Report | Shows |
| --- | --- |
| Bookings | Month by month: how many, their value, received, still to collect |
| Use | Each thing: days booked and what it earned, for a month or a year |
| Dues | Customers who owe, how much, since when |
| Deposits | Deposits held now, and those returned or kept in a period |

### Key tables

All new, named from the code and not from "rent", which Rent and Tenants has: `booking_items`
(name, how charged, rate, quantity, deposit), `bookings` (person, from,
to, place, discount, note, handed over, returned, cancelled), `booking_lines` (item, quantity,
rate, how charged), `booking_charges` (what, amount, kind: extra, late, damage),
`booking_payments` (booking, amount, date, how it was paid, kind: payment, deposit, deposit
back, refund, and the cash book line if any). People come from `people`.

### Acceptance criteria

- [x] A hall at 50,000 per booking and 100 chairs at 20 a day for 2 days total 54,000; an
      advance of 20,000 leaves 34,000 to collect.
- [x] With 200 chairs, 150 booked for the 5th and 6th, a booking of 100 for the 6th is refused
      and 50 are offered.
- [x] Two bookings made offline on two devices for the same last 50 chairs both stay after the
      sync and both show as overbooked by 50.
- [x] The chairs returned a day late add 2,000.
- [x] A deposit of 10,000 with 1,500 for damage gives 8,500 back, and the 10,000 was never
      counted as income.
- [x] A booking cancelled with 5,000 kept shows 5,000 as income and frees its dates.
- [x] The booking slip shows the dates, things, total, paid and balance.
- [x] I am reminded the day before a booking and when something is not back on its day.
- [x] Tests cover the totals for each way of charging, what is free on a date, late charges,
      the deposit and a cancellation, and the database upgrade.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
