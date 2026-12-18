# Phase 12: Staff and Salary

Goal: on pay day, what each employee is owed is already worked out, advances included, and a
salary slip is one tap away.

Reuses people from Phase 4 and the PDF receipt from Phase 10 (see `CHANGELOG.md`).

### 12.1 Setting one up

- Employees: name, phone, role, monthly salary and joining date.
- Daily-wage staff: a daily rate in place of a monthly salary, paid for days worked.

### 12.2 During the month

- **Give advance**: money given before pay day, taken off this month's pay. A large advance
  can be spread over several months, a fixed amount each.
- Deductions and bonuses, each with a reason.
- Days absent, when pay is cut for them; for daily-wage staff, days worked.

### 12.3 Pay day

- For each employee: salary, less advances and deductions, plus bonuses, equals what is
  payable.
- **Pay salary** records the payment; a part payment leaves the rest payable and carries to the
  next month.
- Pay everyone at once, or one by one.
- A salary slip as PDF, to print or send.

### 12.4 The main screen

- This month: total payable, paid so far, and advances outstanding.
- Every employee with Paid, Part paid or Not paid for the month, and what they are owed.
- **Pay salary** and **Give advance** as the main buttons.
- Each employee's history, month by month.
- Phone: the list. Desktop and web: employees on the left, the chosen employee's month and
  history beside it.

### 12.5 Over time

- A salary can be raised from a chosen month; earlier months keep the old amount.
- An employee leaving keeps their history; what is still owed either way is shown.

### 12.6 Cash book

- An option to also record each salary payment and advance as Cash Out in an Expense Tracker
  or Shop account of my choice. That adds ordinary rows to `entries`; undoing removes them.

### Key tables

All new: `staff_members` (person, role, salary or daily rate, joined, left), `staff_changes`
(member, new salary, from which month), `staff_adjustments` (member, month, advance, deduction,
bonus or absence, amount or days, reason), `staff_payments` (member, month, amount, date).
People come from the `people` table of Phase 4.

### Acceptance criteria

- [ ] Salary 30,000 with an advance of 5,000 and a bonus of 2,000 shows 27,000 payable.
- [ ] An advance of 12,000 spread over 3 months takes 4,000 off each of the next three.
- [ ] Paying 20,000 of 27,000 leaves 7,000 payable, carried into next month.
- [ ] An employee who joined mid-month is paid for the days from joining.
- [ ] A raise from next month leaves this month at the old salary.
- [ ] The salary slip shows salary, each addition and deduction, and the net paid.
- [ ] Tests cover payable amounts, spread advances, carried balances and mid-month joining.
- [ ] Existing accounts and the Expense Tracker are unchanged (rule 1).
