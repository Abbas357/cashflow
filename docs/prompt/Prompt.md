# Cash Flow: Master Build Prompt

Status: phases 1 to 40 and 45 are Done, and part a of Phase 44. Phases 14 to 18 and decisions 9 to 14 (`decisions.md`) were
approved by the user on 2026-12-20. Phases 19 to 22, four more account types, and decisions 15
to 19 were approved by the user on 2026-12-20. Phases 23 to 26, four more account types, were
approved by the user on 2026-12-24 (decision 20), and decisions 27 and 29 the same day. Phase 27, a guided start for every type, was approved (decision 30) and
built before them on 2026-12-24. Phase 28, a how-to video for every type and one for the whole app, was approved (decision 31) and
made on 2026-12-25. Phase 29, showing the videos in the app, was approved
(decision 32) and built the same day. It was the last phase of that roadmap. Phase 30, fewer
account types, was asked for by the user on 2026-12-28 (decision 33) as the first phase of the
next round; decisions 34 and 35 were answered and the phase was built the same day.
Phases 31 to 52 were written on 2026-12-28, when the user asked for every proposed phase as a
file. They wait for the user's approval: none is started until the user starts it and its
decisions (36 to 99 in `decisions.md`) are ticked. Phase 31, the move to Flutter 3.50, was started
by the user and built on 2026-12-29, and so was Phase 32, WebAssembly for the web app; it is
switched off until the user has tried it. Phase 33 was built the same day (decisions 40 and 41) and
closed by the user without the walk on real phones: a fault is mended when it shows. Phase 34 was
built the same day too (decisions 42 to 46). Phase 35 was built in two parts on 2026-12-30 (decisions
47 to 50) on a branch of its own, and Phase 36 the same day on `main` without it (decisions 51 to 54);
the two were joined on `main` after that. Phase 37 was built the same day in two parts (decisions 55 to
58), and so were Phase 38 (decisions 59 and 60) and Phase 39 (decisions 61 to 64). Parts a and b of
Phase 40 were built on 2026-12-31 and parts c and d on 2027-01-01 (decisions 65 to 68). On that
day the user also chose to keep the app in English only for now, so Phases 41 to 43, the other
languages, are held. Phase 45, payment details on papers and reminders, was started by the user
and built the same day, before Phase 44 (decisions 83 to 86). Part a of Phase 44, the page Today,
was built on 2027-01-02 (decisions 81 and 82). Phases 49 to 52 are held until what their files name has happened. A phase is
built when the start line below is pasted.

The one main file. You use it to start a phase; the agent uses it to find the current phase and
to record progress. It never holds a phase's content: each phase is its own file, and the agent
reads only one.

## Start a phase

Open a new conversation in the project (or type `/clear`) and paste one line:

```
Implement the next phase in docs/prompt/Prompt.md
```

The agent works on the `main` branch, takes the first phase below that is not
Done and not Held, reads only that phase's file, builds it, looks at its screens, updates the
table, commits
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
the last finished part), Done (with the date) or Held. A Held phase is never taken as the next
phase: it is built only when the user names its file. A phase in parts is started part by
part, with the line its file gives.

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
| 15 Fast start | `phase-15-fast-start.md` | Done (2026-12-20) | Tried in release web builds in a headless browser, not on a phone: the APK was not built, so its size and the start on a real phone are yours to check. WebAssembly left out (decision 11) |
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
| 30 Fewer account types | `phase-30-fewer-account-types.md` | Done (2026-12-28) | Not tried on a phone (a reminder that was already waiting, tapping one) or with the cloud. The Bills and the whole-app videos are to be made again by the user |
| 31 Move to Flutter 3.50 | `phase-31-flutter-3-50.md` | Done (2026-12-29) | Tried in release web builds in headless Chromium; the Android release was built and measured, not tried on a phone. The user tries it there before the next upload. Built-in Kotlin and the two Firebase packages are open |
| 32 WebAssembly again | `phase-32-webassembly-again.md` | Done (2026-12-29) | Published, but switched off for everyone: it waits for your try through `?engine=wasm` and your yes. Its numbers meet the bar: on the slowed connection a first visit opens in 21.53 s against 23.28 s and downloads 4.42 MB against 4.70 MB. The two older faults of the web app it found are mended (Phase 33) |
| 33 Prove the app on real phones | `phase-33-real-phones.md` | Done (2026-12-29) | Closed by the user without the walk: no checklist in `docs/checklists/` was walked and nothing was tried on a real phone. A fault that shows later gets a line in `findings.md` and is mended then. All the known lines there are mended; not used on the live cloud yet: a changed role, an invitation |
| 34 Crash reports and anonymous counts | `phase-34-crash-reports.md` | Done (2026-12-29) | The migration `0029_crash_reports.sql` is still to be run on the live cloud, and the data safety form of Google Play changes with the next Android release. Not seen yet: a report from a real phone |
| 35 Automatic backup, undo and a restore to trust | `phase-35-backup-undo-restore.md` | Done (2026-12-30) | Built in two parts. Not tried: Android's own backup on two real phones, the share sheet, a restore against the live cloud, Safari and Firefox; the list is 35.8 of the phase file |
| 36 App lock and hidden amounts | `phase-36-app-lock.md` | Done (2026-12-30) | Not tried on a real phone or with the live Google sign in: the steps are in `docs/checklists/whole-app.md`. A push while the app is closed still names the account, the amount and the note |
| 37 Faster entry in the cash book | `phase-37-faster-entry.md` | Done (2026-12-30) | Built in two parts. Not tried on a phone: an Urdu or Arabic keyboard, speaking into the quick line, and a long press on the icon, also of the installed web app. The steps are in `docs/checklists/expense.md` and `whole-app.md` |
| 38 Right for each country | `phase-38-right-for-each-country.md` | Done (2026-12-30) | The migration `0030_account_currencies.sql` is still to be run on the live cloud, before the build is uploaded. Not tried on a phone: one set to India, one set to 24 hours, a reminder that WhatsApp opens, and an account's currency set on one device and read on another. The steps are in `docs/checklists/whole-app.md` |
| 39 Categories, one simple budget and insights | `phase-39-categories-budget-insights.md` | Done (2026-12-30) | Built in two parts. The migration `0031_cash_categories.sql` is still to be run on the live cloud: until then categories and limits wait on each device. Not tried: a category or a limit set on one signed in device and read on another, a shared book opened with an app from before, and a phone. The user's own reading of the sentences on Insights decides their wording (39.9). The steps are in `docs/checklists/expense.md` |
| 40 Move the words out of the code | `phase-40-words-out-of-the-code.md` | Done (2027-01-01) | Built in four parts. Nothing changes for people; Phases 41 to 43 need it. Not tried: a real phone that updates with reminders waiting on it, and the live cloud |
| 41 Roman Urdu | `phase-41-roman-urdu.md` | Held | Until the user wants a second language: on 2027-01-01 they chose English only. Decisions 69 to 71 are answered, 72 and 73 are not. Needs a person who reads the language before it is offered |
| 42 Urdu and Arabic script, right to left | `phase-42-urdu-arabic-right-to-left.md` | Held | As Phase 41. Decisions 74 to 77. Three parts. Needs Phase 41 |
| 43 Hindi, Bengali and the next languages | `phase-43-more-languages.md` | Held | As Phase 41. Decisions 78 to 80. One conversation for each language, each with a named reader |
| 44 Today, across all books | `phase-44-today.md` | In progress (part a 2027-01-02) | Part b is next: search across all books and the tick that writes the cash book, with one table and one migration. Of part a, not tried on a phone: a reminder at a changed time, the two notes, and a tap on them. The steps are in `docs/checklists/whole-app.md` |
| 45 Payment details on papers and reminders | `phase-45-payment-details.md` | Done (2027-01-01) | The migration `0032_pay_details.sql` is still to be run on the live cloud: until then the details wait on the owner's device. Not tried: a payment made from a printed code and from a picture on WhatsApp, a real phone's camera, and a shared account on two devices. The data safety form of Google Play needs a new line. The steps are in `docs/checklists/whole-app.md` |
| 46 Data in and out | `phase-46-data-in-and-out.md` | Not started | Decisions 87 and 88. Needs Phases 35 and 37. No table |
| 47 Screen reader, large text and colour | `phase-47-accessibility.md` | Not started | Decisions 89 to 91. Two parts. No table |
| 48 Updates, feedback and being found | `phase-48-updates-feedback.md` | Not started | Decision 92. Needs Phases 33 and 34. No table |
| 49 Pay once to remove ads | `phase-49-remove-ads.md` | Held | Until installs are in the thousands and the user wants income from the app. Decisions 93 and 94 |
| 50 A home screen widget | `phase-50-home-screen-widget.md` | Held | Until the counts show that the icon shortcuts of Phase 37 are used. Decisions 95 and 96 |
| 51 Speak an entry, hear an amount | `phase-51-speak-an-entry.md` | Held | Until the user's test on two or three cheap phones passes. Decisions 97 and 98 |
| 52 Move to the material_ui package | `phase-52-material-ui.md` | Held | Until Flutter names the release that removes its built-in Material library, or Phase 40 is about to start. Decision 99 |

Stages: quick wins (1 and 2), the base for types (3), the two types first asked for (4 and 5),
personal types (6 to 9), business types (10 to 13), then the second round asked for on
2026-12-20: a leaner source (14), a faster start (15), the new menu (16) and reports for every
type (17 and 18). A third round, also asked for on 2026-12-20, adds four account types (19 to
22). A fourth round, asked for on 2026-12-24, adds four more (23 to 26); decision 28 lists types
that could follow. The round after it, asked for on 2026-12-28, starts by making the types fewer
(30): Financial To-do went into Bills, To-do and Subscriptions, and Project was removed. Then come a
newer Flutter (31) and a second test of WebAssembly for the web app (32); trust (33 to 36): the
app proved on real phones, crash reports, backups and undo, a lock; the cash book itself (37
to 39): faster entry, each country's formats, categories and one budget; languages (40 to 43);
and reach (44 to 48): one page for today, payment details on papers, data in and out, a screen
reader, updates. The other languages (41 to 43) are held, and so are four more phases (49 to 52):
paying to remove ads, a home screen widget, speaking an entry, and the move to the `material_ui`
package.

The order of phases 6 to 13 can be changed at any time by moving rows in this table; each of
those phases needs only phases 3 and 4 before it.

Phases 14 to 18 are built in their order: 14 removes the screen tests that 15 and 16 would
otherwise have to rewrite, 16 relies on the split download of 15, and 17 and 18 on the menu of
16.

Phases 19 to 22 can be built in any order: each needs only what is Done today. So can phases 23
to 26; what 23, 24 and 26 share (the identity card field, and sending a paper as a picture) is
built by whichever comes first. Phase 27 covers the types that were Done before it; a type built
later brings its own steps.

Phases 31 to 48 are written to be built in their order: each names the earlier phases it
reuses, and from Phase 41 on a phase puts its new texts into the translation files of Phase
40. To build one earlier, read what it reuses first and say so when starting it.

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
| Bills, To-do and Subscriptions | Personal | Bills that come again, and things to buy, collect or pay, with a reminder | Add, Mark done | 8, 25, 30 |
| Group Expenses | Personal | A trip, shared flat or dinner split between people | Add expense, Settle up | 9 |
| Shop | Business | A point of sale with products, barcodes and stock | Sell, Scan, Restock | 5 |
| Rent and Tenants | Business | Properties rented out, month by month | Collect rent, Add tenant | 10 |
| Fee Collection | Business | An academy, tuition or gym with monthly fees | Collect fee, Add member | 11 |
| Staff and Salary | Business | Employees, advances and monthly pay | Pay salary, Give advance | 12 |
| Invoices | Business | Bills to customers, with payments and who is late | New invoice, Receive payment | 19 |
| Grocery and Ration | Personal | The month's ration list, bought against a budget | Buy, Add item | 20 |
| Bookings and Rentals | Business | A hall, tents or a car rented out by date | New booking, Receive payment | 21 |
| Clinic | Business | Patients by day, fees collected and each doctor's share | New visit, Receive payment | 22 |
| Bus Fare | Business | Seats sold by day and trip, with a ticket for each passenger | Issue ticket, Reserve | 23 |
| Tailor | Business | Customers' measurements, orders and delivery days | New order, Receive payment | 24 |
| Instalment Plans | Business | Goods or money on instalments, with who is due and who is late | Receive payment, New plan | 26 |

Two types are gone since Phase 30. Financial To-do (saved as `todo`) opens as Bills, To-do and
Subscriptions. Project (saved as `project`) opens to a notice.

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
