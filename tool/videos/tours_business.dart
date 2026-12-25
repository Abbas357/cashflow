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
  await t.say('This is the main screen. Every place you rent out is here, with its tenant.');
  await t.say('Press Overdue to see who is late, and what they owe.', press: find.textContaining(RegExp(r'^Overdue \d')));
  await t.say('Paid and Empty work the same way.');
  await t.tap(find.textContaining(RegExp(r'^All \d')));
  await t.say('Below is the month: rent expected, collected, and still to come.', area: t.totals('Expected'));
  await t.say('For a new tenant, press Add tenant.', press: _button('Add tenant'));
  await t.say('Type the name, and a phone number for reminders.', typed: [(_field('Name'), 'Kamran Shah'), (_field('Phone (optional)'), '0300 0000000')]);
  await t.say('Then the monthly rent, and the day it is due.', typed: [(_field('Monthly rent'), '15000')]);
  await t.say('If you hold an advance, write it here.', typed: [(_field('Advance or security held (optional)'), '30000')]);
  await t.close();
  await t.say('Press a tenant to see what they owe, and for which months.', press: find.text('Shop 3'));
  await t.say('When they pay, press Collect rent.', press: _inside(TenancyCard, _button('Collect rent')));
  await t.say('Type what you received. A part is fine too. The oldest month is paid first.', typed: [(_inside(CollectFormPage, find.byType(TextField)).first, '18000')]);
  await t.say('Press Collect rent to save it.', press: _inside(CollectFormPage, find.byType(DebtButton)));
  await t.settle(10);
  await t.say('The receipt is ready. Print it, or send it on WhatsApp.');
  await t.close();
  await t.say('Is someone late? Press Send a reminder.', press: find.text('Send a reminder'));
  await t.say('The message is already written. You only send it.');
  await t.close();
  await t.say('Every month has its colour. Green is paid, and red is late.', mark: t.block(find.text('Month by month')));
  await t.bottom();
  await t.say('Write down repairs and other costs, and see what the place really earns.', mark: t.block(find.text('What it earns')));
  await t.top();
  await t.tap(find.byTooltip('Tenant options'));
  await t.say('When the rent goes up, choose Change the rent.', press: find.text('Change the rent'));
  await t.say('Type the new rent and its first month. Earlier months keep the old rent.');
  await t.close();
  await t.tap(find.byTooltip('Tenant options'));
  await t.say('When a tenant moves out, choose Tenant leaving.', press: find.text('Tenant leaving'));
  await t.say('Give the advance back, keep it, or use it for the rent still owed.');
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

  await t.say('This is the main screen. Your products are here, ready to sell.');
  await t.say('Press a product to sell it. Press again for one more.', press: find.text('Bread large').first);
  await t.tap(find.text('Cola 1.5L').first);
  await t.top();
  await t.say('Or scan its barcode, with the camera or a scanner.', mark: find.byTooltip('Scan with the camera'));
  await t.say('In a hurry? Instant sells each scan at once.', mark: find.text('Instant'));
  await t.say('The ticket counts everything. Open it.', press: find.textContaining('items').last);
  await t.say('Change a quantity, choose the customer, or give a discount.');
  await t.say('Press Charge to take the money.', press: find.byType(ChargeButton).last);
  await t.say('Type the cash you got, and it shows the change.', typed: [(_field('Cash received'), '500')]);
  await t.say('Credit is for a customer who pays later.', mark: find.text('Credit'));
  await t.say('Then press Done.', press: find.text('Done'));
  await t.say('The sale is saved, and the receipt is ready to send or print.');
  await t.wait();
  await t.say('This menu has more.', press: find.byTooltip('More'));
  await t.say('Quick sale is for something with no product. Close the till counts the cash.', marks: [find.textContaining('Quick sale'), find.textContaining('the till')]);
  await t.close();
  await tab(ShopTab.products);
  await t.say('Products is your stock. Press Product to add a new one.', mark: find.text('Product'));
  await t.say('When new stock comes, press Restock.', press: find.byTooltip('Restock'));
  await t.say('Choose what came, how many, and the cost.');
  await t.back();
  await t.say('Press a product to count it, or to change its price.', press: find.text('Bread large').first);
  await t.say('Count stock puts the number right.', mark: find.text('Count stock'));
  await t.close();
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
    ('/report/shop-stock', 'Stock shows what is on the shelf, what it is worth, and what is low.'),
    ('/report/shop-dues', 'Customer dues shows who bought on credit, and owes you.'),
  ]);
  await t.printed();
}

Future<void> _feesTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.fees,
    card: 'Monthly fees of an academy, a tuition centre or a gym',
    opening: 'This is Fee Collection. It is for an academy, a tuition centre or a gym with monthly fees.',
  );
  await t.say('This is the main screen. Every member is here, and what they owe.');
  await t.say('Press a group to see only its members.', press: find.descendant(of: find.byType(ChoiceChip), matching: find.textContaining(RegExp(r'^Class 6 '))));
  await t.tap(find.textContaining('All groups'));
  await t.say('Groups are your classes, batches or plans, each with its monthly fee.', press: find.byTooltip('Groups'));
  await t.say('Add a group here, or press one to change its fee.');
  await t.back();
  await t.say('For a new member, press Add member.', press: _button('Add member'));
  await t.say('Type the name.', typed: [(_field('Name'), 'Kamran Shah')]);
  await t.say('The group sets the fee. A different fee for one member is fine.', typed: [(_field('Monthly fee'), '2500')]);
  await t.say('Many members? Paste a list.', press: find.text('Paste a list'));
  await t.say('One name on each line, with the phone number if you have it.', typed: [(_field('Names'), 'Nida Hassan\nAsad Mehmood')]);
  await t.leave(MemberFormPage);
  await t.say('Press a member to open their page.', press: find.text('Omar Farooq'));
  await t.say('When they pay, press Collect fee.', press: _inside(MemberPane, _button('Collect fee')));
  await t.say('Take one month, several months, or a part.', press: _inside(FeeCollectPage, find.text('2 months')));
  await t.say('Press Collect fee to save it.', press: _inside(FeeCollectPage, find.byType(DebtButton)));
  await t.say('The receipt is ready to print, or to send.');
  await t.close();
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
    ('/report/fees-unpaid', 'Unpaid shows who owes, how much, and for which months.'),
    ('/report/fees-by-group', 'By group compares your classes or batches.'),
  ]);
  await t.printed();
}

Future<void> _staffTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.staff,
    card: 'What each person is paid, with advances and absent days',
    opening: 'This is Staff and Salary. It works out what each person is paid, with advances and days absent.',
  );
  await t.say('This is the main screen. Everyone who works for you is here, with their pay.');
  await t.say('To add someone, press the plus.', press: find.byTooltip('Add employee (Ctrl+M)'));
  await t.say('Type the name, and the work they do.', typed: [(_field('Name'), 'Asif Raza'), (_field('Role (optional)'), 'Baker')]);
  await t.say('Type the salary. It can be monthly, or a daily wage.', typed: [(_field('Monthly salary'), '32000')]);
  await t.leave(EmployeeFormPage);
  await t.say('Money before pay day? Press Give advance.', press: _button('Give advance'));
  await t.say('Type the advance. It comes off the pay at once, or over months.', typed: [(_field('Advance given'), '9000')]);
  await t.leave(AdvancePage);
  await t.say('Press a person to open their page.', press: find.text('Imran Ali'));
  await t.say('The pay is worked out line by line.');
  await t.say('Write down days absent, a bonus or a deduction.', marks: [find.text('Add bonus'), find.text('Add deduction'), find.text('Days absent')]);
  await t.say('On pay day, press Pay salary.', press: _inside(EmployeePane, _button('Pay salary')));
  await t.say('The amount is filled in. Paying a part is fine too.');
  await t.say('Press Pay salary to save it.', press: _inside(PaySalaryPage, find.byType(DebtButton)));
  await t.say('The salary slip is ready to print, or to send.');
  await t.close();
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('Employee options'));
  await t.say('Give a raise with its first month, or mark the person as leaving.');
  await t.close();
  await t.back();
  await t.say('Pay everyone pays all the salaries in one go.', press: find.textContaining('Pay everyone'));
  await t.say('Check the list, then save. Each one gets a slip.');
  await t.leave(PayAllPage);
  await t.reports('There are two: Payroll and Advances.', [
    ('/report/staff-payroll', 'Payroll shows the salary, bonus, deductions and what was paid.'),
    ('/report/staff-advances', 'Advances shows who took how much, and what is left to take off.'),
  ]);
  await t.printed();
}

Future<void> _projectTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.project,
    card: 'What one job costs, and what the client has paid',
    opening: 'This is Project. It follows one job: what it costs you, and what the client has paid.',
  );
  await t.say('This is the main screen: the price, what was spent, and the profit so far.');
  await t.say('Each heading has its own budget. You see at once where it goes over.', mark: t.block(find.text('Materials').first));
  await t.say('Spent money? Press Add cost.', press: _button('Add cost'));
  await t.say('Type the amount.', typed: [(_field('Amount spent'), '18000')]);
  await t.say('Choose the heading, and add a photo of the bill.');
  await t.leave(CostFormPage);
  await t.say('The client paid? Press Receive payment.', press: _button('Receive payment'));
  await t.say('Type what you received.', typed: [(_field('Received from Bilal Ahmed'), '100000')]);
  await t.say('Then save it.', press: _button('Save payment'));
  await t.say('The receipt is ready to send.');
  await t.close();
  await t.bottom();
  await t.say('Every cost and payment is in the history.');
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('More'));
  await t.say('Did the client ask for more work? Change the price.', press: find.text('Change the price'));
  await t.say('Type how much it goes up or down, and why.', typed: [(_field('The price goes up by'), '25000'), (_field('Reason'), 'A second coat of paint')]);
  await t.leave(PriceFormPage);
  await t.say('The statement is for the client.', press: find.byTooltip('Statement for the client'));
  await t.say('It shows the price and the payments, but not your costs.');
  await t.back();
  await t.tap(find.byTooltip('More'));
  await t.say('When the job is done, choose Mark finished.', mark: find.text('Mark finished'));
  await t.close();
  await t.empty('Shop fit out');
  await t.say('For a new job, press Set up the project.', press: find.text('Set up the project'));
  await t.say('Type the client and the price you agreed.', typed: [(_field('Name'), 'Sana Traders'), (_field('Price agreed with the client'), '850000')]);
  await t.scroll(330);
  await t.say('Then the budget: what you plan to spend, heading by heading.');
  await t.close();
  await t.first();
  await t.reports('There are two: Budget and Profit.', [
    ('/report/project-budget', 'Budget shows what was planned and spent, heading by heading.'),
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
  await t.say('This is the main screen: what customers owe you, and every invoice.');
  await t.say('First, your business details. They are in this menu.', press: find.byTooltip('More'));
  await t.tap(find.text('Business details'));
  await t.say('Your name, address and phone go on every invoice.');
  await t.back();
  await t.say('To make one, press New invoice.', press: _button('New invoice'));
  await t.say('Type the customer.', typed: [(find.byType(TextField).first, 'Sana Textiles')]);
  await t.say('Then what it is for. Things you bill often are offered.', typed: [(_field('Line 1: what'), 'Logo')]);
  await t.tap(find.text('Logo design').last);
  await t.on(_field('Discount'));
  await t.say('Add more lines, a discount or tax. The total follows.');
  await t.say('Save as estimate gives a price only. You can issue it later.', mark: find.text('Save as estimate'));
  await t.leave(InvoiceFormPage);
  await t.say('Press an invoice to open it.', press: find.textContaining('INV-1003').first);
  await t.say('Send it, print it, or save it as a PDF.', marks: [find.text('PDF'), find.text('Send')]);
  await t.say('Not paid in time? Send a reminder.', mark: find.text('Send a reminder'));
  await t.back();
  await t.say('The customer paid? Press Receive payment.', press: _button('Receive payment'));
  await t.say('Type what you received. A part is fine too.', typed: [(_field('Amount received'), '20000')]);
  await t.say('Press Receive payment to save it.', press: _button('Receive payment'));
  await t.say('The money is saved, and what is still owed is counted.');
  await t.close();
  await t.tap(find.byTooltip('More'));
  await t.say('Customers has a page for each one.', press: find.text('Customers'));
  await t.tap(find.text('Sara Ahmed').first);
  await t.say('See all their invoices and payments, and send a statement.');
  await t.back();
  await t.back();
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
    opening: 'This is Bookings and Rentals. It is for anything you hire out by the day, such as a hall, a car or chairs.',
  );
  await t.say('This is the main screen: what goes out, what comes back, and what is late.');
  await t.say('First, the things you hire out. They are in this menu.', press: find.byTooltip('More'));
  await t.tap(find.text('Things you hire out'));
  await t.say('Each thing has a price for a day, and how many you have.');
  await t.back();
  await t.say('For a customer, press New booking.', press: _button('New booking'));
  await t.say('Type the name, and choose the days.', typed: [(find.byType(TextField).first, 'Zainab Bibi')]);
  await t.scroll(300);
  await t.say('Choose the things. It shows what is free on those days.');
  await t.leave(BookingFormPage);
  await t.say('The calendar shows every day at once.', press: find.byTooltip('Calendar'));
  await t.say('Press a day to see what is booked.');
  await t.back();
  await t.say('Press a booking to open it.', press: find.text('Ali Raza').first);
  await t.say('Press Hand over when the customer takes it. Later, mark it returned.', mark: find.text('Hand over'));
  await t.say('The slip is for the customer. Send it, or print it.', marks: [find.text('Slip'), find.text('Print')]);
  await t.say('The deposit is kept apart. Give it back, or keep a part for damage.', mark: t.block(find.text('Security deposit')));
  await t.say('If plans change, cancel the booking here.', mark: find.text('Cancel booking'));
  await t.top();
  await t.back();
  await t.say('The customer paid? Press Receive payment.', press: _button('Receive payment'));
  await t.say('Choose the booking, and type the amount.');
  await t.close();
  await t.reports('There are four: Bookings, Use, Dues and Deposits.', [
    ('/report/bookings-by-month', 'Bookings shows each month: what was hired, and the money.'),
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
  await t.say('This is the main screen: today\'s patients, and the money.');
  await t.say('A patient comes in? Press New visit.', press: _button('New visit'));
  await t.say('Type the name. A patient who came before is found.', typed: [(find.byType(TextField).first, 'Hamza')]);
  await t.tap(find.text('Hamza Iqbal').last);
  await t.tap(find.text('Dr Bilal Ahmed').last);
  await t.scroll(280);
  await t.say('Choose the doctor and the service. The fee is filled in.');
  await t.leave(VisitFormPage);
  await t.say('Those who must come back today are here. You can remind them.', mark: t.block(find.textContaining('Due back today')));
  await t.say('Every patient has a token number. Press one to open it.', press: find.textContaining('Sara Ahmed').first);
  await t.say('See the fee, and what was paid. Print or send the receipt.', mark: find.text('Receipt'));
  await t.back();
  await t.say('Somebody pays later? Press Receive payment.', press: _button('Receive payment'));
  await t.say('Choose the patient, and type the amount.');
  await t.close();
  await t.say('This menu has the rest.', press: find.byTooltip('More'));
  await t.say('Set your services and their fees here.', press: find.text('Services and fees').last);
  await t.say('Each one has its price. Press one to change it.');
  await t.back();
  await t.tap(find.byTooltip('More'));
  await t.say('Doctors and shares: each doctor, and their part of the fee.', press: find.text('Doctors and shares').last);
  await t.say('It counts what you owe each doctor, and writes down what you pay.');
  await t.back();
  await t.tap(find.byTooltip('More'));
  await t.say('Write rent, wages and supplies under Costs.', press: find.text('Costs').last);
  await t.say('What is paid from the drawer comes off the cash.');
  await t.back();
  await t.tap(find.byTooltip('More'));
  await t.say('In the evening, choose Close the day.', press: find.text('Close the day').last);
  await t.say('Count the drawer. It tells you if the cash is right.');
  await t.close();
  await t.reports('There are four reports. Daily summary, By doctor, By service and Patient dues.', [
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

  await t.say('This is the main screen: the trips of today, and the money.');
  await t.say('First, your buses and routes. They are in this menu.', press: find.byTooltip('More'));
  await t.say('Set up the buses, the routes, and the timetable.', marks: [find.text('Buses and seats'), find.text('Timetable')]);
  await t.close();
  await t.say('Press a trip to sell its seats.', press: find.text('11:45 PM').first);
  await t.say('Green seats are free. Press the ones the passenger wants.', press: seat('20'));
  await t.tap(seat('21'));
  await t.say('Press Issue ticket.', press: _button('Issue ticket'));
  await t.say('Type the name. The fare is worked out for you.', typed: [(find.byType(TextField).first, 'Farah Naz')]);
  await t.say('Press Issue ticket to save it.', press: _button('Issue ticket'));
  await t.say('The ticket is ready to print, or to send.');
  await t.back();
  await t.say('Reserve holds a seat for someone who pays later.', mark: _button('Reserve'));
  await t.say('Press a booked seat to open its ticket.', press: seat('7'));
  await t.say('Change the seat, move it to another trip, or cancel it.');
  await t.back();
  await t.say('Scan tickets checks the passengers as they get on.', mark: find.byTooltip('Scan tickets'));
  await t.tap(find.byTooltip('This trip'));
  await t.say('At the end, choose Costs and close.', press: find.text('Costs and close').last);
  await t.say('Write down fuel and toll, then close the trip.');
  await t.back();
  await t.tap(find.byTooltip('This trip'));
  await t.say('The passenger list can be printed for the driver.', press: find.text('Passenger list').last);
  await t.say('Every passenger, with the seat, the stop and the phone.');
  await t.back();
  await t.back();
  await t.say('The arrows go to another day, for tickets sold early.', mark: find.byTooltip('Day after'));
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
  await t.say('This is the main screen: every order, by the day it must be ready.');
  await t.tap(find.byTooltip('More'));
  await t.say('This menu has your garments, and what to measure for each.', mark: find.text('Garments and measurements'));
  await t.close();
  await t.say('To measure someone, press Take measurements.', press: find.text('Take measurements').first);
  await t.tap(find.text('Asad Khan').last);
  await t.tap(find.text('Kameez or kurta').last);
  await t.say('The picture shows where to measure. Press the numbers.', press: find.text('4').last);
  await t.tap(find.text('2').last);
  await t.say('Then Next, until all are done.', press: find.textContaining('Next: '));
  await t.leave(MeasurePage);
  await t.say('For a new order, press New order.', press: _button('New order'));
  await t.say('Choose the customer, or type a new name.', press: find.text('Asad Khan').last);
  await t.say('Choose the garments. The measurements are there already.', press: find.widgetWithText(ActionChip, 'Waistcoat').last);
  await t.on(find.text('Other day'));
  final day = tester.getRect(find.text('Delivery day'));
  await t.say('Choose the day it must be ready.', area: Rect.fromLTRB(8, day.top - 4, 392, day.bottom + 66));
  await t.scroll(700);
  await t.say('Then the price, and the advance.');
  await t.leave(OrderForm);
  await t.say('Press an order to open it.', press: find.text('Asad Khan').first);
  await t.say('Mark each step here, from cutting to ready.', mark: t.block(find.text('2 Kameez or kurta')));
  await t.top();
  await t.say('The receipt is for the customer.', press: find.text('Receipt').last);
  await t.say('Print it, or send it.');
  await t.back();
  await t.say('The work slip is for the one who sews.', press: find.text('Work slip').last);
  await t.say('It has the measurements, the style and the day.');
  await t.back();
  await t.top();
  await t.say('Is it ready? Tell the customer with a reminder.', mark: find.text('Send a reminder'));
  await t.say('When the customer collects it, press Deliver.', mark: _button('Deliver'));
  await t.back();
  await t.say('Receive payment is for money that comes later.', mark: _button('Receive payment'));
  await t.reports('There are four: Orders, Work, Garments and Dues.', [
    ('/report/tailor-orders', 'Orders shows each month: the orders, and the money.'),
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
  final pane = find.byType(PlanPane);
  await t.say('This is the main screen. Late ones come first, then today and the next days.');
  await t.say('Remind everyone who is late, one after another.', mark: find.textContaining('Remind late'));
  await t.say('For a new customer, press New plan.', press: _button('New plan'));
  await t.say('I collect is for what you sold. I pay is for what you bought.', marks: [find.text('I collect').last, find.text('I pay').last]);
  await t.say('Type the name. You can add guarantors too.', typed: [(_field('Name'), 'Kamran Shah')]);
  await t.say('Type the price, and the advance.', typed: [(_field('Instalment price'), '60000'), (_field('Advance paid now (optional)'), '12000')]);
  await t.say('Every month or every week? Then how many instalments.', typed: [(_field('How many'), '12')]);
  await t.scroll(170);
  await t.say('The due days are worked out. Press one to change it.');
  await t.close();
  await t.say('Press a plan to open it.', press: find.text('Ali Raza').first);
  await t.say('See what is paid, what is late, and what is left.');
  await t.say('When they pay, press Receive payment.', press: find.descendant(of: pane, matching: _button('Receive payment')));
  await t.say('Type the amount. The oldest instalment is paid first.', typed: [(_field('Amount received'), '6000')]);
  await t.say('Press Receive payment to save it.', press: _button('Receive payment'));
  await t.say('The receipt is ready to send, print or save.');
  await t.close();
  await t.say('The agreement can be printed and signed.', press: find.text('Agreement'));
  await t.say('It has the price, the due days and the guarantors.');
  await t.back();
  await t.say('The statement shows every payment.', press: find.text('Statement'));
  await t.say('Send it when the customer asks what is left.');
  await t.back();
  await t.say('Is someone late? Send a reminder.', mark: find.text('Send a reminder'));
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
