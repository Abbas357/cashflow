# Phase 25: Financial To-do

Goal: what I plan to buy, must collect or have to pay is written in one place, I am told in
time, and when it is done one tap finishes it and can record the money.

A new Personal account type. `rules.md`, "A phase that adds an account type", lists what every
such phase does. Decision 20 in `decisions.md` applies, and decision 16 for the cash book line.
Reuses people, reminders and Send a reminder (Phase 4), "Also record in a cash book" (Phase 8)
and the report shape (Phase 17); see `CHANGELOG.md`.

The type's code is `todo`. In the grid: "Things to buy, collect or pay, with a reminder".

### What it is not

- Not a Savings Goal: that is money put aside towards a target. This is a list of things to do.
- Not the Debt Tracker: who owes whom, with every amount given and taken, stays there. Collect
  here is a thing to do ("collect the rest from Ali on Friday").
- Not Bills and Subscriptions: a bill that comes every month, with its cost for the year, is
  there. Something here can repeat, but it has no yearly cost.
- Not Grocery and Ration: the month's list with quantities and prices is there.

### 25.1 A thing to do

- What it is: **Buy**, **Collect**, **Pay** or **Other**, each with its own icon and colour.
- A title. Everything else can be left out: an amount (what I think it will be), a person (to
  collect from or pay to), a day, a time, Important, and a note.
- Steps: a short list inside it, each with an optional amount and its own tick ("Eid shopping":
  clothes 10,000, shoes 5,000). When steps have amounts, their total is the amount.
- Repeat: never, every day, week, month or year. Finishing it makes the next one. Finished on
  two devices offline, the next one is still made once (a stable id).
- Adding is quick: a title, the kind, an amount, and Today, Tomorrow, Next week or a day, on one
  small form. The rest is under More.

### 25.2 Finishing it

- One tap on its circle finishes it. When it has an amount, a small form asks what it really
  was (filled in) and the day.
- With the tick "Also record in a cash book", Buy and Pay write a Cash Out line and Collect a
  Cash In line (decision 16). Off unless ticked.
- **Part of it**: money collected or paid in parts, each with its day. What is left is shown,
  and it is finished when nothing is left. It can also be finished with something left over.
- Undo opens it again and takes its cash book line away.
- What is finished stays in Done, with the day, what it cost against the plan, and in a shared
  account who finished it. Something that will not be done is dropped, not deleted, and leaves
  the totals.

### 25.3 The main screen

- Late, Today, This week, Later and Some day (no day set), each with its number and amount.
- Totals: to buy, to collect, to pay.
- **Can I afford it**: choose a cash book, and the app shows its balance today, plus what is to
  be collected, less what is to be bought and paid, up to a day I choose (the end of this month
  at first). It only reads the cash book.
- A filter by kind and by person, a search, and Done.
- **Add** and **Finish** as the main buttons, with their keys as the other types have. Finish
  works on the chosen one; on a phone, on the first that is due.
- Phone: the totals, then the list. Desktop and web: the list on the left, the chosen one with
  its steps and parts on the right.

### 25.4 Being told

- For each: at its time, or that morning when it has no time; also the day before, or a number
  of days before that I choose; or nothing at all.
- Reminders come at fixed hours today (`Reminders.times`). `DueItem` gets an optional time of
  day; every other type's reminders stay exactly as they are.
- While late: as other types do, daily for the first week and then less often.
- **Later**: put it off to this evening, tomorrow, next week or another day, in one tap.
- Tapping the reminder opens that thing to do, in its account. Today a tap only opens the app,
  so `Notifier` learns to carry an address with a reminder. The other types can use it later.
- Finishing, dropping or putting off takes the waiting reminders with it.
- In a shared account, when someone else finishes one, the app says so ("Sara finished: Buy
  school shoes, 4,500") when it next syncs. A phone where the app is closed is not told: the
  server's push is only for cash book changes, and this phase adds no server function.
- On the web a reminder shows only while the page is open, as for every type; the form says so.
- **Send a reminder** to the person of a Collect, with the amount and the day.

### 25.5 Reports

| Report | Shows |
| --- | --- |
| Coming up | Month by month: to buy, to collect, to pay, and the difference |
| Planned and real | What was finished in a period: planned, real, over or under, by kind |

### Key tables

All new, named from the code: `todo_items` (kind, title, amount, person, day, time, important,
note, repeat, remind, finished, by whom, dropped), `todo_steps` (item, title, amount, order,
done) and `todo_payments` (item, amount, day, the cash book line if any). People come from
`people`. The cash book chosen in 25.3 is a preference on the device.

### Acceptance criteria

- [x] "Eid shopping" with steps of 10,000 and 5,000 is 15,000 to buy. Finished at 16,200 with
      the tick, it writes one Cash Out of 16,200 and shows 1,200 over the plan; undo takes the
      line away and opens it again.
- [x] 20,000 to collect with 12,000 received shows 8,000 left, and it finishes when the 8,000
      comes.
- [x] With 60,000 in the cash book, 20,000 to collect and 45,000 to buy and pay by the end of
      the month, Can I afford it shows 35,000 left.
- [x] One with no day is under Some day, is never late and never reminds.
- [x] One set for 17:30 reminds at 17:30, and not again once it is finished.
- [x] The reminders of every other type come at the same times as before this phase.
- [x] One due on the 31st that repeats every month falls on the last day of a shorter month, and
      is made once when two devices finish it offline.
- [ ] Tapping a reminder on Android opens that thing to do. (Open until tried on a phone.)
- [x] The privacy policy lists what is written here and the people named in it.
- [x] Tests cover the totals, parts, steps, repeating, what is left in Can I afford it, the
      reminder times, and the database upgrade.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
