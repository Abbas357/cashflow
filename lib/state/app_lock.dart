import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../core/config/page_base_io.dart' if (dart.library.js_interop) '../core/config/page_base_web.dart';
import '../services/google_check.dart';
import '../services/lock_phone.dart';
import '../services/phone_unlock_io.dart' if (dart.library.js_interop) '../services/phone_unlock_web.dart';
import 'lock_settings.dart';
import 'settings_controller.dart';

/// Whether the books are behind the lock, and what opens it. `LockHost` draws it.
class AppLock extends ChangeNotifier {
  final SettingsController settings;
  final GoogleCheck google;
  final PhoneUnlock _phone;
  final DateTime Function() _now;

  bool locked;

  /// Google named the owner: the lock opens as soon as a new PIN is saved.
  bool newPin = false;

  /// "Forgot PIN?" is on the screen.
  bool forgot = false;

  /// Google is being asked, and what it said last.
  bool waiting = false;
  GoogleAnswer? answer;

  /// Something to say once the app is open again.
  void Function(String text)? onTell;

  AppLock(this.settings, {GoogleCheck? google, this._phone = const PhoneUnlock(), this._now = DateTime.now})
    : google = google ?? GoogleCheck(settings),
      locked = settings.lock.on;

  AppLifecycleListener? _states;
  late String? _user = settings.cloudUserId;
  bool? _phoneHasLock;

  DateTime? _leftAt;
  bool _onErrand = false;
  static DateTime? _errandAt;

  bool _checking = false;
  bool _asked = false;

  /// The question that the phone is showing.
  Object? _asking;
  Duration? _goneWhileAsking;
  Timer? _noAnswer;

  late bool _recentsHidden = settings.hideInRecents;

  LockSettings get _lock => settings.lock;

  /// The phone has a fingerprint, a face, a PIN or a pattern of its own.
  bool get phoneReady => _phoneHasLock ?? false;

  bool get phoneOpens => _lock.phone && phoneReady;

  bool get signedIn => settings.cloudUserId != null;

  /// Without a way back a forgotten PIN would shut someone out of books that have no other copy.
  bool get mayTurnOn => phoneReady || signedIn;

  Duration get waitLeft => _lock.waitLeft(_now());

  void start() {
    _states = AppLifecycleListener(onStateChange: _moved);
    settings.addListener(_onSettings);
    google.arrived.addListener(_arrived);
    _arrived();
    hideWhileAway(_lock.on);
    if (_recentsHidden) unawaited(LockPhone.hideInRecents(true));
    unawaited(_lookAtPhone());
  }

  @override
  void dispose() {
    _states?.dispose();
    _noAnswer?.cancel();
    settings.removeListener(_onSettings);
    google.arrived.removeListener(_arrived);
    super.dispose();
  }

  /// Before the camera, a file picker, the share sheet and other apps: with "At once" that would lock at every photo.
  static void errand() => _errandAt = DateTime.now();

  /// At once when it is not locked.
  Future<void> get whenOpen {
    if (!locked) return Future.value();
    final open = Completer<void>();
    void look() {
      if (locked) return;
      removeListener(look);
      open.complete();
    }

    addListener(look);
    return open.future;
  }

  void _moved(AppLifecycleState state) {
    final away = switch (state) {
      AppLifecycleState.hidden || AppLifecycleState.paused || AppLifecycleState.detached => true,
      AppLifecycleState.inactive || AppLifecycleState.resumed => false,
    };
    if (away) {
      if (_leftAt != null) return;
      final now = _now(), errand = _errandAt;
      _leftAt = now;
      _onErrand = _asking != null || errand != null && now.difference(errand).abs() < const Duration(seconds: 30);
      if (!locked && !_onErrand && _lock.after == 0) lockNow();
      return;
    }
    final left = _leftAt;
    if (left != null) {
      _leftAt = _errandAt = null;
      final gone = _now().difference(left);
      if (_asking case final asking?) {
        _goneWhileAsking = gone;
        // Asked for while the app was on its way out, Android never answers.
        _noAnswer?.cancel();
        _noAnswer = Timer(const Duration(seconds: 2), () {
          if (_asking == asking) _phoneSaid(false);
        });
      } else {
        _judge(gone);
      }
      unawaited(settings.rereadLock());
      unawaited(_lookAtPhone());
    } else if (state == AppLifecycleState.resumed) {
      _askByItself();
    }
  }

  void _judge(Duration gone) {
    // Still with Google: the answer may take longer than the time away allows.
    if (locked && (waiting || settings.pinQuestion != null)) return;
    final minutes = _onErrand && _lock.after == 0 ? 1 : _lock.after;
    // A clock that was set back says nothing about how long it was.
    if (gone >= Duration(minutes: minutes) || gone.isNegative) lockNow();
  }

  void lockNow({bool forgot = false}) {
    if (!_lock.on) return;
    locked = true;
    newPin = _asked = false;
    answer = null;
    this.forgot = forgot;
    notifyListeners();
  }

  void showForgot(bool on) {
    forgot = on;
    answer = null;
    notifyListeners();
  }

  Future<bool> tryPin(String pin) async {
    if (_checking) return false;
    _checking = true;
    try {
      await settings.rereadLock();
      if (!_lock.on) return true;
      if (waitLeft > Duration.zero) return false;
      final right = _lock.isRight(await compute(hashPin, _lock.question(pin)));
      right ? await _opened(byPin: true) : await _keep(_lock.missed(_now()));
      return right;
    } finally {
      _checking = false;
    }
  }

  Future<bool> askPhone() async {
    if (_asking != null) return false;
    final asking = _asking = Object();
    final yes = await _phone.ask();
    // Too late: it was given up, or the PIN has opened the app.
    if (_asking != asking) return false;
    if (yes) {
      await _opened();
    } else {
      _phoneSaid(false);
    }
    return yes;
  }

  void _phoneSaid(bool yes) {
    if (_asking == null) return;
    _asking = null;
    _noAnswer?.cancel();
    unawaited(_phone.stop());
    final gone = _goneWhileAsking;
    _goneWhileAsking = null;
    if (!yes && gone != null) _judge(gone);
  }

  /// Once each time it locks, and only in front: Android shows no prompt over another app.
  void _askByItself() {
    final state = WidgetsBinding.instance.lifecycleState;
    if (!locked || _asked || forgot || newPin || !phoneOpens) return;
    if (state != null && state != AppLifecycleState.resumed) return;
    _asked = true;
    unawaited(askPhone());
  }

  /// Straight from the tap: see [GoogleCheck.ask].
  Future<void> askGoogle() {
    errand();
    return _hear(google.ask);
  }

  /// The answer came back by the app's own address, maybe to an app that has just started again.
  void _arrived() {
    final uri = google.arrived.value;
    if (uri == null) return;
    forgot = true;
    unawaited(_hear(() => google.read(uri)));
  }

  Future<void> _hear(Future<GoogleAnswer?> Function() ask) async {
    waiting = true;
    answer = null;
    notifyListeners();
    GoogleAnswer? said;
    try {
      said = await ask();
    } catch (_) {
      said = GoogleAnswer.failed;
    }
    waiting = false;
    // It may have been opened with the PIN meanwhile.
    if (locked) {
      answer = said;
      newPin = said == GoogleAnswer.same;
    }
    notifyListeners();
  }

  /// Turns the lock on, changes the PIN, or ends a forgotten one. False where it may not be turned on or could not be saved.
  Future<bool> setPin(String pin) async {
    await settings.rereadLock();
    if (!_lock.on && !mayTurnOn) return false;
    final (salt, rounds) = LockSettings.newSalt();
    final hash = await compute(hashPin, (pin, salt, rounds));
    final before = _lock, made = before.withPin((salt, hash, rounds));
    try {
      await settings.setLock(before.on ? made : made.copyWith(phone: phoneReady));
    } catch (e) {
      debugPrint('Cash Flow: could not save the PIN: $e');
      settings.lock = before;
      return false;
    }
    if (locked) await _opened();
    return true;
  }

  Future<void> turnOff() => settings.setLock(LockSettings.off);

  Future<void> setAfter(int minutes) async {
    await settings.rereadLock();
    await settings.setLock(_lock.copyWith(after: minutes));
  }

  /// Off only where Google is a way back.
  Future<void> setPhone(bool on) async {
    if (on ? phoneReady : signedIn) await settings.setLock(_lock.copyWith(phone: on));
  }

  /// Where it cannot be written, such as on a full phone, it still holds until the app is closed.
  Future<void> _keep(LockSettings lock) async {
    try {
      await settings.setLock(lock);
    } catch (e) {
      debugPrint('Cash Flow: could not save the lock: $e');
    }
  }

  Future<void> _opened({bool byPin = false}) async {
    _phoneSaid(true);
    locked = newPin = forgot = false;
    _leftAt = null;
    notifyListeners();
    final lock = _lock;
    if (settings.pinQuestion != null) await settings.setPinQuestion(null);
    if (lock.on && !signedIn && !lock.phone) {
      // Signed out while it was locked: see [_onSettings].
      await turnOff();
    } else if (byPin && lock.phone && _phoneHasLock == false && !lock.toldNoPhone) {
      await _keep(lock.opened().copyWith(toldNoPhone: true));
      onTell?.call(
        signedIn
            ? 'This phone has no screen lock any more, so only the PIN opens Cash Flow.'
            : 'This phone has no screen lock any more, so only the PIN opens Cash Flow. '
                  'Sign in with Google, or a forgotten PIN cannot be replaced.',
      );
    } else if (lock.wrong > 0) {
      await _keep(lock.opened());
    }
  }

  Future<void> _lookAtPhone() async {
    final has = await _phone.ready();
    if (has != _phoneHasLock) {
      _phoneHasLock = has;
      if (has && _lock.toldNoPhone) await settings.setLock(_lock.copyWith(toldNoPhone: false));
      notifyListeners();
    }
    _askByItself();
  }

  void _onSettings() {
    final user = settings.cloudUserId, before = _user;
    _user = user;
    hideWhileAway(_lock.on);
    if (settings.hideInRecents != _recentsHidden) {
      _recentsHidden = settings.hideInRecents;
      unawaited(LockPhone.hideInRecents(_recentsHidden));
    }
    if (!_lock.on && locked) {
      locked = newPin = forgot = false;
      notifyListeners();
    } else if (_lock.on && !locked && before != null && user == null && !phoneOpens) {
      // Signing out took the only way back with it.
      unawaited(turnOff());
    }
  }
}
