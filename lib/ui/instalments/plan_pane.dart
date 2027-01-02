import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/instalments_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/instalment_controller.dart';
import '../../state/open_thing.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../people/person_fields.dart' show PersonAvatar;
import '../widgets/common.dart';
import 'instalment_widgets.dart';
import 'money_form.dart';
import 'move_form.dart';
import 'person_pane.dart';
import 'plan_form.dart';
import 'plan_papers.dart';
import 'plan_receipt.dart';

void openPlanPage(BuildContext context, String planId) {
  final c = context.read<InstalmentController>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: thingPageRoute),
      builder: (_) => ChangeNotifierProvider.value(value: c, child: _PlanPage(planId: planId)),
    ),
  );
}

class _PlanPage extends StatelessWidget {
  final String planId;

  const _PlanPage({required this.planId});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.watch<InstalmentController>().book.plan(planId)?.title ?? instalmentsWords.plan)),
    body: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: PlanPane(planId: planId, onGone: () => Navigator.of(context).maybePop()),
      ),
    ),
  );
}

enum _More { finish, charge, move, stop, delete }

class PlanPane extends StatelessWidget {
  final String planId;
  final VoidCallback onGone;

  /// Opens a person beside the list; a page of them when not given.
  final ValueChanged<String>? onPerson;

  const PlanPane({super.key, required this.planId, required this.onGone, this.onPerson});

  Future<void> _delete(BuildContext context, PlanState p) async {
    final ok = await confirm(context, title: instalmentsWords.deleteTitle, message: instalmentsWords.deleteText(p.title, p.name));
    if (!ok || !context.mounted) return;
    if (await planTry(context, () => context.read<InstalmentController>().deletePlan(p.id))) onGone();
  }

  Future<void> _resume(BuildContext context, PlanState p) async {
    final left = Fmt.money(p.money.left);
    final ok = await confirm(
      context,
      title: instalmentsWords.resumeTitle,
      message: p.givenBack >= 0.005 ? instalmentsWords.resumeTextBack(left, Fmt.money(p.givenBack)) : instalmentsWords.resumeText(left),
      confirmLabel: instalmentsWords.startAgain,
    );
    if (ok && context.mounted) await planTry(context, () => context.read<InstalmentController>().resume(p.id));
  }

  void _more(BuildContext context, PlanState p, _More v) => switch (v) {
    _More.finish => openFinishEarly(context, p.id),
    _More.charge => openLateCharge(context, p.id),
    _More.move => openMoveDays(context, p.id),
    _More.stop => openStopPlan(context, p.id),
    _More.delete => _delete(context, p),
  };

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InstalmentController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final p = c.book.plan(planId);
    if (p == null) {
      return EmptyState(icon: planIcon, title: instalmentsWords.notHere, message: instalmentsWords.planGone);
    }
    final edit = c.canEdit;
    final colors = planColors(context);
    final late = p.status == PlanStatus.late;
    final person = p.other.person;
    final paid = p.payments.any((x) => x.kind == PlanMoneyKind.payment);
    void openPerson(String id) => onPerson == null ? openPersonPlans(context, id) : onPerson!(id);

    PopupMenuItem<_More> item(_More v, IconData icon, String text) =>
        PopupMenuItem(value: v, height: menuRowHeight, child: MoreRow(leading: Icon(icon), title: Text(text)));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32).clearOfSystemBars(context),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (person != null) ...[PersonAvatar(person, radius: 25, ring: late ? cash.outText : null), const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => openPerson(p.plan.personId),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: Text(p.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700))),
                        Icon(Icons.chevron_right_rounded, color: cash.muted, semanticLabel: instalmentsWords.openTheirPage),
                      ],
                    ),
                  ),
                  Text(
                    [p.title, if (p.plan.serial.trim().isNotEmpty) p.plan.serial.trim(), if (p.other.phone.isNotEmpty) p.other.phone].join('  ·  '),
                    style: t.bodySmall?.copyWith(color: cash.muted),
                  ),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [PlanPill.of(context, p), PlanPill(p.side.label, p.collecting ? cash.inText : cash.outText, icon: moneyIcon(p.side))],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Fmt.money(p.plan.stopped ? p.moved : p.left), style: moneyStyle(t.titleLarge, weight: FontWeight.w800, color: late ? cash.outText : null)),
                Text(
                  p.plan.stopped ? (p.collecting ? instalmentsWords.receivedInside : instalmentsWords.paidInside) : instalmentsWords.leftInside,
                  style: t.bodySmall?.copyWith(color: cash.muted),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PlanBar(p, height: 12),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: Text(paidOfTotal(p, Fmt.money), style: t.bodyMedium)),
                    Text('${(p.progress * 100).floor()}%', style: moneyStyle(t.bodyMedium, weight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      late ? Icons.error_outline_rounded : (p.open ? Icons.event_rounded : Icons.flag_outlined),
                      size: 18,
                      color: planStatusColor(context, p.status),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        switch (p.status) {
                          PlanStatus.late =>
                            p.lateCount > 0
                                ? instalmentsWords.paneLate(p.lateCount, p.lateDays, Fmt.money(p.lateAmount), Fmt.dayShort(p.lateSince!))
                                : instalmentsWords.paneLateCharge(p.lateDays, Fmt.money(p.lateAmount), Fmt.dayShort(p.lateSince!)),
                          PlanStatus.running => instalmentsWords.paneNext(Fmt.money(p.next!.left), Fmt.day(p.next!.day), p.statusText),
                          _ => p.statusText,
                        },
                        style: t.bodyMedium?.copyWith(color: planStatusColor(context, p.status), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                if (late && p.ahead != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 26, top: 2),
                    child: Text(instalmentsWords.paneAhead(Fmt.money(p.ahead!.left), Fmt.dayShort(p.ahead!.day)), style: t.bodySmall?.copyWith(color: cash.muted)),
                  ),
              ],
            ),
          ),
        ),
        if (p.money.over >= 0.005) ...[
          const SizedBox(height: 12),
          PlanNotice(
            instalmentsWords.paneOver(Fmt.money(p.money.over)),
            icon: Icons.warning_amber_rounded,
            color: warnColor(context),
          ),
        ],
        const SizedBox(height: 14),
        if (edit && p.open) ...[
          Row(
            children: [
              Expanded(
                child: DebtButton(
                  label: p.collecting ? instalmentsWords.receivePayment : instalmentsWords.payInstalment,
                  icon: moneyIcon(p.side),
                  color: p.collecting ? colors.collect : colors.pay,
                  height: 46,
                  onTap: () => openPayForm(context, planId: p.id),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<_More>(
                tooltip: instalmentsWords.paneMore,
                onSelected: (v) => _more(context, p, v),
                itemBuilder: (_) => [
                  item(_More.finish, Icons.done_all_rounded, instalmentsWords.finishEarly),
                  item(_More.charge, Icons.more_time_rounded, instalmentsWords.chargeTitle),
                  if (p.money.instalmentsLeft >= 0.005) item(_More.move, Icons.event_repeat_rounded, instalmentsWords.moveDays),
                  item(_More.stop, Icons.block_rounded, instalmentsWords.stopTitle),
                  if (!paid) item(_More.delete, Icons.delete_outline_rounded, instalmentsWords.deletePlan),
                ],
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(border: Border.all(color: Theme.of(context).colorScheme.outline), borderRadius: BorderRadius.circular(7)),
                  child: Row(children: [Text(texts.change, style: t.labelLarge), const SizedBox(width: 4), const Icon(Icons.arrow_drop_down_rounded, size: 22)]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (p.open && p.collecting) PaneAction(Icons.notifications_active_outlined, texts.reminderSend, () => remindPlan(context, p)),
            if (late && p.collecting && p.guarantors.isNotEmpty)
              PaneAction(Icons.shield_outlined, p.guarantors.length == 1 ? instalmentsWords.tellGuarantor : instalmentsWords.tellGuarantors, () => remindGuarantors(context, p)),
            PaneAction(Icons.draw_outlined, instalmentsWords.agreement, () => showAgreement(context, p)),
            PaneAction(Icons.description_outlined, instalmentsWords.statement, () => showStatement(context, p)),
            if (edit && !p.plan.stopped) PaneAction(Icons.edit_outlined, texts.edit, () => openPlanForm(context, planId: p.id)),
            if (edit && p.plan.stopped) PaneAction(Icons.play_arrow_rounded, instalmentsWords.startAgain, () => _resume(context, p)),
          ],
        ),
        PlanHeading('${instalmentsWords.instalments}  ${p.instalments.length}'),
        InstalmentGrid(p),
        if (p.receipts.isNotEmpty) ...[PlanHeading(p.collecting ? instalmentsWords.paymentsReceived : instalmentsWords.paymentsMade), ReceiptRows(p)],
        PlanHeading(instalmentsWords.thePlan),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PlanSum(instalmentsWords.agreedOn, Fmt.day(p.plan.startOn)),
                PlanSum(instalmentsWords.instalmentPrice, Fmt.money(p.plan.price)),
                if (p.plan.advance >= 0.005) PlanSum(instalmentsWords.advance, Fmt.money(p.plan.advance)),
                if (p.charges >= 0.005) PlanSum(instalmentsWords.lateCharges, Fmt.money(p.charges)),
                if (p.discount >= 0.005) PlanSum(instalmentsWords.discount, '-${Fmt.money(p.discount)}'),
                if (p.givenBack >= 0.005) PlanSum(instalmentsWords.givenBack, Fmt.money(p.givenBack)),
                if (p.plan.cashPrice case final cost?) PlanSum(instalmentsWords.cashPrice, Fmt.money(cost)),
                if (p.profit case final v?)
                  PlanSum(
                    p.collecting ? instalmentsWords.profitOfPlan : instalmentsWords.moreThanCash,
                    Fmt.money(v),
                    strong: true,
                    color: p.collecting ? (v >= 0 ? cash.inText : cash.outText) : null,
                  ),
                if (p.plan.note.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(p.plan.note.trim(), style: t.bodyMedium?.copyWith(color: cash.muted)),
                  ),
              ],
            ),
          ),
        ),
        if (p.guarantors.isNotEmpty) ...[
          PlanHeading(p.guarantors.length == 1 ? instalmentsWords.guarantor : instalmentsWords.guarantors),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final g in p.guarantors)
                  ListTile(
                    leading: g.person == null ? const Icon(Icons.person_outline_rounded) : PersonAvatar(g.person!, radius: 18),
                    title: Text(g.name),
                    subtitle: g.phone.isEmpty ? null : Text(g.phone),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: g.person == null ? null : () => openPerson(g.person!.id),
                  ),
              ],
            ),
          ),
        ],
        if (p.history.isNotEmpty) ...[
          PlanHeading(texts.history),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(children: [for (final h in p.history) _Change(h)]),
          ),
        ],
      ],
    );
  }
}

/// One change, with the days that were agreed before it.
class _Change extends StatelessWidget {
  final PlanHistory history;

  const _Change(this.history);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final (:change, :before) = history;
    final title = Text(change.kind.label, style: t.bodyLarge);
    final under = Text(
      [Fmt.day(change.day), if (change.what.isNotEmpty) change.what, if (change.note.trim().isNotEmpty) change.note.trim()].join('\n'),
      style: t.bodySmall?.copyWith(color: cash.muted),
    );
    final icon = Icon(switch (change.kind) {
      PlanChangeKind.moved => Icons.event_repeat_rounded,
      PlanChangeKind.edited => Icons.edit_outlined,
      PlanChangeKind.stopped => Icons.block_rounded,
      PlanChangeKind.resumed => Icons.play_arrow_rounded,
    }, color: cash.muted);
    if (before.isEmpty) return ListTile(leading: icon, title: title, subtitle: under);
    return ExpansionTile(
      leading: icon,
      title: title,
      subtitle: under,
      shape: const Border(),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(instalmentsWords.agreedBefore, style: t.labelLarge),
        const SizedBox(height: 4),
        for (final (i, d) in before.indexed) PlanSum('${i + 1}.  ${Fmt.day(d.day)}', Fmt.money(d.amount)),
      ],
    );
  }
}
