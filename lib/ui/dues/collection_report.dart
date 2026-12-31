import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../l10n/shared_texts.dart';
import '../../state/settings_controller.dart';
import '../reports/type_report.dart';

typedef MonthCollection = ({double expected, double collected, double outstanding});

/// Month by month for a year: what was owed in each month, what came in, and what of it is still owed.
class CollectionReport extends StatefulWidget {
  final String account;

  /// The first month anything was owed; months before it are left out.
  final DateTime? first;

  final MonthCollection Function(DateTime month) of;

  /// Owed from before this month, as the home shows it.
  final double arrears;

  const CollectionReport({super.key, required this.account, required this.first, required this.of, required this.arrears});

  @override
  State<CollectionReport> createState() => _CollectionReportState();
}

class _CollectionReportState extends State<CollectionReport> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.yearly);

  @override
  Widget build(BuildContext context) {
    final title = texts.reportCollection;
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final first = widget.first;
    final months = [
      for (final m in _period.months)
        if (first != null && !m.isBefore(DateTime(first.year, first.month)) && !m.isAfter(thisMonth)) (m, widget.of(m)),
    ];
    double sum(double Function(MonthCollection) f) => months.fold(0.0, (s, m) => s + f(m.$2));
    final expected = sum((m) => m.expected), collected = sum((m) => m.collected), outstanding = sum((m) => m.outstanding);
    String money(double v) => v.abs() < 0.005 ? '' : Fmt.money(v);
    return ReportView(
      title: title,
      period: ReportPeriodBar(
        period: _period,
        kinds: const [PeriodKind.yearly],
        onChanged: (p) => setState(() => _period = p),
      ),
      doc: ReportDoc(
        title: title,
        account: widget.account,
        period: _period.label,
        totals: [
          ReportTotal(texts.expected, Fmt.money(expected)),
          ReportTotal(texts.collected, Fmt.money(collected), ReportTone.good),
          ReportTotal(texts.stillOwed, Fmt.money(outstanding), outstanding >= 0.005 ? ReportTone.bad : ReportTone.plain),
          ReportTotal(texts.arrearsToday, Fmt.money(widget.arrears), widget.arrears >= 0.005 ? ReportTone.bad : ReportTone.plain),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(texts.month),
              ReportColumn(texts.expected, number: true),
              ReportColumn(texts.collected, number: true),
              ReportColumn(texts.stillOwed, number: true),
            ],
            rows: [
              for (final (m, v) in months.reversed)
                [
                  ReportCell(Fmt.month(m)),
                  ReportCell(money(v.expected)),
                  ReportCell(money(v.collected), ReportTone.good),
                  v.outstanding < 0.005
                      ? ReportCell(v.expected < 0.005 ? '' : texts.paid, ReportTone.muted)
                      : ReportCell(Fmt.money(v.outstanding), ReportTone.bad),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell(Fmt.money(expected)),
              ReportCell(Fmt.money(collected), ReportTone.good),
              ReportCell(Fmt.money(outstanding), outstanding >= 0.005 ? ReportTone.bad : ReportTone.plain),
            ],
            empty: texts.collectionNone(_period.label),
          ),
        ],
      ),
    );
  }
}
