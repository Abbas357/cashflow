import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/shared_texts.dart';
import '../../services/cloud_sync.dart';
import '../../services/lock_phone.dart';
import '../../services/notifier.dart';
import '../../state/app_lock.dart';
import '../../state/lock_settings.dart';
import '../../state/settings_controller.dart';
import '../lock/enter_pin.dart';
import '../lock/pin_pad.dart';
import '../widgets/common.dart';

/// "App lock" in Settings.
class AppLockTiles extends StatefulWidget {
  const AppLockTiles({super.key});

  @override
  State<AppLockTiles> createState() => _AppLockTilesState();
}

class _AppLockTilesState extends State<AppLockTiles> {
  late final _stopsScreenshots = LockPhone.hidingStopsScreenshots();

  /// Whoever holds an open phone may not change the lock without the PIN or the phone's own lock.
  Future<bool> _mayChange(AppLock lock) async {
    if (lock.phoneOpens && await lock.askPhone()) return mounted;
    if (!mounted || lock.locked) return false;
    final yes = await _open<bool>((ctx) => EnterPin(keySize: 54, onOpened: () => Navigator.pop(ctx, true)));
    return mounted && (yes ?? false);
  }

  Future<bool> _choosePin(AppLock lock) async =>
      await _open<bool>(
        (ctx) => NewPin(
          keySize: 54,
          onPin: (pin) async {
            final done = await lock.setPin(pin);
            if (done && ctx.mounted) Navigator.pop(ctx, true);
            return done;
          },
        ),
      ) ??
      false;

  Future<T?> _open<T>(WidgetBuilder pad) => showDialog<T>(
    context: context,
    builder: (ctx) => Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(texts.appLock, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 4),
            pad(ctx),
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(texts.cancel)),
          ],
        ),
      ),
    ),
  );

  Future<void> _turn(AppLock lock, bool on) async {
    if (on) {
      if (await _choosePin(lock) && mounted) toast(context, texts.lockIsOn);
    } else if (await _mayChange(lock)) {
      await lock.turnOff();
      if (mounted) toast(context, texts.lockIsOff);
    }
  }

  Future<void> _changePin(AppLock lock) async {
    if (await _mayChange(lock) && await _choosePin(lock) && mounted) toast(context, texts.pinChanged);
  }

  static String _after(int minutes) => switch (minutes) {
    0 => texts.lockAtOnce,
    _ => texts.lockMinutes(minutes),
  };

  @override
  Widget build(BuildContext context) {
    final lock = context.watch<AppLock?>();
    final s = context.watch<SettingsController>();
    final signedIn = context.watch<CloudSync?>()?.signedIn ?? false;
    final on = s.lock.on;
    return Column(
      children: [
        if (lock != null) ...[
          SwitchListTile(
            secondary: const Icon(Icons.lock_outline_rounded),
            title: Text(texts.appLock),
            subtitle: Text(
              on || lock.mayTurnOn
                  ? texts.lockText(lockedKind)
                  : texts.lockSignInFirst,
            ),
            value: on,
            onChanged: on || lock.mayTurnOn ? (v) => _turn(lock, v) : null,
          ),
          if (on && signedIn && Notifier.canSchedule)
            Padding(
              padding: const EdgeInsets.fromLTRB(56, 0, 16, 12),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  texts.lockNotifications,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.cash.muted),
                ),
              ),
            ),
          if (on) ...[
            ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: Text(texts.lockAfter),
              subtitle: Text(texts.lockAfterText),
              trailing: DropdownButton<int>(
                value: s.lock.after,
                underline: const SizedBox.shrink(),
                items: [for (final m in LockSettings.afters) DropdownMenuItem(value: m, child: Text(_after(m)))],
                onChanged: (v) => v == null ? null : lock.setAfter(v),
              ),
            ),
            if (LockPhone.supported)
              SwitchListTile(
                secondary: const Icon(Icons.fingerprint_rounded),
                title: Text(texts.lockPhone),
                subtitle: Text(
                  !lock.phoneReady
                      ? texts.lockPhoneNone
                      : !lock.signedIn
                      ? texts.lockPhoneNeeded
                      : texts.lockPhoneText,
                ),
                value: s.lock.phone,
                onChanged: !lock.phoneReady || s.lock.phone && !lock.signedIn
                    ? null
                    : (v) async {
                        if (await _mayChange(lock)) await lock.setPhone(v);
                      },
              ),
            ListTile(
              leading: const Icon(Icons.password_rounded),
              title: Text(texts.pinChange),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _changePin(lock),
            ),
          ],
          if (LockPhone.supported)
            FutureBuilder(
              future: _stopsScreenshots,
              builder: (context, stops) => SwitchListTile(
                secondary: const Icon(Icons.filter_none_rounded),
                title: Text(texts.lockHide),
                subtitle: Text(
                  [
                    texts.lockHideText,
                    if (stops.data ?? false) texts.lockHideScreenshots,
                  ].join(' '),
                ),
                value: s.hideInRecents,
                onChanged: s.setHideInRecents,
              ),
            ),
        ],
        SwitchListTile(
          secondary: const Icon(Icons.visibility_off_outlined),
          title: Text(texts.amountsHide),
          subtitle: Text(
            texts.amountsHideText,
          ),
          value: s.hideAmounts,
          onChanged: s.setHideAmounts,
        ),
      ],
    );
  }
}
