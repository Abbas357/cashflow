import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../state/lock_settings.dart';

/// The keys and dots of a PIN. Never a text field: over the lock there is no Overlay for one, and no keyboard opens.
class PinPad extends StatefulWidget {
  final ValueChanged<String> onPin;
  final bool enabled;
  final double keySize;

  const PinPad({super.key, required this.onPin, this.enabled = true, this.keySize = 64});

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  final _focus = FocusNode(debugLabel: 'PIN');
  String _typed = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  bool get _full => _typed.length >= LockSettings.shortest;

  void _digit(String d) {
    _focus.requestFocus();
    if (widget.enabled && _typed.length < LockSettings.longest) setState(() => _typed += d);
  }

  void _back() {
    _focus.requestFocus();
    if (_typed.isNotEmpty) setState(() => _typed = _typed.substring(0, _typed.length - 1));
  }

  void _done() {
    if (!widget.enabled || !_full) return;
    final pin = _typed;
    setState(() => _typed = '');
    widget.onPin(pin);
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey, ch = e.character;
    if (k == LogicalKeyboardKey.backspace) {
      _back();
    } else if (e is! KeyDownEvent) {
      return KeyEventResult.ignored;
    } else if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter) {
      _done();
    } else if (ch != null && ch.length == 1 && '0123456789'.contains(ch)) {
      _digit(ch);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final n = _typed.length;
    Widget key(String label, VoidCallback? onTap, {Widget? child, bool strong = false}) => Padding(
      padding: const EdgeInsets.all(6),
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          color: strong && onTap != null ? scheme.primary : scheme.surfaceContainerHighest,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            canRequestFocus: false,
            onTap: onTap,
            child: SizedBox.square(
              dimension: widget.keySize,
              child: Center(
                child:
                    child ??
                    Text(
                      label,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: scheme.onSurface.withValues(alpha: onTap == null ? 0.38 : 1)),
                    ),
              ),
            ),
          ),
        ),
      ),
    );
    Widget digit(int d) => key('$d', widget.enabled ? () => _digit('$d') : null);

    return Focus(
      focusNode: _focus,
      onKeyEvent: _onKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: n == 0 ? 'No digit typed' : '$n ${n == 1 ? 'digit' : 'digits'} typed',
            liveRegion: true,
            child: SizedBox(
              height: 36,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < (n > LockSettings.shortest ? n : LockSettings.shortest); i++)
                    Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < n ? scheme.primary : null,
                        border: Border.all(color: i < n ? scheme.primary : context.cash.muted, width: 1.5),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          for (final row in const [
            [1, 2, 3],
            [4, 5, 6],
            [7, 8, 9],
          ])
            Row(mainAxisSize: MainAxisSize.min, children: [for (final d in row) digit(d)]),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              key(
                'Delete a digit',
                n == 0 ? null : _back,
                child: Icon(
                  Icons.backspace_outlined,
                  size: 22,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: n == 0 ? 0.38 : 1),
                ),
              ),
              digit(0),
              key(
                'OK',
                widget.enabled && _full ? _done : null,
                strong: true,
                child: Icon(
                  Icons.check_rounded,
                  color: widget.enabled && _full ? scheme.onPrimary : scheme.onSurface.withValues(alpha: 0.38),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A new PIN, typed twice.
class NewPin extends StatefulWidget {
  /// False when it could not be saved.
  final Future<bool> Function(String pin) onPin;
  final double keySize;

  const NewPin({super.key, required this.onPin, this.keySize = 64});

  @override
  State<NewPin> createState() => _NewPinState();
}

class _NewPinState extends State<NewPin> {
  String? _first;
  String? _wrong;
  bool _saving = false;

  Future<void> _take(String pin) async {
    final first = _first;
    final same = first == null || first == pin;
    setState(() {
      _first = first == null ? pin : null;
      _wrong = same ? null : 'The two were not the same. Choose a PIN of 4 to 8 digits.';
      _saving = first == pin;
    });
    if (!_saving) return;
    final saved = await widget.onPin(pin);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (!saved) _wrong = 'The PIN could not be saved. Choose one again.';
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      LockMessage(
        _wrong ?? (_first == null ? 'Choose a PIN of 4 to 8 digits.' : 'Type the same PIN again.'),
        warn: _wrong != null,
      ),
      PinPad(onPin: _take, enabled: !_saving, keySize: widget.keySize),
    ],
  );
}

class LockMessage extends StatelessWidget {
  final String text;
  final bool warn;

  const LockMessage(this.text, {super.key, this.warn = false});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    // Two lines, so that the keys stay where they are when it changes.
    constraints: const BoxConstraints(minHeight: 48, maxWidth: 340),
    child: Center(
      heightFactor: 1,
      child: Semantics(
        liveRegion: true,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: warn ? context.cash.outText : context.cash.muted),
        ),
      ),
    ),
  );
}
