# Phase 20: Grocery and Ration

Goal: a household plans the month's ration, shops from the list, and sees what it cost against
the plan and against last month.

A new Personal account type. `rules.md`, "A phase that adds an account type", lists what every
such phase does. Decisions 15 and 18 in `decisions.md` apply. Reuses the report shape (Phase
17) and "Also record as Cash Out" (Phase 8); see `CHANGELOG.md`.

The type's code is `grocery`. In the grid: "The month's ration list, bought against a budget".

### What it is not

- Not the Expense Tracker: that keeps money in and out of every kind. This keeps a list of
  things with quantities and prices. The tick in 20.3 is the one link between the two, so a
  trip is never counted twice by the app; a person who ticks it does not also type the Cash
  Out by hand.
- Not Bills and Subscriptions: nothing here repeats by a due date.
- Not a Shop: nothing is sold and no stock at home is counted.

### 20.1 The household's items

- Each item: a name, a unit (Shop's `ShopUnit`: piece, kg, litre, pack), the usual quantity for a month, a
  category (staples, vegetables and fruit, dairy, meat, cleaning, other) and the last price
  paid for one unit.
- On set up a starter list of common items is offered; every item in it can be changed or
  removed, and it can be skipped.

### 20.2 The month's list

- A new month starts from the usual quantities and the latest prices, with a budget for the
  month. It never copies last month's ticks.
- An item can be added for this month only, and a quantity changed for this month only.
- The planned cost is each quantity at its latest price.

### 20.3 Shopping

- **Buy**: tick an item with the quantity bought and the price paid (filled in with the last
  price), the date and an optional shop. An item can be bought in parts over several trips.
- Something bought that was not on the list is added on the spot and shown as extra.
- On a phone, a shopping view: large rows by category, what is still to buy first, with the
  running total and what is left of the budget always in sight.
- With the tick "Also record as Cash Out" a trip's total also writes one Cash Out line in a
  cash book (decision 18).

### 20.4 The main screen

- The budget, spent so far, left or over, and how many items are bought out of how many.
- Still to buy, then bought, each grouped by category.
- **Buy** and **Add item** as the main buttons.
- Phone: the numbers, then the list. Desktop and web: the list on the left, the month's
  numbers and a bar per category on the right.
- Earlier months can be opened and read.

### 20.5 Prices

- Every purchase keeps its unit price. An item's page shows its price over time and the change
  since last month ("up 8%").
- Where shops were entered, the shop it was cheapest at.

### 20.6 With the family

- Sharing works as for every type: one person ticks at the shop, another sees it at home.
- Two people who each tick the same item while offline have both bought it: both purchases
  stay, and the item shows as bought over its planned quantity.
- **Send the list**: what is still to buy, as text, through WhatsApp or a text message.

### 20.7 Reports

| Report | Shows |
| --- | --- |
| This month | By category: planned, bought, the difference |
| Price changes | Items whose price moved, since last month and since three months ago |
| By month | Each month of a year: budget, spent, left or over |

### Key tables

All new, named from the code: `grocery_items` (name, unit, usual quantity, category, order),
`grocery_months` (month, budget), `grocery_lines` (month, item or a one-off name, planned
quantity, planned price), `grocery_purchases` (line, quantity, unit price, date, shop, the cash
book line if any).

### Acceptance criteria

- [x] 20 kg of flour planned at 120 is 2,400 planned. Buying 10 kg at 130 shows 1,300 spent,
      10 kg still to buy, and the price up 8%.
- [x] A budget of 30,000 with 31,500 bought shows over by 1,500.
- [x] A new month has the usual quantities and the latest prices, and nothing ticked.
- [x] An item bought that was not on the list counts in spent and shows as extra.
- [x] An item bought in two trips shows both, and is done when the planned quantity is reached.
- [x] Two people sharing the account see each other's ticks after a sync.
- [x] Tests cover planned and spent, parts, extras, the price change and the new month, and the
      database upgrade.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
