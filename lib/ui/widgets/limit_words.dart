import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../state/analytics.dart';
import '../../state/insight_words.dart';
import 'common.dart';

/// What is left of the monthly limit, with a block for each tenth that is spent.
class LimitWords extends StatelessWidget {
  final MonthlyLimit limit;
  final TextStyle? style;

  /// The blocks at the far end, not beside the words.
  final bool spread;

  const LimitWords(this.limit, {super.key, this.style, this.spread = false});

  @override
  Widget build(BuildContext context) {
    final c = context.cash;
    final scheme = Theme.of(context).colorScheme;
    final hidden = amountsHidden(context);
    final color = limit.isOver ? c.outText : scheme.primary;
    return Wrap(
      alignment: spread ? WrapAlignment.spaceBetween : WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 6,
      children: [
        Text(
          limitWords(limit, money: (v) => hidden ? hiddenAmount : Fmt.money(v)),
          style: style?.copyWith(color: limit.isOver ? c.outText : null, fontFeatures: const [FontFeature.tabularFigures()]),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 3,
          children: [
            for (var i = 0; i < 10; i++)
              Container(
                width: 9,
                height: 12,
                decoration: BoxDecoration(
                  color: i < limit.tenths ? color : null,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: i < limit.tenths ? color : c.muted.withValues(alpha: 0.5)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
