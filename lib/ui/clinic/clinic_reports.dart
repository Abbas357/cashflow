import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../l10n/clinic_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/clinic_controller.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../reports/type_report.dart';
import 'visit_pane.dart';

Widget clinicReport(String name) => _Provide(switch (name) {
  'clinic-doctors' => const _ByDoctor(),
  'clinic-services' => const _ByService(),
  'clinic-dues' => const _Dues(),
  _ => const _Daily(),
});

class _Provide extends StatelessWidget {
  final Widget child;

  const _Provide(this.child);

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => ClinicController(context.read<LedgerController>())..load(),
      child: child,
    );
  }
}

String _account(BuildContext context) => context.select<LedgerController, String>((l) => l.current?.name ?? '');

String _money(double v) => v.abs() < 0.005 ? '' : Fmt.money(v);

ReportTone _owedTone(double v) => v >= 0.005 ? ReportTone.bad : ReportTone.plain;

/// Each day of a month: patients, charged, discounts, collected and owed.
class _Daily extends StatefulWidget {
  const _Daily();

  @override
  State<_Daily> createState() => _DailyState();
}

class _DailyState extends State<_Daily> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClinicController>();
    final title = texts.reportDailySummary;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final days = book.daily(_period.bounds!.$1);
    double sum(double Function(ClinicDay) f) => days.fold(0.0, (s, d) => s + f(d));
    final patients = days.fold(0, (s, d) => s + d.patients);
    final charged = sum((d) => d.charged), off = sum((d) => d.discounts), collected = sum((d) => d.collected), owed = sum((d) => d.owed);
    return ReportView(
      title: title,
      period: ReportPeriodBar(period: _period, kinds: const [PeriodKind.monthly], onChanged: (p) => setState(() => _period = p)),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal(clinicWords.patients, '$patients'),
          ReportTotal(clinicWords.charged, Fmt.money(charged)),
          ReportTotal(texts.collected, Fmt.money(collected), ReportTone.good),
          ReportTotal(texts.stillOwed, Fmt.money(owed), _owedTone(owed)),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(clinicWords.reportByDay),
              ReportColumn(clinicWords.patients, number: true),
              ReportColumn(clinicWords.charged, number: true),
              ReportColumn(clinicWords.reportDiscounts, number: true),
              ReportColumn(texts.collected, number: true),
              ReportColumn(clinicWords.owed, number: true),
            ],
            rows: [
              for (final d in days.reversed)
                [
                  ReportCell(Fmt.dayShort(d.day)),
                  ReportCell(d.patients == 0 ? '' : '${d.patients}'),
                  ReportCell(_money(d.charged)),
                  ReportCell(_money(d.discounts)),
                  ReportCell(_money(d.collected), ReportTone.good),
                  ReportCell(_money(d.owed), _owedTone(d.owed)),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell('$patients'),
              ReportCell(Fmt.money(charged)),
              ReportCell(_money(off)),
              ReportCell(Fmt.money(collected), ReportTone.good),
              ReportCell(Fmt.money(owed), _owedTone(owed)),
            ],
            empty: clinicWords.reportVisitsNone(_period.label),
          ),
        ],
      ),
    );
  }
}

/// Each doctor: patients, charged, share, paid to them and still owed to them.
class _ByDoctor extends StatefulWidget {
  const _ByDoctor();

  @override
  State<_ByDoctor> createState() => _ByDoctorState();
}

class _ByDoctorState extends State<_ByDoctor> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClinicController>();
    final title = texts.reportByDoctor;
    if (c.loading) return ReportView(title: title, doc: null);
    final (from, to) = _period.bounds!;
    final rows = [
      for (final s in c.book.shares(from, to))
        if (s.patients > 0 || s.paidInPeriod >= 0.005 || s.owed.abs() >= 0.005 || s.doctor.active) s,
    ];
    double sum(double Function(DoctorShare) f) => rows.fold(0.0, (s, r) => s + f(r));
    final patients = rows.fold(0, (s, r) => s + r.patients);
    final charged = sum((r) => r.charged), share = sum((r) => r.share), paid = sum((r) => r.paidInPeriod), owed = sum((r) => r.owed);
    return ReportView(
      title: title,
      period: ReportPeriodBar(
        period: _period,
        kinds: const [PeriodKind.monthly, PeriodKind.yearly],
        onChanged: (p) => setState(() => _period = p),
      ),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal(clinicWords.patients, '$patients'),
          ReportTotal(clinicWords.charged, Fmt.money(charged)),
          ReportTotal(clinicWords.reportDoctorsShare, Fmt.money(share)),
          ReportTotal(clinicWords.reportDoctorsOwed, Fmt.money(owed), _owedTone(owed)),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(clinicWords.doctor),
              ReportColumn(clinicWords.reportShareRule),
              ReportColumn(clinicWords.patients, number: true),
              ReportColumn(clinicWords.charged, number: true),
              ReportColumn(clinicWords.reportShare, number: true),
              ReportColumn(clinicWords.reportPaid, number: true),
              ReportColumn(clinicWords.reportOwedNow, number: true),
            ],
            rows: [
              for (final r in rows)
                [
                  ReportCell(r.doctor.active ? r.doctor.name : clinicWords.doctorLeft(r.doctor.name)),
                  ReportCell(shareText(r.doctor.rule)),
                  ReportCell(r.patients == 0 ? '' : '${r.patients}'),
                  ReportCell(_money(r.charged)),
                  ReportCell(_money(r.share)),
                  ReportCell(_money(r.paidInPeriod), ReportTone.good),
                  ReportCell(_money(r.owed), _owedTone(r.owed)),
                ],
            ],
            total: [
              ReportCell(texts.total),
              ReportCell.blank,
              ReportCell('$patients'),
              ReportCell(Fmt.money(charged)),
              ReportCell(Fmt.money(share)),
              ReportCell(Fmt.money(paid), ReportTone.good),
              ReportCell(Fmt.money(owed), _owedTone(owed)),
            ],
            empty: clinicWords.reportDoctorsNone,
          ),
        ],
      ),
    );
  }
}

/// Each service: how many times it was given and its fees.
class _ByService extends StatefulWidget {
  const _ByService();

  @override
  State<_ByService> createState() => _ByServiceState();
}

class _ByServiceState extends State<_ByService> {
  late Period _period = context.read<SettingsController>().period(PeriodKind.monthly);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClinicController>();
    final title = texts.reportByService;
    if (c.loading) return ReportView(title: title, doc: null);
    final (from, to) = _period.bounds!;
    final use = c.book.serviceUse(from, to);
    final times = use.fold(0, (s, u) => s + u.times);
    final amount = use.fold(0.0, (s, u) => s + u.amount);
    final top = [...use]..sort((a, b) => b.times.compareTo(a.times));
    return ReportView(
      title: title,
      period: ReportPeriodBar(
        period: _period,
        kinds: const [PeriodKind.monthly, PeriodKind.yearly],
        onChanged: (p) => setState(() => _period = p),
      ),
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: _period.label,
        totals: [
          ReportTotal(clinicWords.reportGiven, '$times'),
          ReportTotal(clinicWords.fees, Fmt.money(amount)),
          ReportTotal(clinicWords.reportMost, top.isEmpty ? clinicWords.reportMostNone : top.first.name),
        ],
        tables: [
          ReportTable(
            columns: [ReportColumn(clinicWords.service), ReportColumn(clinicWords.reportTimes, number: true), ReportColumn(texts.amount, number: true)],
            rows: [
              for (final u in use) [ReportCell(u.name), ReportCell('${u.times}'), ReportCell(Fmt.money(u.amount))],
            ],
            total: [ReportCell(texts.total), ReportCell('$times'), ReportCell(Fmt.money(amount))],
            empty: clinicWords.reportGivenNone(_period.label),
          ),
        ],
      ),
    );
  }
}

/// Patients who owe, how much and since when.
class _Dues extends StatelessWidget {
  const _Dues();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClinicController>();
    final title = texts.reportPatientDues;
    if (c.loading) return ReportView(title: title, doc: null);
    final book = c.book;
    final dues = book.dues;
    final owed = dues.fold(0.0, (s, d) => s + d.owed);
    final visits = dues.fold(0, (s, d) => s + d.visits.length);
    final month = dayAfter(book.today, -30);
    final old = dues.where((d) => d.since.isBefore(month)).fold(0.0, (s, d) => s + d.owed);
    return ReportView(
      title: title,
      doc: ReportDoc(
        title: title,
        account: _account(context),
        period: texts.asOf(Fmt.dayShort(book.today)),
        totals: [
          ReportTotal(clinicWords.owed, Fmt.money(owed), _owedTone(owed)),
          ReportTotal(clinicWords.reportOwing, '${dues.length}'),
          ReportTotal(clinicWords.reportOldOwed, Fmt.money(old), _owedTone(old)),
        ],
        tables: [
          ReportTable(
            columns: [
              ReportColumn(clinicWords.patient),
              ReportColumn(texts.phone),
              ReportColumn(clinicWords.reportVisits, number: true),
              ReportColumn(clinicWords.reportSince),
              ReportColumn(clinicWords.owed, number: true),
            ],
            rows: [
              for (final d in dues)
                [
                  ReportCell(d.person.name),
                  ReportCell(d.person.phone),
                  ReportCell('${d.visits.length}'),
                  ReportCell(Fmt.dayShort(d.since)),
                  ReportCell(Fmt.money(d.owed), ReportTone.bad),
                ],
            ],
            total: dues.isEmpty
                ? null
                : [ReportCell(texts.total), ReportCell.blank, ReportCell('$visits'), ReportCell.blank, ReportCell(Fmt.money(owed), ReportTone.bad)],
            empty: clinicWords.nobodyOwes,
            onTap: (r) => openVisitPage(context, dues[r].visits.first.id),
          ),
        ],
      ),
    );
  }
}
