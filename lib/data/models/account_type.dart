import 'dart:ui' show Color;

import '../../l10n/shared_texts.dart';

enum AccountSection {
  personal,
  business;

  String get label => this == personal ? texts.sectionPersonal : texts.sectionBusiness;
}

enum AccountType {
  expense(
    AccountSection.personal,
    Color(0xFF0A7D48),
    ready: true,
    cashBook: true,
  ),
  debt(
    AccountSection.personal,
    Color(0xFFC2410C),
    ready: true,
  ),
  savings(
    AccountSection.personal,
    Color(0xFF0369A1),
    ready: true,
  ),
  committee(
    AccountSection.personal,
    Color(0xFF7C3AED),
    ready: true,
  ),
  bills(
    AccountSection.personal,
    Color(0xFFBE185D),
    ready: true,
  ),
  group(
    AccountSection.personal,
    Color(0xFFB45309),
    ready: true,
  ),
  shop(
    AccountSection.business,
    Color(0xFF0F766E),
    ready: true,
    // Every sale is a Cash In line, so reports and transfers include shops.
    cashBook: true,
  ),
  rent(
    AccountSection.business,
    Color(0xFF4338CA),
    ready: true,
  ),
  fees(
    AccountSection.business,
    Color(0xFF4D7C0F),
    ready: true,
  ),
  staff(
    AccountSection.business,
    Color(0xFF475569),
    ready: true,
  ),
  invoices(
    AccountSection.business,
    Color(0xFF1D4ED8),
    ready: true,
  ),
  grocery(
    AccountSection.personal,
    Color(0xFFB91C1C),
    ready: true,
  ),
  bookings(
    AccountSection.business,
    Color(0xFF0E7490),
    ready: true,
  ),
  clinic(
    AccountSection.business,
    Color(0xFFA21CAF),
    ready: true,
  ),
  bus(
    AccountSection.business,
    Color(0xFF9F1239),
    ready: true,
  ),
  tailor(
    AccountSection.business,
    Color(0xFF7A6C00),
    ready: true,
  ),
  instalments(
    AccountSection.business,
    Color(0xFF1E3A8A),
    ready: true,
  );

  final AccountSection section;

  /// The tile colour in [icon] is this same colour, written into the SVG file: change both together.
  final Color color;

  final bool ready;

  final bool cashBook;

  const AccountType(
    this.section,
    this.color, {
    this.ready = false,
    this.cashBook = false,
  });

  String get label => labelIn(texts);

  String labelIn(SharedTexts t) => switch (this) {
    expense => t.typeExpense,
    debt => t.typeDebt,
    savings => t.typeSavings,
    committee => t.typeCommittee,
    bills => t.typeBills,
    group => t.typeGroup,
    shop => t.typeShop,
    rent => t.typeRent,
    fees => t.typeFees,
    staff => t.typeStaff,
    invoices => t.typeInvoices,
    grocery => t.typeGrocery,
    bookings => t.typeBookings,
    clinic => t.typeClinic,
    bus => t.typeBus,
    tailor => t.typeTailor,
    instalments => t.typeInstalments,
  };

  String get description => switch (this) {
    expense => texts.typeExpenseText,
    debt => texts.typeDebtText,
    savings => texts.typeSavingsText,
    committee => texts.typeCommitteeText,
    bills => texts.typeBillsText,
    group => texts.typeGroupText,
    shop => texts.typeShopText,
    rent => texts.typeRentText,
    fees => texts.typeFeesText,
    staff => texts.typeStaffText,
    invoices => texts.typeInvoicesText,
    grocery => texts.typeGroceryText,
    bookings => texts.typeBookingsText,
    clinic => texts.typeClinicText,
    bus => texts.typeBusText,
    tailor => texts.typeTailorText,
    instalments => texts.typeInstalmentsText,
  };

  /// The word saved in `account_types`. An Expense Tracker saves no row.
  String? get code => this == expense ? null : name;

  String get icon => 'assets/icons/types/$name.svg';

  /// Null when this version does not know the type (made by a newer version of the app, or a Project from an older one).
  static AccountType? fromCode(String? code) => switch (code) {
    null => expense,
    // A Financial To-do, a type of its own until Phase 30. Its saved code is never changed: older versions open it by that.
    'todo' => bills,
    _ => values.where((t) => t.code == code).firstOrNull,
  };
}
