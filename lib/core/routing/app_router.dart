import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../state/ledger_controller.dart';
import '../../ui/accounts/accounts_page.dart';
import '../../ui/activity/activity_page.dart';
import '../../ui/backup/backup_page.dart';
import '../../ui/entry/entry_form_page.dart';
import '../../ui/help/help_page.dart';
import '../../ui/help/how_to_use_page.dart';
import '../../ui/home/account_screen.dart';
import '../../ui/navigation/app_shell.dart';
import '../../ui/reports/account_summary_page.dart';
import '../../ui/reports/all_transactions_page.dart';
import '../../ui/legal/privacy_policy_page.dart';
import '../../ui/reports/insights_page.dart';
import '../../ui/reports/reports_page.dart';
import '../../ui/settings/delete_account_page.dart';
import '../../ui/settings/settings_page.dart';
import '../../ui/sharing/join_page.dart';
import '../../ui/sharing/notifications_page.dart';
import '../../ui/sharing/sharing_hub_page.dart';
import '../../ui/transfer/transfer_page.dart';
import '../utils/responsive.dart';

/// Every screen with its own address. On the web these are real paths
/// (pushState), so refresh, Back and bookmarks land on the same screen.
///
/// The ledger lives at `/account/<uuid>`: the account is what is shown, so
/// it is part of the path; period, date and search are how it is shown, so
/// they ride in the query. `/` opens the current account.
///
/// Only pages and the Cash In / Cash Out popups have addresses. Other
/// popups (entry details, edit, share, confirmations, pickers) are
/// transient and close on refresh.
class Routes {
  Routes._();

  static const home = '/';
  static const cashIn = 'cash-in';
  static const cashOut = 'cash-out';
  static const insights = '/insights';
  static const accountSummary = '/account-summary';
  static const transactions = '/transactions';
  static const reports = '/reports';
  static const activity = '/activity';
  static const accounts = '/accounts';
  static const transfer = '/transfer';
  static const backup = '/backup';
  static const settings = '/settings';

  /// Not `/delete-account`: that is the public page in `web/delete-account`,
  /// the address given to Google Play, which links here.
  static const deleteAccount = '/settings/delete-account';
  static const help = '/help';
  static const howToUse = '/how-to-use';
  // Not /privacy: that is the public HTML page (web/privacy/index.html).
  static const privacyPolicy = '/privacy-policy';
  static const sharing = '/sharing';
  static const notifications = '/notifications';

  /// An invitation to an account, as a link or QR code.
  static String join(String code) => '/join/$code';

  /// The ledger of the account with [id].
  static String account(String id) => '/account/$id';

  /// The Cash In or Cash Out popup over the account with [accountId].
  static String newEntry(EntryType type, String accountId) =>
      '${account(accountId)}/${type.isIn ? cashIn : cashOut}';

  /// Whether [path] shows the ledger (directly or under a popup), and so
  /// carries the ledger view in its address.
  static bool carriesView(String path) => path == home || path.startsWith('/account/');

  /// Whether [path] is the ledger itself, with no popup over it.
  static bool isLedger(String path) =>
      path == home || (path.startsWith('/account/') && path.split('/').length == 3);

  /// [path] with [query] appended, or [path] alone when [query] is empty.
  static String withQuery(String path, Map<String, String> query) =>
      query.isEmpty ? path : '$path?${Uri(queryParameters: query).query}';
}

/// Opens a page route as a centred dialog, so a popup can have an address
/// and still look like a popup on desktop.
class DialogPage<T> extends Page<T> {
  final Widget child;
  final double width;
  final double height;

  const DialogPage({
    super.key,
    super.name,
    required this.child,
    this.width = 560,
    this.height = 640,
  });

  @override
  Route<T> createRoute(BuildContext context) => DialogRoute<T>(
    context: context,
    settings: this,
    builder: (ctx) {
      final size = MediaQuery.sizeOf(ctx);
      return Dialog(
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(24),
        child: SizedBox(
          width: width,
          height: math.min(height, size.height - 48),
          child: child,
        ),
      );
    },
  );
}

GoRouter buildRouter(
  LedgerController ledger, {
  String initialLocation = Routes.home,
}) {
  // Pages live inside the shell (beside the desktop sidebar). The Cash In /
  // Cash Out popups sit above it on the root navigator, so their backdrop
  // covers the whole window.
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  // Both popups share a key, so switching Cash In <-> Cash Out inside the
  // form updates the address without closing and reopening it.
  const entryKey = ValueKey('new-entry');

  Page<void> entryPage(
    BuildContext context,
    GoRouterState state,
    EntryType type,
  ) {
    final form = EntryFormPage(type: type, routed: true);
    if (context.isPhone) {
      return MaterialPage(key: entryKey, name: state.uri.path, child: form);
    }
    return DialogPage(key: entryKey, name: state.uri.path, child: form);
  }

  // Explicit MaterialPages: go_router's own MaterialApp detection can miss
  // and fall back to pages with no transition. These animate exactly like
  // Navigator.push did, using the theme's page transitions.
  Page<void> material(GoRouterState state, Widget child) =>
      MaterialPage(key: state.pageKey, name: state.uri.path, child: child);

  GoRoute page(String path, Widget Function() build) => GoRoute(
    path: path.substring(1),
    pageBuilder: (_, state) => material(state, build()),
  );

  // The ledger is one page whatever account it shows: a fixed key, so
  // switching accounts updates it in place instead of animating a new page.
  // The account's type picks what that page shows.
  Page<void> ledgerPage(GoRouterState state) =>
      MaterialPage(key: const ValueKey('ledger'), name: state.uri.path, child: const AccountScreen());

  /// `/` and old `?account=<uuid>` links open the ledger of that account
  /// (or the current one) at its own address.
  String? homeRedirect(GoRouterState state) {
    if (state.uri.path != Routes.home) return null;
    final query = {...state.uri.queryParameters};
    final asked = query.remove('account');
    final id = ledger.accounts.any((a) => a.id == asked) ? asked! : ledger.current?.id;
    return id == null ? null : Routes.withQuery(Routes.account(id), query);
  }

  /// Opening `/account/<uuid>` opens that account. An unknown or deleted
  /// one falls back to the current account, keeping the rest of the address.
  Future<String?> accountRedirect(GoRouterState state) async {
    final id = state.pathParameters['id'];
    final account = ledger.accounts.where((a) => a.id == id).firstOrNull;
    if (account == null) {
      final current = ledger.current;
      if (current == null) return null;
      final rest = state.uri.pathSegments.skip(2).map((s) => '/$s').join();
      return Routes.withQuery('${Routes.account(current.id)}$rest', state.uri.queryParameters);
    }
    if (account.id != ledger.current?.id) await ledger.selectAccount(account);
    // An address that names a period, date or search (a refresh, a
    // bookmark, a shared link) sets the view. A bare one keeps the view.
    final query = state.uri.queryParameters;
    final view = {for (final k in LedgerController.viewKeys) if (query.containsKey(k)) k: query[k]!};
    if (view.isNotEmpty && !mapEquals(view, ledger.viewQuery)) await ledger.applyQuery(query);
    return null;
  }

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    redirect: (_, state) => homeRedirect(state),
    // Unknown addresses go home rather than to an error screen.
    onException: (_, _, router) => router.go(Routes.home),
    routes: [
      ShellRoute(
        builder: (_, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: Routes.home,
            pageBuilder: (_, state) => ledgerPage(state),
            routes: [
              page(Routes.insights, () => const InsightsPage()),
              page(Routes.accountSummary, () => const AccountSummaryPage()),
              page(Routes.transactions, () => const AllTransactionsPage()),
              page(Routes.reports, () => const ReportsPage()),
              page(Routes.activity, () => const ActivityPage()),
              page(Routes.accounts, () => const AccountsPage()),
              page(Routes.transfer, () => const TransferPage()),
              page(Routes.backup, () => const BackupPage()),
              page(Routes.settings, () => const SettingsPage()),
              page(Routes.deleteAccount, () => const DeleteAccountPage()),
              page(Routes.help, () => const HelpPage()),
              page(Routes.howToUse, () => const HowToUsePage()),
              page(Routes.privacyPolicy, () => const PrivacyPolicyPage()),
              page(Routes.sharing, () => const SharingHubPage()),
              page(Routes.notifications, () => const NotificationsPage()),
              GoRoute(
                path: 'join/:code',
                pageBuilder: (_, state) => material(state, JoinPage(code: state.pathParameters['code']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/account/:id',
            redirect: (_, state) => accountRedirect(state),
            pageBuilder: (_, state) => ledgerPage(state),
            routes: [
              for (final type in EntryType.values)
                GoRoute(
                  path: type.isIn ? Routes.cashIn : Routes.cashOut,
                  parentNavigatorKey: rootKey,
                  // Viewers cannot add entries, even by typing the address.
                  redirect: (_, state) => ledger.canEdit
                      ? null
                      : Routes.withQuery(
                          Routes.account(state.pathParameters['id']!),
                          state.uri.queryParameters,
                        ),
                  pageBuilder: (context, state) =>
                      entryPage(context, state, type),
                ),
            ],
          ),
        ],
      ),
    ],
  );
}
