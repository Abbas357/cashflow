# Phase 24: Tailor

Goal: a tailor finds any customer's measurements in seconds, takes new ones with a picture that
shows where each is measured, and always knows what is due, what is ready and who still owes.

A new Business account type. `rules.md`, "A phase that adds an account type", lists what every
such phase does. Decisions 20, 22, 24 and 27 in `decisions.md` apply, and decision 16 for money
received. Reuses people, reminders and Send a reminder (Phase 4), `PayMethod` (Phase 5), the
receipt (Phase 10) and the report shape (Phase 17); see `CHANGELOG.md`. The identity card field
and sending a paper as a picture are built once: take them from Phase 23 when it is Done, else
build them here as its file says (23.5 and 23.6 only).

The type's code is `tailor`. In the grid: "Customers' measurements, orders and delivery days".

### What it is not

- Not a Shop: no cloth is sold from stock. A tailor who also sells cloth keeps a Shop account
  beside it.
- Not Staff and Salary: helpers on a salary or a daily wage are there. Pay by the piece is in
  neither today.
- Not Invoices: the bill here comes from an order with its garments and delivery day.

### 24.1 Setting one up

- The shop, for the top of a receipt: name, address, phone, and a footer.
- Inches or centimetres, as the usual unit.
- Which garments are made here, from the starting list below, each with its usual price.

### 24.2 A customer

- A name, and if wished a mobile number, an identity card number and an email.
- Man, woman or child: this chooses the figure in the pictures.
- A customer number, the next free one, to write on the cloth and in the old paper book. Two
  devices that give the same number while offline are treated as Phase 19 treats invoices: both
  stay, the later is marked, and one tap gives it the next number.
- Search by name, phone or number.
- The customer's page: their latest measurements for each garment, their orders, and what they
  owe.

### 24.3 The measurements

- Each garment has its own list. The starting list, with the words tailors in Pakistan use
  (shown small beside the English where the phone's country is Pakistan):

| Garment | Measurements |
| --- | --- |
| Kameez or kurta | Length (lambai), shoulder (teera), chest (chhati), waist (kamar), hem width (ghera), sleeve (bazu), armhole, cuff, neck (gala) |
| Shalwar | Length, waist, width (ghera), rise (asan), bottom (paincha) |
| Trousers | Length, inside leg, waist, hip, thigh, knee, rise, bottom |
| Shirt | Length, shoulder, chest, waist, sleeve, cuff, neck |
| Waistcoat | Length, shoulder, chest, waist, neck |
| Coat or sherwani | Length, shoulder, chest, waist, hip, sleeve, cuff, across the back, neck |
| Women's suit | Length, shoulder, bust, waist, hip, hem width, sleeve, armhole, front neck depth, back neck depth, trouser length, bottom |
| Abaya or frock | Length, shoulder, bust, waist, hip, sleeve, hem width |

- Everything can be changed: a garment or a measurement added, renamed, hidden or put in another
  order. One that was added has no picture of its own, or takes one from the set.

### 24.4 A picture for each measurement

- Every measurement in the starting list has an SVG that shows where the tape goes, on the
  figure of that customer (man, woman or child; front or back).
- It is made of two SVG files laid over each other: the figure, quiet, and the tape line in the
  type's colour, with arrow ends for a length and a loop for a measurement around the body. So
  a figure is drawn once and a tape line is a small file. They live in `assets/tailor/`, are
  compiled as the type icons are, and are fetched on the web only when this type is opened.
- The figures wear plain fitted clothes and have no face (decision 27). Lines and figures read
  well in light and dark, with no gradient.
- Beside the picture, one line on how to take it: "Around the fullest part of the chest, under
  the arms, one finger loose."

### 24.5 Taking measurements

- Phone: one measurement at a time, its picture large above, the number below, Next and Back,
  and a strip of all of them to jump about. The figure stays still and only the tape line
  moves, so the eye follows it down the body.
- Desktop and web: the whole list on the left with a small picture in each row, and the large
  picture on the right, following the field the cursor is in. Enter goes to the next.
- Numbers are quick to enter: a pad with one tap for a quarter, a half and three quarters of an
  inch, or a decimal in centimetres. The other unit is shown beside it.
- Taken on the body, or from a garment the customer brought.
- The style, as chips for each garment that can be edited (collar or ban, cuff or open sleeve,
  pockets, round or straight hem, loose or fitted), and a note.
- A new set starts from the last one. The old set is never written over: each is kept with its
  date, and what changed since the last one is shown ("Waist 34, was 33").
- A measurement can be left empty. One far from the last (more than a fifth) is asked about
  once, and never refused.

### 24.6 An order

- The customer and the garments: which, how many, the price of each (filled in), whose
  measurements, the style, and the cloth (whose, how much, colour, an optional photo on the
  phone).
- An order keeps the measurements it was made with, also when new ones are taken later.
- The day it was taken, an optional trial day, the delivery day, and Urgent. While the delivery
  day is chosen, the app shows how many pieces are already promised for that day.
- A discount, and the advance paid now.
- Each garment is Taken, Cutting, Stitching, Ready or Delivered, moved on with one tap. The
  order is Ready when all of them are.
- **Deliver** says what is still to pay, and can receive it in the same step. Clothes can be
  given with a balance left; it stays owed.

### 24.7 The papers

- A receipt for the customer, with the Cash Flow logo and name at its head, then the shop, the
  order number, the customer and their number, the garments and prices, discount, paid, balance,
  the trial day and the delivery day. No measurements and no identity card number are on it.
- A work slip for the one who cuts and sews: the order number, the garment, every measurement,
  the style, the note and the delivery day, large enough to read on a table. No price, phone
  number or identity card number is on it.
- A customer's measurement card, when they ask for their own numbers.
- Each can be sent as a picture or a PDF, printed (A5 or an 80 mm roll) or saved.

### 24.8 The main screen

- Today: to deliver, late, trials, ready and not collected, and what is still to collect.
- The orders by delivery day, with a filter (All, Late, Today, This week, Ready, Delivered) and
  the search.
- **New order** and **Receive payment** as the main buttons, and **Take measurements** at the
  top.
- Phone: today's numbers, then the orders. Desktop and web: the orders on the left, the chosen
  order or customer on the right.

### 24.9 Money and reminders

- **Receive payment** on an order, or from a customer with several: the oldest first, and never
  more than is owed. A receipt each time.
- With the tick "Also record in a cash book" a payment also writes a Cash In line there
  (decision 16).
- To me: the day before a delivery or a trial and on the day, and while an order is late.
- **Send a reminder** to the customer: "Your clothes are ready", with the balance, or that the
  trial is tomorrow.

### 24.10 Reports

| Report | Shows |
| --- | --- |
| Orders | Month by month: orders and pieces taken, delivered, their value, received |
| Work | Pieces to make by delivery day and by state, late ones first |
| Garments | For a period, each garment: pieces and value |
| Dues | Customers who owe, how much, since when |

### Key tables

All new, named from the code: `tailor_settings` (the shop, unit, footer), `tailor_customers`
(person, number, man, woman or child, identity card number, note), `tailor_garments` (name,
price, order, hidden), `tailor_fields` (garment, name, picture, order, hidden), `tailor_sets`
(customer, garment, day, unit, body or garment, style, note), `tailor_values` (set, field,
value), `tailor_orders` (customer, taken, trial, delivery, urgent, discount, note, cancelled),
`tailor_items` (order, garment, how many, price, set, cloth, state, delivered) and
`tailor_payments` (order, amount, date, method, the cash book line if any). The starting
garments and fields take stable ids, so two devices that set up one account offline write the
same rows. People come from `people`, which is not changed.

### Acceptance criteria

- [ ] Every measurement in the starting list shows its own picture, on the right figure for a
      man, a woman and a child, looked at in light and dark at phone and desktop width.
- [ ] 40.5 inches reads as 40½, and as 102.9 cm in centimetres.
- [ ] A new set of measurements leaves the old one as it was, and shows what changed.
- [ ] An order made before a new set keeps the measurements it was made with.
- [ ] 2 kameez at 1,800 and 1 waistcoat at 2,500 with a discount of 100 are 6,000; an advance of
      2,000 leaves 4,000, and the clothes can be delivered with it still owed.
- [ ] A customer owing 4,000 on an older order and 3,000 on a newer one pays 5,000: the older is
      paid and the newer has 2,000 left.
- [ ] An order past its delivery day and not delivered shows Late by N days, and I am reminded.
- [ ] The work slip has no price, phone number or identity card number, and the receipt has no
      measurements.
- [ ] A customer can be saved with a name alone.
- [ ] A customer number given twice offline is marked after the sync, and one tap mends it.
- [ ] The privacy policy lists customers, their measurements and their identity card numbers.
- [ ] Tests cover the order's totals, payments oldest first, the units, the measurements an
      order keeps, late days, and the database upgrade.
- [ ] Existing accounts and the Expense Tracker are unchanged (rule 1).
