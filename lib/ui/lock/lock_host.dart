import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/lock_phone.dart';
import '../../state/app_lock.dart';
import 'lock_screen.dart';

/// Stands around the whole app. Not a route: what was open, and what was half written, is still there when it opens.
class LockHost extends StatefulWidget {
  final AppLock lock;
  final Widget child;

  const LockHost(this.lock, {super.key, required this.child});

  @override
  State<LockHost> createState() => _LockHostState();
}

class _LockHostState extends State<LockHost> with WidgetsBindingObserver {
  late bool _locked = widget.lock.locked;

  @override
  void initState() {
    super.initState();
    // Before the router below does the same, so Back is asked here first.
    WidgetsBinding.instance.addObserver(this);
    widget.lock.addListener(_changed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.lock.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final locked = widget.lock.locked;
    if (locked == _locked) return;
    // Closes the keyboard too.
    if (locked) FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _locked = locked);
  }

  @override
  Future<bool> didPopRoute() async {
    if (!_locked) return false;
    await LockPhone.leave();
    return true;
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: widget.lock,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: _locked,
          child: TickerMode(
            enabled: !_locked,
            child: ExcludeFocus(excluding: _locked, child: widget.child),
          ),
        ),
        if (_locked) const LockScreen(),
      ],
    ),
  );
}
