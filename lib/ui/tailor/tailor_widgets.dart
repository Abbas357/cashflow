import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/tailor_texts.dart';
import '../../state/tailor_controller.dart';
import '../dues/due_widgets.dart';
import '../widgets/common.dart';

export '../dues/due_widgets.dart';
export 'figure_picture.dart';

const newOrderIcon = Icons.add_rounded;
const measureIcon = Icons.straighten_rounded;

({Color collect, Color add}) tailorColors(BuildContext context) => dueColors(context);

/// The type's olive, lighter in the dark so that it reads as text.
Color tailorTone(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? const Color(0xFFD9C44A) : AccountType.tailor.color;

String plainMoney(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

double typedMoney(TextEditingController c) {
  final v = evaluateExpression(c.text) ?? 0;
  return v < 0 ? 0 : double.parse(v.toStringAsFixed(2));
}

Color stageColor(BuildContext context, TailorStage s) => switch (s) {
  TailorStage.taken => context.cash.muted,
  TailorStage.cutting => warnColor(context),
  TailorStage.stitching => tailorTone(context),
  TailorStage.ready => context.cash.inText,
  TailorStage.delivered => context.cash.muted,
};

IconData stageIcon(TailorStage s) => switch (s) {
  TailorStage.taken => Icons.inbox_outlined,
  TailorStage.cutting => Icons.content_cut_rounded,
  TailorStage.stitching => Icons.gesture_rounded,
  TailorStage.ready => Icons.check_circle_outline_rounded,
  TailorStage.delivered => Icons.done_all_rounded,
};

/// An amount, with its sums worked out as everywhere in the app.
class TailorMoneyField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? error;
  final String? helper;
  final ValueChanged<String>? onChanged;
  final bool dense;

  const TailorMoneyField(this.controller, this.label, {super.key, this.error, this.helper, this.onChanged, this.dense = false});

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/×÷−]'))],
    onChanged: onChanged,
    decoration: InputDecoration(
      labelText: label,
      errorText: error,
      errorMaxLines: 2,
      helperText: helper,
      helperMaxLines: 2,
      isDense: dense,
      prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency} ',
    ),
  );
}

class TailorSum extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;
  final Color? color;

  const TailorSum(this.label, this.value, {super.key, this.strong = false, this.color});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final style = strong ? t.titleMedium : t.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style?.copyWith(fontWeight: strong ? FontWeight.w700 : null))),
          Text(value, style: moneyStyle(style, weight: strong ? FontWeight.w800 : FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}

/// A note in a tinted box, with an optional button.
class TailorNotice extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color? color;
  final Widget? action;

  const TailorNotice(this.text, {super.key, this.icon = Icons.info_outline_rounded, this.color, this.action});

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

class TailorPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;

  const TailorPill(this.label, this.color, {super.key, this.icon});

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

/// How far an order is: late first, as that is what matters.
class OrderPills extends StatelessWidget {
  final OrderState order;

  const OrderPills(this.order, {super.key});

  @override
  Widget build(BuildContext context) {
    final o = order;
    final cash = context.cash;
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        if (!o.counts)
          TailorPill(tailorWords.cancelled, cash.muted, icon: Icons.block_rounded)
        else
          TailorPill(o.stage.label, stageColor(context, o.stage), icon: stageIcon(o.stage)),
        if (o.lateDays > 0) TailorPill(lateText(o.lateDays), cash.outText, icon: Icons.error_outline_rounded),
        if (o.open && o.order.urgent) TailorPill(tailorWords.urgent, warnColor(context), icon: Icons.bolt_rounded),
        if (o.clash) TailorPill(tailorWords.clash, warnColor(context), icon: Icons.warning_amber_rounded),
      ],
    );
  }
}

/// A number on a small square: an order's, or a customer's.
class NumberBadge extends StatelessWidget {
  final String word;
  final String number;
  final Color color;
  final double size;

  const NumberBadge(this.word, this.number, this.color, {super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(size * 0.26)),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              word.toUpperCase(),
              style: t.labelSmall?.copyWith(color: color, fontSize: size * 0.17, height: 1, fontWeight: FontWeight.w700, letterSpacing: 0.4),
            ),
            Text(number, style: t.titleMedium?.copyWith(color: color, fontSize: size * 0.4, height: 1.1, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

/// "Today", "Tomorrow", "Yesterday" or the day.
String nearDay(DateTime day, DateTime today) => switch (daysBetween(today, day)) {
  0 => texts.today,
  1 => texts.tomorrow,
  -1 => texts.yesterday,
  _ => Fmt.day(day),
};

String trialText(OrderState o) => switch (daysBetween(o.today, o.order.trialOn!)) {
  0 => tailorWords.trialToday,
  1 => tailorWords.trialTomorrow,
  _ => tailorWords.trialOn(Fmt.day(o.order.trialOn!)),
};

/// An order in a list, by its delivery day.
class OrderTile extends StatelessWidget {
  final OrderState order;
  final bool selected;

  /// On a customer's own page the name says nothing new.
  final bool named;
  final VoidCallback onTap;

  const OrderTile(this.order, {super.key, required this.onTap, this.selected = false, this.named = true});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final o = order;
    final gone = !o.open;
    final when = !o.counts
        ? tailorWords.cancelled
        : o.deliveredAt != null
        ? tailorWords.deliveredOn(Fmt.dayShort(o.deliveredAt!))
        : nearDay(o.order.deliveryOn, o.today);
    final trial = o.open && o.order.trialOn != null && !o.order.trialOn!.isBefore(o.today);
    return Material(
      color: selected ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.09) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NumberBadge(tailorWords.order, o.number, gone ? cash.muted : tailorTone(context)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            named ? o.name : o.garments,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          when,
                          style: t.bodySmall?.copyWith(
                            color: o.lateDays > 0 ? cash.outText : (o.order.deliveryOn == o.today && o.open ? tailorTone(context) : cash.muted),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    if (named) Text(o.garments, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.bodySmall?.copyWith(color: cash.muted)),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: OrderPills(o)),
                        const SizedBox(width: 8),
                        if (o.owing)
                          Text(tailorWords.orderToPay(veiled(context, Fmt.money(o.balance))), style: moneyStyle(t.bodySmall, color: cash.outText))
                        else if (o.counts)
                          Text(tailorWords.paid, style: t.bodySmall?.copyWith(color: cash.inText, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    if (trial)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          trialText(o),
                          style: t.bodySmall?.copyWith(color: cash.muted),
                        ),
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

/// The style of a garment: chips on and off, and 'Collar/Ban' as a choice of one.
class StyleChips extends StatelessWidget {
  final List<String> offered;
  final List<String> chosen;
  final ValueChanged<List<String>> onChanged;

  const StyleChips({super.key, required this.offered, required this.chosen, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final known = {for (final o in offered) ...o.split('/').map((s) => s.trim())};
    Widget chip(String word, [List<String> rivals = const []]) => FilterChip(
      label: Text(word),
      selected: chosen.contains(word),
      showCheckmark: false,
      onSelected: (on) => onChanged([
        for (final c in chosen)
          if (c != word && !(on && rivals.contains(c))) c,
        if (on) word,
      ]),
    );
    final loose = [for (final o in offered) if (!o.contains('/')) o.trim(), for (final c in chosen) if (!known.contains(c)) c];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in offered)
          if (o.contains('/'))
            for (final word in o.split('/').map((s) => s.trim()).where((w) => w.isNotEmpty)) chip(word, [for (final r in o.split('/')) r.trim()]),
        for (final word in loose) chip(word),
      ],
    );
  }
}

/// Runs [work], and says why when the book refuses it. True when it went through.
Future<bool> tailorTry(BuildContext context, Future<void> Function() work) async {
  try {
    await work();
    return true;
  } on TailorRefused catch (e) {
    if (context.mounted) toast(context, e.message);
    return false;
  } on ViewOnly {
    // The app has said it.
    return false;
  }
}

/// The smaller actions under an order's or a customer's two main buttons.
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
