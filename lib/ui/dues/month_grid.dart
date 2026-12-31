import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/shared_texts.dart';
import '../../state/dues.dart';
import '../shop/shop_widgets.dart' show warnColor;

Color monthMarkColor(BuildContext context, MonthMark mark) {
  final c = context.cash;
  return switch (mark) {
    MonthMark.paid => c.inText,
    MonthMark.part => warnColor(context),
    MonthMark.late => c.outText,
    MonthMark.due => Theme.of(context).colorScheme.primary,
    MonthMark.upcoming => c.muted,
  };
}

String monthMarkLabel(MonthMark mark) => switch (mark) {
  MonthMark.paid => texts.paid,
  MonthMark.part => texts.partPaid,
  MonthMark.late => texts.late,
  MonthMark.due => texts.due,
  MonthMark.upcoming => texts.toCome,
};

class MonthGrid extends StatelessWidget {
  final MonthlyDues dues;

  const MonthGrid({super.key, required this.dues});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final plan = dues.plan;
    final lastShown = [
      dues.thisMonth,
      if (dues.months.isNotEmpty) dues.months.last.month,
    ].reduce((a, b) => a.isAfter(b) ? a : b);
    final end = plan.lastMonth != null && plan.lastMonth!.isBefore(lastShown) ? plan.lastMonth! : lastShown;
    final years = [for (var y = end.year; y >= plan.firstMonth.year; y--) y];
    final marks = <MonthMark>{};

    Widget cell(DateTime m) {
      if (!plan.covers(m)) {
        return Container(
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: c.hairline)),
          child: Text(
            Fmt.monthLetter(m),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.muted.withValues(alpha: 0.45)),
          ),
        );
      }
      final d = dues.month(m) ?? DueMonth(m, plan.dueOnIn(m), plan.amountIn(m), 0);
      final mark = d.mark(dues.today);
      marks.add(mark);
      final color = monthMarkColor(context, mark);
      final fill = d.amount < 0.005 ? 1.0 : (d.paid / d.amount).clamp(0.0, 1.0);
      final now = m == dues.thisMonth;
      final tip = [
        Fmt.month(m),
        texts.dueLine(Fmt.dayShort(d.dueOn), Fmt.money(d.amount)),
        if (d.paid >= 0.005) texts.paidLine(Fmt.money(d.paid)),
        if (!d.settled) texts.leftLine(Fmt.money(d.left)),
      ].join('\n');
      return Tooltip(
        message: tip,
        triggerMode: TooltipTriggerMode.tap,
        waitDuration: const Duration(milliseconds: 300),
        child: Semantics(
          label: [Fmt.month(m), monthMarkLabel(mark)].join(texts.comma),
          child: Container(
            height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: now ? Theme.of(context).colorScheme.onSurface : color.withValues(alpha: 0.55),
                width: now ? 1.6 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                if (mark == MonthMark.late)
                  Positioned.fill(child: ColoredBox(color: color.withValues(alpha: 0.16))),
                if (fill > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: FractionallySizedBox(
                      alignment: Alignment.bottomCenter,
                      widthFactor: 1,
                      child: SizedBox(height: 30 * fill, child: ColoredBox(color: color.withValues(alpha: 0.9))),
                    ),
                  ),
                Center(
                  child: Text(
                    Fmt.monthLetter(m),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: fill >= 0.6 ? Colors.white : color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final rows = [
      for (final y in years)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              SizedBox(
                width: 42,
                child: Text('$y', style: t.labelMedium?.copyWith(color: c.muted, fontWeight: FontWeight.w600)),
              ),
              for (var mo = 1; mo <= 12; mo++) ...[
                if (mo > 1) const SizedBox(width: 4),
                Expanded(child: cell(DateTime(y, mo))),
              ],
            ],
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...rows,
        const SizedBox(height: 6),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            for (final mark in MonthMark.values)
              if (marks.contains(mark))
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: monthMarkColor(context, mark).withValues(alpha: mark == MonthMark.upcoming ? 0.3 : 0.9),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(monthMarkLabel(mark), style: t.labelSmall?.copyWith(color: c.muted)),
                  ],
                ),
          ],
        ),
      ],
    );
  }
}
