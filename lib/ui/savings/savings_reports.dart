import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../l10n/savings_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/ledger_controller.dart';
import '../../state/savings_controller.dart';
import '../../state/settings_controller.dart';
import '../reports/charts.dart';
import '../reports/type_report.dart';

Widget savingsReport(String name) => _Provide(name == 'savings-by-month' ? const _ByMonth() : const _Progress());

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => SavingsController(context.read<LedgerController>())..load(),
      child: child,
    );
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

class _Progress extends StatelessWidget {
  const _Progress();

  String _pace(GoalProgress g) {
    if (g.goal.finished) return savingsWords.finished;
    if (g.reached) return savingsWords.reached;
    final per = g.perMonthShown;
    if (per != null) return savingsWords.reportMonthly(Fmt.money(per));
    return g.goal.targetOn == null ? savingsWords.noDate : savingsWords.reportDatePassed;
  }

  String _by(GoalProgress g) {
    if (g.goal.targetOn != null) return Fmt.dayShort(g.goal.targetOn!);
    if (g.eta != null) return savingsWords.reportAbout(Fmt.dayShort(g.eta!));
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<SavingsController>();
    final title = texts.reportProgress;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(DateTime.now())),
        totals: [
          ReportTotal(savingsWords.totalSaved, Fmt.money(book.saved)),
          ReportTotal(savingsWords.stillToSave, Fmt.money(book.left)),
          ReportTotal(savingsWords.reportOpenGoals, '${book.open.length}'),
          ReportTotal(savingsWords.reached, texts.stepOf(book.goals.where((g) => g.reached).length, book.goals.length), ReportTone.good),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(savingsWords.goal),
              ReportColumn(savingsWords.target, number: true),
              ReportColumn(savingsWords.saved, number: true),
              ReportColumn(savingsWords.left, number: true),
              ReportColumn(savingsWords.reportPace),
              ReportColumn(savingsWords.reportReachBy),
              ReportColumn(savingsWords.reportDone, number: true),
            ],
            rows: [
              for (final g in book.goals)
                [
                  ReportCell(g.goal.name, g.goal.finished ? ReportTone.muted : ReportTone.plain),
                  ReportCell(Fmt.money(g.target)),
                  ReportCell(Fmt.money(g.saved)),
                  ReportCell(g.goal.finished ? '' : Fmt.money(g.left)),
                  ReportCell(_pace(g), g.status == GoalStatus.behind && !g.goal.finished ? ReportTone.bad : ReportTone.plain),
                  ReportCell(_by(g)),
                  ReportCell('${g.percent}%', g.reached ? ReportTone.good : ReportTone.plain),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell.blank,
              ReportCell(Fmt.money(book.saved)),
              ReportCell(Fmt.money(book.left)),
              ReportCell.blank,
              ReportCell.blank,
              ReportCell.blank,
            ],
            empty: savingsWords.reportNoGoals,
          ),
        ],
      ),
    );
  }
}

class _ByMonth extends StatefulWidget {
  const _ByMonth();

  @override
  State<_ByMonth> createState() => _ByMonthState();
}

class _ByMonthState extends State<_ByMonth> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.yearly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<SavingsController>();
    final title = texts.reportSavedByMonth;
    if (c.loading) return ReportView(title: title, doc: null);
    final now = DateTime.now();
    final all = c.book.byMonth(now);
    final b = _period.bounds;
    final months = b == null
        ? all
        : [
            for (var m = b.$1; m.isBefore(b.$2); m = DateTime(m.year, m.month + 1))
              all.where((x) => x.month == m).firstOrNull ?? SavedMonth(m),
          ];
    final added = months.fold(0.0, (s, m) => s + m.added);
    final withdrawn = months.fold(0.0, (s, m) => s + m.withdrawn);
    final who = <String, double>{};
    for (final m in months) {
      for (final MapEntry(key: id, value: v) in m.byWho.entries) {
        who[id] = (who[id] ?? 0) + v;
      }
    }
    final byPerson = ReportTable(
      title: texts.byPerson,
      columns: [ReportColumn(texts.person), ReportColumn(savingsWords.saved, number: true)],
      rows: [
        for (final MapEntry(key: id, value: v) in who.entries)
          [ReportCell(c.nameOf(id)), ReportCell(Fmt.money(v, signed: true), v < 0 ? ReportTone.bad : ReportTone.plain)],
      ],
      empty: savingsWords.reportNothingInPeriod,
    );
    final net = added - withdrawn;
    final doc = ReportDoc(
      title: title,
      account: _account(context),
      period: _period.label,
      totals: [
        ReportTotal(savingsWords.added, Fmt.money(added), ReportTone.good),
        ReportTotal(savingsWords.withdrawn, Fmt.money(withdrawn), withdrawn >= 0.005 ? ReportTone.bad : ReportTone.plain),
        ReportTotal(
          _period.kind == PeriodKind.all ? savingsWords.reportSavedAll : savingsWords.reportSavedIn(_period.label),
          Fmt.money(net, signed: true),
        ),
        ReportTotal(savingsWords.totalSaved, Fmt.money(c.book.saved)),
      ],
      tables: [
        ReportTable(
          columns: [
            ReportColumn(texts.month),
            ReportColumn(savingsWords.added, number: true),
            ReportColumn(savingsWords.withdrawn, number: true),
            ReportColumn(savingsWords.saved, number: true),
          ],
          rows: [
            for (final m in months)
              [
                ReportCell(Fmt.month(m.month)),
                ReportCell(m.added < 0.005 ? '' : Fmt.money(m.added), ReportTone.good),
                ReportCell(m.withdrawn < 0.005 ? '' : Fmt.money(m.withdrawn), ReportTone.bad),
                ReportCell(Fmt.money(m.net, signed: true)),
              ],
          ],
          total: [
            ReportCell(texts.total),
            ReportCell(Fmt.money(added), ReportTone.good),
            ReportCell(Fmt.money(withdrawn), ReportTone.bad),
            ReportCell(Fmt.money(net, signed: true)),
          ],
          empty: savingsWords.reportNothing,
        ),
        if (c.shared) byPerson,
      ],
    );
    return ReportView(
      title: title,
      doc: doc,
      period: ReportPeriodBar(
        period: _period,
        kinds: const [PeriodKind.yearly, PeriodKind.all],
        onChanged: (p) => setState(() => _period = p),
      ),
      chart: NetBarChart(
        bars: [for (final m in months) (Fmt.monthShort(m.month), m.net)],
        upLabel: savingsWords.saved,
        downLabel: savingsWords.reportTakenOut,
      ),
      below: c.shared ? ReportTableView(byPerson) : null,
    );
  }
}
