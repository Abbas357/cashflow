import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/shared_texts.dart';
import '../../../state/analytics.dart';
import '../../../state/ledger_controller.dart';
import '../../accounts/sharing_page.dart';
import '../../parts.dart';
import '../../reports/charts.dart' show RankBar;
import '../../widgets/category_icons.dart';
import '../../widgets/common.dart';
import '../../widgets/part.dart';

class SummaryPanel extends StatelessWidget {
  const SummaryPanel({super.key});

  @override
  Widget build(BuildContext context) {
    // The money format is part of what is watched: a new currency has to redraw the amounts.
    final (acc, entries, filed, _, _, _, _) = context.select(
      (LedgerController l) => (l.current, l.allEntries, l.filed, Fmt.currency, Fmt.grouping, Fmt.decimals, Fmt.symbolAfter),
    );
    if (acc == null) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final hidden = amountsHidden(context);
    final all = Totals.of(entries);
    final now = DateTime.now();
    final month = Totals.of(
      entries.where(
        (e) => e.occurredAt.year == now.year && e.occurredAt.month == now.month,
      ),
    );
    final months = Analytics.lastMonths(
      entries,
      6,
      Fmt.monthNameShort,
    );
    final top = Analytics.topSpending(
      entries
          .where(
            (e) =>
                e.occurredAt.year == now.year &&
                e.occurredAt.month == now.month,
          )
          .toList(),
      categories: filed,
      limit: 4,
    );

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListView(
        padding: const EdgeInsets.all(20).clearOfSystemBars(context),
        children: [
          Text(texts.overview, style: t.titleLarge),
          const SizedBox(height: 16),
          Card(
            color: AppTheme.brandColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texts.overviewBalance(acc.name),
                    style: t.labelMedium?.copyWith(color: Colors.white70),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      veiled(context, Fmt.money(all.balance)),
                      style: t.displaySmall?.copyWith(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    texts.overviewEntries(all.count),
                    style: t.bodySmall?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SectionCard(
                  child: StatTile(
                    label: texts.overviewIn,
                    icon: Icons.south_west_rounded,
                    iconColor: c.inText,
                    value: AmountText(
                      month.cashIn,
                      isIn: true,
                      style: t.titleLarge,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SectionCard(
                  child: StatTile(
                    label: texts.overviewOut,
                    icon: Icons.north_east_rounded,
                    iconColor: c.outText,
                    value: AmountText(
                      month.cashOut,
                      isIn: false,
                      style: t.titleLarge,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: texts.overviewMonths,
            trailing: TextButton(
              onPressed: () => context.go(Routes.insights),
              child: Text(texts.insights),
            ),
            // The chart is 170 high with its legend under it: the loader keeps that room.
            child: PartView(
              chartsPart,
              () => inOutBarChart(months, height: 170, numbers: !hidden),
              frame: (body) => SizedBox(height: 203, child: body),
            ),
          ),
          if (top.isNotEmpty) ...[
            const SizedBox(height: 12),
            SectionCard(
              title: texts.overviewTopSpending,
              child: Column(
                children: [
                  for (final s in top)
                    RankBar(
                      icon: s.category == null ? null : categoryIcon(s.category!.icon),
                      label: s.name,
                      value: s.total,
                      max: top.first.total,
                      trailing: veiled(context, Fmt.money(s.total)),
                      color: c.outChart,
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          SectionCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.group_outlined),
              title: Text(texts.sharing),
              subtitle: Text(acc.isShared ? texts.sharedWithOthers : texts.sharedOnlyYou),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => openSharing(context, acc),
            ),
          ),
        ],
      ),
    );
  }
}
