# Phase 22: Clinic

Goal: a doctor or a small clinic knows each day how many patients came, what was collected,
and what each doctor's share is.

A new Business account type. `rules.md`, "A phase that adds an account type", lists what every
such phase does. Decisions 15, 16 and 19 in `decisions.md` apply: this type keeps money, not
medical records. Reuses people, Send a reminder (Phase 4), the PDF receipt (Phase 10), costs
as in Rent (Phase 10) and the report shape (Phase 17); see `CHANGELOG.md`.

The type's code is `clinic`. In the grid: "Patients by day, fees collected and each doctor's
share".

### What it is not

- Not Fee Collection: that is the same members paying every month. Here each visit is charged
  on its day.
- Not Staff and Salary: a doctor paid a share per patient is here; anyone on a monthly salary
  is in a Staff and Salary account, and here that pay is only one line among the costs.
- Not a Shop: no medicines are sold and no stock is kept. A pharmacy is a Shop account.

### 22.1 Setting one up

- The clinic, for the top of a receipt: name, address, phone.
- Doctors: a name and how their share is worked out: a percent of what their patients are
  charged, a fixed amount per patient, or none (the owner).
- Services, each with a fee: consultation, follow up, dressing, injection, a test. A service
  says whether the doctor's share applies to it.

### 22.2 A visit

- The patient (a person: name, phone, optional age), found by name or phone when they have
  come before.
- The doctor, the services (fees filled in, can be changed for this visit), and a discount or
  a free visit with its reason.
- Paid now, in part, or owed.
- A token number: it runs from 1 each day for each doctor. It is worked out from the order of
  that day's visits and never stored, so two devices taking visits offline do not end with two
  of the same token after a sync.
- When the patient was last seen within the follow up days (a setting), the follow up fee is
  offered in place of the consultation fee.
- There is no field for a diagnosis, a prescription or a test result (decision 19).

### 22.3 The main screen

- Today: patients seen (in all and per doctor), collected, discounts, owed.
- Today's tokens in order, each Waiting or Seen; a tap marks one seen.
- **New visit** and **Receive payment** as the main buttons.
- Phone: today's numbers, then the tokens. Desktop and web: the tokens on the left, the chosen
  visit and the patient's earlier visits on the right.
- Another day can be opened and read.

### 22.4 Money

- Patients who owe, and **Receive payment** from them later; a payment covers the oldest
  visit owed first.
- A receipt as PDF for a visit: the token, the patient, the services, the discount, paid and
  owed. Print, save or send.
- The clinic's costs (rent, staff, supplies), to see what it really earns.
- Each doctor's share for a period by their rule, on what was charged after the discount;
  what was paid to them; what is still owed. **Pay doctor** records a payment to one.
- With the tick "Also record in a cash book" a payment from a patient also writes a Cash In
  line there (decision 16).

### 22.5 Closing the day

- Collected today by how it was paid (Shop's `PayMethod`), less the costs paid from the cash, gives
  the cash that should be in the drawer.

### 22.6 Coming back

- A visit can carry the date of the next one. I am reminded that morning, and **Send a
  reminder** tells the patient.

### 22.7 Reports

| Report | Shows |
| --- | --- |
| Daily summary | Each day of a month: patients, charged, discounts, collected, owed |
| By doctor | Each doctor: patients, charged, their share, paid to them, owed to them |
| By service | Each service: how many times, and the amount |
| Patient dues | Patients who owe, how much, since when |

### Key tables

All new, named from the code: `clinic_details`, `clinic_doctors` (name, share kind, share value), `clinic_services`
(name, fee, share applies), `clinic_visits` (person, doctor, date, token, discount, reason,
seen, next visit), `clinic_visit_lines` (service, fee), `clinic_payments` (visit, amount, date,
method, the cash book line if any), `clinic_costs` (what, amount, date, from the cash),
`clinic_payouts` (doctor, amount, date). People come from `people`.

### Acceptance criteria

- [x] 12 visits charged 1,000 each for a doctor on 40% give that doctor a share of 4,800.
- [x] A visit with a consultation of 1,000 and a test of 800, a discount of 300 and 1,000 paid
      shows 1,500 charged and 500 owed.
- [x] Token numbers start again at 1 each day, for each doctor.
- [x] A free visit counts as a patient, adds nothing to what was charged, and gives no share.
- [x] A doctor owed 4,800 and paid 3,000 is owed 1,800.
- [x] A day with 9,000 collected in cash and 1,200 of costs paid from the cash closes at 7,800.
- [x] A patient seen within the follow up days is offered the follow up fee.
- [x] No screen, table or PDF holds a diagnosis, a prescription or a test result, and the
      privacy policy lists patients' names and phone numbers.
- [x] Tests cover the totals, discounts, dues, each share rule, payouts and the day's closing,
      and the database upgrade.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
