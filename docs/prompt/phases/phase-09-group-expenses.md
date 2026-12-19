# Phase 9: Group Expenses

Goal: after a trip or a month in a shared flat, everyone knows who owes whom, in as few
payments as possible.

Reuses people and Send a reminder from Phase 4 (see `CHANGELOG.md`).

### 9.1 Setting one up

- A name (a trip, a flat, a dinner) and the people in it, typed or picked from contacts. "Me"
  is always one of them.
- People can be added later; someone with expenses cannot be removed, only marked as left.

### 9.2 Add expense

- What it was, the amount, the date, who paid, and who it is split between.
- Split equally by default; or by exact amounts, by shares, or by percentage. The form shows
  each person's part and refuses a split that does not add up.
- More than one person can have paid for one expense.
- Optional note and photo of the bill.

### 9.3 The main screen

- Total spent, and for each person what they paid against their share, and so what they are
  owed or owe.
- Who owes whom, reduced to the fewest payments that settle everything.
- **Add expense** and **Settle up** as the main buttons. Settle up records a payment from one
  person to another, starting from the amount suggested.
- The list of expenses, newest first, each editable.
- Phone: balances first, expenses under them. Desktop and web: expenses on the left, balances
  and suggested payments on the right.

### 9.4 Sharing and summary

- Shared with the others in the group as editors, everyone sees the same balances and can add
  expenses; each sees it from their own side ("you owe", "you are owed").
- **Send a summary** through WhatsApp or text message, for people not on the app: totals, each
  person's balance and the suggested payments.

### Key tables

All new: `group_expenses` (what, amount, date), `group_expense_payers` (expense, person,
amount), `group_expense_shares` (expense, person, amount), `group_settlements` (from, to,
amount, date). People come from the `people` table of Phase 4.

### Acceptance criteria

- [x] Three people, one pays 3,000 split equally: the other two each owe the payer 1,000.
- [x] A split by percentage or shares that does not add up cannot be saved.
- [x] An amount that does not divide evenly loses no money to rounding: the parts add up to the
      total exactly.
- [x] Suggested payments settle everyone to zero and are never more than people minus one.
- [x] Recording the suggested payments leaves every balance at zero.
- [x] Tests cover every split type, rounding, balances and the suggested payments.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
