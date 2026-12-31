import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../state/ledger_controller.dart';
import '../../state/period.dart';
import '../../state/settings_controller.dart';
import '../entry/entry_details.dart';
import '../widgets/common.dart';
import '../widgets/entry_tile.dart';
import 'report_data.dart';

class AllTransactionsPage extends StatefulWidget {
  const AllTransactionsPage({super.key});

  @override
  State<AllTransactionsPage> createState() => _AllTransactionsPageState();
}

class _AllTransactionsPageState extends State<AllTransactionsPage> {
  PeriodKind _kind = PeriodKind.monthly;
  DateTime _anchor = DateTime.now();
  String _query = '';
  EntryType? _type;

  Period get _period => context.read<SettingsController>().period(_kind, anchor: _anchor);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    context.select<LedgerController, BookCurrency>((l) => l.openCurrency);
    return Scaffold(
      appBar: AppBar(title: Text(texts.transactionsAll)),
      body: AllDataBuilder(
        builder: (context, data) {
          final byId = data.byId;
          final q = _query.trim().toLowerCase();
          final list = data.entries.reversed.where((e) {
            if (!_period.contains(e.occurredAt)) return false;
            if (_type != null && e.type != _type) return false;
            if (q.isEmpty) return true;
            return e.note.toLowerCase().contains(q) ||
                (byId[e.accountId]?.name.toLowerCase().contains(q) ?? false);
          }).toList();
          final ledger = context.read<LedgerController>();
          final leftOut = ReportNotice.leftOut(ledger, data);
          final summed = leftOut == null ? null : data.inOpenCurrency(ledger).byId;
          final tot = Totals.of(summed == null ? list : list.where((e) => summed.containsKey(e.accountId)));

          return Column(
            children: [
              MaxWidth(
                maxWidth: 900,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Column(
                    children: [
                      const AllCashBooksNotice(),
                      TextField(
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search_rounded),
                          hintText: texts.transactionsSearchHint,
                          isDense: true,
                        ),
                        onChanged: (v) => setState(() => _query = v),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final k in [
                              PeriodKind.all,
                              PeriodKind.daily,
                              PeriodKind.weekly,
                              PeriodKind.monthly,
                              PeriodKind.yearly,
                            ])
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(k.label),
                                  selected: _kind == k,
                                  onSelected: (_) => setState(() {
                                    _kind = k;
                                    _anchor = DateTime.now();
                                  }),
                                ),
                              ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: Text(texts.inOnly),
                              selected: _type == EntryType.cashIn,
                              onSelected: (v) => setState(() => _type = v ? EntryType.cashIn : null),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: Text(texts.outOnly),
                              selected: _type == EntryType.cashOut,
                              onSelected: (v) => setState(() => _type = v ? EntryType.cashOut : null),
                            ),
                          ],
                        ),
                      ),
                      if (_period.canStep)
                        Row(
                          children: [
                            IconButton(
                              tooltip: texts.previous,
                              icon: const Icon(Icons.chevron_left_rounded),
                              onPressed: () => setState(() => _anchor = _period.step(-1).anchor),
                            ),
                            Expanded(
                              child: Text(_period.label, style: t.titleSmall, textAlign: TextAlign.center),
                            ),
                            IconButton(
                              tooltip: texts.next,
                              icon: const Icon(Icons.chevron_right_rounded),
                              onPressed: () => setState(() => _anchor = _period.step(1).anchor),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: texts.transactionsNone,
                        message: texts.transactionsNoneText,
                      )
                    : ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: context.isPhone ? 12 : 24, vertical: 4),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 6),
                        itemBuilder: (_, i) {
                          final e = list[i];
                          return MaxWidth(
                            maxWidth: 900,
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: EntryTile(
                                entry: e,
                                showDate: true,
                                accountName: byId[e.accountId]?.name,
                                onTap: () => showEntryDetails(context, e, readOnly: true, category: data.categories[e.id]),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  border: Border(top: BorderSide(color: context.cash.hairline)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: MaxWidth(
                      maxWidth: 900,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (leftOut != null) ...[Text(leftOut, style: t.bodySmall), const SizedBox(height: 8)],
                          Row(
                            children: [
                              Expanded(
                                child: StatTile(label: texts.sumIn, value: AmountText(tot.cashIn, isIn: true)),
                              ),
                              Expanded(
                                child: StatTile(label: texts.sumOut, value: AmountText(tot.cashOut, isIn: false)),
                              ),
                              Expanded(
                                child: StatTile(label: texts.net, value: BalanceText(tot.balance)),
                              ),
                              Text(texts.entriesTotal(tot.count, Fmt.number(tot.count)), style: t.bodySmall),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
