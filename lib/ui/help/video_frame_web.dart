import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import '../../core/routing/app_router.dart';
import 'videos.dart';

Future<bool> online() async => web.window.navigator.onLine;

/// YouTube's own player, for the video at [address].
class VideoFrame extends StatefulWidget {
  final Uri address;
  final String title;

  const VideoFrame(this.address, {super.key, required this.title});

  @override
  State<VideoFrame> createState() => _VideoFrameState();
}

class _VideoFrameState extends State<VideoFrame> {
  web.HTMLIFrameElement? _frame;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    pageCovered.addListener(_letGo);
    // Open in YouTube starts it again in a tab of its own: without this both are heard.
    _life = AppLifecycleListener(onHide: _pause);
  }

  @override
  void dispose() {
    _life.dispose();
    pageCovered.removeListener(_letGo);
    super.dispose();
  }

  void _pause() => _frame?.contentWindow?.postMessage(pauseCommand.toJS, '*'.toJS);

  /// The frame takes every press in its place, also one on a dialog drawn over it.
  void _letGo() => _frame?.style.pointerEvents = pageCovered.value ? 'none' : 'auto';

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    tagName: 'iframe',
    onElementCreated: (element) {
      final frame = _frame = element as web.HTMLIFrameElement;
      frame.style.border = '0';
      frame
        ..title = widget.title
        ..allow = 'autoplay; encrypted-media; fullscreen; picture-in-picture; web-share'
        ..allowFullscreen = true
        // YouTube shows "Error 153" to a page that does not say which site it is on.
        ..referrerPolicy = 'strict-origin-when-cross-origin'
        ..src = '${widget.address}';
      _letGo();
    },
  );
}
