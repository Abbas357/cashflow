import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../l10n/committee_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../data/models/committee.dart' show CommitteeDraw;
import '../../state/committee_controller.dart';
import '../people/send_reminder.dart';
import '../widgets/common.dart';
import 'collect_form.dart';
import 'committee_widgets.dart';
import 'draw_wheel.dart';
import 'order_page.dart';

Future<void> openRound(BuildContext context, int round) {
  final committee = context.read<CommitteeController>();
  return openAdaptive<void>(
    context,
    ChangeNotifierProvider.value(
      value: committee,
      child: RoundPage(round: round),
    ),
    width: 620,
    height: 900,
  );
}

Future<void> drawRound(BuildContext context, int round) async {
  final c = context.read<CommitteeController>();
  final drawn = c.book.round(round).taker != null;
  if (drawn) {
    final ok = await confirm(
      context,
      title: committeeWords.drawAgainTitle(round),
      message:
          committeeWords.drawAgainText,
      confirmLabel: committeeWords.drawAgain,
    );
    if (!ok || !context.mounted) return;
  }
  await showDrawWheel(context, round: round, redraw: drawn);
}

Future<void> payOutRound(BuildContext context, int round) {
  final c = context.read<CommitteeController>();
  if (c.book.round(round).taker != null) return openPayOut(context, round);
  if (c.book.committee!.orderBy.draws) return drawRound(context, round);
  return openOrder(context);
}

class RoundPage extends StatelessWidget {
  final int round;

  const RoundPage({super.key, required this.round});

  Future<void> _remind(BuildContext context, CommitteeMember m) {
    final c = context.read<CommitteeController>();
    return showSendReminder(
      context,
      person: m.person,
      message: memberReminderText(c.book, m, round, c.title, pay: c.ledger.payOf(c.accountId)),
      subject: committeeWords.mailRound(c.title, round),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CommitteeController>();
    final book = c.book;
    if (round > book.roundCount) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.event_busy_outlined,
          title: texts.notHereNow,
          message: committeeWords.roundGone,
        ),
      );
    }
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final scheme = Theme.of(context).colorScheme;
    final side = context.isPhone ? 16.0 : 24.0;
    final r = book.round(round);
    final taker = r.taker == null ? null : book.memberOf(r.taker!);
    final edit = c.canEdit;
    final draws = [
      for (final d in book.draws)
        if (d.round == round) d,
    ].reversed.toList();
    final payments = book.paymentsIn(round).reversed.toList();
    final draws0 = book.committee!.orderBy.draws;
    String drawn(CommitteeDraw d) {
      final share = book.share(d.shareId);
      return share == null ? committeeWords.drawMemberRemoved : book.memberOf(share)!.person.name;
    }

    final state = switch (r.state) {
      RoundState.done => committeeWords.roundPaidOutOn(Fmt.day(r.payout!.occurredAt)),
      RoundState.current => r.allPaid ? committeeWords.roundEveryonePaid : committeeWords.collecting,
      RoundState.toCome => texts.toCome,
    };

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(committeeWords.roundOf(round, book.roundCount)),
            Text(c.title, style: t.labelSmall),
          ],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 24).clearOfSystemBars(context),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      RoundBadge(r, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(Fmt.day(r.day), style: t.titleMedium),
                            Text('${dayLabel(r.day, book.today)} · $state', style: t.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  PotBar(collected: r.collected, pot: book.pot),
                  const SizedBox(height: 6),
                  Text(
                    '${committeeWords.roundCollectedOf(Fmt.money(r.collected), Fmt.money(book.pot))} · ${committeeWords.roundSharesPaid(r.paidShares, book.shares.length)}',
                    style: t.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SectionCard(
            title: r.paidOut ? committeeWords.memberTook : committeeWords.takesPot,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (taker != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: MemberAvatar(taker, radius: 22),
                    title: Text(taker.person.name, style: t.titleMedium),
                    subtitle: Text(
                      r.paidOut
                          ? committeeWords.roundHanded(Fmt.money(r.payout!.amount), Fmt.dayShort(r.payout!.occurredAt))
                          : (r.draw != null
                                ? committeeWords.roundDrawnBy(c.nameOf(r.draw!.createdBy), Fmt.stamp(r.draw!.drawnAt))
                                : (draws0 && book.pool(round).length == 1
                                      ? committeeWords.roundLastShare
                                      : committeeWords.roundSetInOrder)),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      draws0
                          ? committeeWords.roundNoDraw
                          : committeeWords.roundNoTaker,
                      style: t.bodyMedium?.copyWith(color: cash.muted),
                    ),
                  ),
                if (r.redrawn) ...[
                  const SizedBox(height: 4),
                  Text(committeeWords.roundRedrawn, style: t.bodySmall),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (edit && !r.paidOut && taker == null)
                      FilledButton.icon(
                        onPressed: () => draws0 ? drawRound(context, round) : openOrder(context),
                        icon: Icon(draws0 ? wheelIcon : Icons.drag_indicator_rounded),
                        label: Text(draws0 ? committeeWords.spinWheel : committeeWords.orderSet),
                      ),
                    if (edit && !r.paidOut && taker != null)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: committeeColors(context).payOut,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => openPayOut(context, round),
                        icon: const Icon(payOutIcon),
                        label: Text(committeeWords.payOut),
                      ),
                    if (taker != null && !r.paidOut)
                      OutlinedButton.icon(
                        onPressed: () => showSendReminder(
                          context,
                          person: taker.person,
                          message: turnText(book, taker, round, c.title),
                          subject: committeeWords.mailTurn(c.title),
                          title: committeeWords.tellTitle(taker.person.name),
                        ),
                        icon: const Icon(potIcon),
                        label: Text(committeeWords.tellTurn),
                      ),
                    if (taker != null && draws0)
                      OutlinedButton.icon(
                        onPressed: () => showSendReminder(
                          context,
                          message: resultText(book, round, c.title),
                          title: committeeWords.resultSend,
                          subject: committeeWords.mailRound(c.title, round),
                        ),
                        icon: const Icon(Icons.send_rounded),
                        label: Text(committeeWords.resultSend),
                      ),
                    if (edit && taker != null && book.canDraw(round))
                      TextButton.icon(
                        onPressed: () => drawRound(context, round),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(committeeWords.drawAgain),
                      ),
                    if (edit && r.paidOut)
                      TextButton.icon(
                        onPressed: () async {
                          final ok = await confirm(
                            context,
                            title: committeeWords.payOutUndoTitle,
                            message: committeeWords.payOutUndoText(round),
                            confirmLabel: texts.undo,
                          );
                          if (ok) await c.undoPayout(r);
                        },
                        icon: const Icon(Icons.undo_rounded),
                        label: Text(committeeWords.payOutUndo),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SectionCard(
            title: committeeWords.members,
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
            child: Column(
              children: [
                for (final m in book.members)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: MemberAvatar(m),
                    title: Text(m.person.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(switch (book.stateIn(m, round)) {
                      PayState.paid => committeeWords.memberPaid(Fmt.money(book.paidIn(m, round))),
                      PayState.part =>
                        committeeWords.roundPartLine(Fmt.money(book.paidIn(m, round)), Fmt.money(book.owes(m)), Fmt.money(book.missingIn(m, round))),
                      PayState.unpaid => committeeWords.toPay(Fmt.money(book.owes(m))),
                    }),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PayPill(book.stateIn(m, round), late: book.lateIn(m, round)),
                        if (book.stateIn(m, round) != PayState.paid) ...[
                          IconButton(
                            tooltip: texts.reminderSend,
                            icon: const Icon(Icons.notifications_active_outlined),
                            onPressed: () => _remind(context, m),
                          ),
                          if (edit)
                            IconButton(
                              tooltip: committeeWords.collect,
                              color: cash.inText,
                              icon: const Icon(collectIcon),
                              onPressed: () => openCollect(context, round: round, member: m),
                            ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (payments.isNotEmpty) ...[
            const SizedBox(height: 8),
            SectionCard(
              title: texts.reportPayments,
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
              child: Column(
                children: [
                  for (final p in payments)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(book.memberOf(book.share(p.shareId)!)!.person.name),
                      subtitle: Text('${Fmt.dayShort(p.occurredAt)} · ${texts.byWho(c.nameOf(p.createdBy))}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(Fmt.money(p.amount), style: t.titleSmall?.copyWith(color: cash.inText)),
                          if (edit)
                            IconButton(
                              tooltip: texts.delete,
                              icon: const Icon(Icons.delete_outline_rounded, size: 20),
                              color: AppTheme.errorColor,
                              onPressed: () async {
                                final ok = await confirm(
                                  context,
                                  title: committeeWords.paymentDeleteTitle,
                                  message: committeeWords.paymentDeleteText(Fmt.money(p.amount), round),
                                );
                                if (ok) await c.deletePayment(p);
                              },
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (draws.isNotEmpty) ...[
            const SizedBox(height: 8),
            SectionCard(
              title: committeeWords.draws,
              child: Column(
                children: [
                  for (final d in draws)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(d.redraw ? Icons.refresh_rounded : wheelIcon, color: scheme.primary),
                      title: Text(d.redraw ? committeeWords.drawAgainLine(drawn(d)) : drawn(d)),
                      subtitle: Text(committeeWords.drawBy(c.nameOf(d.createdBy), Fmt.stamp(d.drawnAt))),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
