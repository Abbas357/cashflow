import 'package:cash_flow/core/config/brand.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/services/crash_report.dart';
import 'package:cash_flow/services/install_report.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show DatabaseException;

/// As the database gives it: the row it was writing is in the text.
class _RowError extends DatabaseException {
  _RowError() : super('INSERT INTO entries (name, amount, note) VALUES (Ahmed, 12500.0, Rent for May)');

  @override
  int? getResultCode() => null;
  @override
  Object? get result => null;
}

StackTrace _at(int line) => StackTrace.fromString(
  '#0      EntryForm._save (package:cash_flow/ui/entry/entry_form_page.dart:$line)\n<asynchronous suspension>',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsController settings;
  late List<Map<String, Object?>> crashes, counts;
  late CrashReport crash;
  late InstallReport install;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  /// A sending of the counts, as when the app goes to the background.
  Future<void> leave() async {
    final binding = TestWidgetsFlutterBinding.instance;
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      binding.handleAppLifecycleStateChanged(state);
    }
    await settle();
  }

  Future<void> start(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues({'country_code': 'PK', 'currency_code': 'PKR', ...saved});
    settings = SettingsController(await SharedPreferences.getInstance());
    crashes = [];
    counts = [];
    crash = CrashReport(
      send: (params) async => crashes.add(params),
      phone: () async => (model: 'Redmi 9A', android: '14'),
    )..start(settings);
    install = InstallReport(settings, signedIn: () => true, send: (_) async {}, sendCounts: (p) async => counts.add(p))
      ..start();
    await settle();
  }

  tearDown(() {
    crash.stop();
    install.stop();
  });

  const told = {'onboarded': true, 'usage_told': true};

  test('a report holds the kind and the place, and nothing of the text, the page or the person', () async {
    await start({...told, 'profile_name': 'Ahmed'});
    crash.caught(_RowError(), _at(41));
    // A browser puts the text first, and names a script of the page by the page's address.
    crash.caught(
      _RowError(),
      StackTrace.fromString(
        'Error: Ahmed 12,500 Rent for May\n'
        '    at Object.b (http://localhost/cashflow/main.dart.js?v=1a2b:12:345)\n'
        '    at c (http://localhost/cashflow/parts-1a2b/main.dart.js_7.part.js:3:4)\n'
        '    at http://localhost/cashflow/main.dart.wasm:wasm-function[88]:0x1f2e\n'
        '    at Rent (wasm://wasm/M384-242e8216:wasm-function[9]:0x40)\n'
        '    at run (http://localhost/cashflow/account/6c1f-ahmed?q=rent:9:9)',
      ),
    );
    await settle();

    expect(crashes, hasLength(2));
    expect(crashes.first, {
      'p_error': '_RowError',
      'p_stack': 'EntryForm._save (package:cash_flow/ui/entry/entry_form_page.dart:41)',
      'p_version': appVersion,
      'p_build': '',
      'p_platform': 'android',
      'p_device': 'Redmi 9A',
      'p_os': '14',
    });
    expect(crashes.last.keys, crashes.first.keys);
    expect(
      crashes.last['p_stack'],
      'main.dart.js:12:345\nmain.dart.js_7.part.js:3:4\nmain.dart.wasm:wasm-function[88]:0x1f2e\n'
      'M384-242e8216:wasm-function[9]:0x40',
    );
    for (final secret in ['Ahmed', 'ahmed', '12500', '12,500', 'Rent', settings.installId, settings.userId]) {
      expect('$crashes', isNot(contains(secret)));
    }
  });

  test('the same error once in a run, five in a run, twenty in a day, and no refusal of a viewer', () async {
    await start(told);
    crash.caught(const ViewOnly(), _at(1));
    crash.caught(StateError('one'), _at(1));
    crash.caught(StateError('two'), _at(1));
    await settle();
    expect(crashes, hasLength(1));
    for (var line = 2; line < 9; line++) {
      crash.caught(StateError('x'), _at(line));
    }
    await settle();
    expect(crashes, hasLength(5));

    final today = DateTime.now().toIso8601String().substring(0, 10);
    await start({...told, 'crash_day': '$today 19'});
    crash.caught(StateError('x'), _at(1));
    crash.caught(StateError('x'), _at(2));
    await settle();
    expect(crashes, hasLength(1));
  });

  test('switched off, or after Delete this information, nothing is sent; switched on again, it is', () async {
    await start(told);
    expect(counts, hasLength(1));

    await settings.chooseUsage(false);
    crash.caught(StateError('x'), _at(1));
    await settings.setBackupSaved();
    await leave();
    expect(crashes, isEmpty);
    expect(counts, hasLength(1));

    await settings.chooseUsage(true);
    final id = settings.installId;
    await InstallReport.delete(settings, remove: (_) async {});
    crash.caught(StateError('x'), _at(1));
    await leave();
    expect(settings.usageOff, isTrue);
    expect(crashes, isEmpty);
    expect(counts, hasLength(1));

    await settings.chooseUsage(true);
    await leave();
    expect(settings.installReported, isNotNull);
    expect(counts, hasLength(2));
    expect(counts.last['p_id'], id);
  });

  test('the counts hold only their names and the values of their lists', () async {
    await start({
      ...told,
      'types_opened': ['debt', 'expense', 'todo', 'nonsense'],
    });
    await settings.setGuideEnd('expense', finished: true);
    await settings.setGuideEnd('expense', finished: false);
    await settings.setGuideEnd('debt', finished: false);
    await settings.setGuideEnd('nonsense', finished: true);
    await leave();
    expect(counts.last, {
      'p_id': settings.installId,
      'p_version': appVersion,
      'p_language': 'en',
      'p_signed_in': true,
      'p_types': 'expense,debt',
      'p_guides': 'expense:finished,debt:skipped',
      'p_backup': false,
      'p_shortcut': false,
    });

    final sent = counts.length;
    await leave();
    expect(counts, hasLength(sent));
  });

  test('an installation from before is sent for only once its notice was shown, and never when it had deleted', () async {
    await start({'onboarded': true, 'install_reported': 'PK|PKR|android'});
    crash.caught(StateError('x'), _at(1));
    await leave();
    expect(crashes, isEmpty);
    expect(counts, isEmpty);

    // Try again after a failed start: the error waits for the notice of the settings read then.
    settings = SettingsController(await SharedPreferences.getInstance());
    crash.start(settings);
    install.stop();
    install = InstallReport(settings, signedIn: () => true, send: (_) async {}, sendCounts: (p) async => counts.add(p))
      ..start();
    await settings.chooseUsage(true);
    await leave();
    expect(crashes, hasLength(1));
    expect(counts.single.containsKey('p_first_entry'), isFalse);

    await start({'onboarded': true, 'install_stats_off': true});
    expect(settings.usageOff, isTrue);
  });
}
