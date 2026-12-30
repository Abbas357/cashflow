import 'package:flutter/foundation.dart';

import '../../core/routing/app_router.dart';
import '../../data/models/models.dart';
import '../../services/cloud_sync.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../parts.dart';
import 'spot.dart';

/// Decides when the walkthrough opens. `guide_layer.dart` draws it and leads from step to step.
class GuideController extends ChangeNotifier {
  final LedgerController ledger;
  final SettingsController settings;
  final CloudSync? cloud;

  GuideController(this.ledger, this.settings, this.cloud);

  /// Null while no walkthrough is open.
  List<GuideStep>? steps;

  /// Counts the times it was opened, so each one starts at the first step.
  int run = 0;

  Account? _account;
  /// The page last asked about, and whether it was asked again while a walkthrough was being fetched.
  String _path = '';
  bool _again = false;
  bool _starting = false;
  bool _disposed = false;

  /// Set while a notice is open, which no walkthrough may cover.
  bool held = false;

  /// One is open or about to open.
  bool get busy => _starting || steps != null;

  bool get canShow => (ledger.current?.canEdit ?? false) && (ledger.current?.type?.ready ?? false);

  /// The first sync may replace the starter account with the person's own.
  bool get _firstSync =>
      (cloud?.signedIn ?? false) &&
      cloud!.lastSynced == null &&
      !const {SyncState.synced, SyncState.failed, SyncState.offline}.contains(cloud!.status);

  /// Opens by itself in a new account that waits for it. Asked again whenever the page, the account or the sync changes.
  Future<void> look(String path) async {
    _path = path;
    if (steps != null) {
      if (ledger.current?.id != _account?.id || !canShow) _close();
      return;
    }
    if (_starting) {
      _again = true;
      return;
    }
    final a = _waiting;
    if (a == null) return;
    _starting = true;
    _again = false;
    try {
      await _isOver(a) ? await settings.setGuideDue(a.id, false) : await _open(a, byItself: true);
    } finally {
      _starting = false;
    }
    if (_again && !_disposed) await look(_path);
  }

  /// The open account, when its walkthrough may open by itself on this page.
  Account? get _waiting {
    final a = ledger.current;
    if (a == null || held || ledger.loading || !canShow || _firstSync) return null;
    // The form of an account that a sync took away is still open.
    if (Routes.isForm(_path) && !_path.startsWith(Routes.account(a.id))) return null;
    // It leads through Cash In first, and a shortcut on the icon can open Cash Out.
    if (_path.endsWith(Routes.newEntry(EntryType.cashOut, a.id))) return null;
    return settings.onboarded && Routes.carriesView(_path) && settings.guideDue.contains(a.id) ? a : null;
  }

  Future<bool> _isOver(Account a) async => settings.guideSeen.contains(a.type!.name) || !await ledger.repo.isEmpty(a.id);

  /// Show me around, on the Help page: also in an account that is full. False when its part could not be loaded.
  Future<bool> show() async {
    final a = ledger.current;
    if (a == null || !canShow) return false;
    if (steps != null) _close();
    return _open(a);
  }

  Future<bool> _open(Account a, {bool byItself = false}) async {
    final type = a.type!;
    try {
      await Future.wait([guidePart.load(), ?typeParts[type]?.load()]);
    } catch (_) {
      return false;
    }
    // Its part can take a while to arrive: by now something may be written, or another page be open.
    if (byItself && await _isOver(a)) return false;
    if (_disposed || ledger.current?.id != a.id || !canShow || byItself && _waiting == null) return false;
    _account = a;
    steps = typeGuide(type);
    run++;
    notifyListeners();
    return true;
  }

  /// It was seen to the end or skipped, so it does not open by itself for this type again.
  void finish({bool skipped = false}) {
    final a = _account;
    if (a == null) return;
    settings.setGuideEnd(a.type!.name, finished: !skipped);
    settings.setGuideSeen(a.type!.name);
    settings.setGuideDue(a.id, false);
    _close();
  }

  void _close() {
    steps = null;
    _account = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
