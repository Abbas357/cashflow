import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../services/update_check.dart';
import '../../state/ledger_controller.dart';
import '../accounts/type_icon.dart';
import '../navigation/app_menu.dart';
import '../parts.dart';
import '../widgets/common.dart';
import '../widgets/part.dart';
import 'home_page.dart';
import 'widgets/account_switcher.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // While loading there is no account yet; the cash book shows the spinner.
    final type = context.select<LedgerController, AccountType?>(
      (l) => l.current == null ? AccountType.expense : l.current!.type,
    );
    if (type == null || !type.ready) {
      return context.select<LedgerController, bool>((l) => l.current!.isProject) ? const _ProjectNotice() : _UpdateNotice(type);
    }
    if (type == AccountType.expense) return const AmountVeil(child: HomePage());
    return PartView(
      typeParts[type]!,
      () => AmountVeil(child: typeHome(type)),
      key: ValueKey(type),
      frame: (body) => _TypeFrame(body: body),
    );
  }
}

/// The bar and the menu every account screen has, so the account can still be changed while its own screen is not there.
class _TypeFrame extends StatelessWidget {
  final Widget body;

  const _TypeFrame({required this.body});

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: phone ? const MenuButton() : null,
        titleSpacing: phone ? 0 : 20,
        title: const AccountTitle(),
      ),
      drawer: phone ? const AppMenu() : null,
      body: body,
    );
  }
}

class _UpdateNotice extends StatelessWidget {
  final AccountType? type;

  const _UpdateNotice(this.type);

  @override
  Widget build(BuildContext context) {
    final kind = type == null ? 'made with a newer version of Cash Flow' : 'a ${type!.label}';
    return _Notice(
      type: type,
      title: 'Update Cash Flow to open this account',
      text:
          'This account is $kind, which this version of the app cannot open yet. '
          'Its data is safe and stays as it is. Update the app to open it.',
      actions: [
        if (kIsWeb)
          FilledButton.icon(
            onPressed: UpdateCheck.reload,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Reload the app'),
          ),
      ],
    );
  }
}

class _ProjectNotice extends StatelessWidget {
  const _ProjectNotice();

  Future<void> _delete(BuildContext context, Account a) async {
    final ok = await confirm(
      context,
      title: 'Delete "${a.name}"?',
      message: a.isShared
          ? 'The account will be removed, also for the people it is shared with.'
          : 'The account will be removed.',
    );
    if (ok && context.mounted) await context.read<LedgerController>().deleteAccount(a);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.select<LedgerController, Account?>((l) => l.current);
    final mine = a?.role == AccountRole.owner;
    return _Notice(
      title: 'Project accounts are no longer part of Cash Flow',
      text:
          'This account can no longer be opened. Your other accounts are as they were. '
          '${mine ? 'You can delete it, or leave it here.' : 'Only its owner can delete it.'}',
      actions: [
        if (mine)
          OutlinedButton.icon(
            onPressed: () => _delete(context, a!),
            style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Delete this account'),
          ),
      ],
    );
  }
}

/// It offers nothing that writes an entry, so none can land in an account of another type.
class _Notice extends StatelessWidget {
  final AccountType? type;
  final String title;
  final String text;
  final List<Widget> actions;

  const _Notice({this.type, required this.title, required this.text, required this.actions});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return _TypeFrame(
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
                Text(title, style: t.titleMedium, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(text, style: t.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ...actions,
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
