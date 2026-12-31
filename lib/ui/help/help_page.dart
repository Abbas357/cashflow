import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/brand.dart';
import '../../core/legal/privacy_policy.dart' show privacyEmails;
import '../../l10n/shared_texts.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/phone_info.dart';
import '../../data/models/account_type.dart';
import '../../services/how_to_videos.dart';
import '../../services/update_check.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../guide/guide_controller.dart';
import '../navigation/app_menu.dart';
import '../widgets/common.dart';
import 'how_to_use_page.dart';
import 'videos.dart';

/// Each question, and whether it is about a cash book only.
List<(String, String, bool)> get _faq => [
  (
    'Where is my data stored?',
    'On this device, in a private database. Your entries are not sent anywhere until you sign in with Google. '
        '${texts.usageNote}',
    false,
  ),
  (
    'What does the balance at the bottom mean?',
    'Total Cash In minus Total Cash Out for the period you are looking at. '
        'Each entry also shows the account balance just after it.',
    true,
  ),
  (
    'I deleted an entry by mistake.',
    'Tap Undo on the bar that shows right after. Later, tap the three dots at the top of the cash book and choose '
        'Recently deleted: an entry stays there for 30 days, and Put back returns it just as it was.',
    true,
  ),
  (
    'Can two people use the same account?',
    'Yes, once cloud sync is on. Share the account by their Gmail address or a QR code and choose whether they can edit or only view. '
        'They accept the invitation, then see every entry and change.',
    false,
  ),
  (
    'How do I delete my account?',
    'While signed in, open Settings and choose Delete account, or tap your name at the bottom of the menu. '
        'Your account, books and the Google details Cash Flow holds are removed from the cloud and this device for good.',
    false,
  ),
];

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  Future<void> _showAround(BuildContext context) async {
    if (await context.read<GuideController>().show()) {
      if (context.mounted) context.go(Routes.home);
    } else if (context.mounted) {
      toast(context, 'Could not open it. Check the connection and try again.');
    }
  }

  /// Opens their own email app. The last line says which version and phone it is about; they see it and can take it out.
  Future<void> _feedback(BuildContext context) async {
    final phone = await phoneInfo();
    final about = [
      'Cash Flow $appVersion',
      if (UpdateCheck.enabled) UpdateCheck.buildId.characters.take(7).string,
      if (kIsWeb) 'web' else if (phone.android.isNotEmpty) 'Android ${phone.android}' else defaultTargetPlatform.name,
      if (phone.model.isNotEmpty) phone.model,
    ].join(', ');
    final to = privacyEmails.join(',');
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(
          'mailto:$to?subject=${Uri.encodeComponent('Cash Flow feedback')}&body=${Uri.encodeComponent('\r\n\r\n$about')}',
        ),
      );
    } catch (_) {
      // Told below.
    }
    if (!opened && context.mounted) toast(context, 'Could not open an email app. Write to ${privacyEmails.first}.');
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final type = context.select<LedgerController, AccountType?>((l) => l.current?.type);
    final videos = context.select<SettingsController, Map<String, String>>((s) => s.howToVideos);
    final topics = type == null ? const <HelpTopic>[] : topicsFor(type);
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: PageBody(
        maxWidth: 680,
        children: [
          Center(
            child: Column(
              children: [
                const BrandMark(size: 72),
                const SizedBox(height: 12),
                Text('Cash Flow', style: t.headlineSmall),
                const SizedBox(height: 2),
                Text(texts.tagline, style: t.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text('Version $appVersion', style: t.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 20),
          for (final code in [?type?.name, generalVideo])
            if (videos.containsKey(code))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SectionCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(Icons.play_circle_outline_rounded),
                    title: Text(code == generalVideo ? 'General video' : 'Watch the video'),
                    subtitle: Text(
                      code == generalVideo ? 'The whole app and its account types' : 'How to use ${videoLabel(code)}',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => watchVideo(context, code),
                  ),
                ),
              ),
          if (videos.isNotEmpty) const SizedBox(height: 10),
          if (context.watch<GuideController?>()?.canShow ?? false) ...[
            SectionCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.assistant_direction_outlined),
                title: const Text('Show me around'),
                subtitle: Text('Leads you through a first entry in ${context.read<LedgerController>().current!.name}'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showAround(context),
              ),
            ),
            const SizedBox(height: 20),
          ],
          if (topics.isNotEmpty) ...[
            Text('Using ${type!.label}', style: t.titleMedium),
            const SizedBox(height: 8),
            for (final (i, topic) in topics.indexed) TopicCard(topic, open: i == 0),
            const SizedBox(height: 6),
          ],
          SectionCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(topics.isEmpty ? 'How to use the app' : 'Every topic in the guide'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(Routes.howToUse),
            ),
          ),
          const SizedBox(height: 10),
          SectionCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy policy'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(Routes.privacyPolicy),
            ),
          ),
          const SizedBox(height: 16),
          Text('Questions', style: t.titleMedium),
          const SizedBox(height: 8),
          for (final q in _faq)
            if (!q.$3 || (type?.cashBook ?? true))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(q.$1, style: t.titleSmall),
                      const SizedBox(height: 6),
                      Text(q.$2, style: t.bodyMedium),
                    ],
                  ),
                ),
              ),
          if (videos.isNotEmpty) AllVideos(videos.keys),
          const SizedBox(height: 10),
          SectionCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.mail_outline_rounded),
              title: const Text('Send feedback'),
              subtitle: const Text('Opens your own email app'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _feedback(context),
            ),
          ),
        ],
      ),
    );
  }
}
