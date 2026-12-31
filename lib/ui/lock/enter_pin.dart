import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/shared_texts.dart';
import '../../state/app_lock.dart';
import 'pin_pad.dart';

/// The PIN that is kept, or the phone's own lock: on the lock screen and before a change in Settings.
class EnterPin extends StatefulWidget {
  final double keySize;
  final String? ask;
  final VoidCallback? onOpened;

  const EnterPin({super.key, this.keySize = 64, this.ask, this.onOpened});

  @override
  State<EnterPin> createState() => _EnterPinState();
}

class _EnterPinState extends State<EnterPin> {
  late final AppLock _lock = context.read<AppLock>();
  Timer? _tick;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _countDown();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _countDown() {
    _tick?.cancel();
    if (_lock.waitLeft == Duration.zero) return;
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_lock.waitLeft == Duration.zero) t.cancel();
      setState(() {});
    });
  }

  Future<void> _try(String pin) async {
    setState(() => _checking = true);
    var right = false;
    try {
      right = await _lock.tryPin(pin);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
    if (!mounted) return;
    _countDown();
    if (right) widget.onOpened?.call();
  }

  Future<void> _phone() async {
    if (await _lock.askPhone() && mounted) widget.onOpened?.call();
  }

  static String _wait(Duration left) {
    final s = (left.inMilliseconds / 1000).ceil();
    return s < 60 ? texts.lockWaitSeconds(s) : texts.lockWaitMinutes('${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}');
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppLock>();
    final wait = _lock.waitLeft, lock = _lock.settings.lock;
    final waiting = wait > Duration.zero, wrong = lock.wrong > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LockMessage(
          waiting
              ? _wait(wait)
              : !wrong
              ? widget.ask ?? texts.enterPin
              : lock.triesLeft > 1
              ? texts.lockTriesLeft(lock.triesLeft)
              : texts.lockLastTry,
          warn: wrong,
        ),
        PinPad(onPin: _try, enabled: !waiting && !_checking, keySize: widget.keySize),
        if (_lock.phoneOpens) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _phone,
            icon: const Icon(Icons.fingerprint_rounded),
            label: Text(texts.lockUsePhone),
          ),
        ],
        const SizedBox(height: 4),
        TextButton(
          onPressed: () {
            // From Settings: the lock screen is where a new PIN is made.
            if (_lock.locked) return _lock.showForgot(true);
            Navigator.maybeOf(context)?.pop();
            _lock.lockNow(forgot: true);
          },
          child: Text(texts.lockForgot),
        ),
      ],
    );
  }
}

/// For a text that says what the lock is on: each language has its own words for the two.
String get lockedKind => kIsWeb ? 'browser' : 'phone';
