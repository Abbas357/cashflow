import 'dart:ui' show Color;

enum AccountSection {
  personal('Personal'),
  business('Business');

  final String label;
  const AccountSection(this.label);
}

/// Every kind of account, in the order the Add account grid shows them.
///
/// The one place a type is described. A phase switches its type on by
/// setting `ready: true` on its line, and adds its screen in
/// `lib/ui/home/account_screen.dart`.
enum AccountType {
  expense(
    'Expense Tracker',
    'A cash book: money in and money out',
    AccountSection.personal,
    Color(0xFF0A7D48),
    ready: true,
    cashBook: true,
  ),
  debt(
    'Debt Tracker',
    'Money lent and borrowed, person by person',
    AccountSection.personal,
    Color(0xFFC2410C),
    ready: true,
  ),
  savings(
    'Savings Goal',
    'Saving towards a target amount by a date',
    AccountSection.personal,
    Color(0xFF0369A1),
    ready: true,
  ),
  committee(
    'Committee',
    'Group savings: everyone pays each round, one member takes the pot',
    AccountSection.personal,
    Color(0xFF7C3AED),
    ready: true,
  ),
  bills(
    'Bills and Subscriptions',
    'Repeating bills with due dates',
    AccountSection.personal,
    Color(0xFFBE185D),
    ready: true,
  ),
  group(
    'Group Expenses',
    'A trip, shared flat or dinner split between people',
    AccountSection.personal,
    Color(0xFFB45309),
    ready: true,
  ),
  shop(
    'Shop',
    'A point of sale with products, barcodes and stock',
    AccountSection.business,
    Color(0xFF0F766E),
    ready: true,
    // Every sale is a Cash In line, so reports and transfers include shops.
    cashBook: true,
  ),
  rent(
    'Rent and Tenants',
    'Properties rented out, month by month',
    AccountSection.business,
    Color(0xFF4338CA),
    ready: true,
  ),
  fees(
    'Fee Collection',
    'An academy, tuition or gym with monthly fees',
    AccountSection.business,
    Color(0xFF4D7C0F),
    ready: true,
  ),
  staff(
    'Staff and Salary',
    'Employees, advances and monthly pay',
    AccountSection.business,
    Color(0xFF475569),
    ready: true,
  ),
  project(
    'Project',
    'One job with a budget, costs and client payments',
    AccountSection.business,
    Color(0xFF854D0E),
    ready: true,
  );

  final String label;
  final String description;
  final AccountSection section;
  final Color color;

  /// Built in this version of the app, so it can be created and opened.
  final bool ready;

  /// Keeps Cash In and Cash Out entries, so reports and transfers include it.
  final bool cashBook;

  const AccountType(
    this.label,
    this.description,
    this.section,
    this.color, {
    this.ready = false,
    this.cashBook = false,
  });

  /// The word saved in `account_types`. An Expense Tracker saves no row.
  String? get code => this == expense ? null : name;

  String get icon => 'assets/icons/types/$name.svg';

  /// The type saved as [code], or null when this version does not know it
  /// (made by a newer version of the app).
  static AccountType? fromCode(String? code) =>
      code == null ? expense : values.where((t) => t.code == code).firstOrNull;
}
