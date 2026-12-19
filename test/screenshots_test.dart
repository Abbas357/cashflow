// Renders key screens to PNG for a visual check.
//
//   flutter test test/screenshots_test.dart --dart-define=SHOTS=<dir>
//
// Skipped unless SHOTS is set.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cash_flow/app.dart';
import 'package:cash_flow/core/theme/app_theme.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/services/cloud_sync.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/ui/accounts/accounts_page.dart';
import 'package:cash_flow/ui/accounts/new_account_page.dart';
import 'package:cash_flow/ui/accounts/type_icon.dart';
import 'package:cash_flow/ui/debt/debt_form.dart';
import 'package:cash_flow/ui/debt/person_pane.dart';
import 'package:cash_flow/ui/help/help_page.dart';
import 'package:cash_flow/ui/home/widgets/account_switcher.dart';
import 'package:cash_flow/ui/navigation/app_menu.dart';
import 'package:cash_flow/ui/reports/insights_page.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _out = String.fromEnvironment('SHOTS');
const _fonts = String.fromEnvironment('FONTS', defaultValue: 'E:/dev/flutter/bin/cache/artifacts/material_fonts');

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    // Matched ignoring capitals: the font files are named differently on Linux.
    final all = Directory(_fonts).listSync().whereType<File>().toList();
    for (final f in files) {
      final bytes = all.firstWhere((x) => x.uri.pathSegments.last.toLowerCase() == f).readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  const roboto = ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf'];
  await load('Roboto', roboto);
  // Text with no family falls back to the test font, which draws boxes.
  await load('FlutterTest', roboto);
  await load('MaterialIcons', ['materialicons-regular.otf']);
}

/// Signed out, with sign-in on offer, for the welcome popup.
class _Cloud extends CloudSync {
  _Cloud(super.ledger, super.settings);

  @override
  bool get available => true;
  @override
  bool get signedIn => false;
}

/// [typed] adds an account given a type by hand, and one with a type only a
/// newer app knows. [fresh] is someone opening the app for the first time.
/// [debts] opens on a Debt Tracker with people in it, shared with you to
/// view only when [viewer].
Future<(SettingsController, LedgerController)> _seed({
  bool dark = false,
  bool typed = false,
  bool fresh = false,
  bool debts = false,
  bool viewer = false,
}) async {
  SharedPreferences.setMockInitialValues({
    'theme_mode': dark ? 'dark' : 'light',
    if (!fresh) ...{'profile_name': 'Abbas Khan', 'onboarded': true},
  });
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsController(prefs);
  // A file of its own: an in-memory database would be shared by every scene.
  final db = await AppDatabase.openWith(databaseFactoryFfi, '${Directory.systemTemp.createTempSync('shots').path}/cash_flow.db');
  final repo = LedgerRepository(db, Actor(settings.userId, settings.displayName));
  final flat = await repo.createAccount('Flat Expenditures');
  await repo.createAccount('Construction');
  await repo.createAccount('Home Expenses');
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  Future<Entry> add(int daysAgo, int h, int m, EntryType t, double amt, String note) => repo.addEntry(
    accountId: flat.id,
    type: t,
    amount: amt,
    note: note,
    occurredAt: today.subtract(Duration(days: daysAgo)).add(Duration(hours: h, minutes: m)),
  );

  for (var month = 5; month >= 1; month--) {
    final d = month * 30;
    await add(d + 2, 10, 0, EntryType.cashIn, 85000 + month * 1500, 'Salary');
    await add(d, 9, 20, EntryType.cashOut, 2000 + month * 300, 'Chikado');
    await add(d - 3, 19, 0, EntryType.cashOut, 18000, 'Rent');
    await add(d - 6, 13, 10, EntryType.cashOut, 6500 + month * 900, 'Groceries');
    await add(d - 9, 8, 45, EntryType.cashOut, 3200, 'Fare to office');
  }
  await add(40, 20, 0, EntryType.cashOut, 640, 'Shop: milk and bread');
  await add(25, 11, 0, EntryType.cashOut, 4300, 'Electricity bill');
  await add(12, 9, 0, EntryType.cashOut, 180, 'Buttermilk');
  await add(18, 10, 0, EntryType.cashIn, 92000, 'Salary');
  await add(16, 19, 0, EntryType.cashOut, 18000, 'Rent');
  await add(3, 9, 22, EntryType.cashOut, 150, 'Fare to office');
  await add(3, 9, 22, EntryType.cashOut, 2000, 'Chikado');
  await add(3, 9, 23, EntryType.cashOut, 130, 'Nashta');
  final milk = await add(3, 19, 30, EntryType.cashOut, 100, 'Milk');
  await add(3, 19, 30, EntryType.cashOut, 30, 'Roti');
  await add(2, 9, 25, EntryType.cashOut, 200, 'Fare to office');
  await add(1, 18, 5, EntryType.cashIn, 5000, 'Freelance payment');
  await add(0, 8, 40, EntryType.cashOut, 250, 'Fare to office');
  await repo.updateEntry(milk.copyWith(amount: 120));
  if (typed) {
    for (final (name, code) in [('Savings jar', 'savings'), ('Market stall', 'stall')]) {
      final a = await repo.createAccount(name);
      await db.insert('account_types', {
        'id': LedgerRepository.newId(),
        'account_id': a.id,
        'type': code,
        'created_at': isoNow(),
        'updated_at': isoNow(),
      });
    }
  }

  var open = flat;
  if (debts) {
    open = await repo.createAccount('Money lent', type: AccountType.debt);
    if (viewer) await db.update('accounts', {'role': 'viewer', 'is_shared': 1}, where: 'id = ?', whereArgs: [open.id]);
    Future<Person> person(String name, {String phone = '', String email = ''}) =>
        repo.addPerson(accountId: open.id, name: name, phone: phone, email: email);
    Future<void> debt(Person p, DebtKind kind, double amount, int daysAgo, {int? dueIn, String note = ''}) =>
        repo.addDebtEntry(
          person: p,
          kind: kind,
          type: kind == DebtKind.take ? EntryType.cashIn : (kind == DebtKind.give ? EntryType.cashOut : (p.name == 'Sara Ahmed' ? EntryType.cashOut : EntryType.cashIn)),
          amount: amount,
          note: note,
          occurredAt: today.subtract(Duration(days: daysAgo)).add(const Duration(hours: 11)),
          dueOn: dueIn == null ? null : today.add(Duration(days: dueIn)),
        );
    final ali = await person('Ali Raza', phone: '0300 1234567', email: 'ali@example.com');
    await debt(ali, DebtKind.give, 12000, 20, dueIn: -3, note: 'For his bike repair');
    await debt(ali, DebtKind.settle, 2000, 6);
    await debt(ali, DebtKind.give, 3000, 2, dueIn: 12, note: 'Wedding gift share');
    final sara = await person('Sara Ahmed', phone: '+92 321 7654321');
    await debt(sara, DebtKind.take, 8000, 10, dueIn: 2, note: 'Rent top up');
    await debt(sara, DebtKind.settle, 3000, 1);
    final bilal = await person('Bilal Hussain');
    await debt(bilal, DebtKind.give, 3500, 7, dueIn: 0);
    final usman = await person('Usman Tariq', email: 'usman@example.com');
    await debt(usman, DebtKind.give, 25000, 4, dueIn: 26, note: 'Shop stock');
    final hina = await person('Hina Malik');
    await debt(hina, DebtKind.give, 1500, 30, dueIn: -20);
    await debt(hina, DebtKind.settle, 1500, 15);
  }

  final ledger = LedgerController(repo, settings);
  await ledger.load();
  await ledger.selectAccount(ledger.accounts.firstWhere((a) => a.id == open.id));
  return (settings, ledger);
}

final _frame = GlobalKey();

Widget _app(SettingsController s, LedgerController l, {Widget? home, CloudSync? cloud}) => RepaintBoundary(key: _frame, child: MultiProvider(
  providers: [
    ChangeNotifierProvider.value(value: s),
    ChangeNotifierProvider.value(value: l),
    if (cloud != null) ChangeNotifierProvider<CloudSync>.value(value: cloud),
  ],
  child: home == null
      ? const CashFlowApp()
      : Builder(
          builder: (context) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: s.themeMode,
            home: home,
          ),
        ),
));

Future<void> _shot(WidgetTester tester, String name) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
  final boundary = _frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final f = File('$_out/$name.png');
    await f.create(recursive: true);
    await f.writeAsBytes(png!.buffer.asUint8List());
  });
}

void main() {
  sqfliteFfiInit();

  final sizes = {
    'phone': const Size(412, 900),
    'desktop': const Size(1500, 920),
  };

  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      testWidgets('home $tag', (tester) async {
        await _loadFonts();
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'home_$tag');
      }, skip: _out.isEmpty);
    }
  }

  // The Notes list, open on an empty field and narrowed by typing.
  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      testWidgets('notes $tag', (tester) async {
        await _loadFonts();
        // The test framework draws shadows as solid black lines; the list is a raised panel.
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'notes_${tag}_home');
        await tester.tap(find.text('Cash Out').last);
        await _shot(tester, 'notes_${tag}_form');
        final notes = find.widgetWithText(TextField, 'Notes');
        await tester.tap(notes);
        if (entry.key == 'desktop') await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await _shot(tester, 'notes_${tag}_open');
        await tester.enterText(notes, 'mil sh');
        await _shot(tester, 'notes_${tag}_typed');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  // The logo at every size the app draws it, and the Help page that shows it.
  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      testWidgets('logo $tag', (tester) async {
        await _loadFonts();
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
        await tester.pumpWidget(_app(s, l, home: Scaffold(
          body: Center(
            child: Wrap(
              spacing: 32,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [for (final size in [30.0, 44.0, 72.0, 96.0]) BrandMark(size: size)],
            ),
          ),
        )));
        await _shot(tester, 'logo_$tag');
        await tester.pumpWidget(_app(s, l, home: const HelpPage()));
        await _shot(tester, 'logo_${tag}_help');
      }, skip: _out.isEmpty);
    }
  }

  // Account types: the icons, Add account step by step, typed accounts in
  // the lists, and the notice for a type this version cannot open.
  testWidgets('type icons', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1060, 330);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (s, l) = (await tester.runAsync(() => _seed()))!;
    await tester.pumpWidget(_app(s, l, home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          for (final size in [24.0, 40.0, 72.0])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(children: [
                for (final t in [...AccountType.values, null])
                  Padding(padding: const EdgeInsets.only(right: 10), child: TypeIcon(t, size: size)),
              ]),
            ),
        ]),
      ),
    )));
    await _shot(tester, 'types_icons');
  }, skip: _out.isEmpty);

  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      testWidgets('types $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, typed: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'types_${tag}_home');
        await tester.tap(find.byType(AccountTitle));
        await _shot(tester, 'types_${tag}_switcher');
        await tester.tap(find.text('Add account').last);
        await _shot(tester, 'types_${tag}_grid');
        if (entry.key == 'desktop') {
          final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
          await mouse.addPointer(location: Offset.zero);
          addTearDown(mouse.removePointer);
          await mouse.moveTo(tester.getCenter(find.descendant(of: find.byType(NewAccountPage), matching: find.text('Savings Goal'))));
          await tester.pump(const Duration(seconds: 1));
          await _shot(tester, 'types_${tag}_hover');
          await mouse.moveTo(Offset.zero);
        }
        // A type still to come says so.
        await tester.tap(find.descendant(of: find.byType(NewAccountPage), matching: find.text('Savings Goal')));
        await _shot(tester, 'types_${tag}_soon');
        await tester.tap(find.text('Expense Tracker'));
        await _shot(tester, 'types_${tag}_name');
        await tester.enterText(find.widgetWithText(TextField, 'Account name'), 'Market');
        await tester.tap(find.text('Create'));
        await _shot(tester, 'types_${tag}_created');

        final savings = l.accounts.firstWhere((a) => a.name == 'Savings jar');
        await tester.runAsync(() => l.selectAccount(savings));
        await _shot(tester, 'types_${tag}_notice');
        final stall = l.accounts.firstWhere((a) => a.name == 'Market stall');
        await tester.runAsync(() => l.selectAccount(stall));
        await _shot(tester, 'types_${tag}_notice_newer');

        await tester.pumpWidget(_app(s, l, home: const AccountsPage()));
        await _shot(tester, 'types_${tag}_accounts');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  // The Debt Tracker: the people list, a person, Give, Settle, Send a
  // reminder, and the same account shared to view only.
  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('debts $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, debts: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'debts_${tag}_list');

        Future<void> back() async {
          Navigator.of(tester.element(find.byType(DebtFormPage))).pop();
          await tester.pumpAndSettle();
        }

        await tester.tap(find.text('Give').last);
        await _shot(tester, 'debts_${tag}_give');
        await back();

        await tester.tap(find.text('Ali Raza').first);
        await _shot(tester, 'debts_${tag}_person');
        final pane = phone ? find.byType(PersonPage) : find.byType(PersonPane);
        await tester.tap(find.descendant(of: pane, matching: find.text('Settle')));
        await _shot(tester, 'debts_${tag}_settle');
        await back();

        await tester.tap(find.text('Send a reminder'));
        await _shot(tester, 'debts_${tag}_remind');
        await tester.tapAt(Offset(entry.value.width / 2, 5));
        await tester.pumpAndSettle();
        if (phone) {
          await tester.pageBack();
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text('Overdue  1'));
        await _shot(tester, 'debts_${tag}_overdue');

        final (vs, vl) = (await tester.runAsync(() => _seed(dark: dark, debts: true, viewer: true)))!;
        await tester.pumpWidget(_app(vs, vl));
        await _shot(tester, 'debts_${tag}_viewer');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  // The first-open popup, with Google on offer.
  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      testWidgets('welcome $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, fresh: true)))!;
        await tester.pumpWidget(_app(s, l, cloud: _Cloud(l, s)));
        await _shot(tester, 'welcome_$tag');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  testWidgets('insights desktop', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1400, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (s, l) = (await tester.runAsync(() => _seed()))!;
    await tester.pumpWidget(_app(s, l, home: const InsightsPage()));
    await _shot(tester, 'insights_desktop');
  }, skip: _out.isEmpty);

  testWidgets('insights phone dark', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(412, 1900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (s, l) = (await tester.runAsync(() => _seed(dark: true)))!;
    await tester.pumpWidget(_app(s, l, home: const InsightsPage()));
    await _shot(tester, 'insights_phone_dark');
  }, skip: _out.isEmpty);
}
