import 'package:flutter/material.dart';

import '../../core/routing/app_router.dart';
import '../../data/models/account_type.dart';
import '../../l10n/shared_texts.dart';

sealed class MenuNode {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const MenuNode(this.icon, this.selectedIcon, this.label);

  bool isCurrent(String location);
}

class MenuItem extends MenuNode {
  final String path;

  final String keywords;

  final bool signedInOnly;

  const MenuItem(
    super.icon,
    super.selectedIcon,
    super.label,
    this.path, {
    this.keywords = '',
    this.signedInOnly = false,
  });

  @override
  bool isCurrent(String location) =>
      path == Routes.home ? Routes.isLedger(location) : location == path;
}

class MenuGroup extends MenuNode {
  final List<MenuItem> items;

  const MenuGroup(super.icon, super.selectedIcon, super.label, this.items);

  @override
  bool isCurrent(String location) => items.any((i) => i.isCurrent(location));
}

class MenuSection {
  final String title;
  final List<MenuNode> nodes;
  const MenuSection(this.title, this.nodes);
}

MenuItem get _today => MenuItem(Icons.today_outlined, Icons.today_rounded, texts.today, Routes.today, keywords: texts.menuTodayKeywords);

MenuItem get _home => MenuItem(Icons.home_outlined, Icons.home_rounded, texts.home, Routes.home, keywords: texts.menuHomeKeywords);

MenuItem get _activity => MenuItem(
  Icons.history_rounded,
  Icons.history_rounded,
  texts.activityLog,
  Routes.activity,
  keywords: texts.menuActivityKeywords,
);

List<MenuItem> get _cashBookReports => [
  MenuItem(
    Icons.insights_outlined,
    Icons.insights_rounded,
    texts.insights,
    Routes.insights,
    keywords: texts.menuInsightsKeywords,
  ),
  MenuItem(
    Icons.account_balance_outlined,
    Icons.account_balance_rounded,
    texts.accountSummary,
    Routes.accountSummary,
    keywords: texts.menuAccountSummaryKeywords,
  ),
  MenuItem(
    Icons.receipt_long_outlined,
    Icons.receipt_long_rounded,
    texts.transactions,
    Routes.transactions,
    keywords: texts.menuTransactionsKeywords,
  ),
  MenuItem(
    Icons.picture_as_pdf_outlined,
    Icons.picture_as_pdf_rounded,
    texts.pdfAndCsv,
    Routes.reports,
    keywords: texts.menuReportsKeywords,
  ),
];

List<MenuItem> get _debtReports => [
  MenuItem(
    Icons.account_balance_wallet_outlined,
    Icons.account_balance_wallet_rounded,
    texts.reportBalances,
    '/report/debt-balances',
    keywords: texts.menuDebtBalancesKeywords,
  ),
  MenuItem(
    Icons.event_outlined,
    Icons.event_rounded,
    texts.reportDueDates,
    '/report/debt-due-dates',
    keywords: texts.menuDebtDueDatesKeywords,
  ),
];

List<MenuItem> get _savingsReports => [
  MenuItem(
    Icons.flag_outlined,
    Icons.flag_rounded,
    texts.reportProgress,
    '/report/savings-progress',
    keywords: texts.menuSavingsProgressKeywords,
  ),
  MenuItem(
    Icons.bar_chart_outlined,
    Icons.bar_chart_rounded,
    texts.reportSavedByMonth,
    '/report/savings-by-month',
    keywords: texts.menuSavingsByMonthKeywords,
  ),
];

List<MenuItem> get _committeeReports => [
  MenuItem(
    Icons.donut_large_outlined,
    Icons.donut_large_rounded,
    texts.reportRounds,
    '/report/committee-rounds',
    keywords: texts.menuCommitteeRoundsKeywords,
  ),
  MenuItem(
    Icons.fact_check_outlined,
    Icons.fact_check_rounded,
    texts.reportPayments,
    '/report/committee-payments',
    keywords: texts.menuCommitteePaymentsKeywords,
  ),
];

List<MenuItem> get _billsReports => [
  MenuItem(
    Icons.today_outlined,
    Icons.today_rounded,
    texts.thisMonth,
    '/report/bills-this-month',
    keywords: texts.menuBillsThisMonthKeywords,
  ),
  MenuItem(
    Icons.calendar_month_outlined,
    Icons.calendar_month_rounded,
    texts.reportCostPerYear,
    '/report/bills-cost-per-year',
    keywords: texts.menuBillsCostPerYearKeywords,
  ),
  MenuItem(
    Icons.upcoming_outlined,
    Icons.upcoming_rounded,
    texts.reportComingUp,
    '/report/bills-coming',
    keywords: texts.menuBillsComingKeywords,
  ),
  MenuItem(
    Icons.compare_arrows_rounded,
    Icons.compare_arrows_rounded,
    texts.reportPlannedAndReal,
    '/report/bills-real',
    keywords: texts.menuBillsRealKeywords,
  ),
];

List<MenuItem> get _groupReports => [
  MenuItem(
    Icons.balance_outlined,
    Icons.balance_rounded,
    texts.reportBalances,
    '/report/group-balances',
    keywords: texts.menuGroupBalancesKeywords,
  ),
  MenuItem(
    Icons.pie_chart_outline_rounded,
    Icons.pie_chart_rounded,
    texts.reportSpending,
    '/report/group-spending',
    keywords: texts.menuGroupSpendingKeywords,
  ),
];

List<MenuItem> get _shopReports => [
  MenuItem(
    Icons.point_of_sale_outlined,
    Icons.point_of_sale_rounded,
    texts.reportSales,
    '/report/shop-sales',
    keywords: texts.menuShopSalesKeywords,
  ),
  MenuItem(
    Icons.inventory_2_outlined,
    Icons.inventory_2_rounded,
    texts.reportStock,
    '/report/shop-stock',
    keywords: texts.menuShopStockKeywords,
  ),
  MenuItem(
    Icons.people_alt_outlined,
    Icons.people_alt_rounded,
    texts.reportCustomerDues,
    '/report/shop-dues',
    keywords: texts.menuShopDuesKeywords,
  ),
];

List<MenuItem> get _rentReports => [
  MenuItem(
    Icons.event_available_outlined,
    Icons.event_available_rounded,
    texts.reportCollection,
    '/report/rent-collection',
    keywords: texts.menuRentCollectionKeywords,
  ),
  MenuItem(
    Icons.warning_amber_outlined,
    Icons.warning_amber_rounded,
    texts.reportArrears,
    '/report/rent-arrears',
    keywords: texts.menuRentArrearsKeywords,
  ),
  MenuItem(
    Icons.home_work_outlined,
    Icons.home_work_rounded,
    texts.reportUnits,
    '/report/rent-units',
    keywords: texts.menuRentUnitsKeywords,
  ),
];

List<MenuItem> get _feeReports => [
  MenuItem(
    Icons.event_available_outlined,
    Icons.event_available_rounded,
    texts.reportCollection,
    '/report/fees-collection',
    keywords: texts.menuFeesCollectionKeywords,
  ),
  MenuItem(
    Icons.warning_amber_outlined,
    Icons.warning_amber_rounded,
    texts.reportUnpaid,
    '/report/fees-unpaid',
    keywords: texts.menuFeesUnpaidKeywords,
  ),
  MenuItem(
    Icons.groups_outlined,
    Icons.groups_rounded,
    texts.reportByGroup,
    '/report/fees-by-group',
    keywords: texts.menuFeesByGroupKeywords,
  ),
];

List<MenuItem> get _staffReports => [
  MenuItem(
    Icons.payments_outlined,
    Icons.payments_rounded,
    texts.reportPayroll,
    '/report/staff-payroll',
    keywords: texts.menuStaffPayrollKeywords,
  ),
  MenuItem(
    Icons.request_quote_outlined,
    Icons.request_quote_rounded,
    texts.reportAdvances,
    '/report/staff-advances',
    keywords: texts.menuStaffAdvancesKeywords,
  ),
];

List<MenuItem> get _invoiceReports => [
  MenuItem(
    Icons.point_of_sale_outlined,
    Icons.point_of_sale_rounded,
    texts.reportSales,
    '/report/invoices-sales',
    keywords: texts.menuInvoicesSalesKeywords,
  ),
  MenuItem(
    Icons.hourglass_bottom_outlined,
    Icons.hourglass_bottom_rounded,
    texts.reportOutstanding,
    '/report/invoices-outstanding',
    keywords: texts.menuInvoicesOutstandingKeywords,
  ),
  MenuItem(
    Icons.people_alt_outlined,
    Icons.people_alt_rounded,
    texts.reportByCustomer,
    '/report/invoices-by-customer',
    keywords: texts.menuInvoicesByCustomerKeywords,
  ),
  MenuItem(
    Icons.percent_outlined,
    Icons.percent_rounded,
    texts.reportTax,
    '/report/invoices-tax',
    keywords: texts.menuInvoicesTaxKeywords,
  ),
];

List<MenuItem> get _groceryReports => [
  MenuItem(
    Icons.donut_small_outlined,
    Icons.donut_small_rounded,
    texts.thisMonth,
    '/report/grocery-this-month',
    keywords: texts.menuGroceryThisMonthKeywords,
  ),
  MenuItem(
    Icons.trending_up_outlined,
    Icons.trending_up_rounded,
    texts.reportPriceChanges,
    '/report/grocery-prices',
    keywords: texts.menuGroceryPricesKeywords,
  ),
  MenuItem(
    Icons.calendar_view_month_outlined,
    Icons.calendar_view_month_rounded,
    texts.reportByMonth,
    '/report/grocery-by-month',
    keywords: texts.menuGroceryByMonthKeywords,
  ),
];

List<MenuItem> get _bookingReports => [
  MenuItem(
    Icons.event_note_outlined,
    Icons.event_note_rounded,
    texts.reportBookings,
    '/report/bookings-by-month',
    keywords: texts.menuBookingsByMonthKeywords,
  ),
  MenuItem(
    Icons.inventory_2_outlined,
    Icons.inventory_2_rounded,
    texts.reportUse,
    '/report/bookings-use',
    keywords: texts.menuBookingsUseKeywords,
  ),
  MenuItem(
    Icons.hourglass_bottom_outlined,
    Icons.hourglass_bottom_rounded,
    texts.reportDues,
    '/report/bookings-dues',
    keywords: texts.menuBookingsDuesKeywords,
  ),
  MenuItem(
    Icons.savings_outlined,
    Icons.savings_rounded,
    texts.reportDeposits,
    '/report/bookings-deposits',
    keywords: texts.menuBookingsDepositsKeywords,
  ),
];

List<MenuItem> get _clinicReports => [
  MenuItem(
    Icons.calendar_view_day_outlined,
    Icons.calendar_view_day_rounded,
    texts.reportDailySummary,
    '/report/clinic-daily',
    keywords: texts.menuClinicDailyKeywords,
  ),
  MenuItem(
    Icons.medical_services_outlined,
    Icons.medical_services_rounded,
    texts.reportByDoctor,
    '/report/clinic-doctors',
    keywords: texts.menuClinicDoctorsKeywords,
  ),
  MenuItem(
    Icons.list_alt_outlined,
    Icons.list_alt_rounded,
    texts.reportByService,
    '/report/clinic-services',
    keywords: texts.menuClinicServicesKeywords,
  ),
  MenuItem(
    Icons.hourglass_bottom_outlined,
    Icons.hourglass_bottom_rounded,
    texts.reportPatientDues,
    '/report/clinic-dues',
    keywords: texts.menuClinicDuesKeywords,
  ),
];

List<MenuItem> get _busReports => [
  MenuItem(
    Icons.calendar_view_day_outlined,
    Icons.calendar_view_day_rounded,
    texts.reportDay,
    '/report/bus-day',
    keywords: texts.menuBusDayKeywords,
  ),
  MenuItem(
    Icons.place_outlined,
    Icons.place_rounded,
    texts.reportDestinations,
    '/report/bus-destinations',
    keywords: texts.menuBusDestinationsKeywords,
  ),
  MenuItem(
    Icons.calendar_month_outlined,
    Icons.calendar_month_rounded,
    texts.reportByMonth,
    '/report/bus-by-month',
    keywords: texts.menuBusByMonthKeywords,
  ),
  MenuItem(
    Icons.route_outlined,
    Icons.route_rounded,
    texts.reportRoutesAndBuses,
    '/report/bus-routes',
    keywords: texts.menuBusRoutesKeywords,
  ),
  MenuItem(
    Icons.event_available_outlined,
    Icons.event_available_rounded,
    texts.reportComingDays,
    '/report/bus-coming',
    keywords: texts.menuBusComingKeywords,
  ),
  MenuItem(
    Icons.pending_actions_outlined,
    Icons.pending_actions_rounded,
    texts.reportDues,
    '/report/bus-dues',
    keywords: texts.menuBusDuesKeywords,
  ),
];

List<MenuItem> get _tailorReports => [
  MenuItem(
    Icons.calendar_month_outlined,
    Icons.calendar_month_rounded,
    texts.reportOrders,
    '/report/tailor-orders',
    keywords: texts.menuTailorOrdersKeywords,
  ),
  MenuItem(
    Icons.content_cut_rounded,
    Icons.content_cut_rounded,
    texts.reportWork,
    '/report/tailor-work',
    keywords: texts.menuTailorWorkKeywords,
  ),
  MenuItem(
    Icons.checkroom_outlined,
    Icons.checkroom_rounded,
    texts.reportGarments,
    '/report/tailor-garments',
    keywords: texts.menuTailorGarmentsKeywords,
  ),
  MenuItem(
    Icons.pending_actions_outlined,
    Icons.pending_actions_rounded,
    texts.reportDues,
    '/report/tailor-dues',
    keywords: texts.menuTailorDuesKeywords,
  ),
];

List<MenuItem> get _instalmentReports => [
  MenuItem(
    Icons.calendar_month_outlined,
    Icons.calendar_month_rounded,
    texts.reportCollection,
    '/report/instalments-collection',
    keywords: texts.menuInstalmentsCollectionKeywords,
  ),
  MenuItem(
    Icons.pending_actions_outlined,
    Icons.pending_actions_rounded,
    texts.reportLate,
    '/report/instalments-late',
    keywords: texts.menuInstalmentsLateKeywords,
  ),
  MenuItem(
    Icons.event_outlined,
    Icons.event_rounded,
    texts.reportComingMonths,
    '/report/instalments-coming',
    keywords: texts.menuInstalmentsComingKeywords,
  ),
  MenuItem(
    Icons.view_list_outlined,
    Icons.view_list_rounded,
    texts.reportPlans,
    '/report/instalments-plans',
    keywords: texts.menuInstalmentsPlansKeywords,
  ),
];

/// A type's reports: labels, icons and addresses only, so no type's screens come with the first download. A type not here has no Reports group.
Map<AccountType, List<MenuItem>> get typeReports => {
  AccountType.expense: _cashBookReports,
  AccountType.debt: _debtReports,
  AccountType.savings: _savingsReports,
  AccountType.committee: _committeeReports,
  AccountType.bills: _billsReports,
  AccountType.group: _groupReports,
  AccountType.shop: [..._shopReports, ..._cashBookReports],
  AccountType.rent: _rentReports,
  AccountType.fees: _feeReports,
  AccountType.staff: _staffReports,
  AccountType.invoices: _invoiceReports,
  AccountType.grocery: _groceryReports,
  AccountType.bookings: _bookingReports,
  AccountType.clinic: _clinicReports,
  AccountType.bus: _busReports,
  AccountType.tailor: _tailorReports,
  AccountType.instalments: _instalmentReports,
};

MenuSection get _manage => MenuSection(texts.menuManage, [
  MenuItem(
    Icons.folder_shared_outlined,
    Icons.folder_shared_rounded,
    texts.accounts,
    Routes.accounts,
    keywords: texts.menuAccountsKeywords,
  ),
  MenuItem(
    Icons.group_outlined,
    Icons.group_rounded,
    texts.sharing,
    Routes.sharing,
    keywords: texts.menuSharingKeywords,
    signedInOnly: true,
  ),
  MenuItem(
    Icons.cloud_sync_outlined,
    Icons.cloud_sync_rounded,
    texts.backupAndRestore,
    Routes.backup,
    keywords: texts.menuBackupKeywords,
  ),
]);

MenuSection get _app => MenuSection(texts.menuApp, [
  MenuItem(
    Icons.settings_outlined,
    Icons.settings_rounded,
    texts.settings,
    Routes.settings,
    keywords: texts.menuSettingsKeywords,
  ),
  MenuItem(
    Icons.help_outline_rounded,
    Icons.help_rounded,
    texts.help,
    Routes.help,
    keywords: texts.menuHelpKeywords,
  ),
]);

/// The menu while an account of [type] is open; null is a type this version does not know.
List<MenuSection> menuFor(AccountType? type) {
  final reports = typeReports[type] ?? const <MenuItem>[];
  return [
    MenuSection(type?.label ?? texts.account, [
      _today,
      _home,
      if (reports.isNotEmpty) MenuGroup(Icons.assessment_outlined, Icons.assessment_rounded, texts.reports, reports),
      // The activity log lists changes to cash book lines, which no other type has.
      if (type?.cashBook ?? false) _activity,
    ]),
    _manage,
    _app,
  ];
}

Iterable<MenuItem> menuItems(AccountType? type) sync* {
  for (final section in menuFor(type)) {
    for (final node in section.nodes) {
      switch (node) {
        case MenuItem():
          yield node;
        case MenuGroup():
          yield* node.items;
      }
    }
  }
}
