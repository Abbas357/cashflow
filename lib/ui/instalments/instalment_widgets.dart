import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/instalments_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/instalment_controller.dart';
import '../dues/due_widgets.dart';
import '../dues/month_grid.dart' show monthMarkColor, monthMarkLabel;
import '../people/person_fields.dart' show PersonAvatar;
import '../widgets/common.dart';

export '../dues/due_widgets.dart';

const newPlanIcon = Icons.add_rounded;
const payIcon = Icons.north_east_rounded;
const planIcon = Icons.calendar_view_month_rounded;

IconData moneyIcon(PlanSide side) => side.collecting ? collectIcon : payIcon;

({Color collect, Color pay, Color add}) planColors(BuildContext context) =>
    (collect: context.cash.inButton, pay: context.cash.outButton, add: dueColors(context).add);

/// The type's navy, lighter in the dark so that it reads as text.
Color planTone(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? const Color(0xFF9DB6F5) : AccountType.instalments.color;

String plainMoney(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

double typedMoney(TextEditingController c) {
  final v = evaluateExpression(c.text) ?? 0;
  return v < 0 ? 0 : double.parse(v.toStringAsFixed(2));
}

final moneyLetters = FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/×÷−]'));

/// Runs [work], and says why when the plan refuses it. True when it went through.
Future<bool> planTry(BuildContext context, Future<void> Function() work) async {
  try {
    await work();
    return true;
  } on InstalmentRefused catch (e) {
    if (context.mounted) toast(context, e.message);
    return false;
  } on ViewOnly {
    // The app has said it.
    return false;
  }
}

/// An amount, with its sums worked out as everywhere in the app.
class PlanMoneyField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? error;
  final String? helper;
  final ValueChanged<String>? onChanged;

  const PlanMoneyField(this.controller, this.label, {super.key, this.error, this.helper, this.onChanged});

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [moneyLetters],
    textInputAction: TextInputAction.next,
    onChanged: onChanged,
    decoration: InputDecoration(
      labelText: label,
      errorText: error,
      errorMaxLines: 2,
      helperText: helper,
      helperMaxLines: 2,
      prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency} ',
    ),
  );
}

class DayField extends StatelessWidget {
  final String label;
  final DateTime day;
  final DateTime? first;
  final DateTime? last;
  final ValueChanged<DateTime> onDay;

  const DayField(this.label, this.day, this.onDay, {super.key, this.first, this.last});

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(AppTheme.radius),
    onTap: () async {
      final from = first ?? DateTime(2000), to = last ?? DateTime(2100);
      final d = await showDatePicker(
        context: context,
        initialDate: day.isBefore(from) ? from : (day.isAfter(to) ? to : day),
        firstDate: from,
        lastDate: to,
        helpText: label,
      );
      if (d != null) onDay(d);
    },
    child: InputDecorator(
      decoration: InputDecoration(labelText: label, prefixIcon: const Icon(Icons.calendar_today_outlined)),
      child: Text(Fmt.day(day)),
    ),
  );
}

class PlanSum extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;
  final Color? color;

  const PlanSum(this.label, this.value, {super.key, this.strong = false, this.color});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final style = strong ? t.titleMedium : t.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style?.copyWith(fontWeight: strong ? FontWeight.w700 : null))),
          const SizedBox(width: 10),
          Text(value, style: moneyStyle(style, weight: strong ? FontWeight.w800 : FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}

/// A note in a tinted box, with an optional button.
class PlanNotice extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color? color;
  final Widget? action;

  const PlanNotice(this.text, {super.key, this.icon = Icons.info_outline_rounded, this.color, this.action});

  @override
  Widget build(BuildContext context) {
    final tone = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(color: tone.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(AppTheme.radius)),
      child: Row(
        children: [
          Icon(icon, color: tone, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
          ?action,
        ],
      ),
    );
  }
}

class PlanHeading extends StatelessWidget {
  final String text;
  final Color? color;

  const PlanHeading(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 22, 0, 8),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color ?? context.cash.muted)),
  );
}

class MethodChips extends StatelessWidget {
  final PayMethod method;
  final ValueChanged<PayMethod> onMethod;

  const MethodChips(this.method, this.onMethod, {super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(instalmentsWords.paidBy, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final m in PayMethod.values) ChoiceChip(label: Text(m.label), selected: method == m, showCheckmark: false, onSelected: (_) => onMethod(m)),
        ],
      ),
    ],
  );
}

Color planStatusColor(BuildContext context, PlanStatus s) => switch (s) {
  PlanStatus.late => context.cash.outText,
  PlanStatus.running => planTone(context),
  PlanStatus.finished => context.cash.inText,
  PlanStatus.stopped => context.cash.muted,
};

class PlanPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const PlanPill(this.label, this.color, {super.key, this.icon});

  factory PlanPill.of(BuildContext context, PlanState p) => PlanPill(
    p.status.label,
    planStatusColor(context, p.status),
    icon: switch (p.status) {
      PlanStatus.late => Icons.error_outline_rounded,
      PlanStatus.running => Icons.timelapse_rounded,
      PlanStatus.finished => Icons.check_circle_outline_rounded,
      PlanStatus.stopped => Icons.block_rounded,
    },
  );

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 14, color: color), const SizedBox(width: 4)],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
        ),
      ],
    ),
  );
}

String paidOfTotal(PlanState p, String Function(double) money) =>
    p.collecting ? instalmentsWords.barReceived(money(p.moved), money(p.total)) : instalmentsWords.barPaid(money(p.moved), money(p.total));

/// The whole price in one bar: the advance, then a piece for each instalment, as wide as its amount and filled as far as it is paid.
class PlanBar extends StatelessWidget {
  final PlanState plan;
  final double height;

  const PlanBar(this.plan, {super.key, this.height = 8});

  @override
  Widget build(BuildContext context) {
    final p = plan;
    final cash = context.cash;
    final paid = p.plan.stopped ? cash.muted : cash.inText;
    return Semantics(
      label: paidOfTotal(p, (v) => veiled(context, Fmt.money(v))),
      child: CustomPaint(
        size: Size(double.infinity, height),
        painter: _Pieces(
          [
            if (p.plan.advance >= 0.005) (p.plan.advance, 1, paid),
            for (final l in p.lines) (l.amount, (l.paid / l.amount).clamp(0, 1).toDouble(), p.open && l.late(p.today) ? cash.outText : paid),
          ],
          paid,
          cash.hairline,
        ),
      ),
    );
  }
}

class _Pieces extends CustomPainter {
  /// How much, how far it is paid, and the colour of what is not when it is late.
  final List<(double, double, Color)> pieces;
  final Color paid;
  final Color rest;

  const _Pieces(this.pieces, this.paid, this.rest);

  @override
  void paint(Canvas canvas, Size size) {
    final total = pieces.fold(0.0, (s, p) => s + p.$1);
    if (total <= 0) return;
    // Too many to tell apart are drawn as one bar.
    final gap = size.width / pieces.length >= 5 ? 1.5 : 0.0;
    canvas.clipRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height / 2.6)));
    final paint = Paint();
    var x = 0.0;
    for (final (amount, filled, color) in pieces) {
      final w = size.width * amount / total;
      final box = Rect.fromLTWH(x, 0, (w - gap).clamp(0.5, w), size.height);
      canvas.drawRect(box, paint..color = color == paid ? rest : color.withValues(alpha: 0.55));
      if (filled > 0) canvas.drawRect(Rect.fromLTWH(x, 0, box.width * filled, size.height), paint..color = paid);
      x += w;
    }
  }

  @override
  bool shouldRepaint(_Pieces old) => old.pieces != pieces || old.paid != paid || old.rest != rest;
}

/// Each instalment by its number and day, filled as far as it is paid, in the look of the month grid.
class InstalmentGrid extends StatelessWidget {
  final PlanState plan;

  const InstalmentGrid(this.plan, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = plan;
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final stopped = p.plan.stopped;
    final years = {for (final l in p.lines) l.day.year}.length > 1;
    MonthMark mark(PlanLine l) => stopped && !l.settled ? MonthMark.upcoming : l.mark(p.today);

    Widget cell(PlanLine l) {
      final m = mark(l);
      final color = monthMarkColor(context, m);
      final fill = (l.paid / l.amount).clamp(0.0, 1.0);
      final part = fill > 0 && fill < 1;
      // The green of the dark theme is light: dark letters read better on it.
      final onPaid = ThemeData.estimateBrightnessForColor(color) == Brightness.light ? const Color(0xFF0B2A18) : Colors.white;
      final on = fill >= 1 ? onPaid : (m == MonthMark.upcoming || part ? Theme.of(context).colorScheme.onSurface : color);
      final next = l == p.next;
      return Tooltip(
        message: [
          l.name,
          texts.dueLine(Fmt.day(l.day), Fmt.money(l.amount)),
          if (l.paid >= 0.005) texts.paidLine(Fmt.money(l.paid)),
          if (!l.settled && !stopped) texts.leftLine(Fmt.money(l.left)),
        ].join('\n'),
        triggerMode: TooltipTriggerMode.tap,
        waitDuration: const Duration(milliseconds: 300),
        child: Semantics(
          label: [l.name, Fmt.day(l.day), Fmt.money(l.amount), monthMarkLabel(m)].join(texts.comma),
          excludeSemantics: true,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: next ? Theme.of(context).colorScheme.onSurface : color.withValues(alpha: 0.5), width: next ? 1.6 : 1),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (m == MonthMark.late) ColoredBox(color: color.withValues(alpha: 0.14)),
                if (fill > 0)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: fill,
                      heightFactor: 1,
                      child: ColoredBox(color: monthMarkColor(context, MonthMark.paid).withValues(alpha: part ? 0.35 : 0.9)),
                    ),
                  ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l.charge ? instalmentsWords.gridCharge : '${l.number}', style: TextStyle(fontSize: l.charge ? 11 : 14, height: 1.15, fontWeight: FontWeight.w800, color: on)),
                    Text(
                      years ? '${dayMonth(l.day)} ${'${l.day.year}'.substring(2)}' : dayMonth(l.day),
                      style: TextStyle(fontSize: 11, height: 1.2, color: on.withValues(alpha: 0.9)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    final marks = {for (final l in p.lines) mark(l)};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            const gap = 5.0;
            final across = ((box.maxWidth + gap) / (68 + gap)).floor().clamp(3, 12);
            final width = (box.maxWidth - gap * (across - 1)) / across;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [for (final l in p.lines) SizedBox(width: width - 0.01, height: 42, child: cell(l))],
            );
          },
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            for (final m in MonthMark.values)
              if (marks.contains(m))
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: monthMarkColor(context, m).withValues(alpha: m == MonthMark.upcoming ? 0.3 : 0.9),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      stopped && m == MonthMark.upcoming ? texts.notPaid : (m == MonthMark.due ? texts.dueToday : monthMarkLabel(m)),
                      style: t.labelSmall?.copyWith(color: cash.muted),
                    ),
                  ],
                ),
          ],
        ),
      ],
    );
  }
}

/// "Today", "Tomorrow", or the day.
String nearDay(DateTime day, DateTime today) => switch (daysBetween(today, day)) {
  0 => texts.today,
  1 => texts.tomorrow,
  _ => Fmt.dayShort(day),
};

class PlanTile extends StatelessWidget {
  final PlanState plan;
  final bool selected;

  /// On a person's own page the name says nothing new.
  final bool named;

  /// Said where both kinds are in one list.
  final bool sided;
  final VoidCallback onTap;

  const PlanTile(this.plan, {super.key, required this.onTap, this.selected = false, this.named = true, this.sided = false});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final p = plan;
    final next = p.next;
    final late = p.status == PlanStatus.late;
    final color = planStatusColor(context, p.status);
    final person = p.other.person;
    return Material(
      color: selected ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.09) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (named) ...[
                if (person != null) PersonAvatar(person, ring: late ? cash.outText : null) else const CircleAvatar(child: Icon(Icons.person_outline_rounded)),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(named ? p.name : p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          next == null ? p.status.label : veiled(context, Fmt.money(late ? p.lateAmount : next.left)),
                          style: moneyStyle(t.titleSmall, weight: FontWeight.w700, color: next == null || late ? color : null),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            named ? p.title : Fmt.dayShort(p.plan.startOn),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodySmall?.copyWith(color: cash.muted),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          late
                              ? (p.lateCount > 1 ? instalmentsWords.tileLate(p.lateDays, p.lateCount) : instalmentsWords.tileLateOne(p.lateDays))
                              : next != null
                              ? nearDay(next.day, p.today)
                              : Fmt.dayShort(p.plan.stoppedOn ?? p.finishedOn ?? p.plan.startOn),
                          style: t.bodySmall?.copyWith(color: late ? cash.outText : cash.muted, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    PlanBar(p),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Expanded(
                          child: Text(paidOfTotal(p, (v) => veiled(context, Fmt.money(v))), style: t.bodySmall?.copyWith(color: cash.muted)),
                        ),
                        if (sided) PlanPill(p.side.label, p.collecting ? cash.inText : planTone(context)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PaneAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const PaneAction(this.icon, this.label, this.onTap, {super.key});

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      textStyle: Theme.of(context).textTheme.labelLarge,
    ),
    onPressed: onTap,
    icon: Icon(icon, size: 18),
    label: Text(label),
  );
}
