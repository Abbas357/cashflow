import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/app.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/l10n/shared_texts.dart';
import 'package:cash_flow/services/google_check.dart';
import 'package:cash_flow/services/notifier.dart';
import 'package:cash_flow/services/pdf_report.dart';
import 'package:cash_flow/state/app_lock.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/ui/lock/lock_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _owner = 'f0000000-0000-4000-8000-000000000001';

/// The words of a PDF, whose fonts are the plain Latin ones.
String _words(Uint8List pdf) {
  final text = latin1.decode(pdf), out = StringBuffer();
  for (final m in RegExp(r'stream\r?\n').allMatches(text)) {
    try {
      final page = latin1.decode(zlib.decode(pdf.sublist(m.end, text.indexOf('endstream', m.end))));
      for (final run in RegExp(r'\[(.*?)\]\s*TJ').allMatches(page)) {
        out.writeln([for (final w in RegExp(r'\((.*?)\)').allMatches(run[1]!)) w[1]].join());
      }
    } catch (_) {
      // "endstream", or a font.
    }
  }
  return '$out';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late SettingsController settings;
  late LedgerController ledger;
  late DateTime now;

  Future<SettingsController> restarted() async => SettingsController(await SharedPreferences.getInstance());

  AppLock lockOf(SettingsController s, {http.Client? google}) => AppLock(
    s,
    google: GoogleCheck(s, client: google, url: 'https://cloud.test'),
    now: () => now,
  );

  setUp(() async {
    now = DateTime(2026, 12, 30, 9);
    SharedPreferences.setMockInitialValues({'onboarded': true, 'profile_name': 'Abbas', 'usage_told': true});
    settings = await restarted();
    final dir = await Directory.systemTemp.createTemp('cash_flow_lock');
    final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
    ledger = LedgerController(LedgerRepository(db, Actor(settings.userId, 'Abbas')), settings);
    await ledger.load();
  });

  test('only the PIN opens it, the PIN is not kept, and the wait outlives a restart', () async {
    await settings.setCloudUser(_owner);
    expect(await lockOf(settings).setPin('4821'), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect([for (final k in prefs.getKeys()) '${prefs.get(k)}'].join('\n'), isNot(contains('4821')));

    var lock = lockOf(settings = await restarted());
    expect(lock.locked, isTrue);
    for (var i = 0; i < 5; i++) {
      expect(await lock.tryPin('1111'), isFalse);
    }
    lock = lockOf(settings = await restarted());
    expect(lock.waitLeft, const Duration(seconds: 30));
    expect(await lock.tryPin('4821'), isFalse);
    now = now.add(const Duration(seconds: 31));
    expect(await lock.tryPin('1111'), isFalse);
    expect(lock.waitLeft, const Duration(minutes: 1));
    now = now.add(const Duration(minutes: 1));
    expect(await lock.tryPin('4821'), isTrue);
    expect(lock.locked, isFalse);
  });

  test('without a way back the lock cannot be turned on', () async {
    final lock = lockOf(settings);
    expect(await lock.setPin('4821'), isFalse);
    expect(settings.lock.on, isFalse);
  });

  test(
    'Forgot PIN: another Google account deletes nothing and opens nothing, the same one asks for a new PIN',
    () async {
      await settings.setCloudUser(_owner);
      final home = ledger.accounts.first;
      await ledger.addEntry(account: home.id, type: EntryType.cashIn, amount: 12500, at: now);
      await lockOf(settings).setPin('4821');
      final books = jsonEncode(await ledger.repo.dump());

      var who = 'f0000000-0000-4000-8000-000000000002';
      final asked = <String>[];
      final lock = lockOf(
        settings,
        google: MockClient((r) async {
          asked.add(r.url.path);
          return http.Response(
            jsonEncode({
              'access_token': 't',
              'user': {'id': who},
            }),
            200,
          );
        }),
      )..start();
      addTearDown(lock.dispose);
      Future<void> answer() async {
        await settings.setPinQuestion('verifier');
        expect(lock.google.isSignIn(Uri.parse('com.finance.cashflow://login-callback/?code=abc')), isFalse);
        await pumpEventQueue();
      }

      await answer();
      expect(lock.answer, GoogleAnswer.another);
      expect((lock.locked, lock.newPin), (true, false));
      expect(settings.cloudUserId, _owner);
      expect(jsonEncode(await ledger.repo.dump()), books);
      expect(asked, ['/auth/v1/token', '/auth/v1/logout']);

      who = _owner;
      await answer();
      expect((lock.locked, lock.newPin), (true, true));
      await lock.setPin('9753');
      expect(lock.locked, isFalse);
      expect(await (lockOf(await restarted())).tryPin('9753'), isTrue);
      expect(jsonEncode(await ledger.repo.dump()), books);
    },
  );

  test('a backup file holds nothing of the lock, and a restore leaves it as it is', () async {
    await settings.setCloudUser(_owner);
    final before = await ledger.repo.dump();
    await lockOf(settings).setPin('4821');
    final file = await ledger.repo.dump();
    expect(jsonEncode(file), jsonEncode(before));
    final kept = settings.lock.write();
    await ledger.repo.restore(file);
    await ledger.reload();
    expect((await restarted()).lock.write(), kept);
  });

  testWidgets('hidden amounts are off the screen of the cash book and still on its paper', (tester) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(
      () => ledger.addEntry(
        account: ledger.accounts.first.id,
        type: EntryType.cashIn,
        amount: 12500,
        at: DateTime.now(),
        note: 'Salary',
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: ledger),
        ],
        child: const CashFlowApp(),
      ),
    );
    await settle();
    final sum = find.textContaining('12,500', findRichText: true), dots = find.textContaining('••••');
    expect(sum, findsWidgets);
    expect(dots, findsNothing);
    await tester.tap(find.byTooltip('Hide amounts'));
    await settle();
    expect(find.text('Salary'), findsOneWidget);
    expect(sum, findsNothing);
    expect(dots, findsWidgets);

    final entries = (await tester.runAsync(() => ledger.repo.entries(accountId: ledger.accounts.first.id)))!;
    final sections = [ReportSection('Personal', entries)];
    expect(reportCsv(sections), contains('12500.00'));
    final paper = await tester.runAsync(
      () => PdfReport.build(title: 'Personal', periodLabel: 'All', profile: const ReportProfile(), sections: sections),
    );
    expect(_words(paper!), allOf(contains('12,500'), isNot(contains('•'))));

    await tester.tap(find.byTooltip('Show amounts'));
    await settle();
    expect(sum, findsWidgets);

    // Nothing of the books is drawn or read out behind the lock, and what was open is still there after it.
    final lock = tester.element(find.byWidgetPredicate((w) => '${w.runtimeType}' == 'GuideHost')).read<AppLock>();
    await tester.runAsync(() async {
      await settings.setCloudUser(_owner);
      await lock.setPin('4821');
    });
    lock.lockNow();
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsOneWidget);
    expect(sum, findsNothing);
    expect(find.text('Salary'), findsNothing);
    await tester.runAsync(() => lock.tryPin('4821'));
    await tester.pumpAndSettle();
    expect(find.text('Salary'), findsOneWidget);
  });

  test('with the lock on a notification names nothing', () async {
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final shown = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'initialize') return true;
      if (call.method == 'pendingNotificationRequests') return <Object?>[];
      if (call.method == 'show' || call.method == 'zonedSchedule') {
        final a = call.arguments as Map;
        shown.add('${a['title']}: ${a['body']}');
      }
      return null;
    });
    await settings.setCloudUser(_owner);
    await lockOf(settings).setPin('4821');
    Notifier.plain = () => settings.plainNotices;
    addTearDown(() => Notifier.plain = () => false);
    await Notifier.show('Money lent', 'Ali Raza owes 12,500', reminder: true);
    await Notifier.show('Home', 'Sara added Cash In 12,500');
    await Notifier.schedule([(700000, DateTime.now().add(const Duration(days: 1)), 'Money lent', 'Ali Raza owes 12,500', null)], firstId: 700000);
    expect(shown, [
      'Cash Flow: ${texts.plainReminder}',
      'Cash Flow: ${texts.plainChange}',
      'Cash Flow: ${texts.plainReminder}',
    ]);
  });
}
