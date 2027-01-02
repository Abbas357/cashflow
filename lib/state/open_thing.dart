import 'package:flutter/foundation.dart';

/// What a tapped reminder or a row of Today asked for, until the main screen of its account has shown it. Not in the address: that carries only the cash book's view.
final openThing = ValueNotifier<(String accountId, String id)?>(null);

/// The name of a route that opens over that screen, as a page on a phone. What is asked for next closes it, or it would wait behind.
const thingPageRoute = 'thing-page';
