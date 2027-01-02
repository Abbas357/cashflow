import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../l10n/invoices_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/ads/ads.dart';
import '../../state/invoice_controller.dart';
import '../../state/ledger_controller.dart';
import '../dues/dues_bar.dart';
import '../guide/spot.dart';
import '../home/widgets/account_actions.dart';
import '../home/widgets/account_switcher.dart';
import '../navigation/app_menu.dart';
import '../navigation/opens_thing.dart';
import '../pay/pay_menu.dart';
import '../sharing/invite_widgets.dart';
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';
import 'customer_page.dart';
import 'invoice_form.dart';
import 'invoice_pane.dart';
import 'invoice_settings_form.dart';
import 'invoice_widgets.dart';
import 'receive_form.dart';

// Its reports come in the same download as the type (lib/ui/parts.dart).
export '../../l10n/invoices_texts.dart' show invoicesTexts;
export 'invoices_guide.dart' show invoicesGuide;
export 'invoice_reports.dart' show invoiceReport;

class InvoicesHome extends StatelessWidget {
  const InvoicesHome({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => InvoiceController(context.read<LedgerController>())..load(),
      child: const _InvoicesView(),
    );
  }
}

enum _Show { all, unpaid, overdue, paid, estimates }

class _InvoicesView extends StatefulWidget {
  const _InvoicesView();

  @override
  State<_InvoicesView> createState() => _InvoicesViewState();
}

class _InvoicesViewState extends State<_InvoicesView> with OpensThing {
  static const _beside = 900.0;

  String? _selected;
  bool _wide = false;
  _Show _show = _Show.all;
  String _query = '';

  InvoiceController get _c => context.read<InvoiceController>();

  bool _writable() {
    if (_c.canEdit) return true;
    toast(context, texts.viewOnlyAccount);
    return false;
  }

  void _open(InvoiceState i) {
    if (_wide) {
      setState(() => _selected = i.id);
      return;
    }
    openInvoicePage(context, i.id);
  }

  @override
  String? get thingAccount => _c.loading ? null : _c.accountId;

  @override
  void showThing(String id) {
    if (_c.invoice(id) case final invoice?) return _open(invoice);
    if (_c.book.customer(id) != null) openCustomerPage(context, id);
  }

  Future<void> _new() async {
    if (!_writable()) return;
    final saved = await openInvoiceForm(context);
    if (saved != null && mounted) setState(() => _selected = saved.id);
  }

  void _receive() {
    if (!_writable()) return;
    final chosen = _wide && _selected != null ? _c.invoice(_selected!) : null;
    if (_c.book.outstanding < 0.005) {
      toast(context, invoicesWords.homeNothingOwed);
      return;
    }
    openReceiveForm(context, invoiceId: chosen != null && chosen.owing ? chosen.id : null);
  }

  bool _shows(InvoiceState i) {
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty && !i.name.toLowerCase().contains(q) && !i.number.toLowerCase().contains(q)) return false;
    return switch (_show) {
      _Show.all => true,
      _Show.unpaid => i.owing,
      _Show.overdue => i.lateDays > 0,
      _Show.paid => i.status == InvoiceStatus.paid,
      _Show.estimates => i.invoice.estimate,
    };
  }

  void _menu(String v) => switch (v) {
    'customers' => openCustomers(context),
    'details' => openInvoiceSettings(context),
    'items' => openSavedItems(context),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    lookForThing();
    final c = context.watch<InvoiceController>();
    final menuButton = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final book = c.book;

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
                  value: 'customers',
                  height: menuRowHeight,
                  child: MoreRow(leading: const Icon(Icons.people_alt_outlined), title: Text(invoicesWords.customers)),
                ),
                PopupMenuItem(
                  value: 'details',
                  height: menuRowHeight,
                  child: MoreRow(leading: const Icon(Icons.storefront_outlined), title: Text(invoicesWords.businessDetails)),
                ),
                PopupMenuItem(
                  value: 'items',
                  height: menuRowHeight,
                  child: MoreRow(leading: const Icon(Icons.sell_outlined), title: Text(invoicesWords.items)),
                ),
                payMenuItem(context),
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
                    if (book.invoices.isEmpty) {
                      return EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: invoicesWords.homeEmpty,
                        message: invoicesWords.homeEmptyText,
                        help: true,
                        action: c.canEdit
                            ? Spot(
                                'add',
                                child: FilledButton.icon(onPressed: _new, icon: const Icon(newInvoiceIcon), label: Text(invoicesWords.homeMake)),
                              )
                            : null,
                      );
                    }
                    final shown = book.invoices.where(_shows).toList();
                    final selected = wide ? (_selected != null && book.invoice(_selected!) != null ? _selected : shown.firstOrNull?.id) : null;
                    final list = _InvoiceList(
                      book: book,
                      show: _show,
                      onShow: (s) => setState(() => _show = s),
                      onQuery: (q) => setState(() => _query = q),
                      shown: shown,
                      onOpen: _open,
                      selected: selected,
                    );
                    if (!wide) return list;
                    final left = box.maxWidth >= 1340 ? 440.0 : 400.0;
                    return Row(
                      children: [
                        SizedBox(width: left, child: list),
                        VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
                        Expanded(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 760),
                              child: selected == null
                                  ? EmptyState(icon: Icons.filter_alt_off_outlined, title: invoicesWords.homeNothing, message: invoicesWords.homeNoMatch)
                                  : BesideList(
                                      id: selected,
                                      picked: _selected == selected,
                                      child: InvoicePane(
                                        key: ValueKey(selected),
                                        invoiceId: selected,
                                        onGone: () => setState(() => _selected = null),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              DuesBar(
                canEdit: c.canEdit,
                collect: (
                  spot: 'receive',
                  label: invoicesWords.receivePayment,
                  tip: invoicesWords.homeReceiveHint,
                  icon: collectIcon,
                  color: invoiceColors(context).collect,
                  onTap: _receive,
                ),
                add: (
                  spot: 'add',
                  label: invoicesWords.newInvoice,
                  tip: invoicesWords.homeNewHint,
                  icon: newInvoiceIcon,
                  color: invoiceColors(context).add,
                  onTap: _new,
                ),
                labels: (invoicesWords.invoiced, invoicesWords.received, texts.outstanding, texts.overdue),
                expected: book.invoicedThisMonth,
                collected: book.receivedThisMonth,
                outstanding: book.outstanding,
                arrears: book.overdue,
                footer: const AdBanner(),
              ),
            ],
          );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): _receive,
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): _new,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(appBar: appBar, drawer: menuButton ? const AppMenu() : null, body: body),
      ),
    );
  }
}

class _InvoiceList extends StatelessWidget {
  final InvoiceBook book;
  final _Show show;
  final ValueChanged<_Show> onShow;
  final ValueChanged<String> onQuery;
  final List<InvoiceState> shown;
  final ValueChanged<InvoiceState> onOpen;
  final String? selected;

  const _InvoiceList({
    required this.book,
    required this.show,
    required this.onShow,
    required this.onQuery,
    required this.shown,
    required this.onOpen,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 12.0 : 16.0;
    int count(bool Function(InvoiceState) test) => book.invoices.where(test).length;
    final unpaid = count((i) => i.owing), overdue = count((i) => i.lateDays > 0);
    final paid = count((i) => i.status == InvoiceStatus.paid), estimates = count((i) => i.invoice.estimate);
    final filters = [
      (_Show.all, invoicesWords.homeAll(book.invoices.length)),
      if (unpaid > 0) (_Show.unpaid, invoicesWords.homeUnpaid(unpaid)),
      if (overdue > 0) (_Show.overdue, invoicesWords.homeOverdue(overdue)),
      if (paid > 0) (_Show.paid, invoicesWords.homePaid(paid)),
      if (estimates > 0) (_Show.estimates, invoicesWords.homeEstimates(estimates)),
    ];

    return LazyList(
      padding: EdgeInsets.fromLTRB(side, 14, side, 16).clearOfSystemBars(context),
      head: [
        _MonthCard(book: book),
        const SizedBox(height: 12),
        TextField(
          onChanged: onQuery,
          decoration: InputDecoration(
            hintText: invoicesWords.homeSearch,
            prefixIcon: const Icon(Icons.search_rounded),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (final (i, (s, label)) in filters.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                ChoiceChip(label: Text(label), selected: show == s, showCheckmark: false, onSelected: (_) => onShow(s)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(invoicesWords.homeNoInvoices, style: t.bodyMedium?.copyWith(color: c.muted), textAlign: TextAlign.center),
          ),
      ],
      count: shown.length,
      row: (context, i) {
        final x = shown[i];
        return CardRow(
          index: i,
          count: shown.length,
          divider: Divider(height: 1, indent: 68, color: c.hairline),
          child: Spot(
            'invoice',
            of: x.id,
            child: _InvoiceTile(invoice: x, selected: x.id == selected, onTap: () => onOpen(x)),
          ),
        );
      },
    );
  }
}

class _MonthCard extends StatelessWidget {
  final InvoiceBook book;

  const _MonthCard({required this.book});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final owed = book.outstanding, late = book.overdue;
    final share = owed < 0.005 ? 0.0 : (late / owed).clamp(0.0, 1.0);
    final owing = book.customers.where((x) => x.owing).length;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(invoicesWords.homeOwed, style: t.labelLarge?.copyWith(color: c.muted)),
            const SizedBox(height: 6),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 6,
              children: [
                Text(veiled(context, Fmt.money(owed)), style: moneyStyle(t.headlineSmall, weight: FontWeight.w800)),
                if (late >= 0.005)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(invoicesWords.homeOverdueOf(veiled(context, Fmt.money(late))), style: t.bodyMedium?.copyWith(color: c.outText, fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: share, minHeight: 10, color: c.outText, backgroundColor: c.hairline),
            ),
            const SizedBox(height: 8),
            Text(
              owing == 0
                  ? invoicesWords.homeAllPaid
                  : invoicesWords.homeMonth(
                      owing,
                      Fmt.month(book.today),
                      veiled(context, Fmt.money(book.invoicedThisMonth)),
                      veiled(context, Fmt.money(book.receivedThisMonth)),
                    ),
              style: t.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceTile extends StatelessWidget {
  final InvoiceState invoice;
  final bool selected;
  final VoidCallback onTap;

  const _InvoiceTile({required this.invoice, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final scheme = Theme.of(context).colorScheme;
    final i = invoice;
    final cancelled = i.invoice.cancelled;
    final (amount, under) = switch (i.status) {
      InvoiceStatus.partPaid || InvoiceStatus.overdue || InvoiceStatus.unpaid => (veiled(context, Fmt.money(i.balance)), invoicesWords.rowDue(dayMonth(i.invoice.dueOn))),
      InvoiceStatus.paid => (veiled(context, Fmt.money(i.total)), invoicesWords.rowPaid),
      InvoiceStatus.estimate => (veiled(context, Fmt.money(i.total)), invoicesWords.rowEstimate),
      InvoiceStatus.cancelled => (veiled(context, Fmt.money(i.total)), invoicesWords.rowCancelled),
    };
    return Material(
      color: selected ? scheme.primary.withValues(alpha: 0.08) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              InvoiceBadge(i),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      i.name,
                      style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: cancelled ? c.muted : null),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${i.invoice.estimate ? invoicesWords.estimate : i.number}  ·  ${dayMonth(i.invoice.issuedOn)}',
                      style: t.bodySmall?.copyWith(color: c.muted),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Flexible(child: InvoiceStatusPill(i)),
                        if (i.clash) ...[
                          const SizedBox(width: 6),
                          Tooltip(
                            message: invoicesWords.paneClashShort,
                            child: Icon(Icons.warning_amber_rounded, size: 16, color: warnColor(context)),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style: moneyStyle(
                      t.titleMedium,
                      color: cancelled ? c.muted : (i.lateDays > 0 ? c.outText : (i.status == InvoiceStatus.paid ? c.inText : null)),
                    ).copyWith(decoration: cancelled ? TextDecoration.lineThrough : null),
                  ),
                  Text(under, style: t.labelSmall?.copyWith(color: c.muted)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
