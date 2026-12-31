import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routing/app_router.dart';
import '../../data/models/account_type.dart';
import '../../l10n/help_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/how_to_videos.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../accounts/type_icon.dart';

/// The app itself, then the types as the Add account grid shows them.
final videoCodes = [
  generalVideo,
  for (final section in AccountSection.values)
    for (final type in AccountType.values)
      if (type.section == section) type.name,
];

AccountType? videoType(String code) => AccountType.values.asNameMap()[code];

String videoLabel(String code) => videoType(code)?.label ?? 'Cash Flow';

Future<void> openInYouTube(String id) =>
    launchUrl(Uri.https('www.youtube.com', '/watch', {'v': id}), mode: LaunchMode.externalApplication);

/// What the player takes from the page around it, with `enablejsapi=1` in its address.
const pauseCommand = '{"event":"command","func":"pauseVideo","args":""}';

/// Computer apps have no player, so there the browser shows it.
void watchVideo(BuildContext context, String code, {bool push = true}) {
  final plays = kIsWeb || const {TargetPlatform.android, TargetPlatform.iOS}.contains(defaultTargetPlatform);
  if (!plays) {
    openInYouTube(context.read<SettingsController>().howToVideos[code]!);
  } else if (push) {
    context.push(Routes.video(code));
  } else {
    context.go(Routes.video(code));
  }
}

/// The video of the open account's type, or nothing while that has no address.
class WatchVideoButton extends StatelessWidget {
  const WatchVideoButton({super.key});

  @override
  Widget build(BuildContext context) {
    final code = context.select<LedgerController, String?>((l) => l.current?.type?.name);
    final there = context.select<SettingsController, bool>((s) => s.howToVideos.containsKey(code));
    if (!there) return const SizedBox.shrink();
    return TextButton.icon(
      onPressed: () => watchVideo(context, code!, push: false),
      icon: const Icon(Icons.play_circle_outline_rounded, size: 20),
      label: Text(texts.videoWatch),
    );
  }
}

/// All the videos that have an address, opened by a tap.
class AllVideos extends StatelessWidget {
  final Iterable<String> there;
  const AllVideos(this.there, {super.key});

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      leading: Icon(Icons.video_library_outlined, color: Theme.of(context).colorScheme.primary),
      title: Text(helpWords.videoAll, style: Theme.of(context).textTheme.titleMedium),
      childrenPadding: const EdgeInsets.only(bottom: 8),
      children: [
        for (final code in videoCodes)
          if (there.contains(code))
            ListTile(
              leading: code == generalVideo
                  ? const SizedBox.square(dimension: 28, child: Icon(Icons.play_circle_outline_rounded))
                  : TypeIcon(videoType(code), size: 28),
              title: Text(videoLabel(code)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => watchVideo(context, code),
            ),
      ],
    ),
  );
}
