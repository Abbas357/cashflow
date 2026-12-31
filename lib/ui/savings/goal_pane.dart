import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/savings_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/savings_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../reports/charts.dart';
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';
import 'goal_form.dart';
import 'savings_form.dart';
import 'savings_widgets.dart';

class GoalPage extends StatelessWidget {
  final String goalId;

  const GoalPage({super.key, required this.goalId});

  @override
  Widget build(BuildContext context) {
    final name = context.select<SavingsController, String?>((s) => s.goal(goalId)?.goal.name);
    return Scaffold(
      appBar: AppBar(title: Text(name ?? savingsWords.goal)),
      body: GoalPane(goalId: goalId, onGone: () => Navigator.maybePop(context)),
    );
  }
}

String goalAdvice(GoalProgress g) {
  final by = g.goal.targetOn;
  if (g.goal.finished) return savingsWords.goalFinishedWith(Fmt.day(g.goal.finishedAt!), Fmt.money(g.saved));
  if (g.reached) {
    final when = g.reachedOn == null ? savingsWords.goalYouReached : savingsWords.goalYouReachedOn(Fmt.day(g.reachedOn!));
    return g.over >= 0.005 ? '$when ${savingsWords.goalOver(Fmt.money(g.over))}' : when;
  }
  if (by == null) {
    final eta = g.eta;
    if (eta == null) return savingsWords.goalNoPace;
    return savingsWords.goalPace(Fmt.money(g.averagePerMonth.roundToDouble()), Fmt.month(eta));
  }
  final days = g.daysLeft!;
  if (days < 0) {
    return savingsWords.goalDatePassed(Fmt.dayShort(by), Fmt.money(g.left));
  }
  if (days == 0) return savingsWords.goalToday(Fmt.money(g.left));
  final plan = g.monthsLeft == 1
      ? savingsWords.goalSaveBy(Fmt.money(g.perMonthShown!), Fmt.dayShort(by))
      : savingsWords.goalSaveMonthly(Fmt.money(g.perMonthShown!), Fmt.dayShort(by));
  final short = g.shortOfPace;
  return short >= 0.005 ? '$plan ${savingsWords.goalBehind(Fmt.money(short))}' : plan;
}

class GoalPane extends StatelessWidget {
  final String goalId;

  final VoidCallback? onGone;

  const GoalPane({super.key, required this.goalId, this.onGone});

  Future<void> _menu(BuildContext context, String action, GoalProgress g) async {
    final savings = context.read<SavingsController>();
    switch (action) {
      case 'edit':
        await openGoalForm(context, goal: g.goal);
        if (savings.goal(goalId) == null) onGone?.call();
      case 'finish':
        await savings.setFinished(g.goal, !g.goal.finished);
      case 'delete':
        final n = g.entries.length;
        final ok = await confirm(
          context,
          title: texts.deleteTitle(g.goal.name),
          message: n == 0
              ? savingsWords.goalDeleteText
              : savingsWords.goalDeleteLines(n),
        );
        if (!ok) return;
        await savings.deleteGoal(g.goal);
        onGone?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final savings = context.watch<SavingsController>();
    final g = savings.goal(goalId);
    if (g == null) {
      return EmptyState(
        icon: Icons.savings_outlined,
        title: texts.notHereNow,
        message: savingsWords.goalGoneText,
      );
    }
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final colors = savingsColors(context);
    final canEdit = savings.canEdit;
    final open = canEdit && !g.goal.finished;
    final side = context.isPhone ? 16.0 : 24.0;
    final by = g.goal.targetOn;
    final days = g.daysLeft;
    final who = g.byWho;
    final lines = g.entries.reversed.toList();
    final (stateColor, stateIcon, _) = goalState(context, g);

    return LazyList(
      padding: EdgeInsets.fromLTRB(side, 16, side, 24).clearOfSystemBars(context),
      head: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    GoalBadge(g.goal, size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g.goal.name, style: t.titleLarge, overflow: TextOverflow.ellipsis),
                          Text(
                            [
                              by == null ? savingsWords.noDate : savingsWords.goalBy(Fmt.dayShort(by)),
                              savingsWords.goalStarted(Fmt.dayShort(g.start)),
                            ].join('  ·  '),
                            style: t.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (canEdit)
                      PopupMenuButton<String>(
                        tooltip: texts.options,
                        onSelected: (v) => _menu(context, v, g),
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'edit', child: Text(savingsWords.goalEditAll)),
                          PopupMenuItem(value: 'finish', child: Text(g.goal.finished ? texts.openAgain : savingsWords.goalMarkFinished)),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(savingsWords.goalDelete, style: const TextStyle(color: AppTheme.errorColor)),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              Fmt.money(g.saved),
                              style: moneyStyle(t.headlineMedium, weight: FontWeight.w800),
                            ),
                          ),
                          Text(savingsWords.goalSavedOf(Fmt.money(g.target)), style: t.bodyMedium?.copyWith(color: c.muted)),
                        ],
                      ),
                    ),
                    GoalStatusPill(g),
                  ],
                ),
                const SizedBox(height: 12),
                GoalBar(g, height: 12),
                const SizedBox(height: 12),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      _Figure(savingsWords.saved, '${g.percent}%', stateColor),
                      VerticalDivider(width: 1, color: c.hairline),
                      _Figure(g.reached ? savingsWords.goalOverTarget : savingsWords.left, Fmt.money(g.reached ? g.over : g.left), null),
                      VerticalDivider(width: 1, color: c.hairline),
                      _Figure(
                        days == null ? texts.date : (days < 0 ? savingsWords.goalDaysLate : savingsWords.goalDaysLeft),
                        days == null ? texts.none : Fmt.number(days.abs()),
                        days != null && days < 0 && !g.reached ? warnColor(context) : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: stateColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(stateIcon, size: 20, color: stateColor),
                      const SizedBox(width: 10),
                      Expanded(child: Text(goalAdvice(g), style: t.bodyMedium)),
                    ],
                  ),
                ),
                if (canEdit && g.reached && !g.goal.finished) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => savings.setFinished(g.goal, true),
                    icon: const Icon(Icons.flag_outlined, size: 18),
                    label: Text(savingsWords.goalMarkFinished),
                  ),
                ],
                if (open) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: DebtButton(
                          label: savingsWords.add,
                          icon: addIcon,
                          color: colors.add,
                          height: 46,
                          onTap: () => openSavingsForm(context, kind: SavingsKind.add, goal: g.goal),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DebtButton(
                          label: savingsWords.withdraw,
                          icon: withdrawIcon,
                          color: colors.withdraw,
                          height: 46,
                          onTap: g.saved < 0.005
                              ? null
                              : () => openSavingsForm(context, kind: SavingsKind.withdraw, goal: g.goal),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: () => openGoalForm(context, goal: g.goal),
                    icon: Icon(
                      g.goal.remind == RemindEvery.none ? Icons.alarm_add_outlined : Icons.alarm_on_outlined,
                      size: 18,
                    ),
                    label: Text(
                      switch (g.goal.remind) { RemindEvery.none => savingsWords.goalRemindSet, RemindEvery.weekly => savingsWords.goalRemindWeekly('${g.goal.remindDay}'), RemindEvery.monthly => savingsWords.goalRemindMonthly('${g.goal.remindDay}') },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: savingsWords.goalOverTime,
          child: GoalChart(
            balance: g.balance,
            start: g.start,
            paceFrom: g.paceFrom,
            target: g.target,
            targetOn: by,
            color: tint(context, g.goal.color),
            height: context.isPhone ? 180 : 210,
          ),
        ),
        if (savings.shared || who.length > 1) ...[
          const SizedBox(height: 16),
          SectionCard(
            title: savingsWords.goalWho,
            child: Column(
              children: [
                for (final MapEntry(key: id, value: amount)
                    in (who.entries.toList()..sort((a, b) => b.value.compareTo(a.value))))
                  _Saver(name: savings.nameOf(id), amount: amount, of: g.saved, color: tint(context, g.goal.color)),
                if (who.isEmpty) Text(savingsWords.goalWhoNobody, style: t.bodySmall),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(texts.history, style: t.titleMedium),
        ),
        if (lines.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(texts.nothingAdded, style: t.bodyMedium, textAlign: TextAlign.center),
          ),
      ],
      count: lines.length,
      row: (_, i) {
        final e = lines[i];
        return CardRow(
          index: i,
          count: lines.length,
          divider: Divider(height: 1, color: c.hairline),
          child: _Line(
            entry: e,
            who: savings.shared || who.length > 1 ? savings.nameOf(e.createdBy) : null,
            onTap: canEdit ? () => openSavingsForm(context, kind: e.kind, goal: g.goal, entry: e) : null,
          ),
        );
      },
    );
  }
}

class _Figure extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _Figure(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          children: [
            Text(label, style: t.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: moneyStyle(t.titleMedium, color: color)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Saver extends StatelessWidget {
  final String name;
  final double amount;
  final double of;
  final Color color;

  const _Saver({required this.name, required this.amount, required this.of, required this.color});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final share = of <= 0 ? 0.0 : (amount / of).clamp(0.0, 1.0);
    final initial = name.trim().isEmpty ? '?' : String.fromCharCode(name.trim().runes.first).toUpperCase();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: color.withValues(alpha: 0.16),
            child: Text(initial, style: t.labelLarge?.copyWith(color: color)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(name, style: t.bodyMedium, overflow: TextOverflow.ellipsis),
                    ),
                    Text(Fmt.money(amount), style: moneyStyle(t.bodyMedium, weight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: share,
                    minHeight: 6,
                    color: color,
                    backgroundColor: context.cash.hairline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final SavingsEntry entry;
  final String? who;
  final VoidCallback? onTap;

  const _Line({required this.entry, required this.who, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final note = entry.note.trim();
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            EntryTypeIcon(isIn: entry.isAdd, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.isEmpty ? entry.kind.past : texts.withNote(entry.kind.past, note),
                    style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text([Fmt.dayShort(entry.occurredAt), if (who != null) texts.byWho(who!)].join('  ·  '), style: t.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AmountText(
              entry.amount,
              isIn: entry.isAdd,
              signed: true,
              style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
