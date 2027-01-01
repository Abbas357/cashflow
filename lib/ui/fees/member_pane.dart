import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/fees_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/fee_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../dues/cash_book_choice.dart';
import '../dues/month_grid.dart';
import '../people/send_reminder.dart';
import '../widgets/common.dart';
import 'collect_form.dart';
import 'fee_dialogs.dart';
import 'fee_receipt.dart';
import 'fee_widgets.dart';
import 'member_form.dart';

class MemberPage extends StatelessWidget {
  final String memberId;

  const MemberPage({super.key, required this.memberId});

  @override
  Widget build(BuildContext context) {
    final name = context.select<FeeController, String?>((f) => f.member(memberId)?.name);
    return Scaffold(
      appBar: AppBar(title: Text(name ?? feesWords.member)),
      body: MemberPane(memberId: memberId, onGone: () => Navigator.maybePop(context)),
    );
  }
}

class MemberPane extends StatelessWidget {
  final String memberId;

  final VoidCallback? onGone;

  const MemberPane({super.key, required this.memberId, this.onGone});

  @override
  Widget build(BuildContext context) {
    final fees = context.watch<FeeController>();
    final s = fees.member(memberId);
    if (s == null) {
      return EmptyState(
        icon: Icons.person_off_outlined,
        title: texts.notHereNow,
        message: feesWords.memberGoneText,
      );
    }
    final side = context.isPhone ? 16.0 : 24.0;
    return ListView(
      padding: EdgeInsets.fromLTRB(side, 16, side, 24).clearOfSystemBars(context),
      children: [
        _MemberCard(member: s, onGone: onGone),
        if (s.charges.isNotEmpty || fees.canEdit) ...[const SizedBox(height: 12), _ChargesCard(member: s)],
        const SizedBox(height: 12),
        _GridCard(member: s),
        const SizedBox(height: 12),
        _History(member: s),
      ],
    );
  }
}

class _MemberCard extends StatelessWidget {
  final MemberState member;
  final VoidCallback? onGone;

  const _MemberCard({required this.member, this.onGone});

  Future<void> _menu(BuildContext context, String action) async {
    final fees = context.read<FeeController>();
    final s = member;
    switch (action) {
      case 'edit':
        await openMemberForm(context, memberId: s.id);
      case 'fee':
        await openMemberFee(context, s);
      case 'move':
        await openMove(context, s);
      case 'charge':
        await openChargeForm(context, member: s);
      case 'leave':
        await openLeave(context, s);
      case 'stay':
        await fees.stay(s.member);
      case 'delete':
        final n = s.receipts.length;
        final ok = await confirm(
          context,
          title: texts.deleteTitle(s.name),
          message: [
            n == 0 ? feesWords.memberDeleteText : feesWords.memberDeleteReceipts(n),
            if (fees.anyLine(s.receipts)) texts.cashLinesStay,
          ].join(' '),
        );
        if (!ok) return;
        await fees.deleteMember(s.member);
        onGone?.call();
    }
  }

  void _remind(BuildContext context) {
    final fees = context.read<FeeController>();
    unawaited(
      showSendReminder(
        context,
        person: member.person,
        message: feeAskText(member, from: fees.ledger.current?.name ?? ''),
        subject: feesWords.remindSubject,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fees = context.watch<FeeController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final s = member;
    final m = s.member;
    final person = s.person;
    final statusColor = dueStatusColor(context, s.status);
    final upTo = s.dues.paidUpTo;
    final next = s.nextFee;
    final dueDay = s.plan.dueDay;
    final facts = [
      feesWords.terms(Fmt.money(s.feeNow), dueDayText(dueDay)),
      if (!s.onGroupFeeNow) feesWords.factOwnFee,
      s.left
          ? feesWords.dayToDay(Fmt.dayShort(m.joinedOn), Fmt.dayShort(m.leftOn!))
          : s.started
          ? feesWords.since(Fmt.dayShort(m.joinedOn))
          : feesWords.joinsOn(Fmt.dayShort(m.joinedOn)),
      if (s.leaving) feesWords.leavingOn(Fmt.dayShort(m.leftOn!)),
      if (next != null) feesWords.nextFee(Fmt.money(next.$2), Fmt.month(next.$1)),
      if (m.note.isNotEmpty) m.note,
    ];
    final canPay = fees.canEdit && (!s.left || s.owing);
    final moveTo = fees.book.groups.length > 1 && !s.left;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                MemberAvatar(s),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.name, style: t.titleMedium, overflow: TextOverflow.ellipsis),
                      Text(
                        [?s.group?.name, if ((person?.phone ?? '').isNotEmpty) person!.phone].join('  ·  '),
                        style: t.bodySmall?.copyWith(color: c.muted),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      FeeStatusPill(s),
                    ],
                  ),
                ),
                if (fees.canEdit)
                  PopupMenuButton<String>(
                    tooltip: feesWords.memberOptions,
                    onSelected: (v) => _menu(context, v),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'edit', child: Text(feesWords.memberEdit)),
                      if (!s.left) PopupMenuItem(value: 'fee', child: Text(feesWords.feeChange)),
                      if (moveTo) PopupMenuItem(value: 'move', child: Text(feesWords.moveToOther)),
                      PopupMenuItem(value: 'charge', child: Text(feesWords.chargeAddOne)),
                      if (m.leftOn == null)
                        PopupMenuItem(value: 'leave', child: Text(feesWords.memberLeaving))
                      else
                        PopupMenuItem(value: 'stay', child: Text(feesWords.memberNotLeaving)),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(feesWords.memberDelete, style: const TextStyle(color: AppTheme.errorColor)),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                s.owing ? Fmt.money(s.owed) : (upTo == null ? Fmt.money(0) : feesWords.paidUp),
                style: moneyStyle(t.headlineMedium, weight: FontWeight.w800, color: s.owing ? statusColor : c.inText),
              ),
            ),
            Text(
              s.owing
                  ? feesWords.owedFor(owedFor(s.dues.unpaid, s.chargesOwing))
                  : upTo != null
                  ? feesWords.paidToEndOf(Fmt.month(upTo))
                  : s.started
                  ? feesWords.nothingOwedYet
                  : feesWords.firstFeeDue(Fmt.dayShort(s.plan.dueOnIn(s.plan.firstMonth))),
              style: t.bodyMedium?.copyWith(color: c.muted),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final f in facts) FactChip(f)]),
            if (canPay) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DebtButton(
                      label: feesWords.collect,
                      icon: collectIcon,
                      color: dueColors(context).collect,
                      height: 46,
                      onTap: () => openFeeCollect(context, memberId: s.id),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                      onPressed: () => _remind(context),
                      icon: const Icon(Icons.send_outlined, size: 18),
                      label: FittedBox(fit: BoxFit.scaleDown, child: Text(texts.reminderSend)),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChargesCard extends StatelessWidget {
  final MemberState member;

  const _ChargesCard({required this.member});

  /// What becomes of the line of a receipt that paid the charge.
  String? _lineAfter(FeeController fees, ChargeState x) {
    final receipt = member.payments.where((p) => p.chargeId == x.id && fees.lineOf(p.receiptId)?.$2 == false).firstOrNull?.receiptId;
    if (receipt == null) return null;
    return fees.canTakeLine(fees.lineIdOf(receipt)) ? feesWords.chargeDeleteLine : cashLineAfter(fees.lineOf(receipt), goes: false, cashIn: true);
  }

  @override
  Widget build(BuildContext context) {
    final fees = context.watch<FeeController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final s = member;
    final owed = s.charges.where((x) => !x.settled).fold(0.0, (sum, x) => sum + x.left);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                Expanded(child: Text(feesWords.charges, style: t.titleSmall)),
                if (owed >= 0.005) Text(feesWords.chargesOwed(Fmt.money(owed)), style: moneyStyle(t.titleSmall, color: warnColor(context))),
              ],
            ),
          ),
          if (s.charges.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                feesWords.chargesText,
                style: t.bodySmall?.copyWith(color: c.muted),
              ),
            ),
          for (final (i, x) in s.charges.indexed) ...[
            if (i > 0) Divider(height: 1, indent: 16, color: c.hairline),
            ListTile(
              dense: true,
              leading: CircleAvatar(
                radius: 16,
                backgroundColor: (x.settled ? c.inText : warnColor(context)).withValues(alpha: 0.12),
                child: Icon(
                  x.settled ? Icons.check_rounded : Icons.sell_outlined,
                  size: 16,
                  color: x.settled ? c.inText : warnColor(context),
                ),
              ),
              title: Text(x.charge.what, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                [
                  x.owedBy(s.today) ? Fmt.dayShort(x.charge.dueOn) : feesWords.chargeOwedFromDay(Fmt.dayShort(x.charge.dueOn)),
                  x.settled ? texts.paid : (x.partPaid ? texts.amountLeft(Fmt.money(x.left)) : texts.notPaid),
                ].join('  ·  '),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    Fmt.money(x.charge.amount),
                    style: moneyStyle(t.bodyMedium, color: x.settled ? c.inText : null, weight: FontWeight.w600),
                  ),
                  if (fees.canEdit)
                    IconButton(
                      tooltip: feesWords.chargeDelete,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () async {
                        final ok = await confirm(
                          context,
                          title: feesWords.chargeDeleteTitle,
                          message: [
                            x.paid >= 0.005
                                ? feesWords.chargeDeletePaid(x.charge.what, Fmt.money(x.charge.amount), Fmt.money(x.paid))
                                : feesWords.chargeDeleteText(x.charge.what, Fmt.money(x.charge.amount)),
                            ?_lineAfter(fees, x),
                          ].join(' '),
                        );
                        if (ok) await fees.deleteCharge(x.charge);
                      },
                    ),
                ],
              ),
            ),
          ],
          if (fees.canEdit) ...[
            Divider(height: 1, color: c.hairline),
            TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(44)),
              onPressed: () => openChargeForm(context, member: s),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(feesWords.chargeAddFirst),
            ),
          ],
        ],
      ),
    );
  }
}

class _GridCard extends StatelessWidget {
  final MemberState member;

  const _GridCard({required this.member});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final late = member.dues.unpaid.where((m) => m.dueOn.isBefore(member.today)).length;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(feesWords.monthByMonth, style: t.titleSmall)),
                if (late > 0)
                  Text(
                    feesWords.monthsLate(late),
                    style: t.labelMedium?.copyWith(color: c.outText, fontWeight: FontWeight.w700),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            MonthGrid(dues: member.dues),
          ],
        ),
      ),
    );
  }
}

class _History extends StatelessWidget {
  final MemberState member;

  const _History({required this.member});

  String _what(FeeChange ch, FeeBook book) {
    if (ch.groupId != null) {
      final to = book.group(ch.groupId!);
      return to == null ? feesWords.changeMovedOther : feesWords.changeMoved(to.name);
    }
    if (ch.amount == null) return feesWords.changeBack;
    return feesWords.changeOwn(Fmt.money(ch.amount!));
  }

  @override
  Widget build(BuildContext context) {
    final fees = context.watch<FeeController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final s = member;
    final receipts = s.receipts;
    final changes = s.changes.reversed.toList();
    final started = fees.book.group(s.member.groupId)?.name ?? feesWords.aGroup;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                Expanded(child: Text(feesWords.payments, style: t.titleSmall)),
                Text(Fmt.money(s.paidTotal), style: moneyStyle(t.titleSmall, color: c.inText)),
              ],
            ),
          ),
          if (receipts.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Text(feesWords.paymentsNone, style: t.bodySmall?.copyWith(color: c.muted)),
            ),
          for (final (i, id) in receipts.indexed) ...[
            if (i > 0) Divider(height: 1, indent: 16, color: c.hairline),
            Builder(
              builder: (context) {
                final rows = s.rowsOf(id);
                final months = [
                  for (final p in rows)
                    if (p.chargeId == null)
                      for (final (m, _) in s.dues.covers[p.id] ?? const <(DateTime, double)>[]) m,
                ];
                final what = [
                  if (months.isNotEmpty) monthsText(months),
                  for (final p in rows)
                    if (p.chargeId != null) s.charge(p.chargeId!)?.charge.what ?? feesWords.aCharge,
                ].join(texts.comma);
                final note = rows.first.note;
                return ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: c.inSoft,
                    child: Icon(Icons.receipt_long_outlined, size: 16, color: c.inText),
                  ),
                  title: Text(what.isEmpty ? feesWords.paidAhead : what, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    [Fmt.dayShort(rows.first.occurredAt), if (note.isNotEmpty) note].join('  ·  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    Fmt.money(rows.fold(0.0, (sum, p) => sum + p.amount)),
                    style: moneyStyle(t.titleSmall, color: c.inText),
                  ),
                  onTap: () => showFeeReceipt(context, memberId: s.id, receiptId: id),
                );
              },
            ),
          ],
          if (changes.isNotEmpty) ...[
            Divider(height: 1, color: c.hairline),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(feesWords.changes, style: t.titleSmall),
            ),
            for (final ch in changes)
              ListTile(
                dense: true,
                leading: Icon(ch.groupId != null ? Icons.swap_horiz_rounded : Icons.sell_outlined, color: c.muted),
                title: Text(_what(ch, fees.book)),
                subtitle: Text(feesWords.changeSince(Fmt.month(ch.fromMonth))),
                trailing: fees.canEdit
                    ? IconButton(
                        tooltip: feesWords.changeTakeBack,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () async {
                          final ok = await confirm(
                            context,
                            title: feesWords.changeTakeBackTitle,
                            message: feesWords.changeTakeBackText(Fmt.month(ch.fromMonth)),
                            confirmLabel: feesWords.changeTakeBackDo,
                          );
                          if (ok) await fees.deleteChange(ch);
                        },
                      )
                    : null,
              ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              s.member.fee == null
                  ? feesWords.joined(started, Fmt.dayShort(s.member.joinedOn))
                  : feesWords.joinedOwnFee(started, Fmt.dayShort(s.member.joinedOn), Fmt.money(s.member.fee!)),
              style: t.bodySmall?.copyWith(color: c.muted),
            ),
          ),
        ],
      ),
    );
  }
}
