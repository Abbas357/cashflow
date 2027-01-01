# Clinic

## Main actions

- [ ] New account, Clinic, "Test". In the walkthrough: doctor "Dr Ayesha", 40% share, service "Consultation" 1,000.
- [ ] Services and fees: add "Test", 800, with No share.
- [ ] New visit "Ali Raza", both services, discount 300, paid 1,000, recorded in a cash book. Token 1, charged 1,500, 500 owed.
- [ ] The cash book has Cash In 1,000, "Clinic: Ali Raza, Dr Ayesha".
- [ ] Receive payment 500 from Ali: nothing is owed.
- [ ] Doctors and shares: Dr Ayesha 333.33. Pay doctor 333.33: nothing is left to pay.
- [ ] New visit "Sara Ahmed", 1,000, paid in full: Token 2.
- [ ] Add a cost 200, "Gloves", from the cash drawer.
- [ ] Close the day: write down the cash it expects. It is what came in, less the cost and the doctor's money if that was cash.
- [ ] Ali Raza again: the app offers the patient from before, with the last visit.

## Costs in a cash book too

Run `0032_cash_book_links.sql` in Supabase first.

- [ ] Add a cost of 800, "Gloves", with Also record as Cash Out on. The cash book has Cash Out 800, "Clinic: Gloves", and the row in Costs says where its line is.
- [ ] Edit it to 850: the line is 850. Delete it: the line is gone.
- [ ] Pay a doctor 1,000 with it on: Cash Out 1,000 with the doctor's name. Take it back: the line is gone.

## Paper

- [ ] The slip of a visit: PDF sent. Clinic name, token, services and what is paid are on it.
- [ ] Print it. Reports, any one: PDF sent.

## No connection, and shared

- [ ] No connection: New visit "Omar", 1,000. It is there after a restart, and arrives on B.
- [ ] View only: on B there is no New visit, Receive payment, Pay doctor or Close the day.

## Only a phone shows

- [ ] Name: pick a patient from the phone's contacts.
- [ ] A visit with the next one tomorrow: one reminder, tomorrow at 10:00. Its tap with the app closed opens this account.
- [ ] Remind about the next visit: WhatsApp opens on the right number.
- [ ] Ten visits in a row: the list scrolls smoothly and Save visit is never under the keyboard.

## Known

- [ ] Known: visits taken offline on two phones take their place in the day when both are online, so a token number can move by one.
