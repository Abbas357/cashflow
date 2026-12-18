# Cash Flow: Master Build Prompt

Status: decisions made on 2026-12-19 (`decisions.md`). Nothing is built until the start line
below is pasted.

The one main file. You use it to start a phase; the agent uses it to find the current phase and
to record progress. It never holds a phase's content: each phase is its own file, and the agent
reads only one.

## Start a phase

Open a new conversation in the project (or type `/clear`) and paste one line:

```
Implement the next phase in docs/prompt/Prompt.md
```

The agent switches to the `account-types` branch, takes the first phase below that is not
Done, reads only that phase's file, builds it, checks it in the local web server, updates the
table, commits and pushes that branch, and stops. Its last message gives you the
exact line to paste into a new conversation for the phase after it.

One phase per conversation. Try the phase yourself and run the acceptance list at the end of its
file before starting the next one.

Everything is built on the branch `account-types`. Nothing reaches `main`, the live web app or
the APK until you merge that branch yourself, once, at the end, after the last phase.

## Phases

Files are in `docs/prompt/phases/`. Status is Not started, Next, In progress (with
the last finished part) or Done (with the date).

| Phase | File | Status | Open |
| --- | --- | --- | --- |
| 1 Notes field | `phase-01-notes-field.md` | **Next** | |
| 2 Logos as SVG | `phase-02-svg-logos.md` | Not started | |
| 3 Account types | `phase-03-account-types.md` | Not started | |
| 4 Debt Tracker | `phase-04-debt-tracker.md` | Not started | |
| 5 Shop | `phase-05-shop.md` | Not started | |
| 6 Savings Goal | `phase-06-savings-goal.md` | Not started | |
| 7 Committee | `phase-07-committee.md` | Not started | |
| 8 Bills and Subscriptions | `phase-08-bills-subscriptions.md` | Not started | |
| 9 Group Expenses | `phase-09-group-expenses.md` | Not started | |
| 10 Rent and Tenants | `phase-10-rent-tenants.md` | Not started | |
| 11 Fee Collection | `phase-11-fee-collection.md` | Not started | |
| 12 Staff and Salary | `phase-12-staff-salary.md` | Not started | |
| 13 Project | `phase-13-project.md` | Not started | |

Stages: quick wins (1 and 2), the base for types (3), the two types first asked for (4 and 5),
personal types (6 to 9), business types (10 to 13).

The order of phases 6 to 13 can be changed at any time by moving rows in this table; each of
those phases needs only phases 3 and 4 before it.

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

## Where the rules are

This file and everything it names are under `docs/prompt/` in the project.

| File | Holds | Read |
| --- | --- | --- |
| `rules.md` | Common rules, the local web server, and the one-phase workflow | Always, at the start of every phase |
| `phases/phase-NN-*.md` | One phase: what to build, its new tables, its acceptance list | Only the phase being built |
| `decisions.md` | Choices that need your yes or no, each with a default, and what you must do yourself | Only when a phase points there |
| `CHANGELOG.md` | What each finished phase built and left open, a short section each | At the start of a phase |

To change a rule for every phase, edit `rules.md`; for one phase, its file. Never copy a rule
into two places.
