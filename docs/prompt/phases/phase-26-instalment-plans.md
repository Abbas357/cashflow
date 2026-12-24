# Phase 26: Instalment Plans

Goal: someone who sells on instalments (qist), or is paying for something by instalments, sees
every plan with what is paid and what is left, and nobody forgets a due day.

A new Business account type. `rules.md`, "A phase that adds an account type", lists what every
such phase does. Decisions 22, 24 and 29 in `decisions.md` apply, and decision 16 for the cash
book line. Reuses people, reminders, Send a reminder and `showSendReminders` (Phases 4 and 11),
`PayMethod` (Phase 5), the receipt and the month grid (Phase 10) and the report shape (Phase
17); see `CHANGELOG.md`. The identity card field and sending a paper as a picture are built
once: take them from Phase 23 or 24 when one is Done, else build them here as Phase 23's file
says (23.5 and 23.6 only).

The type's code is `instalments`. In the grid: "Goods or money on instalments, with who is due
and who is late".

### What it is not

- Not the Debt Tracker: a loan between people, paid back when it can be, stays there. Here there
  is a price, a number of instalments and a day for each.
- Not Bills and Subscriptions: a bill repeats with no end. A plan has a total and is finished
  when it is paid.
- Not Rent or Fee Collection: those run until someone leaves.
- Not a Shop: no stock is kept. A shop that sells on instalments keeps this account beside it.

### 26.1 A plan

- **I collect** (I sold something) or **I pay** (I bought something: a phone, a motorbike, a
  plot). One account can hold both, and their totals are never mixed.
- The other person: a name, and if wished a mobile number, an identity card number, an email and
  an address.
- Up to two guarantors, each with the same fields, all optional.
- What it is for, with an optional serial number (an IMEI, an engine or a chassis number).
- The cash price (optional), the instalment price, and the advance paid now.
- The number of instalments or the amount of one: typing either works out the other. Every
  month at first, or every week or two weeks, from a first due day.
- Each instalment is a whole amount, rounded up, and the last one takes the rest.
- The whole list of due days and amounts is shown before saving. Any line can be changed, as
  long as they add up to the price.
- No interest is worked out and no percent is asked for: the price is what the person types. With
  a cash price, the difference is shown as the profit of the plan.

### 26.2 Receiving and paying

- **Receive** (or **Pay**): the amount (filled in with what is due), the day, `PayMethod` and a
  note. It pays the oldest instalment first; it can be a part, or several at once, and never
  more than what is left.
- A payment is its own row and names no instalment, so two devices that each take one while
  offline both count.
- **Finish early**: pay all that is left, less a discount if one is agreed.
- **Late charge**: typed by hand when one is agreed. It is never added by itself.
- **Move the days**: the instalments still open can be moved to later days or spread over more
  of them. What was agreed before stays readable in the plan's history.
- **Stop the plan**: the goods came back, or it will not be paid. What was received stays, what
  was given back is typed, and what is left leaves the totals.
- With the tick "Also record in a cash book" a payment also writes a Cash In or a Cash Out line
  there (decision 16).
- A plan is Running, Late (how many instalments, how much, how many days), Finished or Stopped.

### 26.3 Reminders

- To me, for what I collect: on each due day, one reminder for all of it ("7 instalments due
  today, 28,000"), and while any is late, how many and how much. One for each customer would run
  past what a phone can hold (`Reminders.most`).
- To me, for what I pay: for each plan, one, three or seven days before (chosen, one at first),
  on the day, and while it is late.
- **Send a reminder** to a customer, with the amount, the day and what is left. **Remind all**
  takes everyone due today, or everyone late, one after another, as Fee Collection does.
- When a customer is late, the same can go to a guarantor.
- Cash Flow sends no message by itself (decision 4): each goes from the person's own WhatsApp or
  messages with a tap.

### 26.4 The main screen

- This month: due, received, late, and all that is still to come. When there are plans I pay,
  the same numbers for them, apart.
- The plans, late first, then by next due day, each with a bar (paid out of the price), the next
  day and its amount. A filter (All, Due today, This week, Late, Finished, I collect, I pay) and
  a search by name, phone, thing or serial number.
- **Receive payment** and **New plan** as the main buttons, with their keys as the other types
  have.
- A plan's page: the grid of instalments (paid, part paid, late, to come), its payments, the
  guarantors, the history, and the papers.
- A person's page: all their plans together.
- Phone: this month, then the plans. Desktop and web: the plans on the left, the chosen one on
  the right.

### 26.5 The papers

- **The agreement**: both people and the guarantors with their identity card numbers in full
  (decision 29), what it is for with its serial number, the price, the advance, every due day
  with its amount, and lines to sign on.
- **A receipt** for each payment, with the Cash Flow logo and name at its head: the amount,
  which instalments it paid, what is left, and the next due day. No identity card number is on
  it.
- **A statement** of the plan: every due day and every payment.
- Each can be sent as a picture or a PDF, printed (a receipt on A5 or an 80 mm roll, the others
  on A4) or saved.

### 26.6 Reports

| Report | Shows |
| --- | --- |
| Collection | Month by month: due, received, late |
| Late | Who is late, how many instalments, how much, since when, with their phone and guarantor |
| Coming months | Each month ahead: how much is due, to me and from me |
| Plans | Each plan: price, received, left, its profit where a cash price is known, and its state |

### Key tables

All new, named from the code: `instalment_settings` (the shop, for the papers: name, address,
phone, footer), `instalment_plans` (person, collect or pay, what, serial number, cash price,
price, advance, how often, remind days, note, stopped, finished), `instalment_people` (plan,
person, buyer or guarantor, identity card number, address), `instalment_dues` (plan, day, amount,
and the change that replaced it if any), `instalment_changes` (plan, day, what was changed) and
`instalment_payments` (plan, amount, day, method, payment, advance, discount, late charge or
given back, note, the cash book line if any). People come from `people`, which is not changed.

### Acceptance criteria

- [x] A price of 60,000 with an advance of 12,000 over 12 months gives 12 instalments of 4,000.
- [x] 50,000 over 12 months gives 11 instalments of 4,167 and a last one of 4,163.
- [x] A plan due on the 31st falls on the last day of a shorter month, and is on the 31st again
      after it.
- [x] With 4,000 due each month, a payment of 10,000 pays two instalments and leaves 2,000 on
      the third.
- [x] Two instalments of 4,000 past their day show Late, 2 instalments, 8,000, and I am
      reminded.
- [x] A cash price of 50,000 and an instalment price of 60,000 show a profit of 10,000.
- [x] With 20,000 left, finishing early with a discount of 1,500 takes 18,500 and the plan is
      Finished.
- [x] Moving the days of a plan leaves its payments as they were, and the days agreed before can
      still be read.
- [x] Two payments taken offline on two devices both count after the sync.
- [x] What I collect and what I pay are never in one total.
- [x] No receipt, statement, message or QR code has an identity card number.
- [x] A plan can be saved with a name, a price and a number of instalments alone.
- [x] The privacy policy lists the people in a plan, their guarantors, addresses and identity
      card numbers.
- [x] Tests cover the instalments worked out, month ends, payments oldest first, late, finishing
      early, moving the days and stopping, and the database upgrade.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
