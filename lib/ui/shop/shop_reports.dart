import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/shop.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/shop_texts.dart';
import '../../state/debts.dart' show PersonDebt;
import '../../state/dues.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../../state/shop_controller.dart';
import '../reports/type_report.dart';
import '../widgets/common.dart';
import 'shop_home.dart';
import 'shop_widgets.dart';

Widget shopReport(String name) => _Provide(switch (name) {
  'shop-stock' => const _Stock(),
  'shop-dues' => const _Dues(),
  _ => const _Sales(),
});

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => ShopController(context.read<LedgerController>())..load(),
      child: child,
    );
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

String _money(double v) => v.abs() < 0.005 ? '' : Fmt.money(v);

/// The shop's own tabs already show these; a report links to them.
Widget _tab(BuildContext context, ShopTab tab, String label) => OutlinedButton.icon(
  onPressed: () => openShopTab(context, context.read<ShopController>().accountId, tab),
  icon: Icon(tab.icon),
  label: Text(label),
);

class _Sales extends StatefulWidget {
  const _Sales();

  @override
  State<_Sales> createState() => _SalesState();
}

class _SalesState extends State<_Sales> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);
  (Period, int)? _asked;
  List<ShopSale>? _sales;
  bool _failed = false;

  void _load(ShopController shop, int revision) {
    final ask = (_period, revision);
    if (_asked == ask) return;
    _asked = ask;
    final b = _period.bounds!;
    shop.sales(from: b.$1, to: b.$2).then(
      (s) {
        if (mounted && _asked == ask) setState(() => _sales = s);
      },
      onError: (Object _) {
        if (mounted && _asked == ask) setState(() => _failed = true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final revision = context.select<LedgerController, int>((l) => l.revision);
    final title = texts.reportSales;
    if (!shop.loading) _load(shop, revision);
    final sales = _sales;
    final bar = ReportPeriodBar(
      period: _period,
      kinds: const [PeriodKind.monthly, PeriodKind.yearly],
      onChanged: (p) => setState(() {
        _period = p;
        _sales = null;
        _failed = false;
      }),
    );
    if (_failed) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: EmptyState(
          icon: Icons.error_outline_rounded,
          title: shopWords.reportFailed,
          message: shopWords.reportFailedText,
          action: FilledButton(
            onPressed: () => setState(() {
              _failed = false;
              _asked = null;
            }),
            child: Text(texts.tryAgain),
          ),
        ),
      );
    }
    if (shop.loading || sales == null) return ReportView(title: title, doc: null, period: bar);
    final months = _period.kind == PeriodKind.yearly;
    final rows = statsBy(sales, months: months);
    final all = ShopStats.of(sales);
    final costed = all.uncosted < 0.005;
    return ReportView(
      title: title,
      period: bar,
      links: [_tab(context, ShopTab.overview, texts.overview), _tab(context, ShopTab.sales, shopWords.reportEvery)],
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal(shopWords.sales, Fmt.money(all.sales), ReportTone.good),
          ReportTotal(shopWords.profit, Fmt.money(all.profit), all.profit < 0 ? ReportTone.bad : ReportTone.plain),
          ReportTotal(shopWords.discounts, Fmt.money(all.discounts)),
          costed
              ? ReportTotal(shopWords.reportReceipts, '${all.count}')
              : ReportTotal(shopWords.reportNoCost, Fmt.money(all.uncosted), ReportTone.warn),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(months ? texts.month : texts.reportDay),
              ReportColumn(shopWords.reportReceipts, number: true),
              ReportColumn(shopWords.discounts, number: true),
              ReportColumn(shopWords.returned, number: true),
              ReportColumn(shopWords.profit, number: true),
              ReportColumn(shopWords.sales, number: true),
            ],
            rows: [
              for (final MapEntry(key: at, value: s) in rows.entries.toList().reversed)
                [
                  ReportCell(months ? Fmt.month(at) : Fmt.dayShort(at)),
                  ReportCell('${s.count}'),
                  ReportCell(_money(s.discounts)),
                  ReportCell(_money(s.refunds), ReportTone.bad),
                  ReportCell(
                    Fmt.money(s.profit),
                    s.uncosted >= 0.005 ? ReportTone.warn : (s.profit < 0 ? ReportTone.bad : ReportTone.plain),
                  ),
                  ReportCell(Fmt.money(s.sales), ReportTone.good),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell('${all.count}'),
              ReportCell(Fmt.money(all.discounts)),
              ReportCell(_money(all.refunds), ReportTone.bad),
              ReportCell(Fmt.money(all.profit), costed ? ReportTone.plain : ReportTone.warn),
              ReportCell(Fmt.money(all.sales), ReportTone.good),
            ],
            empty: shopWords.reportNoSales(_period.label),
          ),
          if (!costed)
            ReportTable(
              columns: [ReportColumn(shopWords.reportNote)],
              rows: [
                [
                  ReportCell(
                    shopWords.reportNoCostText,
                    ReportTone.muted,
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _Stock extends StatelessWidget {
  const _Stock();

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final title = texts.reportStock;
    if (shop.loading) return ReportView(title: title, doc: null);
    final value = shop.stockValue;
    final reorder = shop.reorder;
    final out = reorder.where((p) => shop.levelOf(p) == StockLevel.out).length;
    final products = [...shop.products]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    String qty(ShopProduct p, double q) => '${qtyText(q)} ${p.unit.short}'.trim();
    return ReportView(
      title: title,
      links: [_tab(context, ShopTab.products, shopWords.products)],
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(DateTime.now())),
        totals: [
          ReportTotal(shopWords.reportAtCost, Fmt.money(value.cost)),
          ReportTotal(shopWords.reportAtPrice, Fmt.money(value.value), ReportTone.good),
          ReportTotal(shopWords.reportLow, '${reorder.length - out}', reorder.length > out ? ReportTone.warn : ReportTone.plain),
          ReportTotal(shopWords.reportOut, '$out', out > 0 ? ReportTone.bad : ReportTone.plain),
        ],
        tables: [
          ReportTable(
            title: shopWords.reportLowOrOut,
            columns: [
              ReportColumn(shopWords.product),
              ReportColumn(shopWords.reportMinimum, number: true),
              ReportColumn(shopWords.inStock, number: true),
            ],
            rows: [
              for (final p in reorder)
                [
                  ReportCell(p.name),
                  ReportCell(qty(p, p.minStock)),
                  ReportCell(
                    shop.levelOf(p) == StockLevel.out ? shopWords.reportOut : qty(p, shop.stockOf(p.id)),
                    shop.levelOf(p) == StockLevel.out ? ReportTone.bad : ReportTone.warn,
                  ),
                ],
            ],
            empty: shopWords.reportNoneLow,
          ),
          ReportTable(
            title: shopWords.reportValue,
            columns: [
              ReportColumn(shopWords.product),
              ReportColumn(shopWords.inStock, number: true),
              ReportColumn(shopWords.reportCostColumn, number: true),
              ReportColumn(shopWords.reportAtPrice, number: true),
            ],
            rows: [
              for (final p in products)
                if (shop.stockOf(p.id) > 0)
                  [
                    ReportCell(p.name),
                    ReportCell(qty(p, shop.stockOf(p.id))),
                    ReportCell(p.cost < 0.005 ? shopWords.reportNoCostPrice : Fmt.money(shop.stockOf(p.id) * p.cost), p.cost < 0.005 ? ReportTone.muted : ReportTone.plain),
                    ReportCell(Fmt.money(shop.stockOf(p.id) * p.price), ReportTone.good),
                  ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell.blank,
              ReportCell(Fmt.money(value.cost)),
              ReportCell(Fmt.money(value.value), ReportTone.good),
            ],
            empty: shopWords.reportNoStock,
          ),
        ],
      ),
    );
  }
}

class _Dues extends StatelessWidget {
  const _Dues();

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final title = texts.reportCustomerDues;
    if (shop.loading) return ReportView(title: title, doc: null);
    final book = shop.credit;
    final now = DateTime.now();
    DateTime since(PersonDebt p) => p.open.firstOrNull?.entry.occurredAt ?? p.entries.last.occurredAt;
    final customers = [for (final p in book.people) if (p.theyOwe) p]..sort((a, b) => since(a).compareTo(since(b)));
    final suppliers = [for (final p in book.people) if (p.iOwe) p];
    ReportCell due(DateTime? d) {
      if (d == null) return ReportCell(shopWords.noDate, ReportTone.muted);
      return ReportCell(Fmt.dayShort(d), d.isBefore(dayOf(now)) ? ReportTone.bad : ReportTone.plain);
    }

    return ReportView(
      title: title,
      links: [_tab(context, ShopTab.customers, shopWords.customers)],
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(now)),
        totals: [
          ReportTotal(shopWords.customersOweYou, Fmt.money(book.toGet), ReportTone.good),
          ReportTotal(shopWords.reportCustomersOwing, '${customers.length}'),
          ReportTotal(shopWords.youOweSuppliers, Fmt.money(book.toGive), book.toGive >= 0.005 ? ReportTone.bad : ReportTone.plain),
        ],
        tables: [
          ReportTable(
            title: shopWords.customers,
            columns: [
              ReportColumn(shopWords.customer),
              ReportColumn(shopWords.reportSince),
              ReportColumn(shopWords.reportNextDue),
              ReportColumn(shopWords.reportOwes, number: true),
            ],
            rows: [
              for (final p in customers)
                [
                  ReportCell(p.person.name),
                  ReportCell(Fmt.dayShort(since(p))),
                  due(p.nextDue),
                  ReportCell(Fmt.money(p.balance), ReportTone.good),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell.blank,
              ReportCell.blank,
              ReportCell(Fmt.money(book.toGet), ReportTone.good),
            ],
            empty: shopWords.reportNobodyOwes,
          ),
          if (suppliers.isNotEmpty)
            ReportTable(
              title: shopWords.reportSuppliers,
              columns: [ReportColumn(shopWords.supplier), ReportColumn(shopWords.reportSince), ReportColumn(shopWords.youOwe, number: true)],
              rows: [
                for (final p in suppliers)
                  [
                    ReportCell(p.person.name),
                    ReportCell(Fmt.dayShort(since(p))),
                    ReportCell(Fmt.money(-p.balance), ReportTone.bad),
                  ],
              ],
              total: [ReportCell(texts.total), ReportCell.blank, ReportCell(Fmt.money(book.toGive), ReportTone.bad)],
            ),
        ],
      ),
    );
  }
}
