import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/cloud_config.dart';
import 'core/config/page_base_io.dart' if (dart.library.js_interop) 'core/config/page_base_web.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/device_region.dart';
import 'core/utils/platform.dart';
import 'core/utils/responsive.dart';
import 'data/db/app_database.dart';
import 'data/models/models.dart';
import 'data/repositories/ledger_repository.dart';
import 'l10n/language.dart';
import 'l10n/shared_texts.dart';
import 'services/ads/ads.dart';
import 'services/backups.dart';
import 'services/cloud_sync.dart';
import 'services/crash_report.dart';
import 'services/due_sources.dart';
import 'services/goal_notices.dart' deferred as goal_notices;
import 'services/how_to_videos.dart';
import 'services/icon_shortcuts.dart';
import 'services/install_report.dart';
import 'services/lock_phone.dart';
import 'services/notifier.dart';
import 'services/push.dart';
import 'services/reminders.dart';
import 'services/restore.dart';
import 'services/todo_notices.dart' deferred as todo_notices;
import 'state/app_lock.dart';
import 'state/ledger_controller.dart';
import 'state/settings_controller.dart';
import 'ui/navigation/app_menu.dart';
import 'ui/navigation/app_shell.dart';
import 'ui/parts.dart';

enum _Step {
  settings('reading settings', 0.2),
  dates('preparing dates', 0.1),
  signIn('checking sign-in', 0.1),
  database('opening your books', 0.35),
  accounts('loading accounts', 0.25);

  /// In what is copied or reported when a start fails: English in every language, for whoever reads it.
  final String plain;
  final double share;
  const _Step(this.plain, this.share);

  String get label => switch (this) {
    settings => texts.bootSettings,
    dates => texts.bootDates,
    signIn => texts.bootSignIn,
    database => texts.bootBooks,
    accounts => texts.bootAccounts,
  };

  String get failed => switch (this) {
    settings => texts.bootFailedSettings,
    dates => texts.bootFailedDates,
    signIn => texts.bootFailedSignIn,
    database => texts.bootFailedBooks,
    accounts => texts.bootFailedAccounts,
  };
}

class BootApp extends StatefulWidget {
  final bool cloud;

  const BootApp({super.key, this.cloud = true});

  @override
  State<BootApp> createState() => _BootAppState();
}

class _BootAppState extends State<BootApp> {
  /// Where the page's own loading bar stops (web/flutter_bootstrap.js).
  static const _webStart = 0.85;

  final _done = <_Step>{};
  SettingsController? _prefs;
  bool _shown = false;
  bool _slow = false;
  Timer? _slowTimer;
  _Step? _failed;
  Object? _error;
  StackTrace? _stack;
  Widget? _app;
  Future<void>? _cloud;
  late AppLock _lock;

  @override
  void initState() {
    super.initState();
    // Nothing is drawn until the theme the person chose is known, so the wrong one never flashes.
    WidgetsBinding.instance.deferFirstFrame();
    _start();
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  void _show() {
    if (_shown) return;
    _shown = true;
    WidgetsBinding.instance.allowFirstFrame();
    WidgetsBinding.instance.addPostFrameCallback((_) => pageMark('cashflow-frame'));
  }

  double get _progress {
    final done = _done.fold(0.0, (sum, step) => sum + step.share);
    return kIsWeb ? _webStart + (1 - _webStart) * done : 0.05 + 0.95 * done;
  }

  _Step? get _waitingOn => _Step.values.where((s) => !_done.contains(s)).firstOrNull;

  /// The steps run side by side, so each is started here and awaited where its result is needed.
  Future<T> _run<T>(_Step step, Future<T> Function() work) {
    final result = () async {
      try {
        final value = await work();
        if (mounted) setState(() => _done.add(step));
        return value;
      } catch (_) {
        _failed ??= step;
        rethrow;
      }
    }();
    // A step that fails before it is awaited is reported when it is awaited, not as a stray error.
    result.ignore();
    return result;
  }

  Future<void> _start() async {
    setState(() {
      _error = null;
      _stack = null;
      _failed = null;
      _slow = false;
      _done.clear();
    });
    _slowTimer?.cancel();
    _slowTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _slow = true);
    });
    try {
      // Opening the books takes longest, so it starts first and everything else runs beside it.
      final database = _run(_Step.database, () => AppDatabase.open(beforeUpgrade: Backups.instance.beforeUpdate));
      final dates = _run(_Step.dates, () => initializeDateFormatting('en'));
      final logo = BrandMark.preload().timeout(const Duration(seconds: 2)).catchError((_) {});
      final lockFile = LockFile.open();
      final settings = SettingsController(
        await _run(_Step.settings, SharedPreferences.getInstance),
        lockFile: await lockFile,
      );
      final lock = _lock = AppLock(settings);
      Notifier.plain = () => settings.plainNotices;
      if (settings.language != Language.english) {
        // The texts of Flutter's own widgets ask for the names of months and days.
        await dates;
        await Language.start(settings.language);
      }
      await logo;
      setState(() => _prefs = settings);
      _show();

      final signIn = widget.cloud && CloudConfig.enabled
          ? _run(
              _Step.signIn,
              () => Supabase.initialize(
                url: CloudConfig.url,
                publishableKey: CloudConfig.publishableKey,
                // Desktop apps never get a sign-in link back.
                authOptions: FlutterAuthClientOptions(
                  detectSessionInUri: CloudConfig.signInSupported,
                  // Asked of the lock of the last start: Supabase keeps this over a second try.
                  detectSessionInUriPredicate: (uri) => _lock.google.isSignIn(uri),
                ),
              ),
            )
          : _run(_Step.signIn, () async {});
      _cloud = signIn;
      final country = widget.cloud && settings.country == null ? _findCountry(settings) : null;
      if (!kIsWeb) await warmParts();

      await dates;
      await signIn;
      final repo = LedgerRepository(await database, Actor(settings.userId, settings.displayName));
      final ledger = LedgerController(repo, settings);
      await _run(_Step.accounts, () async {
        try {
          await claimBooks(ledger);
        } catch (e) {
          debugPrint('Cash Flow: could not see whose the books are: $e');
        }
        await ledger.load();
      });
      // On the very first run the country sets the currency: worth a moment, never a long wait.
      await country?.timeout(const Duration(milliseconds: 800), onTimeout: () {});
      _slowTimer?.cancel();
      final cloud = CloudSync(ledger, settings);
      if (!mounted) return;
      setState(() {
        _app = MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider.value(value: ledger),
            ChangeNotifierProvider.value(value: cloud),
            ChangeNotifierProvider.value(value: lock),
          ],
          child: const CashFlowApp(),
        );
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _afterFirstScreen(settings, ledger, cloud));
    } catch (error, stack) {
      _slowTimer?.cancel();
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'cash_flow startup',
          context: ErrorDescription(
            'while ${_failed?.plain ?? 'starting'}',
          ),
        ),
      );
      if (mounted) {
        setState(() {
          _error = error;
          _stack = stack;
        });
      }
      _show();
      WidgetsBinding.instance.addPostFrameCallback((_) => _reportFailure());
    }
  }

  /// The error was caught like any other by `CrashReport.watch`. The screen that says so is the first one here, so no other start sends it.
  Future<void> _reportFailure() async {
    final settings = _prefs;
    if (settings == null || !widget.cloud || !CloudConfig.enabled) return;
    try {
      await _cloud;
      CrashReport.instance.start(settings);
    } catch (_) {
      // Without the cloud's client there is nothing to send it with.
    }
  }

  Future<void> _findCountry(SettingsController settings) async {
    try {
      final country = await DeviceRegion.detect();
      if (country != null && settings.country == null) await settings.setCountry(country);
    } catch (_) {
      // The currency can be chosen in Settings.
    }
  }

  /// What the first screen does not need: it is on screen before any of this starts.
  Future<void> _afterFirstScreen(SettingsController settings, LedgerController ledger, CloudSync cloud) async {
    pageMark('cashflow-ready');
    if (!widget.cloud) return;
    if (CloudConfig.enabled) CrashReport.instance.start(settings);
    unawaited(IconShortcuts.start());
    Backups.instance.start(ledger, settings);
    unawaited(_loadItalic());
    // Sync registers the phone for pushes, so Firebase comes before it.
    await Push.initialize();
    unawaited(Notifier.prepare());
    _followLanguage(settings);
    unawaited(cloud.start());
    if (CloudConfig.enabled) {
      InstallReport(settings, ledger: ledger, signedIn: () => cloud.signedIn).start();
      HowToVideos(settings).start();
    }
    Reminders(ledger, settings, dueSources, dayNotes).start();
    _watch(ledger, (a) => a.type == AccountType.savings, () async {
      await goal_notices.loadLibrary();
      goal_notices.GoalNotices(ledger, settings).start();
    });
    _watch(ledger, (a) => a.type == AccountType.bills && a.isShared, () async {
      await todo_notices.loadLibrary();
      todo_notices.TodoNotices(ledger, settings).start();
    });
    unawaited(Ads.start());
  }

  /// What the phone itself keeps in the language of the app.
  static void _followLanguage(SettingsController settings) {
    var said = Language.current;
    settings.addListener(() {
      if (said == Language.current) return;
      said = Language.current;
      unawaited(IconShortcuts.speak());
      unawaited(Notifier.speak());
    });
  }

  /// Italic is drawn in one place, so a deploy leaves it out of the fonts fetched before the first frame (tool/web_cache_bust.dart). Web only: a phone has it already, and there a font loaded this way would stand in for the whole family.
  static Future<void> _loadItalic() async {
    if (!kIsWeb) return;
    try {
      final italic = FontLoader('Roboto')..addFont(rootBundle.load('assets/fonts/roboto-italic.ttf'));
      await italic.load();
    } catch (_) {
      // Slanted by the engine until the next start.
    }
  }

  /// Notices of one type only matter once there is an account of it; on the web their code is fetched then.
  void _watch(LedgerController ledger, bool Function(Account a) wanted, Future<void> Function() start) {
    void check() {
      if (ledger.loading || !ledger.accounts.any(wanted)) return;
      ledger.removeListener(check);
      unawaited(() async {
        try {
          await start();
        } catch (_) {
          ledger.addListener(check);
        }
      }());
    }

    ledger.addListener(check);
    check();
  }

  @override
  Widget build(BuildContext context) {
    final failed = _error == null
        ? null
        : _Failed(step: _failed, error: _error!, stack: _stack, onRetry: _start);
    final settings = _prefs;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 150),
        child:
            _app ??
            _BootShell(
              key: const ValueKey('boot'),
              settings: settings,
              child: settings == null
                  ? failed ?? const SizedBox.shrink()
                  : _Frame(
                      settings: settings,
                      child: failed ?? _Loading(progress: _progress, waitingOn: _slow ? _waitingOn?.label : null),
                    ),
            ),
      ),
    );
  }
}

/// No MaterialApp here: its Navigator would tell the browser it is at `/` and overwrite the address before the real router reads it.
class _BootShell extends StatefulWidget {
  final SettingsController? settings;
  final Widget child;

  const _BootShell({super.key, required this.settings, required this.child});

  @override
  State<_BootShell> createState() => _BootShellState();
}

class _BootShellState extends State<_BootShell> {
  /// The menu's tooltips need an Overlay, which a Navigator would have brought.
  late final _entry = OverlayEntry(builder: (_) => widget.child);

  @override
  void didUpdateWidget(_BootShell old) {
    super.didUpdateWidget(old);
    _entry.markNeedsBuild();
  }

  @override
  void dispose() {
    _entry
      ..remove()
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final system = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final dark = switch (widget.settings?.themeMode ?? ThemeMode.system) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => system,
    };
    final flutter = Language.flutterTexts;
    return Localizations(
      locale: flutter?.locale ?? const Locale('en'),
      delegates: [
        ...?flutter?.delegates,
        if (flutter == null) ...const [DefaultMaterialLocalizations.delegate, DefaultWidgetsLocalizations.delegate],
      ],
      child: Directionality(
        textDirection: Language.current.direction,
        child: Theme(
          data: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
          child: ScaffoldMessenger(child: Overlay(initialEntries: [_entry])),
        ),
      ),
    );
  }
}

/// The app's own frame, drawn from settings alone: the menu or the top bar where the app will put them, and [child] where the page will be. web/index.html draws the same before Flutter is there.
class _Frame extends StatelessWidget {
  final SettingsController settings;
  final Widget child;

  const _Frame({required this.settings, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final page = Scaffold(body: child);
    // Where the router will start, so the menu already marks that page.
    final location = Uri.parse(WidgetsBinding.instance.platformDispatcher.defaultRouteName).path;
    if (context.width < Breakpoints.desktop) {
      return Scaffold(
        appBar: AppBar(automaticallyImplyLeading: false, leading: const Center(child: SidebarIcon())),
        body: child,
      );
    }
    // Looked at, not used: nothing in it can be pressed before the router is there.
    Widget still(Widget menu) => ChangeNotifierProvider.value(
      value: settings,
      child: IgnorePointer(child: ExcludeSemantics(child: menu)),
    );
    if (!isDesktopLike) {
      return Row(
        children: [
          SizedBox(width: 288, child: still(AppMenu(permanent: true, location: location, footer: false))),
          VerticalDivider(width: 1, color: context.cash.hairline),
          Expanded(child: page),
        ],
      );
    }
    final collapsed = settings.sidebarCollapsed;
    return ColoredBox(
      color: scheme.surface,
      child: Row(
        children: [
          SizedBox(
            width: SidebarSize.of(settings),
            child: Material(
              color: scheme.surface,
              child: still(AppSidebar(location: location, collapsed: collapsed, onToggle: () {}, footer: false)),
            ),
          ),
          SizedBox(
            width: SidebarSize.edge,
            child: Center(child: Container(width: 1, color: context.cash.hairline)),
          ),
          Expanded(child: page),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  final double progress;
  final String? waitingOn;

  const _Loading({required this.progress, this.waitingOn});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final track = dark ? const Color(0xFF26302B) : const Color(0xFFDCE5E0);
    final fill = Theme.of(context).colorScheme.primary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandMark(size: 96),
            const SizedBox(height: 28),
            Semantics(
              label: texts.bootLoading,
              value: '${(progress * 100).round()}%',
              child: Container(
                width: 140,
                height: 4,
                decoration: BoxDecoration(
                  color: track,
                  borderRadius: BorderRadius.circular(2),
                ),
                alignment: Alignment.centerLeft,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: progress),
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                  builder: (_, value, _) => FractionallySizedBox(
                    widthFactor: value.clamp(0, 1),
                    child: Container(
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 0,
              child: OverflowBox(
                maxHeight: 60,
                alignment: Alignment.topCenter,
                child: AnimatedOpacity(
                  opacity: waitingOn == null ? 0 : 1,
                  duration: const Duration(milliseconds: 300),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      waitingOn == null ? '' : texts.bootWaiting(waitingOn!),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Failed extends StatelessWidget {
  final _Step? step;
  final Object error;
  final StackTrace? stack;
  final VoidCallback onRetry;

  const _Failed({
    required this.step,
    required this.error,
    required this.stack,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final details =
        'Cash Flow could not start'
        '${step == null ? '' : ' while ${step!.plain}'}.\n\n$error\n\n$stack';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                const Center(child: BrandMark(size: 72)),
                const SizedBox(height: 20),
                Text(
                  texts.bootFailed,
                  style: t.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  step?.failed ?? texts.bootFailedStarting,
                  style: t.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                  ),
                  child: Text(
                    '$error',
                    style: t.bodySmall?.copyWith(fontFamily: 'monospace'),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(texts.tryAgain),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: details));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(texts.detailsCopied)),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: Text(texts.copyDetails),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
