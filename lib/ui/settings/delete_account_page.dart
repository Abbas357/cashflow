import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/config/cloud_config.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/shared_texts.dart';
import '../../services/cloud_sync.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../entry/attachments.dart';
import '../navigation/profile_footer.dart';
import '../widgets/common.dart';
import '../widgets/google_button.dart';

/// As Google Play requires. Also reached from the public page in `web/delete-account`, which works without the app installed.
class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final _typed = TextEditingController();
  late final Future<List<String>> _shared = context.read<LedgerController>().repo.sharedAccountNames();
  bool _deleting = false;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _signIn(CloudSync cloud) async {
    await context.read<SettingsController>().setPendingDeleteAccount(true);
    if (mounted) await signInWithGoogle(context, cloud);
  }

  Future<void> _delete(CloudSync cloud) async {
    setState(() => _deleting = true);
    try {
      await cloud.deleteAccount();
      await Attachments.deleteAll();
      if (!mounted) return;
      toast(context, texts.deleteAccountDone);
      context.go(Routes.home);
    } catch (_) {
      if (!mounted) return;
      setState(() => _deleting = false);
      toast(context, texts.deleteAccountFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cloud = context.watch<CloudSync?>();
    final Widget body;
    if (cloud != null && (cloud.signedIn || _deleting)) {
      body = _confirmation(context, cloud);
    } else if (cloud == null || !cloud.available || !CloudConfig.signInSupported) {
      body = EmptyState(
        icon: Icons.cloud_off_outlined,
        title: texts.deleteAccountNotHere,
        message: texts.deleteAccountNotHereText,
      );
    } else {
      body = EmptyState(
        icon: Icons.person_remove_outlined,
        title: texts.deleteAccountSignIn,
        message: texts.deleteAccountSignInText,
        action: SizedBox(width: 280, child: GoogleButton(onPressed: () => _signIn(cloud))),
      );
    }
    return Scaffold(appBar: AppBar(title: Text(texts.deleteAccount)), body: body);
  }

  Widget _confirmation(BuildContext context, CloudSync cloud) {
    final t = Theme.of(context).textTheme;
    return PageBody(
      maxWidth: 680,
      children: [
        Text(
          texts.deleteAccountText(cloud.email ?? cloud.name),
          style: t.titleMedium,
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: texts.deleteAccountWhat,
          child: _Points([
            texts.deleteAccountWhatBooks,
            texts.deleteAccountWhatGoogle,
            texts.deleteAccountWhatProfile,
            texts.deleteAccountWhatShared,
          ]),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<String>>(
          future: _shared,
          builder: (context, snap) {
            final names = snap.data ?? const <String>[];
            if (names.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SectionCard(
                title: texts.deleteAccountOthers,
                child: Text(
                  texts.deleteAccountOthersText(names.join(texts.comma)),
                  style: t.bodyMedium,
                ),
              ),
            );
          },
        ),
        SectionCard(
          title: texts.deleteAccountStays,
          child: _Points([
            texts.deleteAccountStaysEntries,
            texts.deleteAccountStaysGoogle,
            texts.deleteAccountStaysCopy,
          ]),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: _deleting ? null : () => context.push(Routes.backup),
            icon: const Icon(Icons.save_alt_rounded),
            label: Text(texts.deleteAccountBackup),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _typed,
          enabled: !_deleting,
          autocorrect: false,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(labelText: texts.deleteAccountConfirm(texts.deleteWord)),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.errorColor,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: _deleting || _typed.text.trim().toUpperCase() != texts.deleteWord.toUpperCase() ? null : () => _delete(cloud),
          icon: const Icon(Icons.delete_forever_outlined),
          label: Text(_deleting ? texts.deleting : texts.deleteAccountButton),
        ),
      ],
    );
  }
}

class _Points extends StatelessWidget {
  final List<String> points;

  const _Points(this.points);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final p in points)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: t.bodyMedium),
                Expanded(child: Text(p, style: t.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}
