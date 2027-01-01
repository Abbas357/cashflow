import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../l10n/fees_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/fee_controller.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../dues/collection_report.dart';
import '../reports/type_report.dart';

Widget feeReport(String name) => _Provide(switch (name) {
  'fees-unpaid' => const _Unpaid(),
  'fees-by-group' => const _ByGroup(),
  _ => const _Collection(),
});

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => FeeController(context.read<LedgerController>())..load(),
      child: child,
    );
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

ReportTone _owedTone(double v) => v >= 0.005 ? ReportTone.bad : ReportTone.plain;

class _Collection extends StatelessWidget {
  const _Collection();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<FeeController>();
    if (c.loading) return ReportView(title: texts.reportCollection, doc: null);
    final book = c.book;
    final starts = [
      for (final m in book.members) ...[m.plan.firstMonth, for (final ch in m.charges) ch.charge.dueOn],
    ]..sort();
    return CollectionReport(
      account: _account(context),
      first: starts.firstOrNull,
      arrears: book.totals().arrears,
      of: (m) {
        final v = book.totals(null, m);
        return (expected: v.expected, collected: v.collected, outstanding: v.outstanding);
      },
    );
  }
}

class _Unpaid extends StatelessWidget {
  const _Unpaid();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<FeeController>();
    final title = texts.reportUnpaid;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final owing = [for (final m in book.members) if (m.owing) m]
      ..sort((a, b) => (a.owingSince ?? book.today).compareTo(b.owingSince ?? book.today));
    final owed = owing.fold(0.0, (s, m) => s + m.owed);
    final late = owing.where((m) => m.owingSince != null && m.owingSince!.isBefore(book.today)).length;
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(book.today)),
        totals: [
          ReportTotal(feesWords.reportOwedInAll, Fmt.money(owed), _owedTone(owed)),
          ReportTotal(texts.arrears, Fmt.money(book.totals().arrears), _owedTone(book.totals().arrears)),
          ReportTotal(feesWords.reportMembersOwing, '${owing.length}'),
          ReportTotal(texts.late, '$late', late > 0 ? ReportTone.bad : ReportTone.plain),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(feesWords.member),
              ReportColumn(feesWords.group),
              ReportColumn(feesWords.reportFor),
              ReportColumn(texts.due),
              ReportColumn(texts.late),
              ReportColumn(feesWords.reportOwed, number: true),
            ],
            rows: [
              for (final m in owing)
                [
                  ReportCell(m.name, m.left ? ReportTone.muted : ReportTone.plain),
                  ReportCell([m.group?.name ?? '', if (m.left) feesWords.reportLeft].where((s) => s.isNotEmpty).join(texts.comma)),
                  ReportCell(
                    [
                      monthsText([for (final d in m.dues.unpaid) d.month]),
                      for (final ch in m.chargesOwing) ch.charge.what,
                    ].where((s) => s.isNotEmpty).join(texts.comma),
                  ),
                  ReportCell(m.owingSince == null ? '' : Fmt.dayShort(m.owingSince!)),
                  () {
                    final since = m.owingSince;
                    final days = since == null ? 0 : daysBetween(since, book.today);
                    return days > 0 ? ReportCell(dueIn(-days), ReportTone.bad) : ReportCell(feesWords.reportNotLate, ReportTone.muted);
                  }(),
                  ReportCell(Fmt.money(m.owed), ReportTone.bad),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell.blank,
              ReportCell.blank,
              ReportCell.blank,
              ReportCell.blank,
              ReportCell(Fmt.money(owed), ReportTone.bad),
            ],
            empty: feesWords.reportNobodyOwes,
          ),
        ],
      ),
    );
  }
}

class _ByGroup extends StatefulWidget {
  const _ByGroup();

  @override
  State<_ByGroup> createState() => _ByGroupState();
}

class _ByGroupState extends State<_ByGroup> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<FeeController>();
    final title = texts.reportByGroup;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final month = _period.bounds!.$1;
    final all = book.totals(null, month);
    final loose = book.inGroupAt(null, month);
    // A member who moved counts in the group they were in that month.
    final rows = [
      for (final g in book.groups)
        if (book.inGroupAt(g.id, month) case final list)
          (g.name, list.where((m) => m.memberIn(month)).length, FeeTotals.of(list, book.today, month: month)),
      if (loose.isNotEmpty) (feesWords.reportNoGroup, loose.where((m) => m.memberIn(month)).length, FeeTotals.of(loose, book.today, month: month)),
    ];
    String money(double v) => v.abs() < 0.005 ? '' : Fmt.money(v);
    return ReportView(
      title: title,
      period: ReportPeriodBar(
        period: _period,
        kinds: const [PeriodKind.monthly],
        onChanged: (p) => setState(() => _period = p),
      ),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal(feesWords.reportDue, Fmt.money(all.expected)),
          ReportTotal(feesWords.reportPaid, Fmt.money(all.collected), ReportTone.good),
          ReportTotal(texts.stillOwed, Fmt.money(all.outstanding), _owedTone(all.outstanding)),
          ReportTotal(feesWords.groups, '${book.groups.length}'),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(feesWords.group),
              ReportColumn(feesWords.members, number: true),
              ReportColumn(feesWords.reportDue, number: true),
              ReportColumn(feesWords.reportPaid, number: true),
              ReportColumn(texts.stillOwed, number: true),
            ],
            rows: [
              for (final (name, count, v) in rows)
                [
                  ReportCell(name),
                  ReportCell('$count'),
                  ReportCell(money(v.expected)),
                  ReportCell(money(v.collected), ReportTone.good),
                  v.outstanding < 0.005
                      ? ReportCell(v.expected < 0.005 ? '' : texts.paid, ReportTone.muted)
                      : ReportCell(Fmt.money(v.outstanding), ReportTone.bad),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell('${rows.fold(0, (s, r) => s + r.$2)}'),
              ReportCell(Fmt.money(all.expected)),
              ReportCell(Fmt.money(all.collected), ReportTone.good),
              ReportCell(Fmt.money(all.outstanding), _owedTone(all.outstanding)),
            ],
            empty: feesWords.groupsNone,
          ),
        ],
      ),
    );
  }
}
