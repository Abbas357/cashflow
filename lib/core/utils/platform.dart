import 'package:flutter/foundation.dart';

bool get isDesktopLike =>
    kIsWeb ||
    switch (defaultTargetPlatform) {
      TargetPlatform.windows || TargetPlatform.macOS || TargetPlatform.linux => true,
      _ => false,
    };

/// For a text that says where the books are: each language has its own words for the three.
String get deviceKind => kIsWeb ? 'browser' : (isDesktopLike ? 'computer' : 'phone');
