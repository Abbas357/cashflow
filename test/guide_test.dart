import 'package:cash_flow/app.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/ui/entry/entry_form_page.dart';
import 'package:cash_flow/ui/guide/guide_controller.dart';
import 'package:cash_flow/ui/parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  // As lib/boot.dart does on phones; inside a widget test a part would wait for ever.
  setUpAll(warmParts);

  late LedgerRepository repo;
  late SettingsController settings;
  late LedgerController ledger;

  /// The app is started, or started again on the same data.
  Future<GuideController> open() async {
    settings = SettingsController(await SharedPreferences.getInstance());
    ledger = LedgerController(repo, settings);
    await ledger.load();
    return GuideController(ledger, settings, null);
  }

  Future<GuideController> firstRun({bool onboarded = false}) async {
    SharedPreferences.setMockInitialValues({'onboarded': onboarded});
    final db = await AppDatabase.openWith(databaseFactoryFfi, inMemoryDatabasePath);
    repo = LedgerRepository(db, const Actor('user-1', 'Ali'));
    return open();
  }

  /// Whether the walkthrough opens by itself in the account.
  Future<bool> starts(GuideController guide, Account a) async {
    await ledger.selectAccount(ledger.accounts.firstWhere((x) => x.id == a.id));
    await guide.look('/account/${a.id}');
    return guide.steps != null;
  }

  Future<void> entry(Account a) =>
      repo.addEntry(accountId: a.id, type: EntryType.cashIn, amount: 100, note: 'Pay', occurredAt: DateTime.now());

  group('starts', () {
    tearDown(() => repo.db.close());

    test('on the first run, once the welcome is over, and again while nothing is written', () async {
      var guide = await firstRun();
      final personal = ledger.current!;
      expect(await starts(guide, personal), isFalse);
      await settings.setOnboarded();
      await guide.look('/account/${personal.id}/cash-out');
      expect(guide.steps, isNull, reason: 'it leads through Cash In first');
      expect(await starts(guide, personal), isTrue);

      guide = await open();
      expect(await starts(guide, personal), isTrue);
      await entry(personal);
      guide = await open();
      expect(await starts(guide, personal), isFalse);
    });

    test('not over a first entry that is saved while its part is on the way', () async {
      final guide = await firstRun(onboarded: true);
      final loans = await ledger.createAccount('Loans', type: AccountType.debt);
      await ledger.selectAccount(ledger.accounts.firstWhere((x) => x.id == loans.id));
      final opening = guide.look('/account/${loans.id}');
      await entry(loans);
      await opening;
      expect(guide.steps, isNull);
    });

    test('in the first account of a type, and not in the next one after it was skipped', () async {
      final guide = await firstRun(onboarded: true);
      expect(await starts(guide, ledger.current!), isFalse);

      final loans = await ledger.createAccount('Loans', type: AccountType.debt);
      expect(await starts(guide, loans), isTrue);
      expect(guide.steps, typeGuide(AccountType.debt));
      guide.finish();
      expect(guide.steps, isNull);
      expect(await starts(guide, loans), isFalse);

      await repo.deleteAccount(loans.id);
      await ledger.reload();
      expect(await starts(guide, await ledger.createAccount('Friends', type: AccountType.debt)), isFalse);
      expect(await guide.show(), isTrue);
    });

    test('not in a second account of a type, one from elsewhere, or one that can only be viewed', () async {
      final guide = await firstRun(onboarded: true);
      final synced = await repo.createAccount('Shop', type: AccountType.shop);
      await ledger.syncArrived();
      expect(await starts(guide, synced), isFalse);
      expect(await starts(guide, await ledger.createAccount('Shop 2', type: AccountType.shop)), isFalse);

      final flat = await ledger.createAccount('Flat', type: AccountType.rent);
      await repo.db.update('accounts', {'role': AccountRole.viewer.name});
      await ledger.reload();
      expect(await starts(guide, flat), isFalse);
      expect(guide.canShow, isFalse);
    });
  });

  testWidgets('leads through the form, holds on a tap in the dark, and Skip ends it there', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await firstRun();
      await settings.setOnboarded();
    });
    addTearDown(() => tester.runAsync(() => repo.db.close()));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: ledger),
        ],
        child: const CashFlowApp(),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
    }

    await settle();
    expect(find.text('1 of 7'), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.text('Cash Out')));
    await settle();
    expect(find.byType(EntryFormPage), findsNothing);
    expect(find.text('1 of 7'), findsOneWidget);

    await tester.tap(find.text('Cash In'));
    await settle();
    expect(find.text('2 of 7'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await settle();
    expect(find.text('2 of 7'), findsOneWidget, reason: 'the amount is still empty');

    // Closed without saving: back at the button that opens it.
    await tester.binding.handlePopRoute();
    await settle();
    expect(find.byType(EntryFormPage), findsNothing);
    expect(find.text('1 of 7'), findsOneWidget);

    await tester.tap(find.text('Cash In'));
    await settle();
    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(find.text('You can start it again from Help.'), findsOneWidget);
    await settle();
    expect(find.text('2 of 7'), findsNothing);
    expect(find.byType(EntryFormPage), findsOneWidget);
    expect(settings.guideSeen, {'expense'});
    expect(await tester.runAsync(() => repo.isEmpty(ledger.current!.id)), isTrue);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
