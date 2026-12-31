import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/help_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/settings_controller.dart';
import '../widgets/common.dart';
import 'how_to_use_page.dart';
import 'video_frame_io.dart' if (dart.library.js_interop) 'video_frame_web.dart';
import 'videos.dart';

// Its texts come in the same download as the page (lib/ui/parts.dart).
export '../../l10n/help_texts.dart' show helpTexts;

/// The video [code], played inside the app by YouTube's own player. Nothing is asked of YouTube before this page opens.
class VideoPage extends StatefulWidget {
  final String code;

  const VideoPage(this.code, {super.key});

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  /// Null while that is being found out.
  bool? _online;

  @override
  void initState() {
    super.initState();
    _look();
  }

  Future<void> _look() async {
    if (_online != null) setState(() => _online = null);
    final on = await online();
    if (mounted) setState(() => _online = on);
  }

  @override
  Widget build(BuildContext context) {
    final id = context.select<SettingsController, String?>((s) => s.howToVideos[widget.code]);
    final title = helpWords.howToUse(videoLabel(widget.code));
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: switch ((id, _online)) {
        (null, _) => _NoVideo(widget.code, helpWords.videoMissing),
        (_, null) => const Center(child: CircularProgressIndicator()),
        (_, false) => _NoVideo(widget.code, helpWords.videoOffline, onRetry: _look),
        (final id?, true) => _Player(id, title: title),
      },
    );
  }
}

class _Player extends StatelessWidget {
  final String id;
  final String title;

  const _Player(this.id, {required this.title});

  @override
  Widget build(BuildContext context) {
    final note = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Text(
            helpWords.videoVoice,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          TextButton.icon(
            onPressed: () => openInYouTube(id),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: Text(helpWords.videoYouTube),
          ),
        ],
      ),
    );
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, box) {
          // A phone on its side has no height to spare under the video.
          final beside = box.maxHeight < 420 && box.maxWidth > box.maxHeight;
          return Flex(
            direction: beside ? Axis.horizontal : Axis.vertical,
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 9 / 16,
                    child: ColoredBox(
                      color: Colors.black,
                      child: VideoFrame(
                        Uri.https('www.youtube-nocookie.com', '/embed/$id', {
                          'autoplay': '1',
                          'playsinline': '1',
                          'rel': '0',
                          'enablejsapi': '1',
                        }),
                        key: ValueKey(id),
                        title: title,
                      ),
                    ),
                  ),
                ),
              ),
              beside ? SizedBox(width: 220, child: note) : note,
            ],
          );
        },
      ),
    );
  }
}

/// The written help stands in for a video that cannot be shown.
class _NoVideo extends StatelessWidget {
  final String code;
  final String why;
  final VoidCallback? onRetry;

  const _NoVideo(this.code, this.why, {this.onRetry});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return PageBody(
      maxWidth: 680,
      children: [
        const SizedBox(height: 8),
        Icon(onRetry == null ? Icons.videocam_off_outlined : Icons.cloud_off_outlined, size: 32, color: context.cash.muted),
        const SizedBox(height: 10),
        Text(why, style: t.bodyMedium, textAlign: TextAlign.center),
        if (onRetry != null) ...[
          const SizedBox(height: 12),
          Center(
            child: FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(texts.tryAgain),
            ),
          ),
        ],
        const SizedBox(height: 24),
        for (final (i, topic) in topicsFor(videoType(code)).indexed) TopicCard(topic, open: i == 0),
      ],
    );
  }
}
