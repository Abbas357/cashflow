import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../services/update_check.dart';
import '../../state/ledger_controller.dart';
import '../accounts/type_icon.dart';
import '../bills/bills_home.dart';
import '../committee/committee_home.dart';
import '../debt/debt_home.dart';
import '../fees/fees_home.dart';
import '../group/group_home.dart';
import '../navigation/app_menu.dart';
import '../project/project_home.dart';
import '../rent/rent_home.dart';
import '../savings/savings_home.dart';
import '../shop/shop_home.dart';
import '../staff/staff_home.dart';
import 'home_page.dart';
import 'widgets/account_switcher.dart';

/// The open account's screen, picked by its type. A phase that switches a
/// type on adds its screen to the switch below.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // While loading there is no account yet; the cash book shows the spinner.
    final type = context.select<LedgerController, AccountType?>(
      (l) => l.current == null ? AccountType.expense : l.current!.type,
    );
    if (type == null || !type.ready) return UpdateNotice(type: type);
    return switch (type) {
      AccountType.expense => const HomePage(),
      AccountType.debt => const DebtHome(),
      AccountType.savings => const SavingsHome(),
      AccountType.committee => const CommitteeHome(),
      AccountType.bills => const BillsHome(),
      AccountType.group => const GroupHome(),
      AccountType.shop => const ShopHome(),
      AccountType.rent => const RentHome(),
      AccountType.fees => const FeesHome(),
      AccountType.staff => const StaffHome(),
      AccountType.project => const ProjectHome(),
    };
  }
}

/// For an account this version cannot open: not built yet, or made by a
/// newer version. It offers nothing that writes, so no cash entry can land
/// in an account of another type.
class UpdateNotice extends StatelessWidget {
  /// Null when the type is unknown to this version.
  final AccountType? type;

  const UpdateNotice({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final kind = type == null ? 'made with a newer version of Cash Flow' : 'a ${type!.label}';
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: phone
            ? Builder(
                builder: (ctx) => IconButton(
                  tooltip: 'Menu',
                  icon: const Icon(Icons.menu_rounded),
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
              )
            : null,
        titleSpacing: phone ? 0 : 20,
        title: const AccountTitle(),
      ),
      drawer: phone ? const AppMenu() : null,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TypeIcon(type, size: 72),
                const SizedBox(height: 18),
                Text('Update Cash Flow to open this account', style: t.titleMedium, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  'This account is $kind, which this version of the app cannot open yet. '
                  'Its data is safe and stays as it is. Update the app to open it.',
                  style: t.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    if (kIsWeb)
                      FilledButton.icon(
                        onPressed: UpdateCheck.reload,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reload the app'),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => showAccountSwitcher(context),
                      icon: const Icon(Icons.folder_open_rounded),
                      label: const Text('Open another account'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
