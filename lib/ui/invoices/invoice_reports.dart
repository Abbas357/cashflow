import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../l10n/invoices_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/invoice_controller.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../reports/type_report.dart';
import 'customer_page.dart';
import 'invoice_pane.dart';

Widget invoiceReport(String name) => _Provide(switch (name) {
  'invoices-outstanding' => const _Outstanding(),
  'invoices-by-customer' => const _ByCustomer(),
  'invoices-tax' => const _Year(tax: true),
  _ => const _Year(tax: false),
});

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => InvoiceController(context.read<LedgerController>())..load(),
      child: child,
    );
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

String _money(double v) => v.abs() < 0.005 ? '' : Fmt.money(v);

ReportTone _owedTone(double v) => v >= 0.005 ? ReportTone.bad : ReportTone.plain;

/// Sales, or tax, month by month for a year.
class _Year extends StatefulWidget {
  final bool tax;

  const _Year({required this.tax});

  @override
  State<_Year> createState() => _YearState();
}

class _YearState extends State<_Year> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.yearly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InvoiceController>();
    final title = widget.tax ? texts.reportTax : texts.reportSales;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final first = book.firstMonth;
    final latest = book.lastMonth;
    final last = latest != null && latest.isAfter(thisMonth) ? latest : thisMonth;
    final months = [
      for (final m in _period.months)
        if (first != null && !m.isBefore(first) && !m.isAfter(last)) book.monthSales(m),
    ];
    double sum(double Function(MonthSales) f) => months.fold(0.0, (s, m) => s + f(m));
    final invoiced = sum((m) => m.invoiced), received = sum((m) => m.received), owed = sum((m) => m.owed), tax = sum((m) => m.tax);
    final bar = ReportPeriodBar(period: _period, kinds: const [PeriodKind.yearly], onChanged: (p) => setState(() => _period = p));
    final table = widget.tax
        ? ReportTable(
            columns: [
              ReportColumn(texts.month),
              ReportColumn(invoicesWords.invoiced, number: true),
              ReportColumn(invoicesWords.reportBeforeTax, number: true),
              ReportColumn(invoicesWords.tax, number: true),
            ],
            rows: [
              for (final m in months.reversed)
                [
                  ReportCell(Fmt.month(m.month)),
                  ReportCell(_money(m.invoiced)),
                  ReportCell(_money(m.invoiced - m.tax)),
                  ReportCell(_money(m.tax), ReportTone.warn),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell(Fmt.money(invoiced)),
              ReportCell(Fmt.money(invoiced - tax)),
              ReportCell(Fmt.money(tax), ReportTone.warn),
            ],
            empty: book.taxUsed
                ? invoicesWords.reportNoInvoices(_period.label)
                : invoicesWords.reportNoTax,
          )
        : ReportTable(
            columns: [
              ReportColumn(texts.month),
              ReportColumn(invoicesWords.invoiced, number: true),
              ReportColumn(invoicesWords.received, number: true),
              ReportColumn(texts.stillOwed, number: true),
            ],
            rows: [
              for (final m in months.reversed)
                [
                  ReportCell(Fmt.month(m.month)),
                  ReportCell(_money(m.invoiced)),
                  ReportCell(_money(m.received), ReportTone.good),
                  m.owed < 0.005
                      ? ReportCell(m.invoiced < 0.005 ? '' : texts.paid, ReportTone.muted)
                      : ReportCell(Fmt.money(m.owed), ReportTone.bad),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell(Fmt.money(invoiced)),
              ReportCell(Fmt.money(received), ReportTone.good),
              ReportCell(Fmt.money(owed), _owedTone(owed)),
            ],
            empty: invoicesWords.reportNoInvoices(_period.label),
          );
    return ReportView(
      title: title,
      period: bar,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: widget.tax
            ? [
                ReportTotal(invoicesWords.reportTaxCharged, Fmt.money(tax), ReportTone.warn),
                ReportTotal(invoicesWords.invoiced, Fmt.money(invoiced)),
                ReportTotal(invoicesWords.reportBeforeTax, Fmt.money(invoiced - tax)),
              ]
            : [
                ReportTotal(invoicesWords.invoiced, Fmt.money(invoiced)),
                ReportTotal(invoicesWords.received, Fmt.money(received), ReportTone.good),
                ReportTotal(texts.stillOwed, Fmt.money(owed), _owedTone(owed)),
                ReportTotal(invoicesWords.reportOwedToday, Fmt.money(book.outstanding), _owedTone(book.outstanding)),
              ],
        tables: [if (!widget.tax || book.taxUsed) table else ReportTable(columns: [ReportColumn(texts.month)], rows: const [], empty: table.empty)],
      ),
    );
  }
}

class _Outstanding extends StatelessWidget {
  const _Outstanding();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InvoiceController>();
    final title = texts.reportOutstanding;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final ages = book.byAge;
    double sum(InvoiceAge a) => ages[a]!.fold(0.0, (s, i) => s + i.balance);
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(book.today)),
        totals: [
          ReportTotal(texts.outstanding, Fmt.money(book.outstanding), _owedTone(book.outstanding)),
          ReportTotal(texts.overdue, Fmt.money(book.overdue), _owedTone(book.overdue)),
          ReportTotal(invoicesWords.ageNotDue, Fmt.money(sum(InvoiceAge.notDue))),
          ReportTotal(invoicesWords.reportUnpaidCount, '${ages.values.fold(0, (s, l) => s + l.length)}'),
        ],
        tables: [
          for (final age in InvoiceAge.values)
            ReportTable(
              title: age.label,
              columns: [
                ReportColumn(invoicesWords.customer),
                ReportColumn(invoicesWords.invoice),
                ReportColumn(invoicesWords.due),
                ReportColumn(texts.total, number: true),
                ReportColumn(invoicesWords.owed, number: true),
              ],
              rows: [
                for (final i in ages[age]!)
                  [
                    ReportCell(i.name),
                    ReportCell(i.number),
                    ReportCell(Fmt.dayShort(i.invoice.dueOn), age == InvoiceAge.notDue ? ReportTone.plain : ReportTone.bad),
                    ReportCell(Fmt.money(i.total)),
                    ReportCell(Fmt.money(i.balance), age == InvoiceAge.notDue ? ReportTone.plain : ReportTone.bad),
                  ],
              ],
              total: ages[age]!.isEmpty
                  ? null
                  : [
                      ReportCell(texts.total),
                      ReportCell.blank,
                      ReportCell.blank,
                      ReportCell.blank,
                      ReportCell(Fmt.money(sum(age)), age == InvoiceAge.notDue ? ReportTone.plain : ReportTone.bad),
                    ],
              empty: invoicesWords.reportNone,
              onTap: (r) => openInvoicePage(context, ages[age]![r].id),
            ),
        ],
      ),
    );
  }
}

class _ByCustomer extends StatelessWidget {
  const _ByCustomer();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InvoiceController>();
    final title = texts.reportByCustomer;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final customers = [for (final cu in book.customers) if (cu.invoices.any((i) => i.counts)) cu];
    double sum(double Function(CustomerState) f) => customers.fold(0.0, (s, cu) => s + f(cu));
    final invoiced = sum((cu) => cu.invoiced), paid = sum((cu) => cu.paid), owed = sum((cu) => cu.owed);
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: invoicesWords.reportAllTime(Fmt.dayShort(book.today)),
        totals: [
          ReportTotal(invoicesWords.invoiced, Fmt.money(invoiced)),
          ReportTotal(invoicesWords.paid, Fmt.money(paid), ReportTone.good),
          ReportTotal(invoicesWords.owed, Fmt.money(owed), _owedTone(owed)),
          ReportTotal(invoicesWords.reportOwing, '${customers.where((cu) => cu.owing).length}'),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(invoicesWords.customer),
              ReportColumn(invoicesWords.invoices, number: true),
              ReportColumn(invoicesWords.invoiced, number: true),
              ReportColumn(invoicesWords.paid, number: true),
              ReportColumn(invoicesWords.owed, number: true),
            ],
            rows: [
              for (final cu in customers)
                [
                  ReportCell(cu.person.name),
                  ReportCell('${cu.invoices.where((i) => i.counts).length}'),
                  ReportCell(Fmt.money(cu.invoiced)),
                  ReportCell(_money(cu.paid), ReportTone.good),
                  cu.owing
                      ? ReportCell(Fmt.money(cu.owed), cu.lateDays > 0 ? ReportTone.bad : ReportTone.plain)
                      : ReportCell(invoicesWords.paidUp, ReportTone.muted),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell('${customers.fold(0, (s, cu) => s + cu.invoices.where((i) => i.counts).length)}'),
              ReportCell(Fmt.money(invoiced)),
              ReportCell(Fmt.money(paid), ReportTone.good),
              ReportCell(Fmt.money(owed), _owedTone(owed)),
            ],
            empty: invoicesWords.noInvoicesYet,
            onTap: (r) => openCustomerPage(context, customers[r].person.id),
          ),
        ],
      ),
    );
  }
}
