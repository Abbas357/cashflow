import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../state/analytics.dart';
import '../../state/in_words.dart';
import '../../state/ledger_controller.dart';
import '../accounts/new_account_page.dart';
import '../widgets/category_icons.dart';
import '../widgets/common.dart';
import 'charts.dart';
import 'limit_card.dart';
import 'report_data.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  bool _all = false;
  int _months = 6;

  @override
  Widget build(BuildContext context) {
    final (current, _, monthly, canEdit) = context.select<LedgerController, (String?, BookCurrency, double, bool)>(
      (l) => (l.current?.id, l.openCurrency, l.monthlyLimit, l.canEdit),
    );
    final all = _all || !cashBookOpen(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: AllDataBuilder(
        builder: (context, data) {
          final ledger = context.read<LedgerController>();
          final entries = all ? data.inOpenCurrency(ledger).entries : data.of(current);
          final leftOut = all ? ReportNotice.leftOut(ledger, data) : null;
          final limit = all ? null : MonthlyLimit.of(monthly, entries);
          return PageBody(
            maxWidth: 1100,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  ScopePicker(allAccounts: _all, onChanged: (v) => setState(() => _all = v)),
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 6, label: Text('6 months')),
                      ButtonSegment(value: 12, label: Text('12 months')),
                    ],
                    selected: {_months},
                    onSelectionChanged: (s) => setState(() => _months = s.first),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (leftOut != null) ...[ReportNotice(leftOut), const SizedBox(height: 16)],
              // Of one book, so not with all of them chosen.
              if (limit != null || !all && canEdit) ...[
                LimitCard(limit: limit, canEdit: canEdit),
                const SizedBox(height: 12),
              ],
              if (entries.isEmpty)
                const EmptyState(
                  icon: Icons.insights_outlined,
                  title: 'No data yet',
                  message: 'Insights appear once a few entries are recorded.',
                )
              else
                _Insights(entries: entries, categories: data.categories, months: _months, books: all ? data.byId : const {}),
            ],
          );
        },
      ),
    );
  }
}

class _Insights extends StatelessWidget {
  final List<Entry> entries;
  final Map<String, CashCategory> categories;
  final int months;

  /// Named where a line is of one of them; empty with one book chosen.
  final Map<String, Account> books;

  const _Insights({required this.entries, required this.categories, required this.months, required this.books});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final now = DateTime.now();
    String name(DateTime d) => Fmt.monthShort(d).split(' ').first;
    // The charts keep transfers: a balance is only true with them.
    final buckets = Analytics.lastMonths(entries, months, name);
    final windowStart = buckets.first.start;
    final window = entries.where((e) => !e.occurredAt.isBefore(windowStart)).toList();
    final own = Analytics.lastMonths(Analytics.withoutTransfers(entries), months, name);
    final thisMonth = own.last;
    final avgOut = own.fold<double>(0, (s, b) => s + b.cashOut) / own.length;
    final avgIn = own.fold<double>(0, (s, b) => s + b.cashIn) / own.length;
    final dailySpend = thisMonth.cashOut / now.day;
    final spentNote = InWords.spentNote(entries);
    final (kept, keptOf) = InWords.kept(thisMonth);
    final inShort = InWords.month(entries, categories: categories);
    final again = Analytics.comesBack(entries);
    final top = Analytics.topSpending(window, categories: categories);
    final weekdays = Analytics.byWeekday(window);
    final wdMax = weekdays.fold<double>(0, math.max);
    final biggest = (window.where((e) => !e.isIn && e.transferId == null).toList()
          ..sort((a, b) => b.amount.compareTo(a.amount)))
        .take(5)
        .toList();
    const names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

    final kpis = [
      _Kpi(
        label: 'Spent this month',
        value: Fmt.money(thisMonth.cashOut),
        note: spentNote,
        icon: spentNote.more ? Icons.trending_up_rounded : Icons.trending_down_rounded,
      ),
      _Kpi(
        label: 'Daily average spend',
        value: Fmt.money(dailySpend.roundToDouble()),
        note: Sentence('Over the ${now.day} days of ${Fmt.month(now)}'),
        icon: Icons.today_outlined,
      ),
      _Kpi(
        label: 'Kept this month',
        value: kept,
        note: Sentence(keptOf),
        icon: Icons.savings_outlined,
      ),
      _Kpi(
        label: 'Monthly average',
        value: Fmt.money(avgOut.roundToDouble()),
        note: Sentence('Out, against ${Fmt.money(avgIn.roundToDouble())} in'),
        icon: Icons.equalizer_rounded,
      ),
    ];

    final wide = context.isDesktop;
    final inOut = SectionCard(
      title: 'Cash in and out by month',
      child: InOutBarChart(buckets: buckets),
    );
    final balance = SectionCard(
      title: 'Balance at month end',
      child: BalanceLineChart(buckets: buckets, height: 240),
    );
    final where = SectionCard(
      title: 'Where the money went',
      trailing: Text(Analytics.anyFiled(window, categories) ? 'by category and note' : 'by note', style: t.bodySmall),
      child: top.isEmpty
          ? Text('No cash out in this window.', style: t.bodySmall)
          : Column(
              children: [
                for (final s in top)
                  RankBar(
                    icon: s.category == null ? null : categoryIcon(s.category!.icon),
                    label: '${s.name}  (${s.count}x)',
                    value: s.total,
                    max: top.first.total,
                    trailing: Fmt.money(s.total),
                    color: c.outChart,
                  ),
              ],
            ),
    );
    final days = SectionCard(
      title: 'Spending by weekday',
      child: Column(
        children: [
          for (var i = 0; i < 7; i++)
            RankBar(
              label: names[i],
              value: weekdays[i],
              max: wdMax,
              trailing: Fmt.money(weekdays[i]),
              color: weekdays[i] == wdMax && wdMax > 0 ? c.outChart : c.muted.withValues(alpha: 0.6),
            ),
        ],
      ),
    );
    final big = SectionCard(
      title: 'Largest expenses',
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: biggest.isEmpty
          ? Text('No cash out in this window.', style: t.bodySmall)
          : Column(
              children: [
                for (final e in biggest)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const EntryTypeIcon(isIn: false, size: 36),
                    title: Text(e.title, overflow: TextOverflow.ellipsis),
                    subtitle: Text(Fmt.day(e.occurredAt)),
                    trailing: AmountText(e.amount, isIn: false),
                  ),
              ],
            ),
    );

    final comesBack = again.isEmpty ? null : _ComesBack(again, books: books);

    Widget pair(Widget a, Widget b) => wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: a),
              const SizedBox(width: 12),
              Expanded(child: b),
            ],
          )
        : Column(children: [a, const SizedBox(height: 12), b]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (inShort.isNotEmpty) ...[
          SectionCard(
            title: 'This month in short',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, s) in inShort.indexed) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _Words(s, style: t.bodyLarge),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        LayoutBuilder(
          builder: (_, box) {
            final cols = box.maxWidth > 900 ? 4 : 2;
            return Column(
              children: [
                for (var i = 0; i < kpis.length; i += cols) ...[
                  if (i > 0) const SizedBox(height: 12),
                  // Side by side they are as high as the one with the longest note.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (j, k) in kpis.sublist(i, i + cols).indexed) ...[
                          if (j > 0) const SizedBox(width: 12),
                          Expanded(child: k),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        pair(inOut, balance),
        const SizedBox(height: 12),
        pair(where, days),
        const SizedBox(height: 12),
        comesBack == null ? big : pair(comesBack, big),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  final String label;
  final String value;
  final Sentence note;
  final IconData icon;

  const _Kpi({required this.label, required this.value, required this.note, required this.icon});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatTile(
            label: label,
            icon: icon,
            iconColor: Theme.of(context).colorScheme.primary,
            value: Text(value, style: t.headlineSmall),
          ),
          const SizedBox(height: 4),
          _Words(note, style: t.bodySmall, maxLines: 3),
        ],
      ),
    );
  }
}

class _Words extends StatelessWidget {
  final Sentence sentence;
  final TextStyle? style;
  final int? maxLines;

  const _Words(this.sentence, {this.style, this.maxLines});

  @override
  Widget build(BuildContext context) {
    final Sentence(:text, :mark, :more) = sentence;
    final at = mark == null ? -1 : text.lastIndexOf(mark);
    final c = context.cash;
    return Text.rich(
      at < 0
          ? TextSpan(text: text)
          : TextSpan(
              text: text.substring(0, at),
              children: [
                TextSpan(
                  text: mark,
                  style: TextStyle(color: more ? c.outText : c.inText, fontWeight: FontWeight.w600),
                ),
                TextSpan(text: text.substring(at + mark!.length)),
              ],
            ),
      style: style,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

/// It only shows them: nothing is added or reminded of from here.
class _ComesBack extends StatelessWidget {
  final List<Entry> entries;
  final Map<String, Account> books;

  const _ComesBack(this.entries, {required this.books});

  Future<void> _bills(BuildContext context, Account? bills) async {
    if (bills == null) {
      if (await addAccount(context) == null) return;
    } else {
      await context.read<LedgerController>().selectAccount(bills);
    }
    if (context.mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final bills = context.select<LedgerController, Account?>(
      (l) => l.accounts.where((a) => a.type == AccountType.bills && a.canEdit).firstOrNull,
    );
    return SectionCard(
      title: 'Comes back every month',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final e in entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: EntryTypeIcon(isIn: e.isIn, size: 36),
              title: Text(InWords.comesBack(e)),
              subtitle: switch (books[e.accountId]) {
                final book? => Text(book.name, overflow: TextOverflow.ellipsis),
                null => null,
              },
            ),
          const SizedBox(height: 8),
          Text('To be reminded of one, keep it in a ${AccountType.bills.label} account.', style: t.bodySmall),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _bills(context, bills),
            icon: Icon(bills == null ? Icons.add_rounded : Icons.notifications_outlined),
            label: Text(bills == null ? 'Add an account' : 'Open ${bills.name}', overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
