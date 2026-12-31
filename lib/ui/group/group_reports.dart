import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../l10n/group_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/group_controller.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../reports/type_report.dart';

Widget groupReport(String name) => _Provide(name == 'group-spending' ? const _Spending() : const _Balances());

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => GroupController(context.read<LedgerController>())..load(),
      child: child,
    );
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

String _money(int cents) => Fmt.money(fromCents(cents));

String _balance(PersonBalance b) => b.cents > 0
    ? groupWords.getsBackAmount(Fmt.money(b.amount))
    : (b.cents < 0 ? groupWords.owesAmount(Fmt.money(-b.amount)) : groupWords.settledUp);

class _Balances extends StatelessWidget {
  const _Balances();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GroupController>();
    final title = texts.reportBalances;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final me = book.me;
    final toMake = book.suggestions.length;
    String name(String id) => book.person(id)?.label ?? texts.someone;
    final rows = [
      for (final p in book.people)
        if (book.balanceOf(p.id) case final b when b.paid != 0 || b.share != 0 || !b.settled || !p.left) b,
    ];
    int sum(int Function(PersonBalance) f) => rows.fold(0, (s, b) => s + f(b));
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(DateTime.now())),
        totals: [
          ReportTotal(groupWords.totalSpent, _money(book.spent)),
          me == null
              ? ReportTotal(texts.people, '${book.members.length}')
              : ReportTotal(groupWords.yourShare, _money(book.balanceOf(me.id).share), ReportTone.bad),
          ReportTotal(
            groupWords.toSettle,
            toMake == 0 ? groupWords.allEven : groupWords.payments(toMake),
            toMake == 0 ? ReportTone.good : ReportTone.plain,
          ),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(texts.person),
              ReportColumn(texts.paid, number: true),
              ReportColumn(groupWords.share, number: true),
              ReportColumn(texts.settled, number: true),
              ReportColumn(texts.balance, number: true),
            ],
            rows: [
              for (final b in rows)
                [
                  ReportCell(b.who.label, b.who.left ? ReportTone.muted : ReportTone.plain),
                  ReportCell(_money(b.paid)),
                  ReportCell(_money(b.share)),
                  ReportCell(switch (b.sent - b.received) {
                    0 => '',
                    > 0 && final v => groupWords.reportSent(_money(v)),
                    final v => groupWords.reportGot(_money(-v)),
                  }),
                  ReportCell(
                    _balance(b),
                    b.cents > 0 ? ReportTone.good : (b.cents < 0 ? ReportTone.bad : ReportTone.muted),
                  ),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell(_money(sum((b) => b.paid))),
              ReportCell(_money(sum((b) => b.share))),
              ReportCell.blank,
              ReportCell.blank,
            ],
            empty: groupWords.reportNobody,
          ),
          ReportTable(
            title: groupWords.reportToSettle,
            columns: [ReportColumn(groupWords.reportPays), ReportColumn(groupWords.reportPaysTo), ReportColumn(texts.amount, number: true)],
            rows: [
              for (final s in book.suggestions)
                [ReportCell(name(s.from)), ReportCell(name(s.to)), ReportCell(_money(s.cents))],
            ],
            empty: groupWords.everyoneSettledStop,
          ),
        ],
      ),
    );
  }
}

class _Spending extends StatefulWidget {
  const _Spending();

  @override
  State<_Spending> createState() => _SpendingState();
}

class _SpendingState extends State<_Spending> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.all);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<GroupController>();
    final title = texts.reportSpending;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final b = _period.bounds;
    final s = book.spending(from: b?.$1, to: b?.$2);
    final people = [
      for (final p in book.people)
        if ((s.paid[p.id] ?? 0) != 0 || (s.share[p.id] ?? 0) != 0) p,
    ]..sort((a, b) => (s.share[b.id] ?? 0).compareTo(s.share[a.id] ?? 0));
    String part(int cents) => s.spent == 0 ? '' : '${(cents * 100 / s.spent).round()}%';
    return ReportView(
      title: title,
      period: ReportPeriodBar(
        period: _period,
        kinds: const [PeriodKind.all, PeriodKind.monthly, PeriodKind.yearly],
        onChanged: (p) => setState(() => _period = p),
      ),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal(groupWords.reportSpent, _money(s.spent)),
          ReportTotal(groupWords.reportExpenses, '${s.count}'),
          ReportTotal(texts.people, '${people.length}'),
        ],
        tables: [
          ReportTable(
            title: texts.byPerson,
            columns: [
              ReportColumn(texts.person),
              ReportColumn(texts.paid, number: true),
              ReportColumn(groupWords.reportOfTotal, number: true),
              ReportColumn(groupWords.share, number: true),
            ],
            rows: [
              for (final p in people)
                [
                  ReportCell(p.label),
                  ReportCell(_money(s.paid[p.id] ?? 0)),
                  ReportCell(part(s.share[p.id] ?? 0)),
                  ReportCell(_money(s.share[p.id] ?? 0)),
                ],
            ],
            total: [ReportCell(texts.total), ReportCell(_money(s.spent)), ReportCell.blank, ReportCell(_money(s.spent))],
            empty: groupWords.reportNoExpenses,
          ),
          ReportTable(
            title: groupWords.reportByTitle,
            columns: [
              ReportColumn(groupWords.reportTitle),
              ReportColumn(groupWords.reportTimes, number: true),
              ReportColumn(groupWords.reportOfTotal, number: true),
              ReportColumn(texts.amount, number: true),
            ],
            rows: [
              for (final t in s.titles)
                [ReportCell(t.what), ReportCell('${t.count}'), ReportCell(part(t.cents)), ReportCell(_money(t.cents))],
            ],
            total: [ReportCell(texts.total), ReportCell('${s.count}'), ReportCell.blank, ReportCell(_money(s.spent))],
            empty: groupWords.reportNoExpenses,
          ),
        ],
      ),
    );
  }
}
