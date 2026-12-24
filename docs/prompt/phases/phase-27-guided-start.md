# Phase 27: Guided start

Goal: someone who has just made an account is led by the hand to their first entry, and help is
one tap away on every screen.

Not a new account type: it covers every type there is. Decision 30 in `decisions.md` applies. No
table, no change to the local database version, no migration and no package. Reuses the Help page
and its topics (Phase 17), `EmptyState`, and `AccountActions`; see `CHANGELOG.md`.

Already done on 2026-12-24, when the user asked for this phase: the **?** button beside the bell
on every account's main screen, which opens Help with the open type's own topics first; the
account's name in the bar cut to 7 letters or fewer on a phone, without its type; and the search
box that takes the focus.

### 27.1 The empty screen

- The main screen of an account with nothing in it has its button to start, as today ("Add a
  tenant", "Set up the clinic"). Under it comes a second, quieter button, **How to use it**. It
  opens Help, where the open type's topics are first.
- A cash book's empty screen has no button today, only a line of text: it gets the second one,
  and its text still points at Cash In and Cash Out.
- Someone who can only view the account sees the second button alone.
- Written once in `EmptyState` (such as `help: true`), used by the main screen of every type. An
  empty search, filter or side pane does not get it.

### 27.2 The walkthrough

- It starts by itself when a new account opens for the first time (decision 30 says which). The
  person does not have to find it.
- The page goes dark but for one thing: the real button to press now. A box says in one or two
  short sentences what will happen when it is pressed, and an arrow runs from the box to the
  button.
- **It is a guided first entry, not a slide show.** Pressing the bright button does what it
  always does: the real form opens, and the walkthrough goes on inside it, field by field, up to
  Save. What is typed is the person's own and is saved as usual. It writes nothing by itself and
  puts no example in the account.
- The last step is back on the main screen, at what was just saved: "This is your first tenant.
  Tap to see the rent month by month." Then one step for the button that is used every day
  after, and the last one points at **?**: "Help is always here."
- Each box shows where one is ("2 of 5"), **Next** where nothing has to be pressed, **Back**, and
  **Skip**.
- It cannot be closed by a tap on the dark part, so it is not lost by mistake. **Skip** is always
  in sight and ends it at once, with one line: "You can start it again from Help."
- A field that can be left out is not a step. A step that waits for a field says what to type
  and lets the person type; it goes on when they press Next or leave the field filled.
- Closing the form without saving brings the walkthrough back to the button that opens it.
- Three to six steps for a type, and never more than eight.

### 27.3 The steps

| Type | The first thing done | Then shown |
| --- | --- | --- |
| Expense Tracker | Cash In: amount, note, Save | The entry, the balance, Cash Out |
| Debt Tracker | I gave money: person, amount, Save | What they owe, Settle |
| Savings Goal | Add a goal: name, target, Save | Its progress, Add |
| Committee | Set up: amount, members, Save | The round, Collect |
| Bills and Subscriptions | Add a bill: name, amount, due day, Save | When it is due, Mark paid |
| Group Expenses | Set up: the people, Save | Add expense, who owes whom |
| Shop | Add a product: name, price, Save | Tap it to sell, Charge |
| Rent and Tenants | Add a tenant: unit, name, rent, Save | The month, Collect rent |
| Fee Collection | Add a member: name, group, fee, Save | The month, Collect fee |
| Staff and Salary | Add an employee: name, salary, Save | The month, Pay salary |
| Project | Set up: client, price, Save | Add cost, Receive payment |
| Invoices | Make an invoice: customer, a line, Save | Issue, Receive payment |
| Grocery and Ration | Set up the list, start the month | Buy, what is left of the budget |
| Bookings and Rentals | Add a thing: name, rate, Save | New booking, the calendar |
| Clinic | Set up: a doctor, a service, Save | New visit, the tokens |

- A type of phases 23 to 26 that is Done by then gets its steps here too. One built later brings
  its own: this phase adds a line for it to "A phase that adds an account type" in `rules.md`,
  with the empty screen's second button.
- The words are plain and short, and say what the button does and why it helps, not its name
  again. Read them all aloud once.

### 27.4 When it starts, and when not

- After the welcome popup on the first run, never under it, and never together with a question
  for permission.
- Not for an account that was there before this phase, nor for one that came by sync, by a backup
  or by an invitation. Those can start it from Help.
- Not for someone who can only view the account.
- What was seen is a preference on the device (`SettingsController`), saved when it ends or is
  skipped. If the page is refreshed or the app is closed on the way, it starts again from the
  first step while the account is still empty, and not once something is in it.
- **Show me around**, first on the Help page, starts it for the open account at any time, also
  in one that is full. With no account that can be written to, it is not shown.

### 27.5 How it behaves

- Drawn by the app over the page. A step names its button by a key, so a button that moves, a
  turned phone, a resized window or the keyboard coming up moves the bright place and the arrow
  with it. The page scrolls to a button that is out of sight.
- A step whose button is not on the screen (another layout, a part not loaded yet) waits a moment
  and is then passed over. The walkthrough never leaves anyone in the dark with nothing to press.
- The box never covers its button, on a phone 360 px wide, with the keyboard up and with large
  text.
- Phone and desktop have the same steps. On a computer the box names the key too ("or press
  Ctrl+I").
- Back on a phone leaves a form as always; on the main screen it is Skip. Esc is Skip, Enter is
  Next. The keyboard and a screen reader reach only the box and the bright button.
- The banner ad is taken away while the walkthrough is open, as it is while searching: an ad may
  not be covered.
- Green palette, no gradient, light and dark. The bright place moves softly, or at once when the
  device asks for less motion.
- The overlay is small and shared. Each type's words and steps are in that type's own part, so
  the first download does not grow by them.

### Acceptance criteria

- [x] In a new account of every type, the walkthrough leads to a first saved entry and ends on
      the main screen with it in sight.
- [x] Skip ends it from any step, in the form too, and it does not start by itself again for that
      type. Show me around in Help starts it again.
- [x] A tap on the dark part does nothing.
- [x] Nothing is in the account but what the person typed and saved.
- [x] An account made before this phase, one that came by sync, and one that can only be viewed
      do not start it.
- [x] The empty screen of every type has How to use it, and it opens that type's topics.
- [x] Every step of every type was looked at as a picture, at 360 px and desktop width, light and
      dark, with the keyboard up in the forms.
- [x] A step whose button is missing is passed over.
- [x] `main.dart.js` has grown only by the overlay and its loader, and the hand-over says by how
      much.
- [x] Tests cover when it starts and when not (a new account, an old one, one from a sync, a
      viewer, after Skip, after a refresh). The steps are checked as pictures.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).

What differs from the text above, and why (2026-12-24):

- While a field is being filled in, a screen reader can still reach the rest of the form: it can
  only be kept from everything behind the box, the field included. On every other step it reaches
  only the box and the bright place.
- Committee's steps leave out the page where the order of the rounds is set: with the order it
  starts with (draw each round) that page does not come.
