import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vector_graphics/vector_graphics_compat.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../services/cloud_sync.dart';
import '../../state/settings_controller.dart';
import 'menu_items.dart';
import 'menu_search.dart';
import 'profile_footer.dart';

export 'profile_footer.dart';

class BrandMark extends StatelessWidget {
  /// Compiled when the app is built (pubspec.yaml), so no SVG is read while it runs.
  static const svg = 'assets/brand/logo.svg';

  /// For what cannot draw SVG: the PDF report.
  static const png = 'assets/brand/app_icon.png';

  static PictureInfo? _drawn;

  /// Before the first frame: the page's own loading screen shows the logo, and it must not blink away while the file is read.
  static Future<void> preload() async => _drawn ??= await vg.loadPicture(const AssetBytesLoader(svg), null);

  final double size;
  const BrandMark({super.key, this.size = 30});

  @override
  Widget build(BuildContext context) {
    final drawn = _drawn;
    if (drawn == null) {
      return createCompatVectorGraphic(
        loader: const AssetBytesLoader(svg),
        width: size,
        height: size,
        semanticsLabel: 'Cash Flow',
      );
    }
    return Semantics(
      label: 'Cash Flow',
      image: true,
      child: CustomPaint(size: Size.square(size), painter: _MarkPainter(drawn)),
    );
  }
}

class _MarkPainter extends CustomPainter {
  final PictureInfo mark;

  const _MarkPainter(this.mark);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / mark.size.width, size.height / mark.size.height)
      ..drawPicture(mark.picture);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.mark != mark;
}

class MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? badge;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;

  const MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.selected = false,
    this.collapsed = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onSurface : scheme.onSurface.withValues(alpha: 0.82);
    final bg = selected ? scheme.onSurface.withValues(alpha: 0.07) : Colors.transparent;
    final hover = scheme.onSurface.withValues(alpha: 0.05);

    final body = Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        hoverColor: hover,
        onTap: onTap,
        child: SizedBox(
          height: 38,
          width: collapsed ? 40 : null,
          child: collapsed
              ? Icon(icon, size: 20, color: fg)
              : Row(
                  children: [
                    const SizedBox(width: 10),
                    Icon(icon, size: 19, color: fg),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyMedium?.copyWith(
                          color: fg,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (badge != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(badge!, style: t.labelSmall?.copyWith(color: scheme.primary)),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: collapsed
          ? Tooltip(message: label, preferBelow: false, waitDuration: const Duration(milliseconds: 300), child: body)
          : body,
    );
  }
}

class HomeLink extends StatelessWidget {
  final TextStyle? style;
  final double size;
  final VoidCallback? onOpen;

  const HomeLink({super.key, this.style, this.size = 30, this.onOpen});

  @override
  Widget build(BuildContext context) {
    void home() {
      onOpen?.call();
      context.go(Routes.home);
    }

    if (style == null) {
      return IconButton(tooltip: 'Home', onPressed: home, icon: BrandMark(size: size));
    }
    return Tooltip(
      message: 'Home',
      waitDuration: const Duration(milliseconds: 600),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: home,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            children: [
              BrandMark(size: size),
              const SizedBox(width: 10),
              Flexible(child: Text('Cash Flow', style: style, overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
      ),
    );
  }
}

class MenuList extends StatelessWidget {
  final String location;
  final bool collapsed;
  final VoidCallback? onOpen;

  const MenuList({super.key, required this.location, this.collapsed = false, this.onOpen});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cloud = context.watch<CloudSync?>();
    // Before sync exists (the frame at start-up), whoever signed in last time is taken to be signed in still.
    final signedIn = cloud?.signedIn ?? context.read<SettingsController>().cloudUserId != null;
    final waiting = cloud?.invitations.length ?? 0;
    final sections = [
      for (final s in menuSections)
        MenuSection(s.title, [for (final i in s.items) if (signedIn || !i.signedInOnly) i]),
    ].where((s) => s.items.isNotEmpty);

    return Column(
      crossAxisAlignment: collapsed ? CrossAxisAlignment.center : CrossAxisAlignment.stretch,
      children: [
        for (final (i, section) in sections.indexed) ...[
          if (section.title != null)
            collapsed
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: SizedBox(width: 24, child: Divider(height: 1, color: context.cash.hairline)),
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(10, 18, 10, 6),
                    child: Text(section.title!, style: t.labelMedium),
                  )
          else if (i > 0)
            const SizedBox(height: 12),
          for (final item in section.items)
            MenuRow(
              icon: item.icon,
              label: item.label,
              badge: item.path == Routes.sharing && waiting > 0 ? '$waiting' : null,
              collapsed: collapsed,
              selected: item.isCurrent(location),
              onTap: () {
                onOpen?.call();
                context.go(item.path);
              },
            ),
        ],
      ],
    );
  }
}

class AppMenu extends StatelessWidget {
  final bool permanent;

  /// Given by the frame drawn at start-up, where there is no router to ask.
  final String? location;
  final bool footer;

  const AppMenu({super.key, this.permanent = false, this.location, this.footer = true});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final location = this.location ?? GoRouterState.of(context).uri.path;
    void close() {
      if (!permanent) Navigator.of(context).pop();
    }

    final body = SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 8, 8),
            child: Row(
              children: [
                Expanded(child: HomeLink(style: t.titleLarge, onOpen: close)),
                IconButton(
                  tooltip: 'Search menu',
                  icon: const Icon(Icons.search_rounded),
                  onPressed: () => showMenuSearch(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: MenuList(location: location, onOpen: close),
            ),
          ),
          if (footer)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: ProfileFooter(onOpen: close),
            ),
        ],
      ),
    );

    if (permanent) return Material(color: scheme.surface, child: body);
    return Drawer(width: 304, child: body);
  }
}
