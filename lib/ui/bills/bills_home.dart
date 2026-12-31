import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../services/ads/ads.dart';
import '../../state/bills_and_todo.dart';
import '../../state/bills_controller.dart';
import '../../state/ledger_controller.dart';
import '../../state/open_thing.dart';
import '../../state/settings_controller.dart';
import '../../state/todo_controller.dart';
import '../dues/dues_bar.dart';
import '../guide/spot.dart';
import '../home/widgets/account_actions.dart';
import '../home/widgets/account_switcher.dart';
import '../navigation/app_menu.dart';
import '../sharing/invite_widgets.dart';
import '../todo/afford.dart';
import '../todo/finish_form.dart';
import '../todo/todo_form.dart';
import '../todo/todo_pane.dart';
import '../widgets/common.dart';
import 'add_choice.dart';
import 'bill_form.dart';
import 'bill_pane.dart';
import 'bills_list.dart';
import 'bills_widgets.dart';
import 'month_view.dart';
import 'pay_form.dart';

// Its reports come in the same download as the type (lib/ui/parts.dart).
export 'bills_guide.dart' show billsGuide;
export 'bills_reports.dart' show billsReport;

class BillsHome extends StatelessWidget {
  const BillsHome({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    final ledger = context.read<LedgerController>();
    return MultiProvider(
      key: ValueKey(id),
      providers: [
        ChangeNotifierProvider(create: (_) => BillsController(ledger)..load()),
        ChangeNotifierProvider(create: (_) => TodoController(ledger)..load()),
      ],
      child: const _BillsView(),
    );
  }
}

enum _More { bill, thing, afford }

class _BillsView extends StatefulWidget {
  const _BillsView();

  @override
  State<_BillsView> createState() => _BillsViewState();
}

class _BillsViewState extends State<_BillsView> {
  /// From here the chosen one is beside the list, and from [_three] the month too.
  static const _beside = 900.0;
  static const _three = 980.0;

  final _showing = Showing();

  /// What is beside the list on a wide screen: the id of a bill or a thing to do.
  String? _chosen;
  bool _wide = false, _monthBeside = false;
  DateTime _month = DateTime.now();

  /// The day chosen for "Can I afford it"; the end of this month until there is one, and again once it is past.
  DateTime? _until;
  late final AppLifecycleListener _life;

  BillsController get _bills => context.read<BillsController>();
  TodoController get _todo => context.read<TodoController>();
  BillsAndTodo get _book => _joined(_bills, _todo);

  static BillsAndTodo _joined(BillsController bills, TodoController todo) =>
      BillsAndTodo(bills.book, todo.book, categoryName: (code) => billCategory(code).$2);

  DateTime _untilOf(BillsAndTodo book) => _until?.isBefore(book.today) ?? true ? book.monthEnd : _until!;

  @override
  void initState() {
    super.initState();
    openThing.addListener(_asked);
    _life = AppLifecycleListener(
      onResume: () {
        _bills.refreshDay();
        _todo.refreshDay();
      },
    );
  }

  @override
  void dispose() {
    openThing.removeListener(_asked);
    _life.dispose();
    _showing.dispose();
    super.dispose();
  }

  void _asked() {
    if (mounted) setState(() {});
  }

  /// A tapped reminder: shows its thing once the account is read and nothing else is open over it.
  void _openAsked() {
    final c = _todo;
    if (!mounted || c.loading || _bills.loading || openThing.value?.$1 != c.accountId) return;
    Navigator.of(context).popUntil((r) => r.settings.name != todoPageRoute);
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final id = openThing.value!.$2;
    openThing.value = null;
    final s = c.book.state(id);
    if (s == null) {
      toast(context, 'That is no longer here.');
      return;
    }
    setState(() {
      _showing
        ..clear()
        ..closed = !s.isOpen;
    });
    _open(ListedThing(s));
  }

  bool _writable() {
    if (_bills.canEdit) return true;
    toast(context, 'You can only view this account.');
    return false;
  }

  void _open(Listed row) {
    if (_wide) return setState(() => _chosen = row.id);
    row is ListedThing ? openTodoPage(context, row.id) : openBillPage(context, row.id);
  }

  Future<void> _add([AddKind? kind]) async {
    if (!_writable()) return;
    final what = kind ?? await chooseAdd(context);
    if (what == null || !mounted) return;
    final id = await (what == AddKind.bill
        ? openBillForm(context)
        : openTodoForm(context, kind: _showing.filter?.kind ?? TodoKind.buy));
    if (id == null || !mounted) return;
    setState(() {
      _showing.closed = false;
      if (!_showing.rows(_book).any((r) => r.id == id)) _showing.clear();
      if (_wide) _chosen = id;
    });
  }

  /// Mark paid for a bill and Finish for a thing to do: the chosen one, or on a phone the first that is due.
  void _done() {
    if (!_writable()) return;
    final book = _book;
    if (book.isEmpty) return unawaited(_add());
    final rows = _showing.rows(book);
    final row = _wide
        ? rows.where((r) => r.id == _chosen).firstOrNull ?? rows.firstOrNull
        : rows
              .where((r) => switch (r) {
                ListedBill(:final bill) => bill.payable,
                ListedThing(:final thing) => thing.isOpen,
                ListedPayment() => false,
              })
              .firstOrNull;
    switch (row) {
      case null:
        toast(context, _showing.closed ? 'Everything here is done already.' : 'Nothing is due right now.');
      case ListedThing(:final thing) when !thing.isOpen:
        toast(context, '${thing.item.title} is already ${thing.finished ? 'finished' : 'dropped'}.');
      case ListedThing(:final thing):
        finishTodo(context, thing);
      case ListedBill(:final bill) || ListedPayment(:final bill) when !bill.payable:
        toast(context, switch (bill.status) {
          BillStatus.paused => '${bill.bill.name} is paused. Resume it first.',
          BillStatus.ended => '${bill.bill.name} has ended.',
          _ => '${bill.bill.name} is already paid.',
        });
      case ListedBill(:final bill) || ListedPayment(:final bill):
        openPayForm(context, bill, choose: !_wide);
    }
  }

  void _openMonth() {
    final bills = _bills, todo = _todo;
    final week = context.read<SettingsController>().weekStart;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        // Closed by a tapped reminder too, or its thing would wait behind this page.
        settings: const RouteSettings(name: todoPageRoute),
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: bills),
            ChangeNotifierProvider.value(value: todo),
          ],
          child: MonthPage(weekStart: week),
        ),
      ),
    );
  }

  void _more(_More what) {
    switch (what) {
      case _More.bill:
        unawaited(_add(AddKind.bill));
      case _More.thing:
        unawaited(_add(AddKind.thing));
      case _More.afford:
        openAfford(context, _untilOf(_book), _setUntil);
    }
  }

  void _setUntil(DateTime d) => setState(() => _until = d);

  PopupMenuItem<_More> _moreRow(_More value, IconData icon, String text) =>
      PopupMenuItem(value: value, height: menuRowHeight, child: MoreRow(leading: Icon(icon), title: Text(text)));

  @override
  Widget build(BuildContext context) {
    final bills = context.watch<BillsController>();
    final todo = context.watch<TodoController>();
    final weekStart = context.select<SettingsController, int>((s) => s.weekStart);
    final menuButton = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final loading = bills.loading || todo.loading;
    final book = _joined(bills, todo);
    final canEdit = bills.canEdit;
    // Built again when a page over this one goes.
    ModalRoute.of(context);
    if (!loading && openThing.value?.$1 == todo.accountId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openAsked());
    }
    // Someone filtered by may have gone since.
    if (_showing.person != null && !todo.book.named.any((p) => p.id == _showing.person)) _showing.person = null;

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: menuButton ? const MenuButton() : null,
      titleSpacing: menuButton ? 0 : 20,
      title: const AccountTitle(),
      actions: [
        AccountActions(
          children: [
            if (!_monthBeside && !book.isEmpty)
              IconButton(tooltip: 'Month view', icon: const Icon(Icons.calendar_month_outlined), onPressed: _openMonth),
            if (canEdit || todo.balances.isNotEmpty)
              PopupMenuButton<_More>(
                tooltip: 'More',
                onSelected: _more,
                itemBuilder: (_) => [
                  if (canEdit) ...[
                    _moreRow(_More.bill, AddKind.bill.icon, 'Add a bill or subscription'),
                    _moreRow(_More.thing, AddKind.thing.icon, 'Add a thing to do'),
                  ],
                  if (todo.balances.isNotEmpty)
                    _moreRow(_More.afford, Icons.account_balance_wallet_outlined, 'Can I afford it?'),
                ],
              ),
          ],
        ),
      ],
    );

    final afford = Spot('afford', child: AffordRow(until: _untilOf(book), onUntil: _setUntil));
    Widget totals({required bool wide}) => Spot(
      'totals',
      child: BillsTotals(
        book: book,
        filter: _showing.filter,
        wide: wide,
        onFilter: (f) => setState(() {
          _showing
            ..filter = f
            ..day = null
            ..closed = false;
        }),
      ),
    );

    Widget content(BoxConstraints box) {
      final wide = _wide = box.maxWidth >= _beside;
      final three = box.maxWidth >= _three;
      if (three != _monthBeside) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _monthBeside = three);
        });
      }
      if (book.isEmpty) {
        return EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Never miss a bill, or a thing to do',
          message:
              'Add your bills and subscriptions, and what you plan to buy, must collect or have to pay. '
              'You are reminded before each one, see what it all comes to, and can keep the money in your cash book too.',
          help: true,
          action: canEdit
              ? Spot(
                  'add',
                  child: FilledButton.icon(onPressed: _add, icon: const Icon(addBillIcon), label: const Text('Add')),
                )
              : null,
        );
      }
      final rows = _showing.rows(book);
      final chosen = !wide ? null : rows.where((r) => r.id == _chosen).firstOrNull ?? rows.firstOrNull;
      final list = BillsList(
        book: book,
        rows: rows,
        showing: _showing,
        selected: chosen?.id,
        onOpen: _open,
        onChange: setState,
        head: [
          if (!wide) ...[totals(wide: false), const SizedBox(height: 10)],
          if (!three) ...[afford, const SizedBox(height: 10)],
        ],
      );
      if (!wide) return list;
      final line = VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color);
      return Column(
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), child: totals(wide: true)),
          Expanded(
            child: Row(
              children: [
                Expanded(flex: 11, child: list),
                line,
                Expanded(
                  flex: 10,
                  child: switch (chosen) {
                    null => const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Nothing chosen',
                      message: 'Choose one from the list to see it here.',
                    ),
                    ListedThing(:final id) => BesideList(
                      id: id,
                      picked: _chosen == id,
                      child: TodoPane(key: ValueKey(id), id: id),
                    ),
                    ListedBill(:final id) || ListedPayment(:final id) => BesideList(
                      id: id,
                      picked: _chosen == id,
                      child: BillPane(
                        key: ValueKey(id),
                        billId: id,
                        onGone: () => setState(() => _chosen = null),
                      ),
                    ),
                  },
                ),
                if (three) ...[
                  line,
                  SizedBox(
                    width: box.maxWidth >= 1300 ? 360 : 300,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                      children: [
                        afford,
                        const SizedBox(height: 10),
                        Card(
                          margin: EdgeInsets.zero,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(6, 6, 6, 12),
                            child: MonthView(
                              book: book,
                              month: _month,
                              selected: _showing.day,
                              weekStart: weekStart,
                              onDay: (d) => setState(() => _showing.day = d),
                              onMonth: (m) => setState(() {
                                _month = m;
                                _showing.day = null;
                              }),
                            ),
                          ),
                        ),
                        if (book.bills.perYear > 0) ...[const SizedBox(height: 10), BillsCost(book.bills)],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    final body = loading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              const InvitationBanner(),
              Expanded(child: LayoutBuilder(builder: (_, box) => content(box))),
              DuesBar(
                canEdit: canEdit,
                collect: (
                  spot: 'add',
                  label: 'Add',
                  tip: 'Add a bill or a thing to do (Ctrl+I)',
                  icon: addBillIcon,
                  color: billColors(context).add,
                  onTap: _add,
                ),
                add: (
                  spot: 'done',
                  label: 'Mark done',
                  tip: 'A bill is paid, or a thing is done (Ctrl+O)',
                  icon: markPaidIcon,
                  color: billColors(context).pay,
                  onTap: _done,
                ),
                totals: false,
                footer: const AdBanner(),
              ),
            ],
          );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): _add,
        const SingleActivator(LogicalKeyboardKey.keyO, control: true): _done,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(appBar: appBar, drawer: menuButton ? const AppMenu() : null, body: body),
      ),
    );
  }
}
