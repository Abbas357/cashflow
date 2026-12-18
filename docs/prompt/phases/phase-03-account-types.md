# Phase 3: account types

Goal: an account has a type, new types can be added one phase at a time, and nothing changes
for anyone who has accounts today.

This phase builds the base only. It adds no new kind of account: after it, the only type that
can be created is still Expense Tracker. Each later phase switches one type on.

Decisions 7 and 8 in `decisions.md` apply (SVG icons with `flutter_svg`; unbuilt types show
as "Soon" on this branch).

### 3.1 Storing the type

- A new table, `account_types`: one row per account that is not an Expense Tracker, holding the
  account's id and the type as a plain word (`debt`, `shop`, `savings`, `committee`, `bills`,
  `group`, `rent`, `fees`, `staff`, `project`).
- An account with no row is an Expense Tracker. Nothing is written for existing accounts.
- The type is set when the account is created and never changes.
- The `accounts` table is not touched (rule 1).

### 3.2 Sync, both ways round

- `account_types` syncs like the other tables, with the same sharing rules as its account.
- The sync engine learns to wait: when the cloud has no such table yet, its rows stay in the
  outbox, everything else syncs as before, and nothing shows as an error. This is what lets
  every later phase ship before its migration is run (rule 2). Build it here, once, for any
  new table.
- A cloud migration creates `account_types` with its policies, trigger and realtime entry.
- Deleting an account, deleting everything, backup and restore, and "delete my account"
  include the new table. A backup made before this phase still restores.

### 3.3 Adding an account: pick the type first, then name it

"Add account" is the green button in the Accounts popup (opened from the account name at the
top of the home screen) and on the Accounts page. Today it asks for a name straight away. It
becomes two steps.

**Step 1: the grid of types**
- Pressing **Add account** opens a grid of all eleven account types, laid out like apps on a
  phone's home screen: a rounded tile with the type's icon, and its name under it.
- 3 tiles across on a phone, more on wider screens; the grid scrolls if it does not fit.
- Grouped under two headings, **Personal** and **Business**.
- Each tile has its own colour from the app's palette, flat, with no gradients, in light and
  dark.
- All eleven types show from this phase on. A type whose phase is not Done yet is dimmed with
  a small "Soon" label and does nothing when tapped, apart from saying it is coming.
- A one-line description of the type shows on hover on desktop, and under the grid on a phone
  for the tile being pressed.

**Step 2: the name**
- Tapping a type that is ready asks for the account's name, with the type's icon and name at
  the top so it is clear what is being made, and **Back** to return to the grid.
- **Create** makes the account with that type and opens it.

**The icons**
- One SVG icon per type, drawn for this app in one style: simple, flat, two tones, no
  gradients, readable at 24 pixels and sharp at 96.
- Kept as files in `assets/icons/types/`, one per type, named after the type.
- The same icon is used on the grid tile, in the name step, and wherever accounts are listed.

**One place for the types**
- The list of types, with each one's label, description, icon, colour, group and whether it is
  ready, lives in one place in the code, so a later phase switches a type on by changing one
  line.

### 3.4 Showing the type

- A type label and icon wherever accounts are listed (account switcher, Accounts page). An
  Expense Tracker looks as it does today.
- The home screen picks the account's screen by its type, through one place in the code that
  later phases add to.
- An account whose type this version cannot open yet (not built, or made by a newer version)
  opens with a notice to update the app (rule 7), and offers nothing that writes.
- Screens that work across accounts (Insights, Account summary, Transactions, Reports,
  Transfer) keep working on cash books and leave other types out, unless a later phase says a
  type has a cash book.

### Key tables

`account_types` (new, synced).

### Acceptance criteria

- [ ] Add account opens the grid first, with all eleven types under Personal and Business;
      only Expense Tracker can be chosen, and the other ten show "Soon".
- [ ] Choosing Expense Tracker asks for a name, and Create makes an account that looks and
      works exactly like one made before this phase.
- [ ] The grid is 3 across at phone width, uses more columns on desktop, and reads well in
      light and dark.
- [ ] Every type has its own SVG icon, with no gradients.
- [ ] A database from before this phase upgrades with every account still an Expense Tracker,
      shown by a test.
- [ ] With the cloud migration not run, an existing signed-in user syncs entries as before and
      sees no error.
- [ ] With the migration run, an app from before this phase still syncs.
- [ ] A test account given a type by hand (for example `debt`) shows the "update the app"
      notice instead of a cash book.
- [ ] A backup made before this phase restores.
- [ ] The Expense Tracker screens and all existing tests are unchanged.
