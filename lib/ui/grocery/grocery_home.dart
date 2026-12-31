import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../l10n/grocery_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/ads/ads.dart';
import '../../state/grocery_controller.dart';
import '../../state/ledger_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../guide/spot.dart';
import '../home/widgets/account_actions.dart';
import '../home/widgets/account_switcher.dart';
import '../navigation/app_menu.dart';
import '../people/send_reminder.dart';
import '../sharing/invite_widgets.dart';
import '../widgets/common.dart';
import 'grocery_forms.dart';
import 'grocery_setup.dart';
import 'grocery_widgets.dart';
import 'item_page.dart';
import 'shopping_page.dart';

// Its reports and its texts come in the same download as the type (lib/ui/parts.dart).
export '../../l10n/grocery_texts.dart' show groceryTexts;
export 'grocery_guide.dart' show groceryGuide;
export 'grocery_reports.dart' show groceryReport;

class GroceryHome extends StatelessWidget {
  const GroceryHome({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(key: ValueKey(id), create: (_) => GroceryController(context.read<LedgerController>())..load(), child: const _GroceryView());
  }
}

class _GroceryView extends StatefulWidget {
  const _GroceryView();

  @override
  State<_GroceryView> createState() => _GroceryViewState();
}

class _GroceryViewState extends State<_GroceryView> {
  static const _beside = 900.0;

  /// The month shown; null is the current one.
  String? _monthId;

  GroceryController get _g => context.read<GroceryController>();

  bool _writable() {
    if (_g.canEdit) return true;
    toast(context, texts.viewOnlyAccount);
    return false;
  }

  bool get _onCurrent => _monthId == null || _monthId == _g.book.current?.id;

  void _buy() {
    if (!_writable() || _g.book.current == null) return;
    setState(() => _monthId = null);
    openShopping(context);
  }

  void _add() {
    if (!_writable() || _g.book.current == null) return;
    setState(() => _monthId = null);
    openAddToMonth(context);
  }

  Future<void> _start(DateTime month) async {
    if (!_writable()) return;
    await openStartMonth(context, month);
    if (mounted) setState(() => _monthId = null);
  }

  void _send(GroceryMonthState m) => showSendReminder(context, message: groceryListText(m), subject: groceryWords.homeMailSubject, title: groceryWords.homeSend);

  void _menu(String v) {
    final m = _g.book.current;
    switch (v) {
      case 'items':
        openItems(context);
      case 'send' when m != null:
        _send(m);
      case 'budget' when m != null:
        if (_writable()) openBudget(context, m);
      case 'start':
        final to = _g.book.toStart;
        if (to != null) _start(to);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GroceryController>();
    final menuButton = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final book = g.book;
    final shown = (_monthId == null ? null : book.month(_monthId!)) ?? book.current;
    final current = shown != null && shown.id == book.current?.id;

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: menuButton ? const MenuButton() : null,
      titleSpacing: menuButton ? 0 : 20,
      title: const AccountTitle(),
      actions: [
        AccountActions(
          children: [
            PopupMenuButton<String>(
              tooltip: texts.more,
              onSelected: _menu,
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'items',
                  height: menuRowHeight,
                  child: MoreRow(leading: const Icon(Icons.list_alt_rounded), title: Text(groceryWords.householdItems)),
                ),
                if (book.current != null) ...[
                  PopupMenuItem(
                    value: 'send',
                    height: menuRowHeight,
                    child: MoreRow(leading: const Icon(Icons.send_outlined), title: Text(groceryWords.homeSend)),
                  ),
                  if (g.canEdit)
                    PopupMenuItem(
                      value: 'budget',
                      height: menuRowHeight,
                      child: MoreRow(leading: const Icon(Icons.account_balance_wallet_outlined), title: Text(groceryWords.homeBudget)),
                    ),
                  if (g.canEdit && book.toStart != null)
                    PopupMenuItem(
                      value: 'start',
                      height: menuRowHeight,
                      child: MoreRow(leading: const Icon(Icons.event_available_outlined), title: Text(groceryWords.startMonth(Fmt.month(book.toStart!)))),
                    ),
                ],
              ],
            ),
          ],
        ),
      ],
    );

    Widget body;
    if (g.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (shown == null) {
      final first = book.items.isEmpty;
      body = EmptyState(
        icon: Icons.shopping_basket_outlined,
        title: first ? groceryWords.homeEmpty : groceryWords.startMonth(Fmt.month(book.toStart!)),
        message: first
            ? groceryWords.homeEmptyText
            : groceryWords.homeStartText,
        help: true,
        action: g.canEdit
            ? Spot(
                'setup',
                child: FilledButton.icon(
                  onPressed: first ? () => openGrocerySetup(context) : () => _start(book.toStart!),
                  icon: Icon(first ? Icons.checklist_rounded : Icons.event_available_outlined),
                  label: Text(first ? groceryWords.homeSetUp : groceryWords.startMonth(Fmt.month(book.toStart!))),
                ),
              )
            : null,
      );
    } else {
      body = LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= _beside;
          final side = context.isPhone ? 12.0 : 16.0;
          final head = [
            if (book.months.length > 1) ...[_MonthBar(book: book, shown: shown, onMonth: (id) => setState(() => _monthId = id)), const SizedBox(height: 10)],
            if (current && book.toStart != null && g.canEdit) ...[
              _StartCard(month: book.toStart!, onStart: () => _start(book.toStart!)),
              const SizedBox(height: 10),
            ],
          ];
          final list = _MonthList(month: shown, editable: current);
          if (!wide) {
            return ListView(
              padding: EdgeInsets.fromLTRB(side, 12, side, 16).clearOfSystemBars(context),
              children: [
                ...head,
                Spot('left', child: MonthNumbers(month: shown, readOnly: !current)),
                list,
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  children: [
                    MaxWidth(
                      maxWidth: 720,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...head, list]),
                    ),
                  ],
                ),
              ),
              VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
              SizedBox(
                width: box.maxWidth >= 1300 ? 420 : 360,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  children: [
                    Spot('left', child: MonthNumbers(month: shown, readOnly: !current)),
                    const SizedBox(height: 12),
                    CategoryBars(month: shown),
                  ],
                ),
              ),
            ],
          );
        },
      );
    }

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.keyO, control: true): _buy, const SingleActivator(LogicalKeyboardKey.keyN, control: true): _add},
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: appBar,
          drawer: menuButton ? const AppMenu() : null,
          body: Column(
            children: [
              const InvitationBanner(),
              Expanded(child: body),
              if (!g.loading && book.current != null) _Bar(canEdit: g.canEdit, onCurrent: _onCurrent, onBuy: _buy, onAdd: _add),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final bool canEdit;
  final bool onCurrent;
  final VoidCallback onBuy;
  final VoidCallback onAdd;

  const _Bar({required this.canEdit, required this.onCurrent, required this.onBuy, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = context.cash;
    final side = context.isPhone ? 12.0 : 20.0;
    final colors = groceryColors(context);
    Widget button(String spot, String label, String tip, IconData icon, Color color, VoidCallback onTap) => Expanded(
      child: Tooltip(
        message: tip,
        waitDuration: const Duration(milliseconds: 600),
        child: Spot(spot, child: DebtButton(label: label, icon: icon, color: color, onTap: onTap)),
      ),
    );
    return Material(
      color: scheme.surface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.hairline)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaxWidth(
                maxWidth: 940,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(side, 12, side, 12),
                  child: canEdit
                      ? Row(
                          children: [
                            button('buy', groceryWords.buy, groceryWords.homeBuyHint, buyIcon, colors.buy, onBuy),
                            const SizedBox(width: 10),
                            button('item', groceryWords.itemAdd, groceryWords.homeAddHint, addItemIcon, colors.add, onAdd),
                          ],
                        )
                      : Container(
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.visibility_outlined, size: 18, color: c.muted),
                              const SizedBox(width: 8),
                              Text(texts.viewOnlyShared, style: TextStyle(color: c.muted)),
                            ],
                          ),
                        ),
                ),
              ),
              const AdBanner(),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  final GroceryBook book;
  final GroceryMonthState shown;
  final ValueChanged<String> onMonth;

  const _MonthBar({required this.book, required this.shown, required this.onMonth});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final i = book.months.indexWhere((m) => m.id == shown.id);
    final before = i > 0 ? book.months[i - 1] : null;
    final after = i >= 0 && i < book.months.length - 1 ? book.months[i + 1] : null;
    return Row(
      children: [
        IconButton(
          tooltip: before == null ? null : Fmt.month(before.start),
          onPressed: before == null ? null : () => onMonth(before.id),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Text(Fmt.month(shown.start), style: t.titleMedium, textAlign: TextAlign.center),
        ),
        IconButton(
          tooltip: after == null ? null : Fmt.month(after.start),
          onPressed: after == null ? null : () => onMonth(after.id),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class _StartCard extends StatelessWidget {
  final DateTime month;
  final VoidCallback onStart;

  const _StartCard({required this.month, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(color: scheme.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(AppTheme.radius)),
      child: Row(
        children: [
          Icon(Icons.event_available_outlined, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(groceryWords.homeNewMonth(Fmt.month(month)), style: t.bodyMedium)),
          TextButton(onPressed: onStart, child: Text(groceryWords.start)),
        ],
      ),
    );
  }
}

/// Still to buy, then bought, each by category.
class _MonthList extends StatelessWidget {
  final GroceryMonthState month;
  final bool editable;

  const _MonthList({required this.month, required this.editable});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final toBuy = month.toBuy, bought = month.bought;
    Widget section(String title, String sub, List<GroceryLineState> lines) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: Text(title, style: t.titleMedium)),
              Text(sub, style: t.bodySmall?.copyWith(color: c.muted)),
            ],
          ),
        ),
        for (final MapEntry(key: cat, value: group) in GroceryMonthState.grouped(lines).entries) ...[
          CategoryHeading(cat),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (n, l) in group.indexed) ...[
                  if (n > 0) Divider(height: 1, indent: 56, color: c.hairline),
                  LineTile(
                    line: l,
                    onTap: () => showLineSheet(context, l, editable: editable),
                    onTick: editable && l.toBuy ? () => openBuyForm(context, line: l) : null,
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
    if (month.lines.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Text(
          editable ? groceryWords.homeNoItems : groceryWords.homeNoPlan,
          style: t.bodyMedium?.copyWith(color: c.muted),
          textAlign: TextAlign.center,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (toBuy.isNotEmpty)
          section(groceryWords.homeToBuy, month.stillToSpend > 0 ? groceryWords.itemsAbout(toBuy.length, veiled(context, Fmt.money(month.stillToSpend))) : groceryWords.items(toBuy.length), toBuy)
        else if (month.itemCount > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 18, 4, 0),
            child: Text(groceryWords.allBought, style: t.titleSmall?.copyWith(color: c.inText)),
          ),
        if (bought.isNotEmpty) section(groceryWords.bought, veiled(context, Fmt.money(month.spent)), bought),
      ],
    );
  }
}
