import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../state/analytics.dart';
import 'common.dart';

/// What is left of the monthly limit, with ten blocks beside it, or under it when both do not fit.
class LimitLine extends StatelessWidget {
  final MonthlyLimit limit;
  final TextStyle? style;

  const LimitLine(this.limit, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    final c = context.cash;
    final fill = limit.over ? c.outChart : Theme.of(context).colorScheme.primary;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: [
        Text(
          limit.line((v) => veiled(context, Fmt.moneyInText(v))),
          style: style?.copyWith(color: limit.over ? c.outText : null, fontFeatures: const [FontFeature.tabularFigures()]),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 10; i++)
              Container(
                width: 10,
                height: 10,
                margin: EdgeInsetsDirectional.only(start: i == 0 ? 0 : 3),
                decoration: BoxDecoration(
                  color: i < limit.blocks ? fill : fill.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
