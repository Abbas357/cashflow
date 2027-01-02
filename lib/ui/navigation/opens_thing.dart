import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../state/open_thing.dart';

export '../../state/open_thing.dart' show thingPageRoute;

/// The main screen of a type, which shows the thing that a tapped reminder or a row of Today asked for.
mixin OpensThing<T extends StatefulWidget> on State<T> {
  /// The account on this screen; null until it is read.
  String? get thingAccount;

  /// Shows it beside the list or over the screen, as a tap in the list does. It may be gone by now.
  void showThing(String id);

  @override
  void initState() {
    super.initState();
    openThing.addListener(_asked);
  }

  @override
  void dispose() {
    openThing.removeListener(_asked);
    super.dispose();
  }

  void _asked() {
    if (mounted) setState(() {});
  }

  /// At the start of every build.
  void lookForThing() {
    // Built again when a page over this one goes.
    ModalRoute.of(context);
    if (!_mine) return;
    // After the other callbacks of this frame: one of them may still say that the screen is wide.
    WidgetsBinding.instance.addPostFrameCallback((_) => scheduleMicrotask(_show));
  }

  bool get _mine => openThing.value != null && openThing.value!.$1 == thingAccount;

  /// Once the account is read and nothing else is open over it.
  void _show() {
    if (!mounted || !_mine) return;
    Navigator.of(context).popUntil((r) => r.settings.name != thingPageRoute);
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final id = openThing.value!.$2;
    openThing.value = null;
    showThing(id);
  }
}
