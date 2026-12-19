# Phase 5: Shop (point of sale)

Goal: a shopkeeper sells from a phone or a computer in a few taps or one scan, and always knows
what was sold and what is running out.

This is the screen that must look the best in the app. Use the `frontend-design` skill before
laying it out, for the web and for the phone.

### 5.1 Catalogue

- Categories with a name and a colour.
- Products with name, category, selling price, cost price, barcode, unit (piece, kg, litre,
  pack), stock on hand and minimum stock. A photo is optional.
- Add, edit, and remove products and categories; a removed product stays on old sales.

### 5.2 The sell screen

- Tap products or scan barcodes to fill a ticket.
- On the ticket: change quantities, remove lines, add a discount, see the total, press
  **Charge**. Charge asks for the cash received and shows the change to give back.
- Quick category sale: tap a category and type an amount, for shops that do not list products.
- Search products by name or barcode.
- A ticket in progress survives a refresh or the app being closed.

### 5.3 Barcode scanning

- The camera on phones and in the browser (`mobile_scanner` is already in the project).
- A USB or Bluetooth barcode scanner on desktop: it types the code and presses Enter, and the
  sell screen catches that wherever the cursor is.
- A known barcode goes straight onto the ticket; scanning it again adds one more.
- An unknown barcode offers to create the product with the code already filled in.
- An "instant sale" switch: each scan is recorded as a sale at once, with no Charge step.
- A beep or a short vibration confirms each scan.

### 5.4 Inventory

- Stock goes down with each sale and up with a restock (quantity, cost, optional supplier).
- Stock can be corrected by hand, with a reason.
- Stock is worked out from movements, not kept as one number that two devices could overwrite,
  so two phones selling at once both count.
- Low stock and out of stock alerts, measured against each product's minimum, and a list of
  what to reorder.

### 5.5 Overview

- Sales today, this week and this month; number of sales; profit (price less cost).
- Sales by category, best selling products, products low on stock.

### 5.6 Sales history

- Every sale with its lines, like a receipt; search by date or product.
- A receipt as PDF or print.
- Undoing a sale puts the stock back and removes its cash book line.

### 5.7 Layout

- Web and desktop: categories on the left, product grid in the middle, ticket on the right,
  with a strip of today's numbers on top. Keyboard friendly: search, quantities and Charge
  without the mouse.
- Phone: product grid, a ticket bar at the bottom ("3 items, total, Charge"), a scan button,
  and tabs for Sell, Products, Sales and Overview.

### 5.8 Cash book

- A shop account also has a cash book. Every sale adds a Cash In line to `entries`, and a
  restock with a cost can add a Cash Out line, so the existing reports, charts and PDF export
  work for shops. This writes ordinary rows; it does not change the table (rule 1).
- The cash book is a tab of the shop, where rent and other costs are added as Cash Out.

### 5.9 Added from research

The user asked for a full shop management account, after a look at shop apps people use
(Loyverse, Vyapar, Square, Odoo and the point of sale apps common in Pakistan), and to build it
straight away. These were added to the phase:

- Payment methods on each sale: cash, card, bank transfer, mobile wallet, and credit (pay
  later) for a customer, or part paid and the rest on credit.
- Hold a ticket and resume it later (F4), several at once.
- Returns of some items of a sale: stock goes back, cash is paid out as a Cash Out line, or
  the amount comes off what the customer owes.
- Sell loose goods by amount ("Rs 200 of sugar" works out the kg).
- A wholesale price per product and a Wholesale switch on the ticket.
- Shop details (address, phone, receipt footer) on receipts; a receipt can be printed, saved
  as PDF or sent as text (WhatsApp, a text message).
- Customers and suppliers with credit (khata): what each owes or is owed, payments in and out
  with their method, due dates with reminders, and Send a reminder.
- Stock bought from a supplier: several products in one purchase, paid now (a Cash Out line)
  or on credit.
- Expiry dates on stock received, an Expiring list, and the oldest stock sold first.
- Open and close the till: cash counted against cash expected, and the difference.
- More in the Overview: sales by payment method, by hour or day, by staff member, stock
  value, stock not sold in 30 days, and what customers owe.
- Barcode labels as a PDF, and a made-up barcode for goods that have none.
- Products to and from a CSV file.
- A cash book line written by the shop can only be changed in the shop, so stock and credit
  stay right.

### Key tables

All new: `shop_categories`, `shop_products`, `shop_sales`, `shop_sale_lines` (a copy of name,
price and cost at the time of sale), `shop_stock_moves` (restock, correction, with reason).
Added from research: `shop_settings` (shop details), `shop_purchases` (stock bought),
`shop_payments` (credit paid in or out) and `shop_shifts` (till open and close).

### Acceptance criteria

- [x] Scanning a known barcode twice puts one line with quantity 2 on the ticket.
- [x] Scanning an unknown barcode opens a new product with the code filled in.
- [x] Charging a ticket lowers the stock of each product by what was sold and adds one Cash In
      line for the total.
- [x] Undoing that sale restores the stock and removes the Cash In line.
- [x] A product at or under its minimum shows as low stock; at zero, out of stock.
- [x] Two devices selling the same product offline both count after sync.
- [x] A typed barcode followed by Enter (a USB scanner) adds the product on desktop. Tested
      with key events in the screenshot test; **not tried with a real scanner**.
- [x] The sell screen works at phone width and at desktop width, in light and dark. Seen as
      pictures from the cloud session (`shop_*` scenes), **not in a browser or on a phone**.
- [x] Tests cover ticket totals, discount, stock from movements, and undoing a sale.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
