import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../state/settings_controller.dart';

/// The code of the video about the whole app. Those of the account types have the name of their type.
const generalVideo = 'cashflow';

final _videoId = RegExp(r'^[A-Za-z0-9_-]{11}$');

/// The id in the address of a YouTube video, whichever kind it is. The placeholders of migration 0028 have none.
String? youTubeId(String address) {
  try {
    final uri = Uri.parse(address.trim());
    final host = '.${uri.host}';
    final id = host.endsWith('.youtu.be')
        ? uri.pathSegments.firstOrNull
        : host.endsWith('.youtube.com') || host.endsWith('.youtube-nocookie.com')
        ? switch (uri.pathSegments) {
            // `video` is the address of YouTube Studio, where a video is put up.
            ['shorts' || 'embed' || 'live' || 'video' || 'v', final id, ...] => id,
            _ => uri.queryParameters['v'],
          }
        : null;
    return id != null && _videoId.hasMatch(id) ? id : null;
  } on FormatException {
    return null;
  }
}

/// Keeps the list of videos in [settings] as the owner has it in Supabase (`how_to_videos`).
class HowToVideos {
  final SettingsController settings;
  final Future<List<Map<String, dynamic>>> Function() _fetch;
  final DateTime Function() _now;
  bool _reading = false;

  HowToVideos(this.settings, {Future<List<Map<String, dynamic>>> Function()? fetch, DateTime Function()? now})
    : _fetch = fetch ?? _fromCloud,
      _now = now ?? DateTime.now;

  static const _day = Duration(days: 1);

  /// While some have no address yet, so that one just put in shows the same day.
  static const _hour = Duration(hours: 1);

  static Future<List<Map<String, dynamic>>> _fromCloud() =>
      Supabase.instance.client.from('how_to_videos').select('code, url').timeout(const Duration(seconds: 20));

  void start() {
    AppLifecycleListener(onResume: check);
    unawaited(check());
  }

  Future<void> check() async {
    final now = _now();
    final due = settings.howToVideosDue;
    // A day still further away than that was written while the clock was wrong.
    if (_reading || due != null && due.isAfter(now) && due.difference(now) <= _day) return;
    _reading = true;
    try {
      final rows = await _fetch();
      final ids = {
        for (final row in rows)
          if (row case {'code': final String code, 'url': final String url}) code: ?youTubeId(url),
      };
      await settings.setHowToVideos(ids, due: now.add(ids.length < rows.length ? _hour : _day));
    } catch (_) {
      // Offline, or a cloud without the table: the list kept before stays.
    } finally {
      _reading = false;
    }
  }
}
