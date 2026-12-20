# Phase 16: The menu (new look, the sidebar button, aware of the account type)

Goal: a side menu that looks designed, in the manner of Google's apps and YouTube; one button
that opens and closes it, sharing its place with the logo; and a menu that shows what belongs
to the account that is open.

Decision 13 in `decisions.md` applies. No database change, no migration, no new package.

Use the `frontend-design` skill before drawing it, if the session has it. Before it replaces
the menu anywhere, show the user pictures of it (open, closed, phone drawer, light and dark)
and wait for a yes.

### 16.1 The sidebar button

The picture the user sent: a rounded rectangle, outlined, with a short upright line inside
near its left edge. Draw it in code (a `CustomPainter`, as an icon that takes the icon colour
and size), so it is sharp everywhere and nothing is downloaded. It replaces
`Icons.view_sidebar_outlined` and `Icons.menu_rounded`.

- **Phone, and any narrow window:** it stands where the three bars are today, at the left of
  the top bar, and opens the drawer. The three bars are written out in twelve screens today
  (`home_page.dart`, `account_screen.dart`, the ten type homes and `shop_widgets.dart`): build
  one shared `MenuButton` and use it in all of them.
- **Computer, sidebar open:** at the top right of the sidebar. "Close sidebar (Ctrl+B)".
- **Computer, sidebar closed:** the logo and the button share one place, at the top of the
  rail. The logo shows. When the pointer is over it, or the keyboard reaches it, the logo
  gives way to the button, with the tip "Open sidebar (Ctrl+B)"; a click opens the sidebar.
  When the pointer leaves, the logo is back. The change is a short fade (120 ms), or none when
  the system asks for less motion. On a touch screen, where nothing hovers, a tap on the logo
  opens the sidebar.
- Because the logo no longer goes home from the rail, **Home** becomes a row of the menu.
- Ctrl+B, Ctrl+K, dragging the edge to resize, double-click to reset, and remembering the
  width and the closed state all stay as they are.

### 16.2 The look

Built from the existing theme: the green palette, no gradients, light and dark.

- **Rows:** 40 px high, fully rounded ends. The current page's row is filled with a soft green
  (the primary colour at low strength), its icon is the filled form and its label is heavier.
  A row under the pointer gets a light tint. Icons 20 px, outlined when not current.
- **Sections:** a small muted label over each (as today), a thin line between sections, and
  more air above a label than below it.
- **A group with pages under it** (Reports): one row with an arrow at its right. A tap opens
  or closes it; the arrow turns. Its pages are indented under it beside a thin upright line.
  It opens by itself when the page showing is one of its own, and it remembers whether it was
  left open.
- **Counts** (invitations waiting, on Sharing) stay as a small rounded chip at the right.
- **The top:** logo and "Cash Flow", then search and the sidebar button.
- **The foot:** the profile block as today (name, sync state, Continue with Google), set off by
  a thin line.
- **Closed, on a computer (the rail):** icons only, each with a tip; the current one filled
  green. The Reports icon opens a small menu of its pages beside it.
- **Phone drawer and Android or iOS tablets:** the same rows, sections and group. Tablets keep
  their fixed menu with no closing, as today.

### 16.3 A menu that knows the account

One menu for the whole app, not one per account type. Its first section belongs to the account
that is open and changes with the account's type; the rest is the same everywhere.

```
[logo] Cash Flow                 [search] [button]

SHOP                              the open account's type
  Home
  Reports                    v
     Insights
     Account summary
     Transactions
     PDF and CSV
  Activity log

MANAGE
  Accounts
  Sharing                    2
  Transfer
  Backup and restore

APP
  Settings
  Help and about
  How to use the app

(photo) Name
        Synced to the cloud
```

- `menu_items.dart` gives the menu for a type. Each type declares its own reports in one place
  (a label, an icon, an address). The menu search (Ctrl+K) searches the menu of the open
  account.
- **Cash books** (Expense Tracker, and a Shop's cash book): the five report pages that exist,
  as today. Their addresses do not change, so bookmarks keep working.
- **The other types** get their report pages in Phases 17 and 18. Until a type has one, its
  Reports group is not shown, and the cash book reports are not offered for it: they would
  show nothing of that account.
- A report page opened by its address while an account it does not serve is open never shows
  an empty or misleading page: it shows all cash books, and says so.
- The type's declaration of its menu must not pull the type's screens into the first download
  (Phase 15): it holds labels, icons and addresses only.
- Changing the open account changes the first section at once.

### 16.4 Looking at it

`sidebar_test.dart` goes in Phase 14, so this phase is checked by pictures
(`test/screenshots_test.dart`, if decision 10 keeps it) and in a release web build in a
headless browser: open, closed, the logo with the pointer over it, a group open and closed, the
phone drawer, a tablet, each in light and dark, with a cash book open and with a Debt Tracker
open.

### Acceptance criteria

- [x] The user has seen pictures of the new menu and said yes (2026-12-20).
- [x] On a phone the sidebar button stands where the three bars were, in every account type,
      and opens the drawer.
- [x] On a computer with the sidebar closed, the logo is in the button's place; the pointer
      over it shows the button, a click opens the sidebar, and the pointer leaving brings the
      logo back.
- [x] The current page's row is marked in the open sidebar, in the rail and in the drawer.
- [x] Reports opens and closes, opens by itself on one of its pages, and is remembered.
- [x] Opening an account of another type changes the first section.
- [x] No type other than a cash book is offered a report that shows nothing of it.
- [x] Ctrl+B, Ctrl+K, resize, reset and the remembered width and state work as before.
- [x] Every old address (`/insights`, `/account-summary`, `/transactions`, `/reports`,
      `/activity`) still opens its page.
- [x] Light and dark, phone, tablet and computer have been looked at (as pictures and in a
      headless browser; the tablet as a picture only).
- [x] `main.dart.js` has not grown past Phase 15's result by more than the menu's own code.
