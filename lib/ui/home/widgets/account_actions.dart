import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../l10n/shared_texts.dart';
import '../../../services/cloud_sync.dart';
import '../../../state/settings_controller.dart';
import '../../guide/spot.dart';
import '../../sharing/notifications_page.dart';

/// The right of every account's top bar: the bell, Help, the eye and light or dark, then the screen's own buttons.
class AccountActions extends StatelessWidget {
  static const iconSize = 22.0;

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
        Spot(
          'help',
          child: IconButton(
            tooltip: texts.help,
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => context.go(Routes.help),
          ),
        ),
        IconButton(
          tooltip: settings.hideAmounts ? texts.amountsShow : texts.amountsHide,
          icon: Icon(settings.hideAmounts ? Icons.visibility_off_outlined : Icons.visibility_outlined),
          onPressed: () => settings.setHideAmounts(!settings.hideAmounts),
        ),
        IconButton(
          tooltip: dark ? texts.lightMode : texts.darkMode,
          icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          onPressed: () => settings.toggleDark(context),
        ),
        ...children,
      ]),
    );
  }
}

class CompactActions extends StatelessWidget {
  static const _usual = 40.0, _least = 32.0;

  /// The menu button and the name of the account: on a narrow phone the buttons give way to these.
  static const _others = 160.0;

  final List<Widget> children;

  const CompactActions(this.children, {super.key});

  @override
  Widget build(BuildContext context) {
    final base = (IconButtonTheme.of(context).style ?? const ButtonStyle()).copyWith(
      iconSize: const WidgetStatePropertyAll(AccountActions.iconSize),
      visualDensity: VisualDensity.compact,
    );
    final width = ((MediaQuery.sizeOf(context).width - _others) / children.length).clamp(_least, _usual);
    return IconButtonTheme(
      data: IconButtonThemeData(
        style: width == _usual
            ? base
            : base.copyWith(
                visualDensity: VisualDensity.standard,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: WidgetStatePropertyAll(Size(width, _usual)),
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
              ),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}
