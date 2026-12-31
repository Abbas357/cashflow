import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/savings_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/savings_controller.dart';
import '../shop/shop_widgets.dart' show moneyStyle, tint, warnColor;
import '../widgets/common.dart';

export '../shop/shop_widgets.dart' show categoryColors, moneyStyle, tint, warnColor;

Map<String, (IconData, String)> get goalIcons => <String, (IconData, String)>{
  'savings': (Icons.savings_outlined, savingsWords.pictureSavings),
  'phone': (Icons.smartphone_rounded, savingsWords.picturePhone),
  'hajj': (Icons.mosque_outlined, savingsWords.pictureHajj),
  'wedding': (Icons.favorite_border_rounded, savingsWords.pictureWedding),
  'emergency': (Icons.shield_outlined, savingsWords.pictureEmergency),
  'home': (Icons.home_outlined, savingsWords.pictureHome),
  'car': (Icons.directions_car_outlined, savingsWords.pictureCar),
  'bike': (Icons.two_wheeler_rounded, savingsWords.pictureMotorbike),
  'education': (Icons.school_outlined, savingsWords.pictureEducation),
  'travel': (Icons.flight_takeoff_rounded, savingsWords.pictureTravel),
  'laptop': (Icons.laptop_outlined, savingsWords.pictureLaptop),
  'gift': (Icons.card_giftcard_rounded, savingsWords.pictureGift),
  'health': (Icons.medical_services_outlined, savingsWords.pictureHealth),
  'business': (Icons.storefront_outlined, savingsWords.pictureBusiness),
  'baby': (Icons.child_friendly_outlined, savingsWords.pictureBaby),
  'celebration': (Icons.celebration_outlined, savingsWords.pictureCelebration),
};

IconData goalIcon(String code) => (goalIcons[code] ?? goalIcons['savings']!).$1;

const addIcon = Icons.add_rounded;
const withdrawIcon = Icons.remove_rounded;

({Color add, Color withdraw}) savingsColors(BuildContext context) =>
    (add: context.cash.inButton, withdraw: context.cash.outButton);

class GoalBadge extends StatelessWidget {
  final SavingsGoal goal;
  final double size;

  const GoalBadge(this.goal, {super.key, this.size = 40});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: tint(context, goal.color), borderRadius: BorderRadius.circular(size * 0.3)),
    child: Icon(goalIcon(goal.icon), size: size * 0.55, color: Colors.white),
  );
}

(Color, IconData, String) goalState(BuildContext context, GoalProgress g) {
  if (g.goal.finished) return (context.cash.muted, Icons.flag_outlined, savingsWords.finished);
  return switch (g.status) {
    GoalStatus.onTrack => (context.cash.inText, Icons.trending_up_rounded, g.status.label),
    GoalStatus.behind => (warnColor(context), Icons.schedule_rounded, g.status.label),
    GoalStatus.reached => (Theme.of(context).colorScheme.primary, Icons.emoji_events_outlined, g.status.label),
  };
}

class GoalStatusPill extends StatelessWidget {
  final GoalProgress goal;

  const GoalStatusPill(this.goal, {super.key});

  @override
  Widget build(BuildContext context) {
    final (color, icon, label) = goalState(context, goal);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}

class GoalBar extends StatelessWidget {
  final GoalProgress goal;
  final double height;

  const GoalBar(this.goal, {super.key, this.height = 10});

  @override
  Widget build(BuildContext context) {
    final color = tint(context, goal.goal.color);
    final fill = goal.fraction.clamp(0.0, 1.0);
    final pace = goal.pace;
    final tick = pace == null || goal.reached || goal.goal.finished ? null : (pace / goal.target).clamp(0.0, 1.0);
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: savingsWords.cardPercent(goal.percent),
      child: SizedBox(
        height: height + 6,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Container(
              height: height,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(height / 2),
              ),
            ),
            if (fill > 0)
              FractionallySizedBox(
                widthFactor: fill,
                child: Container(
                  height: height,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height / 2)),
                ),
              ),
            if (tick != null && tick > 0)
              Align(
                alignment: Alignment(tick * 2 - 1, 0),
                child: Tooltip(
                  message: savingsWords.cardPace(veiled(context, Fmt.money(pace!))),
                  child: Container(width: 2, height: height + 6, color: scheme.onSurface.withValues(alpha: 0.55)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String goalPlanLine(BuildContext context, GoalProgress g) {
  if (g.goal.finished) return savingsWords.cardFinishedOn(Fmt.dayShort(g.goal.finishedAt!));
  if (g.reached) {
    final when = g.reachedOn == null ? savingsWords.reached : savingsWords.cardReachedOn(Fmt.dayShort(g.reachedOn!));
    return g.over >= 0.005 ? '$when  ·  ${savingsWords.cardOver(veiled(context, Fmt.money(g.over)))}' : when;
  }
  final days = g.daysLeft;
  if (days == null) {
    final eta = g.eta;
    if (eta == null) return savingsWords.cardNoDate;
    return '${savingsWords.cardPerMonth(veiled(context, Fmt.money(g.averagePerMonth.roundToDouble())))}  ·  ${savingsWords.cardThereBy(Fmt.month(eta))}';
  }
  if (days < 0) return savingsWords.cardPassed(-days);
  if (days == 0) return texts.dueToday;
  final left = savingsWords.cardDaysLeft(days);
  final pace = g.perMonthShown!;
  return '$left  ·  ${(g.monthsLeft == 1 ? savingsWords.cardSave : savingsWords.cardSaveMonthly)(veiled(context, Fmt.money(pace)))}';
}

class GoalCard extends StatelessWidget {
  final GoalProgress goal;
  final bool selected;
  final VoidCallback onTap;

  const GoalCard({super.key, required this.goal, required this.onTap, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final scheme = Theme.of(context).colorScheme;
    final g = goal;
    final target = g.goal.targetOn;
    final (stateColor, _, _) = goalState(context, g);

    return Opacity(
      opacity: g.goal.finished ? 0.75 : 1,
      child: Material(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          side: BorderSide(color: selected ? scheme.primary : c.hairline, width: selected ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    GoalBadge(g.goal),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g.goal.name,
                            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            target == null ? savingsWords.noDate : savingsWords.goalBy(Fmt.dayShort(target)),
                            style: t.bodySmall?.copyWith(color: c.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GoalStatusPill(g),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 6,
                  children: [
                    Text(
                      veiled(context, Fmt.money(g.saved)),
                      style: moneyStyle(t.headlineSmall, weight: FontWeight.w800),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        savingsWords.cardOf(veiled(context, Fmt.money(g.target))),
                        style: t.bodyMedium?.copyWith(color: c.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                GoalBar(g),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text('${g.percent}%', style: moneyStyle(t.labelLarge, color: stateColor)),
                    const Spacer(),
                    Text(
                      g.reached ? savingsWords.cardTargetReached : texts.amountLeft(veiled(context, Fmt.money(g.left))),
                      style: moneyStyle(t.bodySmall, weight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: c.hairline),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.event_outlined, size: 16, color: c.muted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        goalPlanLine(context, g),
                        style: t.bodySmall?.copyWith(color: c.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
