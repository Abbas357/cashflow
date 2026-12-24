import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../state/instalment_controller.dart';
import '../../state/instalment_paper.dart' show receiptWho;
import '../../state/settings_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../widgets/common.dart';
import 'instalment_widgets.dart';
import 'plan_papers.dart';

/// What was written on a plan, newest first, each opening its receipt.
class ReceiptRows extends StatelessWidget {
  final PlanState plan;

  const ReceiptRows(this.plan, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, r) in plan.receipts.indexed) ...[
            if (i > 0) Divider(height: 1, indent: 56, color: cash.hairline),
            ListTile(
              leading: Icon(_icon(r), color: _color(context, r)),
              title: Text(r.kind == PlanMoneyKind.payment ? r.paidText : r.kind.label, style: t.bodyLarge),
              subtitle: Text(
                [
                  Fmt.dayShort(r.at),
                  if (r.kind != PlanMoneyKind.charge && r.amount >= 0.005) r.first.method.label,
                  if (r.discount >= 0.005) 'discount ${Fmt.money(r.discount)}',
                  if (r.first.note.trim().isNotEmpty) r.first.note.trim(),
                ].join(', '),
              ),
              trailing: Text(Fmt.money(r.amount), style: moneyStyle(t.titleSmall, color: _color(context, r))),
              onTap: () => showPlanReceipt(context, plan.id, r.id),
            ),
          ],
        ],
      ),
    );
  }
}

/// Money given back goes the other way, and a late charge is no money yet.
bool _isIn(PlanReceipt r) => r.plan.collecting != (r.kind == PlanMoneyKind.back);

Color _color(BuildContext context, PlanReceipt r) =>
    r.kind == PlanMoneyKind.charge ? warnColor(context) : (_isIn(r) ? context.cash.inText : context.cash.outText);

IconData _icon(PlanReceipt r) => r.kind == PlanMoneyKind.charge ? Icons.more_time_rounded : (_isIn(r) ? collectIcon : payIcon);

Future<void> showPlanReceipt(BuildContext context, String planId, String receiptId, {bool fresh = false}) {
  final c = context.read<InstalmentController>();
  final settings = context.read<SettingsController>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: c),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: _ReceiptSheet(planId: planId, receiptId: receiptId, fresh: fresh),
    ),
  );
}

class _ReceiptSheet extends StatelessWidget {
  final String planId;
  final String receiptId;
  final bool fresh;

  const _ReceiptSheet({required this.planId, required this.receiptId, required this.fresh});

  Future<void> _takeBack(BuildContext context, PlanReceipt r) async {
    final c = context.read<InstalmentController>();
    final line = c.canTakeLine(r.entryId) ? ' Its line in ${c.lines[r.entryId]!.$1} goes too.' : '';
    final charge = r.kind == PlanMoneyKind.charge;
    final ok = await confirm(
      context,
      title: charge ? 'Take off this late charge?' : 'Take back this payment?',
      message: charge
          ? '${Fmt.money(r.amount)} is no longer owed.'
          : '${Fmt.money(r.amount + r.discount)} on ${Fmt.dayShort(r.at)} no longer counts, and it is left to pay again.$line',
      confirmLabel: charge ? 'Take off' : 'Take back',
    );
    if (!ok || !context.mounted) return;
    if (await planTry(context, () => c.takeBack(planId, receiptId)) && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InstalmentController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final r = c.book.plan(planId)?.receipt(receiptId);
    if (r == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: EmptyState(icon: Icons.receipt_outlined, title: 'Taken back', message: 'This payment no longer counts.'),
      );
    }
    final p = r.plan;
    final line = r.entryId == null ? null : c.lines[r.entryId];
    final charge = r.kind == PlanMoneyKind.charge;
    final word = _isIn(r) ? 'Cash In' : 'Cash Out';
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(fresh ? Icons.check_circle_rounded : _icon(r), color: _color(context, r), size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(Fmt.money(r.amount), style: moneyStyle(t.headlineSmall, weight: FontWeight.w800, color: _color(context, r))),
                      Text(charge ? 'Late charge, ${p.name}' : receiptWho(r), style: t.bodyMedium?.copyWith(color: cash.muted)),
                    ],
                  ),
                ),
                if (fresh && p.finished) PlanPill('All paid', cash.inText, icon: Icons.done_all_rounded),
              ],
            ),
            const SizedBox(height: 14),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Column(
                  children: [
                    PlanSum(p.title, Fmt.day(r.at)),
                    if (!charge && r.amount >= 0.005) PlanSum('Paid by', r.first.method.label),
                    if (!charge && r.kind != PlanMoneyKind.back) PlanSum('Pays', r.paidText),
                    if (r.discount >= 0.005) PlanSum('Discount', Fmt.money(r.discount)),
                    if (r.first.note.trim().isNotEmpty) PlanSum('Note', r.first.note.trim()),
                    if (r.kind != PlanMoneyKind.back) ...[
                      const Divider(height: 14),
                      PlanSum('Left after this', r.leftAfter >= 0.005 ? Fmt.money(r.leftAfter) : 'Nothing', strong: true),
                      if (r.nextAfter case final next?) PlanSum('Next due', '${Fmt.dayShort(next.day)}, ${Fmt.money(next.left)}'),
                    ],
                  ],
                ),
              ),
            ),
            if (line != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  line.$2 ? 'Its $word line was deleted in ${line.$1}.' : 'Also a $word line in ${line.$1}.',
                  style: t.bodySmall?.copyWith(color: cash.muted),
                ),
              ),
            if (!charge) ...[
              const SizedBox(height: 14),
              DebtButton(
                label: 'Receipt: send, print or save',
                icon: Icons.receipt_long_outlined,
                color: planColors(context).add,
                height: 48,
                onTap: () => showReceiptPaper(context, r),
              ),
            ],
            if (r.kind == PlanMoneyKind.advance)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text('The advance is part of the plan. Change it with Edit.', style: t.bodySmall?.copyWith(color: cash.muted)),
              )
            else if (c.canEdit && !fresh && !p.plan.stopped)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _takeBack(context, r),
                  style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
                  icon: const Icon(Icons.undo_rounded, size: 18),
                  label: Text(charge ? 'Take off this late charge' : 'Take back this payment'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
