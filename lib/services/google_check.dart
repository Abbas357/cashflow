import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../core/config/cloud_config.dart';
import '../core/config/page_base_io.dart' if (dart.library.js_interop) '../core/config/page_base_web.dart';
import '../state/settings_controller.dart';
import 'auth_popup_io.dart' if (dart.library.js_interop) 'auth_popup_web.dart';

enum GoogleAnswer { same, another, nobody, failed }

/// Forgot PIN: asks Google who is there. Not through Supabase's own client: whoever answers would then be signed in, in
/// every open tab too, and `CloudSync` empties the device for another account.
class GoogleCheck {
  final SettingsController settings;
  final http.Client _http;
  final String _auth;

  GoogleCheck(this.settings, {http.Client? client, String url = CloudConfig.url})
    : _http = client ?? http.Client(),
      _auth = '$url/auth/v1';

  static const _patience = Duration(seconds: 20);

  /// The address the answer came back with, where there was no window of its own: on Android, and in a browser that gave its whole tab to Google.
  final arrived = ValueNotifier<Uri?>(null);

  /// Supabase asks this about every address the app is opened with. False keeps it away from the answer.
  bool isSignIn(Uri uri) {
    final fragment = Uri.splitQueryString(uri.fragment);
    bool has(String key) => uri.queryParameters.containsKey(key) || fragment.containsKey(key);
    if (!const ['access_token', 'code', 'error', 'error_code', 'error_description'].any(has)) return false;
    if (settings.pinQuestion == null || !settings.lock.on) return true;
    forgetAnswerInAddress();
    arrived.value = uri;
    return false;
  }

  /// Straight from the tap, or the browser opens no window. Null when the answer comes later, as [arrived].
  Future<GoogleAnswer?> ask() async {
    final popup = AuthPopup.open();
    final random = Random.secure();
    final verifier = _plain([for (var i = 0; i < 56; i++) random.nextInt(256)]);
    // Kept: a browser may load the page again on the way back, and a phone may stop the app.
    await settings.setPinQuestion(verifier);
    final url = Uri.parse('$_auth/authorize').replace(
      queryParameters: {
        'provider': 'google',
        'redirect_to': popup == null ? CloudConfig.redirectUrl : '${CloudConfig.redirectUrl}${AuthPopup.callbackPage}',
        'prompt': 'select_account',
        'flow_type': 'pkce',
        'code_challenge': _plain(sha256.convert(ascii.encode(verifier)).bytes),
        'code_challenge_method': 's256',
      },
    );
    if (popup == null) {
      final inApp = !kIsWeb && await supportsLaunchMode(LaunchMode.inAppBrowserView);
      final opened = await launchUrl(
        url,
        mode: kIsWeb
            ? LaunchMode.platformDefault
            : (inApp ? LaunchMode.inAppBrowserView : LaunchMode.externalApplication),
        webOnlyWindowName: '_self',
      );
      return opened ? null : GoogleAnswer.failed;
    }
    popup.go('$url');
    final result = await popup.result;
    return _read(result.code, result.error);
  }

  Future<GoogleAnswer> read(Uri uri) {
    arrived.value = null;
    final fragment = Uri.splitQueryString(uri.fragment);
    return _read(uri.queryParameters['code'], uri.queryParameters['error'] ?? fragment['error']);
  }

  Future<GoogleAnswer> _read(String? code, String? error) async {
    final verifier = settings.pinQuestion;
    await settings.setPinQuestion(null);
    if (code == null || verifier == null) {
      return error == null || error == 'access_denied' ? GoogleAnswer.nobody : GoogleAnswer.failed;
    }
    const json = {'apikey': CloudConfig.publishableKey, 'content-type': 'application/json'};
    try {
      final res = await _http
          .post(
            Uri.parse('$_auth/token?grant_type=pkce'),
            headers: json,
            body: jsonEncode({'auth_code': code, 'code_verifier': verifier}),
          )
          .timeout(_patience);
      if (res.statusCode != 200) return GoogleAnswer.failed;
      final session = jsonDecode(res.body) as Map<String, dynamic>;
      final id = (session['user'] as Map<String, dynamic>)['id'] as String;
      _signOut('${session['access_token']}', json).ignore();
      return id == settings.cloudUserId ? GoogleAnswer.same : GoogleAnswer.another;
    } catch (_) {
      return GoogleAnswer.failed;
    }
  }

  Future<void> _signOut(String token, Map<String, String> headers) => _http
      .post(Uri.parse('$_auth/logout?scope=local'), headers: {...headers, 'authorization': 'Bearer $token'})
      .timeout(_patience);

  static String _plain(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');
}
