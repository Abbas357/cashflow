part of '../../test/screenshots_test.dart';

final _Tours _personalTours = {
  AccountType.expense: (_seed, _expenseTour),
  AccountType.debt: (() => _seed(debts: true), _debtTour),
  AccountType.savings: (() => _seed(savings: true), _savingsTour),
  AccountType.committee: (() => _seed(committee: true), _committeeTour),
  AccountType.bills: (() => _seed(bills: true), _billsTour),
  AccountType.group: (() => _seed(group: true), _groupTour),
  AccountType.grocery: (() => _seed(grocery: true), _groceryTour),
  AccountType.todo: (() => _seed(todo: true), _todoTour),
};

Future<void> _expenseTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.expense,
    card: 'A cash book for money in and money out',
    opening: 'This is the Expense Tracker. It is a simple cash book, for money that comes in and money that goes out.',
  );
  await t.say('This is the main screen. Money in is green, and money out is red.');
  await t.say('Below are the totals. The balance is what you have now.', area: t.totals('Total Cash In'));
  await t.say('Money came in? Press Cash In.', press: find.text('Cash In').last);
  await t.say('Type the amount. There is a calculator too.', typed: [(find.byType(TextField).first, '45000')]);
  await t.say('Say what it was for. Notes you used before are offered.', typed: [(_field('Notes'), 'Sal')]);
  await t.type_(_field('Notes'), 'Salary');
  FocusManager.instance.primaryFocus?.unfocus();
  await t.say('A photo of the bill can go with it.', mark: find.byTooltip('Attach a photo'));
  await t.say('Today is filled in. You can pick another day.', mark: find.byTooltip('Pick a date'));
  await t.say('Save and exit keeps it. Save and continue is for writing several.', press: find.text('Save & exit'));
  await t.say('The entry is here, and the balance is new.', mark: t.block(find.text('Salary').first));
  await t.say('Spent money? Cash Out works the same way.', mark: find.ancestor(of: find.text('Cash Out').last, matching: find.byType(InkWell)).first);
  await t.say('Press an entry to open it.', press: find.text('Salary').first);
  await t.say('Change it or delete it here. Every change stays in its history.');
  await t.close();
  await t.say('Look at one day, week, month or year.', press: find.text('Monthly'));
  await t.say('The arrows go to the month before, or after.');
  await t.tap(find.text('All').first);
  await t.say('To find something, press Search.', press: find.byTooltip('Search'));
  await t.say('Type a word or an amount.', typed: [(find.byType(TextField).first, 'rent')], area: const Rect.fromLTRB(61, 11, 309, 46));
  await t.tap(find.byTooltip('Close search'));
  await t.say('This menu has more.', press: find.byTooltip('More'));
  await t.say('Sort the list, pick a range of days, print, or transfer money.', press: find.text('Transfer money'));
  await t.say('A transfer moves money from one cash book to another.');
  t.go('/');
  await t.reports('There are four reports.', [
    ('/insights', 'Insights shows charts: money in and out, and where it goes.'),
    ('/account-summary', 'Account summary compares all your accounts.'),
    ('/transactions', 'Transactions lists the entries of every account together.'),
    ('/reports', 'PDF and CSV makes a file for any dates, to keep, send or print.'),
  ]);
}

Future<void> _debtTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.debt,
    card: 'Who owes you, and whom you owe',
    opening: 'This is the Debt Tracker. It remembers who owes you money, and whom you owe.',
  );
  await t.say('This is the main screen. Those who are late come first.');
  await t.say('Below: what you will get, what you will give, and the difference.', area: t.totals('You will get'));
  await t.say('Did you lend money? Press Give.', press: _button('Give'));
  await t.say('Type the name, or pick it from your contacts.', typed: [(_field('Name'), 'Kamran Shah')]);
  await t.say('Type the amount.', typed: [(_field('Amount'), '5000')]);
  await t.say('Choose when it is due back. You are reminded in time.', press: find.text('2 weeks'));
  await t.say('Press Give to save it.', press: _inside(DebtFormPage, _button('Give')));
  await t.say('Borrowed money yourself? Take works the same way.', mark: _button('Take'));
  await t.say('Press a person to see everything between you.', press: find.text('Ali Raza'));
  await t.say('Every line is here, with its due date.');
  await t.say('When money is paid back, press Settle.', press: _inside(PersonPage, _button('Settle')));
  await t.say('Type all of it, or a part. The oldest debt is paid first.', mark: _field('Amount'));
  await t.close();
  await t.say('Is it late? Press Send a reminder.', press: find.text('Send a reminder'));
  await t.say('The message is already written. You only send it.');
  await t.close();
  await t.back();
  await t.say('Overdue shows only those who are late.', press: find.textContaining('Overdue  '));
  await t.say('Due soon and Owing work the same way.');
  await t.tap(find.textContaining(RegExp('^All')).first);
  await t.reports('There are two: Balances and Due dates.', [
    ('/report/debt-balances', 'Balances shows what was given, taken and paid back, person by person.'),
    ('/report/debt-due-dates', 'Due dates shows what is late, what is due this week, and later.'),
  ]);
  await t.printed();
}

Future<void> _savingsTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.savings,
    card: 'Save for what you want, step by step',
    opening: 'This is Savings Goal. It helps you put money aside for something you want, and shows how far you have come.',
  );
  await t.say('This is the main screen. Each thing you save for has its own card.');
  await t.say('It shows what is saved, what is left, and what to save each month.', mark: t.block(find.text('New phone')));
  final card = t.tester.getRect(t.block(find.text('New phone')));
  await t.say('The mark on the bar is where you should be today.', area: Rect.fromLTRB(card.left + 12, card.top + 72, card.right - 12, card.top + 136));
  await t.say('To add a goal, press the plus.', press: find.byTooltip('New goal'));
  await t.say('Type what you are saving for.', typed: [(_field('Goal name'), 'New bicycle')]);
  await t.say('Type how much you need.', typed: [(_field('Target amount'), '45000')]);
  await t.say('Choose a date, if you have one.', press: find.text('6 months'));
  await t.say('It can remind you to save, every week or every month.', press: find.text('Monthly'));
  await t.say('Press Create goal.', press: find.text('Create goal'));
  await t.say('Put money aside? Press Add.', press: _button('Add'));
  await t.tap(_inside(SavingsFormPage, find.text('New phone')));
  await t.say('Choose the goal, and type the amount.', typed: [(_field('Amount'), '10000')]);
  await t.tap(_inside(SavingsFormPage, find.byType(DebtButton)));
  await t.top();
  await t.say('It tells you at each quarter of the way.', area: const Rect.fromLTRB(4, 612, 396, 662));
  await t.wait();
  await t.say('Need some of it? Withdraw takes it out.', mark: _button('Withdraw'));
  await t.say('Press a goal to see all of it.', press: find.text('New phone').first);
  await t.say('Here is how the savings grew.', mark: t.block(find.text('Saved over time')));
  await t.say('Saving with the family? See who added what.', mark: t.block(find.text('Who added what')));
  await t.bottom();
  await t.say('Every deposit is in the list. Press one to change it.');
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('Options'));
  await t.say('Edit the goal here, or mark it finished.');
  await t.close();
  await t.back();
  await t.reports('There are two: Progress and Saved by month.', [
    ('/report/savings-progress', 'Progress shows how far the goal has come.'),
  ]);
  t.go('/report/savings-by-month');
  await t.settle();
  await t.tap(find.text('All time'));
  await t.say('Saved by month shows what was put in and taken out.');
  await t.printed();
}

Future<void> _committeeTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.committee,
    card: 'Everyone pays each round, and one takes the pot',
    opening: 'This is Committee. Everyone pays a share each round, and one member takes the pot.',
  );
  await t.say('This is the main screen, with the round that is open now.');
  await t.say('It shows what came in, and who has not paid yet.', mark: find.byType(CurrentRoundCard));
  await t.say('When a member pays, press Collect.', press: _button('Collect'));
  await t.say('Choose the member. The amount is filled in, and a part is fine too.');
  await t.close();
  await t.say('Who takes the pot? Press Spin the wheel.', press: find.text('Spin the wheel').first);
  await t.say('Press Start.', press: find.text('Start'));
  await t.say('The wheel picks a member, and the pick is saved at once.');
  await t.tap(find.text('Done'));
  await t.say('Then Pay out writes down that they got the pot.', mark: find.text('Pay out').first);
  await t.scroll(420);
  await t.say('Every round is here, with its day and who took it.', press: find.textContaining('Round 4').last);
  await t.say('Open a round to see each payment, and to remind those who are late.');
  await t.close();
  await t.say('Press a member to see what they paid.', press: _inside(MemberList, find.text('Ali Raza')));
  await t.say('What they paid in all, and when they took the pot.');
  await t.close();
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('More'));
  await t.say('Change the order, send it to everyone, or edit the committee.', press: find.text('Order of taking the pot'));
  await t.say('Set the order by hand here. Rounds already paid out stay.');
  await t.close();
  await t.empty('Office committee');
  await t.say('For a new committee, press Set up the committee.', press: find.text('Set up the committee'));
  await t.say('Type what each share pays a round.', typed: [(_field('Each share pays a round'), '10000')]);
  await t.say('Choose how often, the first day, and who takes the pot.', marks: [find.text('Weekly'), find.text('Every N days')]);
  await t.say('Then add the members. One person can hold two shares.', typed: [(_field('Name'), 'Imran Khalid')]);
  await t.close();
  await t.first();
  await t.reports('There are two: Rounds and Payments.', [
    ('/report/committee-rounds', 'Rounds shows who took the pot each round, and when.'),
    ('/report/committee-payments', 'Payments shows who paid in each round, and what is missing.'),
  ]);
  await t.printed();
}

Future<void> _billsTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.bills,
    card: 'Every bill, before it is due',
    opening: 'This is Bills and Subscriptions. It knows when each bill is due, and reminds you before the day.',
  );
  await t.say('This is the main screen. On top is what your bills cost, a month and a year.', mark: t.block(find.text('Your bills cost')));
  await t.say('Then the bills, by due day. Late ones are red.', mark: t.block(find.text('Internet').last));
  await t.say('For a new bill, press Add bill.', press: _button('Add bill'));
  await t.say('Type its name, or press one of these.', typed: [(_field('Bill name'), 'Newspaper')]);
  await t.say('Type the amount. For one that changes, choose Varies.', typed: [(_field('Amount each time'), '900')]);
  await t.say('Choose how often it comes, and its first due day.', marks: [find.text('Weekly'), find.textContaining('Every month on')]);
  await t.say('Choose how early you are reminded.', press: find.text('3 days before'));
  await t.say('Press Add bill to save it.', press: _inside(BillFormPage, _button('Add bill')));
  await t.say('Paid a bill? Press Mark paid.', press: _button('Mark paid'));
  await t.tap(_inside(PayFormPage, find.text('Internet')));
  await t.say('Choose the bill. The amount is filled in.');
  await t.say('Tick this, and it is written in your cash book too.', mark: t.block(find.text('Also record as Cash Out')));
  await t.tap(_inside(PayFormPage, find.byType(DebtButton)));
  await t.wait();
  await t.say('The next due day is set by itself. Press a bill to open it.', press: find.text('Electricity').last);
  await t.say('Skip one time without paying, if you need to.', mark: find.text('Skip'));
  await t.say('See how the amount changed.', mark: t.block(find.text('How the amount changed')));
  await t.bottom();
  await t.say('Every payment is here. Press one to undo it.');
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('Options'));
  await t.say('You can edit the bill, pause it for a while, or end it.');
  await t.close();
  await t.back();
  await t.say('The calendar shows the days bills fall on.', press: find.byTooltip('Month view'));
  await t.say('Press a day to see its bills.');
  await t.back();
  await t.reports('There are two: This month and Cost per year.', [
    ('/report/bills-this-month', 'This month shows each bill, paid or still due.'),
    ('/report/bills-cost-per-year', 'Cost per year shows what each bill comes to in a year.'),
  ]);
  await t.printed();
}

Future<void> _groupTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.group,
    card: 'Share the costs, and see who owes whom',
    opening: 'This is Group Expenses. It shares the cost of a trip, a flat or a dinner, and shows who owes whom.',
  );
  await t.say('This is the main screen of a trip: the total spent, and your own share.', mark: t.block(find.text('Total spent').first));
  await t.say('Who owes whom is worked out, in as few payments as possible.', mark: t.block(find.text('Record').first));
  await t.say('Someone paid for the group? Press Add expense.', press: _button('Add expense'));
  await t.say('Type the amount, and what it was.', typed: [(_field('Amount'), '4800'), (_field('What was it'), 'Breakfast')]);
  await t.say('Choose who paid. It can be several people.', mark: find.text('Several people'));
  await t.say('Split it equally, or by amounts, shares or percent.', press: find.text('Shares'));
  await t.scroll(170);
  await t.say("Each person's part shows as you type.");
  await t.say('Press Save expense.', press: _button('Save expense'));
  await t.top();
  await t.say('Someone paid back? Press Settle up.', press: _button('Settle up'));
  await t.say('The amount owed is filled in. Save it when the money is paid.');
  await t.close();
  await t.say('Balances shows what each one paid, against their share.', mark: t.block(find.text('Sara Ahmed').last));
  await t.say('Below are all the expenses. Press one to open it.', press: find.text('Dinner at Karimabad'));
  await t.say('See who paid, and each part. Edit or delete it here.');
  await t.close();
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('More'));
  await t.say('Send a summary writes the balances in a message.', press: find.text('Send a summary'));
  await t.say('Send it to the group by WhatsApp, text or email.');
  await t.close();
  await t.tap(find.byTooltip('More'));
  await t.say('Add people here, or mark someone as left.', press: find.text('People in the group'));
  await t.say('Type a name, or pick it from your contacts.');
  await t.close();
  await t.reports('There are two: Balances and Spending.', [
    ('/report/group-balances', 'Balances shows who owes whom, and how to settle.'),
    ('/report/group-spending', 'Spending shows who paid, and what the money went on.'),
  ]);
  await t.printed();
}

Future<void> _groceryTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.grocery,
    card: 'The list for the month, within the budget',
    opening: 'This is Grocery and Ration. It keeps the list for the month, and what is left of the budget.',
  );
  await t.say('This is the main screen: the budget, what is spent, and what is left.');
  await t.say('Below is the list. A bought item gets a tick, with its price.', mark: t.block(find.text('Flour').first));
  await t.say('Going to the shop? Press Buy.', press: _button('Buy'));
  await t.say('This is your list for the shop. Press an item when you take it.', press: _inside(ShoppingPage, find.text('Sugar')));
  await t.say('The quantity and the last price are filled in. Change them if they differ.');
  await t.say('When it is bought, press Bought.', press: _button('Bought'));
  await t.say('It moves to Bought, and the money left is counted for you.');
  await t.say('Something extra goes in here.', mark: find.text('Something not on the list'));
  await t.leave(ShoppingPage);
  await t.say('Need one more thing this month? Press Add item.', press: _button('Add item'));
  await t.say('Pick it from your household list, or type a new one.');
  await t.leave(AddToMonthPage);
  await t.say('This menu has the rest.', press: find.byTooltip('More'));
  await t.say('Send the list to family, change the budget, or open Household items.', press: find.text('Household items'));
  await t.say('These are the things you buy every month. Press one.', press: find.text('Cooking oil').first);
  await t.say('See how its price changed, and every purchase.');
  await t.back();
  await t.back();
  await t.say('The arrows show earlier months.', press: find.byIcon(Icons.chevron_left_rounded));
  await t.say('What was planned, and what was bought.');
  await t.empty('Ration at the flat');
  await t.say('For a new list, press Set up the list.', press: find.text('Set up the list'));
  await t.say('Common items are ready. Take out what you do not buy.', press: find.textContaining('Use these'));
  await t.say('Type the budget, and start the month. Next month begins from the same list.');
  await t.close();
  await t.first();
  await t.reports('There are three: This month, Price changes and By month.', [
    ('/report/grocery-this-month', 'This month shows what was planned, and what was bought.'),
    ('/report/grocery-prices', 'Price changes shows what costs more now, and what costs less.'),
    ('/report/grocery-by-month', 'By month shows what every month cost.'),
  ]);
  await t.printed();
}

Future<void> _todoTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.todo,
    card: 'Things to buy, to collect and to pay',
    opening: 'This is Financial To-do. It is a list of things to buy, to collect and to pay.',
  );
  await t.say('This is the main screen. Things come by day, and late ones first.');
  await t.say('For a new one, press Add.', press: find.text('Add').last);
  await t.say('Choose the kind, and type what it is.', typed: [(_field('What is it?'), 'School shoes')]);
  await t.say('Type the amount, if you know it.', typed: [(_field('Amount (optional)'), '3500')]);
  await t.say('Choose the day. You are reminded that morning.', press: find.text('Tomorrow'));
  await t.say('More has the time, a person, steps, and repeat.', press: find.textContaining('More: '));
  await t.say('Steps make a small list inside, each with its own amount.', mark: find.text('Add a step'));
  await t.back();
  await t.say('Press one to open it.', press: find.text('Eid shopping').first);
  await t.say('Tick each step as you do it. The total follows.');
  await t.back();
  await t.say('When it is done, press Finish.', press: find.text('Finish').last);
  await t.say('Type the real amount. It can go in your cash book too.');
  await t.back();
  await t.say('Collecting money? Open it.', press: find.text('The rest for the plot').first);
  await t.say('Part of it is for when only some of the money comes.', mark: find.text('Part of it'));
  await t.say('Later moves it to another day.', marks: [find.text('This evening'), find.text('Another day')]);
  await t.back();
  await t.say('Can I afford it? Press here.', press: find.text('Can I afford it?'));
  await t.tap(find.byType(DropdownButtonFormField<String>));
  await t.tap(find.text('Flat Expenditures').last);
  await t.say('Choose a cash book, and it tells you if the money is enough.');
  await t.close();
  await t.say('Done shows everything finished.', press: find.widgetWithText(FilterChip, 'Done'));
  await t.say('Nothing is lost. You can open it again.');
  await t.reports('There are two: Coming up, and Planned and real.', [
    ('/report/todo-coming', 'Coming up shows what is to pay and to collect, day by day.'),
    ('/report/todo-real', 'Planned and real shows what you expected, and what it really cost.'),
  ]);
  await t.printed();
}
