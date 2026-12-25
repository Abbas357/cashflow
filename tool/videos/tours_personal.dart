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
    opening: 'This is the Expense Tracker, a simple cash book for money in and money out.',
  );
  await t.fresh('My cash book');
  await t.say('It is empty at first. Money came in? Press Cash In.', press: _big('Cash In'));
  await t.say('Type the amount. There is a calculator too.', typed: [(find.byType(TextField).first, '45000')]);
  await t.say('Say what it was for.', typed: [(_field('Notes'), 'Salary')]);
  await t.say('A photo of the bill can go with it.', mark: find.byTooltip('Attach a photo'));
  await t.say('Today is filled in. You can pick another day.', mark: find.byTooltip('Pick a date'));
  await t.say('Save and exit keeps it. Save and continue is for writing several.', press: find.text('Save & exit'));
  await t.say('Here is your first entry, with the balance after it.', mark: t.block(find.text('Salary').first));
  await t.say('Spent money? Press Cash Out. It works the same way.', press: _big('Cash Out'));
  await t.type_(find.byType(TextField).first, '1200');
  await t.type_(_field('Notes'), 'Groceries');
  await t.tap(find.text('Save & exit'));
  await t.say('The balance goes down by itself.', area: t.totals('Total Cash In'));

  await t.later();
  await t.say('Press an entry to open it.', press: find.text('Salary').first);
  await t.say('Change it or delete it here. Every change stays in its history.');
  await t.close();
  await t.say('Look at one day, week, month or year.', press: find.text('Monthly'));
  await t.tap(find.text('All').first);
  await t.tap(find.byTooltip('Search'));
  await t.say('Search finds a word or an amount.', typed: [(find.byType(TextField).first, 'rent')], area: const Rect.fromLTRB(61, 11, 309, 46));
  await t.tap(find.byTooltip('Close search'));
  await t.say('This menu has more.', press: find.byTooltip('More'));
  await t.say('Sort, print, or move money to another cash book.', marks: [find.text('Transfer money')]);
  await t.close();
  await t.reports('There are four reports.', [
    ('/insights', 'Insights shows charts: money in and out, and where it goes.'),
    ('/account-summary', 'Account summary compares all your accounts.'),
    ('/transactions', 'Transactions lists the entries of every account.'),
    ('/reports', 'PDF and CSV makes a file, to keep, send or print.'),
  ]);
}

Future<void> _debtTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.debt,
    card: 'Who owes you, and whom you owe',
    opening: 'This is the Debt Tracker. It remembers who owes you, and whom you owe.',
  );
  await t.fresh('My debts');
  await t.say('It is empty at first. Did you lend money? Press here.', press: find.text('I gave money'));
  await t.say('Type the name, and the amount.', typed: [(_field('Name'), 'Kamran Shah'), (_field('Amount'), '5000')]);
  await t.say('Choose when it is due back. You are reminded in time.', press: find.text('2 weeks'));
  await t.say('Press Give to save it.', press: _inside(DebtFormPage, _button('Give')));
  await t.say('Here is your first debt.', mark: t.block(find.text('Kamran Shah').first));
  await t.say('Borrowed money yourself? Take works the same way.', mark: _button('Take'));

  await t.later();
  await t.say('Below: what you will get, what you will give, and the difference.', area: t.totals('You will get'));
  await t.say('Press a person to see everything between you.', press: find.text('Ali Raza'));
  await t.say('When money is paid back, press Settle.', press: _inside(PersonPage, _button('Settle')));
  await t.say('Type all of it, or a part.', mark: _field('Amount'));
  await t.close();
  await t.say('Is it late? Press Send a reminder.', press: find.text('Send a reminder'));
  await t.say('The message is already written. You only send it.');
  await t.close();
  await t.back();
  await t.say('Overdue shows only those who are late.', mark: find.textContaining('Overdue  '));
  await t.reports('There are two: Balances and Due dates.', [
    ('/report/debt-balances', 'Balances shows what was given, taken and paid back.'),
    ('/report/debt-due-dates', 'Due dates shows what is late, and what is due next.'),
  ]);
  await t.printed();
}

Future<void> _savingsTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.savings,
    card: 'Save for what you want, step by step',
    opening: 'This is Savings Goal. It helps you put money aside for something you want.',
  );
  await t.fresh('My savings');
  await t.say('It is empty at first. Press Add a goal.', press: find.text('Add a goal'));
  await t.say('Type what you are saving for, and how much you need.', typed: [(_field('Goal name'), 'New bicycle'), (_field('Target amount'), '45000')]);
  await t.say('Choose a date, if you have one.', press: find.text('6 months'));
  await t.say('It can remind you to save.', press: find.text('Monthly'));
  await t.say('Press Create goal.', press: find.text('Create goal'));
  await t.say('Here is your first goal. Put money aside? Press Add.', press: _button('Add'));
  await t.say('Type the amount, and press Add.', typed: [(_field('Amount'), '10000')]);
  await t.tap(_inside(SavingsFormPage, find.byType(DebtButton)));
  await t.wait();
  await t.say('The bar fills up as you save.', mark: t.block(find.text('New bicycle').first));

  await t.later();
  await t.say('See what is saved, what is left, and what to save each month.', mark: t.block(find.text('New phone')));
  await t.say('The mark on the bar is where you should be today.', mark: t.block(find.text('New phone')));
  await t.say('Need some of it? Withdraw takes it out.', mark: _button('Withdraw'));
  await t.say('Press a goal to see all of it.', press: find.text('New phone').first);
  await t.say('Here is how the savings grew.', mark: t.block(find.text('Saved over time')));
  await t.say('Saving with the family? See who added what.', mark: t.block(find.text('Who added what')));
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
  await t.fresh('Family committee');
  await t.say('It is empty at first. Press Set up the committee.', press: find.text('Set up the committee'));
  await t.say('Type what each share pays a round.', typed: [(_field('Each share pays a round'), '10000')]);
  await t.say('Choose how often, the first day, and who takes the pot.', marks: [find.text('Weekly'), find.text('Every N days')]);
  await t.say('Type the name of a member, and press Add.', typed: [(_field('Name'), 'Imran Khalid')]);
  await t.tap(find.text('Add').last);
  for (final name in ['Sara Ahmed', 'Bilal Khan']) {
    await t.type_(_field('Name'), name);
    await t.tap(find.text('Add').last);
  }
  await t.say('When all are in, press Start the committee.', press: _button('Start the committee'));
  await t.say('The first round is open. A member pays? Press Collect.', press: _button('Collect'));
  await t.tap(_inside(CollectPage, find.textContaining('Imran Khalid')).first);
  await t.say('Choose the member. The amount is filled in. Then press Collect.', press: _inside(CollectPage, find.byType(DebtButton)));
  await t.wait();
  await t.say('The round fills up as members pay.', mark: find.byType(CurrentRoundCard));

  await t.later();
  await t.say('See what came in, and who has not paid yet.', mark: find.byType(CurrentRoundCard));
  await t.say('Who takes the pot? Press Spin the wheel.', press: find.text('Spin the wheel').first);
  await t.say('Press Start, and the wheel picks a member.', press: find.text('Start'));
  await t.tap(find.text('Done'));
  await t.say('Pay out writes down that they got the pot.', mark: find.text('Pay out').first);
  await t.scroll(420);
  await t.say('Every round is here. Press one to open it.', press: find.textContaining('Round 4').last);
  await t.say('See each payment, and remind those who are late.');
  await t.close();
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('More'));
  await t.say('Change the order, or send it to everyone.');
  await t.close();
  await t.reports('There are two: Rounds and Payments.', [
    ('/report/committee-rounds', 'Rounds shows who took the pot, and when.'),
    ('/report/committee-payments', 'Payments shows who paid, and what is missing.'),
  ]);
  await t.printed();
}

Future<void> _billsTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.bills,
    card: 'Every bill, before it is due',
    opening: 'This is Bills and Subscriptions. It reminds you of every bill, before it is due.',
  );
  await t.fresh('Home bills');
  await t.say('It is empty at first. Press Add a bill.', press: find.text('Add a bill'));
  await t.say('Type its name, or press one of these.', typed: [(_field('Bill name'), 'Internet')]);
  await t.say('Type the amount. For one that changes, choose Varies.', typed: [(_field('Amount each time'), '2500')]);
  await t.say('Choose how often it comes, and its first due day.', marks: [find.text('Weekly'), find.textContaining('Every month on')]);
  await t.say('Choose how early you are reminded.', press: find.text('3 days before'));
  await t.say('Press Add bill to save it.', press: _inside(BillFormPage, _button('Add bill')));
  await t.say('Here is your first bill. When you pay it, press Mark paid.', press: _button('Mark paid'));
  await t.say('Tick this, and it is written in your cash book too.', mark: t.block(find.text('Also record as Cash Out')));
  await t.tap(_inside(PayFormPage, find.byType(DebtButton)));
  await t.wait();
  await t.say('The next due day is set by itself.', mark: t.block(find.text('Internet').last));

  await t.later();
  await t.say('On top is what your bills cost, a month and a year.', mark: t.block(find.text('Your bills cost')));
  await t.say('Press a bill to open it.', press: find.text('Electricity').last);
  await t.say('See how the amount changed.', mark: t.block(find.text('How the amount changed')));
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('Options'));
  await t.say('Edit the bill, pause it for a while, or end it.');
  await t.close();
  await t.back();
  await t.say('The calendar shows the days bills fall on.', press: find.byTooltip('Month view'));
  await t.say('Press a day to see its bills.');
  await t.back();
  await t.reports('There are two: This month and Cost per year.', [
    ('/report/bills-this-month', 'This month shows each bill, paid or still due.'),
    ('/report/bills-cost-per-year', 'Cost per year shows what each one comes to.'),
  ]);
  await t.printed();
}

Future<void> _groupTour(WidgetTester tester) async {
  final t = _Tour(
    tester,
    AccountType.group,
    card: 'Share the costs, and see who owes whom',
    opening: 'This is Group Expenses. It shares the cost of a trip, a flat or a dinner.',
  );
  await t.fresh('Trip to Hunza');
  await t.say('It is empty at first. Press Set up the group.', press: find.text('Set up the group'));
  await t.say('Type a name, and press Add. You are in it already.', typed: [(_field('Name'), 'Ali Raza')]);
  await t.tap(find.text('Add').last);
  await t.type_(_field('Name'), 'Sara Ahmed');
  await t.tap(find.text('Add').last);
  await t.say('When all are in, press Start the group.', press: _button('Start the group'));
  await t.say('Someone paid for the group? Press Add expense.', press: _button('Add expense'));
  await t.say('Type the amount, and what it was.', typed: [(_field('Amount'), '4800'), (_field('What was it'), 'Breakfast')]);
  await t.say('Choose who paid. It can be several people.', mark: find.text('Several people'));
  await t.say('Split it equally, or by amounts, shares or percent.', marks: [find.text('Equally'), find.text('%')]);
  await t.say('Press Save expense.', press: _button('Save expense'));
  await t.top();
  await t.say('Here is who owes whom, after your first expense.', mark: t.block(find.text('Record').first));

  await t.later();
  await t.say('Someone paid back? Press Settle up.', press: _button('Settle up'));
  await t.say('The amount owed is filled in. Save it when the money is paid.');
  await t.close();
  await t.say('Balances shows what each one paid, against their share.', mark: t.block(find.text('Sara Ahmed').last));
  await t.say('Press an expense to open it.', press: find.text('Dinner at Karimabad'));
  await t.say('See who paid, and each part. Edit or delete it here.');
  await t.close();
  await t.top();
  await t.say('This menu has the rest.', press: find.byTooltip('More'));
  await t.say('Send everyone a summary, or add people.', marks: [find.text('Send a summary'), find.text('People in the group')]);
  await t.close();
  await t.reports('There are two: Balances and Spending.', [
    ('/report/group-balances', 'Balances shows who owes whom, and how to settle.'),
    ('/report/group-spending', 'Spending shows who paid, and what for.'),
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
  await t.fresh('Home ration');
  await t.say('It is empty at first. Press Set up the list.', press: find.text('Set up the list'));
  await t.say('Common items are ready. Take out what you do not buy.', press: find.textContaining('Use these'));
  await t.say('Type the budget, and press Start.', typed: [(find.byType(TextField).last, '30000')], press: find.text('Start').last);
  await t.say('Here is your list for the month. Going to the shop? Press Buy.', press: _button('Buy'));
  await t.say('Press an item when you take it.', press: _inside(ShoppingPage, find.text('Sugar')));
  await t.say('Type the price.', typed: [(_field('Price of 1 kg'), '150')]);
  await t.say('When it is bought, press Bought.', press: _button('Bought'));
  await t.say('It moves to Bought, and the money left is counted for you.');
  await t.say('Something extra goes in here.', mark: find.text('Something not on the list'));
  await t.leave(ShoppingPage);

  await t.later();
  await t.say('Need one more thing this month? Press Add item.', mark: _button('Add item'));
  await t.say('This menu has the rest.', press: find.byTooltip('More'));
  await t.say('Send the list to family, change the budget, or open Household items.', press: find.text('Household items'));
  await t.say('These are the things you buy every month. Press one.', press: find.text('Cooking oil').first);
  await t.say('See how its price changed, and every purchase.');
  await t.back();
  await t.back();
  await t.say('The arrows show earlier months.', press: find.byIcon(Icons.chevron_left_rounded));
  await t.say('What was planned, and what was bought.');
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
  await t.fresh('Things to do');
  await t.say('It is empty at first. Press Add.', press: find.text('Add').last);
  await t.say('Choose the kind, and type what it is.', typed: [(_field('What is it?'), 'School shoes')]);
  await t.say('Type the amount, if you know it.', typed: [(_field('Amount (optional)'), '3500')]);
  await t.say('Choose the day. You are reminded that morning.', press: find.text('Tomorrow'));
  await t.say('More has the time, a person, steps, and repeat.', mark: find.textContaining('More: '));
  await t.say('Press Save.', press: _button('Save'));
  await t.say('Here it is. When it is done, press Finish.', press: find.text('Finish').last);
  await t.say('Type the real amount. It can go in your cash book too.');
  await t.back();

  await t.later();
  await t.say('Press one to open it.', press: find.text('Eid shopping').first);
  await t.say('Tick each step as you do it. The total follows.');
  await t.back();
  await t.say('Collecting money? Open it.', press: find.text('The rest for the plot').first);
  await t.say('Part of it is for when only some of the money comes.', mark: find.text('Part of it'));
  await t.back();
  await t.say('Can I afford it? Press here.', press: find.text('Can I afford it?'));
  await t.tap(find.byType(DropdownButtonFormField<String>));
  await t.tap(find.text('Flat Expenditures').last);
  await t.say('Choose a cash book, and it tells you if the money is enough.');
  await t.close();
  await t.say('Done shows everything finished.', mark: find.widgetWithText(FilterChip, 'Done'));
  await t.reports('There are two: Coming up, and Planned and real.', [
    ('/report/todo-coming', 'Coming up shows what is to pay and to collect.'),
    ('/report/todo-real', 'Planned and real shows what you expected, and the real cost.'),
  ]);
  await t.printed();
}
