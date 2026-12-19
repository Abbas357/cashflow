# Phase 6: Savings Goal

Goal: see how far a saving has come, how far it has to go, and what to put aside each month to
get there in time.

Reuses reminders from Phase 4 (see `CHANGELOG.md`).

### 6.1 Goals

- An account holds one or more goals. Each has a name, a target amount, an optional target
  date, and an optional icon or colour (a phone, Hajj, a wedding, an emergency fund).
- Add, edit, and remove a goal. A goal can be marked finished and stays readable.

### 6.2 Actions

- **Add**: money put towards a goal, with date and optional note.
- **Withdraw**: money taken back out, with date and optional note.
- Any entry can be edited or deleted.

### 6.3 The main screen

- One card per goal with a progress bar: saved so far, the target, the percentage, how much is
  left, and how many days are left.
- "Save N a month to reach it by the date", worked out from what is left and the time left;
  with no date, the average saved per month so far and when the goal would be reached at that
  pace.
- A status: On track, Behind, Reached.
- Total saved across all goals at the bottom, with **Add** and **Withdraw** as big buttons.
- Opening a goal shows its history and a small chart of the balance over time.
- Phone: the cards in a list. Desktop and web: cards in a grid, with the chosen goal beside it.

### 6.4 Reminders

- An optional regular reminder to add money: weekly or monthly, on a chosen day.
- A notice at 25%, 50%, 75%, and when the goal is reached.

### 6.5 Sharing

- A shared goal (a family saving together) shows who added what.

### Key tables

All new: `savings_goals`, `savings_entries` (goal, add or withdraw, amount, date, note, who).

### Acceptance criteria

- [x] A goal of 100,000 with 25,000 added shows 25%, 75,000 left.
- [x] With 5 months to the date and 75,000 left, it says to save 15,000 a month.
- [x] A withdrawal lowers the saved amount and the percentage.
- [x] Reaching the target shows Reached; adding more shows over 100% without breaking the bar.
- [x] A goal behind its pace shows Behind.
- [x] Tests cover progress, the monthly amount, and the status.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
