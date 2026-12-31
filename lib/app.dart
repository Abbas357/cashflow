import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/formatters.dart';
import 'core/utils/platform.dart';
import 'data/models/models.dart';
import 'l10n/language.dart';
import 'l10n/shared_texts.dart';
import 'services/ads/ads.dart';
import 'services/cloud_sync.dart';
import 'services/icon_shortcuts.dart';
import 'services/notifier.dart';
import 'services/update_check.dart';
import 'state/app_lock.dart';
import 'state/ledger_controller.dart';
import 'state/open_thing.dart';
import 'state/settings_controller.dart';
import 'ui/backup/send_backup.dart';
import 'ui/guide/guide_controller.dart';
import 'ui/guide/guide_host.dart';
import 'ui/lock/lock_host.dart';
import 'ui/welcome/usage_notice.dart';
import 'ui/welcome/welcome_dialog.dart';

class CashFlowApp extends StatefulWidget {
  final String initialLocation;

  const CashFlowApp({super.key, this.initialLocation = Routes.home});

  @override
  State<CashFlowApp> createState() => _CashFlowAppState();
}

class _CashFlowAppState extends State<CashFlowApp> {
  late final LedgerController _ledger = context.read<LedgerController>();
  late final SettingsController _settings = context.read<SettingsController>();
  late final CloudSync? _cloud = context.read<CloudSync?>();
  late final GoRouter _router = buildRouter(_ledger, initialLocation: widget.initialLocation, onNoBook: _sayNoBook);
  late final AppLock _lock = context.read<AppLock?>() ?? AppLock(_settings);
  bool _mirrorQueued = false;
  bool _welcomeChecked = false;
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final _updates = UpdateCheck(_offerReload);
  late final _guide = GuideController(_ledger, _settings, _cloud)
    ..addListener(_afterGuide)
    ..addListener(_coverAds);
  bool _reloadWaits = false;
  bool _refusing = false;
  bool _telling = false;
  bool _copyLooked = false;
  EntryType? _shortcut;

  @override
  void initState() {
    super.initState();
    _updates.start();
    _lock
      ..onTell = _tell
      ..addListener(_coverAds)
      ..addListener(_queueMirror)
      ..start();
    _coverAds();
    _cloud?.addListener(_offerPendingJoin);
    _cloud?.addListener(_queueMirror);
    _cloud?.onOpenAccount = _openAccount;
    Notifier.onOpenThing = _openThing;
    IconShortcuts.onOpen = _openShortcut;
    _ledger.onRefused = _sayRefused;
    _ledger.addListener(_queueMirror);
    _router.routerDelegate.addListener(_queueMirror);
    _queueMirror();
  }

  @override
  void dispose() {
    _updates.dispose();
    _cloud?.removeListener(_offerPendingJoin);
    _cloud?.removeListener(_queueMirror);
    _cloud?.onOpenAccount = null;
    Notifier.onOpenThing = null;
    IconShortcuts.onOpen = null;
    _ledger.onRefused = null;
    _ledger.removeListener(_queueMirror);
    _router.routerDelegate.removeListener(_queueMirror);
    _router.dispose();
    _guide.dispose();
    _lock.dispose();
    super.dispose();
  }

  /// An ad may not be covered, so it is taken away.
  void _coverAds() => Ads.covered.value = _lock.locked || _guide.steps != null;

  void _tell(String text) =>
      _messenger.currentState?.showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 12)));

  void _queueMirror() {
    if (_mirrorQueued) return;
    _mirrorQueued = true;
    // After the frame, so the router has reported its own address before this one replaces it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mirrorQueued = false;
      _mirror();
      _welcomeOnFirstOpen();
      if (mounted) _guide.look(_router.routerDelegate.currentConfiguration.uri.path).then((_) => _tellUsage()).then((_) => _offerCopy());
    });
  }

  void _welcomeOnFirstOpen() {
    if (_welcomeChecked || !mounted) return;
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    final context = _router.routerDelegate.navigatorKey.currentContext;
    if (path.isEmpty || context == null) return;
    _welcomeChecked = true;
    if (_settings.onboarded) return;
    if ((_cloud?.signedIn ?? false) || _settings.name.trim().isNotEmpty) {
      // Told already: the Welcome was open, and Google took the whole tab.
      _settings.usageTold ? _settings.welcomed() : _settings.setOnboarded();
      return;
    }
    // Whoever comes in by an invitation signs in without the Welcome, and is not a new install at the next start.
    Routes.isLedger(path) ? showWelcome(context) : _settings.keepFormats();
  }

  /// Once, for whoever used the app before there were crash reports and counts. None is sent before.
  Future<void> _tellUsage() async {
    if (_telling || !mounted || !_settings.onboarded || _settings.usageTold || _settings.usageOff) return;
    if (!(_cloud?.available ?? false) || _guide.busy) return;
    final context = _router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !Routes.isLedger(_router.routerDelegate.currentConfiguration.uri.path)) return;
    // Something is open over the page: a form, a sheet, another dialog.
    if (Navigator.of(context).canPop()) return;
    _telling = _guide.held = true;
    await _settings.chooseUsage(await showUsageNotice(context));
    _telling = _guide.held = false;
    _queueMirror();
  }

  /// Looked at once a run, for books that are nowhere else.
  Future<void> _offerCopy() async {
    // Under the lock the bar would come and go unseen.
    if (_copyLooked || _lock.locked || _telling || !mounted || !_settings.onboarded || _guide.busy || _reloadWaits) return;
    final context = _router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !Routes.isLedger(_router.routerDelegate.currentConfiguration.uri.path)) return;
    if (Navigator.of(context).canPop()) return;
    _copyLooked = true;
    // Books tied to an account stay in the cloud when the sign in runs out by itself.
    if ((_cloud?.signedIn ?? false) || _settings.cloudUserId != null) return;
    if (!_settings.copyToAsk(DateTime.now())) return;
    if (await _ledger.repo.entryCount() < 20 || !mounted) return;
    await _settings.setCopyAsked(DateTime.now());
    _messenger.currentState?.showSnackBar(
      SnackBar(
        content: Text(texts.booksOnlyHere(deviceKind)),
        duration: const Duration(seconds: 10),
        persist: false,
        showCloseIcon: true,
        actionOverflowThreshold: 0.5,
        action: SnackBarAction(
          label: texts.backupSend,
          onPressed: () {
            final context = _router.routerDelegate.navigatorKey.currentContext;
            if (context != null) sendBackup(context, _ledger);
          },
        ),
      ),
    );
  }

  /// replaceState, not pushState, so Back leaves the page instead of stepping through every filter tap.
  void _mirror() {
    if (!mounted) return;
    final uri = _router.routerDelegate.currentConfiguration.uri;
    final id = _ledger.current?.id;
    if (id == null || !Routes.carriesView(uri.path)) return;
    final popup = uri.pathSegments.skip(2).map((s) => '/$s').join();
    // Its account was taken away by a sync: the form stays with what was typed, and Save says so.
    if (Routes.isForm(uri.path) && _ledger.nameOf(uri.pathSegments[1]) == null) return;
    final want = Routes.withQuery('${Routes.account(id)}$popup', _ledger.viewQuery);
    if (want == uri.toString()) return;
    final context = _router.routerDelegate.navigatorKey.currentContext;
    if (context == null) return;
    Router.neglect(context, () => _router.go(want));
  }

  /// A dialog, not a bar: much is saved from a sheet, which would lie over a bar.
  Future<void> _sayRefused(ViewOnly why) async {
    final context = _router.routerDelegate.navigatorKey.currentContext;
    if (_refusing || context == null) return;
    _refusing = true;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(texts.notSaved),
        content: Text('$why'),
        actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(texts.ok))],
      ),
    );
    _refusing = false;
    if (mounted) await _ledger.syncArrived();
  }

  Future<void> _openAccount(String id) async {
    final account = _ledger.accounts.where((a) => a.id == id).firstOrNull;
    if (account != null) await _ledger.selectAccount(account);
    _router.go(Routes.account(id));
  }

  Future<void> _openThing(String accountId, String id) async {
    // Its account may be gone since the reminder was set.
    if (!_ledger.accounts.any((a) => a.id == accountId)) return;
    await _openAccount(accountId);
    openThing.value = (accountId, id);
  }

  /// The form waits for the lock: under it, its keyboard would open over the PIN.
  Future<void> _openShortcut(EntryType type) async {
    final waiting = _shortcut != null;
    _shortcut = type;
    if (waiting) return;
    await _lock.whenOpen;
    // Before the address changes: [_mirror] would write over it while the entries are read.
    final book = _settings.onboarded ? _ledger.bookToAdd : null;
    if (book != null && book.id != _ledger.current?.id) await _ledger.selectAccount(book);
    final asked = _shortcut!;
    _shortcut = null;
    if (mounted && _guide.steps == null) _router.go(Routes.newEntry(asked, Routes.openBook));
  }

  Future<void> _sayNoBook() async {
    // At a start on the web the messenger is not there yet.
    await WidgetsBinding.instance.endOfFrame;
    await _lock.whenOpen;
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texts.noCashBook)));
  }

  /// On the web the Google round trip lands on the start page, so a scanned invitation opens again once signed in.
  void _offerPendingJoin() {
    if (!(_cloud?.signedIn ?? false)) return;
    if (_settings.pendingDeleteAccount) {
      _settings.setPendingDeleteAccount(false);
      _router.go(Routes.deleteAccount);
      return;
    }
    final code = _settings.pendingJoin;
    if (code == null) return;
    _settings.setPendingJoin(null);
    _router.go(Routes.join(code));
  }

  void _offerReload() {
    _reloadWaits = true;
    if (_guide.steps != null) return;
    final bar = _messenger.currentState?.showSnackBar(
      SnackBar(
        content: Text(texts.updateReady),
        duration: const Duration(days: 1),
        action: SnackBarAction(label: texts.reload, onPressed: UpdateCheck.reload),
      ),
    );
    // The walkthrough takes every bar away, also one still in line, and this one is offered only once.
    bar?.closed.then((why) {
      if (why != SnackBarClosedReason.hide) _reloadWaits = false;
    });
  }

  void _afterGuide() {
    if (_guide.steps != null) return;
    if (_reloadWaits) _offerReload();
    _queueMirror();
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.select<SettingsController, ThemeMode>((s) => s.themeMode);
    final flutter = context.select<SettingsController, FlutterTexts?>((_) => Language.flutterTexts);
    return MaterialApp.router(
      title: 'Cash Flow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: mode,
      locale: flutter?.locale,
      localizationsDelegates: flutter?.delegates,
      supportedLocales: [flutter?.locale ?? const Locale('en', 'US')],
      routerConfig: _router,
      scaffoldMessengerKey: _messenger,
      builder: (_, child) => _Formats(child: LockHost(_lock, child: GuideHost(_guide, child: child!))),
    );
  }
}

/// What Settings and the open account say of the language, amounts and times, for the pages that are open and for the time pickers.
class _Formats extends StatefulWidget {
  final Widget child;

  const _Formats({required this.child});

  @override
  State<_Formats> createState() => _FormatsState();
}

class _FormatsState extends State<_Formats> {
  /// Told after a change of the settings too.
  late final LedgerController _ledger = context.read<LedgerController>();
  Object _shown = _now;

  static Object get _now => (Fmt.currency, Fmt.grouping, Fmt.decimals, Fmt.symbolAfter, Fmt.clock24, Language.current);

  @override
  void initState() {
    super.initState();
    _ledger.addListener(_look);
  }

  @override
  void dispose() {
    _ledger.removeListener(_look);
    super.dispose();
  }

  /// Nobody listens to [Fmt] or to the texts, so the pages that are open are drawn again. They keep what is typed in them.
  void _look() {
    if (_shown == _now) return;
    _shown = _now;
    void again(Element e) {
      e.markNeedsBuild();
      e.visitChildren(again);
    }

    context.visitChildElements(again);
  }

  @override
  Widget build(BuildContext context) {
    // Until a clock is chosen, the time pickers follow the phone.
    final chosen = context.select<SettingsController, bool?>((s) => s.chosenClock);
    final media = MediaQuery.of(context);
    return Directionality(
      textDirection: Language.current.direction,
      child: MediaQuery(data: chosen == null ? media : media.copyWith(alwaysUse24HourFormat: chosen), child: widget.child),
    );
  }
}
