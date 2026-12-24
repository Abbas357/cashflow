import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../services/cloud_sync.dart';
import '../../../state/settings_controller.dart';
import '../../sharing/notifications_page.dart';

/// The right of every account's top bar: the bell, Help and light or dark, then the screen's own buttons.
class AccountActions extends StatelessWidget {
  static const iconSize = 22.0;

  /// Below this the account's name would lose its room, so light or dark is left to Settings.
  static const _crowded = 380.0;

  final List<Widget> children;

  const AccountActions({super.key, this.children = const []});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final dark = settings.isDark(context);
    final signedIn = context.watch<CloudSync?>()?.signedIn ?? false;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 4),
      child: CompactActions([
        if (signedIn) const NotificationBell(),
        IconButton(
          tooltip: 'Help',
          icon: const Icon(Icons.help_outline_rounded),
          onPressed: () => context.go(Routes.help),
        ),
        if (!signedIn || MediaQuery.sizeOf(context).width >= _crowded)
          IconButton(
            tooltip: dark ? 'Light mode' : 'Dark mode',
            icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => settings.toggleDark(context),
          ),
        ...children,
      ]),
    );
  }
}

class CompactActions extends StatelessWidget {
  final List<Widget> children;

  const CompactActions(this.children, {super.key});

  @override
  Widget build(BuildContext context) {
    final base = IconButtonTheme.of(context).style ?? const ButtonStyle();
    return IconButtonTheme(
      data: IconButtonThemeData(
        style: base.copyWith(
          iconSize: const WidgetStatePropertyAll(AccountActions.iconSize),
          visualDensity: VisualDensity.compact,
        ),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}
