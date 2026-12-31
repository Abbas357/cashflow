import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../l10n/group_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/ads/ads.dart';
import '../../state/group_controller.dart';
import '../../state/ledger_controller.dart';
import '../accounts/sharing_page.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../guide/spot.dart';
import '../home/widgets/account_actions.dart';
import '../home/widgets/account_switcher.dart';
import '../navigation/app_menu.dart';
import '../people/send_reminder.dart';
import '../sharing/invite_widgets.dart';
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';
import 'expense_form.dart';
import 'group_views.dart';
import 'group_widgets.dart';
import 'people_form.dart';
import 'settle_form.dart';

// Its reports and its texts come in the same download as the type (lib/ui/parts.dart).
export '../../l10n/group_texts.dart' show groupTexts;
export 'group_guide.dart' show groupGuide;
export 'group_reports.dart' show groupReport;

class GroupHome extends StatelessWidget {
  const GroupHome({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => GroupController(context.read<LedgerController>())..load(),
      child: const _GroupView(),
    );
  }
}

class _GroupView extends StatelessWidget {
  const _GroupView();

  static const _beside = 900.0;

  void _addExpense(BuildContext context) => openExpenseForm(context);

  void _settleUp(BuildContext context) => openSettleForm(context);

  Future<void> _menu(BuildContext context, String action) async {
    final c = context.read<GroupController>();
    switch (action) {
      case 'people':
        await openGroupPeople(context);
      case 'share':
        final account = c.ledger.current;
        if (account != null) await openSharing(context, account);
      case 'summary':
        await showSendReminder(
          context,
          message: groupSummary(c.title, c.book),
          title: groupWords.summarySend,
          subject: groupWords.summarySubject(c.title),
        );
      case 'me':
        await _pickMe(context);
    }
  }

  Future<void> _pickMe(BuildContext context) async {
    final c = context.read<GroupController>();
    final picked = await showDialog<GroupPerson>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(groupWords.whichYou),
        children: [
          for (final p in c.book.members)
            if (p.member!.userId == null || p.isMe)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, p),
                child: Row(
                  children: [
                    GroupAvatar(p, radius: 14),
                    const SizedBox(width: 12),
                    Expanded(child: Text(p.name)),
                    if (p.isMe) Icon(Icons.check_rounded, color: Theme.of(ctx).colorScheme.primary),
                  ],
                ),
              ),
        ],
      ),
    );
    if (picked != null && !picked.isMe) await c.linkMe(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GroupController>();
    final menuButton = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final book = c.book;
    final owner = c.ledger.current?.role.canManage ?? false;

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: menuButton ? const MenuButton() : null,
      titleSpacing: menuButton ? 0 : 20,
      title: const AccountTitle(),
      actions: [
        AccountActions(
          children: [
            if (book.setUp)
              PopupMenuButton<String>(
                tooltip: texts.more,
                onSelected: (a) => _menu(context, a),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'people',
                    height: menuRowHeight,
                    child: MoreRow(leading: const Icon(Icons.group_outlined), title: Text(groupWords.peopleInGroup)),
                  ),
                  if (owner)
                    PopupMenuItem(
                      value: 'share',
                      height: menuRowHeight,
                      child: MoreRow(leading: const Icon(Icons.group_add_outlined), title: Text(groupWords.homeShare)),
                    ),
                  PopupMenuItem(
                    value: 'summary',
                    height: menuRowHeight,
                    child: MoreRow(leading: const Icon(Icons.send_rounded), title: Text(groupWords.summarySend)),
                  ),
                  if (c.canEdit && book.me != null)
                    PopupMenuItem(
                      value: 'me',
                      height: menuRowHeight,
                      child: MoreRow(leading: const Icon(Icons.person_search_outlined), title: Text(groupWords.whichYou)),
                    ),
                ],
              ),
          ],
        ),
      ],
    );

    final askMe = book.setUp && book.me == null && c.canEdit;

    final body = c.loading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              const InvitationBanner(),
              Expanded(
                child: !book.setUp
                    ? EmptyState(
                        icon: Icons.groups_2_outlined,
                        title: groupWords.homeEmpty,
                        message: c.canEdit
                            ? groupWords.homeEmptyText
                            : groupWords.homeEmptyViewer,
                        help: true,
                        action: c.canEdit
                            ? Spot(
                                'setup',
                                child: FilledButton.icon(
                                  onPressed: () => openGroupPeople(context),
                                  icon: const Icon(Icons.group_add_rounded),
                                  label: Text(groupWords.setUp),
                                ),
                              )
                            : null,
                      )
                    : LayoutBuilder(
                        builder: (context, box) {
                          final side = context.isPhone ? 12.0 : 20.0;
                          final activity = ActivityRows(book);
                          if (box.maxWidth < _beside) {
                            return LazyList(
                              padding: EdgeInsets.fromLTRB(side, 14, side, 16).clearOfSystemBars(context),
                              head: [
                                if (askMe) ...[const WhoAreYouCard(), const SizedBox(height: 8)],
                                const YourSideCard(),
                                GroupSection(groupWords.whoOwes),
                                const Spot('owes', child: SettleCard()),
                                GroupSection(texts.reportBalances),
                                const BalanceList(),
                                GroupSection(groupWords.homeLines),
                                if (activity.count == 0) const NoExpensesCard(),
                              ],
                              count: activity.count,
                              row: activity.row,
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: LazyList(
                                  padding: EdgeInsets.fromLTRB(side, 0, 12, 16),
                                  head: [
                                    GroupSection(groupWords.homeLines),
                                    if (activity.count == 0) const NoExpensesCard(),
                                  ],
                                  count: activity.count,
                                  row: activity.row,
                                ),
                              ),
                              VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
                              SizedBox(
                                width: box.maxWidth >= 1340 ? 460 : 420,
                                child: ListView(
                                  padding: EdgeInsets.fromLTRB(12, 14, side, 16),
                                  children: [
                                    if (askMe) ...[const WhoAreYouCard(), const SizedBox(height: 8)],
                                    const YourSideCard(),
                                    GroupSection(groupWords.whoOwes),
                                    const Spot('owes', child: SettleCard()),
                                    GroupSection(texts.reportBalances),
                                    const BalanceList(),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              if (book.setUp)
                _GroupBar(
                  onAdd: () => _addExpense(context),
                  onSettle: () => _settleUp(context),
                  footer: const AdBanner(),
                ),
            ],
          );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyO, control: true): () => _addExpense(context),
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): () => _settleUp(context),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(appBar: appBar, drawer: menuButton ? const AppMenu() : null, body: body),
      ),
    );
  }
}

class _GroupBar extends StatelessWidget {
  final VoidCallback onAdd;
  final VoidCallback onSettle;
  final Widget? footer;

  const _GroupBar({required this.onAdd, required this.onSettle, this.footer});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GroupController>();
    final book = c.book;
    final scheme = Theme.of(context).colorScheme;
    final cash = context.cash;
    final colors = groupColors(context);
    final side = context.isPhone ? 12.0 : 20.0;
    final me = book.me;
    final toMake = book.suggestions.length;

    return Material(
      color: scheme.surface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: cash.hairline)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaxWidth(
                maxWidth: 940,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(side, 12, side, 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!c.canEdit)
                        Container(
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.visibility_outlined, size: 18, color: cash.muted),
                              const SizedBox(width: 8),
                              Text(texts.viewOnlyShared, style: TextStyle(color: cash.muted)),
                            ],
                          ),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: Tooltip(
                                message: groupWords.homeExpenseHint,
                                waitDuration: const Duration(milliseconds: 600),
                                child: Spot(
                                  'expense',
                                  child: DebtButton(
                                    label: groupWords.expenseAdd,
                                    icon: addExpenseIcon,
                                    color: colors.spend,
                                    onTap: onAdd,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Tooltip(
                                message: groupWords.homeSettleHint,
                                waitDuration: const Duration(milliseconds: 600),
                                child: DebtButton(
                                  label: groupWords.settleUp,
                                  icon: settleUpIcon,
                                  color: colors.settle,
                                  onTap: onSettle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 10),
                      IntrinsicHeight(
                        child: Row(
                          children: [
                            _Total(groupWords.totalSpent, veiled(context, money(book.spent)), scheme.onSurface),
                            VerticalDivider(width: 1, color: cash.hairline),
                            me == null
                                ? _Total(texts.people, '${book.members.length}', scheme.onSurface)
                                : _Total(
                                    groupWords.yourShare,
                                    veiled(context, money(book.balanceOf(me.id).share)),
                                    cash.outText,
                                  ),
                            VerticalDivider(width: 1, color: cash.hairline),
                            _Total(
                              groupWords.toSettle,
                              toMake == 0 ? groupWords.allEven : groupWords.payments(toMake),
                              toMake == 0 ? cash.inText : scheme.onSurface,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ?footer,
            ],
          ),
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Total(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Column(
          children: [
            Text(label, style: t.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: t.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
