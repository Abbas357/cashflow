import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/config/cloud_config.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/shared_texts.dart';
import '../../services/cloud_sync.dart';
import '../../state/app_lock.dart';
import '../../state/settings_controller.dart';
import '../widgets/common.dart';
import '../widgets/google_button.dart';

class ProfileFooter extends StatelessWidget {
  final bool collapsed;
  final VoidCallback? onOpen;

  const ProfileFooter({super.key, this.collapsed = false, this.onOpen});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsController>();
    final cloud = context.watch<CloudSync?>();
    final t = Theme.of(context).textTheme;
    final account = cloud != null && cloud.signedIn ? cloud : null;
    final name = account?.name ?? (s.name.isEmpty ? texts.you : s.name);
    final status = account == null ? texts.syncOffline : _status(account);
    final avatar = _Avatar(name: name, photo: account?.avatarUrl);

    void settings() {
      onOpen?.call();
      context.go(Routes.settings);
    }

    if (collapsed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Builder(
            builder: (context) => Tooltip(
              message: texts.labelled(name, status),
              child: IconButton(
                onPressed: account == null ? settings : () => _accountMenu(context, account),
                icon: avatar,
              ),
            ),
          ),
          if (cloud != null && account == null)
            Tooltip(
              message: texts.continueWithGoogle,
              child: IconButton(
                onPressed: () => signInWithGoogle(context, cloud),
                icon: cloud.signingIn
                    ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const GoogleLogo(size: 20),
              ),
            ),
        ],
      );
    }

    final who = Builder(
      builder: (context) => InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: account == null ? settings : () => _accountMenu(context, account),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              avatar,
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                    Text(status, style: t.labelSmall, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (account != null) _SyncIcon(account),
            ],
          ),
        ),
      ),
    );

    if (cloud == null || account != null) return who;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        who,
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
          child: GoogleButton(onPressed: () => signInWithGoogle(context, cloud)),
        ),
      ],
    );
  }

  static String _status(CloudSync c) => switch (c.status) {
    SyncState.syncing => texts.syncRunning,
    SyncState.offline =>
      c.pending > 0 ? texts.syncOfflineWaiting(c.pending) : texts.syncOffline,
    SyncState.failed => texts.syncPaused,
    _ => c.pending > 0 ? texts.syncToSend(c.pending) : texts.syncDone,
  };

  Future<void> _accountMenu(BuildContext context, CloudSync cloud) async {
    final box = context.findRenderObject()! as RenderBox;
    final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
    final at = box.localToGlobal(Offset.zero, ancestor: overlay);
    final t = Theme.of(context).textTheme;
    final problem = cloud.status == SyncState.failed || cloud.status == SyncState.offline ? cloud.error : null;

    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(at.dx, at.dy, box.size.width, 0),
        Offset.zero & overlay.size,
      ),
      constraints: const BoxConstraints(minWidth: 240, maxWidth: 300),
      items: [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(cloud.name, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              if (cloud.email != null) Text(cloud.email!, style: t.bodySmall),
              if (problem != null) ...[
                const SizedBox(height: 6),
                Text(problem, style: t.bodySmall, maxLines: 3, overflow: TextOverflow.ellipsis),
              ],
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'sync',
          height: menuRowHeight,
          child: MoreRow(leading: const Icon(Icons.sync_rounded), title: Text(texts.syncNow)),
        ),
        PopupMenuItem(
          value: 'settings',
          height: menuRowHeight,
          child: MoreRow(leading: const Icon(Icons.settings_outlined), title: Text(texts.settings)),
        ),
        PopupMenuItem(
          value: 'out',
          height: menuRowHeight,
          child: MoreRow(leading: const Icon(Icons.logout_rounded), title: Text(texts.signOut)),
        ),
        PopupMenuItem(
          value: 'delete',
          height: menuRowHeight,
          child: MoreRow(
            leading: const Icon(Icons.person_remove_outlined, color: AppTheme.errorColor),
            title: Text(texts.deleteAccount, style: const TextStyle(color: AppTheme.errorColor)),
          ),
        ),
      ],
    );
    if (!context.mounted) return;
    switch (choice) {
      case 'sync':
        await cloud.sync();
      case 'settings':
        onOpen?.call();
        context.go(Routes.settings);
      case 'delete':
        onOpen?.call();
        context.go(Routes.deleteAccount);
      case 'out':
        final waiting = cloud.pending;

        final lock = context.read<AppLock?>();
        final unlocks = lock != null && lock.settings.lock.on && !lock.phoneOpens;
        final ok = await confirm(
          context,
          title: texts.signOutTitle,
          message: [
            texts.signOutText,
            if (waiting > 0) texts.signOutLost(waiting),
            if (unlocks) texts.signOutLock,
          ].join(' '),
          confirmLabel: texts.signOut,
          destructive: waiting > 0,
        );
        if (ok) await cloud.signOut();
    }
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  final String? photo;

  const _Avatar({required this.name, this.photo});

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 15,
    backgroundColor: AppTheme.brandColor,
    foregroundColor: Colors.white,
    foregroundImage: photo == null ? null : NetworkImage(photo!),
    onForegroundImageError: photo == null ? null : (_, _) {},
    child: Text(
      name.isEmpty ? '?' : name[0].toUpperCase(),
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
    ),
  );
}

class _SyncIcon extends StatelessWidget {
  final CloudSync cloud;

  const _SyncIcon(this.cloud);

  @override
  Widget build(BuildContext context) {
    final muted = context.cash.muted;
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: switch (cloud.status) {
        SyncState.syncing => SizedBox.square(
          dimension: 14,
          child: CircularProgressIndicator(strokeWidth: 2, color: muted),
        ),
        SyncState.offline => Icon(Icons.cloud_off_outlined, size: 18, color: muted),
        SyncState.failed => Icon(Icons.sync_problem_rounded, size: 18, color: context.cash.outText),
        _ => Icon(Icons.cloud_done_outlined, size: 18, color: Theme.of(context).colorScheme.primary),
      },
    );
  }
}

Future<void> signInWithGoogle(BuildContext context, CloudSync cloud) async {
  if (!cloud.available) {
    toast(context, texts.signInNotSetUp);
    return;
  }
  if (!CloudConfig.signInSupported) {
    toast(context, texts.signInNotOnDesktop);
    return;
  }
  try {
    await cloud.signIn();
  } catch (_) {
    if (context.mounted) toast(context, texts.signInFailed);
  }
}
