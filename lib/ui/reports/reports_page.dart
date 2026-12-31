import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/shared_texts.dart';
import '../../services/report.dart';
import '../../state/ledger_controller.dart';
import '../../state/period.dart';
import '../../state/settings_controller.dart';
import '../widgets/common.dart';
import 'pdf_door.dart';
import 'report_actions.dart';
import 'report_data.dart';

enum _Range { thisMonth, lastMonth, thisYear, all, custom }

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  _Range _range = _Range.thisMonth;
  DateTimeRange? _custom;
  Set<String>? _selected;
  bool _busy = false;

  Period get _period {
    final now = DateTime.now();
    final s = context.read<SettingsController>();
    return switch (_range) {
      _Range.thisMonth => s.period(PeriodKind.monthly),
      _Range.lastMonth => s.period(PeriodKind.monthly, anchor: DateTime(now.year, now.month - 1)),
      _Range.thisYear => s.period(PeriodKind.yearly),
      _Range.all => s.period(PeriodKind.all),
      _Range.custom => s.period(
        PeriodKind.custom,
        range: _custom ?? DateTimeRange(start: DateTime(now.year, now.month), end: now),
      ),
    };
  }

  List<ReportSection> _sections(AllData data) {
    final settings = context.read<SettingsController>();
    final p = _period;
    final b = p.bounds;
    return [
      for (final a in data.accounts)
        if (_selected!.contains(a.id))
          ReportSection(
            a.name,
            data.of(a.id).where((e) => p.contains(e.occurredAt)).toList(),
            opening: b == null
                ? 0
                : data.of(a.id).where((e) => e.occurredAt.isBefore(b.$1)).fold(0.0, (s, e) => s + e.signed),
            currency: settings.currencyOf(a),
            categories: data.categories,
          ),
    ];
  }

  Future<void> _pickCustom() async {
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
      initialDateRange: _custom,
    );
    if (r != null) {
      setState(() {
        _custom = r;
        _range = _Range.custom;
      });
    }
  }

  Future<void> _run(AllData data, String what) async {
    final sections = _sections(data);
    if (sections.isEmpty) {
      toast(context, texts.reportChooseAccount);
      return;
    }
    setState(() => _busy = true);
    try {
      if (what == 'csv') {
        await ReportActions.saveCsv(context, reportCsv(sections), 'cash_flow_${_period.label}');
        return;
      }
      final profile = await ReportActions.profileOf(context);
      if (!mounted) return;
      final make = Pdf.report(
        title: sections.length == 1 ? sections.first.accountName : texts.reportAllAccounts,
        periodLabel: _period.label,
        profile: profile,
        sections: sections,
        includeSummary: true,
      );
      if (what == 'print') {
        await Pdf.print(context, texts.reportFileTitle, make);
      } else {
        await Pdf.preview(context, texts.report, make);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(texts.reportsTitle)),
      body: AllDataBuilder(
        builder: (context, data) {
          _selected ??= data.accounts.map((a) => a.id).toSet();
          final ledger = context.read<LedgerController>();
          final several = ledger.byCurrency(data.accounts).length > 1;
          final labels = {
            _Range.thisMonth: texts.thisMonth,
            _Range.lastMonth: texts.lastMonth,
            _Range.thisYear: texts.thisYear,
            _Range.all: texts.allTime,
            _Range.custom: texts.rangeCustom,
          };
          return PageBody(
            children: [
              const AllCashBooksNotice(),
              SectionCard(
                title: texts.dates,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final r in _Range.values)
                          ChoiceChip(
                            label: Text(labels[r]!),
                            selected: _range == r,
                            onSelected: (_) => r == _Range.custom ? _pickCustom() : setState(() => _range = r),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(_period.label, style: t.bodySmall),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: texts.accounts,
                padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                trailing: TextButton(
                  onPressed: () => setState(() {
                    _selected = _selected!.length == data.accounts.length
                        ? <String>{}
                        : data.accounts.map((a) => a.id).toSet();
                  }),
                  child: Text(_selected!.length == data.accounts.length ? texts.clear : texts.selectAll),
                ),
                child: Column(
                  children: [
                    for (final a in data.accounts)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _selected!.contains(a.id),
                        title: Text(a.name),
                        secondary: several ? Text(ledger.settings.currencyOf(a).code, style: t.bodySmall) : null,
                        onChanged: (v) => setState(() {
                          if (v == true) {
                            _selected!.add(a.id);
                          } else {
                            _selected!.remove(a.id);
                          }
                        }),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                texts.reportsText,
                style: t.bodySmall,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton.icon(
                    onPressed: _busy ? null : () => _run(data, 'preview'),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: Text(texts.previewPdf),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : () => _run(data, 'print'),
                    icon: const Icon(Icons.print_outlined),
                    label: Text(texts.print),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : () => _run(data, 'csv'),
                    icon: const Icon(Icons.table_view_outlined),
                    label: Text(texts.exportCsv),
                  ),
                ],
              ),
              if (_busy) ...[
                const SizedBox(height: 16),
                LinearProgressIndicator(color: AppTheme.brandColor),
              ],
            ],
          );
        },
      ),
    );
  }
}
