import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/fees_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/fee_controller.dart';
import '../widgets/common.dart';
import 'fee_dialogs.dart';
import 'fee_widgets.dart';
import 'member_form.dart';

Future<void> openGroups(BuildContext context) {
  final fees = context.read<FeeController>();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ChangeNotifierProvider.value(
        value: fees,
        child: Scaffold(appBar: AppBar(title: Text(feesWords.groups)), body: const GroupPane()),
      ),
    ),
  );
}

class GroupPane extends StatelessWidget {
  final String? groupId;
  final ValueChanged<String?>? onGroup;

  const GroupPane({super.key, this.groupId, this.onGroup});

  @override
  Widget build(BuildContext context) {
    final fees = context.watch<FeeController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final book = fees.book;
    final side = context.isPhone ? 12.0 : 14.0;
    final pick = onGroup;
    return ListView(
      padding: EdgeInsets.fromLTRB(side, 10, side, 16).clearOfSystemBars(context),
      children: [
        Row(
          children: [
            Expanded(child: Text(feesWords.groups, style: t.titleSmall?.copyWith(color: c.muted))),
            if (fees.canEdit)
              TextButton.icon(
                onPressed: () => openGroupForm(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(feesWords.groupNew),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (pick != null) ...[
                _GroupTile(
                  name: feesWords.membersAll,
                  detail: feesWords.groupsCount(book.groups.length),
                  members: [for (final m in book.members) if (!m.left) m],
                  selected: groupId == null,
                  onTap: () => pick(null),
                ),
                if (book.groups.isNotEmpty) Divider(height: 1, color: c.hairline),
              ],
              for (final (i, g) in book.groups.indexed) ...[
                if (i > 0) Divider(height: 1, indent: 60, color: c.hairline),
                _GroupTile(
                  name: g.name,
                  detail: groupTerms(context, g, book.feeNow(g.id)),
                  next: book.nextFee(g.id),
                  members: [for (final m in book.members) if (!m.left && m.group?.id == g.id) m],
                  selected: groupId == g.id,
                  onTap: pick != null ? () => pick(g.id) : () => openGroupForm(context, group: g),
                  menu: fees.canEdit ? _GroupMenu(group: g) : null,
                ),
              ],
            ],
          ),
        ),
        if (book.groups.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(feesWords.groupsNone, style: t.bodySmall?.copyWith(color: c.muted), textAlign: TextAlign.center),
          ),
      ],
    );
  }
}

class _GroupTile extends StatelessWidget {
  final String name;
  final String detail;
  final FeeChange? next;
  final List<MemberState> members;
  final bool selected;
  final VoidCallback onTap;
  final Widget? menu;

  const _GroupTile({
    required this.name,
    required this.detail,
    this.next,
    required this.members,
    required this.selected,
    required this.onTap,
    this.menu,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final scheme = Theme.of(context).colorScheme;
    final paying = [for (final m in members) if (m.started) m];
    final paid = paying.where((m) => m.status == DueStatus.paid).length;
    final late = members.where((m) => m.status == DueStatus.overdue).length;
    return Material(
      color: selected ? scheme.primary.withValues(alpha: 0.08) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 10, menu == null ? 12 : 0, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GroupBadge(name, selected: selected),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(detail, style: t.bodySmall?.copyWith(color: c.muted), maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (next != null)
                      Text(
                        feesWords.feeFrom(veiled(context, Fmt.money(next!.amount!)), Fmt.month(next!.fromMonth)),
                        style: t.bodySmall?.copyWith(color: scheme.primary),
                      ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: paying.isEmpty ? 0 : paid / paying.length,
                        minHeight: 5,
                        color: c.inText,
                        backgroundColor: c.hairline,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        feesWords.groupMembers(members.length),
                        if (paying.isNotEmpty) feesWords.groupPaid(paid),
                        if (late > 0) feesWords.groupLate(late),
                      ].join('  ·  '),
                      style: t.labelSmall?.copyWith(color: late > 0 ? c.outText : c.muted),
                    ),
                  ],
                ),
              ),
              ?menu,
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupMenu extends StatelessWidget {
  final FeeGroup group;

  const _GroupMenu({required this.group});

  Future<void> _act(BuildContext context, String action) async {
    final fees = context.read<FeeController>();
    switch (action) {
      case 'edit':
        await openGroupForm(context, group: group);
      case 'fee':
        await openGroupFee(context, group);
      case 'members':
        await openMemberForm(context, groupId: group.id);
      case 'charge':
        await openChargeForm(context, group: group);
      case 'delete':
        final ok = await confirm(context, title: texts.deleteTitle(group.name), message: feesWords.groupDeleteText);
        if (ok) await fees.deleteGroup(group);
    }
  }

  @override
  Widget build(BuildContext context) {
    final used = context.watch<FeeController>().book.used(group.id);
    return PopupMenuButton<String>(
      tooltip: feesWords.groupOptions,
      onSelected: (v) => _act(context, v),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'edit', child: Text(feesWords.groupEdit)),
        PopupMenuItem(value: 'fee', child: Text(feesWords.changeFee)),
        PopupMenuItem(value: 'members', child: Text(feesWords.addMembers)),
        if (used) PopupMenuItem(value: 'charge', child: Text(feesWords.chargeEveryone)),
        PopupMenuItem(
          value: 'delete',
          enabled: !used,
          child: Text(
            used ? feesWords.groupDeleteHasMembers : feesWords.groupDelete,
            style: TextStyle(color: used ? null : AppTheme.errorColor),
          ),
        ),
      ],
    );
  }
}
