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
import '../../state/insight_words.dart';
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

  /// Left open, it may come back in another month.
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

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
                  if (!all && canEdit && monthly == 0)
                    TextButton.icon(
                      onPressed: () => editMonthlyLimit(context),
                      icon: const Icon(Icons.flag_outlined),
                      label: const Text('Set a monthly limit'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (leftOut != null) ...[ReportNotice(leftOut), const SizedBox(height: 16)],
              if (!all && monthly > 0) ...[
                LimitCard(MonthlyLimit(monthly, Analytics.spentThisMonth(entries)), canEdit: canEdit),
                const SizedBox(height: 12),
              ],
              if (entries.isEmpty)
                const EmptyState(
                  icon: Icons.insights_outlined,
                  title: 'No data yet',
                  message: 'Insights appear once a few entries are recorded.',
                )
              else
                _Insights(entries: entries, categories: data.categories, months: _months),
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

  const _Insights({required this.entries, required this.categories, required this.months});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final now = DateTime.now();
    List<Bucket> byMonth(List<Entry> some) => Analytics.lastMonths(some, months, (d) => Fmt.monthShort(d).split(' ').first, now: now);
    // The charts keep the transfers: a balance is only true with them.
    final buckets = byMonth(entries);
    final own = byMonth(Analytics.own(entries));
    final windowStart = buckets.first.start;
    final window = entries.where((e) => !e.occurredAt.isBefore(windowStart)).toList();
    final thisMonth = own.last;
    final avgOut = own.fold<double>(0, (s, b) => s + b.cashOut) / own.length;
    final avgIn = own.fold<double>(0, (s, b) => s + b.cashIn) / own.length;
    final dailySpend = thisMonth.cashOut / now.day;
    final byThisDay = Analytics.byThisDay(entries, now: now);
    final kept = keptWords(thisMonth);
    final everyMonth = Analytics.everyMonth(entries, now: now);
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
        note: spentNote(byThisDay),
        icon: byThisDay != null && byThisDay.now > byThisDay.before ? Icons.trending_up_rounded : Icons.trending_down_rounded,
      ),
      _Kpi(
        label: 'Daily average spend',
        value: Fmt.money(dailySpend.roundToDouble()),
        note: 'Over the ${now.day} days of ${Fmt.month(now)}',
        icon: Icons.today_outlined,
      ),
      _Kpi(
        label: 'Kept this month',
        value: kept.amount,
        note: kept.note,
        icon: Icons.savings_outlined,
      ),
      _Kpi(
        label: 'Monthly average',
        value: Fmt.money(avgOut.roundToDouble()),
        note: 'Out, against ${Fmt.money(avgIn.roundToDouble())} in',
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
        _InShort(entries: entries, categories: categories, month: thisMonth, byThisDay: byThisDay, now: now),
        LayoutBuilder(
          builder: (_, box) {
            final cols = box.maxWidth > 900 ? 4 : 2;
            return Column(
              spacing: 12,
              children: [
                for (var i = 0; i < kpis.length; i += cols)
                  // A note of two lines makes its whole row as high.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [for (final k in kpis.skip(i).take(cols)) Expanded(child: k)],
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        pair(inOut, balance),
        const SizedBox(height: 12),
        pair(where, days),
        const SizedBox(height: 12),
        everyMonth.isEmpty ? big : pair(big, _EveryMonth(everyMonth)),
      ],
    );
  }
}

/// This month in sentences. Not there when none of them has anything to say.
class _InShort extends StatelessWidget {
  final List<Entry> entries;
  final Map<String, CashCategory> categories;
  final Bucket month;
  final ({double now, double before})? byThisDay;
  final DateTime now;

  const _InShort({required this.entries, required this.categories, required this.month, required this.byThisDay, required this.now});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final most = Analytics.most(entries, categories: categories, now: now);
    final week = Analytics.week(entries, now: now);
    final days = Analytics.daysRecorded(entries, now: now);

    Widget line(IconData icon, String text, [double more = 0]) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 20, color: c.muted)),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  for (final (i, part) in unbroken(text).split(RegExp('</?b>')).indexed)
                    TextSpan(
                      text: part,
                      style: i.isEven ? null : TextStyle(color: more > 0 ? c.outText : c.inText, fontWeight: FontWeight.w600),
                    ),
                ],
              ),
              style: t.bodyLarge,
            ),
          ),
        ],
      ),
    );
    Widget compared(IconData icon, Compared s) => line(icon, s.text, s.more);

    final lines = [
      if (month.count > 0) line(Icons.account_balance_wallet_outlined, monthWords(month)),
      if (most != null) line(most.category == null ? Icons.north_east_rounded : categoryIcon(most.category!.icon), mostWords(most)),
      if (byThisDay != null) compared(Icons.compare_arrows_rounded, byThisDayWords(byThisDay!)),
      if (week != null) compared(Icons.date_range_outlined, weekWords(week)),
      if (days > 0) line(Icons.edit_calendar_outlined, daysWords(days)),
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text('This month in short', style: t.titleMedium), ...lines],
        ),
      ),
    );
  }
}

class _EveryMonth extends StatelessWidget {
  /// The latest entry of each.
  final List<Entry> entries;

  const _EveryMonth(this.entries);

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
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  EntryTypeIcon(isIn: e.isIn, size: 36),
                  const SizedBox(width: 12),
                  Expanded(child: Text(unbroken(everyMonthWords(e)), style: t.bodyLarge)),
                ],
              ),
            ),
          const SizedBox(height: 2),
          Text('To be reminded of one, keep it in a ${AccountType.bills.label} account.', style: t.bodySmall),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () async {
              // The new account is open before this goes on, and this card may be gone with the book it was about.
              final router = GoRouter.of(context);
              final to = bills ?? await addAccount(context);
              if (to != null) router.go(Routes.account(to.id));
            },
            child: Text(bills == null ? 'Add account' : 'Open ${bills.name}', overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  final String label;
  final String value;
  final String note;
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
          Text(unbroken(note), style: t.bodySmall, maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
