import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart' show ViewOnly;
import '../../l10n/shared_texts.dart';
import '../../state/app_lock.dart';
import '../../state/settings_controller.dart';
import '../help/videos.dart';

/// What stands for an amount while Hide amounts is on, whatever the amount.
const hiddenAmount = Fmt.hidden;

/// Marks a value for [marked], which finds it wherever a language puts it in the sentence.
String mark(String value) => '\u0002$value\u0002';

List<TextSpan> marked(String text, TextStyle style, {TextStyle? others}) => [
  for (final (i, part) in text.split('\u0002').indexed)
    if (part.isNotEmpty) TextSpan(text: part, style: i.isOdd ? style : others),
];

/// Around the first screen of an account: under it amounts turn to dots while Hide amounts is on. What is opened from
/// there is another route, so it shows them.
class AmountVeil extends InheritedWidget {
  final bool on;

  const AmountVeil({super.key, this.on = true, required super.child});

  @override
  bool updateShouldNotify(AmountVeil old) => on != old.on;
}

/// Watches the setting, so call it while building. [always] is for the lists that hide wherever they are drawn.
bool amountsHidden(BuildContext context, {bool always = false}) {
  final here = always || (context.dependOnInheritedWidgetOfExactType<AmountVeil>()?.on ?? false);
  return here && (context.watch<SettingsController?>()?.hideAmounts ?? false);
}

/// [amount] as it is written, or the dots.
String veiled(BuildContext context, String amount, {bool always = false}) =>
    amountsHidden(context, always: always) ? hiddenAmount : amount;

/// A page beside its list on a wide screen. Nobody may have opened it, so with Hide amounts on it is covered until its row is tapped, as on a phone.
class BesideList extends StatefulWidget {
  final String id;

  /// Its row was tapped, so it is not only there because it is the first.
  final bool picked;
  final Widget child;

  const BesideList({super.key, required this.id, required this.picked, required this.child});

  @override
  State<BesideList> createState() => _BesideListState();
}

class _BesideListState extends State<BesideList> {
  bool _open = false;
  bool _hidden = false;

  @override
  void didUpdateWidget(BesideList old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id || !old.picked && widget.picked) _open = widget.picked;
  }

  @override
  Widget build(BuildContext context) {
    final hidden = amountsHidden(context);
    if (hidden != _hidden) {
      _hidden = hidden;
      _open = false;
    }
    if (!hidden || _open) return AmountVeil(on: false, child: widget.child);
    return EmptyState(
      icon: Icons.visibility_off_outlined,
      title: texts.amountsHidden,
      message: texts.amountsHiddenText,
      action: OutlinedButton(onPressed: () => setState(() => _open = true), child: Text(texts.openIt)),
    );
  }
}

class AmountText extends StatelessWidget {
  final double value;
  final bool isIn;
  final TextStyle? style;
  final bool signed;

  /// Hidden also outside an [AmountVeil].
  final bool veil;

  /// The currency of its account, where that need not be the open one.
  final String? symbol;

  const AmountText(
    this.value, {
    super.key,
    required this.isIn,
    this.style,
    this.signed = false,
    this.veil = false,
    this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.cash;
    final sign = signed ? (isIn ? '+' : '-') : '';
    return Text(
      veiled(context, '$sign${Fmt.money(value.abs(), symbol: symbol)}', always: veil),
      style: (style ?? Theme.of(context).textTheme.titleMedium)?.copyWith(
        color: isIn ? c.inText : c.outText,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

class BalanceText extends StatelessWidget {
  final double value;
  final TextStyle? style;

  /// Hidden also outside an [AmountVeil].
  final bool veil;

  /// The currency of its account, where that need not be the open one.
  final String? symbol;

  const BalanceText(this.value, {super.key, this.style, this.veil = false, this.symbol});

  @override
  Widget build(BuildContext context) {
    final c = context.cash;
    return Text(
      veiled(context, Fmt.money(value, symbol: symbol), always: veil),
      style: (style ?? Theme.of(context).textTheme.titleMedium)?.copyWith(
        color: value < 0 ? c.outText : c.inText,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

class EntryTypeIcon extends StatelessWidget {
  final bool isIn;
  final bool transfer;
  final double size;

  const EntryTypeIcon({
    super.key,
    required this.isIn,
    this.transfer = false,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.cash;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isIn ? c.inSoft : c.outSoft,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        transfer
            ? Icons.swap_horiz_rounded
            : (isIn ? Icons.south_west_rounded : Icons.north_east_rounded),
        size: size * 0.5,
        color: isIn ? c.inText : c.outText,
      ),
    );
  }
}

Color warnColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);

class SectionCard extends StatelessWidget {
  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SectionCard({
    super.key,
    this.title,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title!,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  final String label;
  final Widget value;
  final IconData? icon;
  final Color? iconColor;

  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: iconColor ?? context.cash.muted),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(label, style: t.labelMedium, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: value,
        ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  /// Watch the video and How to use it, under the action: for the main screen of an account with nothing in it.
  final bool help;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.help = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    // Scrolls when space is short (a phone on its side, or with the keyboard up) instead of overflowing.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32).clearOfSystemBars(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: scheme.primary),
            ),
            const SizedBox(height: 16),
            Text(title, style: t.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              message,
              style: t.bodyMedium?.copyWith(color: context.cash.muted),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[const SizedBox(height: 20), action!],
            if (help) ...[
              SizedBox(height: action == null ? 14 : 6),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  const WatchVideoButton(),
                  TextButton.icon(
                    onPressed: () => context.go(Routes.help),
                    icon: const Icon(Icons.menu_book_outlined, size: 20),
                    label: Text(texts.howToUseIt),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = true,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel ?? texts.cancel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: AppTheme.errorColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(88, 44),
                )
              : FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel ?? texts.delete),
        ),
      ],
    ),
  );
  return ok ?? false;
}

Future<String?> promptText(
  BuildContext context, {
  required String title,
  String initial = '',
  String? label,
  String? action,
}) {
  final ctrl = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) {
      void submit() {
        final v = ctrl.text.trim();
        if (v.isNotEmpty) Navigator.pop(ctx, v);
      }

      return AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 380,
          child: TextField(
            controller: ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: label ?? texts.name),
            onSubmitted: (_) => submit(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(texts.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
            onPressed: submit,
            child: Text(action ?? texts.save),
          ),
        ],
      );
    },
  );
}

/// Closes the dialog that [context] is in and nothing else. After a wait another one may be over it, such as "Not saved",
/// or it may be closing already, and a pop would take the page under it.
void closeDialog(BuildContext context, [Object? result]) {
  final route = ModalRoute.of(context);
  if (route == null || !route.isActive) return;
  route.isCurrent ? Navigator.pop(context, result) : Navigator.of(context).removeRoute(route, result);
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Says what was done, with a way back. The app's own messenger is taken before the form closes, so the bar outlives it.
Future<void> offerUndo(ScaffoldMessengerState bar, String message, Future<void> Function() undo) async {
  final lock = bar.context.read<AppLock?>();
  // The messenger is above the lock: the bar would come and go behind it.
  if (lock != null && lock.locked) await lock.whenOpen;
  if (!bar.mounted) return;
  bar
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 8),
        persist: false,
        // It lies over the totals of a cash book.
        showCloseIcon: true,
        actionOverflowThreshold: 0.5,
        action: SnackBarAction(
          label: texts.undo,
          onPressed: () async {
            try {
              await undo();
            } on ViewOnly catch (e) {
              bar.showSnackBar(SnackBar(content: Text('$e')));
            }
          },
        ),
      ),
    );
}

Future<T?> openAdaptive<T>(
  BuildContext context,
  Widget page, {
  double width = 560,
  double height = 720,
}) {
  if (context.isPhone) {
    return Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));
  }
  return showDialog<T>(
    context: context,
    builder: (ctx) {
      final size = MediaQuery.sizeOf(ctx);
      return Dialog(
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(24),
        child: SizedBox(
          width: width,
          height: height.clamp(0, size.height - 48),
          child: page,
        ),
      );
    },
  );
}

extension ClearOfSystemBars on EdgeInsets {
  /// Android draws the app behind its navigation bar, and a list given its own padding no longer leaves room for it.
  EdgeInsets clearOfSystemBars(BuildContext context) {
    final system = MediaQuery.paddingOf(context);
    return copyWith(
      left: left + system.left,
      right: right + system.right,
      bottom: bottom + system.bottom,
    );
  }
}

class PageBody extends StatelessWidget {
  final List<Widget> children;
  final double maxWidth;

  const PageBody({super.key, required this.children, this.maxWidth = 820});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: context.isPhone ? 16 : 24,
        vertical: 16,
      ).clearOfSystemBars(context),
      children: [
        MaxWidth(
          maxWidth: maxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}

/// The height of a row in a three dot menu: shorter than a list tile, still easy to tap.
const menuRowHeight = 44.0;

/// An icon and a label, the one look of a row in every three dot menu.
class MoreRow extends StatelessWidget {
  final Widget? leading;
  final Widget title;

  const MoreRow({super.key, this.leading, required this.title});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (leading != null) ...[
        IconTheme.merge(data: const IconThemeData(size: 20), child: leading!),
        const SizedBox(width: 12),
      ],
      Expanded(child: title),
    ],
  );
}
