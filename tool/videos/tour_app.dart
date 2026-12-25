part of '../../test/screenshots_test.dart';

/// The whole app in one video: the main screen, the account types and the reports.
final _appTour = (
  () async {
    final (s, l) = await _seed(debts: true, savings: true, group: true, shop: true, rent: true);
    await l.selectAccount(l.accounts.firstWhere((a) => a.name == 'Flat Expenditures'));
    return (s, l);
  },
  _cashFlowTour,
);

Future<void> _cashFlowTour(WidgetTester tester) async {
  final t = _Tour.app(
    tester,
    card: 'Every kind of account, in one app',
    opening: 'This is Cash Flow. It keeps every kind of account, for home and for work.',
  );
  Finder tile(AccountType type) => find.ancestor(of: find.text(type.label), matching: find.byType(InkWell)).first;
  Finder row(String name) => find.ancestor(of: find.text(name).last, matching: find.byType(InkWell)).first;
  Future<void> open(String name) async {
    t.go('/accounts');
    await t.settle();
    await t.tap(find.text(name));
  }

  Finder pill() => find.ancestor(of: find.textContaining('Flat'), matching: find.byType(InkWell)).first;

  await t.say('This is the main screen. It shows one account, day by day.');
  await t.say('The large buttons are for what you do every day.', marks: [_big('Cash In'), _big('Cash Out')]);
  await t.say('Below are the totals. The balance is what you have now.', area: t.totals('Total Cash In'));
  await t.say('Here you choose a day, a week, a month or a year.', marks: [find.text('All').first, find.text('Yearly')]);
  await t.say('On top is the name of the account. Press it.', press: pill());
  await t.say('All your accounts are here. Press one to open it.', press: find.text('Money lent'));
  await t.say('Each type of account has its own main screen, made for its work.');

  await t.say('To open a new account, press the plus.', press: find.byTooltip('Add account'));
  await t.say(
    'For home: cash, debts, savings, bills, a committee, group costs, groceries, plans.',
    marks: [tile(AccountType.expense), tile(AccountType.savings), tile(AccountType.grocery), tile(AccountType.todo)],
  );
  await t.on(tile(AccountType.instalments));
  await t.say(
    'For work: a shop, rent, fees, salaries, projects and invoices.',
    marks: [tile(AccountType.shop), tile(AccountType.fees), tile(AccountType.staff), tile(AccountType.invoices)],
  );
  await t.say(
    'Also bookings, a clinic, a bus, a tailor and instalments.',
    marks: [tile(AccountType.bookings), tile(AccountType.bus), tile(AccountType.tailor), tile(AccountType.instalments)],
  );
  await t.say('Press the type you want.', press: tile(AccountType.staff));
  await t.say('Give it a name, and press Create.', typed: [(find.byType(TextField).first, 'My shop staff')]);
  await t.close();

  await t.say('The moon makes the app dark, or light again.', press: find.byTooltip('Dark mode'));
  await t.say('Not sure how? The question mark explains every type.', mark: find.byTooltip('Help'));
  await t.tap(find.byTooltip('Light mode'));

  await open('Flat Expenditures');
  await t.reports('The reports are here. A cash book has four.', [
    ('/insights', 'Insights shows charts of the money that came in and went out.'),
    ('/account-summary', 'Account summary compares all your cash books.'),
    ('/transactions', 'Transactions lists every entry.'),
    ('/reports', 'PDF and CSV makes a file, to keep, send or print.'),
  ]);
  await open('Corner Store');
  await t.tap(find.byTooltip('Menu'));
  await t.say('Each type has its own. A shop has sales, stock and customer dues.', marks: [for (final name in ['Sales', 'Stock', 'Customer dues']) row(name)]);
  t.go('/report/shop-sales');
  await t.settle();
  await t.printed();

  t.go('/accounts');
  await t.settle();
  await t.tap(find.byTooltip('Options').first);
  await t.say('In Accounts, share one with your family or partner. They can edit, or only look.', mark: find.text('Share'));
  await t.close();
  t.go('/settings');
  await t.settle();
  await t.say('Settings has your name, the currency and the reminders.');
  t.go('/backup');
  await t.settle();
  await t.say('Backup saves everything in a file.', mark: find.text('Export backup'));
  await t.say('It works without internet. Sign in with Google to keep your accounts online too.', mark: t.block(find.text('Cloud sync')));
}

Finder _big(String label) => find.ancestor(of: find.text(label).last, matching: find.byType(InkWell)).first;
