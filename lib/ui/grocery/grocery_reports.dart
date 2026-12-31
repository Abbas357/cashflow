import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/models.dart' show GroceryCategoryText;
import '../../l10n/grocery_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/grocery_controller.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../reports/type_report.dart';
import 'item_page.dart';

Widget groceryReport(String name) => _Provide(switch (name) {
  'grocery-prices' => const _Prices(),
  'grocery-by-month' => const _ByMonth(),
  _ => const _ThisMonth(),
});

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(key: ValueKey(id), create: (_) => GroceryController(context.read<LedgerController>())..load(), child: child);
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

String _money(double v) => v.abs() < 0.005 ? '' : Fmt.money(v);

/// Left in green, over in red.
ReportCell _leftCell(double left, {bool budgeted = true}) {
  if (!budgeted) return ReportCell(groceryWords.noBudget, ReportTone.muted);
  if (left < -0.004) return ReportCell(groceryWords.reportOver(Fmt.money(-left)), ReportTone.bad);
  return ReportCell(Fmt.money(left), ReportTone.good);
}

/// By category: planned, bought, and the difference.
class _ThisMonth extends StatefulWidget {
  const _ThisMonth();

  @override
  State<_ThisMonth> createState() => _ThisMonthState();
}

class _ThisMonthState extends State<_ThisMonth> {
  Period? _period;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GroceryController>();
    final title = texts.thisMonth;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final period = _period ?? context.read<SettingsController>().period(PeriodKind.monthly, anchor: book.current?.start);
    final start = period.bounds!.$1;
    final m = book.monthAt(start);
    final bar = ReportPeriodBar(period: period, kinds: const [PeriodKind.monthly], onChanged: (p) => setState(() => _period = p));
    final rows = m?.byCategory ?? const <GroceryCategoryTotal>[];
    return ReportView(
      title: title,
      period: bar,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: period.label,
        totals: m == null
            ? const []
            : [
                ReportTotal(groceryWords.budget, m.budget < 0.005 ? texts.none : Fmt.money(m.budget)),
                ReportTotal(groceryWords.planned, Fmt.money(m.planned)),
                ReportTotal(groceryWords.bought, Fmt.money(m.spent)),
                m.overBudget
                    ? ReportTotal(groceryWords.overBudget, Fmt.money(-m.left), ReportTone.bad)
                    : ReportTotal(groceryWords.left, m.budget < 0.005 ? '-' : Fmt.money(m.left), ReportTone.good),
              ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(texts.category),
              ReportColumn(groceryWords.planned, number: true),
              ReportColumn(groceryWords.bought, number: true),
              ReportColumn(groceryWords.reportDifference, number: true),
            ],
            rows: [
              for (final r in rows) [ReportCell(r.category.label), ReportCell(_money(r.planned)), ReportCell(_money(r.spent)), _difference(r.difference)],
            ],
            total: m == null || rows.isEmpty
                ? null
                : [
                    ReportCell(texts.total),
                    ReportCell(Fmt.money(m.planned)),
                    ReportCell(Fmt.money(m.spent)),
                    _difference((m.planned * 100 - m.spent * 100).round() / 100),
                  ],
            empty: m == null ? groceryWords.reportNoList(period.label) : groceryWords.reportNothing,
          ),
          if (m != null && m.extras.isNotEmpty)
            ReportTable(
              title: groceryWords.reportOffList,
              columns: [ReportColumn(groceryWords.item), ReportColumn(groceryWords.bought), ReportColumn(groceryWords.spent, number: true)],
              rows: [
                for (final l in m.extras) [ReportCell(l.name), ReportCell(l.qty(l.bought)), ReportCell(Fmt.money(l.spent))],
              ],
            ),
        ],
      ),
    );
  }

  /// Under the plan is good, over it is bad.
  static ReportCell _difference(double d) {
    if (d.abs() < 0.005) return const ReportCell('');
    return d > 0 ? ReportCell(groceryWords.reportUnder(Fmt.money(d)), ReportTone.good) : ReportCell(groceryWords.reportOverPlan(Fmt.money(-d)), ReportTone.bad);
  }
}

/// Items whose price moved, since last month and since three months ago.
class _Prices extends StatelessWidget {
  const _Prices();

  static ReportCell _pct(double? p) {
    if (p == null) return ReportCell.blank;
    final r = p.round();
    return ReportCell(priceChangeText(p), r > 0 ? ReportTone.bad : (r < 0 ? ReportTone.good : ReportTone.muted));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GroceryController>();
    final title = texts.reportPriceChanges;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final rows =
        [for (final i in book.items) (item: i, month: book.changeSinceLastMonth(i), three: book.changeSince(i, 3))]
            .where((r) => (r.month.percent ?? 0).round() != 0 || (r.three.percent ?? 0).round() != 0)
            .toList()
          ..sort((a, b) => (b.month.percent ?? b.three.percent ?? 0).abs().compareTo((a.month.percent ?? a.three.percent ?? 0).abs()));
    final up = rows.where((r) => (r.month.percent ?? 0).round() > 0).length;
    final down = rows.where((r) => (r.month.percent ?? 0).round() < 0).length;
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(book.today)),
        totals: [
          ReportTotal(groceryWords.reportUp, '$up', up > 0 ? ReportTone.bad : ReportTone.plain),
          ReportTotal(groceryWords.reportDown, '$down', down > 0 ? ReportTone.good : ReportTone.plain),
          ReportTotal(groceryWords.reportPriced, texts.stepOf(book.items.where((i) => book.latestPrice(i) > 0).length, book.items.length)),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(groceryWords.item),
              ReportColumn(groceryWords.reportNow, number: true),
              ReportColumn(groceryWords.reportThreeAgo, number: true),
              ReportColumn(groceryWords.reportSinceThen, number: true),
              ReportColumn(texts.lastMonth, number: true),
              ReportColumn(groceryWords.sinceLastMonth, number: true),
            ],
            rows: [
              for (final r in rows)
                [
                  ReportCell('${r.item.name} (${r.item.unit.short})'),
                  ReportCell(Fmt.money(r.month.now)),
                  r.three.then == null ? ReportCell.blank : ReportCell(Fmt.money(r.three.then!)),
                  _pct(r.three.percent),
                  r.month.then == null ? ReportCell.blank : ReportCell(Fmt.money(r.month.then!)),
                  _pct(r.month.percent),
                ],
            ],
            empty: groceryWords.reportNoPrices,
            onTap: (n) => openItemPage(context, rows[n].item.id),
          ),
        ],
      ),
    );
  }
}

/// Each month of a year: budget, spent, left or over.
class _ByMonth extends StatefulWidget {
  const _ByMonth();

  @override
  State<_ByMonth> createState() => _ByMonthState();
}

class _ByMonthState extends State<_ByMonth> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.yearly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GroceryController>();
    final title = texts.reportByMonth;
    if (c.loading) return ReportView(title: title, doc: null);
    final months = [
      for (final m in c.book.months)
        if (_period.contains(m.start)) m,
    ];
    double sum(double Function(GroceryMonthState) f) => months.fold(0, (s, m) => (s * 100 + f(m) * 100).round() / 100);
    final budget = sum((m) => m.budget), spent = sum((m) => m.spent), planned = sum((m) => m.planned);
    final budgeted = months.where((m) => m.budget >= 0.005).toList();
    final leftOfBudgeted = budgeted.fold(0.0, (s, m) => (s * 100 + m.left * 100).round() / 100);
    return ReportView(
      title: title,
      period: ReportPeriodBar(period: _period, kinds: const [PeriodKind.yearly], onChanged: (p) => setState(() => _period = p)),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal(groceryWords.spent, Fmt.money(spent)),
          ReportTotal(groceryWords.budget, Fmt.money(budget)),
          leftOfBudgeted < -0.004
              ? ReportTotal(groceryWords.overBudget, Fmt.money(-leftOfBudgeted), ReportTone.bad)
              : ReportTotal(groceryWords.left, Fmt.money(leftOfBudgeted), ReportTone.good),
          ReportTotal(groceryWords.reportAverage, months.isEmpty ? '-' : Fmt.money((spent / months.length * 100).round() / 100)),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(texts.month),
              ReportColumn(groceryWords.budget, number: true),
              ReportColumn(groceryWords.planned, number: true),
              ReportColumn(groceryWords.spent, number: true),
              ReportColumn(groceryWords.reportLeftOver, number: true),
            ],
            rows: [
              for (final m in months.reversed)
                [
                  ReportCell(Fmt.month(m.start)),
                  ReportCell(_money(m.budget)),
                  ReportCell(_money(m.planned)),
                  ReportCell(Fmt.money(m.spent)),
                  _leftCell(m.left, budgeted: m.budget >= 0.005),
                ],
            ],
            total: months.isEmpty
                ? null
                : [
                    ReportCell(texts.total),
                    ReportCell(Fmt.money(budget)),
                    ReportCell(Fmt.money(planned)),
                    ReportCell(Fmt.money(spent)),
                    _leftCell(leftOfBudgeted, budgeted: budgeted.isNotEmpty),
                  ],
            empty: groceryWords.reportNoMonth(_period.label),
          ),
        ],
      ),
    );
  }
}
