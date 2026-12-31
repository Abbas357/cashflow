import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../services/cloud_sync.dart';
import '../../services/notifier.dart';
import '../../state/ledger_controller.dart';
import '../navigation/profile_footer.dart';
import '../sharing/invite_widgets.dart';
import '../widgets/common.dart';
import '../widgets/google_button.dart';

Future<void> openSharing(BuildContext context, Account account) async {
  final cloud = context.read<CloudSync?>();
  if (cloud != null && cloud.signedIn) {
    await openAdaptive(context, SharingPage(account: account));
    return;
  }
  await showDialog<void>(
    context: context,
    builder: (ctx) {
      final t = Theme.of(ctx).textTheme;
      return AlertDialog(
        icon: const Icon(Icons.group_add_outlined),
        title: Text(texts.shareConnect),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                texts.shareOffline(account.name),
                style: t.bodyMedium,
              ),
              if (cloud != null) ...[
                const SizedBox(height: 16),
                GoogleButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    signInWithGoogle(context, cloud);
                  },
                ),
              ],
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(texts.notNow))],
      );
    },
  );
}

class SharingPage extends StatefulWidget {
  final Account account;

  const SharingPage({super.key, required this.account});

  @override
  State<SharingPage> createState() => _SharingPageState();
}

class _SharingPageState extends State<SharingPage> {
  static final _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _email = TextEditingController();
  AccountRole _role = AccountRole.editor;
  String? _emailError;
  List<AccountMember>? _members;
  Map<String, (int, DateTime?)> _entries = const {};
  int? _seen;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  /// Someone joined, left or got another role: the page follows.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final revision = Provider.of<LedgerController>(context).revision;
    if (revision == _seen) return;
    _seen = revision;
    _load();
  }

  /// Who may see or edit is not left waiting like an entry is.
  void _send() => unawaited(context.read<CloudSync?>()?.syncNow());

  Future<void> _load() async {
    final repo = context.read<LedgerController>().repo;
    final m = await repo.members(widget.account.id);
    final e = await repo.entriesBy(widget.account.id);
    if (mounted) {
      setState(() {
        _members = m;
        _entries = e;
      });
    }
  }

  Future<void> _invite(CloudSync cloud) async {
    final address = _email.text.trim().toLowerCase();
    String? problem;
    if (!_emailShape.hasMatch(address)) {
      problem = texts.shareEmailWrong;
    } else if (address == cloud.email?.toLowerCase()) {
      problem = texts.shareEmailOwn;
    } else if (_members!.any((m) => m.email == address && m.status == MemberStatus.active)) {
      problem = texts.shareEmailHas;
    }
    setState(() => _emailError = problem);
    if (problem != null) return;

    final ledger = context.read<LedgerController>();
    await ledger.repo.inviteByEmail(accountId: widget.account.id, email: address, role: _role);
    await ledger.changed();
    _send();
    _email.clear();
    await _load();
    // So they hear when the other side adds entries.
    await Notifier.requestPermission();
    if (mounted) {
      toast(context, texts.invitationSent(address));
    }
  }

  Future<void> _setRole(AccountMember m, AccountRole role) async {
    final ledger = context.read<LedgerController>();
    await ledger.repo.setMemberRole(m.id, role);
    await ledger.changed();
    _send();
    await _load();
  }

  Future<void> _remove(AccountMember m) async {
    final ok = await confirm(
      context,
      title: m.isPending ? texts.invitationCancelTitle(m.label) : texts.memberRemoveTitle(m.label),
      message: m.isPending
          ? texts.invitationCancelText
          : texts.memberRemoveText(widget.account.name),
      confirmLabel: m.isPending ? texts.invitationCancel : texts.remove,
    );
    if (!ok || !mounted) return;
    final ledger = context.read<LedgerController>();
    await ledger.repo.removeMember(m);
    await ledger.changed();
    _send();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final c = context.cash;
    final cloud = context.watch<CloudSync?>();
    final signedIn = cloud?.signedIn ?? false;
    final canManage = widget.account.role.canManage;
    final members = _members;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(texts.shareAccount),
            Text(widget.account.name, style: t.labelSmall),
          ],
        ),
      ),
      body: members == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16).clearOfSystemBars(context),
              children: [
                if (!signedIn) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          texts.shareSignIn,
                          style: t.bodyMedium,
                        ),
                        if (cloud != null) ...[
                          const SizedBox(height: 12),
                          GoogleButton(onPressed: () => signInWithGoogle(context, cloud)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ] else if (canManage) ...[
                  Text(texts.inviteSomeone, style: t.titleMedium),
                  const SizedBox(height: 10),
                  SegmentedButton<AccountRole>(
                    segments: [
                      ButtonSegment(value: AccountRole.editor, icon: const Icon(Icons.edit_outlined), label: Text(texts.roleEditor)),
                      ButtonSegment(value: AccountRole.viewer, icon: const Icon(Icons.visibility_outlined), label: Text(texts.viewOnly)),
                    ],
                    selected: {_role},
                    onSelectionChanged: (v) => setState(() => _role = v.first),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _invite(cloud!),
                    onChanged: (_) {
                      if (_emailError != null) setState(() => _emailError = null);
                    },
                    decoration: InputDecoration(
                      labelText: texts.inviteEmail,
                      hintText: texts.emailExample,
                      prefixIcon: const Icon(Icons.alternate_email_rounded),
                      errorText: _emailError,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => _invite(cloud!),
                    icon: const Icon(Icons.send_rounded),
                    label: Text(texts.invitationSend),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => showInviteQr(context, widget.account, _role),
                    icon: const Icon(Icons.qr_code_2_rounded),
                    label: Text(texts.inviteShowQr),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    texts.inviteHow,
                    style: t.bodySmall,
                  ),
                  const SizedBox(height: 24),
                ],
                Text(texts.people, style: t.titleMedium),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < members.length; i++) ...[
                        if (i > 0) Divider(height: 1, indent: 72, color: c.hairline),
                        _MemberTile(
                          member: members[i],
                          entries: _entries[members[i].userId],
                          canManage: canManage && members[i].role != AccountRole.owner,
                          onRole: (r) => _setRole(members[i], r),
                          onRemove: () => _remove(members[i]),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(texts.roleHelp, style: t.titleSmall),
                const SizedBox(height: 8),
                _RoleHelp(
                  icon: Icons.edit_outlined,
                  title: texts.roleEditor,
                  text: texts.roleEditorText,
                ),
                _RoleHelp(
                  icon: Icons.visibility_outlined,
                  title: texts.viewOnly,
                  text: texts.roleViewerText,
                ),
              ],
            ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  final AccountMember member;
  final (int, DateTime?)? entries;
  final bool canManage;
  final ValueChanged<AccountRole> onRole;
  final VoidCallback onRemove;

  const _MemberTile({
    required this.member,
    required this.entries,
    required this.canManage,
    required this.onRole,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final name = member.label;
    final n = entries?.$1 ?? 0;
    final status = switch (member.status) {
      MemberStatus.pending => texts.memberPending,
      MemberStatus.declined => texts.memberDeclined,
      MemberStatus.active => n == 0
          ? texts.noEntriesYet
          : entries!.$2 == null
          ? texts.entryCount(n)
          : texts.memberEntriesLast(n, Fmt.dayShort(entries!.$2!)),
    };
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: member.role == AccountRole.owner
            ? AppTheme.brandColor
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        foregroundColor: member.role == AccountRole.owner ? Colors.white : null,
        child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
      ),
      title: Text(name),
      subtitle: Text(
        [if (member.email.isNotEmpty && member.email != name) member.email, status].join('\n'),
        style: t.bodySmall,
      ),
      trailing: canManage
          ? PopupMenuButton<String>(
              tooltip: texts.memberChange,
              onSelected: (v) => v == 'remove' ? onRemove() : onRole(AccountRole.parse(v)),
              itemBuilder: (_) => [
                CheckedPopupMenuItem(
                  value: AccountRole.editor.name,
                  checked: member.role == AccountRole.editor,
                  child: Text(texts.roleEditor),
                ),
                CheckedPopupMenuItem(
                  value: AccountRole.viewer.name,
                  checked: member.role == AccountRole.viewer,
                  child: Text(texts.viewOnly),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'remove',
                  child: Text(
                    member.isPending ? texts.invitationCancel : texts.remove,
                    style: const TextStyle(color: AppTheme.errorColor),
                  ),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(member.role.label, style: t.labelLarge),
                    const Icon(Icons.arrow_drop_down_rounded),
                  ],
                ),
              ),
            )
          : Text(member.role.label, style: t.labelLarge),
    );
  }
}

class _RoleHelp extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _RoleHelp({required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: context.cash.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: marked(texts.roleMeans(mark(title), text), const TextStyle(fontWeight: FontWeight.w600)),
              ),
              style: t.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
