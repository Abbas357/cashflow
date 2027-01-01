# Fee Collection

## Main actions

- [ ] New account, Fee Collection, "Test". In the walkthrough: "Class 5", 3,000 a month, "Ali Raza".
- [ ] Edit Ali Raza: joined on the 1st of last month. Due on the 1st: 6,000 is owed.
- [ ] Add member, Paste a list: "Sara Ahmed" and "Omar", Class 5, joined on the 1st of last month. Each owes 6,000.
- [ ] Delete Omar. Two members are left.
- [ ] On Ali's page add a charge: "Admission", 5,000, today. 11,000 is owed.
- [ ] Collect fee, 2 months and the charge: 11,000. The receipt has the two months and Admission.
- [ ] Expected 11,000, Collected 11,000, Outstanding 3,000, Arrears 3,000. 1 of 2 has paid.
- [ ] Change the group's fee to 3,500 from next month. What Sara owes is still 6,000.
- [ ] Delete the receipt: Ali owes 11,000 again. Collect it again.

## In a cash book too

Run `0032_cash_book_links.sql` in Supabase first.

- [ ] Collect a month and a charge with Also record as Cash In on. The cash book has one Cash In line of the whole receipt, with the member's name.
- [ ] Delete the charge: the line is lower by it. Delete the receipt: the line is gone.

## Paper

- [ ] Reports, Unpaid: PDF sent. Sara Ahmed 6,000.
- [ ] Send the receipt: it opens in WhatsApp. Print it.

## No connection, and shared

- [ ] No connection: Collect fee 3,000 from Sara. It is there after a restart, and arrives on B.
- [ ] View only: on B there is no Collect fee, Add member, New group or Add a charge.

## Only a phone shows

- [ ] Name: pick a member from the phone's contacts.
- [ ] With three members late: Send a reminder to all, one after another on WhatsApp. Coming back to the app offers the next one, and Skip and Stop work.
- [ ] Paste a list copied from WhatsApp or a spreadsheet: one member for each line.
- [ ] On the due day, at 10:00, one reminder says who has not paid. Its tap opens this account.

## Known

- [ ] Known: deleting a member leaves their lines in the cash book, and the question says so.
- [ ] Known: a report by group counts a member in the group they are in now.
