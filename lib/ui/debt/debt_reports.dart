import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../l10n/debt_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/debts.dart';
import '../../state/ledger_controller.dart';
import '../reports/type_report.dart';

Widget debtReport(String name) => switch (name) {
  'debt-due-dates' => const _DueDates(),
  _ => const _Balances(),
};

String _money(double v) => v.abs() < 0.005 ? '' : Fmt.money(v);

/// Above zero they owe me.
ReportCell _owed(double v) {
  if (v >= 0.005) return ReportCell(debtWords.reportToGet(Fmt.money(v)), ReportTone.good);
  if (v <= -0.005) return ReportCell(debtWords.reportToGive(Fmt.money(-v)), ReportTone.bad);
  return ReportCell(texts.settled, ReportTone.muted);
}

(DebtBook, String, bool) _read(LedgerController l) => (l.debts, l.current?.name ?? '', l.loading);

class _Balances extends StatelessWidget {
  const _Balances();

  @override
  Widget build(BuildContext context) {
    final (book, account, loading) = context.select<LedgerController, (DebtBook, String, bool)>(_read);
    final title = texts.reportBalances;
    if (loading) return ReportView(title: title, doc: null);
    final people = [...book.people]..sort((a, b) => a.person.name.toLowerCase().compareTo(b.person.name.toLowerCase()));
    double sum(double Function(PersonDebt) f) => people.fold(0.0, (s, p) => s + f(p));
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: account,
        period: texts.asOf(Fmt.dayShort(DateTime.now())),
        totals: [
          ReportTotal(debtWords.willGet, Fmt.money(book.toGet), ReportTone.good),
          ReportTotal(debtWords.willGive, Fmt.money(book.toGive), ReportTone.bad),
          ReportTotal(texts.net, Fmt.money(book.net), book.net < 0 ? ReportTone.bad : ReportTone.plain),
          ReportTotal(texts.people, '${people.length}'),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(texts.person),
              ReportColumn(debtWords.reportGiven, number: true),
              ReportColumn(debtWords.reportTaken, number: true),
              ReportColumn(debtWords.reportSettled, number: true),
              ReportColumn(texts.balance, number: true),
            ],
            rows: [
              for (final p in people)
                [
                  ReportCell(p.person.name),
                  ReportCell(_money(p.given)),
                  ReportCell(_money(p.taken)),
                  ReportCell(_money(p.settled)),
                  _owed(p.balance),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell(Fmt.money(sum((p) => p.given))),
              ReportCell(Fmt.money(sum((p) => p.taken))),
              ReportCell(Fmt.money(sum((p) => p.settled))),
              ReportCell(debtWords.reportNet(Fmt.money(book.net)), book.net < 0 ? ReportTone.bad : ReportTone.plain),
            ],
            empty: debtWords.reportNoPeople,
          ),
        ],
      ),
    );
  }
}

class _DueDates extends StatelessWidget {
  const _DueDates();

  @override
  Widget build(BuildContext context) {
    final (book, account, loading) = context.select<LedgerController, (DebtBook, String, bool)>(_read);
    final title = texts.reportDueDates;
    if (loading) return ReportView(title: title, doc: null);
    final now = DateTime.now();
    final lots = book.dueLots(now);
    double sum(DueWhen when, bool theyOwe) =>
        lots.fold(0.0, (s, d) => d.when == when && d.person.theyOwe == theyOwe ? s + d.lot.remaining : s);
    final overdueGet = sum(DueWhen.overdue, true), overdueGive = sum(DueWhen.overdue, false);
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: account,
        period: texts.asOf(Fmt.dayShort(now)),
        totals: [
          ReportTotal(debtWords.willGet, Fmt.money(book.toGet), ReportTone.good),
          ReportTotal(debtWords.willGive, Fmt.money(book.toGive), ReportTone.bad),
          ReportTotal(debtWords.reportOverdueToGet, Fmt.money(overdueGet), overdueGet >= 0.005 ? ReportTone.bad : ReportTone.plain),
          ReportTotal(debtWords.reportOverdueToGive, Fmt.money(overdueGive), overdueGive >= 0.005 ? ReportTone.bad : ReportTone.plain),
        ],
        tables: [
          for (final when in DueWhen.values)
            ReportTable(
              title: when.label,
              columns: [
                ReportColumn(texts.person),
                ReportColumn(texts.due),
                ReportColumn(texts.dueWhen),
                ReportColumn(texts.amount, number: true),
              ],
              rows: [
                for (final d in lots)
                  if (d.when == when)
                    [
                      ReportCell(d.person.person.name),
                      ReportCell(Fmt.dayShort(d.lot.dueOn!)),
                      ReportCell(
                        dueIn(daysBetween(now, d.lot.dueOn!)),
                        when == DueWhen.overdue ? ReportTone.bad : ReportTone.muted,
                      ),
                      _owed(d.person.theyOwe ? d.lot.remaining : -d.lot.remaining),
                    ],
              ],
              total: [
                ReportCell(texts.total),
                ReportCell.blank,
                ReportCell.blank,
                ReportCell(
                  [
                    if (sum(when, true) >= 0.005) debtWords.reportGet(Fmt.money(sum(when, true))),
                    if (sum(when, false) >= 0.005) debtWords.reportGive(Fmt.money(sum(when, false))),
                  ].join(texts.comma),
                ),
              ],
              empty: switch (when) {
                DueWhen.overdue => debtWords.reportNothingOverdue,
                DueWhen.thisWeek => debtWords.reportNothingThisWeek,
                DueWhen.later => debtWords.reportNothingLater,
              },
            ),
        ],
      ),
    );
  }
}
