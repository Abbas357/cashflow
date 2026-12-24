# Phase 23: Bus Fare

Goal: someone who runs buses sells the seats of each day's trips from a picture of the bus,
gives every passenger a proper ticket, and knows at night what each trip earned.

A new Business account type. `rules.md`, "A phase that adds an account type", lists what every
such phase does. Decisions 20 to 26 in `decisions.md` apply. Reuses people and Send a reminder
(Phase 4), `PayMethod` and the 80 mm roll receipt (Phase 5), "Also record in a cash book"
(Phase 8) and the report shape (Phase 17); see `CHANGELOG.md`.

The type's code is `bus`. In the grid: "Seats sold by day and trip, with a ticket for each
passenger".

### What it is not

- Not Bookings and Rentals: there a whole bus is hired out for a day. Here its seats are sold
  one by one. The two descriptions in the grid and the two Help topics say which is which.
- Not Staff and Salary: a driver's monthly pay is there. What the driver is given for one trip
  is a cost of that trip, here.
- A seat is sold for the whole trip, also when the passenger gets on or off on the way: it is
  not sold again for the rest of the road. Parcels are not kept.

### 23.1 Setting one up

- The company, for the top of a ticket: name, address, phone, and a footer ("Be at the stand 30
  minutes before").
- Buses: a name or number, the number plate, the class (typed, such as AC or Executive), what
  is on board (Wi-Fi, charging, meals), and an optional photo (decision 25). All but the name
  can be left out, and all that is typed prints on the ticket.
- Routes: from, to, the stops on the way, the usual fare and how long it takes.
- The timetable: a route, a bus, a time, and the weekdays it runs.

### 23.2 The seats of a bus

- Type the number of seats and choose how they stand: 2 and 2, 2 and 1, 1 and 1, or a van. The
  app works out the rows (45 at 2 and 2 is 10 rows of 4 and a back row of 5) and shows the bus
  at once.
- Tap a place to take a seat out (a door, a toilet, the conductor), put one in, or rename it.
  The number of seats is always in sight, and saving says so when it is not the number typed.
- Seats are numbered from the front, as 1, 2, 3 or 1A, 1B. The driver's side and the door's
  side are chosen, right or left.
- The style of the seats: Standard, Executive (wider, with a leg rest) or Sleeper (berths on a
  lower and an upper level, with a switch between the two), and their colour.
- A trip keeps its own copy of the seats as they were when it was made, so a later change to
  the bus never moves a seat that is sold.

### 23.3 The bus in 3D

This picture is what the type is remembered by: give it the care Phase 5 gave the sell screen.
How it is drawn is decision 21.

- The bus is seen from above and a little behind, its front at the top: the windscreen, the
  steering wheel on the driver's side, the door, the aisle, and the seats standing up from the
  floor.
- Each seat has a cushion, a back, arms and a headrest. Each face has its own flat shade of the
  seat's colour, light on top and dark at the side, over a small shadow. That gives the depth
  with no gradient (rule 6).
- A chosen seat lifts off the floor. Free, chosen, reserved, sold and boarded each have their
  own colour and also their own mark, so nothing is told by colour alone, with a small legend.
- A sold seat shows the passenger's initials. The pointer over it, or a touch and hold, shows
  the passenger.
- The lift is short, and there is none when the device asks for less motion. Only the seats
  that changed are drawn again: 60 seats must stay smooth on a cheap phone.
- Every seat is at least 44 px to tap on a phone 360 px wide; the bus scrolls. A screen reader
  says "Seat 12, window, free", and on a computer the arrow keys move between seats.
- Looked at in light and dark, with 14, 30, 45 and 60 seats, empty, half sold and full.

### 23.4 A day and its trips

- The main screen is one day: today first, arrows to the day before and after, and a calendar.
- The day's numbers: trips, seats sold out of all seats, collected, still to collect, costs,
  left.
- The trips by time: the time, the route, the bus, a bar of sold, reserved and free seats, and
  what was collected.
- A day with no trips yet offers those of the timetable; one tap adds them. The same timetable
  trip added on two devices is one trip (a stable id, as Grocery's month has).
- A trip can also be added by hand. Its fare, bus, driver and conductor (names, with an optional
  phone) can be changed for that trip alone.
- When another bus takes a trip, passengers keep the seats that exist in it too; the others are
  listed to be placed by hand.
- A trip is Open, Left, Closed or Cancelled. A cancelled trip lists its passengers, each to be
  moved to another trip or given the money back.

### 23.5 Selling a seat

- Tap one free seat or several, then **Issue ticket** or **Reserve**.
- The passenger: a name, and if wished a mobile number, an identity card number and an email.
  Someone who came before is found by name or phone.
- The identity card field takes letters, digits and dashes, up to 30, from any country, and
  refuses no pattern. Where the phone's country is Pakistan, 13 digits are shown as
  12345-1234567-1. The field is built once and Phase 24 uses it too.
- With several seats, each can carry its own passenger's name and card; without one it is under
  the ticket's name. A seat can be marked man or woman (decision 23).
- Where they get on and off (from the route's stops), the fare for each seat (filled in, can be
  changed), a discount, a note, and paid now in full, in part or not at all, by `PayMethod`.
- **Reserve** holds the seats unpaid until a number of minutes before the trip leaves (a
  setting, 30 at first). After that the seat shows as free, marked "Reservation ran out", and
  selling it cancels the reservation in the same step.
- A seat that is taken is never sold: the app refuses and says to whom it went.
- Two devices that each sell the same seat while offline cannot be refused. After the sync both
  tickets stay and the seat shows "Sold twice" with both passengers, until one of them is moved
  or cancelled.
- Later, on a ticket: **Receive payment**, **Change seat** (tap the new one), **Move to another
  trip**, mark boarded, and **Cancel**, with the money given back in whole or in part. What is
  kept stays as income.

### 23.6 The ticket

- It comes up as soon as it is issued, with the Cash Flow logo and name at its head, then: the
  company, address and phone; the ticket number; the bus (name, number plate, class, what is on
  board, and its photo when there is one); from and to; the day and the time; the seat numbers,
  large; the passenger and their mobile; the end of the identity card number (decision 22); the
  fare, discount, paid and balance; the footer; and a QR code.
- An unpaid reservation gives the same paper headed "Reservation, not paid", with the time it is
  held until.
- **Send as picture**, **Send as PDF**, **Print** (on A5 or an 80 mm roll) and **Save**. The
  first two open the phone's share sheet, WhatsApp among them (decision 24). WhatsApp then asks
  for the chat, because no app may choose it for a picture. A text of the ticket can still go
  straight to the passenger's own number, as receipts do today.
- A browser that cannot share a file downloads it and says so.
- Sending a paper as a picture or as a PDF is built once, for any paper. Phase 24 uses it.
- The picture, the PDF and the print show the same things. The PDFs of today have Latin letters
  only: a name typed in Urdu or another script must still read right, so such a PDF carries the
  drawn ticket in place of text.
- The ticket number comes from its id (`receiptNumber`), so two devices never give the same one.
  The QR code holds that number and nothing about the passenger.
- **Scan tickets** on an open trip marks each passenger boarded, with the camera scanner that
  the project has. A ticket of another trip or day is refused, and says which one it is for.

### 23.7 The money of a trip

- Costs of the trip: diesel, toll, driver and conductor, food, the stand's commission, repairs,
  other; each paid from the trip's cash or not.
- **Close the trip**: collected by how it was paid, given back, costs, what is left, and the
  cash that should be in hand.
- With the tick "Also record in a cash book", closing writes one Cash In line and one Cash Out
  line for the trip (decision 26). A closed trip cannot be changed; reopening it takes both
  lines away.

### 23.8 The passenger list

- A PDF of a trip for the driver and for a check on the road: the bus, the driver, the day and
  time, and each taken seat with its name, identity card number in full, mobile, and where they
  get on and off. Print, save or send.

### 23.9 On the screen

- Phone: the day's numbers and its trips. A trip opens the bus at full width, with a bar at the
  bottom ("3 seats, 4,500, Issue ticket"), and the form over it.
- Desktop and web: the trips on the left, the bus in the middle, and on the right the form for
  the chosen seats or the ticket of the seat that was tapped.
- **Issue ticket** and **Reserve** as the main buttons, with their keys as the other types have.

### 23.10 Reminders

- To me: on the morning of a trip that has seats reserved and not paid.
- **Send a reminder** to a passenger: the seat, the day, the time, where the bus leaves from and
  what is still to pay.

### 23.11 Reports

| Report | Shows |
| --- | --- |
| Day | A day's trips: seats, sold, collected, given back, costs, left |
| By month | Each day of a month: trips, seats sold, collected, costs, left |
| Routes and buses | For a period, each route and each bus: trips, how full, collected, costs, left |
| Dues | Passengers who have not paid in full, by trip |

### Key tables

All new, named from the code: `bus_settings` (the company, footer, minutes a reservation is
held), `bus_vehicles` (name, plate, class, on board, seats, style, colour, sides), `bus_photos`
(the small picture, apart so that a list never loads it), `bus_routes` (from, to, stops, fare,
length), `bus_timetable` (route, vehicle, time, weekdays), `bus_trips` (day, time, route,
vehicle, its copy of the seats, fare, driver, conductor, left, closed, cancelled, the cash book
lines if any), `bus_tickets` (trip, person, email and identity card number as given, on and off,
discount, note, reserved, cancelled), `bus_ticket_seats` (ticket, seat, fare, name, identity
card number, man or woman, boarded), `bus_payments` (ticket, amount, date, method, payment or
given back) and `bus_costs` (trip, what, amount, from the cash). People come from `people`,
which is not changed.

### Acceptance criteria

- [ ] 45 seats at 2 and 2 give 10 rows of 4 and a back row of 5; 30 at 2 and 1 give 10 rows
      of 3.
- [ ] On a trip of 45 seats at 1,500, a ticket for 3 seats with a discount of 500 is 4,000; with
      2,500 paid, 1,500 is still to collect and 42 seats are free.
- [ ] A seat that is sold or reserved cannot be sold again, and the app says who has it.
- [ ] A reservation that ran out frees its seat, and selling that seat cancels it.
- [ ] One seat sold offline on two devices shows "Sold twice" after the sync, with both
      passengers; moving one of them to another seat clears it.
- [ ] A ticket of 3,000 paid and cancelled with 500 kept gives 2,500 back, shows 500 as income
      and frees its seats.
- [ ] Changing the seats of a bus leaves the trips that were already made as they were.
- [ ] The timetable's trips added on two devices offline are there once after the sync.
- [ ] A trip with 60,000 collected and 22,000 of costs leaves 38,000. Closing it with the tick
      writes one Cash In of 60,000 and one Cash Out of 22,000; reopening it removes both.
- [ ] A ticket can be issued with a name alone. Mobile, identity card and email can be left out,
      and a card number from another country is accepted.
- [ ] The ticket as a picture, as a PDF and in print shows the Cash Flow logo, the company, the
      bus, the route, the day, the time, the seats, the passenger, paid and balance; with a bus
      photo and without one; and with a name in Urdu.
- [ ] No QR code holds a name, a phone number or a card number.
- [ ] The bus in 3D was looked at as 23.3 says, at phone and desktop width, light and dark.
- [ ] The privacy policy lists passengers, their identity card numbers and the bus photo.
- [ ] Tests cover the rows worked out from a number of seats, the ticket's totals, a seat
      refused, a reservation that ran out, a seat sold twice, a cancellation and the closing of
      a trip, and the database upgrade.
- [ ] Existing accounts and the Expense Tracker are unchanged (rule 1).
