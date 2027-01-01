import 'dart:async';

import 'package:flutter/material.dart';

import '../../state/open_thing.dart';

/// Of every page that only shows something of an account: it is closed when another thing is asked for. A form is not, or what was typed would be lost.
const thingPage = RouteSettings(name: 'thing-page');

/// For the main screen of an account type: shows what a tapped reminder or a row of Today asks for.
mixin OpensThing<T extends StatefulWidget> on State<T> {
  /// Opens the thing with this id, or says that it is gone.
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

  /// Call it while building, with the id of the account on the screen, or null while that is still read.
  void watchThing(String? accountId) {
    // Built again when a page over this one goes.
    ModalRoute.of(context);
    if (accountId == null || openThing.value?.$1 != accountId) return;
    // After all that follows this frame: on a wide screen the home screen only then knows that it is wide.
    WidgetsBinding.instance.addPostFrameCallback((_) => scheduleMicrotask(() => _show(accountId)));
  }

  /// Waits while something else, such as a form, is open over the screen.
  void _show(String accountId) {
    final asked = openThing.value;
    if (!mounted || asked?.$1 != accountId) return;
    Navigator.of(context).popUntil((r) => r.settings.name != thingPage.name);
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    openThing.value = null;
    showThing(asked!.$2);
  }
}
