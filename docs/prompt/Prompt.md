# Cash Flow: Master Build Prompt

Status: phases 1 to 29 are Done. Phases 14 to 18 and decisions 9 to 14 (`decisions.md`) were
approved by the user on 2026-12-20. Phases 19 to 22, four more account types, and decisions 15
to 19 were approved by the user on 2026-12-20. Phases 23 to 26, four more account types, were
approved by the user on 2026-12-24 (decision 20), and decisions 27 and 29 the same day. Phase 27, a guided start for every type, was approved (decision 30) and
built before them on 2026-12-24. Phase 28, a how-to video for every type and one for the whole app, was approved (decision 31) and
made on 2026-12-25. Phase 29, showing the videos in the app, was approved
(decision 32) and built the same day. It was the last phase of that roadmap. Phase 30, fewer
account types, was asked for by the user on 2026-12-28 (decision 33) as the first phase of the
next round. It waits for the user's approval and for decisions 34 and 35: it is not started
before that. A phase is built when the start line below is pasted.

The one main file. You use it to start a phase; the agent uses it to find the current phase and
to record progress. It never holds a phase's content: each phase is its own file, and the agent
reads only one.

## Start a phase

Open a new conversation in the project (or type `/clear`) and paste one line:

```
Implement the next phase in docs/prompt/Prompt.md
```

The agent works on the `main` branch, takes the first phase below that is not
Done, reads only that phase's file, builds it, looks at its screens, updates the table, commits
and pushes that branch, and stops. Its last message gives you the
exact line to paste into a new conversation for the phase after it.

One phase per conversation. Try the phase yourself and run the acceptance list at the end of its
file before starting the next one.

## Running it in the cloud

A phase can run as a Claude Code cloud session, so it carries on with this computer off.

One-time setup:
1. Open claude.ai/code, sign in, connect GitHub, and choose the repository `Abbas357/cashflow`.
2. In the environment's settings, paste the contents of `tool/cloud_setup.sh` as the setup
   script. It installs Flutter, which the cloud does not have. Leave network access on Limited.

For each phase:
1. Choose the branch `main` in the branch selector.
2. Paste the start line above.
3. Watch or steer it from claude.ai/code or the Code tab of the Claude phone app.

From the terminal the same thing is `/web-setup` once, then, in the project on the
`main` branch: `claude --cloud "Implement the next phase in docs/prompt/Prompt.md"`.
`claude --teleport` brings a cloud session back to the terminal.

A cloud session starts from what is on GitHub and remembers nothing from earlier
conversations: everything it needs is in this folder and in `CLAUDE.md`. It cannot show the
running app, so it checks screens as pictures and you try each phase on your own computer
(`rules.md`, "Looking at the app").

Everything is built on `main` (since 2026-12-22, when the 22 phases built on the branch
`account-types` were merged and that branch was removed). A push to `main` publishes the web
app; the APK changes only when you build and upload one.

## Phases

Files are in `docs/prompt/phases/`. Status is Not started, Next, In progress (with
the last finished part) or Done (with the date).

| Phase | File | Status | Open |
| --- | --- | --- | --- |
| 1 Notes field | `phase-01-notes-field.md` | Done (2026-12-18) | Not yet tried in a browser or on a phone |
| 2 Logos as SVG | `phase-02-svg-logos.md` | Done (2026-12-19) | Not yet seen in your own browser or on a phone |
| 3 Account types | `phase-03-account-types.md` | Done (2026-12-19) | Not yet tried in a browser or on a phone |
| 4 Debt Tracker | `phase-04-debt-tracker.md` | Done (2026-12-19) | Not yet tried in a browser or on a phone (contact picker, reminders on Android) |
| 5 Shop | `phase-05-shop.md` | Done (2026-12-19) | Not yet tried in a browser or on a phone (camera scanner, USB scanner, printing) |
| 6 Savings Goal | `phase-06-savings-goal.md` | Done (2026-12-19) | Not yet tried in a browser or on a phone (saving reminders and milestone notices on Android) |
| 7 Committee | `phase-07-committee.md` | Done (2026-12-19) | Not yet tried in a browser or on a phone (the wheel, haptics, live spin for viewers, reminders on Android) |
| 8 Bills and Subscriptions | `phase-08-bills-subscriptions.md` | Done (2026-12-19) | Not yet tried in a browser or on a phone (reminders on Android, Cash Out lines from a phone) |
| 9 Group Expenses | `phase-09-group-expenses.md` | Done (2026-12-19) | Not yet tried in a browser or on a phone (contact picker, bill photos, sending a summary) |
| 10 Rent and Tenants | `phase-10-rent-tenants.md` | Done (2026-12-19) | Not yet tried in a browser or on a phone (printing, the PDF share sheet, contact picker, WhatsApp) |
| 11 Fee Collection | `phase-11-fee-collection.md` | Done (2026-12-19) | Not yet tried in a browser or on a phone (printing, the PDF share sheet, contact picker, sending reminders one after another on WhatsApp) |
| 12 Staff and Salary | `phase-12-staff-salary.md` | Done (2026-12-19) | Tried in a release web build in a headless browser, not on a phone (printing, the PDF share sheet, contact picker, WhatsApp) |
| 13 Project | `phase-13-project.md` | Done (2026-12-19) | Tried in a release web build in a headless browser, not on a phone (printing, the PDF share sheet, contact picker, WhatsApp, bill photos). This was the last phase of the first round |
| 14 Clean-up | `phase-14-clean-up.md` | Done (2026-12-20) | Nothing to try: the web build is the same to the byte. `LedgerController.addEntry` does not refuse a viewer on the device; one screen test still guards the address |
| 15 Fast start | `phase-15-fast-start.md` | Done (2026-12-20) | Tried in release web builds in a headless browser, not on a phone: the APK was not built, so its size and the start on a real phone are yours to check. The on-screen PDF preview still needs unpkg.com the first time. WebAssembly left out (decision 11) |
| 16 The menu | `phase-16-menu.md` | Done (2026-12-20) | Tried in a release web build in a headless browser, not on a phone or a real tablet |
| 17 Reports: personal types | `phase-17-reports-personal.md` | Done (2026-12-20) | Tried in a release web build in a headless browser, not on a phone; the print dialog was not opened. `main.dart.js` grew 6,209 bytes (the menu entries, the address and the Transfer move), not by any report page. Also asked: Transfer left the menu for the cash books |
| 18 Reports: business types | `phase-18-reports-business.md` | Done (2026-12-20) | Tried in a release web build in a headless browser (the address and a refresh), not on a phone; the print dialog was not opened. `main.dart.js` grew 4,233 bytes (the 13 menu entries and the new More menu), not by any report page. Also asked: compact three dot menus that hold only the screen's own actions |
| 19 Invoices | `phase-19-invoices.md` | Done (2026-12-20) | Tried in a release web build in a headless browser, not on a phone (printing, the PDF share sheet, contact picker, WhatsApp) |
| 20 Grocery and Ration | `phase-20-grocery-ration.md` | Done (2026-12-20) | Tried in a release web build in a headless browser, not on a phone (Send the list, the PDF share sheet, printing); two devices starting the same month offline: the later upload wins |
| 21 Bookings and Rentals | `phase-21-bookings-rentals.md` | Done (2026-12-20) | Tried in a release web build in headless Chromium, not on a phone (printing, the PDF share sheet, WhatsApp); a deposit is never written in a cash book, and a deposit kept counts as income without a Cash In line |
| 22 Clinic | `phase-22-clinic.md` | Done (2026-12-21) | Tried in a release web build in headless Chromium, not on a phone (printing, the PDF share sheet, WhatsApp); costs and doctor payments are not written in a cash book |
| 23 Bus Fare | `phase-23-bus-fare.md` | Done (2026-12-24) | Tried in a release web build in headless Chromium, not on a phone (the camera scan, the share sheet with WhatsApp, a receipt printer, the photo picker); the print dialog was not opened |
| 24 Tailor | `phase-24-tailor.md` | Done (2026-12-24) | Tried in a release web build in headless Chromium, not on a phone (the camera, the share sheet with WhatsApp, a receipt printer, the reminder itself); the print dialog was not opened |
| 25 Financial To-do | `phase-25-financial-to-do.md` | Done (2026-12-24) | Tried in a release web build in headless Chromium, not on a phone (the reminder itself and tapping it, the contact picker); two real devices finishing one offline is tried only in a test |
| 26 Instalment Plans | `phase-26-instalment-plans.md` | Done (2026-12-24) | Tried in a release web build in headless Chromium, not on a phone (the contact picker, the share sheet with WhatsApp, a receipt printer, the reminder itself); the print dialog was not opened |
| 27 Guided start | `phase-27-guided-start.md` | Done (2026-12-24) | Tried in a release web build in headless Chromium, not on a phone (the real keyboard, Back, TalkBack, the ad banner); the first sync of a real account is not tried |
| 28 How-to videos | `phase-28-how-to-videos.md` | Done (2026-12-25) | The videos were given to the user, who puts them on YouTube. The voice was checked by a program that writes it back to text, not by ear. Showing the videos in the app is the phase after it, `phase-29-videos-in-the-app.md` |
| 29 Videos in the app | `phase-29-videos-in-the-app.md` | Done (2026-12-25) | A video shows once its real address is in the table `how_to_videos`. The player in the web view of a real phone is still to be looked at |
| 30 Fewer account types | `phase-30-fewer-account-types.md` | Not started, waiting for approval | Decision 33. Decisions 34 (a Project account that exists) and 35 (a rule for the size of the app) are ticked first. No table and no migration |

Stages: quick wins (1 and 2), the base for types (3), the two types first asked for (4 and 5),
personal types (6 to 9), business types (10 to 13), then the second round asked for on
2026-12-20: a leaner source (14), a faster start (15), the new menu (16) and reports for every
type (17 and 18). A third round, also asked for on 2026-12-20, adds four account types (19 to
22). A fourth round, asked for on 2026-12-24, adds four more (23 to 26); decision 28 lists types
that could follow. The round after it, asked for on 2026-12-28, starts by making the types fewer
(30): Financial To-do goes into Bills and Subscriptions, and Project is no longer offered.

The order of phases 6 to 13 can be changed at any time by moving rows in this table; each of
those phases needs only phases 3 and 4 before it.

Phases 14 to 18 are built in their order: 14 removes the screen tests that 15 and 16 would
otherwise have to rewrite, 16 relies on the split download of 15, and 17 and 18 on the menu of
16.

Phases 19 to 22 can be built in any order: each needs only what is Done today. So can phases 23
to 26; what 23, 24 and 26 share (the identity card field, and sending a paper as a picture) is
built by whichever comes first. Phase 27 covers the types that were Done before it; a type built
later brings its own steps.

## The account types

Every account has a type, chosen when it is created: **Add account** opens a grid of the types,
like apps on a phone, each with its own SVG icon; tapping one asks for the account's name
(Phase 3). The type decides which screen the account opens with. Every account that exists today is an Expense Tracker and stays exactly as it is.

| Type | Group | For | Main actions | Phase |
| --- | --- | --- | --- | --- |
| Expense Tracker | Personal | The cash book that exists today | Cash In, Cash Out | exists |
| Debt Tracker | Personal | Money lent and borrowed, person by person | Give, Take, Settle | 4 |
| Savings Goal | Personal | Saving towards a target amount by a date | Add, Withdraw | 6 |
| Committee | Personal | Group savings: everyone pays each round, one member takes the pot | Collect, Pay out | 7 |
| Bills and Subscriptions | Personal | Repeating bills with due dates | Add bill, Mark paid | 8 |
| Group Expenses | Personal | A trip, shared flat or dinner split between people | Add expense, Settle up | 9 |
| Shop | Business | A point of sale with products, barcodes and stock | Sell, Scan, Restock | 5 |
| Rent and Tenants | Business | Properties rented out, month by month | Collect rent, Add tenant | 10 |
| Fee Collection | Business | An academy, tuition or gym with monthly fees | Collect fee, Add member | 11 |
| Staff and Salary | Business | Employees, advances and monthly pay | Pay salary, Give advance | 12 |
| Project | Business | One job with a budget, costs and client payments | Add cost, Receive payment | 13 |
| Invoices | Business | Bills to customers, with payments and who is late | New invoice, Receive payment | 19 |
| Grocery and Ration | Personal | The month's ration list, bought against a budget | Buy, Add item | 20 |
| Bookings and Rentals | Business | A hall, tents or a car rented out by date | New booking, Receive payment | 21 |
| Clinic | Business | Patients by day, fees collected and each doctor's share | New visit, Receive payment | 22 |
| Bus Fare | Business | Seats sold by day and trip, with a ticket for each passenger | Issue ticket, Reserve | 23 |
| Tailor | Business | Customers' measurements, orders and delivery days | New order, Receive payment | 24 |
| Financial To-do | Personal | Things to buy, collect or pay, with a reminder | Add, Finish | 25 |
| Instalment Plans | Business | Goods or money on instalments, with who is due and who is late | Receive payment, New plan | 26 |

## Where the rules are

This file and everything it names are under `docs/prompt/` in the project.

| File | Holds | Read |
| --- | --- | --- |
| `rules.md` | Common rules, how to look at the app, and the one-phase workflow | Always, at the start of every phase |
| `phases/phase-NN-*.md` | One phase: what to build, its new tables, its acceptance list | Only the phase being built |
| `decisions.md` | Choices that need your yes or no, each with a default, and what you must do yourself | Only when a phase points there |
| `CHANGELOG.md` | What each finished phase built and left open, a short section each | At the start of a phase |

To change a rule for every phase, edit `rules.md`; for one phase, its file. Never copy a rule
into two places.
