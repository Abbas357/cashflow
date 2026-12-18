# Phase 11: Fee Collection

Goal: an academy, tuition centre or gym sees who has paid this month and who has not, and
reminds the ones who have not in a few taps.

Built on the monthly dues system and the PDF receipt from Phase 10, and on people, reminders
and Send a reminder from Phase 4 (see `CHANGELOG.md`). Reuse them; do not copy them.

### 11.1 Setting one up

- Groups (a class, a batch, a membership plan), each with a name and a default monthly fee.
- Members or students: name, phone (theirs or a parent's), group, monthly fee (the group's by
  default), and joining date. Added one by one, or several at once by pasting a list of names.
- One-time charges (admission, exam fee, a uniform) can be added to a member.

### 11.2 The main screen

- This month for every member: Paid, Part paid, Not paid, Overdue.
- Filter by group and by status; search by name.
- Totals: expected this month, collected, outstanding, and arrears.
- **Collect fee** and **Add member** as the main buttons.
- Phone: the list with its filters. Desktop and web: groups on the left, members in the
  middle, the chosen member's month-by-month grid and history on the right.

### 11.3 Collect fee

- Amount and date, for one month or several at once; a payment covers the oldest unpaid month
  first, and one-time charges can be included.
- A receipt as PDF.

### 11.4 Over time

- A month-by-month grid per member.
- A discount or a different fee for one member, from a chosen month.
- A group's fee can change from a chosen month, for everyone on the default.
- A member leaving keeps their history and stops owing from the month after.

### 11.5 Reminders

- To me on the due day with how many have not paid.
- **Send a reminder** to everyone who has not paid, one after another, through WhatsApp or
  text message, each with the message already written with their name and amount.

### Key tables

All new: `fee_groups`, `fee_members` (person, group, fee, joined, left), `fee_changes` (member
or group, new amount, from which month), `fee_charges` (member, what, amount), `fee_payments`
(member, amount, date). People come from the `people` table of Phase 4.

### Acceptance criteria

- [ ] A member who joined mid-year owes nothing for months before they joined.
- [ ] Paying three months at once marks three months paid.
- [ ] A one-time charge shows as owed until paid and appears on the receipt.
- [ ] A member with a discount owes the lower fee from the chosen month only.
- [ ] Filtering to "Not paid" in one group lists exactly those members.
- [ ] Send a reminder walks through every unpaid member with the right name and amount.
- [ ] The monthly dues code is shared with Rent and Tenants, not duplicated.
- [ ] Tests cover dues from the joining date, several months at once, and discounts.
- [ ] Existing accounts and the Expense Tracker are unchanged (rule 1).
