import 'package:flutter/material.dart';

import '../../core/routing/app_router.dart';
import '../../data/models/account_type.dart';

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

const _home = MenuItem(Icons.home_outlined, Icons.home_rounded, 'Home', Routes.home, keywords: 'start account');

const _activity = MenuItem(
  Icons.history_rounded,
  Icons.history_rounded,
  'Activity log',
  Routes.activity,
  keywords: 'history changes edits',
);

const _cashBookReports = [
  MenuItem(
    Icons.insights_outlined,
    Icons.insights_rounded,
    'Insights',
    Routes.insights,
    keywords: 'reports charts trends spending',
  ),
  MenuItem(
    Icons.account_balance_outlined,
    Icons.account_balance_rounded,
    'Account summary',
    Routes.accountSummary,
    keywords: 'reports balances',
  ),
  MenuItem(
    Icons.receipt_long_outlined,
    Icons.receipt_long_rounded,
    'Transactions',
    Routes.transactions,
    keywords: 'reports entries list all accounts',
  ),
  MenuItem(
    Icons.picture_as_pdf_outlined,
    Icons.picture_as_pdf_rounded,
    'PDF and CSV',
    Routes.reports,
    keywords: 'reports export print all accounts',
  ),
];

// Addresses are written out, not built with Routes.report, so these stay constants.
const _debtReports = [
  MenuItem(
    Icons.account_balance_wallet_outlined,
    Icons.account_balance_wallet_rounded,
    'Balances',
    '/report/debt-balances',
    keywords: 'reports people owe given taken settled',
  ),
  MenuItem(
    Icons.event_outlined,
    Icons.event_rounded,
    'Due dates',
    '/report/debt-due-dates',
    keywords: 'reports overdue this week later',
  ),
];

const _savingsReports = [
  MenuItem(
    Icons.flag_outlined,
    Icons.flag_rounded,
    'Progress',
    '/report/savings-progress',
    keywords: 'reports goals target pace',
  ),
  MenuItem(
    Icons.bar_chart_outlined,
    Icons.bar_chart_rounded,
    'Saved by month',
    '/report/savings-by-month',
    keywords: 'reports months added withdrawn chart',
  ),
];

const _committeeReports = [
  MenuItem(
    Icons.donut_large_outlined,
    Icons.donut_large_rounded,
    'Rounds',
    '/report/committee-rounds',
    keywords: 'reports pot collected taken',
  ),
  MenuItem(
    Icons.fact_check_outlined,
    Icons.fact_check_rounded,
    'Payments',
    '/report/committee-payments',
    keywords: 'reports members paid behind late',
  ),
];

const _billsReports = [
  MenuItem(
    Icons.today_outlined,
    Icons.today_rounded,
    'This month',
    '/report/bills-this-month',
    keywords: 'reports due paid overdue',
  ),
  MenuItem(
    Icons.calendar_month_outlined,
    Icons.calendar_month_rounded,
    'Cost per year',
    '/report/bills-cost-per-year',
    keywords: 'reports yearly monthly subscriptions total',
  ),
];

const _groupReports = [
  MenuItem(
    Icons.balance_outlined,
    Icons.balance_rounded,
    'Balances',
    '/report/group-balances',
    keywords: 'reports paid share settle who pays whom',
  ),
  MenuItem(
    Icons.pie_chart_outline_rounded,
    Icons.pie_chart_rounded,
    'Spending',
    '/report/group-spending',
    keywords: 'reports by person by title',
  ),
];

/// A type's reports: labels, icons and addresses only, so no type's screens come with the first download. A type not here has no Reports group.
const typeReports = <AccountType, List<MenuItem>>{
  AccountType.expense: _cashBookReports,
  AccountType.debt: _debtReports,
  AccountType.savings: _savingsReports,
  AccountType.committee: _committeeReports,
  AccountType.bills: _billsReports,
  AccountType.group: _groupReports,
  AccountType.shop: _cashBookReports,
};

const _manage = MenuSection('Manage', [
  MenuItem(
    Icons.folder_shared_outlined,
    Icons.folder_shared_rounded,
    'Accounts',
    Routes.accounts,
    keywords: 'share rename delete',
  ),
  MenuItem(
    Icons.group_outlined,
    Icons.group_rounded,
    'Sharing',
    Routes.sharing,
    keywords: 'invitations invite people members shared with me qr email',
    signedInOnly: true,
  ),
  MenuItem(
    Icons.cloud_sync_outlined,
    Icons.cloud_sync_rounded,
    'Backup and restore',
    Routes.backup,
    keywords: 'export import file',
  ),
]);

const _app = MenuSection('App', [
  MenuItem(
    Icons.settings_outlined,
    Icons.settings_rounded,
    'Settings',
    Routes.settings,
    keywords: 'currency theme profile',
  ),
  MenuItem(Icons.help_outline_rounded, Icons.help_rounded, 'Help and about', Routes.help, keywords: 'faq version'),
  MenuItem(
    Icons.menu_book_outlined,
    Icons.menu_book_rounded,
    'How to use the app',
    Routes.howToUse,
    keywords: 'guide help tutorial',
  ),
]);

/// The menu while an account of [type] is open; null is a type this version does not know.
List<MenuSection> menuFor(AccountType? type) {
  final reports = typeReports[type] ?? const <MenuItem>[];
  return [
    MenuSection(type?.label ?? 'Account', [
      _home,
      if (reports.isNotEmpty) MenuGroup(Icons.assessment_outlined, Icons.assessment_rounded, 'Reports', reports),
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
