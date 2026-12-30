import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/utils/formatters.dart';
import '../../../state/analytics.dart';
import '../../../state/ledger_controller.dart';
import '../../widgets/limit_words.dart';

/// Only in a book with a monthly limit: what is left of it, whatever period is shown.
class LimitBar extends StatefulWidget {
  const LimitBar({super.key});

  @override
  State<LimitBar> createState() => _LimitBarState();
}

class _LimitBarState extends State<LimitBar> {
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
    // The money format is part of what is watched: a new currency has to redraw the amounts.
    final (limit, entries, _, _, _, _) = context.select(
      (LedgerController l) => (l.monthlyLimit, l.allEntries, Fmt.currency, Fmt.grouping, Fmt.decimals, Fmt.symbolAfter),
    );
    if (limit == 0) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: scheme.outlineVariant),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Semantics(
        button: true,
        label: 'Monthly limit',
        child: Material(
          color: scheme.surface,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.go(Routes.insights),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: LimitWords(
                      MonthlyLimit(limit, Analytics.spentThisMonth(entries)),
                      style: Theme.of(context).textTheme.titleSmall,
                      spread: true,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
