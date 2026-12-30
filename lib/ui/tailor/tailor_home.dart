import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../services/ads/ads.dart';
import '../../state/ledger_controller.dart';
import '../../state/tailor_controller.dart';
import '../dues/dues_bar.dart';
import '../guide/spot.dart';
import '../home/widgets/account_actions.dart';
import '../home/widgets/account_switcher.dart';
import '../navigation/app_menu.dart';
import '../sharing/invite_widgets.dart';
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';
import 'customers.dart';
import 'garments_page.dart';
import 'measure_page.dart';
import 'order_form.dart';
import 'order_pane.dart';
import 'receive_form.dart';
import 'setup_forms.dart';
import 'tailor_widgets.dart';

// Its reports come in the same download as the type (lib/ui/parts.dart).
export 'tailor_guide.dart' show tailorGuide;
export 'tailor_reports.dart' show tailorReport;

class TailorHome extends StatelessWidget {
  const TailorHome({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => TailorController(context.read<LedgerController>())..load(),
      child: const _TailorView(),
    );
  }
}

class _TailorView extends StatefulWidget {
  const _TailorView();

  @override
  State<_TailorView> createState() => _TailorViewState();
}

class _TailorViewState extends State<_TailorView> {
  static const _beside = 900.0;

  /// What is beside the list on a wide screen: an order, or a customer.
  String? _order;
  String? _client;
  bool _wide = false;
  OrderFilter _filter = OrderFilter.all;
  final _search = TextEditingController();

  TailorController get _c => context.read<TailorController>();

  @override
  void initState() {
    super.initState();
    if (kIsWeb) WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(loadFigures()));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _writable() {
    if (_c.canEdit) return true;
    toast(context, 'You can only view this account.');
    return false;
  }

  void _openOrder(String id) {
    if (!_wide) return openOrderPage(context, id);
    setState(() {
      _order = id;
      _client = null;
    });
  }

  void _openClient(String id) {
    if (!_wide) return openCustomerPage(context, id);
    setState(() => _client = id);
  }

  Future<void> _new() async {
    if (!_writable()) return;
    if (!_c.book.settings.setUp) return openTailorSetup(context);
    await openNewOrder(context, onSaved: _wide ? _openOrder : null);
  }

  Future<void> _measure() async {
    if (!_writable() || !_c.book.settings.setUp) return;
    final who = await chooseCustomer(context, title: 'Who is measured?');
    if (who == null || !mounted) return;
    final garment = await chooseGarment(context, personId: who);
    if (garment == null || !mounted) return;
    final saved = await openMeasure(context, personId: who, garmentId: garment);
    if (saved == null || !mounted) return;
    toast(context, 'Measurements saved');
    _openClient(who);
  }

  void _receive() {
    if (!_writable()) return;
    if (_c.book.dues.isEmpty) {
      toast(context, 'Nobody owes anything.');
      return;
    }
    final client = _wide && _client != null ? _c.book.customer(_client!) : null;
    final order = _wide && _client == null && _order != null ? _c.book.order(_order!) : null;
    openReceiveForm(context, personId: client?.owing ?? false ? client!.id : null, orderId: order?.owing ?? false ? order!.id : null);
  }

  void _menu(String v) => switch (v) {
    'customers' => openCustomers(context, onOpen: _openClient),
    'garments' => openGarments(context),
    'details' => openShopDetails(context),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final menuButton = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final book = c.book;

    PopupMenuItem<String> item(String value, IconData icon, String text) =>
        PopupMenuItem(value: value, height: menuRowHeight, child: MoreRow(leading: Icon(icon), title: Text(text)));

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: menuButton ? const MenuButton() : null,
      titleSpacing: menuButton ? 0 : 20,
      title: const AccountTitle(),
      actions: [
        AccountActions(
          children: [
            if (book.settings.setUp)
              PopupMenuButton<String>(
                tooltip: 'More',
                onSelected: _menu,
                itemBuilder: (_) => [
                  item('customers', Icons.people_alt_outlined, 'Customers'),
                  item('garments', Icons.checkroom_rounded, 'Garments and measurements'),
                  item('details', Icons.storefront_outlined, 'Shop details'),
                ],
              ),
          ],
        ),
      ],
    );

    final body = c.loading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              const InvitationBanner(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final wide = box.maxWidth >= _beside;
                    if (wide != _wide) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) setState(() => _wide = wide);
                      });
                    }
                    if (!book.settings.setUp) {
                      return EmptyState(
                        icon: measureIcon,
                        title: 'Run your tailoring shop',
                        message:
                            "Keep every customer's measurements, taken with a picture that shows where the tape goes. "
                            'Take orders with a delivery day, and see what is due, what is ready and who still owes.',
                        help: true,
                        action: c.canEdit
                            ? Spot(
                                'setup',
                                child: FilledButton.icon(
                                  onPressed: () => openTailorSetup(context),
                                  icon: const Icon(Icons.add_rounded),
                                  label: const Text('Set up the shop'),
                                ),
                              )
                            : null,
                      );
                    }
                    final shown = book.shown(_filter, _search.text);
                    final list = _OrderList(
                      book: book,
                      filter: _filter,
                      search: _search,
                      shown: shown,
                      selected: wide && _client == null ? (_order ?? shown.firstOrNull?.id) : null,
                      canEdit: c.canEdit,
                      onFilter: (f) => setState(() => _filter = f),
                      onSearch: () => setState(() {}),
                      onOrder: _openOrder,
                      onClient: _openClient,
                      onMeasure: _measure,
                      onCustomers: () => _menu('customers'),
                      onNew: _new,
                    );
                    if (!wide) return list;
                    final client = _client != null && book.customer(_client!) != null ? _client : null;
                    final order = _order != null && book.order(_order!) != null ? _order : shown.firstOrNull?.id;
                    return Row(
                      children: [
                        SizedBox(width: box.maxWidth >= 1340 ? 460 : 410, child: list),
                        VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
                        Expanded(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 780),
                              child: client != null
                                  ? BesideList(
                                      id: client,
                                      picked: true,
                                      child: CustomerPane(
                                        key: ValueKey(client),
                                        personId: client,
                                        onGone: () => setState(() => _client = null),
                                        onOrder: _openOrder,
                                      ),
                                    )
                                  : order != null
                                  ? BesideList(
                                      id: order,
                                      picked: _order == order,
                                      child: OrderPane(key: ValueKey(order), orderId: order, onCustomer: _openClient),
                                    )
                                  : const EmptyState(
                                      icon: Icons.checkroom_rounded,
                                      title: 'No order chosen',
                                      message: 'Choose an order or a customer to see it here.',
                                    ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (book.settings.setUp)
                DuesBar(
                  canEdit: c.canEdit,
                  collect: (
                    spot: 'receive',
                    label: 'Receive payment',
                    tip: 'Record money received (Ctrl+I)',
                    icon: collectIcon,
                    color: tailorColors(context).collect,
                    onTap: _receive,
                  ),
                  add: (
                    spot: 'order',
                    label: 'New order',
                    tip: 'Take an order (Ctrl+N)',
                    icon: newOrderIcon,
                    color: tailorColors(context).add,
                    onTap: _new,
                  ),
                  labels: const ('This month', 'Received', 'To collect', 'On delivered'),
                  expected: book.takenThisMonth,
                  collected: book.receivedThisMonth,
                  outstanding: book.toCollect,
                  arrears: book.owedOnDelivered,
                  footer: const AdBanner(),
                ),
            ],
          );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): _receive,
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): _new,
        const SingleActivator(LogicalKeyboardKey.keyM, control: true): _measure,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(appBar: appBar, drawer: menuButton ? const AppMenu() : null, body: body),
      ),
    );
  }
}

/// A heading of the list, or an order and its place in the card under that heading.
typedef _Row = ({String head, OrderState? order, int index, int count});

class _OrderList extends StatelessWidget {
  final TailorBook book;
  final OrderFilter filter;
  final TextEditingController search;
  final List<OrderState> shown;
  final String? selected;
  final bool canEdit;
  final ValueChanged<OrderFilter> onFilter;
  final VoidCallback onSearch;
  final ValueChanged<String> onOrder;
  final ValueChanged<String> onClient;
  final VoidCallback onMeasure;
  final VoidCallback onCustomers;
  final VoidCallback onNew;

  const _OrderList({
    required this.book,
    required this.filter,
    required this.search,
    required this.shown,
    required this.selected,
    required this.canEdit,
    required this.onFilter,
    required this.onSearch,
    required this.onOrder,
    required this.onClient,
    required this.onMeasure,
    required this.onCustomers,
    required this.onNew,
  });

  static String _head(OrderState o) => !o.counts
      ? 'Cancelled'
      : o.delivered
      ? 'Delivered'
      : o.lateDays > 0
      ? 'Late'
      : nearDay(o.order.deliveryOn, o.today);

  List<_Row> get _rows {
    final groups = <String, List<OrderState>>{};
    for (final o in shown) {
      (groups[_head(o)] ??= []).add(o);
    }
    return [
      for (final MapEntry(key: head, value: orders) in groups.entries) ...[
        (head: '$head  ${orders.length}', order: null, index: 0, count: 0),
        for (final (i, o) in orders.indexed) (head: '', order: o, index: i, count: orders.length),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 12.0 : 16.0;
    final typed = search.text.trim();
    final people = typed.isEmpty ? const <ClientState>[] : book.find(typed).take(4).toList();
    final rows = _rows;
    final late = book.late.length;

    return LazyList(
      padding: EdgeInsets.fromLTRB(side, 10, side, 16).clearOfSystemBars(context),
      head: [
        Row(
          children: [
            if (canEdit) ...[
              Expanded(
                flex: 3,
                child: Spot(
                  'measure',
                  child: FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46), padding: const EdgeInsets.symmetric(horizontal: 8)),
                    onPressed: onMeasure,
                    icon: const Icon(measureIcon, size: 20),
                    label: const FittedBox(fit: BoxFit.scaleDown, child: Text('Take measurements')),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              flex: 2,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46), padding: const EdgeInsets.symmetric(horizontal: 8)),
                onPressed: onCustomers,
                icon: const Icon(Icons.people_alt_outlined, size: 20),
                label: const FittedBox(fit: BoxFit.scaleDown, child: Text('Customers')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Spot('today', child: _TodayCard(book: book, onFilter: onFilter)),
        const SizedBox(height: 12),
        TextField(
          controller: search,
          onChanged: (_) => onSearch(),
          decoration: InputDecoration(
            hintText: 'Name, phone or number',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: typed.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      search.clear();
                      onSearch();
                    },
                  ),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in OrderFilter.values)
              ChoiceChip(
                label: Text(f == OrderFilter.late && late > 0 ? 'Late $late' : f.label),
                selected: filter == f,
                showCheckmark: false,
                onSelected: (_) => onFilter(f),
              ),
          ],
        ),
        if (people.isNotEmpty) ...[
          _heading(context, 'Customers'),
          for (final (i, p) in people.indexed)
            CardRow(
              index: i,
              count: people.length,
              divider: Divider(height: 1, indent: 68, color: cash.hairline),
              child: ClientTile(p, onTap: () => onClient(p.id)),
            ),
        ],
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Text(
                  book.orders.isEmpty ? 'No orders yet. Press New order when a customer brings cloth.' : 'No orders here.',
                  style: t.bodyMedium?.copyWith(color: cash.muted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
      count: rows.length,
      row: (context, i) => switch (rows[i]) {
        (order: null, :final head, index: _, count: _) => _heading(context, head),
        (order: final o?, head: _, :final index, :final count) => CardRow(
          index: index,
          count: count,
          divider: Divider(height: 1, indent: 68, color: cash.hairline),
          child: OrderTile(o, selected: o.id == selected, onTap: () => onOrder(o.id)),
        ),
      },
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: text.startsWith('Late') ? context.cash.outText : context.cash.muted)),
  );
}

/// The day's numbers. A tap on one shows its orders.
class _TodayCard extends StatelessWidget {
  final TailorBook book;
  final ValueChanged<OrderFilter> onFilter;

  const _TodayCard({required this.book, required this.onFilter});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final due = book.toDeliverToday.length, late = book.late.length, trials = book.trialsToday.length, ready = book.ready.length;

    Widget figure(int n, String label, OrderFilter f, [Color? color]) => Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => onFilter(f),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$n', style: moneyStyle(t.headlineSmall, weight: FontWeight.w800, color: n == 0 ? cash.muted : color)),
              Text(label, maxLines: 2, style: t.labelSmall?.copyWith(color: cash.muted)),
            ],
          ),
        ),
      ),
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                figure(due, 'to deliver today', OrderFilter.today, tailorTone(context)),
                figure(late, 'late', OrderFilter.late, cash.outText),
                figure(trials, trials == 1 ? 'trial today' : 'trials today', OrderFilter.today),
                figure(ready, 'ready, not collected', OrderFilter.ready, cash.inText),
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                book.toCollect >= 0.005 ? '${veiled(context, Fmt.money(book.toCollect))} still to collect' : 'Nothing is owed to you.',
                style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: book.toCollect >= 0.005 ? cash.outText : cash.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
