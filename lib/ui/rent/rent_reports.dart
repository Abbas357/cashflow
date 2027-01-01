import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../l10n/rent_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/ledger_controller.dart';
import '../../state/rent_controller.dart';
import '../dues/collection_report.dart';
import '../reports/type_report.dart';

Widget rentReport(String name) => _Provide(switch (name) {
  'rent-arrears' => const _Arrears(),
  'rent-units' => const _Units(),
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
      create: (_) => RentController(context.read<LedgerController>())..load(),
      child: child,
    );
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

class _Collection extends StatelessWidget {
  const _Collection();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<RentController>();
    if (c.loading) return ReportView(title: texts.reportCollection, doc: null);
    final book = c.book;
    final starts = [for (final t in book.tenancies) t.plan.firstMonth]..sort();
    return CollectionReport(
      account: _account(context),
      first: starts.firstOrNull,
      arrears: book.arrears,
      of: (m) {
        final v = book.monthTotals(m);
        return (expected: v.expected, collected: v.collected, outstanding: v.outstanding);
      },
    );
  }
}

class _Arrears extends StatelessWidget {
  const _Arrears();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<RentController>();
    final title = texts.reportArrears;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final owing = [for (final t in book.payers) if (t.owing) t];
    final owed = owing.fold(0.0, (s, t) => s + t.dues.owed);
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(book.today)),
        totals: [
          ReportTotal(rentWords.reportOwedInAll, Fmt.money(owed), owed >= 0.005 ? ReportTone.bad : ReportTone.plain),
          ReportTotal(rentWords.reportFromBefore, Fmt.money(book.arrears), book.arrears >= 0.005 ? ReportTone.bad : ReportTone.plain),
          ReportTotal(rentWords.reportTenantsOwing, '${owing.length}'),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(rentWords.tenant),
              ReportColumn(rentWords.unit),
              ReportColumn(rentWords.reportFor),
              ReportColumn(texts.due),
              ReportColumn(texts.late),
              ReportColumn(rentWords.reportOwed, number: true),
            ],
            rows: [
              for (final t in owing)
                [
                  ReportCell(t.name, t.left ? ReportTone.muted : ReportTone.plain),
                  ReportCell([book.unitOf(t.id)?.unit.name ?? '', if (t.left) rentWords.reportLeft].where((s) => s.isNotEmpty).join(texts.comma)),
                  ReportCell(monthsText([for (final m in t.dues.unpaid) m.month])),
                  ReportCell(t.dues.unpaid.isEmpty ? '' : Fmt.dayShort(t.dues.unpaid.first.dueOn)),
                  ReportCell(t.dues.lateDays > 0 ? dueIn(-t.dues.lateDays) : rentWords.reportNotLate, t.dues.lateDays > 0 ? ReportTone.bad : ReportTone.muted),
                  ReportCell(Fmt.money(t.dues.owed), ReportTone.bad),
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
            empty: rentWords.reportNobodyOwes,
          ),
        ],
      ),
    );
  }
}

class _Units extends StatelessWidget {
  const _Units();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<RentController>();
    final title = texts.reportUnits;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final let = [for (final u in book.units) if (!u.empty) u];
    final rent = let.fold(0.0, (s, u) => s + u.tenant!.rentNow);
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(book.today)),
        totals: [
          ReportTotal(texts.reportUnits, '${book.units.length}'),
          ReportTotal(rentWords.reportLet, '${let.length}', ReportTone.good),
          ReportTotal(rentWords.empty, '${book.units.length - let.length}', book.units.length > let.length ? ReportTone.warn : ReportTone.plain),
          ReportTotal(rentWords.reportRent, Fmt.money(rent)),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(rentWords.unit),
              ReportColumn(rentWords.tenant),
              ReportColumn(rentWords.reportSince),
              ReportColumn(rentWords.reportStatus),
              ReportColumn(rentWords.rent, number: true),
            ],
            rows: [
              for (final u in book.units)
                if (u.tenant case final t?)
                  [
                    ReportCell(u.unit.name),
                    ReportCell(t.name),
                    ReportCell(Fmt.dayShort(t.tenancy.startOn)),
                    ReportCell(
                      t.leaving ? rentWords.leavingOn(Fmt.dayShort(t.tenancy.endOn!)) : t.dues.statusLabel,
                      t.dues.lateDays > 0 ? ReportTone.bad : (t.leaving ? ReportTone.warn : ReportTone.plain),
                    ),
                    ReportCell(Fmt.money(t.rentNow)),
                  ]
                else
                  [
                    ReportCell(u.unit.name),
                    ReportCell(rentWords.empty, ReportTone.warn),
                    ReportCell.blank,
                    ReportCell.blank,
                    ReportCell.blank,
                  ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell(rentWords.reportLetCount(let.length)),
              ReportCell.blank,
              ReportCell.blank,
              ReportCell(Fmt.money(rent)),
            ],
            empty: rentWords.reportNoUnits,
          ),
        ],
      ),
    );
  }
}
