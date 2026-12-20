import 'package:flutter/foundation.dart';

import 'page_base_io.dart' if (dart.library.js_interop) 'page_base_web.dart';

/// The publishable key is meant to ship: row level security in `supabase/migrations` decides what each person sees.
class CloudConfig {
  CloudConfig._();

  static const url = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://arkeaalomelhupqrkfec.supabase.co');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue: 'sb_publishable_ExaJ_yylXdIZzhkJCFaODA_u5W7mqjo',
  );

  static bool get enabled => url != '' && publishableKey != '';

  static bool get signInSupported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  /// One scheme per app id, so the dev and production apps each get their own sign-in back.
  static const _scheme = kDebugMode ? 'com.finance.cashflow.dev' : 'com.finance.cashflow';

  /// Invitation links and QR codes point here. Every redirect address must be listed in Supabase under Authentication, URL Configuration.
  static const webAppUrl = 'https://abbas357.github.io/cashflow/';

  static String get redirectUrl => kIsWeb ? pageBase() : '$_scheme://login-callback';
}
