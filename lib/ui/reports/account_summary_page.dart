import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../state/ledger_controller.dart';
import '../widgets/common.dart';
import 'report_data.dart';

class AccountSummaryPage extends StatelessWidget {
  const AccountSummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ledger = context.read<LedgerController>();
    return Scaffold(
      appBar: AppBar(title: Text(texts.accountSummary)),
      body: AllDataBuilder(
        builder: (context, data) {
          final t = Theme.of(context).textTheme;
          final c = context.cash;
          final books = ledger.byCurrency(data.accounts);
          final several = books.length > 1;
          final cols = context.isDesktop ? 2 : 1;

          return PageBody(
            maxWidth: 980,
            children: [
              const AllCashBooksNotice(),
              Card(
                color: AppTheme.brandColor,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        texts.summaryBalance(data.accounts.length),
                        style: t.labelMedium?.copyWith(color: Colors.white70),
                      ),
                      // One for each currency: they are never added together.
                      for (final (i, (currency, accounts)) in books.indexed)
                        _NetBalance(
                          Totals.of([for (final a in accounts) ...data.of(a.id)]),
                          currency: currency,
                          note: several ? texts.currencyAccounts(currency.code, accounts.length) : null,
                          first: i == 0,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, box) {
                  final w = (box.maxWidth - (cols - 1) * 12) / cols;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final a in data.accounts)
                        SizedBox(
                          width: w,
                          child: Builder(
                            builder: (context) {
                              final list = data.of(a.id);
                              final currency = ledger.settings.currencyOf(a);
                              final tot = Totals.of(list);
                              final last = list.isEmpty ? null : list.last.occurredAt;
                              final outShare = tot.cashIn + tot.cashOut == 0
                                  ? 0.0
                                  : tot.cashOut / (tot.cashIn + tot.cashOut);
                              return Card(
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () {
                                    ledger.selectAccount(a);
                                    context.go(Routes.home);
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(child: Text(a.name, style: t.titleMedium)),
                                            if (a.isShared)
                                              Icon(Icons.group_outlined, size: 18, color: c.muted),
                                          ],
                                        ),
                                        Text(
                                          [
                                            last == null
                                                ? texts.noEntriesYet
                                                : texts.summaryEntries(tot.count, Fmt.dayShort(last)),
                                            if (several) currency.code,
                                          ].join('  ·  '),
                                          style: t.bodySmall,
                                        ),
                                        const SizedBox(height: 14),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: StatTile(
                                                label: texts.sumIn,
                                                value: AmountText(tot.cashIn, isIn: true, symbol: currency.symbol),
                                              ),
                                            ),
                                            Expanded(
                                              child: StatTile(
                                                label: texts.sumOut,
                                                value: AmountText(tot.cashOut, isIn: false, symbol: currency.symbol),
                                              ),
                                            ),
                                            Expanded(
                                              child: StatTile(
                                                label: texts.balance,
                                                value: BalanceText(tot.balance, symbol: currency.symbol),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 14),
                                        Tooltip(
                                          message:
                                              texts.summaryShare((outShare * 100).toStringAsFixed(0)),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(4),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  flex: ((1 - outShare) * 1000).round().clamp(1, 1000),
                                                  child: Container(height: 8, color: c.inChart),
                                                ),
                                                const SizedBox(width: 2),
                                                Expanded(
                                                  flex: (outShare * 1000).round().clamp(1, 1000),
                                                  child: Container(height: 8, color: c.outChart),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NetBalance extends StatelessWidget {
  final Totals total;
  final BookCurrency currency;

  /// Which books it adds up, when it is not all of them.
  final String? note;
  final bool first;

  const _NetBalance(this.total, {required this.currency, required this.note, required this.first});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final white = t.bodyMedium?.copyWith(color: Colors.white);
    final pale = t.bodyMedium?.copyWith(color: Colors.white70);
    return Padding(
      padding: EdgeInsets.only(top: first ? 6 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (note != null) Text(note!, style: pale),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              Fmt.money(total.balance, symbol: currency.symbol),
              style: t.displaySmall?.copyWith(color: Colors.white),
            ),
          ),
          SizedBox(height: note == null ? 12 : 4),
          Wrap(
            spacing: 20,
            runSpacing: 6,
            children: [
              Text(texts.entriesIn(Fmt.money(total.cashIn, symbol: currency.symbol)), style: white),
              Text(texts.entriesOut(Fmt.money(total.cashOut, symbol: currency.symbol)), style: white),
              Text(texts.entriesTotal(total.count, '${total.count}'), style: pale),
            ],
          ),
        ],
      ),
    );
  }
}
