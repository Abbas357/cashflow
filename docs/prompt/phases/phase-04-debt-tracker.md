# Phase 4: Debt Tracker

Goal: know who owes what and when it is due, be reminded without opening the app, and let the
other person know too.

Decisions 3, 4 and 5 in `decisions.md` apply. Read the "earlier attempt"
section of `CHANGELOG.md`: screens and logic from it can be reused once moved onto the new
tables.

This phase also builds three things later phases reuse: **people**, **reminders** and
**Send a reminder**.

### 4.1 Give (I lend money)

- Who: type a name, pick someone already in the account, or pick from the phone's contacts.
- Email (optional) and phone (optional). The email is what lets a Cash Flow user be told by
  push (4.6), and what the email choice of Send a reminder is addressed to.
- Amount, with the calculator the entry form has.
- The date the money is due back, with shortcuts for 1 week, 2 weeks and 1 month.
- Optional note (the Notes field from Phase 1). Press **Give**.

### 4.2 Take (I borrow money)

- The same form. The due date is the day I must return it.

### 4.3 Settle (money comes back, either way)

- Pick the person; the amount starts at what is still owed and can be lowered for a part
  payment. The form says what will still be owed after it.
- Money returned pays off the oldest debt first, so each debt keeps its own due date.

### 4.4 The people list (the account's main screen)

- One row per person: name, what they owe me ("You will get", green) or what I owe them
  ("You will give", red), and a status: Due in N days, Due today, Overdue by N days, Settled.
- Most urgent first. Filters: All, Overdue, Due soon, Owing, Settled. Search by name.
- At the bottom: **Give**, **Take** and **Settle** as big buttons, then the totals
  You will get, You will give, and Net.
- Opening a person shows their balance, due date, full history, and Give, Take, Settle and
  Send a reminder. Any entry can be edited or deleted; the person can be edited or removed.
- Phone: the list, and a person opens on a page of their own. Desktop and web: the list on the
  left and the chosen person beside it.

### 4.5 Reminders to me

- The day before the due date; three times on the due day (morning, midday, evening); every
  day for the first week overdue, then less often, until the debt is settled.
- On Android they are set on the phone ahead of time, so they arrive with the app closed and
  offline. On the web they show while the app is open, once a day for each debt.
- Settling a debt or changing its date updates its reminders.
- A switch in Settings turns them off.
- Build the reminder system so any account type can hand it "this is due on that day, say
  this": phases 6, 7, 8, 10 and 11 reuse it.

### 4.6 Telling the other person

- **Send a reminder** always works with no setup: it opens WhatsApp, text message or the
  phone's own email app with the message already written, or copies it. This is the only way
  an email goes out: no email is sent by a server (decision 4).
- If an email was entered and it belongs to a Cash Flow user, they get a push notification
  when the debt is recorded (how much, and when it is due), and again the day before, on the
  day, and a few times while it is overdue. Each is sent once.
- The debt does not appear inside their own app (decision 5).
- A new Edge Function sends these pushes, with the Firebase setup the app already has; a limit
  per person per day stops it being used to pester someone. A switch in Settings turns telling
  the other person off.

### 4.7 Privacy

- This is the first phase that stores other people's names, phone numbers and emails, and that
  sends them messages. Update the privacy policy and help pages (rule 8).

### Key tables

All new: `people` (account, name, phone, email; shared by later types), `debt_entries` (person,
give, take or settle, amount, date, due date, note), and in the cloud only `debt_notices` (what
the other person has already been told). Nothing is written to `entries`.

### Acceptance criteria

- [x] Give 5,000 due in a week, settle 2,000: the person shows 3,000 to get, due on the same
      date, and the history shows what is left on that debt.
- [x] Two gives with different due dates, then a settle that covers the first: the status
      follows the second date.
- [x] A take, then a settle, moves money the other way and clears "You will give".
- [x] An overdue debt shows "Overdue by N days" and sorts to the top.
- [x] On Android, a debt due tomorrow has reminders waiting on the phone; settling it removes
      them. (Say plainly if this could not be tried on a real phone.) Built and tested in code
      (`Reminders.plan`, `Notifier.schedule`, the test in `test/debt_tracker_test.dart`), but
      **not tried on a real phone**: the cloud session has none.
- [x] With the Edge Function not deployed, nothing fails and Send a reminder still works.
- [x] No email is sent by a server anywhere in this phase.
- [x] A view-only member sees everything and can change nothing.
- [x] Tests cover balances, part payments, oldest-first settling, status and reminder times.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
