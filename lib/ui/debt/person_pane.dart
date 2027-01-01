import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/debt_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/debts.dart';
import '../../state/how_to_pay.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../people/person_fields.dart';
import '../people/send_reminder.dart';
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';
import 'debt_form.dart';
import 'debt_widgets.dart';

class PersonPage extends StatelessWidget {
  final String personId;

  const PersonPage({super.key, required this.personId});

  @override
  Widget build(BuildContext context) {
    final debt = context.select<LedgerController, PersonDebt?>((l) => l.debts.person(personId));
    return Scaffold(
      appBar: AppBar(title: Text(debt?.person.name ?? texts.person)),
      body: PersonPane(personId: personId, onGone: () => Navigator.maybePop(context)),
    );
  }
}

/// With [pay] while they are the one who owes.
String debtReminderMessage(PersonDebt debt, String from, {PayDetails? pay}) {
  final due = debt.nextDue;
  // Kept on one line where the message wraps.
  final sum = Fmt.money(debt.balance.abs()).replaceAll(' ', '\u00a0');
  final name = debt.person.name;
  final String text;
  if (due == null) {
    text = debtWords.reminderNoDate(name, sum);
  } else if (daysBetween(DateTime.now(), due) < 0) {
    text = debtWords.reminderWasDue(name, sum, Fmt.dayShort(due));
  } else {
    text = debtWords.reminderIsDue(name, sum, Fmt.dayShort(due));
  }
  final sign = from.trim().isEmpty || from == namelessYou ? '' : '\n${from.trim()}';
  return withHowToPay('$text$sign', debt.theyOwe ? pay : null);
}

class PersonPane extends StatelessWidget {
  final String personId;

  final VoidCallback? onGone;

  const PersonPane({super.key, required this.personId, this.onGone});

  Future<void> _edit(BuildContext context, Person person) async {
    final ledger = context.read<LedgerController>();
    final changed = await editPerson(context, person, emailHelp: debtEmailHelp);
    if (changed != null) await ledger.updatePerson(changed);
  }

  Future<void> _delete(BuildContext context, PersonDebt debt) async {
    final ledger = context.read<LedgerController>();
    final n = debt.entries.length;
    final ok = await confirm(
      context,
      title: texts.memberRemoveTitle(debt.person.name),
      message: n == 0
          ? debtWords.personRemoveText
          : debtWords.personRemoveLines(n),
    );
    if (!ok) return;
    await ledger.deletePerson(debt.person);
    onGone?.call();
  }

  @override
  Widget build(BuildContext context) {
    final (book, canEdit) = context.select<LedgerController, (DebtBook, bool)>((l) => (l.debts, l.canEditDebts));
    final debt = book.person(personId);
    if (debt == null) {
      return EmptyState(
        icon: Icons.person_off_outlined,
        title: texts.notHereNow,
        message: debtWords.personGoneText,
      );
    }
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final colors = debtColors(context);
    final person = debt.person;
    final lines = debt.entries.reversed.toList();
    final side = context.isPhone ? 16.0 : 24.0;
    final contact = [person.phone, person.email].where((s) => s.isNotEmpty).join('  ·  ');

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
                    DebtAvatar(debt, radius: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(person.name, style: t.titleLarge, overflow: TextOverflow.ellipsis),
                          if (contact.isNotEmpty) Text(contact, style: t.bodySmall, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    if (canEdit)
                      PopupMenuButton<String>(
                        tooltip: texts.options,
                        onSelected: (v) => v == 'edit' ? _edit(context, person) : _delete(context, debt),
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'edit', child: Text(debtWords.personEdit)),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(debtWords.personRemove, style: const TextStyle(color: AppTheme.errorColor)),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: OwedAmount(debt, style: t.headlineMedium, align: CrossAxisAlignment.start)),
                    DueChip(debt),
                  ],
                ),
                if (debt.nextDue != null) ...[
                  const SizedBox(height: 6),
                  Text(debtWords.personNextDue(Fmt.day(debt.nextDue!)), style: t.bodySmall),
                ],
                if (canEdit) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DebtButton(
                          label: debtWords.give,
                          icon: giveIcon,
                          color: colors.give,
                          height: 46,
                          onTap: () => openDebtForm(context, kind: DebtKind.give, person: person),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DebtButton(
                          label: debtWords.take,
                          icon: takeIcon,
                          color: colors.take,
                          height: 46,
                          onTap: () => openDebtForm(context, kind: DebtKind.take, person: person),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DebtButton(
                          label: debtWords.settle,
                          icon: settleIcon,
                          color: colors.settle,
                          height: 46,
                          onTap: debt.isSettled
                              ? null
                              : () => openDebtForm(context, kind: DebtKind.settle, person: person),
                        ),
                      ),
                    ],
                  ),
                ],
                if (debt.theyOwe) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      final settings = context.read<SettingsController>();
                      showSendReminder(
                        context,
                        person: person,
                        message: debtReminderMessage(
                          debt,
                          settings.displayName,
                          pay: context.read<LedgerController>().payOf(person.accountId),
                        ),
                      );
                    },
                    icon: const Icon(Icons.send_outlined, size: 18),
                    label: Text(texts.reminderSend),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(texts.history, style: t.titleMedium),
        ),
        if (lines.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(texts.nothingRecorded, style: t.bodyMedium, textAlign: TextAlign.center),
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
            debt: debt,
            onTap: canEdit ? () => openDebtForm(context, kind: e.kind, person: person, entry: e) : null,
          ),
        );
      },
    );
  }
}

class _Line extends StatelessWidget {
  final DebtEntry entry;
  final PersonDebt debt;
  final VoidCallback? onTap;

  const _Line({required this.entry, required this.debt, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final note = entry.note.trim();
    final lot = debt.lotOf(entry.id);
    final due = entry.dueOn;
    final now = DateTime.now();
    final isDebt = entry.kind != DebtKind.settle && (debt.isSettled || entry.isIn != debt.theyOwe);

    String? status;
    Color? statusColor;
    if (lot != null) {
      final left = due == null ? null : daysBetween(now, due);
      final part = lot.remaining < entry.amount - 0.005 ? texts.amountLeft(Fmt.money(lot.remaining)) : null;
      status = [
        if (due != null) (left! < 0 ? debtWords.lineWasDue : debtWords.lineDue)(Fmt.dayShort(due)),
        ?part,
      ].join('  ·  ');
      statusColor = debtStatusColor(
        context,
        left == null
            ? DebtStatus.open
            : left < 0
            ? DebtStatus.overdue
            : left <= 3
            ? DebtStatus.dueSoon
            : DebtStatus.open,
      );
      if (status.isEmpty) status = null;
    } else if (isDebt) {
      status = debtWords.lineDone;
      statusColor = c.inText;
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            EntryTypeIcon(isIn: entry.isIn, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.isEmpty ? entry.label : texts.withNote(entry.label, note),
                    style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(Fmt.dayShort(entry.occurredAt), style: t.bodySmall),
                  if (status != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        status,
                        style: t.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: statusColor),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AmountText(entry.amount, isIn: entry.isIn, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
