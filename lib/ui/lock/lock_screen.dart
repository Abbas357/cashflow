import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/google_check.dart';
import '../../state/app_lock.dart';
import '../navigation/app_menu.dart';
import 'enter_pin.dart';
import 'pin_pad.dart';

/// No name, no account and no amount. There is no Navigator here, so nothing on it opens a dialog.
class LockScreen extends StatelessWidget {
  const LockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lock = context.watch<AppLock>();
    final t = Theme.of(context).textTheme;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            // A phone on its side: the mark beside the keys.
            final beside = box.maxHeight < 560 && box.maxWidth > 560;
            final keySize = box.maxHeight < 400
                ? 44.0
                : box.maxHeight < 640
                ? 54.0
                : 64.0;
            final mark = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BrandMark(size: beside || box.maxHeight < 640 ? 56 : 72),
                const SizedBox(height: 16),
                Text('Cash Flow is locked', style: t.titleLarge, textAlign: TextAlign.center),
                const SizedBox(height: 4),
              ],
            );
            final way = lock.newPin
                ? NewPin(onPin: lock.setPin, keySize: keySize)
                : lock.forgot
                ? const _Forgot()
                : EnterPin(keySize: keySize);
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: box.maxHeight < 400 ? 4 : 20),
                child: beside
                    ? Row(mainAxisSize: MainAxisSize.min, children: [mark, const SizedBox(width: 48), way])
                    : Column(mainAxisSize: MainAxisSize.min, children: [mark, way]),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Forgot extends StatelessWidget {
  const _Forgot();

  @override
  Widget build(BuildContext context) {
    final lock = context.watch<AppLock>();
    final t = Theme.of(context).textTheme;
    final said = switch (lock.answer) {
      GoogleAnswer.another => 'That is another Google account. Nothing was changed, and Cash Flow stays locked.',
      GoogleAnswer.failed => 'Google could not be asked. Check the internet and try again.',
      GoogleAnswer.nobody => 'No Google account was chosen.',
      GoogleAnswer.same || null => null,
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Text(
            [
              'A forgotten PIN never erases anything: your books stay on $thisDevice.',
              if (lock.phoneOpens) 'Open Cash Flow with your fingerprint or the lock of this phone, then choose a new PIN under Settings, App lock.',
              if (lock.signedIn)
                'Sign in ${lock.phoneOpens ? 'to Google' : 'again'} with the Google account you use in Cash Flow, and you can choose a new PIN here. It needs the internet.',
              if (!lock.phoneOpens && !lock.signedIn)
                'Nothing else opens Cash Flow on $thisDevice: ${kIsWeb ? 'nobody is signed in' : 'the phone has no screen lock and nobody is signed in'}. Try the PIN again when you remember it.',
            ].join('\n\n'),
            style: t.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (said != null) ...[const SizedBox(height: 12), LockMessage(said, warn: true)],
          const SizedBox(height: 20),
          if (lock.phoneOpens) ...[
            FilledButton.icon(
              onPressed: lock.askPhone,
              icon: const Icon(Icons.fingerprint_rounded),
              label: const Text('Use fingerprint or phone lock'),
            ),
            const SizedBox(height: 10),
          ],
          if (lock.signedIn) ...[
            OutlinedButton.icon(
              onPressed: lock.waiting ? null : lock.askGoogle,
              icon: lock.waiting
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.login_rounded),
              label: Text(lock.waiting ? 'Waiting for Google' : 'Sign in with Google'),
            ),
            const SizedBox(height: 10),
          ],
          TextButton(onPressed: () => lock.showForgot(false), child: const Text('Back to the PIN')),
        ],
      ),
    );
  }
}
