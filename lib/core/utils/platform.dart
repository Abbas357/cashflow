import 'package:flutter/foundation.dart';

bool get isDesktopLike =>
    kIsWeb ||
    switch (defaultTargetPlatform) {
      TargetPlatform.windows || TargetPlatform.macOS || TargetPlatform.linux => true,
      _ => false,
    };

/// Where the books are, as a text says it.
String get onThisDevice => kIsWeb ? 'in this browser' : (isDesktopLike ? 'on this computer' : 'on this phone');
