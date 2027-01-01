import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/clinic_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/clinic_controller.dart';
import '../../state/ledger_controller.dart';
import '../people/person_fields.dart';
import '../people/send_reminder.dart';
import '../widgets/common.dart';
import 'clinic_widgets.dart';
import 'receive_form.dart';
import 'visit_form.dart';

void openVisitPage(BuildContext context, String visitId) {
  final c = context.read<ClinicController>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => ChangeNotifierProvider.value(value: c, child: VisitPage(visitId: visitId))),
  );
}

class VisitPage extends StatelessWidget {
  final String visitId;

  const VisitPage({super.key, required this.visitId});

  @override
  Widget build(BuildContext context) {
    final v = context.watch<ClinicController>().visit(visitId);
    return Scaffold(
      appBar: AppBar(title: Text(v == null ? clinicWords.visit : [v.tokenText, v.doctorName].join(texts.comma))),
      body: VisitPane(visitId: visitId, onGone: () => Navigator.of(context).maybePop()),
    );
  }
}

class VisitPane extends StatelessWidget {
  final String visitId;
  final VoidCallback onGone;

  /// Opens another visit of the same patient; a page of it when not given.
  final ValueChanged<String>? onOpen;

  const VisitPane({super.key, required this.visitId, required this.onGone, this.onOpen});

  Future<void> _delete(BuildContext context, VisitState v) async {
    final c = context.read<ClinicController>();
    final ok = await confirm(
      context,
      title: clinicWords.visitDeleteTitle,
      message: clinicWords.visitDeleteText(v.name, v.token, Fmt.dayShort(v.at)),
    );
    if (!ok || !context.mounted) return;
    try {
      await c.deleteVisit(v);
      onGone();
    } on ClinicLocked catch (e) {
      if (context.mounted) toast(context, e.message);
    }
  }

  Future<void> _editPerson(BuildContext context, VisitState v) async {
    final p = v.person;
    if (p == null) return;
    final changed = await editPerson(context, p);
    if (changed != null && context.mounted) await context.read<ClinicController>().updatePerson(changed);
  }

  Future<void> _next(BuildContext context, VisitState v) async {
    final first = dayAfter(dayOf(DateTime.now()), 1);
    final d = await showDatePicker(
      context: context,
      initialDate: v.visit.nextOn != null && !v.visit.nextOn!.isBefore(first) ? v.visit.nextOn! : dayAfter(first, 6),
      firstDate: first,
      lastDate: DateTime(DateTime.now().year + 3),
      helpText: clinicWords.next,
    );
    if (d != null && context.mounted) await context.read<ClinicController>().setNext(v, d);
  }

  void _remindNext(BuildContext context, VisitState v) => showSendReminder(
    context,
    person: v.person,
    title: clinicWords.nextRemind,
    subject: clinicWords.nextSubject,
    message: nextVisitText(v, context.read<ClinicController>().issuer),
  );

  void _remindDues(BuildContext context, PatientDue d) => showSendReminder(
    context,
    person: d.person,
    message: duesAskText(d, context.read<ClinicController>().issuer, pay: context.read<LedgerController>().payOf(d.person.accountId)),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClinicController>();
    final v = c.visit(visitId);
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    if (v == null) {
      return EmptyState(icon: Icons.person_off_outlined, title: clinicWords.notHere, message: clinicWords.visitGone);
    }
    final edit = c.canEdit;
    final colors = clinicColors(context);
    final due = c.book.dueOf(v.visit.personId);
    final receipts = c.book.receipts.where((r) => r.rows.any((row) => row.$1.id == v.id)).toList();
    final earlier = [for (final h in c.book.history(v.visit.personId)) if (h.id != v.id) h];
    final next = v.visit.nextOn;

    Widget action(IconData icon, String label, VoidCallback onTap, {bool filled = false, Color? color}) => filled
        ? FilledButton.icon(onPressed: onTap, style: FilledButton.styleFrom(backgroundColor: color), icon: Icon(icon, size: 18), label: Text(label))
        : OutlinedButton.icon(onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label));

    Widget fact(IconData icon, String text, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: cash.muted),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: t.bodyMedium)),
          ?trailing,
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TokenBadge(v, size: 54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text(
                    [
                      if (v.visit.age != null) clinicWords.visitAge('${v.visit.age}'),
                      v.doctorName,
                      clinicWords.visitAt(Fmt.dayShort(v.at), Fmt.time(v.at)),
                    ].join('  ·  '),
                    style: t.bodySmall?.copyWith(color: cash.muted),
                  ),
                  const SizedBox(height: 6),
                  VisitStatusPill(v),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Fmt.money(v.charged), style: moneyStyle(t.titleLarge, weight: FontWeight.w800)),
                Text(
                  v.owing ? clinicWords.owedAmount(Fmt.money(v.owed)) : v.payText,
                  style: t.bodySmall?.copyWith(color: v.owing ? cash.outText : cash.inText, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
        if (v.person?.phone.isNotEmpty ?? false) fact(Icons.phone_outlined, v.person!.phone),
        if (next != null)
          fact(
            Icons.event_repeat_rounded,
            clinicWords.nextOn(Fmt.day(next)),
            trailing: TextButton(onPressed: () => _remindNext(context, v), child: Text(texts.reminderSend)),
          ),
        if (v.overpaid >= 0.005) ...[
          const SizedBox(height: 12),
          ClinicNotice(
            clinicWords.visitOverpaid(Fmt.money(v.overpaid)),
            icon: Icons.warning_amber_rounded,
            color: warnColor(context),
          ),
        ],
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (edit)
              action(
                v.seen ? Icons.undo_rounded : Icons.check_circle_outline_rounded,
                v.seen ? clinicWords.seenUndo : clinicWords.seenMark,
                () => c.setSeen(v, seen: !v.seen),
                filled: !v.seen,
                color: colors.add,
              ),
            if (edit && due != null)
              action(collectIcon, clinicWords.receive, () => openReceiveForm(context, personId: v.visit.personId), filled: true, color: colors.collect),
            if (edit) action(Icons.edit_outlined, texts.edit, () => openVisitForm(context, visitId: v.id)),
            action(Icons.receipt_long_outlined, clinicWords.receipt, () => showVisitReceipt(context, v.id)),
            if (edit && next == null) action(Icons.event_repeat_rounded, clinicWords.next, () => _next(context, v)),
            if (due != null) action(Icons.notifications_active_outlined, texts.reminderSend, () => _remindDues(context, due)),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final l in v.lines)
                  ClinicSum(l.shareApplies ? l.name : clinicWords.serviceNoShare(l.name), Fmt.money(l.fee)),
                if (v.lines.isEmpty) ClinicSum(clinicWords.serviceNone, Fmt.money(0)),
                if (v.sums.discount > 0) ...[
                  Divider(height: 18, color: cash.hairline),
                  ClinicSum(discountText(v), '-${Fmt.money(v.discount)}'),
                ],
                Divider(height: 18, color: cash.hairline),
                ClinicSum(clinicWords.charged, Fmt.money(v.charged), strong: true),
                ClinicSum(clinicWords.paid, '-${Fmt.money(v.paid)}', color: cash.inText),
                ClinicSum(clinicWords.owed, Fmt.money(v.owed), strong: true, color: v.owing ? cash.outText : null),
                if (v.share >= 0.005) ...[
                  Divider(height: 18, color: cash.hairline),
                  ClinicSum(clinicWords.shareOfDoctor(v.doctorName, shareText(v.visit.rule)), Fmt.money(v.share), color: cash.muted),
                ],
              ],
            ),
          ),
        ),
        if (receipts.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(clinicWords.payments, style: t.titleSmall?.copyWith(color: cash.muted)),
          const SizedBox(height: 6),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final r in receipts)
                  ListTile(
                    leading: Icon(collectIcon, color: cash.inText),
                    title: Text(Fmt.dayShort(r.at)),
                    subtitle: Text(
                      [
                        r.method.label,
                        if (r.rows.length > 1) clinicWords.visitPaidWith(r.rows.length - 1),
                        if (r.note.isNotEmpty) r.note,
                      ].join(texts.comma),
                    ),
                    trailing: Text(
                      Fmt.money(r.rows.firstWhere((row) => row.$1.id == v.id).$2.amount),
                      style: moneyStyle(t.titleSmall, color: cash.inText),
                    ),
                    onTap: () => showClinicReceipt(context, r.id),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                earlier.isEmpty ? clinicWords.visitFirst : clinicWords.visitEarlier(earlier.length),
                style: t.titleSmall?.copyWith(color: cash.muted),
              ),
            ),
            if (edit && v.person != null)
              TextButton.icon(onPressed: () => _editPerson(context, v), icon: const Icon(Icons.edit_outlined, size: 18), label: Text(clinicWords.patient)),
          ],
        ),
        if (due != null && due.visits.any((d) => d.id != v.id))
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Text(clinicWords.owingInAll(Fmt.money(due.owed), Fmt.dayShort(due.since)), style: t.bodySmall?.copyWith(color: cash.outText)),
          ),
        if (earlier.isNotEmpty)
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final h in earlier.take(30))
                  ListTile(
                    dense: true,
                    title: Text([Fmt.dayShort(h.at), h.doctorName].join(texts.comma)),
                    subtitle: Text(h.services, maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(Fmt.money(h.charged), style: moneyStyle(t.bodyMedium)),
                        if (h.owing) Text(clinicWords.owedAmount(Fmt.money(h.owed)), style: t.labelSmall?.copyWith(color: cash.outText)),
                      ],
                    ),
                    onTap: () => onOpen == null ? openVisitPage(context, h.id) : onOpen!(h.id),
                  ),
              ],
            ),
          ),
        if (edit) ...[
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
              onPressed: () => _delete(context, v),
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: Text(clinicWords.visitDelete),
            ),
          ),
        ],
      ],
    );
  }
}
