import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../state/analytics.dart';
import '../../../state/ledger_controller.dart';
import '../../widgets/limit_line.dart';

/// What is left of this month's limit, whatever period is open under it. A book without a limit has no such line.
class HomeLimit extends StatelessWidget {
  const HomeLimit({super.key});

  @override
  Widget build(BuildContext context) {
    // The money format is watched too, as in SummaryPanel.
    final (monthly, entries, _, _, _, _) = context.select(
      (LedgerController l) => (l.monthlyLimit, l.allEntries, Fmt.currency, Fmt.grouping, Fmt.decimals, Fmt.symbolAfter),
    );
    final limit = MonthlyLimit.of(monthly, entries);
    if (limit == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          onTap: () => context.go(Routes.insights),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
            child: Row(
              children: [
                Expanded(child: LimitLine(limit, style: Theme.of(context).textTheme.titleSmall)),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, size: 20, color: context.cash.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
