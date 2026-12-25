import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
// Both are the halves webview_flutter is made of and always come with it.
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_android/webview_flutter_android.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../core/config/cloud_config.dart';
import 'videos.dart';

Future<bool> online() async {
  try {
    return (await InternetAddress.lookup('www.youtube-nocookie.com').timeout(const Duration(seconds: 6))).isNotEmpty;
  } catch (_) {
    return false;
  }
}

/// YouTube's own player, for the video at [address].
class VideoFrame extends StatefulWidget {
  final Uri address;
  final String title;

  const VideoFrame(this.address, {super.key, required this.title});

  @override
  State<VideoFrame> createState() => _VideoFrameState();
}

class _VideoFrameState extends State<VideoFrame> {
  /// YouTube shows "Error 153" to a page that does not say which site it is on, and a page made here says nothing by itself.
  static const _site = CloudConfig.webAppUrl;

  static final _blank = Uri.parse('about:blank');

  late final WebViewController _view;
  late final AppLifecycleListener _life;
  Route<void>? _full;

  @override
  void initState() {
    super.initState();
    _view =
        WebViewController.fromPlatformCreationParams(
            WebViewPlatform.instance is WebKitWebViewPlatform
                ? WebKitWebViewControllerCreationParams(
                    allowsInlineMediaPlayback: true,
                    mediaTypesRequiringUserAction: const {},
                  )
                : const PlatformWebViewControllerCreationParams(),
          )
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(Colors.black)
          ..setNavigationDelegate(NavigationDelegate(onNavigationRequest: _onLink));
    if (_view.platform case final AndroidWebViewController android) {
      android
        ..setMediaPlaybackRequiresUserGesture(false)
        ..setCustomWidgetCallbacks(onShowCustomWidget: _showFull, onHideCustomWidget: _hideFull);
    }
    _view.loadHtmlString(_page, baseUrl: _site);
    // YouTube does not allow a video that goes on playing behind another app, and nobody expects it.
    _life = AppLifecycleListener(onHide: _pause);
  }

  @override
  void dispose() {
    _life.dispose();
    // A web view lives on, with its sound, until the system collects it.
    _view.loadRequest(_blank);
    super.dispose();
  }

  String get _page {
    const attribute = HtmlEscape(HtmlEscapeMode.attribute);
    return '<!DOCTYPE html><html><head><meta name="viewport" content="width=device-width,initial-scale=1">'
        '<style>html,body{margin:0;height:100%;background:#000;overflow:hidden}'
        'iframe{border:0;width:100%;height:100%;display:block}</style></head><body>'
        '<iframe src="${attribute.convert('${widget.address}')}" title="${attribute.convert(widget.title)}" '
        'allow="autoplay; encrypted-media; fullscreen; picture-in-picture" allowfullscreen '
        'referrerpolicy="strict-origin-when-cross-origin"></iframe></body></html>';
  }

  void _pause() =>
      _view.runJavaScript('document.querySelector("iframe")?.contentWindow.postMessage(${jsonEncode(pauseCommand)}, "*")');

  /// A press on YouTube's own links leaves for YouTube; the player stays what it is.
  NavigationDecision _onLink(NavigationRequest r) {
    if (!r.isMainFrame || r.url == '$_blank' || r.url.startsWith(_site)) return NavigationDecision.navigate;
    launchUrl(Uri.parse(r.url), mode: LaunchMode.externalApplication);
    return NavigationDecision.prevent;
  }

  void _showFull(Widget video, VoidCallback leave) {
    final route = _full = MaterialPageRoute<void>(builder: (_) => video, fullscreenDialog: true);
    Navigator.of(context, rootNavigator: true).push(route).then((_) {
      if (_full != route) return;
      _full = null;
      leave();
    });
  }

  void _hideFull() {
    final route = _full;
    _full = null;
    if (route != null && route.isActive) route.navigator?.removeRoute(route);
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _view);
}
