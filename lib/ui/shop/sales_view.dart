import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/days.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../data/repositories/shop_repository.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/shop_texts.dart';
import '../../state/app_lock.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../../state/shop_controller.dart';
import '../people/send_reminder.dart';
import '../reports/pdf_door.dart';
import '../widgets/common.dart';
import 'shop_widgets.dart';

enum _Range {
  today,
  yesterday,
  week,
  month,
  all;

  String get label => switch (this) {
    today => texts.today,
    yesterday => texts.yesterday,
    week => shopWords.periodSevenDays,
    month => texts.thisMonth,
    all => texts.all,
  };

  (DateTime?, DateTime?) get bounds {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return switch (this) {
      _Range.today => (today, null),
      _Range.yesterday => (dayAfter(today, -1), today),
      _Range.week => (dayAfter(today, -6), null),
      _Range.month => (DateTime(now.year, now.month), null),
      _Range.all => (null, null),
    };
  }
}

class SalesView extends StatefulWidget {
  final PreferredSizeWidget tabs;

  const SalesView({super.key, required this.tabs});

  @override
  State<SalesView> createState() => _SalesViewState();
}

class _SalesViewState extends State<SalesView> {
  final _search = TextEditingController();
  _Range _range = _Range.today;
  DateTimeRange? _picked;
  String? _selected;
  Future<List<ShopSale>>? _sales;
  int _loadedAt = -1;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _load() {
    final (from, to) = _picked == null ? _range.bounds : (_picked!.start, dayAfter(_picked!.end, 1));
    _sales = shopOf(context).sales(from: from, to: to);
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _picked ?? DateTimeRange(start: now.subtract(const Duration(days: 6)), end: now),
    );
    if (r != null) {
      setState(() {
        _picked = r;
        _load();
      });
    }
  }

  bool _matches(ShopSale s, ShopController shop, String q) {
    if (q.isEmpty) return true;
    final n = q.startsWith('#') ? q.substring(1) : q;
    if ('${s.number}' == n) return true;
    if (s.lines.any((l) => l.name.toLowerCase().contains(q))) return true;
    return shop.person(s.customerId)?.name.toLowerCase().contains(q) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final revision = context.select<LedgerController, int>((l) => l.revision);
    if (_sales == null || revision != _loadedAt) {
      _loadedAt = revision;
      _load();
    }
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final q = _search.text.trim().toLowerCase();

    final filters = SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        children: [
          for (final r in _Range.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(r.label),
                selected: _picked == null && _range == r,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => setState(() {
                  _range = r;
                  _picked = null;
                  _load();
                }),
              ),
            ),
          ActionChip(
            avatar: const Icon(Icons.date_range_outlined, size: 18),
            label: Text(_picked == null ? texts.dates : shopWords.salesFromTo(Fmt.dayShort(_picked!.start), Fmt.dayShort(_picked!.end))),
            onPressed: _pickDates,
          ),
        ],
      ),
    );

    final list = FutureBuilder<List<ShopSale>>(
      future: _sales,
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final sales = [
          for (final s in snap.data!)
            if (_matches(s, shop, q)) s,
        ];
        final total = sales.fold(0.0, (s, x) => s + x.total - x.refunded);
        return LayoutBuilder(
          builder: (context, box) {
            final beside = box.maxWidth >= 900;
            final chosen = beside ? (sales.where((s) => s.id == _selected).firstOrNull ?? sales.firstOrNull) : null;
            final column = Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  child: TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: shopWords.salesSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      isDense: true,
                    ),
                  ),
                ),
                filters,
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                  child: Row(
                    children: [
                      Text(shopWords.salesCount(sales.length), style: t.labelLarge),
                      const Spacer(),
                      Text(veiled(context, Fmt.money(total)), style: moneyStyle(t.titleSmall, color: c.inText)),
                    ],
                  ),
                ),
                Divider(height: 1, color: c.hairline),
                Expanded(
                  child: sales.isEmpty
                      ? EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: shopWords.salesEmpty,
                          message: q.isEmpty ? shopWords.salesEmptyText : shopWords.salesNoMatch(q),
                        )
                      : _SaleList(
                          sales: sales,
                          selected: chosen?.id,
                          onOpen: (s) => beside ? setState(() => _selected = s.id) : openReceipt(context, s),
                        ),
                ),
              ],
            );
            if (!beside) return column;
            return Row(
              children: [
                SizedBox(width: box.maxWidth >= 1200 ? 460 : 400, child: column),
                VerticalDivider(width: 1, color: c.hairline),
                Expanded(
                  child: chosen == null
                      ? EmptyState(
                          icon: Icons.receipt_outlined,
                          title: shopWords.salesPick,
                          message: shopWords.salesPickText,
                        )
                      : BesideList(
                          id: chosen.id,
                          picked: _selected == chosen.id,
                          child: ReceiptView(key: ValueKey(chosen.id), saleId: chosen.id, embedded: true),
                        ),
                ),
              ],
            );
          },
        );
      },
    );

    final canMove = context.select<LedgerController, bool>((l) => l.canEdit);
    return ShopScaffold(
      tabs: widget.tabs,
      actions: [
        if (canMove)
          IconButton(
            tooltip: texts.transferMoney,
            icon: const Icon(Icons.swap_horiz_rounded),
            onPressed: () => context.go(Routes.transfer),
          ),
      ],
      body: list,
    );
  }
}

class _SaleList extends StatelessWidget {
  final List<ShopSale> sales;
  final String? selected;
  final ValueChanged<ShopSale> onOpen;

  const _SaleList({required this.sales, required this.selected, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final scheme = Theme.of(context).colorScheme;
    // A day's name where a day starts, a sale everywhere else.
    final items = <Object>[];
    String? day;
    for (final s in sales) {
      final d = Fmt.relativeDay(s.occurredAt);
      if (d != day) {
        day = d;
        items.add(d);
      }
      items.add(s);
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16).clearOfSystemBars(context),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        if (item is! ShopSale) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
            child: Text('$item'.toUpperCase(), style: t.labelSmall?.copyWith(letterSpacing: 1, color: c.muted)),
          );
        }
        final s = item;
        final names = s.lines.map((l) => l.name).toList();
        final customer = shop.person(s.customerId);
        return Material(
          color: s.id == selected ? scheme.primary.withValues(alpha: 0.08) : Colors.transparent,
          child: InkWell(
            onTap: () => onOpen(s),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.inSoft, borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      '${s.number}',
                      style: moneyStyle(t.labelLarge, color: c.inText, weight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          names.isEmpty
                              ? shopWords.saleNumber(s.number)
                              : names.length > 2 ? shopWords.salesMore(names.take(2).join(texts.comma), names.length - 2) : names.join(texts.comma),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          [Fmt.time(s.occurredAt), if (customer != null) customer.name].join('  ·  '),
                          style: t.bodySmall?.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(veiled(context, Fmt.money(s.total)), style: moneyStyle(t.bodyLarge)),
                      const SizedBox(height: 3),
                      if (s.returns.isNotEmpty)
                        Tag(shopWords.returned, color: warnColor(context))
                      else
                        Tag(
                          s.payLabel,
                          color: s.onCredit ? warnColor(context) : c.muted,
                          icon: payIcon(s.onCredit && s.paid < 0.005 ? null : s.method),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

Future<void> openReceipt(BuildContext context, ShopSale sale, {ShopController? shop}) {
  shop ??= shopOf(context);
  return openAdaptive<void>(
    context,
    ChangeNotifierProvider.value(
      value: shop,
      child: ReceiptView(saleId: sale.id),
    ),
    width: 520,
    height: 760,
  );
}

void openLastSale(BuildContext context) {
  final last = shopOf(context).today.firstOrNull;
  if (last == null) {
    toast(context, shopWords.salesNoneToday);
  } else {
    unawaited(openReceipt(context, last));
  }
}

class ReceiptView extends StatefulWidget {
  final String saleId;

  final bool embedded;

  const ReceiptView({super.key, required this.saleId, this.embedded = false});

  @override
  State<ReceiptView> createState() => _ReceiptViewState();
}

class _ReceiptViewState extends State<ReceiptView> {
  Future<ShopSale?>? _sale;
  int _loadedAt = -1;

  PdfMaker _pdf(ShopController shop, ShopSale s) => Pdf.shopReceipt(
    shopName: shop.ledger.current?.name ?? shopWords.shop,
    details: shop.details,
    sale: s,
    customer: shop.person(s.customerId)?.name,
    pay: shop.ledger.payOf(shop.accountId),
  );

  Future<void> _send(ShopController shop, ShopSale s) async {
    final customer = shop.person(s.customerId);
    final text = receiptText(
      shopName: shop.ledger.current?.name ?? shopWords.shop,
      details: shop.details,
      sale: s,
      customer: customer?.name,
      pay: shop.ledger.payOf(shop.accountId),
    );
    if (customer != null) {
      await showSendReminder(
        context,
        person: customer,
        message: text,
        subject: shopWords.receiptNumber(s.number),
      );
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    AppLock.errand();
    final opened = await launchUrl(
      Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}'),
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);
    if (!opened) {
      await Clipboard.setData(ClipboardData(text: text));
      messenger.showSnackBar(SnackBar(content: Text(shopWords.receiptCopied)));
    }
  }

  Future<void> _undo(ShopController shop, ShopSale s) async {
    final ok = await confirm(
      context,
      title: shopWords.saleUndoTitle(s.number),
      message:
          s.onCredit ? shopWords.saleUndoTextCredit : shopWords.saleUndoText,
      confirmLabel: shopWords.saleUndo,
    );
    if (!ok || !mounted) return;
    final nav = Navigator.of(context);
    await shop.undoSale(s);
    if (!widget.embedded && mounted) nav.pop();
    if (mounted) toast(context, shopWords.saleUndone(s.number));
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final revision = context.select<LedgerController, int>((l) => l.revision);
    if (_sale == null || revision != _loadedAt) {
      _loadedAt = revision;
      _sale = shop.repo.sale(widget.saleId);
    }
    return FutureBuilder<ShopSale?>(
      future: _sale,
      builder: (context, snap) {
        final s = snap.data;
        final actions = s == null
            ? <Widget>[]
            : [
                IconButton(
                  tooltip: texts.print,
                  icon: const Icon(Icons.print_outlined),
                  onPressed: () => Pdf.print(context, shopWords.receiptNumber(s.number), _pdf(shop, s)),
                ),
                IconButton(
                  tooltip: texts.pdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  onPressed: () => Pdf.preview(context, shopWords.receiptNumber(s.number), _pdf(shop, s)),
                ),
                IconButton(
                  tooltip: texts.receiptSend,
                  icon: const Icon(Icons.send_outlined),
                  onPressed: () => _send(shop, s),
                ),
                if (shop.canEdit)
                  PopupMenuButton<String>(
                    tooltip: texts.more,
                    onSelected: (v) {
                      if (v == 'return') unawaited(openReturn(context, s));
                      if (v == 'undo') unawaited(_undo(shop, s));
                    },
                    itemBuilder: (_) => [
                      if (s.lines.any((l) => l.productId != null && s.returnedOf(l.id) < l.quantity - 0.0005))
                        PopupMenuItem(value: 'return', child: Text(shopWords.saleReturn)),
                      PopupMenuItem(value: 'undo', child: Text(shopWords.saleUndo)),
                    ],
                  ),
              ];
        final body = snap.connectionState != ConnectionState.done
            ? const Center(child: CircularProgressIndicator())
            : s == null
            ? EmptyState(
                icon: Icons.receipt_outlined,
                title: shopWords.saleGone,
                message: shopWords.saleGoneText,
              )
            : _Receipt(sale: s);
        if (widget.embedded) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
                child: Row(
                  children: [
                    Text(s == null ? '' : shopWords.saleNumber(s.number), style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    ...actions,
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(s == null ? shopWords.receipt : shopWords.saleNumber(s.number)),
            actions: [...actions, const SizedBox(width: 4)],
          ),
          body: body,
        );
      },
    );
  }
}

class _Receipt extends StatelessWidget {
  final ShopSale sale;

  const _Receipt({required this.sale});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final customer = shop.person(sale.customerId);
    final details = shop.details;

    Widget row(String a, String b, {TextStyle? style, Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(a, style: (style ?? t.bodyMedium)?.copyWith(color: color)),
          ),
          Text(
            b,
            style: moneyStyle(style ?? t.bodyMedium, color: color, weight: FontWeight.w600),
          ),
        ],
      ),
    );
    Widget rule() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: LayoutBuilder(
        builder: (_, box) => Row(
          children: [
            for (var i = 0; i < box.maxWidth ~/ 8; i++)
              Container(width: 4, height: 1, margin: const EdgeInsets.only(right: 4), color: c.hairline),
          ],
        ),
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20).clearOfSystemBars(context),
      child: MaxWidth(
        maxWidth: 440,
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border.all(color: c.hairline),
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                shop.ledger.current?.name ?? shopWords.shop,
                textAlign: TextAlign.center,
                style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (details.address.isNotEmpty)
                Text(
                  details.address,
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(color: c.muted),
                ),
              if (details.phone.isNotEmpty)
                Text(
                  details.phone,
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(color: c.muted),
                ),
              const SizedBox(height: 12),
              row(shopWords.saleNumber(sale.number), Fmt.stamp(sale.occurredAt), style: t.bodySmall, color: c.muted),
              if (customer != null) row(shopWords.customer, customer.name, style: t.bodySmall, color: c.muted),
              rule(),
              for (final l in sale.lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.name, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text(
                              sale.returnedOf(l.id) > 0 ? shopWords.receiptLineReturned(saleLineText(l), qtyText(sale.returnedOf(l.id))) : saleLineText(l),
                              style: moneyStyle(t.bodySmall, color: c.muted, weight: FontWeight.w400),
                            ),
                          ],
                        ),
                      ),
                      Text(Fmt.money(l.total), style: moneyStyle(t.bodyMedium, weight: FontWeight.w600)),
                    ],
                  ),
                ),
              rule(),
              if (sale.discount > 0) ...[
                row(shopWords.subtotal, Fmt.money(sale.subtotal)),
                row(shopWords.discount, '-${Fmt.money(sale.discount)}', color: c.outText),
              ],
              row(texts.total, Fmt.money(sale.total), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              if (sale.paid > 0) row(shopWords.paidBy(sale.method.name), Fmt.money(sale.paid)),
              if (sale.method == PayMethod.cash && sale.received > sale.paid + 0.005) ...[
                row(shopWords.cashReceived, Fmt.money(sale.received)),
                row(shopWords.change, Fmt.money(sale.change), color: c.inText),
              ],
              if (sale.onCredit) ...[
                row(shopWords.onCredit, Fmt.money(sale.owed), color: warnColor(context)),
                if (sale.dueOn != null) row(shopWords.due, Fmt.dayShort(sale.dueOn!)),
              ],
              if (sale.returns.isNotEmpty) ...[
                rule(),
                Text(shopWords.returned, style: t.labelLarge),
                for (final m in sale.returns)
                  row(
                    [
                      shopWords.receiptTimes(qtyText(m.quantity), sale.lines.where((l) => l.id == m.lineId).firstOrNull?.name ?? ''),
                      Fmt.dayShort(m.occurredAt),
                    ].join('  ·  '),
                    '-${Fmt.money(m.refund)}',
                    color: c.outText,
                  ),
                if (sale.returns.any((m) => m.credited > 0))
                  Text(
                    shopWords.receiptCredited(Fmt.money(sale.returns.fold(0.0, (s, m) => s + m.credited))),
                    style: t.bodySmall?.copyWith(color: c.muted),
                  ),
              ],
              rule(),
              Text(
                details.footer.isEmpty ? texts.thankYou : details.footer,
                textAlign: TextAlign.center,
                style: t.bodySmall?.copyWith(color: c.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> openReturn(BuildContext context, ShopSale sale) async {
  final shop = shopOf(context);
  final lines = [
    for (final l in sale.lines)
      if (l.productId != null && sale.returnedOf(l.id) < l.quantity - 0.0005) l,
  ];
  final counts = {for (final l in lines) l.id: 0.0};
  double left(SaleLine l) => l.quantity - sale.returnedOf(l.id) - counts[l.id]!;
  final refund = TextEditingController();
  var touched = false;
  var busy = false;
  final owes = sale.customerId == null ? 0.0 : shop.credit.person(sale.customerId!)?.balance ?? 0;
  final maxCredit = owes <= 0 ? 0.0 : owes;
  final canCredit = ShopRepository.creditLeft(sale).clamp(0.0, maxCredit);
  double worth() => lines.fold(0.0, (s, l) => s + ShopRepository.unitRefund(sale, l) * counts[l.id]!);

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final t = Theme.of(ctx).textTheme;
        if (!touched) refund.text = qtyText((worth() * 100).roundToDouble() / 100);
        final any = counts.values.any((q) => q > 0);
        final amount = readAmount(refund.text) ?? 0;
        final credited = amount.clamp(0.0, canCredit);
        final cash = amount - credited;
        return AlertDialog(
          title: Text(shopWords.returnTitle(sale.number)),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final l in lines)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.name, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                                Text(
                                  sale.returnedOf(l.id) > 0
                                      ? shopWords.returnSoldBack(qtyText(l.quantity), qtyText(sale.returnedOf(l.id)))
                                      : shopWords.returnSold(qtyText(l.quantity)),
                                  style: t.bodySmall?.copyWith(color: ctx.cash.muted),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: counts[l.id]! <= 0
                                ? null
                                : () => setState(() => counts[l.id] = counts[l.id]! - (counts[l.id]! < 1 ? counts[l.id]! : 1)),
                            icon: const Icon(Icons.remove_circle_outline_rounded),
                          ),
                          SizedBox(
                            width: 32,
                            child: Text(
                              qtyText(counts[l.id]!),
                              textAlign: TextAlign.center,
                              style: moneyStyle(t.titleSmall),
                            ),
                          ),
                          IconButton(
                            onPressed: left(l) < 0.0005
                                ? null
                                : () => setState(() => counts[l.id] = counts[l.id]! + (left(l) < 1 ? left(l) : 1)),
                            icon: const Icon(Icons.add_circle_outline_rounded),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  AmountField(
                    controller: refund,
                    label: shopWords.returnRefund,
                    onChanged: (_) => setState(() => touched = true),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    [
                      if (credited >= 0.005) shopWords.returnCredited(Fmt.money(credited)),
                      if (cash >= 0.005) shopWords.returnCash(Fmt.money(cash)),
                    ].join(' '),
                    style: t.bodySmall?.copyWith(color: ctx.cash.muted),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(texts.cancel)),
            FilledButton(
              onPressed: !any || busy
                  ? null
                  : () async {
                      final nav = Navigator.of(ctx);
                      setState(() => busy = true);
                      try {
                        await shop.returnItems(sale, counts, amount, maxCredit: maxCredit);
                        nav.pop();
                      } finally {
                        if (ctx.mounted) setState(() => busy = false);
                      }
                    },
              child: Text(shopWords.returnSave),
            ),
          ],
        );
      },
    ),
  );
}

Future<void> editShopDetails(BuildContext context) async {
  final shop = shopOf(context);
  final settings = context.read<SettingsController>();
  final d = shop.details;
  final address = TextEditingController(text: d.address.isEmpty ? settings.address : d.address);
  final phone = TextEditingController(text: d.phone.isEmpty ? settings.phone : d.phone);
  final footer = TextEditingController(text: d.footer);
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(shopWords.details),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: address,
              decoration: InputDecoration(labelText: texts.address),
              maxLines: 2,
              minLines: 1,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: texts.phone),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: footer,
              decoration: InputDecoration(labelText: shopWords.detailsLast, hintText: shopWords.detailsLastHint),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(texts.cancel)),
        FilledButton(
          onPressed: () async {
            final nav = Navigator.of(ctx);
            await shop.saveDetails(
              ShopDetails(accountId: shop.accountId, address: address.text, phone: phone.text, footer: footer.text),
            );
            nav.pop();
          },
          child: Text(texts.save),
        ),
      ],
    ),
  );
}
