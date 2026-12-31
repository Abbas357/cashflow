import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_router.dart';
import '../../l10n/shared_texts.dart';
import '../../services/cloud_sync.dart';
import '../../services/notifier.dart';
import '../../state/settings_controller.dart';
import '../navigation/profile_footer.dart';
import '../widgets/common.dart';
import '../widgets/google_button.dart';
import 'invite_widgets.dart';

class JoinPage extends StatefulWidget {
  final String code;

  const JoinPage({super.key, required this.code});

  @override
  State<JoinPage> createState() => _JoinPageState();
}

class _JoinPageState extends State<JoinPage> {
  Future<CodeDetails?>? _details;
  bool _joining = false;

  String? get _code => inviteCodeFrom(widget.code);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cloud = context.watch<CloudSync?>();
    if (_details == null && cloud != null && cloud.signedIn && _code != null) {
      _details = cloud.codeDetails(_code!);
    }
  }

  Future<void> _signIn(CloudSync cloud) async {
    await context.read<SettingsController>().setPendingJoin(_code);
    if (mounted) await signInWithGoogle(context, cloud);
  }

  Future<void> _join(CloudSync cloud, CodeDetails d) async {
    setState(() => _joining = true);
    try {
      final id = await cloud.joinWithCode(_code!);
      await Notifier.requestPermission();
      if (!mounted) return;
      toast(context, texts.inviteJoined(d.accountName));
      await openAccount(context, id);
    } catch (_) {
      if (!mounted) return;
      setState(() => _joining = false);
      toast(context, texts.joinFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cloud = context.watch<CloudSync?>();

    Widget message(IconData icon, String title, String text, [Widget? action]) =>
        EmptyState(icon: icon, title: title, message: text, action: action);

    final Widget body;
    if (_code == null) {
      body = message(Icons.qr_code_2_rounded, texts.joinNoInvite, texts.joinNoInviteText);
    } else if (cloud == null || !cloud.available) {
      body = message(Icons.cloud_off_outlined, texts.joinNotSetUp, texts.joinNotSetUpText);
    } else if (!cloud.signedIn) {
      body = message(
        Icons.group_add_outlined,
        texts.joinInvited,
        texts.joinInvitedText,
        SizedBox(width: 280, child: GoogleButton(onPressed: () => _signIn(cloud))),
      );
    } else {
      body = FutureBuilder<CodeDetails?>(
        future: _details,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final d = snap.data;
          if (snap.hasError) {
            return message(Icons.cloud_off_outlined, texts.noConnection, texts.joinOffline);
          }
          if (d == null) {
            return message(Icons.link_off_rounded, texts.joinNotFound, texts.joinNotFoundText);
          }
          if (d.alreadyMember) {
            return message(
              Icons.check_circle_outline_rounded,
              texts.joinAlready(d.accountName),
              texts.joinAlreadyText,
              FilledButton(onPressed: () => openAccount(context, d.accountId), child: Text(texts.openIt)),
            );
          }
          if (!d.usable) {
            return message(Icons.timer_off_outlined, texts.joinEnded, d.invitedBy.isEmpty ? texts.joinEndedTextOwner : texts.joinEndedText(d.invitedBy));
          }
          final who = d.invitedBy.isEmpty ? texts.someone : d.invitedBy;
          return message(
            Icons.group_add_outlined,
            texts.joinTitle(d.accountName),
            d.role.canEdit ? texts.joinTextEditor(who) : texts.joinTextViewer(who),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(onPressed: _joining ? null : () => context.go(Routes.home), child: Text(texts.notNow)),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: _joining ? null : () => _join(cloud, d),
                  child: Text(_joining ? texts.joining : texts.accept),
                ),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(appBar: AppBar(title: Text(texts.invitation)), body: body);
  }
}
