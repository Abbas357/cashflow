# Rent and Tenants

## Main actions

- [ ] New account, Rent and Tenants, "Test". In the walkthrough: "Flat 2", "Sara Ahmed", 20,000 a month.
- [ ] Edit the tenant: due every month on the 1st, moved in on the 1st, two months ago. 60,000 is owed, for three months.
- [ ] Collect rent 30,000. The receipt says the first month is paid and the second in part (10,000).
- [ ] Still owed 30,000. Expected 20,000, Collected 30,000, Outstanding 20,000, Arrears 10,000.
- [ ] Month by month: one month green, one part paid, one late.
- [ ] Change the rent to 22,000 from next month. What is owed is still 30,000.
- [ ] Add a cost of 1,500, "Repair". What it earns this year: 28,500 (30,000 less 1,500) if the payment is of this year.
- [ ] Tenant leaving, today, then take it back: the tenant is there again and owes 30,000.

## In a cash book too

Run `0032_cash_book_links.sql` in Supabase first.

- [ ] Collect rent 5,000 with Also record as Cash In on, in Test two. The receipt says "Also a Cash In line in Test two.", and the cash book has Cash In 5,000 with the tenant and the month.
- [ ] Delete that payment: the question says the line goes too, and it is gone from the cash book.
- [ ] Add a cost of 700 with Also record as Cash Out on. The cash book has Cash Out 700. Delete the cost: the line is gone.
- [ ] Collect 1,000 with it on, and delete the line in the cash book. The payment stays, and says that the line was deleted there.
- [ ] Collect 1,000 with it off: nothing is written in the cash book.

## Paper

- [ ] Reports, Arrears: PDF sent.
- [ ] Open the payment, Send the receipt: it opens in WhatsApp with the tenant, the unit and the months.
- [ ] Print the receipt.

## No connection, and shared

- [ ] No connection: Collect rent 5,000. It is there after a restart, and arrives on B.
- [ ] View only: on B there is no Collect rent, Add tenant or Tenant options that change anything.

## Only a phone shows

- [ ] Name: pick the tenant from the phone's contacts.
- [ ] Send a reminder: WhatsApp opens on the right number, with the months and the amount.
- [ ] Set the due day to three days from now, for a tenant who has paid up: a reminder comes at 10:00 (set it before that).
- [ ] Tap it with the app closed: this account opens.

## Known

- [ ] Known: deleting a tenancy or a unit leaves its lines in the cash book, and the question says so.
- [ ] Known: the reminder comes three days before, with no setting for it.
