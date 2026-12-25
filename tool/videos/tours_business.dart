part of '../../test/screenshots_test.dart';

final _Tours _businessTours = {
  AccountType.shop: (() => _seed(shop: true), _shopTour),
  AccountType.fees: (() => _seed(fees: true), _feesTour),
  AccountType.staff: (() => _seed(staff: true), _staffTour),
  AccountType.project: (() => _seed(project: true), _projectTour),
  AccountType.invoices: (() => _seed(invoices: true), _invoicesTour),
  AccountType.bookings: (() => _seed(bookings: true), _bookingsTour),
  AccountType.clinic: (() => _seed(clinic: true), _clinicTour),
  AccountType.bus: (() => _seed(bus: true), _busTour),
  AccountType.tailor: (() => _seed(tailor: true), _tailorTour),
  AccountType.instalments: (() => _seed(instalments: true), _instalmentsTour),
  AccountType.rent: (() => _seed(rent: true), _rentTour),
};

Future<void> _rentTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.rent,
    card: 'The rent of every house, flat or shop, month by month',
    opening: 'This is Rent and Tenants. It keeps the rent of every house, flat or shop, month by month.',
  );
  await t.fresh('Rented property');
  await t.say('It is empty at first. Press Add a tenant.', press: find.text('Add a tenant'));
  await t.say('Type what you call the place, such as Flat 2.', typed: [(_field('Unit'), 'Flat 2')]);
  await t.say('Type the name of the tenant, and a phone number.', typed: [(_field('Name'), 'Kamran Shah'), (_field('Phone (optional)'), '0300 0000000')]);
  await t.say('Then the monthly rent, and the day it is due.', typed: [(_field('Monthly rent'), '15000')]);
  await t.say('If you hold an advance, write it here.', typed: [(_field('Advance or security held (optional)'), '30000')]);
  await t.say('Press Add tenant to save it.', press: _inside(TenantFormPage, _button('Add tenant')));
  await t.say('Here is your first tenant. When they pay, press Collect rent.', press: _button('Collect rent'));
  await t.say('Type what you received. A part is fine too.', typed: [(_inside(CollectFormPage, find.byType(TextField)).first, '15000')]);
  await t.say('Press Collect rent to save it.', press: _inside(CollectFormPage, find.byType(DebtButton)));
  await t.settle(10);
  await t.say('The receipt is ready. Print it, or send it on WhatsApp.');
  await t.close();

  await t.later();
  await t.say('Press Overdue to see who is late, and what they owe.', press: find.textContaining(RegExp(r'^Overdue \d')));
  await t.tap(find.textContaining(RegExp(r'^All \d')));
  await t.say('Below is the month: rent expected, collected, and still to come.', area: t.totals('Expected'));
  await t.say('Press a tenant to open their page.', press: find.text('Shop 3'));
  await t.say('Is someone late? Press Send a reminder.', press: find.text('Send a reminder'));
  await t.say('The message is already written. You only send it.');
  await t.close();
  await t.say('Every month has its colour. Green is paid, and red is late.', mark: t.block(find.text('Month by month')));
  await t.bottom();
  await t.say('Write down repairs, and see what the place really earns.', mark: t.block(find.text('What it earns')));
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('Tenant options'));
  await t.say('Change the rent when it goes up. Tenant leaving is for when they move out.', marks: [find.text('Change the rent'), find.text('Tenant leaving')]);
  await t.close();
  await t.back();
  await t.reports('There are three: Collection, Arrears and Units.', [
    ('/report/rent-collection', 'Collection shows every month: the rent due, received, and still owed.'),
    ('/report/rent-arrears', 'Arrears shows who owes you, how much, and for how long.'),
    ('/report/rent-units', 'Units shows which places are let, which are empty, and the rent of each.'),
  ]);
  await t.printed();
}

Future<void> _shopTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.shop,
    card: 'Sell, take the money, and count the stock',
    opening: 'This is Shop. It sells your products, takes the money, and counts the stock for you.',
  );
  Future<void> tab(ShopTab to) async {
    tester.widget<ShopTabBar>(find.byType(ShopTabBar)).controller.index = to.index;
    await t.settle();
  }

  await t.fresh('Corner Store');
  await t.say('It is empty at first. Press Add a product.', press: find.text('Add a product').first);
  await t.say('Type its name.', typed: [(_field('Name'), 'Bread large')]);
  await t.say('Type the price you sell it for.', typed: [(_field('Selling price'), '180')]);
  await t.say('Then how many you have.', typed: [(_field('In stock now'), '20')]);
  await t.say('Press Add product to save it.', press: find.text('Add product').last);
  await t.say('Here is your first product. Press it to sell it.', press: find.text('Bread large').first);
  await t.say('The ticket counts everything. Open it.', press: find.textContaining(RegExp(r'\d+ items?')).last);
  await t.say('Press Charge to take the money.', press: find.byType(ChargeButton).last);
  await t.say('Type the cash received, and it shows the change.', typed: [(_field('Cash received'), '500')]);
  await t.say('Credit is for a customer who pays later.', mark: find.text('Credit'));
  await t.say('Then press Done.', press: find.text('Done'));
  await t.say('The sale is saved, and the receipt is ready to send or print.');
  await t.wait();

  await t.later();
  await t.say('Scan a barcode, with the camera or a scanner.', mark: find.byTooltip('Scan with the camera'));
  await t.say('This menu has more.', press: find.byTooltip('More'));
  await t.say('Quick sale is for something with no product. Close the till counts the cash.', marks: [find.textContaining('Quick sale'), find.textContaining('the till')]);
  await t.close();
  await tab(ShopTab.products);
  await t.say('Products is your stock. When new stock comes, press Restock.', mark: find.byTooltip('Restock'));
  await tab(ShopTab.sales);
  await t.say('Sales has every sale. Press one to open it.', press: find.textContaining('Tea 950g, Biscuits'));
  await t.say('Send the receipt again, take a return, or undo the sale.');
  await t.close();
  await tab(ShopTab.customers);
  await t.say('Customers shows who owes you, and the suppliers you owe.');
  await tab(ShopTab.overview);
  await t.say('Overview shows how the shop is doing: sales, profit and best sellers.');
  await t.reports('A shop has three: Sales, Stock and Customer dues.', [
    ('/report/shop-sales', 'Sales shows what was sold, and the profit.'),
    ('/report/shop-stock', 'Stock shows what is on the shelf, and what is low.'),
    ('/report/shop-dues', 'Customer dues shows who bought on credit, and owes you.'),
  ]);
  await t.printed();
}

Future<void> _feesTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.fees,
    card: 'Monthly fees of an academy, a tuition centre or a gym',
    opening: 'This is Fee Collection, for the monthly fees of an academy, a tuition centre or a gym.',
  );
  await t.fresh('City Academy');
  await t.say('It is empty at first. Press Add a member.', press: find.text('Add a member'));
  await t.say('First their group: a class, a batch or a plan, with its monthly fee.', typed: [(_field('Group'), 'Class 5'), (_field('Monthly fee of the group'), '2500')]);
  await t.say('Then the name of the member.', typed: [(_field('Name'), 'Kamran Shah')]);
  await t.say('Many members? Paste a list.', mark: find.text('Paste a list'));
  await t.say('Press Add member to save it.', press: _inside(MemberFormPage, _button('Add member')));
  await t.say('Here is your first member. When they pay, press Collect fee.', press: _button('Collect fee'));
  await t.say('Take one month, several months, or a part.', press: _inside(FeeCollectPage, find.text('2 months')));
  await t.say('Press Collect fee to save it.', press: _inside(FeeCollectPage, find.byType(DebtButton)));
  await t.say('The receipt is ready to print, or to send.');
  await t.close();

  await t.later();
  await t.say('Press a group to see only its members.', press: find.descendant(of: find.byType(ChoiceChip), matching: find.textContaining(RegExp(r'^Class 6 '))));
  await t.tap(find.textContaining('All groups'));
  await t.say('Press a member to open their page.', press: find.text('Omar Farooq'));
  await t.say('Every month has its colour. Green is paid, and red is late.', mark: t.block(find.text('Month by month')));
  await t.say('Add a charge, such as admission or an exam fee.', mark: find.textContaining('Add a charge, such'));
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('Member options'));
  await t.say('Change the fee, move to another group, or mark the member as leaving.');
  await t.close();
  await t.back();
  await t.say('Remind everyone who is late, one after another.', press: find.textContaining('Send a reminder to'));
  await t.say('Each message is already written. Send it, or skip to the next.');
  await t.tap(find.text('Stop'));
  await t.reports('There are three: Collection, Unpaid and By group.', [
    ('/report/fees-collection', 'Collection shows the fees due and received, month by month.'),
    ('/report/fees-unpaid', 'Unpaid shows who owes, and how much.'),
    ('/report/fees-by-group', 'By group compares your classes or batches.'),
  ]);
  await t.printed();
}

Future<void> _staffTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.staff,
    card: 'What each person is paid, with advances and absent days',
    opening: 'This is Staff and Salary. It works out what each person is paid.',
  );
  await t.fresh('Bakery staff');
  await t.say('It is empty at first. Press Add an employee.', press: find.text('Add an employee'));
  await t.say('Type the name, and the work they do.', typed: [(_field('Name'), 'Asif Raza'), (_field('Role (optional)'), 'Baker')]);
  await t.say('Type the salary. It can be monthly, or a daily wage.', typed: [(_field('Monthly salary'), '32000')]);
  await t.say('Press Add employee to save it.', press: _button('Add employee'));
  await t.say('Money before pay day? Press Give advance.', press: _button('Give advance'));
  await t.say('Type the advance. It comes off the pay by itself.', typed: [(_field('Advance given'), '5000')]);
  await t.say('Press Give advance to save it.', press: _inside(AdvancePage, find.byType(DebtButton)));
  await t.wait();

  await t.later();
  await t.say('Press a person to open their page.', press: find.text('Imran Ali'));
  await t.say('Write down days absent, a bonus or a deduction.', marks: [find.text('Add bonus'), find.text('Add deduction'), find.text('Days absent')]);
  await t.say('On pay day, press Pay salary.', press: _inside(EmployeePane, _button('Pay salary')));
  await t.say('The amount is filled in. Press Pay salary to save it.', press: _inside(PaySalaryPage, find.byType(DebtButton)));
  await t.say('The salary slip is ready to print, or to send.');
  await t.close();
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('Employee options'));
  await t.say('Give a raise, or mark the person as leaving.');
  await t.close();
  await t.back();
  await t.say('Pay everyone pays all the salaries in one go.', mark: find.textContaining('Pay everyone'));
  await t.reports('There are two: Payroll and Advances.', [
    ('/report/staff-payroll', 'Payroll shows the salary, bonus, deductions and what was paid.'),
    ('/report/staff-advances', 'Advances shows who took how much, and what is left.'),
  ]);
  await t.printed();
}

Future<void> _projectTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.project,
    card: 'What one job costs, and what the client has paid',
    opening: 'This is Project. It follows one job: what it costs, and what the client has paid.',
  );
  await t.fresh('House renovation');
  await t.say('It is empty at first. Press Set up the project.', press: find.text('Set up the project'));
  await t.say('Type the client and the price you agreed.', typed: [(_field('Name'), 'Bilal Ahmed'), (_field('Price agreed with the client'), '850000')]);
  await t.say('Then what you plan to spend, heading by heading.', typed: [(_field('Planned').first, '300000')]);
  await t.say('Press Start the project.', press: _button('Start the project'));
  await t.say('Here is your job. Spent money on it? Press Add cost.', press: _button('Add cost'));
  await t.say('Type the amount, and choose the heading.', typed: [(_field('Amount spent'), '18000')]);
  await t.tap(find.widgetWithText(ChoiceChip, 'Materials'));
  await t.say('Press Save cost.', press: _button('Save cost'));
  await t.say('The client paid? Receive payment works the same way.', mark: _button('Receive payment'));

  await t.later();
  await t.say('On top: the price, what was spent, and the profit so far.');
  await t.say('Each heading has its own budget. You see where it goes over.', mark: t.block(find.text('Materials').first));
  await t.bottom();
  await t.say('Every cost and payment is in the history.');
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('More'));
  await t.say('Change the price for more work, or mark the job finished.', marks: [find.text('Change the price'), find.text('Mark finished')]);
  await t.close();
  await t.say('The statement is for the client.', press: find.byTooltip('Statement for the client'));
  await t.say('It shows the price and the payments, but not your costs.');
  await t.back();
  await t.reports('There are two: Budget and Profit.', [
    ('/report/project-budget', 'Budget shows what was planned and spent.'),
    ('/report/project-profit', 'Profit shows the price, the costs, and what is left for you.'),
  ]);
  await t.printed();
}

Future<void> _invoicesTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.invoices,
    card: 'Bills for your customers, and who has not paid yet',
    opening: 'This is Invoices. It makes bills for your customers, and shows who has not paid yet.',
  );
  await t.fresh('Studio bills');
  await t.say('It is empty at first. Press Make an invoice.', press: find.text('Make an invoice'));
  await t.say('Type the customer.', typed: [(find.byType(TextField).first, 'Sana Textiles')]);
  await t.say('Type what it is for.', typed: [(_field('Line 1: what'), 'Logo design')]);
  await t.say('Type the price.', typed: [(_field('Unit price').first, '25000')]);
  await t.on(_field('Discount'));
  await t.say('Add more lines, a discount or tax.');
  await t.say('Press Issue invoice, or save it as an estimate.', press: find.text('Issue invoice'));
  await t.say('Here is your first invoice. Press it to open it.', press: find.text('Sana Textiles').first);
  await t.say('Send it, print it, or save it as a PDF.', marks: [find.text('PDF'), find.text('Send')]);
  await t.say('Not paid in time? Send a reminder.', mark: find.text('Send a reminder'));
  await t.back();
  await t.say('The customer paid? Press Receive payment.', press: _button('Receive payment'));
  await t.say('Type what you received. A part is fine too.', typed: [(_field('Amount received'), '10000')]);
  await t.say('Press Receive payment to save it.', press: _button('Receive payment'));
  await t.close();

  await t.later();
  await t.say('On top is what customers owe you, then every invoice.');
  await t.say('This menu has the rest.', press: find.byTooltip('More'));
  await t.say(
    'Business details go on every invoice. Customers has a page for each.',
    marks: [find.text('Business details'), find.text('Customers')],
  );
  await t.close();
  await t.reports('There are four: Sales, Outstanding, By customer and Tax.', [
    ('/report/invoices-sales', 'Sales shows what you billed and received, month by month.'),
    ('/report/invoices-outstanding', 'Outstanding shows what is not paid, and how late it is.'),
    ('/report/invoices-by-customer', 'By customer shows who buys the most, and who owes.'),
    ('/report/invoices-tax', 'Tax shows the tax you charged.'),
  ]);
  await t.printed();
}

Future<void> _bookingsTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.bookings,
    card: 'Anything you hire out by the day',
    opening: 'This is Bookings and Rentals, for anything you hire out: a hall, a car or chairs.',
  );
  await t.fresh('Raza Tent Service');
  await t.say('It is empty at first. Press Add what you hire out.', press: find.text('Add what you hire out'));
  await t.say('Type its name, the price for a day, and how many you have.', typed: [(_field('Name'), 'Chairs'), (_field('Rate a day'), '30'), (_field('How many'), '200')]);
  await t.say('Press Add.', press: find.text('Add').last);
  await t.say('For a customer, press New booking.', press: _button('New booking'));
  await t.say('Type the name, and choose the days.', typed: [(find.byType(TextField).first, 'Zainab Bibi')]);
  await t.say('Say how many. It shows what is free on those days.', typed: [(find.widgetWithText(TextField, '0').first, '50')]);
  await t.say('Press Book.', press: find.text('Book').last);
  await t.say('Here is your first booking.');

  await t.later();
  await t.say('Press a booking to open it.', press: find.text('Ali Raza').first);
  await t.say('Press Hand over when they take it. Later, mark it as returned.', mark: find.text('Hand over'));
  await t.say('The deposit is kept apart, until you give it back.', mark: t.block(find.text('Security deposit')));
  await t.top();
  await t.back();
  await t.say('The calendar shows every day at once.', press: find.byTooltip('Calendar'));
  await t.say('Press a day to see what is booked.');
  await t.back();
  await t.say('The customer paid? Press Receive payment.', mark: _button('Receive payment'));
  await t.reports('There are four: Bookings, Use, Dues and Deposits.', [
    ('/report/bookings-by-month', 'Bookings shows what was hired each month.'),
    ('/report/bookings-use', 'Use shows how often each thing goes out.'),
    ('/report/bookings-dues', 'Dues shows who has not paid in full.'),
    ('/report/bookings-deposits', 'Deposits shows what you hold, and what you gave back.'),
  ]);
  await t.printed();
}

Future<void> _clinicTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.clinic,
    card: 'Tokens for patients, and the fees of the day',
    opening: 'This is Clinic. It gives each patient a token, and counts the fees of the day.',
  );
  await t.fresh('City Care Clinic');
  await t.say('It is empty at first. Press Set up the clinic.', press: find.text('Set up the clinic'));
  await t.say('Type the name of the doctor, and their share of the fees.', typed: [(_field("Doctor's name"), 'Dr Ayesha Malik')]);
  await t.say('Then your services, and the fee of each.', typed: [(_field('Fee').first, '1500')]);
  await t.say('Press Start.', press: find.text('Start').last);
  await t.say('A patient comes in? Press New visit.', press: _button('New visit'));
  await t.say('Type the name of the patient.', typed: [(find.byType(TextField).first, 'Hamza Iqbal')]);
  await t.scroll(280);
  await t.say('Choose the doctor and the service. The fee is filled in.');
  await t.say('Press Save visit.', press: find.text('Save visit'));
  await t.say('Here is your first patient, with a token. Press it.', press: find.text('Hamza Iqbal').first);
  await t.say('Print the receipt, or send it.', mark: find.text('Receipt'));
  await t.back();

  await t.later();
  await t.say('Those who must come back today are here. You can remind them.', mark: t.block(find.textContaining('Due back today')));
  await t.say('Somebody pays later? Press Receive payment.', mark: _button('Receive payment'));
  await t.say('This menu has the rest.', press: find.byTooltip('More'));
  await t.say('Change the services, their fees, and the share of each doctor.', marks: [find.text('Services and fees').last, find.text('Doctors and shares').last]);
  await t.say('Write rent, wages and supplies under Costs.', mark: find.text('Costs').last);
  await t.say('In the evening, choose Close the day.', press: find.text('Close the day').last);
  await t.say('Count the drawer. It tells you if the money is right.');
  await t.close();
  await t.reports('There are four reports.', [
    ('/report/clinic-daily', 'Daily summary shows the patients and the money of each day.'),
    ('/report/clinic-doctors', "By doctor shows each doctor's patients, fees and share."),
    ('/report/clinic-services', 'By service shows what was done, and what it brought in.'),
    ('/report/clinic-dues', 'Patient dues shows who still owes.'),
  ]);
  await t.printed();
}

Future<void> _busTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.bus,
    card: 'The seats of each trip, with a ticket for every passenger',
    opening: 'This is Bus Fare. It sells the seats of each trip, with a ticket for every passenger.',
  );
  Finder seat(String n) => find.bySemanticsLabel(RegExp('^Seat $n,'));

  await t.fresh('Blue Sky Coaches');
  await t.say('It is empty at first. Press Set up the buses.', press: find.text('Set up the buses'));
  await t.say('Type where the bus goes, and the fare.', typed: [(_field('From'), 'Lahore'), (_field('To'), 'Multan'), (_field('Usual fare for one seat'), '1800')]);
  await t.say('Then the name of the bus, and its seats.', typed: [(_field('Name or number of the bus'), 'Coach 1'), (_field('Number of seats'), '40')]);
  await t.say('Press Save and start.', press: find.text('Save and start'));
  await t.say('To sell seats, press Add a trip.', press: find.text('Add a trip').last);
  await t.say('Choose the day and the time, and add it.', press: find.text('Add the trip'));
  await t.say('Here is your first trip. Open it.', press: find.text('10:00 AM').first);
  await t.say('Green seats are free. Press the one they want.', press: seat('5'));
  await t.say('Press Issue ticket, or Reserve to keep the seat.', press: _button('Issue ticket'));
  await t.say('Type the name. The fare is filled in.', typed: [(find.byType(TextField).first, 'Farah Naz')]);
  await t.say('Then press Issue ticket.', press: _button('Issue ticket'));
  await t.say('The ticket is ready to print, or to send.');
  await t.back();
  await t.back();

  await t.later();
  await t.tap(find.text('11:45 PM').first);
  await t.say('Press a red seat to change, move or cancel it.', mark: seat('7'));
  await t.say('Scan tickets as passengers get on.', mark: find.byTooltip('Scan tickets'));
  await t.say('This menu has the rest.', press: find.byTooltip('This trip'));
  await t.say('Print the passenger list. Later, write the costs and close.', marks: [find.text('Passenger list').last, find.text('Costs and close').last]);
  await t.close();
  await t.back();
  await t.reports('There are six reports.', [
    ('/report/bus-day', 'Day shows every trip of one day.'),
    ('/report/bus-destinations', 'Destinations shows where the passengers go.'),
    ('/report/bus-by-month', 'By month shows fares, costs and what is left.'),
    ('/report/bus-routes', 'Routes and buses shows which ones earn the most.'),
    ('/report/bus-coming', 'Coming days shows the seats already sold.'),
    ('/report/bus-dues', 'Dues shows the passengers who still owe.'),
  ]);
  await t.printed();
}

Future<void> _tailorTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.tailor,
    card: 'Measurements, orders and the day each one is ready',
    opening: 'This is Tailor. It keeps measurements, orders and the day each one must be ready.',
  );
  await t.fresh('Royal Tailors');
  await t.say('It is empty at first. Press Set up the shop.', press: find.text('Set up the shop'));
  await t.type_(_field('Shop name'), 'Royal Tailors');
  await t.say('Type your usual price, and press Start.', typed: [(_field('Price').first, '1800')]);
  await t.tap(find.text('Start').last);
  await t.say('For a customer, press New order.', press: _button('New order'));
  await t.say('Type the name of the customer.', typed: [(find.byType(TextField).first, 'Asad Khan')]);
  await t.tap(find.text('Add Asad Khan'));
  await t.say('Add a phone, and press Save customer.', typed: [(_field('Phone (optional)'), '0300 0000000')]);
  await t.tap(find.text('Save customer'));
  await t.say('Choose the garment.', press: find.widgetWithText(ActionChip, 'Kameez or kurta').last);
  await t.say('Take the measurements now, or later.', press: find.text('Take now'));
  await t.say('The picture shows where to measure. Press the numbers.', press: find.text('4').last);
  await t.tap(find.text('2').last);
  await t.say('Then Next, until all are done.', press: find.textContaining('Next: '));
  for (final inches in ['18', '40', '38', '22', '24', '16', '20', '12']) {
    for (final key in inches.split('')) {
      await t.tap(find.text(key).last);
    }
    await t.tap(find.textContaining('Next: '));
  }
  await t.tap(find.text('Save measurements'));
  await t.scroll(260);
  final day = tester.getRect(find.text('Delivery day'));
  await t.say('Choose the day it must be ready.', area: Rect.fromLTRB(8, day.top - 4, 392, day.bottom + 80));
  await t.scroll(700);
  await t.say('Type any advance, and press Save order.', press: find.text('Save order'));
  await t.wait();
  await t.say('Here is your first order.');
  await t.back();

  await t.later();
  await t.tap(find.text('Asad Khan').first);
  await t.say('Mark each step here, from cutting to ready.', mark: t.block(find.text('2 Kameez or kurta')));
  await t.top();
  await t.say('Receipt is for the customer, Work slip for the tailor.', marks: [find.text('Receipt').last, find.text('Work slip').last]);
  await t.say('When it is ready, send a reminder.', mark: find.text('Send a reminder'));
  await t.say('Collected? Press Deliver.', mark: _button('Deliver'));
  await t.back();
  await t.say('Receive payment is for money paid later.', mark: _button('Receive payment'));
  await t.reports('There are four reports.', [
    ('/report/tailor-orders', 'Orders shows the orders and money of each month.'),
    ('/report/tailor-work', 'Work shows what is still to be made, and by when.'),
    ('/report/tailor-garments', 'Garments shows what you sew the most.'),
    ('/report/tailor-dues', 'Dues shows who still has to pay.'),
  ]);
  await t.printed();
}

Future<void> _instalmentsTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.instalments,
    card: 'Who pays by instalments, what is due, and who is late',
    opening: 'This is Instalment Plans. It shows who pays by instalments, what is due, and who is late.',
  );
  await t.fresh('Khan Electronics');
  await t.say('It is empty at first. Press New plan.', press: find.text('New plan').first);
  await t.say('I collect is for what you sold. I pay is for what you bought.', marks: [find.text('I collect').last, find.text('I pay').last]);
  await t.say('Type the name. You can add guarantors too.', typed: [(_field('Name'), 'Kamran Shah')]);
  await t.say('Type the price, and the advance.', typed: [(_field('Instalment price'), '60000'), (_field('Advance paid now (optional)'), '12000')]);
  await t.say('Every month or every week? Then how many instalments.', typed: [(_field('How many'), '12')]);
  await t.scroll(170);
  await t.say('The due days are worked out. Press one to change it.');
  await t.say('Press Save the plan.', press: _button('Save the plan'));
  await t.wait();
  await t.say('Here is your first plan. When they pay, press Receive payment.', press: _button('Receive payment'));
  await t.say('Type the amount. The oldest instalment is paid first.', typed: [(_field('Amount received'), '4000')]);
  await t.say('Press Receive payment to save it.', press: _button('Receive payment'));
  await t.say('The receipt is ready to send, print or save.');
  await t.close();

  await t.later();
  await t.say('Late ones come first. Remind them all, one after another.', mark: find.textContaining('Remind late'));
  await t.say('Press a plan to open it.', press: find.text('Ali Raza').first);
  await t.say('Print the agreement to sign, or send the statement.', marks: [find.text('Agreement'), find.text('Statement')]);
  await t.say('Did something change? Press Change.', press: find.text('Change'));
  await t.say('Finish early with a discount, move the days, or stop the plan.');
  await t.close();
  await t.back();
  await t.reports('There are four: Collection, Late, Coming months and Plans.', [
    ('/report/instalments-collection', 'Collection shows what came in, month by month.'),
    ('/report/instalments-late', 'Late shows who is behind, and by how much.'),
    ('/report/instalments-coming', 'Coming months shows what will come in.'),
    ('/report/instalments-plans', 'Plans shows every plan, and what is left on it.'),
  ]);
  await t.printed();
}
