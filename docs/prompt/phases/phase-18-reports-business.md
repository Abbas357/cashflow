# Phase 18: Reports for the business account types

Goal: Shop, Rent and Tenants, Fee Collection, Staff and Salary, and Project each have their own
pages under Reports in the menu.

Decision 14 in `decisions.md` lists the reports and applies. Everything in section 17.1 of
`phase-17-reports-personal.md` holds here too: read that section, and reuse what Phase 17
built (the report shape, the shared PDF builder, the address pattern). No new table, no change
to the local database version, no migration.

### 18.1 The reports

| Type | Report | Shows |
| --- | --- | --- |
| Shop | Sales | By day and by month: sales, discounts, and profit where a cost is known |
| Shop | Stock | What is low or out, and the value of the stock |
| Shop | Customer dues | Who owes, how much, since when |
| Rent and Tenants | Collection | Month by month: expected, collected, outstanding |
| Rent and Tenants | Arrears | Tenants who owe, how much, since when |
| Rent and Tenants | Units | Let and empty, and the rent of each |
| Fee Collection | Collection | Month by month: expected, collected, outstanding |
| Fee Collection | Unpaid | Members who owe, how much, since when |
| Fee Collection | By group | Each group's members, fees due and paid |
| Staff and Salary | Payroll | A month: each employee's earned, bonus, deduction, advance, paid, left |
| Staff and Salary | Advances | What each employee still owes back |
| Project | Budget | Each heading: planned, spent, left or over |
| Project | Profit | Agreed, received, still to come, spent, profit so far, expected profit |

- A Shop also keeps the five cash book reports for its cash book.
- Where a type already has the same thing (a Shop's Overview tab, a Project's Statement and
  Summary PDF, a salary slip), the report links to it and does not build it a second time.

### Acceptance criteria

- [x] Each of the five types shows its reports under Reports, and only its own.
- [x] Every total on a report equals the same total on the account's own screen. Tests cover
      any figure added to a book.
- [x] Every report saves as a PDF and prints, and fits a phone and a computer, light and dark.
- [x] A refresh on a report's address reopens it.
- [x] No table, database version or migration was added, and an account made before this phase
      opens and syncs as before.
- [ ] `main.dart.js` has not grown: the reports load with their type.
      Open: every report page is in its type's part (none of their text is in `main.dart.js`),
      but `main.dart.js` grew 4,233 bytes: the 13 menu entries, which the menu needs before a
      type is loaded, and the compact More menu asked for during the phase.
