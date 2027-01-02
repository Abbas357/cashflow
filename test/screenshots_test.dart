// Renders key screens to PNG: flutter test test/screenshots_test.dart --dart-define=SHOTS=<dir>. Skipped unless SHOTS is set.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cash_flow/core/routing/app_router.dart';
import 'package:cash_flow/core/utils/currencies.dart';
import 'package:cash_flow/core/utils/formatters.dart' show Fmt;
import 'package:cash_flow/l10n/today_texts.dart';
import 'package:cash_flow/state/booking_controller.dart';
import 'package:cash_flow/state/clinic_controller.dart';
import 'package:cash_flow/state/rent_controller.dart';
import 'package:cash_flow/ui/bookings/bookings_home.dart';
import 'package:cash_flow/ui/clinic/clinic_home.dart';
import 'package:cash_flow/ui/clinic/setup_forms.dart';
import 'package:cash_flow/ui/entry/category_sheet.dart';
import 'package:cash_flow/ui/entry/entry_form_page.dart' show EntryFormPage;
import 'package:cash_flow/ui/backup/restore_page.dart';
import 'package:cash_flow/services/restore.dart';
import 'package:cash_flow/data/backup/backup_file.dart';
import 'package:cash_flow/app.dart';
import 'package:cash_flow/core/theme/app_theme.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/bills_repository.dart';
import 'package:cash_flow/data/repositories/committee_repository.dart';
import 'package:cash_flow/data/repositories/fee_repository.dart';
import 'package:cash_flow/data/repositories/group_repository.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/data/repositories/booking_repository.dart';
import 'package:cash_flow/data/models/tailor_start.dart';
import 'package:cash_flow/data/repositories/bus_repository.dart';
import 'package:cash_flow/data/repositories/instalment_repository.dart';
import 'package:cash_flow/data/repositories/tailor_repository.dart';
import 'package:cash_flow/data/repositories/todo_repository.dart';
import 'package:cash_flow/data/repositories/clinic_repository.dart';
import 'package:cash_flow/data/repositories/grocery_repository.dart';
import 'package:cash_flow/data/repositories/invoice_repository.dart';
import 'package:cash_flow/data/repositories/rent_repository.dart';
import 'package:cash_flow/data/repositories/savings_repository.dart';
import 'package:cash_flow/data/repositories/shop_repository.dart';
import 'package:cash_flow/data/repositories/staff_repository.dart';
import 'package:cash_flow/data/backup/backup_saver_io.dart' show FolderSaver;
import 'package:cash_flow/l10n/bills_texts.dart';
import 'package:cash_flow/l10n/bookings_texts.dart';
import 'package:cash_flow/l10n/bus_texts.dart';
import 'package:cash_flow/l10n/clinic_texts.dart';
import 'package:cash_flow/l10n/committee_texts.dart';
import 'package:cash_flow/l10n/debt_texts.dart';
import 'package:cash_flow/l10n/fees_texts.dart';
import 'package:cash_flow/l10n/grocery_texts.dart';
import 'package:cash_flow/l10n/group_texts.dart';
import 'package:cash_flow/l10n/help_texts.dart';
import 'package:cash_flow/l10n/instalments_texts.dart';
import 'package:cash_flow/l10n/invoices_texts.dart';
import 'package:cash_flow/l10n/language.dart';
import 'package:cash_flow/l10n/pay_texts.dart';
import 'package:cash_flow/l10n/rent_texts.dart';
import 'package:cash_flow/l10n/savings_texts.dart';
import 'package:cash_flow/l10n/shared_texts.dart';
import 'package:cash_flow/l10n/shop_texts.dart';
import 'package:cash_flow/l10n/staff_texts.dart';
import 'package:cash_flow/l10n/tailor_texts.dart';
import 'package:cash_flow/services/backups.dart';
import 'package:cash_flow/services/cloud_sync.dart';
import 'package:cash_flow/services/google_check.dart' show GoogleAnswer;
import 'package:cash_flow/services/icon_shortcuts.dart';
import 'package:cash_flow/services/pdf_report.dart' show PdfReport, ReportProfile;
import 'package:cash_flow/services/report.dart' show ReportSection;
import 'package:cash_flow/state/app_lock.dart';
import 'package:cash_flow/state/bills.dart';
import 'package:cash_flow/state/committee_controller.dart';
import 'package:cash_flow/state/group.dart' show splitExpense, toCents;
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/ui/fees/fees_home.dart';
import 'package:cash_flow/ui/rent/rent_home.dart';
import 'package:cash_flow/ui/widgets/lazy_rows.dart';
import 'package:cash_flow/ui/widgets/note_field.dart';
import 'package:cash_flow/state/period.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/state/shop.dart';
import 'package:cash_flow/ui/accounts/accounts_page.dart';
import 'package:cash_flow/ui/accounts/new_account_page.dart';
import 'package:cash_flow/ui/accounts/type_icon.dart';
import 'package:cash_flow/ui/bills/bill_form.dart';
import 'package:cash_flow/ui/bills/bills_list.dart' show BillsList;
import 'package:cash_flow/ui/bills/month_view.dart' show MonthView;
import 'package:cash_flow/ui/bills/bill_pane.dart';
import 'package:cash_flow/ui/bills/pay_form.dart';
import 'package:cash_flow/ui/committee/collect_form.dart';
import 'package:cash_flow/ui/committee/committee_form.dart';
import 'package:cash_flow/ui/committee/committee_views.dart';
import 'package:cash_flow/ui/committee/order_page.dart';
import 'package:cash_flow/ui/committee/round_page.dart';
import 'package:cash_flow/ui/debt/debt_form.dart';
import 'package:cash_flow/ui/debt/debt_widgets.dart';
import 'package:cash_flow/ui/debt/person_pane.dart';
import 'package:cash_flow/ui/fees/collect_form.dart' show FeeCollectPage;
import 'package:cash_flow/ui/fees/group_pane.dart' show GroupPane;
import 'package:cash_flow/ui/fees/member_form.dart' show MemberFormPage;
import 'package:cash_flow/ui/fees/member_pane.dart' show MemberPane;
import 'package:cash_flow/ui/group/expense_form.dart';
import 'package:cash_flow/ui/group/group_views.dart';
import 'package:cash_flow/ui/group/people_form.dart';
import 'package:cash_flow/ui/group/settle_form.dart';
import 'package:cash_flow/ui/bookings/booking_form.dart' show BookingFormPage;
import 'package:cash_flow/ui/bookings/booking_widgets.dart' show BookingCalendar;
import 'package:cash_flow/ui/bus/ticket_pane.dart' show TicketPane;
import 'package:cash_flow/ui/bookings/close_forms.dart' show openReturnForm;
import 'package:cash_flow/ui/bookings/receive_form.dart' as booking_money show openReceiveForm;
import 'package:cash_flow/ui/clinic/money_pages.dart' as clinic_money;
import 'package:cash_flow/ui/clinic/visit_form.dart' show VisitFormPage;
import 'package:cash_flow/ui/fees/collect_form.dart' show openFeeCollect;
import 'package:cash_flow/ui/rent/rent_dialogs.dart' as rent_forms show openCostForm;
import 'package:cash_flow/ui/grocery/grocery_forms.dart' show AddToMonthPage, BuyFormPage;
import 'package:cash_flow/ui/grocery/shopping_page.dart' show ShoppingPage;
import 'package:cash_flow/ui/guide/spot.dart';
import 'package:cash_flow/ui/help/help_page.dart';
import 'package:cash_flow/ui/help/videos.dart';
import 'package:cash_flow/ui/home/widgets/account_switcher.dart';
import 'package:cash_flow/ui/navigation/app_menu.dart';
import 'package:cash_flow/ui/navigation/app_shell.dart';
import 'package:cash_flow/ui/navigation/menu_items.dart';
import 'package:cash_flow/ui/navigation/menu_search.dart';
import 'package:cash_flow/ui/parts.dart';
import 'package:cash_flow/ui/invoices/invoice_form.dart' show InvoiceFormPage;
import 'package:cash_flow/ui/rent/collect_form.dart';
import 'package:cash_flow/ui/rent/tenant_form.dart';
import 'package:cash_flow/ui/rent/unit_pane.dart';
import 'package:cash_flow/ui/reports/insights_page.dart';
import 'package:cash_flow/ui/reports/type_report.dart' show ReportView;
import 'package:cash_flow/ui/savings/goal_form.dart';
import 'package:cash_flow/ui/savings/goal_pane.dart';
import 'package:cash_flow/ui/savings/savings_form.dart';
import 'package:cash_flow/ui/shop/sell_view.dart';
import 'package:cash_flow/ui/staff/employee_form.dart' show EmployeeFormPage;
import 'package:cash_flow/ui/staff/employee_pane.dart' show EmployeePane;
import 'package:cash_flow/ui/staff/staff_forms.dart' show AdvancePage, PayAllPage, PaySalaryPage;
import 'package:cash_flow/ui/shop/shop_widgets.dart';
import 'package:cash_flow/state/analytics.dart';
import 'package:cash_flow/state/instalments.dart' show InstalmentBook, instalmentDay, instalmentDays, splitPrice;
import 'package:cash_flow/ui/instalments/plan_pane.dart' show PlanPane;
import 'package:cash_flow/ui/tailor/customers.dart' show CustomerPane;
import 'package:cash_flow/ui/tailor/figure_picture.dart';
import 'package:cash_flow/ui/tailor/measure_page.dart' show MeasurePage;
import 'package:cash_flow/ui/tailor/order_form.dart' show OrderForm;
import 'package:cash_flow/ui/tailor/order_pane.dart' show OrderPane;
import 'package:cash_flow/ui/widgets/lazy_rows.dart' show LazyList;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

part '../tool/videos/tour.dart';
part '../tool/videos/tour_app.dart';
part '../tool/videos/tours_business.dart';
part '../tool/videos/tours_personal.dart';

const _out = String.fromEnvironment('SHOTS');
// For pictures a person will look at: --dart-define=SCALE=2 draws them twice as sharp.
const _scale = int.fromEnvironment('SCALE', defaultValue: 1);
const _fonts = String.fromEnvironment('FONTS', defaultValue: 'E:/dev/flutter/bin/cache/artifacts/material_fonts');

// The code of one of [Language.all]: draws every scene in that language.
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

/// Stands for a value in a text that [_piece] looks for.
const _v = '\u0002';

/// The longest run of words between the values of a text.
String _piece(String text) => text.split(_v).reduce((a, b) => b.length > a.length ? b : a);

Finder _saying(String text) => find.textContaining(_piece(text), findRichText: true);

/// What Flutter's own widgets say in the language of the app.
MaterialLocalizations _flutter(WidgetTester tester) => MaterialLocalizations.of(tester.element(find.byType(Overlay).first));

/// `tester.pageBack` looks for the English word.
Future<void> _pageBack(WidgetTester tester) => tester.tap(find.byTooltip(_flutter(tester).backButtonTooltip));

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

class _Cloud extends CloudSync {
  _Cloud(super.ledger, super.settings);

  @override
  bool get available => true;
  @override
  bool get signedIn => false;
}

class _SignedIn extends _Cloud {
  _SignedIn(super.ledger, super.settings) {
    status = SyncState.synced;
    invitations = [_Invite('Family budget', 'Sara Ahmed'), _Invite('Office kitty', 'Ali Raza')];
  }

  @override
  bool get signedIn => true;
  @override
  String get name => 'Abbas Khan';
  @override
  String? get email => 'abbas@example.com';
  @override
  String? get avatarUrl => null;
}

class _Invite implements Invitation {
  @override
  final String accountName;
  @override
  final String invitedBy;

  _Invite(this.accountName, this.invitedBy);

  @override
  String get memberId => accountName;
  @override
  String get accountId => accountName;
  @override
  AccountRole get role => AccountRole.editor;
  @override
  DateTime get invitedAt => DateTime.now();
}

Future<(SettingsController, LedgerController)> _seed({
  bool dark = false,
  bool typed = false,
  bool fresh = false,
  bool debts = false,
  bool viewer = false,
  bool shop = false,
  bool savings = false,
  bool committee = false,
  bool bills = false,
  bool group = false,
  bool rent = false,
  bool fees = false,
  bool staff = false,
  bool invoices = false,
  bool grocery = false,
  bool bookings = false,
  bool clinic = false,
  bool bus = false,
  bool tailor = false,
  bool todo = false,
  bool instalments = false,
  bool told = true,
  bool reminded = true,
}) async {
  SharedPreferences.setMockInitialValues({
    if (tailor || instalments) 'country_code': 'PK',
    'theme_mode': dark ? 'dark' : 'light',
    if (reminded) 'copy_asked': DateTime.now().millisecondsSinceEpoch,
    if (!fresh) ...{'profile_name': 'Abbas Khan', 'onboarded': true, 'usage_told': told},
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
    for (final (name, code) in [('Site work', 'project'), ('Market stall', 'stall')]) {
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

  if (shop) {
    open = await repo.createAccount('Corner Store', type: AccountType.shop);
    final s = ShopRepository(repo);
    await s.saveDetails(ShopDetails(accountId: open.id, address: 'Shop 4, Main Bazaar, Lahore', phone: '0300 1234567', footer: 'Thank you, come again'));
    final cats = <String, ShopCategory>{};
    for (final (i, name) in ['Dairy', 'Bakery', 'Drinks', 'Snacks', 'Grocery', 'Household'].indexed) {
      cats[name] = await s.addCategory(open.id, name, categoryColors[i]);
    }
    const baskets = [
      [('Milk 1L', 2.0), ('Bread large', 1.0)],
      [('Cola 1.5L', 1.0), ('Crisps', 3.0), ('Chocolate', 1.0)],
      [('Sugar', 2.0), ('Rice', 5.0), ('Cooking oil 1L', 1.0)],
      [('Tea 950g', 1.0), ('Biscuits', 4.0)],
      [('Yogurt 500g', 1.0), ('Milk 1L', 1.0), ('Eggs', 1.0)],
      [('Water 1.5L', 2.0), ('Mango juice', 3.0)],
      [('Soap', 2.0), ('Detergent 1kg', 1.0)],
      [('Butter 200g', 1.0), ('Rusk', 1.0), ('Cake slice', 2.0)],
    ];
    final hours = [8, 9, 10, 10, 11, 12, 13, 13, 14, 16, 17, 18];
    final plan = <(DateTime, int)>[
      for (var d = 13; d >= 1; d--)
        for (var k = 0; k < 3 + (d * 7) % 5; k++)
          (today.subtract(Duration(days: d)).add(Duration(hours: 9 + (k * 3) % 12, minutes: 10 * k)), (d + k) % baskets.length),
      for (final (k, h) in hours.indexed) (today.add(Duration(hours: h, minutes: 7 * k)), k % baskets.length),
    ];
    final sold = <String, double>{};
    for (final (_, b) in [...plan, (today, 2), (today, 4)]) {
      for (final (name, q) in baskets[b]) {
        sold[name] = (sold[name] ?? 0) + q;
      }
    }
    final items = <String, ShopProduct>{};
    Future<void> item(String cat, String name, double price, double cost, double left,
        {double min = 5, String code = '', ShopUnit unit = ShopUnit.piece, double wholesale = 0, double bought = 0}) async {
      items[name] = await s.addProduct(
        ShopProduct(
          id: '',
          accountId: open.id,
          categoryId: cats[cat]!.id,
          name: name,
          barcode: code,
          unit: unit,
          price: price,
          cost: cost,
          wholesale: wholesale,
          minStock: min,
        ),
        opening: left + (sold[name] ?? 0) - bought,
      );
    }
    await item('Dairy', 'Milk 1L', 220, 190, 26, min: 6, code: '8964000100012');
    await item('Dairy', 'Yogurt 500g', 180, 150, 4, code: '8964000100029', bought: 6);
    await item('Dairy', 'Butter 200g', 650, 560, 8, min: 2, code: '8964000100036');
    await item('Dairy', 'Cheese slices', 520, 450, 0, min: 2, code: '8964000100043');
    await item('Bakery', 'Bread large', 180, 150, 14, code: '8964000200019');
    await item('Bakery', 'Rusk', 250, 200, 12, min: 3);
    await item('Bakery', 'Cake slice', 120, 90, 9, min: 3);
    await item('Drinks', 'Cola 1.5L', 220, 185, 45, min: 8, code: '8964000300016', bought: 24);
    await item('Drinks', 'Water 1.5L', 100, 80, 40, min: 10, code: '8964000300023');
    await item('Drinks', 'Mango juice', 60, 48, 5, min: 6, code: '8964000300030');
    await item('Drinks', 'Tea 950g', 1650, 1500, 6, min: 2, code: '8964000300047', wholesale: 1600);
    await item('Snacks', 'Crisps', 50, 40, 21, min: 12, code: '8964000400013');
    await item('Snacks', 'Biscuits', 40, 32, 50, min: 12, code: '8964000400020');
    await item('Snacks', 'Chocolate', 150, 120, 9, code: '8964000400037');
    await item('Grocery', 'Sugar', 160, 145, 38, min: 10, unit: ShopUnit.kg);
    await item('Grocery', 'Rice', 420, 370, 30, min: 10, unit: ShopUnit.kg);
    await item('Grocery', 'Cooking oil 1L', 560, 500, 7, min: 4, code: '8964000500010', wholesale: 540);
    await item('Grocery', 'Eggs', 380, 340, 10, min: 3, unit: ShopUnit.pack);
    await item('Household', 'Soap', 120, 95, 2, code: '8964000600017');
    await item('Household', 'Detergent 1kg', 480, 420, 7, min: 3, code: '8964000600024');

    final ali = await repo.addPerson(accountId: open.id, name: 'Ali Raza', phone: '0300 1234567');
    final sara = await repo.addPerson(accountId: open.id, name: 'Sara Ahmed', phone: '+92 321 7654321');
    final hamid = await repo.addPerson(accountId: open.id, name: 'Hamid Traders', phone: '042 3567890');

    const methods = [PayMethod.cash, PayMethod.cash, PayMethod.card, PayMethod.cash, PayMethod.wallet, PayMethod.cash];
    var n = 0;
    Future<ShopSale> sale(DateTime at, List<(String, double)> basket, {Person? customer, double? paid, int? dueIn}) {
      final lines = [
        for (final (name, q) in basket) Ticket.empty.add(items[name]!, quantity: q).lines.single.toSaleLine(),
      ];
      final total = lines.fold(0.0, (t, l) => t + l.total);
      n++;
      return s.sell(
        accountId: open.id,
        lines: lines,
        paid: paid ?? total,
        received: paid == null ? (total / 500).ceil() * 500 : 0,
        method: paid == null ? methods[n % methods.length] : PayMethod.cash,
        customerId: customer?.id,
        dueOn: dueIn == null ? null : today.add(Duration(days: dueIn)),
        at: at,
      );
    }

    final todayFrom = plan.length - hours.length;
    for (final (at, b) in plan.take(todayFrom)) {
      await sale(at, baskets[b]);
    }
    await sale(today.subtract(const Duration(days: 9)).add(const Duration(hours: 12)), baskets[2], customer: sara, paid: 0, dueIn: -2);
    await s.purchase(
      accountId: open.id,
      items: [
        (product: items['Cola 1.5L']!, quantity: 24.0, cost: 185.0, expiry: null),
        (product: items['Yogurt 500g']!, quantity: 6.0, cost: 150.0, expiry: today.add(const Duration(days: 4))),
      ],
      supplier: hamid,
      paid: 3000,
      at: today.subtract(const Duration(days: 3)),
    );
    for (final (at, b) in plan.skip(todayFrom)) {
      await sale(at, baskets[b]);
    }
    await sale(today.add(const Duration(hours: 15)), baskets[4], customer: ali, paid: 500, dueIn: 6);
    await s.openTill(open.id, 5000);
  }

  if (savings) {
    open = await repo.createAccount('Family savings', type: AccountType.savings);
    await db.update('accounts', {'is_shared': 1}, where: 'id = ?', whereArgs: [open.id]);
    const sara = '00000000-0000-4000-8000-0000000000aa';
    await db.insert(
      'account_members',
      AccountMember(
        id: LedgerRepository.newId(),
        accountId: open.id,
        userId: sara,
        displayName: 'Sara Ahmed',
        role: AccountRole.editor,
        joinedAt: now,
      ).toRow(),
    );
    final mine = SavingsRepository(repo);
    final hers = SavingsRepository(LedgerRepository(db, const Actor(sara, 'Sara Ahmed')));
    Future<SavingsGoal> goal(String name, String icon, int color, double target,
        {required int monthsAgo, int? monthsLeft, RemindEvery remind = RemindEvery.none, int remindDay = 1}) async {
      final g = await mine.addGoal(SavingsGoal(
        id: '',
        accountId: open.id,
        name: name,
        target: target,
        targetOn: monthsLeft == null ? null : addMonths(today, monthsLeft),
        icon: icon,
        color: color,
        remind: remind,
        remindDay: remindDay,
        createdAt: now,
        updatedAt: now,
      ));
      await db.update('savings_goals', {'created_at': toIso(addMonths(today, -monthsAgo))}, where: 'id = ?', whereArgs: [g.id]);
      return g;
    }

    Future<void> put(SavingsGoal g, double amount, int daysAgo, {bool byHer = false, bool out = false, String note = ''}) =>
        (byHer ? hers : mine).addEntry(
          goal: g,
          kind: out ? SavingsKind.withdraw : SavingsKind.add,
          amount: amount,
          note: note,
          occurredAt: today.subtract(Duration(days: daysAgo)).add(const Duration(hours: 10)),
        );

    final hajj = await goal('Hajj for Ammi and Abbu', 'hajj', 0xFF0F766E, 1200000,
        monthsAgo: 8, monthsLeft: 16, remind: RemindEvery.monthly, remindDay: 1);
    for (var m = 8; m >= 1; m--) {
      await put(hajj, m.isEven ? 45000 : 40000, m * 30 - 3, byHer: m % 3 == 0, note: 'Monthly saving');
    }
    await put(hajj, 15000, 20, out: true, note: 'Car repair');
    final phone = await goal('New phone', 'phone', 0xFF2563EB, 150000,
        monthsAgo: 3, monthsLeft: 2, remind: RemindEvery.weekly, remindDay: DateTime.friday);
    await put(phone, 40000, 85, note: 'Eid money');
    await put(phone, 35000, 55, byHer: true);
    await put(phone, 25000, 25, note: 'Bonus');
    await put(phone, 12000, 4);
    final fund = await goal('Emergency fund', 'emergency', 0xFFDC2626, 300000, monthsAgo: 6);
    for (var m = 6; m >= 1; m--) {
      await put(fund, 20000, m * 30 - 10, byHer: m == 2);
    }
    final wedding = await goal("Hina's wedding", 'wedding', 0xFFDB2777, 500000, monthsAgo: 10, monthsLeft: 1);
    for (var m = 10; m >= 1; m--) {
      await put(wedding, 52000, m * 30, byHer: m.isOdd);
    }
    final laptop = await goal('Laptop for university', 'laptop', 0xFF7C3AED, 180000, monthsAgo: 12, monthsLeft: -2);
    await put(laptop, 100000, 330);
    await put(laptop, 80000, 120);
    await mine.updateGoal(laptop.copyWith(finishedAt: today.subtract(const Duration(days: 60))));
  }

  if (committee) {
    open = await repo.createAccount('Family committee', type: AccountType.committee);
    final cr = CommitteeRepository(repo);
    final plan = Committee(
      accountId: open.id,
      amount: 5000,
      startOn: dayAfter(addMonths(today, -3), -2),
      orderBy: CommitteeOrder.drawEach,
      createdAt: now,
      updatedAt: now,
    );
    await cr.saveCommittee(plan);
    final shares = <String, List<CommitteeShare>>{};
    for (final (name, phone, n) in [
      ('Ali Raza', '0300 1234567', 1),
      ('Sara Ahmed', '+92 321 7654321', 1),
      ('Bilal Hussain', '0333 2223344', 1),
      ('Hina Malik', '', 1),
      ('Usman Tariq', '0345 9988776', 2),
      ('Ayesha Khan', '', 1),
      ('Kamran Shah', '0301 5556677', 1),
      ('Zara Iqbal', '', 1),
      ('Omar Farooq', '', 1),
    ]) {
      final p = await repo.addPerson(accountId: open.id, name: name, phone: phone);
      shares[name] = await cr.addShares(open.id, p.id, n, place: false);
    }
    CommitteeShare one(String name) => shares[name]!.first;
    Future<void> draw(int round, CommitteeShare picked, {CommitteeShare? before}) async {
      final d = await cr.draw(round: round, picked: picked, before: before, redraw: before != null);
      final at = dayAfter(collectionDay(plan, round), -3).add(const Duration(hours: 20));
      await db.update('committee_draws', {'drawn_at': toIso(at)}, where: 'id = ?', whereArgs: [d.id]);
    }

    for (final (round, winner) in [(1, one('Ali Raza')), (2, one('Hina Malik')), (3, one('Usman Tariq'))]) {
      final day = collectionDay(plan, round);
      if (round == 2) await draw(2, one('Kamran Shah'));
      await draw(round, winner, before: round == 2 ? one('Kamran Shah') : null);
      for (final list in shares.entries) {
        for (final sh in list.value) {
          final short = round == 3 && list.key == 'Bilal Hussain';
          await cr.pay([(sh, short ? 4000.0 : 5000.0)], round: round, at: day.add(const Duration(hours: 18)));
        }
      }
      await cr.payOut(round: round, share: winner, amount: 50000, at: day.add(const Duration(days: 1, hours: 12)));
    }
    final day4 = collectionDay(plan, 4);
    for (final name in ['Ali Raza', 'Hina Malik', 'Usman Tariq', 'Ayesha Khan', 'Kamran Shah', 'Omar Farooq']) {
      for (final sh in shares[name]!) {
        await cr.pay([(sh, 5000)], round: 4, at: day4.add(const Duration(hours: 17)));
      }
    }
    await cr.pay([(one('Sara Ahmed'), 2000)], round: 4, at: day4.add(const Duration(hours: 19)));
  }

  if (bills) {
    final home = (await repo.accounts()).firstWhere((a) => a.name == 'Home Expenses');
    open = await repo.createAccount('Home bills', type: AccountType.bills);
    final br = BillsRepository(repo);
    Future<Bill> bill(String name, String category, double amount,
        {required DateTime next,
        required int periods,
        BillEvery every = BillEvery.monthly,
        int everyN = 1,
        bool varies = false,
        int remind = 3,
        double Function(int k)? amounts,
        Set<int> skipped = const {},
        bool cash = true}) async {
      final b = await br.addBill(Bill(
        id: '',
        accountId: open.id,
        name: name,
        amount: amount,
        varies: varies,
        every: every,
        everyN: everyN,
        startsOn: every == BillEvery.yearly ? addMonths(next, -12 * periods) : addMonths(next, -everyN * periods),
        dueDay: next.day,
        remindDays: remind,
        category: category,
        createdAt: now,
        updatedAt: now,
      ));
      for (var k = 0; k < periods; k++) {
        final due = dueAt(b, k);
        if (skipped.contains(k)) {
          await br.skip(bill: b, period: due, note: 'Summer holidays');
          continue;
        }
        await br.pay(
          bill: b,
          period: due,
          amount: amounts?.call(k) ?? amount,
          at: dayAfter(due, k == periods - 1 ? 0 : -(k % 3)).add(const Duration(hours: 11)),
          cashBook: cash ? home.id : null,
        );
      }
      return b;
    }

    await bill('Internet', 'internet', 2500, next: dayAfter(today, -2), periods: 9);
    await bill('Mobile', 'phone', 1500, next: today, periods: 6, remind: 1);
    const power = <double>[4300, 5200, 7800, 11200, 13900, 12600, 9100, 6200, 4800, 4100];
    await bill('Electricity', 'electricity', 0,
        varies: true, next: dayAfter(today, 3), periods: power.length, amounts: (k) => power[k]);
    const gas = <double>[1800, 2100, 2600, 3400, 5200, 7900];
    await bill('Gas', 'gas', 0, varies: true, next: dayAfter(today, 9), periods: gas.length, amounts: (k) => gas[k]);
    await bill('Netflix', 'streaming', 1100, next: dayAfter(today, 5), periods: 14, amounts: (k) => k < 8 ? 950 : 1100);
    await bill('House rent', 'rent', 45000, next: DateTime(today.year, today.month + 1), periods: 12, remind: 5);
    await bill('School fees', 'education', 15000, next: dayAfter(today, 12), periods: 6, skipped: {2});
    await bill('Car insurance', 'insurance', 38000,
        every: BillEvery.yearly, next: addMonths(dayAfter(today, 20), 2), periods: 2, remind: 7);
    await bill('Water', 'water', 1200, everyN: 2, next: dayAfter(today, 20), periods: 5, cash: false);
    final gym = await bill('Gym', 'fitness', 9000, everyN: 3, next: dayAfter(today, -40), periods: 3);
    await br.updateBill(gym.copyWith(pausedOn: dayAfter(today, -30)));
    final cloud = await bill('Cloud storage', 'software', 600, next: dayAfter(today, -70), periods: 8);
    await br.updateBill(cloud.copyWith(endedOn: dayAfter(today, -75)));
  }

  if (group) {
    open = await repo.createAccount('Trip to Hunza', type: AccountType.group);
    final gr = GroupRepository(repo);
    Person p(String name, {String phone = ''}) =>
        Person(id: LedgerRepository.newId(), accountId: open.id, name: name, phone: phone, createdAt: now, updatedAt: now);
    final me = p('Abbas Khan'), sara = p('Sara Ahmed', phone: '+923001234567'), bilal = p('Bilal Hussain');
    final hina = p('Hina Raza'), usman = p('Usman Tariq');
    await gr.addPeople(open.id, [
      (person: me, isNew: true, userId: repo.actor.id),
      for (final x in [sara, bilal, hina, usman]) (person: x, isNew: true, userId: null),
    ]);
    DateTime ago(int days, int hour) => today.subtract(Duration(days: days)).add(Duration(hours: hour));
    Future<void> spend(String what, double amount, DateTime at, Map<Person, double> paid, GroupSplit how,
        Map<Person, double> split, {String note = ''}) async {
      final parts = splitExpense(how, amount, [for (final e in split.entries) (personId: e.key.id, value: e.value)]);
      await gr.saveExpense(
        GroupExpense(id: '', accountId: open.id, what: what, amount: amount, split: how, rev: '', note: note,
            occurredAt: at, createdBy: repo.actor.id, createdAt: now, updatedAt: now),
        payers: {for (final e in paid.entries) e.key.id: toCents(e.value)},
        shares: [for (final e in parts.parts.entries) (personId: e.key, cents: e.value, weight: parts.weights[e.key])],
      );
    }

    final four = {me: 1.0, sara: 1.0, bilal: 1.0, hina: 1.0};
    await spend('Fuel to Gilgit', 8500, ago(40, 8), {bilal: 8500}, GroupSplit.equal, four);
    await spend('Hotel, 3 nights', 36000, ago(12, 14), {me: 36000}, GroupSplit.equal, four, note: 'Two rooms');
    await spend('Boat on Attabad Lake', 4000, ago(10, 11), {usman: 4000}, GroupSplit.equal, {usman: 1, sara: 1, me: 1});
    await spend('Dinner at Karimabad', 6240, ago(9, 20), {sara: 6240}, GroupSplit.shares,
        {me: 1, sara: 1, bilal: 2, hina: 1});
    await spend('Jeep to Hopper Glacier', 12000, ago(8, 9), {me: 7000, bilal: 5000}, GroupSplit.exact,
        {me: 2500, sara: 2500, bilal: 4000, hina: 3000});
    await spend('Snacks and tea', 1850, ago(8, 17), {hina: 1850}, GroupSplit.percent,
        {me: 25, sara: 25, bilal: 30, hina: 20});
    await spend('Fuel back home', 9100, ago(7, 7), {bilal: 9100}, GroupSplit.equal, four);
    await gr.settle(GroupSettlement(id: '', accountId: open.id, fromId: hina.id, toId: me.id, amount: 5000,
        note: 'Cash', occurredAt: ago(2, 18), createdBy: repo.actor.id, createdAt: now, updatedAt: now));
    await gr.setLeft(GroupMember(accountId: open.id, personId: usman.id, createdAt: now, updatedAt: now), ago(9, 0));
  }

  if (rent) {
    open = await repo.createAccount('Rented property', type: AccountType.rent);
    final rr = RentRepository(repo);
    DateTime month(int back) => DateTime(today.year, today.month - back);
    DateTime on(DateTime m, int day, [int hour = 11]) => DateTime(m.year, m.month, day, hour);
    Future<Tenancy> tenant(String unit, String address, String name, String phone,
            {required double rent, required int dueDay, required DateTime start, double advance = 0}) =>
        rr.addTenancy(
          accountId: open.id,
          newUnit: (name: unit, address: address),
          newPerson: (name: name, phone: phone),
          rent: rent,
          dueDay: dueDay,
          advance: advance,
          startOn: start,
        );
    Future<void> pay(Tenancy t, double amount, DateTime at, [String note = '']) async {
      if (!at.isAfter(now)) await rr.collect(t, amount: amount, at: at, note: note);
    }

    final ali = await tenant('Flat 1', 'Ground floor, 12 Mall Road', 'Ali Raza', '0300 1234567',
        rent: 22000, dueDay: 5, start: on(month(13), 1), advance: 44000);
    await rr.changeRent(ali, amount: 25000, fromMonth: month(1));
    for (var k = 13; k >= 0; k--) {
      await pay(ali, k <= 1 ? 25000 : 22000, on(month(k), 3 + k % 4), k == 0 ? 'Bank transfer' : '');
    }
    final sara = await tenant('Flat 2', 'First floor, 12 Mall Road', 'Sara Ahmed', '+92 321 7654321',
        rent: 30000, dueDay: 1, start: on(month(7), 1), advance: 60000);
    for (var k = 7; k >= 1; k--) {
      await pay(sara, 30000, on(month(k), 2));
    }
    await pay(sara, 15000, today.subtract(const Duration(days: 1)).add(const Duration(hours: 18)), 'Rest next week');
    final bilal = await tenant('Shop 3', 'Main Bazaar', 'Bilal Hussain', '0333 9876543',
        rent: 18000, dueDay: 1, start: on(month(5), 1), advance: 36000);
    for (var k = 5; k >= 2; k--) {
      await pay(bilal, 18000, on(month(k), 4));
    }
    await pay(bilal, 9000, on(month(1), 12));
    final hina = await tenant('Upper portion', '14 Mall Road', 'Hina Malik', '0345 5551234',
        rent: 20000, dueDay: 7, start: on(month(11), 1), advance: 40000);
    for (var k = 11; k >= 4; k--) {
      await pay(hina, 20000, on(month(k), 6));
    }
    await pay(hina, 12000, on(month(3), 9));
    await rr.leave(hina, endOn: DateTime(today.year, today.month - 2, 0), advanceBack: 'returned');
    final room = await rr.addUnit(accountId: open.id, name: 'Room 5', address: 'Roof, 14 Mall Road');
    await rr.addTenancy(
      accountId: open.id,
      unitId: room.id,
      newPerson: (name: 'Usman Tariq', phone: ''),
      rent: 12000,
      dueDay: 5,
      startOn: today.add(const Duration(days: 6)),
    );
    final units = await rr.units(accountId: open.id);
    RentUnit unit(String name) => units.firstWhere((u) => u.name == name);
    await rr.addCost(unit('Flat 1'), what: 'Paint', amount: 12000, at: on(month(4), 15));
    await rr.addCost(unit('Flat 1'), what: 'Plumber', amount: 2500, at: on(month(1), 20));
    await rr.addCost(unit('Shop 3'), what: 'Property tax', amount: 8000, at: on(month(6), 10));
    await rr.addCost(unit('Upper portion'), what: 'Repairs after tenant left', amount: 6500, at: on(month(1), 8));
  }

  if (fees) {
    open = await repo.createAccount('City Academy', type: AccountType.fees);
    final fr = FeeRepository(repo);
    DateTime month(int back) => DateTime(today.year, today.month - back);
    DateTime on(DateTime m, int day, [int hour = 11]) => DateTime(m.year, m.month, day, hour);
    final five = await fr.addGroup(accountId: open.id, name: 'Class 5', fee: 2500, dueDay: 10);
    await fr.changeGroupFee(five, amount: 3000, fromMonth: month(2));
    final six = await fr.addGroup(accountId: open.id, name: 'Class 6', fee: 3500, dueDay: 10);
    final coding = await fr.addGroup(accountId: open.id, name: 'Weekend coding', fee: 4000, dueDay: FeeGroup.joiningDay);
    Future<FeeMember> member(FeeGroup g, String name, String phone, DateTime joined) async => (await fr.addMembers(
      accountId: open.id,
      groupId: g.id,
      people: [(personId: null, name: name, phone: phone)],
      joinedOn: joined,
    )).single;
    Future<void> pay(FeeMember m, double amount, DateTime at, {List<(String, double)> charges = const [], String note = ''}) async {
      if (!at.isAfter(now)) await fr.collect(m, months: amount, charges: charges, at: at, note: note);
    }

    final ali = await member(five, 'Ali Raza', '0300 1234567', on(month(8), 1));
    for (var k = 8; k >= 0; k--) {
      await pay(ali, k <= 2 ? 3000 : 2500, on(month(k), k == 0 ? 1 : 3));
    }
    final hina = await member(five, 'Hina Malik', '0345 5551234', on(month(3), 4));
    final admission = await fr.addCharge(hina, what: 'Admission', amount: 5000, dueOn: on(month(3), 4));
    await pay(hina, 2500, on(month(3), 4), charges: [(admission.id, 5000)]);
    for (var k = 2; k >= 1; k--) {
      await pay(hina, 3000, on(month(k), 8));
    }
    final usman = await member(five, 'Usman Tariq', '0333 9876543', on(month(6), 1));
    for (var k = 6; k >= 2; k--) {
      await pay(usman, k <= 2 ? 3000 : 2500, on(month(k), 9));
    }
    final zainab = await member(five, 'Zainab Ali', '+92 321 7654321', on(month(5), 1));
    await fr.changeFee(zainab, amount: 2000, fromMonth: month(2));
    for (var k = 5; k >= 1; k--) {
      await pay(zainab, k <= 2 ? 2000 : 2500, on(month(k), 6), note: k == 2 ? 'Scholarship from now' : '');
    }
    await pay(zainab, 1000, on(month(0), 1, 17), note: 'Rest next week');
    final bilal = await member(five, 'Bilal Hussain', '0311 3334445', on(month(9), 1));
    for (var k = 9; k >= 3; k--) {
      await pay(bilal, 2500, on(month(k), 5));
    }
    await fr.leave(bilal, DateTime(today.year, today.month - 2, 0));

    final sara = await member(six, 'Sara Ahmed', '0301 2223334', on(month(10), 1));
    for (var k = 10; k >= 2; k--) {
      await pay(sara, 3500, on(month(k), 7));
    }
    await pay(sara, 10500, on(month(1), 8), note: 'Three months');
    final omar = await member(six, 'Omar Farooq', '0312 4445556', on(month(4), 1));
    for (var k = 4; k >= 3; k--) {
      await pay(omar, 3500, on(month(k), 9));
    }
    await fr.addCharge(omar, what: 'Exam fee', amount: 1500, dueOn: on(month(0), 1));
    await member(six, 'Fatima Noor', '', today.add(const Duration(days: 6)));
    final ayesha = await member(six, 'Ayesha Khan', '0322 1112223', on(month(7), 1));
    for (var k = 7; k >= 3; k--) {
      await pay(ayesha, 3500, on(month(k), 6));
    }
    await fr.leave(ayesha, DateTime(today.year, today.month - 1, 0));

    final danish = await member(coding, 'Danish Iqbal', '0300 7778889', on(month(2), 14));
    for (var k = 2; k >= 0; k--) {
      await pay(danish, 4000, on(month(k), 14));
    }
    final maryam = await member(coding, 'Maryam Shah', '0333 1212121', on(month(1), 22));
    await pay(maryam, 4000, on(month(1), 22));
  }

  if (staff) {
    final bakery = await repo.createAccount('Bakery');
    open = await repo.createAccount('Bakery staff', type: AccountType.staff);
    final sr = StaffRepository(repo);
    await sr.setPayDay(open.id, 5);
    DateTime month(int back) => DateTime(today.year, today.month - back);
    DateTime on(DateTime m, int day, [int hour = 18]) => DateTime(m.year, m.month, day, hour);
    Future<StaffMember> hire(String name, String phone, String role, double salary, DateTime joined, {bool daily = false}) =>
        sr.addMember(accountId: open.id, name: name, phone: phone, role: role, daily: daily, salary: salary, joinedOn: joined);
    Future<void> pay(StaffMember m, String name, DateTime mo, double amount, DateTime at, {String note = '', bool book = false}) async {
      if (at.isAfter(now)) return;
      await sr.pay([(member: m, name: name, month: mo, amount: amount)], at: at, note: note, cashBook: book ? bakery.id : null);
    }

    final imran = await hire('Imran Ali', '0300 1112223', 'Cashier', 35000, on(month(14), 1));
    await sr.changeSalary(imran, salary: 38000, fromMonth: month(3));
    for (var k = 14; k >= 1; k--) {
      await pay(imran, 'Imran Ali', month(k), k <= 3 ? 38000 : 35000, on(month(k - 1), 4), book: k <= 2);
    }
    await sr.addAdjustment(imran, name: 'Imran Ali', kind: StaffKind.advance, month: month(0), amount: 12000, perMonth: 4000,
        reason: 'Medical', at: on(month(1), 20), cashBook: bakery.id);
    await sr.addAdjustment(imran, name: 'Imran Ali', kind: StaffKind.bonus, month: month(0), amount: 5000, reason: 'Year end',
        at: today);

    final nadia = await hire('Nadia Perveen', '0345 2223334', 'Accountant', 45000, on(month(6), 1));
    for (var k = 6; k >= 1; k--) {
      await pay(nadia, 'Nadia Perveen', month(k), 45000, on(month(k - 1), 5), note: 'Bank transfer');
    }
    await pay(nadia, 'Nadia Perveen', month(0), 20000, on(month(0), today.day > 2 ? today.day - 2 : 1, 12), note: 'Rest at month end');

    final kashif = await hire('Kashif Mehmood', '0333 4445556', 'Driver', 28000, on(month(10), 1));
    for (var k = 10; k >= 1; k--) {
      await pay(kashif, 'Kashif Mehmood', month(k), k == 1 ? 25000 : 28000, on(month(k - 1), 3), book: k <= 2);
    }
    await sr.addAdjustment(kashif, name: 'Kashif Mehmood', kind: StaffKind.absence, month: month(0), days: 2, reason: 'Sick',
        at: today);

    final rashid = await hire('Rashid Khan', '0311 6667778', 'Helper', 1200, on(month(4), 1), daily: true);
    for (var k = 4; k >= 1; k--) {
      await sr.addAdjustment(rashid, name: 'Rashid Khan', kind: StaffKind.days, month: month(k), days: 26, at: on(month(k), 28));
      await pay(rashid, 'Rashid Khan', month(k), 26 * 1200, on(month(k - 1), 2));
    }
    await sr.addAdjustment(rashid, name: 'Rashid Khan', kind: StaffKind.days, month: month(0), days: 14,
        reason: 'First two weeks', at: today);

    await hire('Saima Bibi', '', 'Cleaner', 18000, today.subtract(const Duration(days: 11)));

    final tariq = await hire('Tariq Javed', '0322 8889990', 'Security guard', 25000, on(month(9), 1));
    for (var k = 9; k >= 2; k--) {
      await pay(tariq, 'Tariq Javed', month(k), 25000, on(month(k - 1), 4), book: true);
    }
    await sr.leave(tariq, DateTime(today.year, today.month - 1, 15));

    await hire('Zubair Ahmed', '0301 5554443', 'Baker', 40000, today.add(const Duration(days: 6)));
  }

  if (invoices) {
    open = await repo.createAccount('Studio bills', type: AccountType.invoices);
    final ir = InvoiceRepository(repo);
    DateTime ago(int days) => today.subtract(Duration(days: days));
    await ir.saveSettings(InvoiceSettings(
      accountId: open.id,
      name: 'Abbas Design Studio',
      address: '12 Mall Road, Lahore',
      phone: '0300 1112223',
      prefix: 'INV-',
      startNumber: 1001,
      dueDays: 15,
      footer: 'Bank transfer to Meezan Bank, account 0101 2345 6789. Thank you for your business.',
    ));
    await ir.saveItem(accountId: open.id, name: 'Logo design', price: 15000);
    await ir.saveItem(accountId: open.id, name: 'Business cards, 500', price: 3500);
    final ali = await ir.save(
      accountId: open.id,
      newPerson: (name: 'Ali Raza', phone: '0300 1234567', email: 'ali@example.com'),
      issuedOn: ago(60),
      dueOn: ago(45),
      lines: [(what: 'Logo design', quantity: 1, price: 15000), (what: 'Website, five pages', quantity: 1, price: 30000)],
      issue: true,
    );
    final sara = await ir.save(
      accountId: open.id,
      newPerson: (name: 'Sara Ahmed', phone: '0321 7654321', email: ''),
      issuedOn: ago(30),
      dueOn: ago(15),
      lines: [(what: 'Brochure design', quantity: 1, price: 12000), (what: 'Printing, 500 copies', quantity: 500, price: 13)],
      issue: true,
    );
    final hamid = await ir.save(
      accountId: open.id,
      newPerson: (name: 'Hamid Traders', phone: '042 3578 9900', email: ''),
      issuedOn: ago(12),
      dueOn: today.add(const Duration(days: 3)),
      lines: [(what: 'Design', quantity: 2, price: 1500), (what: 'Printing', quantity: 1, price: 2000)],
      discount: 10,
      discountKind: DiscountKind.percent,
      taxPercent: 5,
      note: 'Thank you for choosing us.',
      issue: true,
    );
    final paid = await ir.save(
      accountId: open.id,
      personId: ali.personId,
      issuedOn: ago(8),
      dueOn: today.add(const Duration(days: 7)),
      lines: [(what: 'Business cards, 500', quantity: 2, price: 3500)],
      issue: true,
    );
    final gone = await ir.save(
      accountId: open.id,
      personId: hamid.personId,
      issuedOn: ago(6),
      dueOn: today.add(const Duration(days: 9)),
      lines: [(what: 'Banner', quantity: 1, price: 6000)],
      issue: true,
    );
    await ir.cancel(gone);
    await ir.save(
      accountId: open.id,
      personId: sara.personId,
      issuedOn: ago(2),
      dueOn: today.add(const Duration(days: 13)),
      lines: [(what: 'Social media posts', quantity: 12, price: 1500)],
    );
    await ir.receive(accountId: open.id, customer: 'Ali Raza', parts: [(ali, 20000)], at: ago(40), method: PayMethod.bank, note: 'First part');
    await ir.receive(accountId: open.id, customer: 'Ali Raza', parts: [(paid, 7000)], at: ago(5));
  }

  if (grocery) {
    open = await repo.createAccount('Ration', type: AccountType.grocery);
    final gr = GroceryRepository(repo);
    final items = await gr.addItems(open.id, [
      (name: 'Flour', unit: ShopUnit.kg, usual: 20, category: GroceryCategory.staples, price: 115),
      (name: 'Rice', unit: ShopUnit.kg, usual: 5, category: GroceryCategory.staples, price: 320),
      (name: 'Sugar', unit: ShopUnit.kg, usual: 3, category: GroceryCategory.staples, price: 150),
      (name: 'Cooking oil', unit: ShopUnit.litre, usual: 5, category: GroceryCategory.staples, price: 560),
      (name: 'Lentils', unit: ShopUnit.kg, usual: 2, category: GroceryCategory.staples, price: 300),
      (name: 'Tea', unit: ShopUnit.pack, usual: 2, category: GroceryCategory.staples, price: 450),
      (name: 'Onions', unit: ShopUnit.kg, usual: 5, category: GroceryCategory.produce, price: 90),
      (name: 'Potatoes', unit: ShopUnit.kg, usual: 5, category: GroceryCategory.produce, price: 70),
      (name: 'Tomatoes', unit: ShopUnit.kg, usual: 4, category: GroceryCategory.produce, price: 120),
      (name: 'Milk', unit: ShopUnit.litre, usual: 30, category: GroceryCategory.dairy, price: 200),
      (name: 'Yogurt', unit: ShopUnit.kg, usual: 4, category: GroceryCategory.dairy, price: 220),
      (name: 'Eggs', unit: ShopUnit.piece, usual: 30, category: GroceryCategory.dairy, price: 28),
      (name: 'Chicken', unit: ShopUnit.kg, usual: 4, category: GroceryCategory.meat, price: 650),
      (name: 'Washing powder', unit: ShopUnit.pack, usual: 2, category: GroceryCategory.cleaning, price: 380),
      (name: 'Dish soap', unit: ShopUnit.piece, usual: 2, category: GroceryCategory.cleaning, price: 150),
    ]);
    final byName = {for (final i in items) i.name: i};
    const shops = ['Imtiaz', 'Al Fatah', 'Corner shop'];
    // Prices a little higher each month, some cheaper at one shop.
    for (final (back, budget, rise) in [(3, 27000.0, 0.0), (2, 28000.0, 0.03), (1, 29000.0, 0.05)]) {
      final m = DateTime(today.year, today.month - back);
      final month = await gr.startMonth(open.id, m, budget: budget, plan: [
        for (final i in items) (item: i, quantity: i.usual, price: i.price),
      ]);
      for (final (n, i) in items.indexed) {
        final shop = shops[n % 3];
        final price = (i.price * (1 + rise + (shop == 'Al Fatah' ? -0.02 : 0)) * 100).round() / 100;
        await gr.buy(
          accountId: open.id,
          monthId: month.id,
          item: i,
          quantity: back == 1 && i.name == 'Chicken' ? 5 : i.usual,
          price: price,
          on: DateTime(m.year, m.month, 3 + n % 20),
          shop: shop,
        );
      }
    }
    final now = await gr.startMonth(open.id, DateTime(today.year, today.month), budget: 30000, plan: [
      for (final i in items)
        (item: i, quantity: i.usual, price: (i.price * 1.05 * 100).round() / 100),
    ]);
    final first = DateTime(today.year, today.month);
    Future<void> got(String name, double q, double price, {String shop = 'Imtiaz', DateTime? on}) => gr.buy(
      accountId: open.id,
      monthId: now.id,
      item: byName[name],
      quantity: q,
      price: price,
      on: on ?? today,
      shop: shop,
    );
    await got('Flour', 10, 130, on: first);
    await got('Rice', 5, 340, on: first);
    await got('Cooking oil', 5, 590, on: first);
    await got('Milk', 15, 210, shop: 'Corner shop', on: first);
    await got('Milk', 10, 215, shop: 'Corner shop');
    await got('Eggs', 30, 30);
    await got('Onions', 5, 85, shop: 'Al Fatah');
    await got('Chicken', 4, 700, shop: 'Al Fatah');
    await gr.buy(
      accountId: open.id,
      monthId: now.id,
      extra: (name: 'Candles', unit: ShopUnit.piece, category: GroceryCategory.other),
      quantity: 6,
      price: 40,
      on: today,
      shop: 'Corner shop',
    );
  }

  if (bookings) {
    open = await repo.createAccount('Raza Tent Service', type: AccountType.bookings);
    final br = BookingRepository(repo);
    final hall = await br.saveItem(accountId: open.id, name: 'Marquee hall', by: ChargeBy.booking, rate: 40000, quantity: 1, deposit: 10000);
    final chairs = await br.saveItem(accountId: open.id, name: 'Chairs', by: ChargeBy.day, rate: 20, quantity: 200);
    final tents = await br.saveItem(accountId: open.id, name: 'Tents', by: ChargeBy.day, rate: 3000, quantity: 6);
    final gen = await br.saveItem(accountId: open.id, name: 'Generator', by: ChargeBy.hour, rate: 1500, quantity: 2, deposit: 5000);
    final car = await br.saveItem(accountId: open.id, name: 'Car with driver', by: ChargeBy.day, rate: 8000, quantity: 1, deposit: 10000);
    LineDraft line(BookingItem i, int q) => (itemId: i.id, name: i.name, quantity: q, rate: i.rate, by: i.charge);
    DateTime on(int days, [int h = 0]) => today.add(Duration(days: days, hours: h));

    final ali = await br.save(
      accountId: open.id,
      newPerson: (name: 'Ali Raza', phone: '0300 1234567', email: ''),
      starts: on(1),
      ends: on(2),
      place: 'Model Town, Lahore',
      lines: [line(hall, 1), line(chairs, 150), line(tents, 2)],
      discount: 4000,
      deposit: 10000,
      note: 'Wedding. Set up by 4 pm.',
    );
    await br.receive(booking: ali, customer: 'Ali Raza', payment: 20000, deposit: 10000, at: on(-10, 12), method: PayMethod.bank);

    final sara = await br.save(
      accountId: open.id,
      newPerson: (name: 'Sara Ahmed', phone: '0321 7654321', email: ''),
      starts: on(-3),
      ends: on(-1),
      place: 'Murree trip',
      lines: [line(car, 1)],
      deposit: 10000,
    );
    await br.receive(booking: sara, customer: 'Sara Ahmed', payment: 24000, deposit: 10000, at: on(-4, 11));
    await br.handOver(sara, on(-3, 9));

    final hamid = await br.save(
      accountId: open.id,
      newPerson: (name: 'Hamid Traders', phone: '042 3578 9900', email: ''),
      starts: on(0, 18),
      ends: on(0, 23),
      timed: true,
      place: 'Hamid shop, Anarkali',
      lines: [line(gen, 1)],
      deposit: 5000,
    );
    await br.receive(booking: hamid, customer: 'Hamid Traders', payment: 2000, at: on(-1, 16));

    final bilal = await br.save(
      accountId: open.id,
      newPerson: (name: 'Bilal Khan', phone: '0333 4445556', email: ''),
      starts: on(-12),
      ends: on(-10),
      place: 'Johar Town',
      lines: [line(chairs, 50), line(tents, 1)],
    );
    await br.receive(booking: bilal, customer: 'Bilal Khan', payment: 8000, at: on(-13, 10));
    await br.handOver(bilal, on(-12, 8));
    await br.returned(bilal, at: on(-10, 20));

    final fatima = await br.save(
      accountId: open.id,
      newPerson: (name: 'Fatima Noor', phone: '0345 1112223', email: ''),
      starts: on(-40),
      ends: on(-40),
      place: 'DHA Phase 5',
      lines: [line(hall, 1), line(chairs, 200)],
      deposit: 10000,
    );
    await br.receive(booking: fatima, customer: 'Fatima Noor', payment: 44000, deposit: 10000, at: on(-50, 12), method: PayMethod.bank);
    await br.handOver(fatima, on(-40, 9));
    await br.returned(fatima, at: on(-39, 10), damage: 1500, damageNote: 'Three chairs broken', depositBack: 8500);

    final usman = await br.save(
      accountId: open.id,
      newPerson: (name: 'Usman Ghani', phone: '0301 9998887', email: ''),
      starts: on(-25),
      ends: on(-25),
      lines: [line(hall, 1)],
    );
    await br.receive(booking: usman, customer: 'Usman Ghani', payment: 15000, at: on(-35, 15));
    await br.cancel(usman, at: on(-30, 11), keep: 5000);

    final nadia = await br.save(
      accountId: open.id,
      newPerson: (name: 'Nadia Hussain', phone: '0312 5556667', email: ''),
      starts: on(6),
      ends: on(6),
      place: 'Gulberg',
      lines: [line(chairs, 100), line(tents, 1)],
      extras: [('Transport', 2500)],
    );
    await br.receive(booking: nadia, customer: 'Nadia Hussain', payment: 5000, at: on(-2, 13));
    final kamran = await br.save(
      accountId: open.id,
      newPerson: (name: 'Kamran Ali', phone: '0322 8889990', email: ''),
      starts: on(9),
      ends: on(10),
      place: 'Iqbal Town',
      lines: [line(chairs, 150)],
    );
    // As if a second phone had booked these days offline: its booking arrives by sync, past the check.
    String day(DateTime d) => DateTime.utc(d.year, d.month, d.day).toIso8601String();
    await repo.db.update('bookings', {'starts_at': day(on(6)), 'ends_at': day(on(7))}, where: 'id = ?', whereArgs: [kamran.id]);
  }

  if (clinic) {
    open = await repo.createAccount('City Care Clinic', type: AccountType.clinic);
    final cr = ClinicRepository(repo);
    await cr.setUp(
      open.id,
      ClinicDetails(accountId: open.id, name: 'City Care Clinic', address: '12 Main Boulevard, Gulberg, Lahore', phone: '042 3571 2345'),
      [
        (name: 'Dr Ayesha Khan', kind: ShareKind.percent, value: 40),
        (name: 'Dr Bilal Ahmed', kind: ShareKind.fixed, value: 300),
        (name: 'Dr Abbas (owner)', kind: ShareKind.none, value: 0),
      ],
      [
        (name: 'Consultation', fee: 1000, shareApplies: true, kind: ServiceKind.consultation),
        (name: 'Follow up', fee: 500, shareApplies: true, kind: ServiceKind.followUp),
        (name: 'Blood test', fee: 800, shareApplies: false, kind: ServiceKind.other),
        (name: 'Dressing', fee: 300, shareApplies: false, kind: ServiceKind.other),
        (name: 'Injection', fee: 200, shareApplies: false, kind: ServiceKind.other),
      ],
    );
    final book = await cr.book(open.id);
    final ayesha = book.doctors.firstWhere((d) => d.name.startsWith('Dr Ayesha'));
    final bilal = book.doctors.firstWhere((d) => d.name.startsWith('Dr Bilal'));
    final owner = book.doctors.firstWhere((d) => d.name.startsWith('Dr Abbas'));
    ServiceDraft of(String name) {
      final x = book.services.firstWhere((s) => s.name == name);
      return (serviceId: x.id, name: x.name, fee: x.fee, shareApplies: x.shareApplies);
    }
    DateTime on(int days, int h, [int m = 0]) => today.add(Duration(days: days, hours: h, minutes: m));
    final ids = <String, String>{};
    Future<ClinicVisit> visit(
      String name,
      ClinicDoctor d,
      DateTime at,
      List<String> services, {
      String phone = '',
      int? age,
      double discount = 0,
      bool free = false,
      String reason = '',
      double? paid,
      PayMethod method = PayMethod.cash,
      DateTime? next,
      bool seen = true,
    }) async {
      final v = await cr.saveVisit(
        accountId: open.id,
        personId: ids[name],
        newPerson: ids[name] == null ? (name: name, phone: phone, email: '') : null,
        doctorId: d.id,
        at: at,
        age: age,
        lines: [for (final s in services) of(s)],
        discount: discount,
        free: free,
        reason: reason,
        nextOn: next,
        paidNow: paid ?? 0,
        method: method,
      );
      ids[name] = v.personId;
      if (seen) await cr.setSeen(v, seen: true);
      return v;
    }

    // Earlier days, so the reports and the patients' history have something to show.
    final names = ['Hamza Iqbal', 'Rabia Anwar', 'Kashif Mehmood', 'Mehwish Tariq', 'Tahir Hussain', 'Saima Javed', 'Imran Qureshi', 'Nida Farooq'];
    for (var d = 24; d >= 1; d--) {
      if (on(-d, 0).weekday == DateTime.sunday) continue;
      for (var i = 0; i < 3 + d % 4; i++) {
        final who = names[(d + i) % names.length];
        final doc = [ayesha, bilal, ayesha, owner][i % 4];
        final services = i % 3 == 0 ? ['Consultation', 'Blood test'] : ['Consultation'];
        final charge = services.length == 2 ? 1800.0 : 1000.0;
        await visit(who, doc, on(-d, 9 + i, 10 * i), services, phone: '0300 55${(d * 7 + i) % 10}${i}12${d % 10}', paid: (d + i) % 7 == 0 ? charge / 2 : charge);
      }
    }
    await visit('Ali Raza', ayesha, on(-5, 10), ['Consultation'], phone: '0300 1234567', age: 42, paid: 1000, next: today);
    await visit('Zara Sheikh', bilal, on(-3, 11), ['Consultation', 'Blood test'], phone: '0321 7654321', age: 29, paid: 800);

    // Today.
    await visit('Sara Ahmed', ayesha, on(0, 9, 5), ['Consultation', 'Blood test'], phone: '0333 4445556', age: 36, discount: 300, reason: 'Staff family', paid: 1000);
    await visit('Bilal Khan', ayesha, on(0, 9, 20), ['Consultation'], phone: '0345 1112223', age: 58, paid: 1000, method: PayMethod.wallet);
    await visit('Fatima Noor', bilal, on(0, 9, 30), ['Consultation', 'Injection'], phone: '0301 9998887', age: 24, paid: 1200);
    await visit('Hamza Iqbal', ayesha, on(0, 10), ['Follow up'], paid: 500, next: today.add(const Duration(days: 7)));
    await visit('Usman Ghani', owner, on(0, 10, 15), ['Consultation'], phone: '0312 5556667', age: 67, free: true, reason: 'Poor patient');
    await visit('Nadia Hussain', bilal, on(0, 10, 40), ['Consultation', 'Dressing'], phone: '0322 8889990', age: 31, paid: 1000, method: PayMethod.card, seen: false);
    await visit('Kamran Ali', ayesha, on(0, 11), ['Consultation'], phone: '0302 3334445', age: 45, seen: false);
    await visit('Rabia Anwar', ayesha, on(0, 11, 20), ['Follow up'], paid: 500, seen: false);
    await cr.addCost(accountId: open.id, what: 'Supplies', amount: 1200, at: on(0, 12));
    await cr.addCost(accountId: open.id, what: 'Rent', amount: 45000, at: on(-today.day + 1, 10), fromCash: false);
    await cr.addCost(accountId: open.id, what: 'Staff', amount: 30000, at: on(-2, 17), fromCash: false);
    await cr.payDoctor(accountId: open.id, doctorId: ayesha.id, amount: 10000, at: on(-1, 18), note: 'For last week');
  }

  if (bus) {
    open = await repo.createAccount('Khyber Coaches', type: AccountType.bus);
    await _seedBus(repo, open.id);
  }

  if (tailor) {
    open = await repo.createAccount('Royal Tailors', type: AccountType.tailor);
    await _seedTailor(repo, open.id);
  }

  if (todo) {
    if (!bills) open = await repo.createAccount('Things to do', type: AccountType.bills);
    await _seedTodo(repo, open.id, flat.id);
  }

  if (instalments) {
    open = await repo.createAccount('Khan Electronics', type: AccountType.instalments);
    await _seedInstalments(repo, open.id);
  }

  if (viewer) await db.update('accounts', {'role': 'viewer', 'is_shared': 1}, where: 'id = ?', whereArgs: [open.id]);
  final ledger = LedgerController(repo, settings);
  await ledger.load();
  await ledger.selectAccount(ledger.accounts.firstWhere((a) => a.id == open.id));
  return (settings, ledger);
}

/// Something in every group, one with steps, one collected in part, and some finished over and under.
Future<void> _seedTodo(LedgerRepository repo, String id, String book) async {
  final tr = TodoRepository(repo);
  final now = DateTime.now();
  DateTime day(int n) => DateTime(now.year, now.month, now.day + n);
  Future<String> person(String name, [String phone = '']) async => (await repo.addPerson(accountId: id, name: name, phone: phone)).id;
  Future<String> add(
    TodoKind kind,
    String title, {
    double? amount,
    int? on,
    int? time,
    String? who,
    bool important = false,
    String note = '',
    TodoRepeat repeats = TodoRepeat.never,
    int before = 0,
    List<(String, double?)> steps = const [],
  }) => tr.save(id, null, (
    kind: kind,
    title: title,
    amount: amount,
    personId: who,
    dueOn: on == null ? null : day(on),
    dueTime: time,
    important: important,
    note: note,
    repeats: repeats,
    remind: true,
    remindBefore: before,
    steps: [for (final (title, amount) in steps) (id: null, title: title, amount: amount)],
    removed: const {},
  ));

  final kamran = await person('Kamran Shah', '0300 5551234');
  final electrician = await person('Javed Electrician', '0301 7778889');
  await add(TodoKind.pay, 'Wiring of the kitchen', amount: 6500, on: -2, who: electrician);
  final eid = await add(
    TodoKind.buy,
    'Eid shopping',
    on: 0,
    time: 1050,
    important: true,
    note: 'Take the old shoes along for the size.',
    steps: [('Clothes for the children', 10000), ('Shoes', 5000), ('Ask for a bill', null)],
  );
  final rows = await tr.read(id);
  await tr.tick(rows.steps.firstWhere((s) => s.itemId == eid && s.title.startsWith('Ask')).id, true);
  final plot = await add(TodoKind.collect, 'The rest for the plot', amount: 20000, on: 0, who: kamran, before: 1);
  await tr.payPart(plot, amount: 12000, day: day(-3), cashBook: book);
  await add(TodoKind.pay, 'School fee', amount: 4500, on: 4, repeats: TodoRepeat.month);
  await add(TodoKind.other, 'Ask the bank about the card', on: 5);
  await add(TodoKind.buy, 'New battery for the inverter', amount: 32000, on: 20);
  await add(TodoKind.collect, 'Committee money from Bilal, for the month that he missed when he was away', amount: 5000, on: 45);
  await add(TodoKind.buy, 'Carpet for the guest room', amount: 45000);
  final gas = await add(TodoKind.pay, 'Gas bill', amount: 2800, on: -4);
  await tr.finish(gas, amount: 3150, day: day(0), cashBook: book);
  final shirt = await add(TodoKind.buy, 'School uniform', amount: 5000, on: -1);
  await tr.finish(shirt, amount: 4600, day: day(0));
  await tr.drop(await add(TodoKind.buy, 'Second hand cycle', amount: 9000, on: -1));
}

/// Plans in every state on both sides: two late, one due today, one with its days moved, a finished and a stopped one.
Future<void> _seedInstalments(LedgerRepository repo, String id) async {
  final ir = InstalmentRepository(repo);
  final now = DateTime.now(), today = DateTime(now.year, now.month, now.day);
  await ir.saveSettings(
    InstalmentSettings(accountId: id, name: 'Khan Electronics', address: '12 Saddar Road, Peshawar', phone: '0300 1234567', card: '17301-7654321-9', footer: 'Please bring this receipt with you.'),
  );
  PlanMoney money(DateTime at, [PayMethod method = PayMethod.cash, String note = '']) => (at: DateTime(at.year, at.month, at.day, 11), method: method, note: note, cashBook: null);
  PartyDraft who(String name, [String phone = '', String card = '', String address = '']) =>
      (personId: null, name: name, phone: phone, email: '', card: card, address: address);
  Future<String> plan(
    PartyDraft person,
    String item,
    double price,
    double advance,
    int count,
    DateTime first, {
    PlanSide side = PlanSide.collect,
    PlanEvery every = PlanEvery.month,
    double? cash,
    String serial = '',
    List<PartyDraft> guarantors = const [],
    String note = '',
  }) {
    final start = instalmentDay(first, every, -1);
    return ir.savePlan(id, (
      side: side,
      person: person,
      guarantors: guarantors,
      item: item,
      serial: serial,
      cashPrice: cash,
      price: price,
      advance: advance,
      startOn: start,
      every: every,
      lines: instalmentDays(splitPrice(price - advance, count)!, first, every),
      remindDays: 1,
      note: note,
    ), money: money(start), cashBooks: const {});
  }

  DateTime months(int n, [int day = 0]) => instalmentDay(DateTime(today.year, today.month, today.day + day), PlanEvery.month, n);
  final ali = await plan(
    who('Ali Raza', '0301 7778889', '17301-1234567-1', 'House 4, Gulbahar, Peshawar'),
    'Honda 125',
    180000,
    30000,
    15,
    months(-5, -6),
    cash: 150000,
    serial: 'PKH-558821',
    guarantors: [who('Javed Mian', '0333 4445556', '17301-2223334-5', 'Hayatabad, Peshawar'), who('Usman Ghani', '0312 5556667')],
    note: 'The motorbike papers are given after the last instalment.',
  );
  await ir.pay(ali, 30000, money(months(-4, -6), PayMethod.bank, 'Transfer 8841'));
  await ir.pay(ali, 14000, money(months(-2, -4)));
  final hina = await plan(who('Hina Gul', '0345 9988776'), 'Samsung A15', 60000, 12000, 12, months(-3), cash: 50000, serial: '352099001761481');
  await ir.pay(hina, 12000, money(months(-1, 1)));
  final bilal = await plan(who('Bilal Khan', '0302 3334445'), 'Washing machine', 45000, 5000, 10, months(-4, 4));
  await ir.pay(bilal, 16000, money(months(-1, 4)));
  final open = InstalmentBook.of(await ir.read(id)).plan(bilal)!.money.instalmentsLeft;
  await ir.move(bilal, instalmentDays(splitPrice(open, 8)!, months(0, 4), PlanEvery.month), what: '24,000 left, now in 8 instalments.', note: 'He changed his job');
  final sana = await plan(who('Sana Iqbal', '0321 2223334'), 'Laptop', 90000, 30000, 6, months(-5), cash: 80000);
  await ir.pay(sana, 40000, money(months(-1)));
  await ir.finish(sana, 1500, money(months(-1, 3)));
  final omar = await plan(who('Omar Farooq', '0315 8889990'), 'iPhone 13', 120000, 20000, 10, months(-2, 2));
  await ir.stop(omar, day: months(-1), givenBack: 10000, money: money(months(-1), PayMethod.cash, 'The phone was brought back'));
  final same = InstalmentBook.of(await ir.read(id)).plan(ali)!.other;
  final again = (personId: same.person!.id, name: same.name, phone: same.phone, email: '', card: same.card, address: same.address);
  await plan(again, 'Fridge', 80000, 0, 40, DateTime(today.year, today.month, today.day + 5), every: PlanEvery.week);
  final plot = await plan(who('Green Valley Homes', '091 5551234'), 'Plot 14, Block C', 1200000, 200000, 40, months(-6, 3), side: PlanSide.pay, cash: 1000000);
  await ir.pay(plot, 150000, money(months(-1, 3), PayMethod.bank));
}

/// Orders in every state, a customer measured twice, one who owes on two orders and a number given twice.
Future<void> _seedTailor(LedgerRepository repo, String id) async {
  final tr = TailorRepository(repo);
  final now = DateTime.now();
  DateTime day(int n) => DateTime(now.year, now.month, now.day + n);
  await tr.start(
    TailorSettings(accountId: id, name: 'Royal Tailors', address: '12 Saddar Road, Peshawar', phone: '0300 1234567', footer: 'Bring this receipt when you collect your clothes.'),
    const {'kameez': 1200, 'shalwar': 600, 'trousers': 900, 'shirt': 1000, 'waistcoat': 2500, 'womens_suit': 2200, 'abaya': 1800},
  );
  final garments = {for (final g in (await tr.read(id)).garments) g.code: g};

  Future<String> person(String name, [String phone = '', TailorFigure figure = TailorFigure.man, String card = '']) =>
      tr.saveCustomer(accountId: id, name: name, phone: phone, figure: figure, card: card);
  Future<TailorSet> measure(String who, String garment, int at, List<double> values, {List<String> style = const [], String note = ''}) => tr.saveSet(
    accountId: id,
    personId: who,
    garmentId: garments[garment]!.id,
    day: day(at),
    unit: TailorUnit.inch,
    from: MeasuredFrom.body,
    values: {for (final (i, v) in values.indexed) garments[garment]!.fields[i].id: v},
    style: style,
    note: note,
  );
  TailorItemDraft item(String garment, int n, {double? price, TailorSet? set, String cloth = '', String colour = '', String note = '', List<String> style = const []}) => (
    id: null,
    garmentId: garments[garment]!.id,
    quantity: n,
    price: price ?? garments[garment]!.price,
    setId: set?.id,
    style: set?.style ?? style,
    note: note,
    clothFrom: ClothFrom.customer,
    clothAmount: cloth,
    colour: colour,
    photo: null,
  );
  Future<TailorOrder> order(String who, int taken, int delivery, List<TailorItemDraft> items, {double advance = 0, double discount = 0, int? trial, bool urgent = false, String note = ''}) => tr.saveOrder(
    accountId: id,
    personId: who,
    takenOn: day(taken),
    trialOn: trial == null ? null : day(trial),
    deliveryOn: day(delivery),
    urgent: urgent,
    discount: discount,
    note: note,
    items: items,
    advance: advance,
    money: (at: day(taken).add(const Duration(hours: 12)), method: PayMethod.cash, note: 'Advance', cashBook: null),
  );
  Future<void> stage(TailorOrder o, TailorStage s, [int? only]) async {
    final items = [for (final i in (await tr.read(id)).items) if (i.orderId == o.id) i.id];
    await tr.setStage(only == null ? items : [items[only]], s);
  }

  final asad = await person('Asad Khan', '0300 5551234', TailorFigure.man, '17301-1234567-1');
  final hina = await person('Hina Gul', '0345 9988776', TailorFigure.woman);
  final bilal = await person('Bilal Ahmed', '0312 4445556');
  final sana = await person('Sana Iqbal', '', TailorFigure.woman);
  final omar = await person('Omar Farooq', '0333 1112223');
  final ali = await person('Ali Raza', '0301 7778889', TailorFigure.child);
  final javed = await person('Javed Mian');
  await person('Kamran Shah', '0321 6667778');

  await measure(asad, 'kameez', -120, [41, 18.5, 40, 38, 26, 24, 20, 9.5, 15.5], style: ['Ban', 'Open sleeve', 'Side pockets']);
  final kameez = await measure(asad, 'kameez', -6, [40.5, 18.5, 41, 39, 26, 24.25, 20, 9.5, 15.75], style: ['Collar', 'Cuff', 'Side pockets', 'Front pocket'], note: 'Left shoulder a little lower');
  final shalwar = await measure(asad, 'shalwar', -6, [40, 38, 46, 15, 8], style: ['Side pocket', 'Drawstring']);
  final suit = await measure(hina, 'womens_suit', -9, [38, 14.5, 36, 30, 38, 22, 21, 17, 7, 6, 37, 14], style: ['Round neck', 'Lining']);
  final waistcoat = await measure(bilal, 'waistcoat', -20, [26, 18, 40, 38, 16], style: ['V neck', 'Front pockets']);
  final small = await measure(ali, 'kameez', -3, [28, 12.5, 27, 26, 18, 16, 13, 7, 11.5]);

  final done = await order(asad, -48, -40, [item('kameez', 2), item('shalwar', 2)], advance: 1000);
  final doneItems = [for (final i in (await tr.read(id)).items) if (i.orderId == done.id) i.id];
  await tr.deliver(id, done.id, doneItems, amount: 1600, money: (at: day(-40), method: PayMethod.bank, note: '', cashBook: null));
  final late = await order(bilal, -14, -3, [item('waistcoat', 1, set: waistcoat, cloth: '1.5 metres', colour: 'Navy')], advance: 1000);
  await stage(late, TailorStage.stitching);
  final ready = await order(hina, -9, -1, [item('womens_suit', 2, set: suit, cloth: '5 metres', colour: 'Maroon')], advance: 2000, discount: 200);
  await stage(ready, TailorStage.ready);
  final now1 = await order(asad, -6, 0, [
    item('kameez', 2, price: 1800, set: kameez, cloth: '4.5 metres each', colour: 'White and grey', note: 'Double stitching on the pockets'),
    item('waistcoat', 1, cloth: '1.75 metres', colour: 'Black'),
  ], advance: 2000, discount: 100, urgent: true, note: 'For a wedding on Sunday');
  await stage(now1, TailorStage.ready, 0);
  await stage(now1, TailorStage.cutting, 1);
  final trial = await order(omar, -4, 2, [item('shirt', 3), item('trousers', 2)], trial: 0, advance: 1500);
  await stage(trial, TailorStage.stitching);
  await order(ali, -3, 4, [item('kameez', 1, price: 800, set: small), item('shalwar', 1, price: 400)]);
  await order(sana, -1, 4, [item('abaya', 2)], advance: 1000);
  await order(asad, 0, 9, [item('shalwar', 3, set: shalwar, cloth: 'As brought', colour: 'Cream')]);
  await tr.cancelOrder((await order(javed, -2, 6, [item('trousers', 1)])).id);
  // Given on two devices while both were offline.
  await repo.db.update('tailor_customers', {'number': 5}, where: 'id = ?', whereArgs: [javed]);
}

/// Buses of 14, 30, 45 and 60 seats: empty, half full and full, today, on days past and on days to come.
Future<void> _seedBus(LedgerRepository repo, String id) async {
  var at = DateTime.now();
  final br = BusRepository(repo, clock: () => at);
  final now = at;
  final today = DateTime(now.year, now.month, now.day);
  DateTime day(int n) => DateTime(now.year, now.month, now.day + n);
  await br.saveSettings(
    BusSettings(
      accountId: id,
      name: 'Khyber Coaches',
      address: 'General Bus Stand, GT Road, Peshawar',
      phone: '091 2567890',
      footer: 'Be at the stand 30 minutes before the bus leaves.',
    ),
  );
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  Paint flat(int c) => Paint()..color = Color(c);
  canvas
    ..drawRect(const Rect.fromLTWH(0, 0, 640, 400), flat(0xFFBFDBFE))
    ..drawRect(const Rect.fromLTWH(0, 300, 640, 100), flat(0xFF64748B))
    ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(60, 110, 520, 200), const Radius.circular(26)), flat(0xFFB91C1C))
    ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(90, 140, 460, 70), const Radius.circular(12)), flat(0xFF1E293B))
    ..drawCircle(const Offset(170, 310), 34, flat(0xFF0F172A))
    ..drawCircle(const Offset(470, 310), 34, flat(0xFF0F172A));
  final png = await (await recorder.endRecording().toImage(640, 400)).toByteData(format: ui.ImageByteFormat.png);
  final daewoo = await br.saveVehicle(
    accountId: id,
    look: BusLook(name: 'Daewoo 7', plate: 'LEA 1234', className: 'AC', onBoard: 'Wi-Fi, charging, meals', seats: SeatPlan.make(45)),
    photo: base64Encode(png!.buffer.asUint8List()),
  );
  final gold = await br.saveVehicle(
    accountId: id,
    look: BusLook(
      name: 'Gold Class',
      plate: 'BPK 077',
      className: 'Executive',
      seats: SeatPlan.make(30, stand: SeatStand.twoOne, style: SeatStyle.executive),
    ),
  );
  final big = await br.saveVehicle(accountId: id, look: BusLook(name: 'Volvo 60', plate: 'KHI 660', seats: SeatPlan.make(60)));
  final van = await br.saveVehicle(accountId: id, look: BusLook(name: 'Hiace', plate: 'C 5521', seats: SeatPlan.make(14, stand: SeatStand.van)));
  final lahore = await br.saveRoute(
    accountId: id,
    road: const BusRoad(
      from: 'Peshawar',
      to: 'Lahore',
      stops: ['Rawalpindi', 'Jhelum'],
      takes: 390,
      fare: 1500,
      parts: [(from: 'Peshawar', to: 'Rawalpindi', fare: 700), (from: 'Rawalpindi', to: 'Lahore', fare: 1000)],
    ),
  );
  final pindi = await br.saveRoute(accountId: id, road: const BusRoad(from: 'Peshawar', to: 'Rawalpindi', takes: 150, fare: 700));
  final swat = await br.saveRoute(accountId: id, road: const BusRoad(from: 'Peshawar', to: 'Swat', takes: 240, fare: 900));
  for (final (route, bus, leaves) in [(lahore, daewoo, 480), (lahore, gold, 1080), (pindi, big, 840), (swat, van, 600)]) {
    await br.saveTiming(accountId: id, routeId: route.id, vehicleId: bus.id, leaves: leaves, weekdays: 127);
  }

  const names = ['Ali Khan', 'Sara Bibi', 'Imran Shah', 'Noor Jahan', 'Bilal Ahmed', 'Hina Tariq', 'Usman Ghani', 'Zara Sheikh', 'Kamran Afridi', 'Rabia Anwar'];
  var turn = 0;
  Future<void> sell(BusTrip trip, List<String> seats, {double? paid, bool reserve = false, String? name, double discount = 0, String? to}) async {
    final who = name ?? names[turn % names.length];
    turn++;
    final fare = trip.road.fareOf(trip.road.from, to ?? trip.road.to) ?? trip.road.fare;
    final due = fare * seats.length - discount;
    await br.saveTicket(
      tripId: trip.id,
      who: (personId: null, name: who, phone: '03${turn % 4}5 ${1112223 + turn * 137}', email: '', card: turn % 3 == 0 ? '17301-${1234567 + turn}-1' : ''),
      seats: [
        for (final (i, s) in seats.indexed)
          (
            id: null,
            seat: s,
            from: trip.road.from,
            to: to ?? trip.road.to,
            fare: fare,
            name: '',
            card: '',
            sex: i == 0 && ['Sara Bibi', 'Noor Jahan', 'Hina Tariq', 'Zara Sheikh', 'Rabia Anwar'].contains(who) ? SeatSex.woman : null,
          ),
      ],
      discount: discount,
      reserve: reserve,
      paidNow: reserve ? 0 : (paid ?? due),
      method: PayMethod.values[turn % 3 == 0 ? 2 : 0],
    );
  }

  Future<List<BusTrip>> trips(int n) async {
    await br.addTimetable(id, day(n), (await br.setup(id)).timings);
    final all = [for (final t in (await br.book(id, day(n), day(n))).trips) t.trip];
    return [for (final l in [480, 1080, 840, 600]) all.firstWhere((t) => t.leaves == l)];
  }

  // Two weeks that are over: closed, with their costs.
  for (final n in [-9, -6, -3, -2, -1]) {
    at = DateTime(today.year, today.month, today.day + n, 7);
    final list = await trips(n);
    for (final (i, t) in list.indexed) {
      final count = [38, 24, 41, 14][i] + n;
      for (var k = 0; k < count; k += 2) {
        final seats = [for (final s in t.bus.seats.seats.skip(k).take(count - k >= 2 ? 2 : 1)) s.name];
        await sell(t, seats, paid: k == 4 && n == -2 ? 500 : null);
      }
      await br.saveCost(tripId: t.id, kind: BusCostKind.diesel, amount: 9000.0 + i * 1500);
      await br.saveCost(tripId: t.id, kind: BusCostKind.crew, amount: 2500, fromCash: i != 1);
      await br.saveCost(tripId: t.id, kind: BusCostKind.toll, amount: 1200);
      if (n != -1) await br.close(t.id);
    }
  }
  // Ahead: tomorrow is full, the days after less and less.
  at = now;
  for (final (n, share) in [(1, 1.0), (2, 0.5), (3, 0.3), (5, 0.15), (8, 0.05)]) {
    for (final t in await trips(n)) {
      final all = [for (final s in t.bus.seats.seats) s.name];
      final count = (all.length * share).round();
      for (var k = 0; k < count; k += 3) {
        await sell(t, all.sublist(k, k + 3 > count ? count : k + 3), reserve: share < 1 && k % 9 == 6);
      }
    }
  }
  // Today: one half full with every mark, one nearly empty; the last two wait on the timetable.
  await br.addTimetable(id, today, [for (final t in (await br.setup(id)).timings) if (t.leaves == 480 || t.leaves == 1080) t]);
  final here = (await br.book(id, today, today)).trips;
  final main = here.firstWhere((t) => t.trip.leaves == 480).trip;
  await br.changeTrip(
    main.id,
    leaves: 23 * 60 + 45,
    road: main.road,
    crew: (driver: 'Gul Zaman', driverPhone: '0301 5551234', conductor: 'Asif', conductorPhone: ''),
  );
  await sell(main, ['1', '2'], name: 'Ali Khan');
  await sell(main, ['3', '4', '7'], name: 'Sara Bibi', discount: 500, paid: 2500);
  await sell(main, ['5'], name: 'Imran Shah', to: 'Rawalpindi');
  await sell(main, ['9', '10'], name: 'Noor Jahan');
  await sell(main, ['12'], name: 'علی خان', paid: 0);
  await sell(main, ['17', '18', '19'], name: 'Bilal Ahmed');
  await sell(main, ['22'], name: 'Kamran Afridi', to: 'Rawalpindi');
  await sell(main, ['25', '26'], name: 'Hina Tariq', paid: 1000);
  await sell(main, ['41', '42', '43', '44', '45'], name: 'Usman Ghani');
  final book = await br.book(id, today, today);
  final boarded = book.trip(main.id)!;
  await br.setBoarded(main.id, [for (final n in ['1', '2', '5']) boarded.seat(n)!.holder!.id], boarded: true);
  // Written early in the day, so that they are still held at whatever hour this runs.
  at = DateTime(today.year, today.month, today.day, 6);
  await sell(main, ['14', '15'], name: 'Zara Sheikh', reserve: true);
  await sell(main, ['30'], name: 'Rabia Anwar', reserve: true);
  await sell(main, ['33'], name: 'Kamran Afridi', reserve: true);
  final late = (await br.trip(main.id))!.seat('33')!.holder!.ticket;
  await repo.db.update('bus_tickets', {'hold_minutes': 2000}, where: 'id = ?', whereArgs: [late.id]);
  at = now;
  // As if a second phone had sold seat 9 while offline.
  final later = (await br.book(id, day(2), day(2))).trips.firstWhere((t) => t.trip.leaves == 480);
  await repo.db.update('bus_ticket_seats', {'seat': '9'}, where: 'id = ?', whereArgs: [later.seat('12')!.holder!.id]);
  await br.saveCost(tripId: main.id, kind: BusCostKind.diesel, amount: 12000);
  await br.saveCost(tripId: main.id, kind: BusCostKind.food, amount: 1500, note: 'Tea and lunch for the crew');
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

/// With [settle] false the picture is taken mid-animation.
Future<void> _shot(WidgetTester tester, String name, {bool settle = true}) async {
  for (var i = 0; i < 5 && settle; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  if (settle) await tester.pumpAndSettle();
  final boundary = _frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _scale.toDouble());
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final f = File('$_out/$name.png');
    await f.create(recursive: true);
    await f.writeAsBytes(png!.buffer.asUint8List());
  });
}

/// What a person types in the walkthrough of a new account, by the field's spot.
const _typed = {
  'amount': '2500',
  'note': 'Salary',
  'name': 'Ali Raza',
  'unit': 'Flat 2',
  'rent': '18000',
  'group': 'Class 5',
  'fee': '1500',
  'salary': '30000',
  'price': '1200',
  'target': '50000',
  'budget': '40000',
  'rate': '5000',
  'doctor': 'Dr Hina',
  'consultation': '800',
  'customer': 'Usman Traders',
  'client': 'Kamran Shah',
  'bus': 'Daewoo 7',
  'seats': '30',
  'shop': 'Royal Tailors',
  'title': 'School shoes',
  'count': '12',
};

/// Goes through the walkthrough of the open account as a person would, with a picture of every step.
Future<void> _walk(WidgetTester tester, String name, List<GuideStep> steps, {required double keyboard}) async {
  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await tester.pump(const Duration(milliseconds: 100));
      final typing = find.byWidgetPredicate((w) => w is EditableText && w.focusNode.hasFocus).evaluate().isNotEmpty;
      tester.view.viewInsets = FakeViewPadding(bottom: typing ? keyboard : 0);
    }
    await tester.pumpAndSettle();
  }

  Finder at(String spot, Finder what) =>
      find.descendant(of: find.byWidgetPredicate((w) => w is Spot && w.id == spot), matching: what);
  final all = [for (var i = 1; i <= steps.length; i++) texts.stepOf(i, steps.length)];
  final place = find.byWidgetPredicate((w) => w is Text && all.contains(w.data));
  final box = find.byWidgetPredicate((w) => '${w.runtimeType}' == '_GuideBox');
  var last = -1;
  while (true) {
    await settle();
    // A slow save: the walkthrough is open, but its next place is not there yet.
    final open = find.byWidgetPredicate((w) => '${w.runtimeType}' == 'GuideLayer');
    for (var i = 0; i < 8 && box.evaluate().isEmpty && open.evaluate().isNotEmpty; i++) {
      await settle();
    }
    if (box.evaluate().isEmpty) break;
    final n = all.indexOf(tester.widget<Text>(place).data!);
    expect(n, greaterThan(last), reason: 'stuck at ${steps[last < 0 ? 0 : last].spot}');
    last = n;
    final step = steps[n];
    final fields = at(step.spot, find.byType(EditableText));
    if (step.kind == GuideKind.fill) {
      if (step.spot == 'members' || step.spot == 'people') {
        for (final who in ['Sara Ahmed', 'Bilal Khan']) {
          await tester.enterText(fields.first, who);
          await tester.pump();
          await tester.tap(at(step.spot, find.byIcon(Icons.person_add_alt_1_rounded)));
          await settle();
        }
      } else if (step.spot == 'line') {
        await tester.enterText(fields.first, 'Paint work');
        await tester.enterText(fields.last, '8000');
      } else if (step.spot == 'route') {
        for (final (i, text) in ['Peshawar', 'Lahore', '1500'].indexed) {
          await tester.enterText(fields.at(i), text);
        }
      } else {
        await tester.enterText(fields.first, _typed[step.spot]!);
      }
      await settle();
    }
    await _shot(tester, '${name}_${n + 1}_${step.spot}');
    final bright = find.byWidgetPredicate((w) => w is Spot && w.id == step.spot).hitTestable().first;
    final hole = (tester.widget(find.byWidgetPredicate((w) => '${w.runtimeType}' == '_Frame')) as dynamic).hole as Rect;
    expect(tester.getRect(box).overlaps(hole), isFalse, reason: 'the box covers ${step.spot}');
    if (step.kind == GuideKind.press) {
      await tester.tap(bright);
    } else {
      await tester.tap(find.text(n == steps.length - 1 ? texts.done : texts.next).last);
    }
    await tester.pump();
  }
  expect(last, steps.length - 1);
  // Selling reads its keys itself.
  final focus = FocusManager.instance.primaryFocus?.context;
  final keys = focus?.findAncestorWidgetOfExactType<CallbackShortcuts>() ?? focus?.findAncestorWidgetOfExactType<SellView>();
  expect(keys, isNotNull, reason: 'the main screen has no keys');
}

void main() {
  sqfliteFfiInit();
  setUpAll(() async {
    await initializeDateFormatting('en');
    await Language.speak(Language.all.firstWhere((l) => l.code == _lang));
  });
  // As lib/boot.dart does on phones. Loaded inside a scene, a part would wait for ever on an earlier scene's fake clock.
  setUpAll(warmParts);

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
        await tester.tap(find.byTooltip(texts.search));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'rent');
        await _shot(tester, 'home_${tag}_search');
      }, skip: _out.isEmpty);
    }
  }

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
        await tester.tap(find.text(texts.cashOut).last);
        await _shot(tester, 'notes_${tag}_form');
        final notes = find.widgetWithText(TextField, texts.notes);
        await tester.tap(notes);
        if (entry.key == 'desktop') await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await _shot(tester, 'notes_${tag}_open');
        await tester.enterText(notes, 'mil sh');
        await _shot(tester, 'notes_${tag}_typed');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  // Phase 37: the quick line, and Cash In and Cash Out from the app's icon.
  for (final (size, at, dark) in [
    ('phone', sizes['phone']!, false),
    ('narrow', const Size(320, 640), true),
    ('desktop', sizes['desktop']!, false),
    ('desktop', sizes['desktop']!, true),
  ]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    testWidgets('quick line $tag', (tester) async {
      await _loadFonts();
      debugDisableShadows = false;
      tester.view.physicalSize = at;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> settle() async {
        for (var i = 0; i < 5; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
      }

      Future<void> tap(Finder what) async {
        await tester.tap(what);
        await settle();
      }

      final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
      await tester.runAsync(() async {
        for (final d in [5, 12, 20]) {
          await l.repo.addEntry(
            accountId: l.current!.id,
            type: EntryType.cashOut,
            amount: 500,
            note: 'Petrol',
            occurredAt: DateTime.now().subtract(Duration(days: d)),
          );
        }
        await l.reload();
      });
      await tester.pumpWidget(_app(s, l));
      await _shot(tester, 'quick_line_${tag}_bar');
      await tap(find.byTooltip(texts.quickLineTip));
      if (size != 'desktop') tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await _shot(tester, 'quick_line_${tag}_empty');
      final field = find.widgetWithText(TextField, texts.quickLineLabel);
      final before = l.allEntries.length;
      Future<void> enter() async {
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await settle();
      }

      await tester.enterText(field, 'petrol');
      await enter();
      expect(l.allEntries.length, before, reason: 'no number, nothing saved');
      await _shot(tester, 'quick_line_${tag}_none');

      await tester.enterText(field, '500 petrol');
      await _shot(tester, 'quick_line_${tag}_read');
      await enter();
      var made = l.allEntries.last;
      expect((l.allEntries.length, made.type, made.amount, made.note), (before + 1, EntryType.cashOut, 500.0, 'Petrol'));
      expect((tester.widget<TextField>(field).controller!.text, tester.widget<TextField>(field).focusNode!.hasFocus), ('', true));
      await _shot(tester, 'quick_line_${tag}_saved');
      await tap(find.text(texts.undo));
      expect(l.allEntries.length, before);
      expect(await tester.runAsync(() => l.repo.deletedEntries(l.current!.id, since: DateTime.now().subtract(const Duration(days: 1)))), isNotEmpty);
      await _shot(tester, 'quick_line_${tag}_undone');

      await tester.enterText(field, '500 petrol');
      await enter();
      await tester.enterText(field, '500 petrol');
      await enter();
      await _shot(tester, 'quick_line_${tag}_twice');
      await tap(find.text(texts.saveNot));
      expect(l.allEntries.length, before + 1);
      await tester.enterText(field, '5k petrol');
      await enter();
      expect(_saying(texts.entryFarText(_v)), findsOneWidget);
      await tap(find.text(texts.entryFarChange));
      expect(l.allEntries.length, before + 1);

      await tester.enterText(field, '2 litres milk for the family from the shop at the corner 340');
      await settle();
      await _shot(tester, 'quick_line_${tag}_other');
      await tap(find.descendant(of: find.byType(Wrap), matching: find.textContaining('340')));
      await tap(find.byTooltip(texts.changeToIn));
      await _shot(tester, 'quick_line_${tag}_flipped');
      await tap(find.widgetWithText(FilledButton, texts.save));
      made = l.allEntries.last;
      expect((made.type, made.amount), (EntryType.cashIn, 340.0));
      expect(made.note, '2 litres milk for the family from the shop at the corner');

      tester.view.resetViewInsets();
      Navigator.of(tester.element(field)).pop();
      await _shot(tester, 'quick_line_${tag}_closed');
      expect(l.allEntries.length, before + 2);
      await tap(find.text(texts.undo));
      expect(l.allEntries.length, before + 1);

      await tester.runAsync(() async {
        await l.repo.db.update('accounts', {'role': 'viewer', 'is_shared': 1}, where: 'id = ?', whereArgs: [l.current!.id]);
        await l.syncArrived();
      });
      await settle();
      expect(find.byTooltip(texts.quickLineTip), findsNothing);
      debugDisableShadows = true;
    }, skip: _out.isEmpty);

    testWidgets('shortcut $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = at;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, debts: true)))!;
      Future<void> settle() async {
        for (var i = 0; i < 5; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
      }

      Future<void> open(EntryType type) async {
        // A start of the app tells it twice.
        IconShortcuts.onOpen!(type);
        IconShortcuts.onOpen!(type);
        await settle();
      }

      final amount = find.byWidgetPredicate((w) => w is TextField && [texts.cashIn, texts.cashOut].contains(w.decoration?.labelText));
      String? label() => tester.widget<TextField>(amount).decoration!.labelText;
      await tester.pumpWidget(_app(s, l));
      await settle();
      expect((l.current!.type, s.shortcutUsed), (AccountType.debt, false));

      await open(EntryType.cashOut);
      expect((l.current!.name, label(), s.shortcutUsed), ('Flat Expenditures', texts.cashOut, true));
      await _shot(tester, 'shortcut_${tag}_form');

      final turned = find.text(texts.entryTurnedIn);
      await open(EntryType.cashIn);
      expect((label(), turned.evaluate().length), (texts.cashIn, 0));
      await tester.tap(find.byTooltip(texts.dayPrevious));
      await settle();
      final yesterday = Fmt.formDate(DateTime.now().subtract(const Duration(days: 1)));
      expect(find.text(yesterday), findsOneWidget);
      await tester.enterText(amount, '250');
      await open(EntryType.cashOut);
      expect((label(), tester.widget<TextField>(amount).controller!.text), (texts.cashOut, '250'));
      expect(find.text(yesterday), findsOneWidget, reason: 'a date the person chose stays');
      expect(turned, findsOneWidget);
      await _shot(tester, 'shortcut_${tag}_turned');
      await tester.tap(find.text(texts.entryChangeBack));
      await settle();
      expect((label(), turned.evaluate().length), (texts.cashIn, 0));
      await open(EntryType.cashOut);
      await tester.tap(find.text(texts.saveAndExit));
      await settle();
      expect((l.allEntries.last.type, l.allEntries.last.amount), (EntryType.cashOut, 250.0));

      await tester.runAsync(() async {
        await l.repo.db.update('accounts', {'role': 'viewer', 'is_shared': 1});
        await l.syncArrived();
      });
      await settle();
      await open(EntryType.cashIn);
      expect(find.byType(EntryFormPage), findsNothing);
      expect(find.text(texts.noCashBook), findsOneWidget);
      await _shot(tester, 'shortcut_${tag}_none', settle: false);
    }, skip: _out.isEmpty);
  }

  // Phase 37: the form that fills itself, its two questions, Repeat and the filter.
  for (final (size, at, dark) in [
    ('phone', sizes['phone']!, false),
    ('phone', sizes['phone']!, true),
    ('desktop', sizes['desktop']!, false),
    ('desktop', sizes['desktop']!, true),
  ]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    testWidgets('faster $tag', (tester) async {
      await _loadFonts();
      debugDisableShadows = false;
      tester.view.physicalSize = at;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> settle() async {
        for (var i = 0; i < 5; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
      }

      Future<void> tap(Finder what) async {
        await tester.tap(what);
        await settle();
      }

      final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
      await tester.runAsync(() async {
        final now = DateTime.now();
        for (final (amount, note, days) in [
          (500.0, 'Petrol', [5, 12, 20, 33]),
          (700.0, 'Petrol', [40]),
          (180.0, 'Milk and bread from the shop at the corner', [4, 6, 9]),
          (60.0, 'Bus', [2, 5, 7, 8, 9]),
          (1200.0, 'Milkman', [2, 32, 62]),
          (350.0, 'Lunch', [6, 13, 20]),
        ]) {
          for (final d in days) {
            await l.repo.addEntry(
              accountId: l.current!.id,
              type: EntryType.cashOut,
              amount: amount,
              note: note,
              occurredAt: DateTime(now.year, now.month, now.day - d, 9),
            );
          }
        }
        await l.reload();
      });
      await tester.pumpWidget(_app(s, l));
      await settle();
      int count(String note) => l.allEntries.where((e) => e.note == note).length;
      final amount = find.byWidgetPredicate((w) => w is TextField && [texts.cashIn, texts.cashOut].contains(w.decoration?.labelText));
      final note = find.widgetWithText(TextField, texts.notes);
      String textOf(Finder f) => tester.widget<TextField>(f).controller!.text;

      await tap(find.text(texts.cashOut).last);
      await _shot(tester, 'faster_${tag}_form');
      final before = l.allEntries.length;
      await tap(find.widgetWithText(ActionChip, 'Petrol'));
      expect((textOf(amount), textOf(note)), ('500', 'Petrol'));
      expect(l.allEntries.length, before, reason: 'a chip never saves');
      await _shot(tester, 'faster_${tag}_filled');
      await tap(find.text(texts.saveAndContinue));
      expect(count('Petrol'), 6);
      ScaffoldMessenger.of(tester.element(amount)).clearSnackBars();

      await tap(find.widgetWithText(ActionChip, 'Petrol'));
      await tap(find.text(texts.saveAndContinue));
      await _shot(tester, 'faster_${tag}_twice');
      await tap(find.text(texts.saveNot));
      expect(count('Petrol'), 6);
      await tap(find.text(texts.saveAndContinue));
      await tap(find.text(texts.saveAnyway));
      expect(count('Petrol'), 7);
      ScaffoldMessenger.of(tester.element(amount)).clearSnackBars();

      await tester.enterText(note, 'petrol');
      await settle();
      expect(textOf(amount), '');
      await _shot(tester, 'faster_${tag}_usual');
      await tap(_saying(texts.amountAsUsual(_v)));
      expect(textOf(amount), '500');
      await tester.enterText(amount, '2000');
      await tester.enterText(amount, '5000');
      await tap(find.text(texts.saveAndContinue));
      await _shot(tester, 'faster_${tag}_far');
      await tap(find.text(texts.entryFarChange));
      expect(count('petrol'), 0);
      await tester.enterText(amount, '1.250,50');
      await _shot(tester, 'faster_${tag}_comma');
      await tester.enterText(amount, '۱۲۵۰');
      expect(textOf(amount), '1250');

      await tester.enterText(amount, '');
      await tester.enterText(note, 'sal');
      await settle();
      final salary = find.descendant(of: find.byType(NoteField), matching: find.byIcon(Icons.history_rounded)).first;
      final changed = find.textContaining(
        RegExp([texts.entryChangedToIn(_v), texts.entryChangedToOut(_v)].map((t) => RegExp.escape(_piece(t))).join('|')),
      );
      bool isOut() => tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, texts.cashOut)).selected;
      await tap(salary);
      expect(_saying(texts.entryChangedToIn(_v)), findsOneWidget);
      await tester.enterText(note, 'Salary May');
      await settle();
      expect(isOut(), isFalse);
      await tester.enterText(note, 'Lunch');
      await settle();
      expect((isOut(), changed.evaluate().length), (true, 0));
      await tester.enterText(note, 'sal');
      await settle();
      await tap(salary);
      await _shot(tester, 'faster_${tag}_changed');
      await tap(_saying(texts.amountAsUsual(_v)));
      await tap(find.text(texts.saveAndContinue));
      final salaried = l.allEntries.lastWhere((e) => e.note == 'Salary');
      expect((salaried.type, salaried.amount), (EntryType.cashIn, 92000.0));
      expect(isOut(), isTrue, reason: 'the next entry is in the direction the person chose');
      ScaffoldMessenger.of(tester.element(amount)).clearSnackBars();
      await tester.enterText(note, 'sal');
      await settle();
      await tap(salary);
      await tap(find.text(texts.entryChangeBack));
      expect(changed, findsNothing);
      expect(isOut(), isTrue);
      await tap(find.byTooltip(texts.back));

      await tap(find.byTooltip(texts.more));
      await tap(find.text(texts.cashOut).last);
      await _shot(tester, 'faster_${tag}_menu');
      await tap(find.text(texts.amountRange));
      await tester.enterText(find.widgetWithText(TextField, texts.amountFrom), '2000');
      await tester.enterText(find.widgetWithText(TextField, texts.amountTo), '500');
      await tap(find.text(texts.amountRangeShow));
      await _shot(tester, 'faster_${tag}_range');
      await tester.enterText(find.widgetWithText(TextField, texts.amountFrom), '500');
      await tester.enterText(find.widgetWithText(TextField, texts.amountTo), '2,000');
      await tap(find.text(texts.amountRangeShow));
      await _shot(tester, 'faster_${tag}_filtered');
      final kept = l.allEntries.where((e) => !e.isIn && e.amount >= 500 && e.amount <= 2000);
      expect(l.visible.toSet(), kept.toSet());
      expect(kept.map((e) => e.amount), containsAll([500, 2000]));
      expect(l.visibleTotals.cashOut, Totals.of(kept).cashOut);
      expect(l.viewQuery, containsPair('only', 'out'));
      l.setAmountRange(999999, null);
      await _shot(tester, 'faster_${tag}_nothing');
      for (final _ in [1, 2]) {
        await tap(find.byTooltip(texts.clear).first);
      }
      expect(l.visible.length, l.allEntries.length);

      final last = l.allEntries.lastWhere((e) => e.note == 'Milkman');
      l.setSearch('Milkman');
      await settle();
      await tap(find.text('Milkman').first);
      await _shot(tester, 'faster_${tag}_details');
      await tap(find.text(texts.repeat));
      await _shot(tester, 'faster_${tag}_repeat');
      expect((textOf(amount), textOf(note)), ('1200', 'Milkman'));
      await tap(find.text(texts.saveAndExit));
      expect(count('Milkman'), 4);
      final made = l.allEntries.lastWhere((e) => e.note == 'Milkman');
      expect((made.type, made.amount, made.id == last.id), (EntryType.cashOut, 1200.0, false));
      expect(DateTime.now().difference(made.occurredAt).inMinutes, 0);

      await tester.runAsync(() => l.transfer(from: l.current!, to: l.accounts.last, amount: 5000, at: DateTime.now()));
      l.setSearch(texts.transferNoteTo('').trim());
      await settle();
      await tap(find.textContaining(texts.transferNoteTo('').trim()).first);
      expect(find.text(texts.delete), findsOneWidget);
      expect(find.text(texts.repeat), findsNothing);
      debugDisableShadows = true;
    }, skip: _out.isEmpty);
  }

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

  testWidgets('type icons', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = Size(32 + 82.0 * (AccountType.values.length + 1), 330);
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
        await tester.tap(find.text(texts.addAccount).last);
        await _shot(tester, 'types_${tag}_grid');
        if (entry.key == 'desktop') {
          final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
          await mouse.addPointer(location: Offset.zero);
          addTearDown(mouse.removePointer);
          await mouse.moveTo(tester.getCenter(find.descendant(of: find.byType(NewAccountPage), matching: find.text(texts.typeBills))));
          await tester.pump(const Duration(seconds: 1));
          await _shot(tester, 'types_${tag}_hover');
          await mouse.moveTo(Offset.zero);
        }
        await tester.tap(find.descendant(of: find.byType(NewAccountPage), matching: find.text(texts.typeExpense)));
        await _shot(tester, 'types_${tag}_name');
        await tester.enterText(find.widgetWithText(TextField, texts.accountName), 'Market');
        await tester.tap(find.text(texts.create));
        await _shot(tester, 'types_${tag}_created');

        final stall = l.accounts.firstWhere((a) => a.name == 'Market stall');
        await tester.runAsync(() => l.selectAccount(stall));
        await _shot(tester, 'types_${tag}_notice_newer');
        await tester.runAsync(() => l.selectAccount(l.accounts.firstWhere((a) => a.name == 'Site work')));
        await _shot(tester, 'types_${tag}_notice_project');

        await tester.pumpWidget(_app(s, l, home: const AccountsPage()));
        await _shot(tester, 'types_${tag}_accounts');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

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

        await tester.tap(find.text(debtWords.give).last);
        await _shot(tester, 'debts_${tag}_give');
        await back();

        await tester.tap(find.text('Ali Raza').first);
        await _shot(tester, 'debts_${tag}_person');
        final pane = phone ? find.byType(PersonPage) : find.byType(PersonPane);
        await tester.tap(find.descendant(of: pane, matching: find.text(debtWords.settle)));
        await _shot(tester, 'debts_${tag}_settle');
        await back();

        await tester.tap(find.text(texts.reminderSend));
        await _shot(tester, 'debts_${tag}_remind');
        await tester.tapAt(Offset(entry.value.width / 2, 5));
        await tester.pumpAndSettle();
        if (phone) {
          await _pageBack(tester);
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text('${texts.overdue}  1'));
        await _shot(tester, 'debts_${tag}_overdue');

        final (vs, vl) = (await tester.runAsync(() => _seed(dark: dark, debts: true, viewer: true)))!;
        await tester.pumpWidget(_app(vs, vl));
        await _shot(tester, 'debts_${tag}_viewer');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  // Someone who can only view, on a small phone.
  for (final (width, dark) in [(320.0, false), (360.0, false), (360.0, true), (412.0, false)]) {
    final tag = '${width.toInt()}_${dark ? 'dark' : 'light'}';
    testWidgets('shop viewer $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = Size(width, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, shop: true, viewer: true)))!;
      await tester.pumpWidget(_app(s, l));
      await _shot(tester, 'shop_viewer_$tag');
      await tester.tap(find.text(shopWords.sellNoItems));
      await _shot(tester, 'shop_viewer_${tag}_ticket');
    }, skip: _out.isEmpty);
  }

  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('shop $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, shop: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'shop_${tag}_sell');

        for (final name in ['Bread large', 'Bread large', 'Cola 1.5L', 'Biscuits']) {
          await tester.tap(find.text(name).first);
          await tester.pump();
        }
        // A USB scanner types the code and presses Enter, wherever the cursor is.
        FocusManager.instance.primaryFocus?.unfocus();
        Future<void> scan(String code) async {
          for (final ch in code.split('')) {
            await tester.sendKeyEvent(LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + int.parse(ch)));
          }
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
          await tester.pumpAndSettle();
        }

        await scan('8964000400013');
        await scan('8964000400013');
        if (phone) {
          await tester.tap(_saying(shopWords.items(_v)).last);
          await tester.pumpAndSettle();
        }
        final ticket = find.byType(TicketPanel);
        expect(find.descendant(of: ticket, matching: find.text('Crisps')), findsOneWidget);
        expect(find.descendant(of: ticket, matching: find.text('Bread large')), findsOneWidget);
        await _shot(tester, 'shop_${tag}_ticket');

        await tester.tap(find.byType(ChargeButton).last);
        await _shot(tester, 'shop_${tag}_charge');
        await tester.tap(find.text(shopWords.chargeExact));
        await tester.pump();
        await tester.tap(find.text(texts.done));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await _shot(tester, 'shop_${tag}_charged');
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        FocusManager.instance.primaryFocus?.unfocus();
        await scan('5012345678900');
        await _shot(tester, 'shop_${tag}_unknown');
        await tester.tap(find.text(shopWords.productAdd));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(TextField, '5012345678900'), findsOneWidget);
        await _shot(tester, 'shop_${tag}_new_product');
        final words = _flutter(tester);
        await tester.tap(find.byTooltip(RegExp('^(${words.backButtonTooltip}|${words.closeButtonTooltip})\$')));
        await tester.pumpAndSettle();

        final tabs = tester.widget<ShopTabBar>(find.byType(ShopTabBar)).controller;
        for (final t in ShopTab.values.skip(1)) {
          tabs.index = t.index;
          await tester.pump();
          await _shot(tester, 'shop_${tag}_${t.name}');
        }
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('savings $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, savings: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'savings_${tag}_home');

        await tester.tap(find.text('New phone').first);
        await _shot(tester, 'savings_${tag}_goal');
        final pane = find.descendant(of: find.byType(GoalPane), matching: find.byType(Scrollable)).first;
        await tester.drag(pane, const Offset(0, -560));
        await _shot(tester, 'savings_${tag}_goal_more');
        if (phone) {
          await _pageBack(tester);
          await tester.pumpAndSettle();
        }

        Future<void> add(String goal, String amount) async {
          await tester.tap(find.widgetWithText(DebtButton, texts.add).last);
          await tester.pumpAndSettle();
          if (phone) await tester.tap(find.descendant(of: find.byType(SavingsFormPage), matching: find.text(goal)));
          await tester.pumpAndSettle();
          final f = find.widgetWithText(TextField, texts.amount);
          await tester.tap(f);
          await tester.pumpAndSettle();
          await tester.enterText(f, amount);
          await tester.pump();
        }

        await add('New phone', '40000');
        await _shot(tester, 'savings_${tag}_add');
        await tester.tap(find.descendant(of: find.byType(SavingsFormPage), matching: find.byType(DebtButton)));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await _shot(tester, 'savings_${tag}_reached');
        await tester.tap(find.text(savingsWords.reachedKeep));
        await tester.pumpAndSettle();

        if (!phone) await tester.tap(find.text('Emergency fund').first);
        await tester.pumpAndSettle();
        await add('Emergency fund', '30000');
        await tester.tap(find.descendant(of: find.byType(SavingsFormPage), matching: find.byType(DebtButton)));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await _shot(tester, 'savings_${tag}_halfway');
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(savingsWords.goalNew));
        await tester.pumpAndSettle();
        await tester.tap(find.text(savingsWords.startWedding).last);
        await tester.enterText(find.widgetWithText(TextField, savingsWords.formTarget), '600000');
        await tester.tap(find.text(savingsWords.formOneYear));
        await tester.pump();
        await tester.scrollUntilVisible(find.text(texts.periodMonthly), 300,
            scrollable: find.descendant(of: find.byType(GoalFormPage), matching: find.byType(Scrollable)).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(texts.periodMonthly));
        await tester.pumpAndSettle();
        await _shot(tester, 'savings_${tag}_new_goal');
        Navigator.of(tester.element(find.text(savingsWords.formCreate))).pop();
        await tester.pumpAndSettle();

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('Holiday fund', type: AccountType.savings));
        });
        await _shot(tester, 'savings_${tag}_empty');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('committee $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, committee: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'committee_${tag}_home');
        if (phone) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
          await _shot(tester, 'committee_${tag}_home_more');
          await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
          await tester.pumpAndSettle();
        }
        final c = tester.element(find.byType(CurrentRoundCard)).read<CommitteeController>();

        Future<void> close(Type page) async {
          Navigator.of(tester.element(find.byType(page))).pop();
          await tester.pumpAndSettle();
        }

        await tester.tap(find.text(committeeWords.roundOf(4, 10)));
        await _shot(tester, 'committee_${tag}_round');
        await tester.tap(find.byTooltip(texts.reminderSend).first);
        await _shot(tester, 'committee_${tag}_remind');
        await tester.tapAt(Offset(entry.value.width / 2, 5));
        await tester.pumpAndSettle();
        await close(RoundPage);

        await tester.tap(find.text(committeeWords.spinWheel).first);
        await _shot(tester, 'committee_${tag}_wheel');
        await tester.tap(find.text(committeeWords.drawStart));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1200));
        await _shot(tester, 'committee_${tag}_spinning', settle: false);
        await tester.pump(const Duration(milliseconds: 4200));
        await tester.pump(const Duration(milliseconds: 700));
        await _shot(tester, 'committee_${tag}_result', settle: false);
        await tester.pumpAndSettle();
        await tester.tap(find.text(texts.done));
        await tester.pumpAndSettle();

        await tester.tap(find.text(committeeWords.collect).last);
        await _shot(tester, 'committee_${tag}_collect');
        await close(CollectPage);

        await tester.tap(find.byTooltip(texts.more));
        await tester.pumpAndSettle();
        await tester.tap(find.text(committeeWords.orderOfPot));
        await _shot(tester, 'committee_${tag}_order');
        await close(OrderPage);

        final bilal = find.descendant(of: find.byType(MemberList), matching: find.text('Bilal Hussain'));
        if (phone) await tester.scrollUntilVisible(bilal, 300, scrollable: find.byType(Scrollable).first);
        await tester.tap(bilal);
        await _shot(tester, 'committee_${tag}_member');
        await tester.tapAt(Offset(entry.value.width / 2, 5));
        await tester.pumpAndSettle();

        await tester.runAsync(() async {
          for (var r = c.book.current!.number; r <= c.book.roundCount; r++) {
            if (c.book.round(r).taker == null) await c.draw(r);
            await c.payOut(r, c.book.pot, DateTime.now());
          }
        });
        if (phone) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
          await tester.pumpAndSettle();
        }
        await _shot(tester, 'committee_${tag}_finished');

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('Office committee', type: AccountType.committee));
        });
        await _shot(tester, 'committee_${tag}_empty');
        await tester.tap(find.text(committeeWords.committeeSetUp));
        await tester.pumpAndSettle();
        await tester.enterText(find.widgetWithText(TextField, committeeWords.formShare), '10000');
        for (final name in ['Imran', 'Fatima', 'Danish']) {
          await tester.enterText(find.widgetWithText(TextField, texts.name), name);
          await tester.ensureVisible(find.text(texts.add));
          await tester.pumpAndSettle();
          await tester.tap(find.text(texts.add));
          await tester.pump();
        }
        await tester.ensureVisible(find.byTooltip(committeeWords.formShareMore).at(1));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(committeeWords.formShareMore).at(1));
        await tester.pump();
        await tester.scrollUntilVisible(_saying(committeeWords.formSummaryMonthly(4, _v, _v, _v, _v)), 300,
            scrollable: find.descendant(of: find.byType(CommitteeFormPage), matching: find.byType(Scrollable)).first);
        await _shot(tester, 'committee_${tag}_setup');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  // Bills and things to do, in one list.
  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('bills $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, bills: true, todo: true)))!;
        await tester.pumpWidget(_app(s, l));
        Future<void> shot(String name) => _shot(tester, 'bills_${tag}_$name');
        await shot('home');

        Future<void> settle() async {
          for (var i = 0; i < 4; i++) {
            await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
            await tester.pump(const Duration(milliseconds: 100));
          }
          await tester.pumpAndSettle();
        }

        Future<void> tap(Finder what) async {
          await tester.ensureVisible(what);
          await tester.pumpAndSettle();
          await tester.tap(what);
          await settle();
        }

        // Back from a page; on a computer what was pressed is beside the list.
        Future<void> back([bool page = true]) async {
          if (page) await tester.tap(find.byType(BackButton).last);
          await settle();
        }

        final list = find.descendant(of: find.byType(BillsList), matching: find.byType(Scrollable)).first;
        Finder row(String text) => find.descendant(of: find.byType(BillsList), matching: find.text(text));
        Future<void> scrollTo(String text) => tester.scrollUntilVisible(row(text), 200, scrollable: list);
        await tester.drag(list, const Offset(0, -700));
        await shot('home_more');
        await tester.drag(list, const Offset(0, 3000));
        await settle();

        await tap(find.text(billsWords.afford));
        await shot('afford_choose');
        await tap(find.byType(DropdownButtonFormField<String>));
        await tap(find.text('Flat Expenditures').last);
        await shot('afford');
        await tester.tapAt(Offset(entry.value.width - 5, 60));
        await settle();
        await shot('home_afford');

        await scrollTo('Electricity');
        await tap(row('Electricity'));
        await shot('bill');
        final pane = find.descendant(of: find.byType(BillPane), matching: find.byType(Scrollable)).first;
        await tester.drag(pane, const Offset(0, -600));
        await shot('bill_more');
        await back(phone);
        if (phone) {
          await tap(find.byTooltip(billsWords.monthView));
          await shot('month');
          await back();
        } else {
          await tap(find.descendant(of: find.byType(MonthView), matching: find.text('${DateTime.now().day}')).first);
          await shot('day');
          await tap(find.text(billsWords.listAllDays));
        }

        await tester.drag(list, const Offset(0, 3000));
        await settle();
        await tap(row('Eid shopping').first);
        await shot('thing');
        await back(phone);
        await scrollTo('The rest for the plot');
        await tap(row('The rest for the plot').first);
        await shot('collect');
        await tap(find.text(billsWords.part).last);
        await shot('part');
        await back();
        await tap(find.text(billsWords.finish).last);
        await tap(find.byType(SwitchListTile).last);
        await shot('finish_book');
        await back();
        await back(phone);

        await tester.drag(list, const Offset(0, 3000));
        await settle();
        if (!phone) await tap(row('Internet').first);
        await tap(find.widgetWithText(DebtButton, billsWords.homeDone));
        await shot('mark_done');
        await back();
        if (phone) {
          await tap(find.widgetWithText(FilterChip, texts.categoryBills));
          await shot('only_bills');
          await tap(find.widgetWithText(DebtButton, billsWords.homeDone));
          await shot('pay');
        }
        if (!phone) await tap(find.widgetWithText(DebtButton, billsWords.homeDone));
        await tester.tap(find.descendant(of: find.byType(PayFormPage), matching: find.byType(DebtButton)));
        await settle();
        await shot('paid');
        await tester.pump(const Duration(seconds: 7));
        await settle();

        await tap(find.widgetWithText(DebtButton, texts.add));
        await shot('add');
        await tap(find.text(billsWords.addBill));
        await tester.enterText(find.widgetWithText(TextField, billsWords.billName), 'Spotify');
        await tester.enterText(find.widgetWithText(TextField, billsWords.billEach), '350');
        await shot('new_bill');
        await back();
        await tap(find.byTooltip(texts.more).last);
        await shot('more');
        await tap(find.text(billsWords.homeAddThing));
        await tester.enterText(find.widgetWithText(TextField, billsWords.todoTitle), 'School shoes');
        await shot('new_thing');
        await back();

        await tester.drag(list, const Offset(0, 3000));
        await settle();
        await tap(find.widgetWithText(FilterChip, texts.all).first);
        await tap(find.widgetWithText(FilterChip, billsWords.listDone));
        await shot('done');

        // An account from before Phase 30, with a type of its own.
        await tester.runAsync(() async {
          final id = (await l.repo.createAccount('Things to do')).id;
          await l.repo.db.insert('account_types', {
            'id': LedgerRepository.newId(),
            'account_id': id,
            'type': 'todo',
            'created_at': isoNow(),
            'updated_at': isoNow(),
          });
          await _seedTodo(l.repo, id, l.accounts.firstWhere((a) => a.name == 'Flat Expenditures').id);
          await l.changed();
          await l.selectAccount(l.accounts.firstWhere((a) => a.id == id));
        });
        await shot('was_todo');
        await tester.runAsync(() async => l.selectAccount(await l.createAccount('Office bills', type: AccountType.bills)));
        await shot('empty');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('rent $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, rent: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'rent_${tag}_home');

        await tester.tap(find.text('Shop 3').first);
        await _shot(tester, 'rent_${tag}_unit');
        final pane = find.descendant(of: find.byType(UnitPane), matching: find.byType(Scrollable)).first;
        await tester.drag(pane, const Offset(0, -500));
        await _shot(tester, 'rent_${tag}_unit_more');
        await tester.drag(pane, const Offset(0, -900));
        await _shot(tester, 'rent_${tag}_unit_end');
        await tester.drag(pane, const Offset(0, 3000));
        await tester.pumpAndSettle();

        await tester.tap(find.descendant(of: find.byType(TenancyCard), matching: find.widgetWithText(DebtButton, rentWords.collect)));
        await _shot(tester, 'rent_${tag}_collect');
        await tester.enterText(find.descendant(of: find.byType(CollectFormPage), matching: find.byType(TextField)).first, '30000');
        await _shot(tester, 'rent_${tag}_collect_more');
        await tester.tap(find.descendant(of: find.byType(CollectFormPage), matching: find.byType(DebtButton)));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await _shot(tester, 'rent_${tag}_receipt');
        // Above the sheet, clear of the menu beside it on a desktop.
        await tester.tapAt(Offset(entry.value.width - 200, 60));
        await tester.pumpAndSettle();
        await _shot(tester, 'rent_${tag}_collected');
        if (phone) {
          await _pageBack(tester);
          await tester.pumpAndSettle();
        }

        await tester.tap(find.text('Upper portion').first);
        await _shot(tester, 'rent_${tag}_empty_unit');
        if (phone) {
          await _pageBack(tester);
          await tester.pumpAndSettle();
        }

        await tester.tap(find.widgetWithText(DebtButton, rentWords.tenantAdd).last);
        await tester.pumpAndSettle();
        await tester.enterText(find.widgetWithText(TextField, texts.name), 'Kamran Shah');
        await tester.enterText(find.widgetWithText(TextField, rentWords.tenantRent), '15000');
        await tester.pumpAndSettle();
        await _shot(tester, 'rent_${tag}_add_tenant');
        Navigator.of(tester.element(find.byType(TenantFormPage))).pop();
        await tester.pumpAndSettle();

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('Shops for rent', type: AccountType.rent));
        });
        await _shot(tester, 'rent_${tag}_empty');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('fees $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, fees: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'fees_${tag}_home');
        if (phone) {
          final list = find.byType(Scrollable).first;
          await tester.drag(list, const Offset(0, -600));
          await _shot(tester, 'fees_${tag}_home_more');
          await tester.drag(list, const Offset(0, 3000));
          await tester.pumpAndSettle();
        }

        // The member list builds its rows as they scroll into view, so one below the window is not there yet.
        final members = find.descendant(of: find.byType(LazyList), matching: find.byType(Scrollable)).first;
        await tester.scrollUntilVisible(find.text('Omar Farooq'), 300, scrollable: members);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Omar Farooq').first);
        await _shot(tester, 'fees_${tag}_member');
        final pane = find.descendant(of: find.byType(MemberPane), matching: find.byType(Scrollable)).first;
        await tester.drag(pane, const Offset(0, -500));
        await _shot(tester, 'fees_${tag}_member_more');
        await tester.drag(pane, const Offset(0, 3000));
        await tester.pumpAndSettle();

        await tester.tap(find.descendant(of: find.byType(MemberPane), matching: find.widgetWithText(DebtButton, feesWords.collect)));
        await _shot(tester, 'fees_${tag}_collect');
        await tester.tap(find.descendant(of: find.byType(FeeCollectPage), matching: find.text(feesWords.collectMonths(2))));
        await _shot(tester, 'fees_${tag}_collect_more');
        await tester.tap(find.descendant(of: find.byType(FeeCollectPage), matching: find.byType(DebtButton)));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await _shot(tester, 'fees_${tag}_receipt');
        await tester.tapAt(Offset(entry.value.width - 200, 60));
        await tester.pumpAndSettle();
        await _shot(tester, 'fees_${tag}_collected');
        if (phone) {
          await _pageBack(tester);
          await tester.pumpAndSettle();
        }

        if (phone) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
          await tester.pumpAndSettle();
          await tester.tap(find.descendant(of: find.byType(ChoiceChip), matching: find.textContaining('Class 6')));
        } else {
          await tester.tap(find.descendant(of: find.byType(GroupPane), matching: find.text('Class 6')));
        }
        await tester.pumpAndSettle();
        // How many there are is not known here, so the 9 is taken out again.
        Finder counted(String nine) => _saying(nine.replaceAll('9', _v));
        await tester.tap(find.descendant(of: find.byType(ChoiceChip), matching: counted(feesWords.homeOverdue(9))));
        await _shot(tester, 'fees_${tag}_filter');
        await tester.tap(find.descendant(of: find.byType(ChoiceChip), matching: counted(feesWords.homeAll(9))).first);
        await tester.pumpAndSettle();

        await tester.tap(counted(feesWords.homeRemind(9)));
        await _shot(tester, 'fees_${tag}_remind');
        await tester.tap(_saying(texts.reminderSkip(_v)));
        await _shot(tester, 'fees_${tag}_remind_next');
        await tester.tap(find.text(texts.stop));
        await tester.pumpAndSettle();

        if (phone) {
          await tester.tap(find.byTooltip(feesWords.groups));
          await _shot(tester, 'fees_${tag}_groups');
          await _pageBack(tester);
          await tester.pumpAndSettle();
        }

        await tester.tap(find.widgetWithText(DebtButton, feesWords.memberAdd).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text(feesWords.membersPaste));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextField, feesWords.membersNames),
          '1. Kamran Shah 0300 5556667\n2. Nida Hassan, 0321 8889990\n3. Asad Mehmood\n4. Rabia Javed',
        );
        await tester.pumpAndSettle();
        await _shot(tester, 'fees_${tag}_add_list');
        await tester.tap(find.text(feesWords.memberOne));
        await tester.pumpAndSettle();
        await tester.enterText(find.widgetWithText(TextField, texts.name), 'Kamran Shah');
        await tester.enterText(find.widgetWithText(TextField, feesWords.feeMonthly), '2500');
        await tester.pumpAndSettle();
        await _shot(tester, 'fees_${tag}_add_member');
        Navigator.of(tester.element(find.byType(MemberFormPage))).pop();
        await tester.pumpAndSettle();

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('Fitness club', type: AccountType.fees));
        });
        await _shot(tester, 'fees_${tag}_empty');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('staff $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, staff: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'staff_${tag}_home');
        final list = find.byType(Scrollable).first;
        if (phone) {
          await tester.drag(list, const Offset(0, -600));
          await _shot(tester, 'staff_${tag}_home_more');
          await tester.drag(list, const Offset(0, 3000));
          await tester.pumpAndSettle();
        }

        Future<void> open(String name) async {
          await tester.ensureVisible(find.text(name).first);
          await tester.pumpAndSettle();
          await tester.tap(find.text(name).first);
          await tester.pumpAndSettle();
        }

        Future<void> back() async {
          if (!phone) return;
          await _pageBack(tester);
          await tester.pumpAndSettle();
        }

        await open('Imran Ali');
        await _shot(tester, 'staff_${tag}_employee');
        final pane = find.descendant(of: find.byType(EmployeePane), matching: find.byType(Scrollable)).first;
        await tester.drag(pane, const Offset(0, -600));
        await _shot(tester, 'staff_${tag}_employee_more');
        await tester.drag(pane, const Offset(0, 3000));
        await tester.pumpAndSettle();

        await tester.tap(find.descendant(of: find.byType(EmployeePane), matching: find.widgetWithText(DebtButton, staffWords.paySalary)));
        await _shot(tester, 'staff_${tag}_pay');
        await tester.enterText(find.widgetWithText(TextField, staffWords.payAmount), '30000');
        await _shot(tester, 'staff_${tag}_pay_part');
        await tester.tap(find.descendant(of: find.byType(PaySalaryPage), matching: find.byType(DebtButton)));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await _shot(tester, 'staff_${tag}_slip');
        await tester.tapAt(Offset(entry.value.width - 200, 60));
        await tester.pumpAndSettle();
        await _shot(tester, 'staff_${tag}_paid');
        await back();

        await tester.tap(find.widgetWithText(DebtButton, staffWords.giveAdvance).last);
        await tester.pumpAndSettle();
        await tester.enterText(find.widgetWithText(TextField, staffWords.advanceAmount), '9000');
        await tester.tap(find.text(staffWords.advanceOver));
        await tester.pumpAndSettle();
        await tester.enterText(find.widgetWithText(TextField, staffWords.advanceEach), '3000');
        await _shot(tester, 'staff_${tag}_advance');
        Navigator.of(tester.element(find.byType(AdvancePage))).pop();
        await tester.pumpAndSettle();

        Future<void> top() async {
          await tester.drag(find.ancestor(of: find.text('Imran Ali').first, matching: find.byType(Scrollable)).first, const Offset(0, 3000));
          await tester.pumpAndSettle();
        }

        // How many there are is not known here, so the 9 is taken out again.
        Finder counted(String nine) => _saying(nine.replaceAll('9', _v));

        await top();
        await tester.tap(counted(staffWords.homePayEveryone(9, _v)));
        await _shot(tester, 'staff_${tag}_pay_all');
        Navigator.of(tester.element(find.byType(PayAllPage))).pop();
        await tester.pumpAndSettle();

        await open('Kashif Mehmood');
        await _shot(tester, 'staff_${tag}_carried');
        await tester.tap(find.descendant(of: find.byType(EmployeePane), matching: find.text(staffWords.daysAbsent)));
        await tester.pumpAndSettle();
        await tester.enterText(find.widgetWithText(TextField, staffWords.daysAbsent), '1');
        await _shot(tester, 'staff_${tag}_absent');
        await tester.tap(find.text(texts.cancel));
        await tester.pumpAndSettle();
        await back();

        await open('Rashid Khan');
        await _shot(tester, 'staff_${tag}_daily');
        await back();

        await top();
        await tester.tap(find.descendant(of: find.byType(ChoiceChip), matching: find.textContaining(texts.notPaid)));
        await _shot(tester, 'staff_${tag}_filter');
        await tester.tap(find.descendant(of: find.byType(ChoiceChip), matching: counted(staffWords.homeLeft(9))));
        await _shot(tester, 'staff_${tag}_left');
        await tester.tap(find.descendant(of: find.byType(ChoiceChip), matching: counted(staffWords.homeAll(9))).first);
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(staffWords.homeAddHint));
        await tester.pumpAndSettle();
        await tester.enterText(find.widgetWithText(TextField, texts.name), 'Asif Raza');
        await tester.enterText(find.widgetWithText(TextField, staffWords.formRole), 'Baker');
        await tester.enterText(find.widgetWithText(TextField, staffWords.monthlySalary), '32000');
        await tester.pumpAndSettle();
        await _shot(tester, 'staff_${tag}_add');
        Navigator.of(tester.element(find.byType(EmployeeFormPage))).pop();
        await tester.pumpAndSettle();

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('Shop staff', type: AccountType.staff));
        });
        await _shot(tester, 'staff_${tag}_empty');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('group $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, group: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'group_${tag}_home');
        if (phone) {
          final list = find.byType(Scrollable).first;
          await tester.drag(list, const Offset(0, -700));
          await _shot(tester, 'group_${tag}_home_more');
          await tester.drag(list, const Offset(0, -900));
          await _shot(tester, 'group_${tag}_home_end');
          await tester.drag(list, const Offset(0, 3000));
          await tester.pumpAndSettle();
        }

        Future<void> close(Type page) async {
          Navigator.of(tester.element(find.byType(page))).pop();
          await tester.pumpAndSettle();
        }

        final dinner = find.text('Dinner at Karimabad');
        if (phone) await tester.scrollUntilVisible(dinner, 300, scrollable: find.byType(Scrollable).first);
        await tester.ensureVisible(dinner);
        await tester.pumpAndSettle();
        await tester.tap(dinner);
        await _shot(tester, 'group_${tag}_expense');
        await tester.tapAt(Offset(entry.value.width / 2, 5));
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(DebtButton, groupWords.expenseAdd));
        await tester.pumpAndSettle();
        await tester.enterText(find.widgetWithText(TextField, texts.amount), '4800');
        await tester.enterText(find.widgetWithText(TextField, groupWords.expenseWhat), 'Breakfast');
        await tester.tap(find.text(groupWords.splitShares));
        await tester.pumpAndSettle();
        final formList = find.descendant(of: find.byType(ExpenseFormPage), matching: find.byType(Scrollable)).first;
        Future<Finder> part(String name) async {
          final who = find.descendant(of: find.byType(ExpenseFormPage), matching: find.text(name)).last;
          await tester.scrollUntilVisible(who, 200, scrollable: formList);
          await tester.pumpAndSettle();
          return find.descendant(
            of: find.ancestor(of: who, matching: find.byType(InkWell)).first,
            matching: find.byType(TextField),
          );
        }

        await tester.enterText(await part('Bilal Hussain'), '2');
        await tester.pumpAndSettle();
        await _shot(tester, 'group_${tag}_add_shares');
        await tester.scrollUntilVisible(find.text('%'), -200, scrollable: formList);
        await tester.tap(find.text('%'));
        await tester.pumpAndSettle();
        await tester.enterText(await part('Sara Ahmed'), '40');
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(DebtButton, groupWords.expenseSave));
        await tester.pumpAndSettle();
        await _shot(tester, 'group_${tag}_add_refused');
        await close(ExpenseFormPage);

        if (phone) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(find.text(groupWords.oweRecord).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(groupWords.oweRecord).first);
        await tester.pumpAndSettle();
        await _shot(tester, 'group_${tag}_settle');
        await close(SettleFormPage);

        await tester.tap(find.byTooltip(texts.more));
        await _shot(tester, 'group_${tag}_more');
        await tester.tap(find.text(groupWords.summarySend));
        await _shot(tester, 'group_${tag}_summary');
        await tester.tapAt(Offset(entry.value.width / 2, 5));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(texts.more));
        await tester.pumpAndSettle();
        await tester.tap(find.text(groupWords.peopleInGroup));
        await _shot(tester, 'group_${tag}_people');
        await close(GroupPeoplePage);

        await tester.runAsync(() async {
          await l.repo.db.update('group_members', {'user_id': null});
          await l.changed();
        });
        for (var i = 0; i < 5; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.drag(
          find.ancestor(of: find.text(groupWords.whoOwes), matching: find.byType(Scrollable)).first,
          const Offset(0, 3000),
        );
        await _shot(tester, 'group_${tag}_which_one');
        expect(find.byType(WhoAreYouCard), findsOneWidget);

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('Dinner on Friday', type: AccountType.group));
        });
        await _shot(tester, 'group_${tag}_empty');
        await tester.tap(find.text(groupWords.setUp));
        await tester.pumpAndSettle();
        for (final name in ['Imran', 'Fatima', 'Danish']) {
          await tester.enterText(find.widgetWithText(TextField, texts.name), name);
          await tester.tap(find.text(texts.add));
          await tester.pumpAndSettle();
        }
        await _shot(tester, 'group_${tag}_setup');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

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

  for (final dark in [false, true]) {
    final look = dark ? 'dark' : 'light';
    Future<(SettingsController, LedgerController, Account)> seeded(WidgetTester tester) async {
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, debts: true)))!;
      final debt = l.current!;
      await tester.runAsync(() => l.selectAccount(l.accounts.firstWhere((a) => a.name == 'Flat Expenditures')));
      return (s, l, debt);
    }

    testWidgets('menu desktop $look', (tester) async {
      await _loadFonts();
      debugDisableShadows = false;
      // A computer: in a test the app otherwise takes itself for an Android tablet, which has no rail.
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      tester.view.physicalSize = const Size(1280, 860);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l, debt) = await seeded(tester);
      await tester.pumpWidget(_app(s, l, cloud: _SignedIn(l, s)));
      final name = 'menu_desktop_$look';
      void go(String path) => GoRouter.of(tester.element(find.byType(AppSidebar))).go(path);
      await _shot(tester, '${name}_open');
      await tester.tap(find.text(texts.reports));
      await _shot(tester, '${name}_group_closed');
      await tester.tap(find.text(texts.reports));
      await tester.pumpAndSettle();
      await tester.tap(find.text(texts.insights));
      await _shot(tester, '${name}_report');
      await tester.tap(find.byTooltip(texts.sidebarCloseKeys));
      await _shot(tester, '${name}_rail');
      await tester.tap(find.byTooltip(texts.reports));
      await _shot(tester, '${name}_rail_reports');
      await tester.tapAt(const Offset(900, 600));
      await tester.pumpAndSettle();
      go('/');
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(700, 500));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byTooltip(texts.sidebarOpenKeys)));
      await tester.pump(const Duration(seconds: 1));
      await _shot(tester, '${name}_rail_hover');
      await mouse.moveTo(const Offset(700, 500));
      await tester.pumpAndSettle();
      await _shot(tester, '${name}_rail_home');
      await tester.runAsync(() => l.selectAccount(debt));
      await _shot(tester, '${name}_debt_rail');
      await tester.tap(find.byTooltip(texts.sidebarOpenKeys));
      await _shot(tester, '${name}_debt_open');
      go('/insights');
      await _shot(tester, '${name}_debt_insights');
      go('/activity');
      await _shot(tester, '${name}_debt_activity');
      debugDefaultTargetPlatformOverride = null;
      debugDisableShadows = true;
    }, skip: _out.isEmpty);

    testWidgets('menu phone $look', (tester) async {
      await _loadFonts();
      debugDisableShadows = false;
      tester.view.physicalSize = const Size(412, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l, debt) = await seeded(tester);
      await tester.pumpWidget(_app(s, l, cloud: _SignedIn(l, s)));
      final name = 'menu_phone_$look';
      await _shot(tester, '${name}_home');
      await tester.tap(find.byTooltip(texts.menu));
      await _shot(tester, '${name}_drawer');
      await tester.tap(find.text(texts.reports));
      await _shot(tester, '${name}_drawer_closed');
      await tester.tap(find.byTooltip(texts.menuClose));
      await tester.pumpAndSettle();
      await tester.runAsync(() => l.selectAccount(debt));
      await _shot(tester, '${name}_debt_home');
      await tester.tap(find.byTooltip(texts.menu));
      await _shot(tester, '${name}_debt_drawer');
      debugDisableShadows = true;
    }, skip: _out.isEmpty);

    testWidgets('menu tablet $look', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = const Size(1180, 820);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l, debt) = await seeded(tester);
      await tester.pumpWidget(_app(s, l));
      await _shot(tester, 'menu_tablet_$look');
      await tester.runAsync(() => l.selectAccount(debt));
      await _shot(tester, 'menu_tablet_${look}_debt');
    }, skip: _out.isEmpty);
  }

  // Phase 19: Invoices.
  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('invoices $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, invoices: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'invoices_${tag}_home');
        if (phone) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
          await _shot(tester, 'invoices_${tag}_list');
          await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.textContaining('INV-1003').first);
        await tester.pumpAndSettle();
        await _shot(tester, 'invoices_${tag}_invoice');
        if (phone) {
          await _pageBack(tester);
          await tester.pumpAndSettle();
        }

        final invoiceList = find.ancestor(of: find.text(invoicesWords.homeSearch), matching: find.byType(Scrollable)).first;
        await tester.scrollUntilVisible(find.textContaining('INV-1001'), 200, scrollable: invoiceList);
        await tester.tap(find.textContaining('INV-1001').first);
        await tester.pumpAndSettle();
        await _shot(tester, 'invoices_${tag}_overdue');
        if (phone) {
          await _pageBack(tester);
          await tester.pumpAndSettle();
        }

        await tester.tap(find.widgetWithText(DebtButton, invoicesWords.newInvoice).last);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, 'Sana Textiles');
        await tester.pumpAndSettle();
        await tester.enterText(find.widgetWithText(TextField, invoicesWords.formLine(1)), 'Logo');
        await tester.pumpAndSettle();
        await _shot(tester, 'invoices_${tag}_form_item');
        await tester.tap(find.text('Logo design').last);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.widgetWithText(TextField, invoicesWords.discount),
          300,
          scrollable: find.descendant(of: find.byType(InvoiceFormPage), matching: find.byType(Scrollable)).first,
        );
        await tester.enterText(find.widgetWithText(TextField, invoicesWords.discount), '5');
        await tester.tap(find.text('%').first);
        await tester.pumpAndSettle();
        await _shot(tester, 'invoices_${tag}_form');
        Navigator.of(tester.element(find.byType(InvoiceFormPage))).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(DebtButton, invoicesWords.receivePayment).last);
        await tester.pumpAndSettle();
        await tester.enterText(find.widgetWithText(TextField, invoicesWords.receiveAmount), '20000');
        await tester.pumpAndSettle();
        await _shot(tester, 'invoices_${tag}_receive');
        await tester.tap(find.widgetWithText(DebtButton, invoicesWords.receivePayment).last);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await tester.pumpAndSettle();
        await _shot(tester, 'invoices_${tag}_receipt');
        await tester.tapAt(Offset(entry.value.width - 200, 60));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(texts.more));
        await tester.pumpAndSettle();
        await _shot(tester, 'invoices_${tag}_menu');
        await tester.tap(find.text(invoicesWords.customers));
        await tester.pumpAndSettle();
        await _shot(tester, 'invoices_${tag}_customers');
        await tester.tap(find.text('Sara Ahmed').first);
        await tester.pumpAndSettle();
        await _shot(tester, 'invoices_${tag}_customer');
        await _pageBack(tester);
        await tester.pumpAndSettle();
        await _pageBack(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(texts.more));
        await tester.pumpAndSettle();
        await tester.tap(find.text(invoicesWords.businessDetails));
        await tester.pumpAndSettle();
        await _shot(tester, 'invoices_${tag}_details');
        if (phone) {
          await _pageBack(tester);
        } else {
          Navigator.of(tester.element(find.text(invoicesWords.businessDetails).last)).pop();
        }
        await tester.pumpAndSettle();

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('Shop invoices', type: AccountType.invoices));
        });
        await _shot(tester, 'invoices_${tag}_empty');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  // A long price on a small phone, with a currency of three letters.
  for (final (width, dark) in [(360.0, false), (360.0, true), (430.0, false), (700.0, false)]) {
    final tag = '${width.toInt()}_${dark ? 'dark' : 'light'}';
    testWidgets('invoice line $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = Size(width, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, invoices: true)))!;
      await tester.runAsync(() => s.setCurrency('PKR'));
      await tester.pumpWidget(_app(s, l));
      await _shot(tester, 'invoice_line_${tag}_home');
      await tester.tap(find.widgetWithText(DebtButton, invoicesWords.newInvoice).last);
      await tester.pumpAndSettle();
      final page = find.descendant(of: find.byType(InvoiceFormPage), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.widgetWithText(TextField, invoicesWords.unitPrice), 200, scrollable: page);
      await tester.enterText(find.widgetWithText(TextField, invoicesWords.formLine(1)), 'Marble floor');
      await tester.enterText(find.widgetWithText(TextField, invoicesWords.unitPrice), '1250000.00');
      await tester.pumpAndSettle();
      await _shot(tester, 'invoice_line_$tag');
      final price = find.descendant(of: find.widgetWithText(TextField, invoicesWords.unitPrice), matching: find.byType(EditableText));
      final typed = tester.state<EditableTextState>(price).renderEditable;
      expect(typed.maxScrollExtent, 0, reason: 'the unit price is cut');
    }, skip: _out.isEmpty);
  }

  // Phase 20: Grocery and Ration.
  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('grocery $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, grocery: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'grocery_${tag}_home');
        if (phone) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
          await _shot(tester, 'grocery_${tag}_list');
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -1400));
          await _shot(tester, 'grocery_${tag}_bought');
          await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
          await tester.pumpAndSettle();
        }

        await tester.tap(find.text('Flour').first);
        await tester.pumpAndSettle();
        await _shot(tester, 'grocery_${tag}_line');
        Navigator.of(tester.element(find.text(groceryWords.lineNotMonth))).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(DebtButton, groceryWords.buy).last);
        await tester.pumpAndSettle();
        await _shot(tester, 'grocery_${tag}_shopping');
        await tester.tap(find.descendant(of: find.byType(ShoppingPage), matching: find.text('Sugar')).first);
        await tester.pumpAndSettle();
        await _shot(tester, 'grocery_${tag}_shopping_buy');
        await tester.tap(find.widgetWithText(DebtButton, groceryWords.buyDone).last);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await tester.pumpAndSettle();
        await _shot(tester, 'grocery_${tag}_shopping_after');
        await tester.scrollUntilVisible(
          find.text(groceryWords.shopOffList),
          300,
          scrollable: find.descendant(of: find.byType(ShoppingPage), matching: find.byType(Scrollable)).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(groceryWords.shopOffList));
        await tester.pumpAndSettle();
        await tester.enterText(find.descendant(of: find.byType(BuyFormPage), matching: find.byType(TextField)).first, 'Matches');
        await tester.pumpAndSettle();
        await _shot(tester, 'grocery_${tag}_extra');
        Navigator.of(tester.element(find.byType(BuyFormPage))).pop();
        await tester.pumpAndSettle();
        Navigator.of(tester.element(find.byType(ShoppingPage))).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(DebtButton, groceryWords.itemAdd).last);
        await tester.pumpAndSettle();
        await _shot(tester, 'grocery_${tag}_add');
        Navigator.of(tester.element(find.byType(AddToMonthPage))).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(texts.more));
        await tester.pumpAndSettle();
        await _shot(tester, 'grocery_${tag}_menu');
        await tester.tap(find.text(groceryWords.householdItems));
        await tester.pumpAndSettle();
        await _shot(tester, 'grocery_${tag}_items');
        await tester.tap(find.text('Cooking oil').first);
        await tester.pumpAndSettle();
        await _shot(tester, 'grocery_${tag}_item');
        await _pageBack(tester);
        await tester.pumpAndSettle();
        await _pageBack(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.chevron_left_rounded).first);
        await tester.pumpAndSettle();
        await _shot(tester, 'grocery_${tag}_earlier');

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('Ration at the flat', type: AccountType.grocery));
        });
        await _shot(tester, 'grocery_${tag}_empty');
        await tester.tap(find.text(groceryWords.homeSetUp));
        await tester.pumpAndSettle();
        await _shot(tester, 'grocery_${tag}_setup');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  // Phase 21: Bookings and Rentals.
  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('bookings $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, bookings: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'bookings_${tag}_home');
        if (phone) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
          await _shot(tester, 'bookings_${tag}_list');
          await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip(bookingsWords.calendar));
          await tester.pumpAndSettle();
          await _shot(tester, 'bookings_${tag}_calendar');
          await _pageBack(tester);
          await tester.pumpAndSettle();
        }

        final now = DateTime.now();
        // On a desktop a booking is opened from its day in the calendar.
        Future<void> open(String name, DateTime day, String shot) async {
          if (phone) {
            await tester.scrollUntilVisible(find.text(name), 200, scrollable: find.byType(Scrollable).first);
            // Clear of the buttons along the bottom.
            await tester.runAsync(() => Scrollable.ensureVisible(tester.element(find.text(name).first), alignment: 0.3));
            await tester.pumpAndSettle();
            await tester.tap(find.text(name).first);
          } else {
            await tester.tap(find.descendant(of: find.byType(BookingCalendar), matching: find.text('${day.day}')).first);
          }
          await tester.pumpAndSettle();
          await _shot(tester, 'bookings_${tag}_$shot');
          if (phone) {
            await _pageBack(tester);
            await tester.pumpAndSettle();
          }
        }

        await open('Ali Raza', DateTime(now.year, now.month, now.day + 1), 'booking');
        await open('Sara Ahmed', DateTime(now.year, now.month, now.day - 1), 'late');
        final clash = _saying(bookingsWords.homeClash(50, 'Chairs', 'Nadia Hussain', _v));
        if (phone) await tester.scrollUntilVisible(clash, -200, scrollable: find.byType(Scrollable).first);
        await tester.tap(clash.first);
        await tester.pumpAndSettle();
        await _shot(tester, 'bookings_${tag}_overbooked');
        if (phone) {
          await _pageBack(tester);
          await tester.pumpAndSettle();
        }

        await tester.tap(find.widgetWithText(DebtButton, bookingsWords.bookingNew).last);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, 'Zainab Bibi');
        await tester.pumpAndSettle();
        await _shot(tester, 'bookings_${tag}_form');
        Navigator.of(tester.element(find.byType(BookingFormPage))).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(DebtButton, bookingsWords.receive).last);
        await tester.pumpAndSettle();
        await _shot(tester, 'bookings_${tag}_receive');
        Navigator.of(tester.element(find.text(bookingsWords.receivePaidBy).last)).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(texts.more));
        await tester.pumpAndSettle();
        await _shot(tester, 'bookings_${tag}_menu');
        await tester.tap(find.text(bookingsWords.thingsYouHire));
        await tester.pumpAndSettle();
        await _shot(tester, 'bookings_${tag}_items');
        await _pageBack(tester);
        await tester.pumpAndSettle();

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('Car hire', type: AccountType.bookings));
        });
        await _shot(tester, 'bookings_${tag}_empty');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  // Phase 22: Clinic.
  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('clinic $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, clinic: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'clinic_${tag}_home');
        if (phone) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
          await _shot(tester, 'clinic_${tag}_tokens');
          await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
          await tester.pumpAndSettle();
        }

        Future<void> open(String name, String shot) async {
          if (phone) {
            await tester.scrollUntilVisible(find.textContaining(name), 200, scrollable: find.byType(Scrollable).first);
            await tester.runAsync(() => Scrollable.ensureVisible(tester.element(find.textContaining(name).first), alignment: 0.3));
            await tester.pumpAndSettle();
          }
          await tester.tap(find.textContaining(name).first);
          await tester.pumpAndSettle();
          await _shot(tester, 'clinic_${tag}_$shot');
          if (phone) {
            await _pageBack(tester);
            await tester.pumpAndSettle();
          }
        }

        await open('Sara Ahmed', 'visit');
        await open('Hamza Iqbal', 'follow_up');

        await tester.tap(find.widgetWithText(DebtButton, clinicWords.visitNew).last);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, 'Hamza');
        await tester.pumpAndSettle();
        await _shot(tester, 'clinic_${tag}_form_search');
        await tester.tap(find.text('Hamza Iqbal').last);
        await tester.pumpAndSettle();
        await _shot(tester, 'clinic_${tag}_form');
        Navigator.of(tester.element(find.byType(VisitFormPage))).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(DebtButton, clinicWords.receive).last);
        await tester.pumpAndSettle();
        await _shot(tester, 'clinic_${tag}_receive');
        Navigator.of(tester.element(find.text(clinicWords.receiveFrom).last)).pop();
        await tester.pumpAndSettle();

        Future<void> menu(String item, String shot, {bool sheet = false}) async {
          await tester.tap(find.byTooltip(texts.more));
          await tester.pumpAndSettle();
          if (shot == 'close_day') await _shot(tester, 'clinic_${tag}_menu');
          await tester.tap(find.text(item).last);
          await tester.pumpAndSettle();
          await _shot(tester, 'clinic_${tag}_$shot');
          if (sheet) {
            Navigator.of(tester.element(find.text(clinicWords.closeDrawer))).pop();
          } else {
            await _pageBack(tester);
          }
          await tester.pumpAndSettle();
        }

        await menu(clinicWords.close, 'close_day', sheet: true);
        await menu(clinicWords.doctorsAndShares, 'doctors');
        await menu(clinicWords.owing, 'dues');
        await menu(clinicWords.costs, 'costs');
        await menu(clinicWords.servicesAndFees, 'services');

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('Night clinic', type: AccountType.clinic));
        });
        await _shot(tester, 'clinic_${tag}_empty');
        await tester.tap(find.text(clinicWords.setUp));
        await tester.pumpAndSettle();
        await _shot(tester, 'clinic_${tag}_setup');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  // Phase 23.
  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('bus $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, bus: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'bus_${tag}_home');

        Finder seat(String n) => find.bySemanticsLabel(RegExp('^${RegExp.escape(busWords.seatAndPlace(n, _v).split(_v).first)}'));
        Future<void> tapSeat(String n) async {
          await tester.runAsync(() => Scrollable.ensureVisible(tester.element(seat(n).first), alignment: 0.5));
          await tester.pumpAndSettle();
          await tester.tap(seat(n).first);
          await tester.pumpAndSettle();
        }

        Future<void> back() async {
          // Pages open over one another on a wide screen, each with its own back button.
          await tester.tap(find.byType(BackButton).last);
          await tester.pumpAndSettle();
        }

        await tester.tap(find.text('11:45 PM').first);
        await tester.pumpAndSettle();
        await _shot(tester, 'bus_${tag}_trip');
        await tapSeat('20');
        await tapSeat('21');
        await tapSeat('8');
        await _shot(tester, 'bus_${tag}_chosen');
        if (phone) {
          await tester.tap(find.widgetWithText(DebtButton, busWords.ticketIssue).last);
          await tester.pumpAndSettle();
        }
        await tester.enterText(find.byType(TextField).first, 'Farah Naz');
        await tester.pumpAndSettle();
        await _shot(tester, 'bus_${tag}_form');
        await tester.drag(find.text(busWords.passenger).last, const Offset(0, -620));
        await _shot(tester, 'bus_${tag}_form_seats');
        await tester.tap(find.widgetWithText(DebtButton, busWords.ticketIssue).last);
        await _shot(tester, 'bus_${tag}_ticket');
        await back();
        await tapSeat('14');
        await _shot(tester, 'bus_${tag}_reserved_ticket');
        if (phone) await back();
        await tapSeat('7');
        await _shot(tester, 'bus_${tag}_ticket_pane');
        if (phone) await back();
        await tester.tap(find.byTooltip(busWords.tripMenu).last);
        await tester.pumpAndSettle();
        await _shot(tester, 'bus_${tag}_trip_menu');
        await tester.tap(find.text(busWords.costsAndClose).last);
        await _shot(tester, 'bus_${tag}_money');
        await tester.tap(find.text(busWords.tripClose).last);
        await _shot(tester, 'bus_${tag}_close');
        Navigator.of(tester.element(find.text(busWords.closeBook))).pop();
        await tester.pumpAndSettle();
        await back();
        await tester.tap(find.byTooltip(busWords.tripMenu).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text(busWords.passengerList).last);
        await _shot(tester, 'bus_${tag}_list');
        await back();
        await tester.tap(find.byTooltip(busWords.tripMenu).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text(busWords.tripChange).last);
        await _shot(tester, 'bus_${tag}_trip_form');
        await back();
        if (phone) await back();

        await tester.tap(find.byTooltip(busWords.calendar));
        await _shot(tester, 'bus_${tag}_calendar');
        Navigator.of(tester.element(find.byTooltip(busWords.monthBefore))).pop();
        await tester.pumpAndSettle();
        final top = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
        for (final (shot, step, times) in [('tomorrow_full', busWords.dayAfterTip, 1), ('after_half', busWords.dayAfterTip, 1), ('final', busWords.dayBefore, 4)]) {
          for (var i = 0; i < times; i++) {
            top.jumpTo(0);
            await tester.pumpAndSettle();
            await tester.tap(find.byTooltip(step).first);
            await _shot(tester, 'bus_${tag}_$shot');
          }
          if (shot == 'final') continue;
          for (final bus in ['Daewoo', 'Volvo 60', 'Gold Class', 'Hiace']) {
            await tester.runAsync(() => Scrollable.ensureVisible(tester.element(find.textContaining(bus).first), alignment: 0.4));
            await tester.pumpAndSettle();
            await tester.tap(find.textContaining(bus).first);
            await tester.pumpAndSettle();
            await _shot(tester, 'bus_${tag}_${shot}_${bus.split(' ').first.toLowerCase()}');
            if (bus == 'Daewoo' && shot == 'after_half') {
              await tapSeat('1');
              if (phone) await tester.drag(find.byType(TicketPane), const Offset(0, -500));
              await tester.pumpAndSettle();
              await tester.tap(find.text(busWords.ticketMove).last);
              await _shot(tester, 'bus_${tag}_move');
              await tester.tap(find.textContaining(busWords.fromTo('Peshawar', 'Swat')).last);
              await tester.pumpAndSettle();
              await _shot(tester, 'bus_${tag}_move_seats');
              await back();
              if (phone) await back();
            }
            if (phone) await back();
          }
        }
        if (phone) {
          await tester.runAsync(() => Scrollable.ensureVisible(tester.element(find.textContaining('Daewoo').first), alignment: 0.4));
          await tester.pumpAndSettle();
          await tester.tap(find.textContaining('Daewoo').first);
          await tester.pumpAndSettle();
          await _shot(tester, 'bus_${tag}_final_trip');
          await back();
        }

        Future<void> menu(String item, String shot, {String? then}) async {
          await tester.tap(find.byTooltip(texts.more));
          await tester.pumpAndSettle();
          await tester.tap(find.text(item).last);
          await _shot(tester, 'bus_${tag}_$shot');
          if (then != null) {
            await tester.tap(find.textContaining(then).last);
            await _shot(tester, 'bus_${tag}_${shot}_form');
            await back();
          }
          await back();
        }

        await menu(busWords.menuBuses, 'buses', then: 'Daewoo');
        await menu(busWords.routesAndFares, 'routes', then: 'Lahore');
        await menu(busWords.timetable, 'timetable', then: 'Swat');
        await menu(busWords.companyAndTicket, 'company');
        await menu(busWords.owing, 'owing');

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('Night buses', type: AccountType.bus));
        });
        await _shot(tester, 'bus_${tag}_empty');
        await tester.tap(find.text(busWords.setupTitle));
        await _shot(tester, 'bus_${tag}_setup');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }
  }

  // Phase 24.
  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      final phone = entry.key == 'phone';
      testWidgets('tailor $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, tailor: true)))!;
        await tester.pumpWidget(_app(s, l));
        await _shot(tester, 'tailor_${tag}_home');

        // What comes from the book needs real time before the page can settle.
        Future<void> settle() async {
          for (var i = 0; i < 4; i++) {
            await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
            await tester.pump(const Duration(milliseconds: 100));
          }
          await tester.pumpAndSettle();
        }

        Future<void> tap(Finder what) async {
          await tester.ensureVisible(what);
          await tester.pumpAndSettle();
          await tester.tap(what);
          await settle();
        }

        Future<void> back() async {
          await tester.tap(find.byType(BackButton).last);
          await settle();
        }

        Future<void> down(Finder from, double by) async {
          await tester.drag(from, Offset(0, -by));
          await settle();
        }

        await tap(find.text('Asad Khan').first);
        await _shot(tester, 'tailor_${tag}_order');
        await down(find.byType(OrderPane), 600);
        await _shot(tester, 'tailor_${tag}_order_below');
        await down(find.byType(OrderPane), -900);
        await tap(find.text(tailorWords.receipt).last);
        await _shot(tester, 'tailor_${tag}_receipt');
        await back();
        await tap(find.text(tailorWords.workSlip).last);
        await _shot(tester, 'tailor_${tag}_slip');
        await back();
        await down(find.byType(OrderPane), -900);
        await tap(find.widgetWithText(DebtButton, tailorWords.deliver).last);
        await _shot(tester, 'tailor_${tag}_deliver');
        await tester.tapAt(Offset(entry.value.width - 10, 70));
        await settle();
        await down(find.byType(OrderPane), -900);
        await tap(find.byWidgetPredicate((w) => w is Icon && w.semanticLabel == tailorWords.customerOpen).last);
        await _shot(tester, 'tailor_${tag}_customer');
        await down(find.byType(CustomerPane), 520);
        await _shot(tester, 'tailor_${tag}_customer_below');
        await down(find.byType(CustomerPane), -900);
        await tap(find.text(tailorWords.measureCard).last);
        await _shot(tester, 'tailor_${tag}_card');
        await back();
        if (phone) {
          await back();
          await back();
        }

        await tap(find.text(tailorWords.orderNew).last);
        await _shot(tester, 'tailor_${tag}_who');
        await tester.enterText(find.byType(TextField).last, 'Faisal');
        await _shot(tester, 'tailor_${tag}_who_new');
        await tap(find.text(tailorWords.customerAdd('Faisal')).last);
        await _shot(tester, 'tailor_${tag}_customer_form');
        await tap(find.text(tailorWords.customerSave).last);
        await tap(find.widgetWithText(ActionChip, tailorWords.startKameez).last);
        await tap(find.widgetWithText(ActionChip, tailorWords.startWaistcoat).last);
        await _shot(tester, 'tailor_${tag}_order_form');
        await tap(find.byTooltip(tailorWords.another).first);
        await tap(find.byWidgetPredicate((w) => w is Icon && w.semanticLabel == tailorWords.orderDetails).first);
        await _shot(tester, 'tailor_${tag}_order_form_open');
        await down(find.byType(OrderForm), 700);
        await _shot(tester, 'tailor_${tag}_order_form_days');
        await down(find.byType(OrderForm), 900);
        await _shot(tester, 'tailor_${tag}_order_form_money');
        await down(find.byType(OrderForm), -1900);
        await tap(find.text(tailorWords.measureNow).first);
        await _shot(tester, 'tailor_${tag}_measure_new');
        await back();
        await tap(find.text(tailorWords.orderSave).last);
        await _shot(tester, 'tailor_${tag}_saved');
        if (phone) await back();

        Future<void> top() async {
          for (var i = 0; i < 4; i++) {
            await tester.drag(find.byType(LazyList).first, const Offset(0, 900));
            await settle();
          }
        }

        await top();
        await tap(find.text(tailorWords.measureTake).first);
        await tap(find.text('Asad Khan').last);
        await _shot(tester, 'tailor_${tag}_which');
        await tap(find.text(tailorWords.startKameez).last);
        await _shot(tester, 'tailor_${tag}_measure');
        if (phone) {
          for (final k in ['4', '2']) {
            await tap(find.text(k).last);
          }
          await tap(find.text('½').last);
          await _shot(tester, 'tailor_${tag}_measure_typed');
          await tap(find.text(tailorWords.measureNext(tailorWords.partShoulder)));
          await _shot(tester, 'tailor_${tag}_measure_back');
          await tap(find.text(tailorWords.unitCmShort));
          await _shot(tester, 'tailor_${tag}_measure_cm');
          await tap(find.text(tailorWords.unitInchShort));
          await tap(find.text(tailorWords.measureNext(tailorWords.partChest)));
          for (final k in ['6', '1']) {
            await tap(find.text(k).last);
          }
          await tap(find.text(tailorWords.measureNext(tailorWords.partWaist)));
          await _shot(tester, 'tailor_${tag}_measure_far');
          await tap(find.text(tailorWords.measureKeep));
          final next = find.textContaining(RegExp([_piece(tailorWords.measureNext(_v)), tailorWords.measureNextStyle].map(RegExp.escape).join('|')));
          while (next.evaluate().isNotEmpty) {
            await tap(next);
          }
        } else {
          final fields = find.descendant(of: find.byType(MeasurePage), matching: find.byType(TextField));
          await tester.enterText(fields.at(0), '42½');
          await tester.testTextInput.receiveAction(TextInputAction.next);
          await settle();
          await tester.enterText(fields.at(1), '18.75');
          await tester.testTextInput.receiveAction(TextInputAction.next);
          await _shot(tester, 'tailor_${tag}_measure_typed');
          await tester.dragFrom(const Offset(400, 600), const Offset(0, -700));
          await settle();
        }
        await _shot(tester, 'tailor_${tag}_measure_finish');
        await tap(find.text(tailorWords.measureSave).last);
        await _shot(tester, 'tailor_${tag}_measured');
        if (phone) await back();

        await tap(find.text(tailorWords.receive).last);
        await tap(find.textContaining('Asad Khan').last);
        if (phone) {
          await tester.dragFrom(const Offset(200, 600), const Offset(0, -400));
          await settle();
        }
        await tester.enterText(find.byWidgetPredicate((w) => w is TextField && w.decoration?.labelText == tailorWords.amountReceived), '5000');
        await _shot(tester, 'tailor_${tag}_receive');
        await tap(find.widgetWithText(DebtButton, tailorWords.receive).last);
        await _shot(tester, 'tailor_${tag}_received');
        await tester.tapAt(Offset(entry.value.width - 10, 70));
        await settle();

        await top();
        await tester.enterText(find.byType(TextField).first, 'javed');
        await _shot(tester, 'tailor_${tag}_search');
        await tap(find.text('Javed Mian').first);
        await _shot(tester, 'tailor_${tag}_clash');
        if (phone) await back();
        await tester.enterText(find.byType(TextField).first, '');
        await settle();

        Future<void> menu(String item, String shot, {String? then}) async {
          await tester.tap(find.byTooltip(texts.more));
          await settle();
          await tester.tap(find.text(item).last);
          await _shot(tester, 'tailor_${tag}_$shot');
          if (then != null) {
            await tester.tap(find.text(then).last);
            await _shot(tester, 'tailor_${tag}_${shot}_form');
            await tester.fling(find.text(tailorWords.styles).last, const Offset(0, -900), 4000);
            await settle();
            await tap(find.text(tailorWords.fieldAdd).last);
            await _shot(tester, 'tailor_${tag}_${shot}_add');
            await tap(find.text(texts.cancel).last);
            await back();
          }
          await back();
        }

        await menu(tailorWords.customers, 'customers');
        await menu(tailorWords.garmentsTitle, 'garments', then: tailorWords.startKameez);
        await menu(tailorWords.shopDetails, 'details');

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('Star Tailors', type: AccountType.tailor));
        });
        await _shot(tester, 'tailor_${tag}_empty');
        await tester.tap(find.text(tailorWords.setupTitle));
        await _shot(tester, 'tailor_${tag}_setup');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);

      testWidgets('instalments $tag', (tester) async {
        await _loadFonts();
        debugDisableShadows = false;
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark, instalments: true)))!;
        await tester.pumpWidget(_app(s, l));
        Future<void> shot(String name) => _shot(tester, 'instalments_${tag}_$name');
        await shot('home');

        // What comes from the book needs real time before the page can settle.
        Future<void> settle() async {
          for (var i = 0; i < 4; i++) {
            await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
            await tester.pump(const Duration(milliseconds: 100));
          }
          await tester.pumpAndSettle();
        }

        Future<void> tap(Finder what) async {
          await tester.ensureVisible(what);
          await tester.pumpAndSettle();
          await tester.tap(what);
          await settle();
        }

        Future<void> back() async {
          await tester.tap(find.byWidgetPredicate((w) => w is BackButton || w is CloseButton).last);
          await settle();
        }

        final phone = entry.key == 'phone';
        final pane = find.byType(PlanPane);
        Future<void> down(double by) async {
          await tester.drag(pane, Offset(0, -by));
          await settle();
        }

        Finder field(String label) => find.byWidgetPredicate((w) => w is TextField && w.decoration?.labelText == label);

        // A long form builds its fields only as they come into view.
        Future<void> reach(Finder what) async {
          for (var i = 0; i < 20 && what.evaluate().isEmpty; i++) {
            await tester.drag(find.byType(ListView).last, const Offset(0, -220));
            await settle();
          }
          await tester.ensureVisible(what);
          await settle();
        }

        if (phone) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -620));
          await settle();
          await shot('home_below');
          await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
          await settle();
        }
        await tap(find.text('Ali Raza').first);
        await shot('plan');
        await down(560);
        await shot('plan_below');
        await down(2000);
        await shot('plan_end');
        await down(-4000);
        await tap(find.text(instalmentsWords.agreement));
        await shot('agreement');
        await back();
        await tap(find.text(instalmentsWords.statement));
        await shot('statement');
        await back();
        await tap(find.text(texts.reminderSend));
        await shot('remind');
        await tester.tapAt(Offset(entry.value.width - 10, 20));
        await settle();
        await tap(find.text(instalmentsWords.tellGuarantors));
        await shot('guarantor');
        await tap(find.text(texts.stop).last);

        for (final (item, name, label, text) in [
          (instalmentsWords.finishEarly, 'finish', instalmentsWords.finishDiscount, '1500'),
          (instalmentsWords.chargeTitle, 'charge', instalmentsWords.lateCharge, '500'),
          (instalmentsWords.moveDays, 'move', instalmentsWords.scheduleCount, '18'),
          (instalmentsWords.stopTitle, 'stop', instalmentsWords.stopBack, '20000'),
        ]) {
          await down(-4000);
          await tap(find.text(texts.change));
          if (name == 'finish') await shot('change');
          await tester.tap(find.text(item).last);
          await settle();
          await tester.enterText(field(label), text);
          await shot(name);
          await back();
        }

        await down(-4000);
        await tap(find.descendant(of: pane, matching: find.widgetWithText(DebtButton, instalmentsWords.receivePayment)));
        await tester.enterText(field(instalmentsWords.payAmountReceived), '25000');
        await shot('receive');
        await tap(find.widgetWithText(DebtButton, instalmentsWords.receivePayment).last);
        await shot('received');
        await tap(find.text(instalmentsWords.receiptOpen));
        await shot('receipt');
        await back();
        await tester.tapAt(Offset(entry.value.width - 10, 20));
        await settle();

        await down(-4000);
        await tap(find.descendant(of: pane, matching: find.text(texts.edit)));
        await shot('edit');
        await back();
        await down(-4000);
        await tap(find.descendant(of: pane, matching: find.text('Ali Raza')));
        await shot('person');
        if (phone) {
          await back();
          await back();
        }

        await tap(find.widgetWithText(DebtButton, instalmentsWords.newPlan).last);
        await shot('new');
        await tester.enterText(field(texts.name).first, 'Kamran Shah');
        await tap(find.text(instalmentsWords.formGuarantorAdd));
        await tester.enterText(field(texts.name).last, 'Hina Gul');
        await shot('new_people');
        await tester.enterText(field(texts.name).last, 'Zahid Khan');
        for (final (label, text) in [
          (instalmentsWords.instalmentPrice, '60000'),
          (instalmentsWords.formAdvance, '12000'),
          (instalmentsWords.formCashPrice, '50000'),
          (instalmentsWords.scheduleCount, '12'),
        ]) {
          await reach(field(label));
          await tester.enterText(field(label), text);
        }
        await settle();
        await shot('new_price');
        await reach(find.text(instalmentsWords.schedulePress));
        await shot('new_days');
        await tap(find.text('Rs 4,000').last);
        await tester.enterText(field(texts.amount), '6000');
        await shot('new_line');
        await tap(find.text(texts.change).last);
        await shot('new_wrong');
        await tap(find.text(instalmentsWords.scheduleFix));
        await tap(find.widgetWithText(DebtButton, instalmentsWords.savePlan));
        await shot('saved');

        await tester.runAsync(() async {
          await l.selectAccount(await l.createAccount('My instalments', type: AccountType.instalments));
        });
        await shot('empty');
        debugDisableShadows = true;
      }, skip: _out.isEmpty);
    }

    // Every measurement of the starting list, on each figure.
    testWidgets('tailor pictures ${dark ? 'dark' : 'light'}', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = const Size(1500, 1150);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
      for (final figure in TailorFigure.values) {
        await tester.pumpWidget(
          _app(
            s,
            l,
            home: Scaffold(
              body: Wrap(
                children: [
                  for (final MapEntry(:key, :value) in tailorPictures.entries)
                    SizedBox(
                      width: 166,
                      height: 380,
                      child: Column(
                        children: [
                          SizedBox(height: 280, child: FigurePicture(figure, key)),
                          FigureThumb(figure, key, side: 56),
                          Text(value.label, textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
        await _shot(tester, 'tailor_pictures_${figure.name}_${dark ? 'dark' : 'light'}');
      }
    }, skip: _out.isEmpty);
  }

  // Phases 17 and 18: every report of a type, through its address, and its PDF beside it.
  final typeReports = <String, (Future<(SettingsController, LedgerController)> Function(bool dark), List<String>)>{
    'debt': ((dark) => _seed(dark: dark, debts: true), ['debt-balances', 'debt-due-dates']),
    'savings': ((dark) => _seed(dark: dark, savings: true), ['savings-progress', 'savings-by-month']),
    'committee': ((dark) => _seed(dark: dark, committee: true), ['committee-rounds', 'committee-payments']),
    'bills': (
      (dark) => _seed(dark: dark, bills: true, todo: true),
      ['bills-this-month', 'bills-cost-per-year', 'bills-coming', 'bills-real'],
    ),
    'group': ((dark) => _seed(dark: dark, group: true), ['group-balances', 'group-spending']),
    'shop': ((dark) => _seed(dark: dark, shop: true), ['shop-sales', 'shop-stock', 'shop-dues']),
    'rent': ((dark) => _seed(dark: dark, rent: true), ['rent-collection', 'rent-arrears', 'rent-units']),
    'fees': ((dark) => _seed(dark: dark, fees: true), ['fees-collection', 'fees-unpaid', 'fees-by-group']),
    'staff': ((dark) => _seed(dark: dark, staff: true), ['staff-payroll', 'staff-advances']),
    'invoices': ((dark) => _seed(dark: dark, invoices: true), ['invoices-sales', 'invoices-outstanding', 'invoices-by-customer', 'invoices-tax']),
    'grocery': ((dark) => _seed(dark: dark, grocery: true), ['grocery-this-month', 'grocery-prices', 'grocery-by-month']),
    'bookings': ((dark) => _seed(dark: dark, bookings: true), ['bookings-by-month', 'bookings-use', 'bookings-dues', 'bookings-deposits']),
    'bus': (
      (dark) => _seed(dark: dark, bus: true),
      ['bus-day', 'bus-destinations', 'bus-by-month', 'bus-routes', 'bus-coming', 'bus-dues'],
    ),
    'tailor': ((dark) => _seed(dark: dark, tailor: true), ['tailor-orders', 'tailor-work', 'tailor-garments', 'tailor-dues']),
    'instalments': (
      (dark) => _seed(dark: dark, instalments: true),
      ['instalments-collection', 'instalments-late', 'instalments-coming', 'instalments-plans'],
    ),
    'clinic': ((dark) => _seed(dark: dark, clinic: true), ['clinic-daily', 'clinic-doctors', 'clinic-services', 'clinic-dues']),
  };
  for (final dark in [false, true]) {
    for (final entry in sizes.entries) {
      final tag = '${entry.key}_${dark ? 'dark' : 'light'}';
      for (final MapEntry(key: type, value: (seed, names)) in typeReports.entries) {
        testWidgets('reports $type $tag', (tester) async {
          await _loadFonts();
          tester.view.physicalSize = Size(entry.value.width, entry.key == 'phone' ? 1400 : 1100);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final (s, l) = (await tester.runAsync(() => seed(dark)))!;
          await tester.pumpWidget(_app(s, l));
          await tester.pump();
          void go(String path) => GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
          for (final name in names) {
            go('/report/$name');
            await _shot(tester, 'reports_${name}_$tag');
            if (entry.key == 'desktop' && !dark) {
              final doc = tester.widget<ReportView>(find.byType(ReportView)).doc!;
              final bytes = (await tester.runAsync(() => PdfReport.doc(doc, const ReportProfile(name: 'Abbas Khan'))))!;
              await tester.runAsync(() => File('$_out/reports_$name.pdf').writeAsBytes(bytes));
            }
          }
          if (type == 'debt') {
            go('/report/savings-progress');
            await _shot(tester, 'reports_other_type_$tag');
            await tester.runAsync(() async {
              await l.repo.createAccount('Holiday fund', type: AccountType.savings);
              await l.changed();
            });
            await _shot(tester, 'reports_other_type_switch_$tag');
            await tester.tap(find.text('Holiday fund').last);
            await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
            await _shot(tester, 'reports_other_type_switched_$tag');
            go('/report/no-such-report');
            await _shot(tester, 'reports_unknown_$tag');
            go('/');
            await _shot(tester, 'reports_home_$tag');
            if (entry.key == 'phone') {
              await tester.tap(find.byTooltip(texts.menu));
            }
            await _shot(tester, 'reports_menu_$tag');
          }
        }, skip: _out.isEmpty);
      }
    }
  }

  // Two invitations over every main screen, on a low window: with its examples, then as a new account.
  for (final MapEntry(key: type, value: seed) in {
    'expense': (bool dark) => _seed(dark: dark),
    for (final e in typeReports.entries) e.key: e.value.$1,
  }.entries) {
    testWidgets('invited $type', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = const Size(1280, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => seed(false)))!;
      await tester.pumpWidget(_app(s, l, cloud: _SignedIn(l, s)));
      await _shot(tester, 'invited_$type');
      if (type == 'shop') {
        final tabs = tester.widget<ShopTabBar>(find.byType(ShopTabBar)).controller;
        for (final t in ShopTab.values.skip(1)) {
          tabs.index = t.index;
          await tester.pump();
          await _shot(tester, 'invited_shop_${t.name}');
        }
      }
      await tester.runAsync(() async {
        await l.selectAccount(await l.createAccount('New', type: AccountType.values.byName(type)));
      });
      await _shot(tester, 'invited_${type}_new');
    }, skip: _out.isEmpty);
  }

  // Phase 25.
  // Help shows the open account's own topics first.
  for (final (size, dark) in [('phone', false), ('desktop', true)]) {
    testWidgets('help $size', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = sizes[size]!;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, debts: true)))!;
      final name = 'help_${size}_${dark ? 'dark' : 'light'}';
      await tester.pumpWidget(_app(s, l, home: const HelpPage()));
      await _shot(tester, '${name}_debt');
      await tester.runAsync(() => l.selectAccount(l.accounts.firstWhere((a) => a.name == 'Flat Expenditures')));
      await _shot(tester, '${name}_cash_book');
    }, skip: _out.isEmpty);
  }

  // Crash reports and counts: the notice for people from before, the switch in Settings, and Send feedback.
  for (final (size, dark) in [('phone', false), ('phone', true), ('desktop', false), ('desktop', true)]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    testWidgets('usage $tag', (tester) async {
      await _loadFonts();
      debugDisableShadows = false;
      tester.view.physicalSize = sizes[size]!;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, told: false)))!;
      await tester.pumpWidget(_app(s, l, cloud: _Cloud(l, s)));
      await _shot(tester, 'usage_${tag}_notice');
      await tester.tap(find.text(texts.ok));
      await _shot(tester, 'usage_${tag}_after');
      expect(s.mayReport, isTrue);
      expect(find.text(texts.usageNoticeTitle), findsNothing);

      final context = tester.element(find.byType(Scaffold).first);
      GoRouter.of(context).go('/settings');
      await tester.pumpAndSettle();
      await tester.runAsync(() => s.setGuideEnd('expense', finished: true));
      final title = find.text(texts.usageSwitch);
      for (final state in ['on', 'off', 'deleted']) {
        if (state == 'off') await tester.runAsync(() => s.chooseUsage(false));
        if (state == 'deleted') await tester.runAsync(() => s.setInstallStatsOff(true));
        await tester.pumpAndSettle();
        await tester.ensureVisible(title);
        await tester.pumpAndSettle();
        await _shot(tester, 'usage_${tag}_settings_$state');
      }
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/help');
      await _shot(tester, 'usage_${tag}_help');
      await tester.ensureVisible(find.text(helpWords.feedback));
      await _shot(tester, 'usage_${tag}_feedback');
      debugDisableShadows = true;
    }, skip: _out.isEmpty);
  }

  // Backups and undo: the reminder, a deleted entry with its bar, Recently deleted, and the Backup page in each state.
  for (final (size, dark) in [('phone', false), ('phone', true), ('desktop', false), ('desktop', true)]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    testWidgets('backup $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = sizes[size]!;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> settle() async {
        for (var i = 0; i < 5; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      final folder = Directory.systemTemp.createTempSync('kept');
      // Its queue would wait on the scene's fake clock.
      final backups = Backups.instance = (await tester.runAsync(() async => Backups(FolderSaver(() async => folder))))!;
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, reminded: false)))!;
      await tester.pumpWidget(_app(s, l, cloud: _Cloud(l, s)));
      await _shot(tester, 'backup_${tag}_reminder');
      await tester.pump(const Duration(seconds: 11));
      await settle();
      expect(find.text(texts.backupSend), findsNothing);

      await tester.tap(find.text('Freelance payment'));
      await settle();
      await tester.tap(find.text(texts.delete).last);
      await settle();
      await tester.tap(find.text(texts.delete).last);
      await _shot(tester, 'backup_${tag}_undo');
      await tester.tap(find.text(texts.undo));
      await _shot(tester, 'backup_${tag}_undone');
      expect(find.text('Freelance payment'), findsOneWidget);

      await tester.runAsync(() async {
        final flat = l.current!;
        await l.transfer(from: flat, to: l.accounts.firstWhere((a) => a.name == 'Construction'), amount: 5000, at: DateTime.now());
        for (final note in ['Nashta', 'Milk', 'Electricity bill']) {
          await l.deleteEntry(Entry.fromRow((await l.repo.db.query('entries', where: 'note = ?', whereArgs: [note])).first));
        }
        await l.deleteEntry(Entry.fromRow((await l.repo.db.query('entries', where: 'transfer_id IS NOT NULL')).first));
        await l.repo.db.update('entry_changes', {'changed_by_name': 'Sara Ahmed'}, where: "action = 'deleted' AND old_data LIKE '%Milk%'");
      });
      await settle();
      await tester.tap(find.byTooltip(texts.more));
      await _shot(tester, 'backup_${tag}_more');
      await tester.tap(find.text(texts.recentlyDeleted));
      await _shot(tester, 'backup_${tag}_deleted');
      for (var left = 3; left >= 0; left--) {
        await tester.tap(find.text(texts.putBack).first);
        await _shot(tester, 'backup_${tag}_deleted_$left');
      }
      await tester.binding.handlePopRoute();
      await settle();

      tester.view.physicalSize = Size(sizes[size]!.width, 1750);
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/backup');
      await _shot(tester, 'backup_${tag}_page_new');
      await tester.runAsync(() async {
        final now = DateTime.now();
        for (var d = 8; d >= 0; d--) {
          await l.repo.addEntry(accountId: l.current!.id, type: EntryType.cashIn, amount: 1, note: '', occurredAt: now);
          await backups.daily(l.repo, s, now: now.subtract(Duration(days: d, minutes: 50 * d)));
        }
        await backups.beforeUpdate(l.repo.db);
        await backups.beforeRestore(l.repo);
        await s.setCopyOut(now.subtract(const Duration(days: 27)));
      });
      await _shot(tester, 'backup_${tag}_page');
      final cloud = _SignedIn(l, s);
      await tester.pumpWidget(_app(s, l, cloud: cloud));
      await settle();
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/backup');
      await _shot(tester, 'backup_${tag}_page_signed_in');
    }, skip: _out.isEmpty);
  }

  // A restore: the look with an account in each state, what the ticks say, the bar with Undo, a new phone, and a refusal.
  for (final (size, dark) in [('phone', false), ('phone', true), ('desktop', false), ('desktop', true)]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    testWidgets('restore $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = Size(sizes[size]!.width, 1300);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      // Every answer of the database needs a turn of the scene's clock.
      Future<void> until(Finder what) async {
        for (var i = 0; i < 6000 && what.evaluate().isEmpty; i++) {
          await tester.runAsync(() => Future<void>.delayed(Duration.zero));
          await tester.pump(const Duration(milliseconds: 1));
        }
        await tester.pump(const Duration(milliseconds: 400));
      }

      final folder = Directory.systemTemp.createTempSync('kept');
      final backups = Backups.instance = (await tester.runAsync(() async => Backups(FolderSaver(() async => folder))))!;
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, shop: true)))!;
      await tester.runAsync(() async {
        final db = l.repo.db;
        Account named(String name) => l.accounts.firstWhere((a) => a.name == name);
        final now = DateTime.now();
        final flat = named('Flat Expenditures');
        final office = await l.createAccount('Office kitty');
        await l.repo.addEntry(accountId: office.id, type: EntryType.cashIn, amount: 900, note: 'Tea', occurredAt: now);
        final trip = await l.createAccount('Trip to Swat');
        await l.repo.addEntry(accountId: trip.id, type: EntryType.cashOut, amount: 7400, note: 'Hotel', occurredAt: now);
        await l.transfer(from: flat, to: named('Construction'), amount: 5000, at: now);
        await db.update('accounts', {'role': 'editor', 'owner_id': 'sara'}, where: 'id = ?', whereArgs: [office.id]);
        for (final t in ['accounts', 'entries']) {
          await db.rawUpdate("UPDATE $t SET updated_at = '2026-12-03T06:00:00.000000Z'");
        }
        await backups.daily(l.repo, s, now: DateTime(2026, 12, 3, 18, 40));
        final salary = (await l.repo.entries(accountId: flat.id)).first;
        await l.repo.updateEntry(salary.copyWith(amount: 1));
        await l.deleteEntry(Entry.fromRow((await db.query('entries', where: 'transfer_id IS NOT NULL')).first));
        for (var i = 0; i < 37; i++) {
          await l.repo.addEntry(accountId: flat.id, type: EntryType.cashOut, amount: 120, note: 'Milk', occurredAt: now);
        }
        final bills = await l.createAccount('House bills', type: AccountType.bills);
        await db.insert('bill_payments', {
          'id': 'paid-1', 'account_id': bills.id, 'bill_id': 'bill-1', 'kind': 'paid', 'period': '2026-12-01', 'amount': 120.0, //
          'entry_id': (await l.repo.entries(accountId: flat.id)).lastWhere((e) => e.note == 'Milk' && e.amount == 120).id,
          'occurred_at': isoNow(), 'created_by': 'u', 'created_at': isoNow(), 'updated_at': isoNow(),
        });
        await l.deleteAccount(named('Home Expenses'));
        await db.delete('accounts', where: 'id = ?', whereArgs: [trip.id]);
        await l.reload();
      });
      await tester.pumpWidget(_app(s, l, cloud: _Cloud(l, s)));
      await settle();
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/backup');
      await settle();
      await tester.ensureVisible(find.text(texts.restore).last);
      await settle();
      await tester.tap(find.text(texts.restore).last);
      await until(_saying(texts.restoreIn(_v)));
      await _shot(tester, 'restore_${tag}_look');
      await tester.tap(find.text('Flat Expenditures').last);
      await tester.tap(find.text('Home Expenses').last);
      await _shot(tester, 'restore_${tag}_ticked');
      await tester.tap(find.text(texts.restoreAccounts(3)));
      await until(find.text(texts.undo));
      await _shot(tester, 'restore_${tag}_done', settle: false);
      await tester.tap(find.text(texts.undo));
      await until(find.textContaining(texts.restoreUndone));
      await _shot(tester, 'restore_${tag}_undone', settle: false);

      final data = (await tester.runAsync(l.repo.dump))!;
      const saved = {'name': 'Abbas Khan'};
      const maker = BackupMaker(userId: 'google-1', signedIn: true, settings: saved);
      final (s2, l2) = (await tester.runAsync(() => _seed(dark: dark, fresh: true)))!;
      await tester.runAsync(() async {
        await l2.repo.db.delete('accounts');
        await l2.reload();
      });
      tester.view.physicalSize = sizes[size]!;
      await tester.pumpWidget(_app(s2, l2, cloud: _Cloud(l2, s2)));
      await settle();
      final nav = Navigator.of(tester.element(find.byType(Scaffold).first), rootNavigator: true);
      unawaited(nav.push(MaterialPageRoute<void>(builder: (_) => RestorePage(Restore(l2, null, BackupFile(DateTime(2026, 12, 3, 18, 40), maker, data))))));
      await until(_saying(texts.restoreIn(_v)));
      await _shot(tester, 'restore_${tag}_new_phone');
    }, skip: _out.isEmpty);
  }

  // The how-to videos: the button on an empty account, the cards and the list in Help, and the page without internet.
  for (final (size, dark) in [('phone', false), ('phone', true), ('desktop', false), ('desktop', true)]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    testWidgets('videos $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = size == 'phone' ? const Size(360, 720) : const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
      await tester.runAsync(() async {
        final ids = {for (final code in videoCodes) code: 'aaaaaaaaaaa'};
        await s.setHowToVideos(ids, due: DateTime.now().add(const Duration(days: 1)));
        final a = await l.createAccount('Rented property', type: AccountType.rent);
        await l.selectAccount(a);
        await s.setGuideDue(a.id, false);
      });
      await tester.pumpWidget(_app(s, l));
      await _shot(tester, 'videos_${tag}_empty');
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/help');
      await _shot(tester, 'videos_${tag}_help');
      await tester.ensureVisible(find.text(helpWords.videoAll));
      await tester.pumpAndSettle();
      await tester.tap(find.text(helpWords.videoAll));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(texts.typeInstalments));
      await _shot(tester, 'videos_${tag}_all');
      await tester.runAsync(() => l.selectAccount(l.accounts.firstWhere((a) => a.name == 'Flat Expenditures')));
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/video/rent');
      await _shot(tester, 'videos_${tag}_offline');
    }, skip: _out.isEmpty);
  }

  // A sync takes the account away, or makes it view only, while something is typed in it. The next account is a shop on
  // the phone, which has no such form, and a cash book on the desktop.
  for (final (size, dark) in [('phone', false), ('phone', true), ('desktop', false), ('desktop', true)]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';

    testWidgets('taken away $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = sizes[size]!;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
      await tester.runAsync(() async {
        await l.createAccount('Corner shop', type: size == 'phone' ? AccountType.shop : AccountType.expense);
        await l.selectAccount(await l.createAccount('Family'));
      });
      await tester.pumpWidget(_app(s, l));
      await tester.pumpAndSettle();
      await tester.tap(find.text(texts.cashOut).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(size == 'phone' ? 0 : find.byType(TextField).evaluate().length - 2), '250');
      await tester.enterText(find.byType(TextField).last, 'Rice');
      await _shot(tester, 'taken_away_${tag}_typed');
      final before = await tester.runAsync(() async {
        final id = l.current!.id;
        await l.settings.setLastAccount(l.accounts.firstWhere((a) => a.name == 'Corner shop').id);
        await l.repo.db.delete('accounts', where: 'id = ?', whereArgs: [id]);
        await l.syncArrived();
        return l.repo.db.query('entries');
      });
      expect(l.current!.name, 'Corner shop');
      await _shot(tester, 'taken_away_${tag}_synced');
      await tester.tap(find.text(texts.saveAndExit));
      await _shot(tester, 'taken_away_${tag}_refused');
      expect(find.text(texts.accountGone(texts.nothingSaved)), findsWidgets);
      expect(find.text('250'), findsOneWidget);
      expect(await tester.runAsync(() => l.repo.db.query('entries')), before);
      await tester.tap(find.byTooltip(texts.back).last);
      await _shot(tester, 'taken_away_${tag}_closed');
    }, skip: _out.isEmpty);

    testWidgets('refused $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = sizes[size]!;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, rent: true)))!;
      await tester.pumpWidget(_app(s, l));
      await _shot(tester, 'refused_${tag}_home');
      await tester.tap(find.text('Collect rent').first);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        // Not told to the screen yet: told, this form greys its button out.
        await l.repo.db.update('accounts', {'role': 'viewer', 'is_shared': 1}, where: 'id = ?', whereArgs: [l.current!.id]);
      });
      await _shot(tester, 'refused_${tag}_form');
      final before = await tester.runAsync(() => l.repo.db.query('rent_payments'));
      Object? thrown;
      await runZonedGuarded(() => tester.tap(find.byType(FilledButton).last), (e, _) => thrown = e);
      await _shot(tester, 'refused_${tag}_said');
      expect(find.text(texts.accountViewOnlyNow(texts.nothingSaved)), findsOneWidget);
      expect(thrown, isA<ViewOnly>());
      expect(await tester.runAsync(() => l.repo.db.query('rent_payments')), before);
      await tester.tap(find.text(texts.ok));
      await _shot(tester, 'refused_${tag}_after');
    }, skip: _out.isEmpty);
  }

  // Hide amounts: the first screen of every type as dots.
  for (final MapEntry(key: type, value: seed) in {
    'expense': (bool dark) => _seed(dark: dark),
    for (final e in typeReports.entries) e.key: e.value.$1,
  }.entries) {
    for (final (size, area, dark) in [
      ('phone', const Size(412, 900), false),
      ('narrow', const Size(320, 640), true),
      ('desktop', const Size(1500, 920), true),
    ]) {
      final tag = '${size}_${dark ? 'dark' : 'light'}';
      testWidgets('hidden $type $tag', (tester) async {
        await _loadFonts();
        tester.view.physicalSize = area;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => seed(dark)))!;
        await tester.runAsync(() => s.setHideAmounts(true));
        await tester.pumpWidget(_app(s, l));
        Future<void> look(String name) async {
          await _shot(tester, 'hidden_${type}_$tag$name');
          expect([
            for (final e in find.byType(RichText).evaluate()) (e.widget as RichText).text.toPlainText(),
            for (final e in find.byType(Tooltip).evaluate()) (e.widget as Tooltip).message ?? '',
            for (final e in find.byType(Semantics).evaluate()) (e.widget as Semantics).properties.label ?? '',
          ].where((w) => RegExp(r'\$ ?-?\d|\d,\d').hasMatch(w)), isEmpty);
        }

        await look('');
        if (type == 'shop') {
          for (final tab in [ShopTab.products, ShopTab.sales, ShopTab.customers, ShopTab.overview]) {
            await tester.tap(find.text(tab.label).last);
            await look('_${tab.name}');
          }
        }
      }, skip: _out.isEmpty);
    }
  }

  // The top bar on narrow phones, signed out and in: the name of the account beside the buttons.
  for (final width in [320.0, 360.0, 412.0]) {
    for (final bell in [false, true]) {
      testWidgets('bar ${width.round()} ${bell ? 'in' : 'out'}', (tester) async {
        await _loadFonts();
        tester.view.physicalSize = Size(width, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed()))!;
        final cloud = bell ? (_SignedIn(l, s)..invitations = []) : _Cloud(l, s);
        await tester.pumpWidget(_app(s, l, cloud: cloud));
        await _shot(tester, 'bar_${width.round()}_${bell ? 'in' : 'out'}');
      }, skip: _out.isEmpty);
    }
  }

  // The lock: its screen, a wait, Forgot PIN, a new PIN and its group in Settings.
  for (final (size, area, dark) in [
    ('phone', const Size(412, 900), false),
    ('narrow', const Size(320, 568), true),
    ('side', const Size(740, 360), false),
    ('desktop', const Size(1500, 920), true),
  ]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    testWidgets('lock $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = area;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
      await tester.pumpWidget(_app(s, l, cloud: _SignedIn(l, s)..invitations = []));
      await tester.pumpAndSettle();
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/settings');
      await tester.pumpAndSettle();
      Future<void> group(String name) async {
        await tester.ensureVisible(find.text(texts.amountsHide));
        await tester.pumpAndSettle();
        await _shot(tester, 'lock_${tag}_$name');
      }

      await group('settings_no_way_back');
      await tester.runAsync(() => s.setCloudUser('f0000000-0000-4000-8000-000000000001'));
      await group('settings_off');
      final on = find.widgetWithText(SwitchListTile, texts.appLock);
      await tester.ensureVisible(on);
      await tester.pumpAndSettle();
      await tester.tap(on);
      await _shot(tester, 'lock_${tag}_choose');
      await tester.ensureVisible(find.text(texts.cancel));
      await tester.pumpAndSettle();
      await tester.tap(find.text(texts.cancel));
      await tester.pumpAndSettle();
      final lock = tester.element(find.byWidgetPredicate((w) => '${w.runtimeType}' == 'GuideHost')).read<AppLock>();
      await tester.runAsync(() => lock.setPin('4821'));
      await group('settings_on');
      lock.lockNow();
      await _shot(tester, 'lock_${tag}_pin');
      for (var i = 0; i < 5; i++) {
        for (var n = 0; n < 4; n++) {
          await tester.tap(find.text('1'));
        }
        await tester.pump();
        await tester.tap(find.byIcon(Icons.check_rounded));
        for (var n = 0; n < 5; n++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await tester.pump();
        }
      }
      await _shot(tester, 'lock_${tag}_wait', settle: false);
      lock.showForgot(true);
      await _shot(tester, 'lock_${tag}_forgot');
      lock.answer = GoogleAnswer.another;
      lock.notifyListeners();
      await _shot(tester, 'lock_${tag}_another');
      lock.newPin = true;
      lock.notifyListeners();
      await _shot(tester, 'lock_${tag}_new_pin');
      await tester.runAsync(() => lock.setPin('9753'));
      await _shot(tester, 'lock_${tag}_open');
    }, skip: _out.isEmpty);
  }

  // What each country writes: its rows in Settings, then the book, the form, a time picker and a report with all of them changed.
  for (final (size, area, dark) in [
    ('phone', const Size(412, 900), false),
    ('phone', const Size(412, 900), true),
    ('narrow', const Size(320, 640), true),
    ('desktop', const Size(1500, 920), false),
    ('desktop', const Size(1500, 920), true),
  ]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    testWidgets('country $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = area;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, fees: true)))!;
      final fees = l.current!;
      await tester.runAsync(() async {
        await s.setCountry('PK');
        await l.selectAccount(l.accounts.firstWhere((a) => a.name == 'Flat Expenditures'));
      });
      await tester.pumpWidget(_app(s, l));
      await tester.pumpAndSettle();
      void go(String path) => GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
      Future<void> pick(String now, String next) async {
        await tester.ensureVisible(find.text(now));
        await tester.pumpAndSettle();
        await tester.tap(find.text(now));
        await tester.pumpAndSettle();
        await tester.tap(find.text(next).last);
        await tester.pumpAndSettle();
      }

      go('/settings');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(texts.decimalsShow));
      await _shot(tester, 'country_${tag}_settings');
      await tester.ensureVisible(find.text('Pakistan (+92)'));
      await _shot(tester, 'country_${tag}_settings_end');
      await pick(texts.currencySymbolBefore, texts.currencySymbolAfter);
      await pick(Fmt.monthName(DateTime(2026, 1)), Fmt.monthName(DateTime(2026, 7)));
      await tester.ensureVisible(find.text(texts.clock24));
      await tester.pumpAndSettle();
      await tester.tap(find.text(texts.clock24));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pakistan (+92)'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Pakistan (+92)'), 'ivory');
      await _shot(tester, 'country_${tag}_phone_from');
      await tester.tap(find.text('Ivory Coast (+225)').last);
      await _shot(tester, 'country_${tag}_changed');
      expect((s.symbolAfter, s.clock24, s.yearStart, s.phoneCountry), (true, true, 7, 'CI'));

      // A new start: a form opened after a change in Settings trips Flutter's semantics (docs/checklists/findings.md).
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(s, l));
      await tester.pumpAndSettle();
      l.setPeriodKind(PeriodKind.yearly);
      await _shot(tester, 'country_${tag}_book');
      expect(find.textContaining(RegExp(r'\d [AP]M')), findsNothing);
      await tester.tap(find.text(texts.cashOut).last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byIcon(Icons.schedule_rounded));
      await _shot(tester, 'country_${tag}_form');
      await tester.tap(find.byIcon(Icons.schedule_rounded));
      await _shot(tester, 'country_${tag}_picker');
      expect(find.text('AM'), findsNothing);
      await tester.tap(find.text(_flutter(tester).cancelButtonLabel));
      await tester.pumpAndSettle();

      go('/');
      await tester.pumpAndSettle();
      await tester.runAsync(() => l.selectAccount(fees));
      go('/report/fees-collection');
      await _shot(tester, 'country_${tag}_report');
    }, skip: _out.isEmpty);
  }

  // Books in two currencies: where one is set, and every page that shows more than one book.
  for (final (size, area, dark) in [
    ('phone', const Size(412, 900), false),
    ('phone', const Size(412, 900), true),
    ('narrow', const Size(320, 640), true),
    ('desktop', const Size(1500, 920), false),
    ('desktop', const Size(1500, 920), true),
  ]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    testWidgets('currency $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = area;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, debts: true)))!;
      Account named(String name) => l.accounts.firstWhere((a) => a.name == name);
      final now = DateTime.now();
      await tester.runAsync(() async {
        await s.setCurrencyCode('PKR');
        await l.renameAccount(named('Home Expenses'), 'Dubai');
        for (final (type, amount, note) in [
          (EntryType.cashIn, 6500.0, 'Salary'),
          (EntryType.cashOut, 2200.0, 'Rent'),
          (EntryType.cashOut, 85.5, 'Taxi'),
        ]) {
          await l.repo.addEntry(accountId: named('Dubai').id, type: type, amount: amount, note: note, occurredAt: now);
        }
        await l.selectAccount(named('Flat Expenditures'));
      });
      await tester.pumpWidget(_app(s, l));
      await tester.pumpAndSettle();
      Future<void> shot(String name) => _shot(tester, 'currency_${tag}_$name');
      void go(String path) => GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
      Future<void> tap(Finder what) async {
        await tester.ensureVisible(what);
        await tester.pumpAndSettle();
        await tester.tap(what);
        await tester.pumpAndSettle();
      }

      go('/account-summary');
      await shot('one_summary');
      go('/accounts');
      await tester.pumpAndSettle();
      await tap(find.descendant(of: find.ancestor(of: find.text('Dubai'), matching: find.byType(Card)), matching: find.byType(PopupMenuButton<String>)));
      await shot('menu');
      await tester.tap(find.text(texts.currency));
      await shot('device');
      await tap(find.text(texts.currencyOwn));
      await tester.enterText(find.widgetWithText(TextField, texts.currency), 'dirham');
      await shot('search');
      await tap(find.textContaining('UAE dirham').last);
      await shot('own');
      await tap(find.text(texts.save));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await shot('accounts');
      expect(l.currencyOf(named('Dubai').id).code, 'AED');

      for (final page in ['account-summary', 'insights', 'transactions', 'reports', 'transfer', 'activity', 'settings']) {
        go('/$page');
        await shot(page);
      }
      go('/');
      await tester.runAsync(() => l.selectAccount(named('Dubai')));
      await shot('book');
      await tap(find.text('Dubai').first);
      await shot('switcher');
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      go('/transfer');
      await shot('transfer_alone');
      go('/insights');
      await shot('insights_dubai');
      if (size == 'phone' && !dark) {
        final entries = (await tester.runAsync(l.repo.entries))!;
        await tester.runAsync(() async {
          final sections = [
            for (final a in l.accounts)
              if (a.isCashBook) ReportSection(a.name, [for (final e in entries) if (e.accountId == a.id) e], currency: l.currencyOf(a.id)),
          ];
          final bytes = await PdfReport.build(title: 'Cash report', includeSummary: true, sections: sections, periodLabel: 'All time', profile: const ReportProfile(name: 'Abbas Khan'));
          await File('$_out/currency.pdf').writeAsBytes(bytes);
        });
      }
    }, skip: _out.isEmpty);
  }

  // Phase 45: How to pay me, for the owner and for who only reads it, and where its lines and code go.
  for (final (size, area, dark) in [
    ('phone', const Size(412, 900), false),
    ('phone', const Size(412, 900), true),
    ('narrow', const Size(320, 640), false),
    ('desktop', const Size(1500, 920), false),
    ('desktop', const Size(1500, 920), true),
  ]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    const pay = PayDetails(
      details: 'Meezan Bank, Ali Traders\nPK36 MEZN 0001 2345 6789 0123\nJazzCash 0300 1234567',
      code: '00020101021126420009pk.raast0122PK36MEZN00012345678901235204000053035865802PK5911ALI TRADERS6006LAHORE6304A1B2 ',
    );
    testWidgets('pay $tag', (tester) async {
      await _loadFonts();
      debugDisableShadows = false;
      tester.view.physicalSize = area;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, invoices: true)))!;
      await tester.pumpWidget(_app(s, l));
      Future<void> shot(String name) => _shot(tester, 'pay_${tag}_$name');
      await shot('home');
      Future<void> tap(Finder what) async {
        for (var i = 0; i < 20 && what.evaluate().isEmpty; i++) {
          await tester.dragFrom(Offset(area.width / 2, area.height / 2), const Offset(0, -150));
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(what.first);
        await tester.pumpAndSettle();
        await tester.tap(what.first);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pumpAndSettle();
      }

      Future<void> open() async {
        await tap(find.byTooltip(texts.more));
        await tap(find.text(texts.howToPayMe));
      }

      await tap(find.byTooltip(texts.more));
      await shot('menu');
      await tap(find.text(texts.howToPayMe));
      await shot('new');
      await tester.enterText(find.byType(TextField).last, [for (var i = 0; i < 7; i++) 'ادائیگی $i'].join('\n'));
      await shot('wrong');
      await tester.enterText(find.byType(TextField).last, pay.details);
      await tap(find.text(payWords.codePaste));
      await tester.enterText(find.byType(TextField).last, pay.code);
      await shot('paste');
      await tap(find.text(payWords.codeUse));
      await shot('code');
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -2000));
      await shot('code_below');
      await tap(find.text(texts.save));
      expect(l.payOf(l.current!.id), pay);

      await tap(find.textContaining('INV-1003'));
      await tap(find.text(texts.reminderSend));
      await shot('remind');
      Navigator.of(tester.element(find.text(texts.message).first)).pop();
      await tester.pumpAndSettle();
      if (size != 'desktop') {
        await _pageBack(tester);
        await tester.pumpAndSettle();
      }

      await tester.runAsync(() async {
        await l.repo.db.update('accounts', {'role': 'viewer', 'is_shared': 1}, where: 'id = ?', whereArgs: [l.current!.id]);
        await l.load();
      });
      await open();
      await shot('viewer');
      debugDisableShadows = true;
    }, skip: _out.isEmpty);
  }

  // Every report of a year, from July to June.
  for (final (type, name) in [
    ('rent', 'rent-collection'),
    ('fees', 'fees-collection'),
    ('invoices', 'invoices-sales'),
    ('invoices', 'invoices-tax'),
    ('grocery', 'grocery-by-month'),
    ('bookings', 'bookings-by-month'),
    ('tailor', 'tailor-orders'),
    ('instalments', 'instalments-collection'),
  ]) {
    testWidgets('country year $name', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => typeReports[type]!.$1(false)))!;
      await tester.runAsync(() => s.setYearStart(DateTime.july));
      await tester.pumpWidget(_app(s, l));
      await tester.pump();
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/report/$name');
      await _shot(tester, 'country_year_$name');
      expect(find.textContaining(RegExp(r'^Jul \d{4} to Jun \d{4}$')), findsWidgets);
      await tester.tap(find.byTooltip(texts.earlier));
      await _shot(tester, 'country_year_${name}_before');
    }, skip: _out.isEmpty);
  }

  // Transfer money is only where money moves: a cash book's More menu, its Options in Accounts, a shop's Sales.
  for (final (size, dark) in [('phone', false), ('desktop', true)]) {
    testWidgets('transfer $size', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = sizes[size]!;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
      await tester.pumpWidget(_app(s, l));
      await tester.pump();
      final name = 'transfer_${size}_${dark ? 'dark' : 'light'}';
      if (size == 'phone') {
        await tester.tap(find.byTooltip(texts.menu));
        await _shot(tester, '${name}_menu');
        await tester.tap(find.byTooltip(texts.menuClose));
        await tester.pumpAndSettle();
      } else {
        await _shot(tester, '${name}_menu');
      }
      await tester.tap(find.byTooltip(texts.more));
      await _shot(tester, '${name}_more');
      await tester.tap(find.text(texts.transferMoney));
      await _shot(tester, '${name}_page');
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/accounts');
      await _shot(tester, '${name}_accounts');
      await tester.tap(find.byTooltip(texts.options).at(1));
      await _shot(tester, '${name}_options');
      await tester.tap(find.text(texts.transferMoney));
      await _shot(tester, '${name}_from');
    }, skip: _out.isEmpty);
  }

  for (final type in AccountType.values.where((t) => t.ready)) {
    for (final (size, dark) in [('phone', false), ('phone', true), ('desktop', false), ('desktop', true)]) {
      testWidgets('guide ${type.name} $size ${dark ? 'dark' : 'light'}', (tester) async {
        await _loadFonts();
        tester.view.physicalSize = size == 'phone' ? const Size(360, 720) : const Size(1280, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
        await tester.runAsync(() async {
          for (final a in [...l.accounts]) {
            await l.repo.deleteAccount(a.id);
          }
          await l.syncArrived();
          final a = await l.createAccount(type.label, type: type);
          await l.selectAccount(a);
          await s.setGuideDue(a.id, true);
        });
        await tester.pumpWidget(_app(s, l));
        await _walk(
          tester,
          'guide_${type.name}_${size}_${dark ? 'dark' : 'light'}',
          typeGuide(type),
          keyboard: size == 'phone' ? 270 : 0,
        );
      }, skip: _out.isEmpty);
    }
  }

  // Phase 39: the category on the form, its list, and what follows it.
  for (final (size, at, dark) in [
    ('phone', sizes['phone']!, false),
    ('phone', sizes['phone']!, true),
    ('narrow', const Size(320, 640), false),
    ('desktop', sizes['desktop']!, false),
    ('desktop', sizes['desktop']!, true),
  ]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    testWidgets('categories $tag', (tester) async {
      await _loadFonts();
      debugDisableShadows = false;
      tester.view.physicalSize = at;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> settle() async {
        for (var i = 0; i < 5; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
      }

      Future<void> tap(Finder what) async {
        await tester.ensureVisible(what);
        await tester.tap(what);
        await settle();
      }

      final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
      await tester.pumpWidget(_app(s, l));
      await settle();
      Future<int> rows(String table) async => (await tester.runAsync(() => l.repo.db.query(table)))!.length;
      Future<void> pdf(String name) async {
        if (size != 'desktop' || dark) return;
        final bytes = (await tester.runAsync(
          () => PdfReport.build(
            title: 'All transactions',
            periodLabel: 'All time',
            profile: const ReportProfile(name: 'Abbas Khan'),
            sections: [ReportSection(l.current!.name, l.allEntries, categories: l.filed)],
          ),
        ))!;
        await tester.runAsync(() async => (await File('$_out/categories_$name.pdf').create(recursive: true)).writeAsBytes(bytes));
      }

      await pdf('none');
      final amount = find.byWidgetPredicate((w) => w is TextField && [texts.cashIn, texts.cashOut].contains(w.decoration?.labelText));
      final note = find.widgetWithText(TextField, texts.notes);
      final empty = find.text(texts.categoryOptional);
      await tap(find.text(texts.cashOut).last);
      await _shot(tester, 'categories_${tag}_form');
      await tester.enterText(amount, '250');
      await tester.enterText(note, 'Milk 2 litres');
      await settle();
      await tap(empty);
      await _shot(tester, 'categories_${tag}_sheet');
      expect(await rows('cash_categories'), 0);
      await tap(find.text(texts.categoryFood));
      await _shot(tester, 'categories_${tag}_chosen');
      expect(await rows('cash_categories'), 0, reason: 'nothing is written before the entry is saved');
      await tap(find.text(texts.saveAndContinue));
      expect((await rows('cash_categories'), l.filed.values.single.name), (12, texts.categoryFood));
      expect(empty, findsOneWidget);
      ScaffoldMessenger.of(tester.element(amount)).clearSnackBars();

      await tester.enterText(note, 'milk 2 litres');
      await settle();
      expect(find.textContaining(texts.categoryAsLastTime(texts.categoryFood), findRichText: true), findsOneWidget);
      await _shot(tester, 'categories_${tag}_as_last_time');
      await tester.enterText(note, 'milk 2');
      await settle();
      await tap(find.descendant(of: find.byType(NoteField), matching: find.byIcon(Icons.history_rounded)).first);
      expect(FocusManager.instance.primaryFocus!.context!.findAncestorWidgetOfExactType<CategoryRow>(), isNotNull);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      await settle();
      expect(find.text(texts.amountAboveZero), findsOneWidget, reason: 'the keys still work after a pick');
      await tester.enterText(note, 'milk 2 litres');
      await settle();
      await tap(find.byTooltip(texts.categoryClear));
      expect(empty, findsOneWidget);
      await tester.enterText(amount, '90');
      await tap(find.text(texts.saveAndContinue));
      expect((l.allEntries.last.amount, l.filed.length), (90.0, 1));
      ScaffoldMessenger.of(tester.element(amount)).clearSnackBars();

      await tap(empty);
      await tap(find.text(texts.categoryNew));
      final name = find.widgetWithText(TextField, texts.name);
      await tester.enterText(name, texts.categoryFood.toLowerCase());
      await tap(find.widgetWithText(FilledButton, texts.save));
      await _shot(tester, 'categories_${tag}_twice');
      await tester.enterText(name, 'Milk and bread from the corner');
      await tap(find.bySemanticsLabel(texts.categoryPicture('groceries')));
      await _shot(tester, 'categories_${tag}_new');
      await tap(find.widgetWithText(FilledButton, texts.save));
      await _shot(tester, 'categories_${tag}_made');
      await tester.enterText(amount, '340');
      await tester.enterText(note, 'Milk and bread');
      await settle();
      await tap(find.text(texts.saveAndExit));
      expect((l.categories.length, l.filed.length), (13, 2));

      for (final (note, name) in [('Rent', texts.categoryRent), ('Fare to office', texts.categoryTransport), ('Groceries', texts.categoryFood), ('Nashta', texts.categoryFood)]) {
        await tester.runAsync(() async {
          for (final e in l.allEntries.where((e) => e.note == note).toList()) {
            await l.setCategory(e, l.categories.singleWhere((c) => c.name == name));
          }
        });
      }
      await _shot(tester, 'categories_${tag}_home');
      await pdf('some');

      l.setSearch('Milk 2 litres');
      await settle();
      await tap(find.text('Milk 2 litres').first);
      await _shot(tester, 'categories_${tag}_details');
      expect(find.text(texts.category), findsOneWidget);
      await tap(find.text(texts.repeat));
      await tap(find.descendant(of: find.byType(CategoryRow), matching: find.text(texts.categoryFood)));
      await tap(find.text(texts.categoriesEdit));
      await _shot(tester, 'categories_${tag}_edit');
      await tap(find.byTooltip(texts.remove).first);
      await _shot(tester, 'categories_${tag}_remove');
      await tap(find.widgetWithText(FilledButton, texts.remove));
      await tap(find.widgetWithText(ListTile, texts.categoryTransport));
      await tester.enterText(name, 'Bus and rickshaw');
      await tap(find.widgetWithText(FilledButton, texts.save));
      expect(l.categories.map((c) => c.name), allOf(contains('Bus and rickshaw'), isNot(contains(texts.categoryFood))));
      await tap(find.text(texts.done));
      await tester.binding.handlePopRoute();
      await settle();
      expect(empty, findsOneWidget, reason: 'the chosen one was removed');
      await _shot(tester, 'categories_${tag}_removed');
      debugDisableShadows = true;
    }, skip: _out.isEmpty);

    testWidgets('categories insights $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = Size(at.width, 1900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
      await tester.runAsync(() async {
        for (final (note, name) in [('Rent', texts.categoryRent), ('Fare to office', texts.categoryTransport), ('Groceries', texts.categoryFood), ('Milk', texts.categoryFood)]) {
          for (final e in l.allEntries.where((e) => e.note == note).toList()) {
            await l.setCategory(e, l.categories.singleWhere((c) => c.name == name));
          }
        }
      });
      await tester.pumpWidget(_app(s, l, home: const InsightsPage()));
      await _shot(tester, 'categories_${tag}_insights');
      expect(find.textContaining(texts.insightsByCategory), findsOneWidget);
    }, skip: _out.isEmpty);
  }

  // Phase 39, part b: the monthly limit on Insights and at home, and Insights in plain words.
  for (final (size, at, dark, scale) in [
    ('phone', sizes['phone']!, false, 1.0),
    ('phone', sizes['phone']!, true, 1.0),
    ('narrow', const Size(320, 640), false, 1.0),
    ('narrow_big', const Size(320, 640), true, 1.5),
    ('desktop', sizes['desktop']!, false, 1.0),
    ('desktop', sizes['desktop']!, true, 1.0),
  ]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    testWidgets('limit $tag', (tester) async {
      await _loadFonts();
      debugDisableShadows = false;
      tester.view.physicalSize = at;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      Future<void> settle() async {
        for (var i = 0; i < 5; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
      }

      Future<void> tap(Finder what) async {
        await tester.ensureVisible(what);
        await tester.pumpAndSettle();
        await tester.tap(what);
        await settle();
      }

      final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
      final flat = l.current!;
      final now = DateTime.now();
      await tester.runAsync(() async {
        for (final e in l.allEntries.where((e) => e.note == 'Groceries').toList()) {
          await l.setCategory(e, l.categories.singleWhere((c) => c.name == texts.categoryFood));
        }
        for (var month = 3; month >= 0; month--) {
          final first = DateTime(now.year, now.month - month);
          await l.addEntry(type: EntryType.cashOut, amount: 2500, note: 'Internet', at: first);
          await l.addEntry(type: EntryType.cashOut, amount: 1200.0 + month, note: 'Water and rubbish collection of the building', at: first);
        }
        await l.transfer(from: flat, to: l.accounts.last, amount: 5000, at: now);
      });
      await tester.pumpWidget(_app(s, l));
      await settle();
      void go(String to) => GoRouter.of(tester.element(find.byType(Scaffold).first)).go(to);
      final line = find.textContaining(
        RegExp([texts.limitLeft(_v, _v), texts.limitOver(_v, _v)].map((t) => RegExp.escape(_piece(t))).join('|')),
      );
      Future<void> page(String name) async {
        tester.view.physicalSize = Size(at.width, size == 'desktop' ? 1900 : 3600 * scale);
        await _shot(tester, 'limit_${tag}_$name');
        tester.view.physicalSize = at;
        await settle();
      }

      expect(line, findsNothing);
      go('/insights');
      await settle();
      expect(line, findsNothing);
      await page('none');
      await tap(find.text(texts.limitSet));
      final amount = find.widgetWithText(TextField, texts.amount);
      await tap(find.widgetWithText(FilledButton, texts.save));
      expect(find.text(texts.amountAboveZero), findsOneWidget);
      final spent = Analytics.spent(l.allEntries, DateTime(now.year, now.month), DateTime(now.year, now.month + 1, 0));
      await tester.enterText(amount, '${(spent * 1.5).round()}');
      await _shot(tester, 'limit_${tag}_dialog');
      await tap(find.widgetWithText(FilledButton, texts.save));
      expect(l.monthlyLimit, (spent * 1.5).round());
      expect(line, findsOneWidget);
      await page('set');

      await tap(find.text(texts.accountsAll));
      expect(line, findsNothing);
      await page('all');
      go('/');
      await settle();
      expect(line, findsOneWidget);
      await _shot(tester, 'limit_${tag}_home');
      await tester.runAsync(() => s.setHideAmounts(true));
      await _shot(tester, 'limit_${tag}_hidden');
      expect(find.text(texts.limitLeft('••••', '••••')), findsOneWidget);
      await tester.runAsync(() => s.setHideAmounts(false));
      await settle();
      await tap(line);
      expect(find.byType(InsightsPage), findsOneWidget);

      await tap(find.text(texts.change));
      await tester.enterText(amount, '${(spent / 2).round()}.5');
      await tap(find.widgetWithText(FilledButton, texts.save));
      await page('over');
      go('/');
      await settle();
      expect(_saying(texts.limitOver(_v, _v)), findsOneWidget);
      await _shot(tester, 'limit_${tag}_home_over');

      go('/insights');
      await settle();
      await tap(find.text(texts.change));
      await tester.enterText(amount, '9' * 15);
      await tap(find.widgetWithText(FilledButton, texts.save));
      expect(find.text(texts.amountTooLarge), findsOneWidget);
      await tester.enterText(amount, '900');
      // The role changed while the dialog was open: it goes, and what says so stays.
      await tester.runAsync(() => l.repo.db.update('accounts', {'role': 'viewer'}, where: 'id = ?', whereArgs: [flat.id]));
      await tap(find.widgetWithText(FilledButton, texts.save));
      expect((find.text(texts.notSaved).evaluate().length, amount.evaluate().length), (1, 0));
      await _shot(tester, 'limit_${tag}_refused');
      await tap(find.text(texts.ok));
      expect(find.byType(InsightsPage), findsOneWidget);
      expect((line.evaluate().length, find.text(texts.change).evaluate().length), (1, 0));
      await tester.runAsync(() => l.repo.db.update('accounts', {'role': 'owner'}, where: 'id = ?', whereArgs: [flat.id]));
      await tester.runAsync(l.reload);
      await settle();
      await tap(find.text(texts.change));
      await _shot(tester, 'limit_${tag}_change');
      await tap(find.text(texts.remove));
      expect((l.monthlyLimit, line.evaluate().length), (0, 0));
      expect(find.text(texts.limitSet), findsOneWidget);

      // The grid of Add account does not fit text this large at 320 yet (Phase 47).
      if (scale == 1) {
        await tap(find.text(texts.accountAddOne));
        await _shot(tester, 'limit_${tag}_add_account');
        await tester.binding.handlePopRoute();
        await settle();
      }
      await tester.runAsync(() => l.createAccount('My bills', type: AccountType.bills));
      await settle();
      await _shot(tester, 'limit_${tag}_bills');
      await tap(find.text(texts.openThe('My bills')));
      expect(l.current!.name, 'My bills');
      debugDisableShadows = true;
    }, skip: _out.isEmpty);
  }

  // Phase 44: Today with and without anything due, its rows, hidden amounts, and the reminder times and notes in Settings.
  for (final (size, at, dark) in [
    ('phone', sizes['phone']!, false),
    ('phone', sizes['phone']!, true),
    ('narrow', const Size(320, 640), true),
    ('tablet', const Size(1100, 900), false),
    ('desktop', sizes['desktop']!, false),
    ('desktop', sizes['desktop']!, true),
  ]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    testWidgets('today $tag', (tester) async {
      await _loadFonts();
      debugDisableShadows = false;
      tester.view.physicalSize = at;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(
        () => _seed(
          dark: dark,
          debts: true,
          bills: true,
          todo: true,
          rent: true,
          fees: true,
          staff: true,
          invoices: true,
          bookings: true,
          tailor: true,
          instalments: true,
          committee: true,
          savings: true,
          bus: true,
          clinic: true,
          shop: true,
        ),
      ))!;
      await tester.runAsync(() async {
        await l.setCurrency(l.accounts.firstWhere((a) => a.type == AccountType.invoices), Currency.byCode('USD'));
        if (size == 'desktop') await l.setCurrency(l.accounts.firstWhere((a) => a.name == 'Construction'), Currency.byCode('AED'));
      });
      await tester.pumpWidget(_app(s, l));
      // The books are read on a real clock.
      Future<void> read() async {
        for (var i = 0; i < 8; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await read();
      Future<void> go(String path) async {
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
        await read();
      }

      await go(Routes.today);
      await _shot(tester, 'today_$tag');
      await tester.runAsync(() => s.setHideAmounts(true));
      await _shot(tester, 'today_${tag}_hidden');
      await tester.runAsync(() => s.setHideAmounts(false));
      final list = find.descendant(of: find.byType(LazyList), matching: find.byType(Scrollable)).first;
      for (var i = 1; i < 4; i++) {
        await tester.drag(list, Offset(0, -at.height * 0.7));
        await _shot(tester, 'today_${tag}_$i');
      }
      // One thing of each type that opens it, by words of its row.
      for (final (type, words) in size == 'narrow' ? const <(AccountType, Pattern)>[] : [
        (AccountType.debt, 'Money lent, '),
        (AccountType.rent, ' rent, '),
        (AccountType.invoices, 'invoice INV'),
        (AccountType.bills, 'Home bills, '),
        (AccountType.bookings, 'Raza Tent Service, '),
        (AccountType.tailor, ': order '),
        (AccountType.instalments, RegExp(r': Rs.* to ')),
      ]) {
        await go(Routes.today);
        final wanted = find.descendant(of: find.byType(LazyList), matching: find.textContaining(words)).hitTestable();
        for (var i = 0; i < 60 && wanted.evaluate().isEmpty; i++) {
          await tester.drag(list, const Offset(0, -250));
          await tester.pumpAndSettle();
        }
        await tester.tap(wanted.first);
        await _shot(tester, 'today_${tag}_open_${type.name}');
      }
      if (size == 'desktop') {
        await tester.runAsync(() => l.selectAccount(l.accounts.firstWhere((a) => a.type == AccountType.clinic)));
        await go(Routes.home);
        openServices(tester.element(find.descendant(of: find.byType(ClinicHome), matching: find.byType(Text)).first));
        await read();
        expect(find.byType(ServicesPage), findsOneWidget);
        await go(Routes.today);
        await tester.tap(find.text('Home Expenses').hitTestable());
        await read();
        expect(find.byType(ServicesPage, skipOffstage: false), findsNothing);
        await _shot(tester, 'today_${tag}_over');
      }
      await go(Routes.settings);
      await tester.ensureVisible(find.text(texts.reminders));
      await tester.pumpAndSettle();
      await tester.tap(find.text(texts.dayNote));
      await _shot(tester, 'today_${tag}_settings');
      await tester.tap(find.text(texts.reminderTimes));
      await _shot(tester, 'today_${tag}_times');
      debugDisableShadows = true;
    }, skip: _out.isEmpty);

    testWidgets('today empty $tag', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = at;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark)))!;
      await tester.pumpWidget(_app(s, l));
      await tester.pumpAndSettle();
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(Routes.today);
      await _shot(tester, 'today_${tag}_empty');
      await tester.tap(find.text(todayWords.afford));
      await _shot(tester, 'today_${tag}_afford');
      await tester.tap(find.text(todayWords.affordAdd));
      await _shot(tester, 'today_${tag}_afford_add');
    }, skip: _out.isEmpty);
  }

  // Phase 44, part b: what the search of the menu finds in every account, and the tick that writes a payment to a cash book too.
  for (final (size, at, dark) in [
    ('phone', sizes['phone']!, false),
    ('phone', sizes['phone']!, true),
    ('narrow', const Size(320, 640), false),
    ('desktop', sizes['desktop']!, false),
    ('desktop', sizes['desktop']!, true),
  ]) {
    final tag = '${size}_${dark ? 'dark' : 'light'}';
    final phone = size != 'desktop';

    testWidgets('find $tag', (tester) async {
      await _loadFonts();
      debugDisableShadows = false;
      tester.view.physicalSize = at;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(
        () => _seed(dark: dark, debts: true, rent: true, invoices: true, bookings: true, tailor: true, instalments: true, todo: true, fees: true, shop: true),
      ))!;
      await tester.pumpWidget(_app(s, l));
      await _shot(tester, 'find_${tag}_start');
      Future<void> search(String typed, String shot) async {
        showMenuSearch(tester.element(find.byType(Scaffold).first));
        await tester.pumpAndSettle();
        await tester.enterText(find.widgetWithText(TextField, texts.menuSearchHint), typed);
        await tester.pump(const Duration(milliseconds: 300));
        await _shot(tester, 'find_${tag}_$shot');
      }

      await search('ali', 'people');
      await tester.runAsync(() => s.setHideAmounts(true));
      await _shot(tester, 'find_${tag}_hidden');
      await tester.runAsync(() => s.setHideAmounts(false));
      await tester.pumpAndSettle();
      final row = find.byWidgetPredicate((w) => w is Text && (w.data ?? '').startsWith('Ali Raza'));
      await tester.tap(row.hitTestable().last);
      await _shot(tester, 'find_${tag}_person');
      await search('inv', 'invoices');
      await tester.tap(find.textContaining('INV-').hitTestable().first);
      await _shot(tester, 'find_${tag}_invoice');
      await search('fare', 'entries');
      await tester.tap(find.textContaining('Fare to office').hitTestable().first);
      await _shot(tester, 'find_${tag}_entry');
      await search('no such thing', 'none');
      await tester.tap(phone ? find.byTooltip(texts.close) : find.byType(ModalBarrier).last, warnIfMissed: false);
      await tester.pumpAndSettle();
      final sold = (await tester.runAsync(() => l.repo.entries(accountId: l.accounts.firstWhere((a) => a.type == AccountType.shop).id)))!.last;
      await search(sold.note, 'shop');
      await tester.tap(find.textContaining('Corner Store, ').hitTestable().first);
      await _shot(tester, 'find_${tag}_shop_entry');
      debugDisableShadows = true;
    }, skip: _out.isEmpty);

    testWidgets('tick $tag', (tester) async {
      await _loadFonts();
      debugDisableShadows = false;
      tester.view.physicalSize = at;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (s, l) = (await tester.runAsync(() => _seed(dark: dark, rent: true, fees: true, clinic: true, bookings: true)))!;
      await tester.pumpWidget(_app(s, l));
      Future<void> shot(String name) => _shot(tester, 'tick_${tag}_$name');
      Future<void> open(AccountType type) async {
        await tester.runAsync(() => l.selectAccount(l.accounts.firstWhere((a) => a.type == type)));
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
      }

      Future<void> tap(Finder f) async {
        // A form builds its fields as they scroll into view.
        for (var i = 0; i < 12 && f.evaluate().isEmpty; i++) {
          await tester.dragFrom(at.center(Offset.zero), const Offset(0, -150));
          await tester.pumpAndSettle();
        }
        await tester.runAsync(() => Scrollable.ensureVisible(tester.element(f.last), alignment: 0.5));
        await tester.pumpAndSettle();
        await tester.tap(f.last);
        await tester.pumpAndSettle();
      }

      await open(AccountType.rent);
      await tester.scrollUntilVisible(find.text('Shop 3'), 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Shop 3').first);
      await tester.pumpAndSettle();
      await tap(find.descendant(of: find.byType(TenancyCard), matching: find.widgetWithText(DebtButton, rentWords.collect)));
      await shot('rent_form');
      await tap(find.text(texts.cashBookAlsoIn));
      await shot('rent_form_on');
      await tester.tap(find.descendant(of: find.byType(CollectFormPage), matching: find.byType(DebtButton)));
      await shot('rent_receipt');
      await tester.tapAt(Offset(at.width - 30, 20));
      await tester.pumpAndSettle();
      final pane = find.descendant(of: find.byType(UnitPane), matching: find.byType(Scrollable)).first;
      final written = find.textContaining('Flat Expenditures').hitTestable();
      for (var i = 0; i < 12 && written.evaluate().isEmpty; i++) {
        await tester.drag(pane, const Offset(0, -200));
        await tester.pumpAndSettle();
      }
      await shot('rent_payments');
      // A form over the screen of its type, as its button opens it.
      Future<void> form(Type home, void Function(BuildContext) opened, String name, {String? typed, String? on}) async {
        final under = tester.element(find.descendant(of: find.byType(home, skipOffstage: false), matching: find.byType(Text, skipOffstage: false)).first);
        opened(under);
        await shot(name);
        if (typed != null) {
          await tester.enterText(find.widgetWithText(TextField, typed), '5000');
          await tester.pumpAndSettle();
        }
        if (on != null) await tap(find.text(on));
        await shot(name);
        Navigator.of(under, rootNavigator: true).popUntil((r) => r.settings is Page);
        await tester.pumpAndSettle();
      }

      await form(RentHome, (c) => unawaited(rent_forms.openCostForm(c, c.read<RentController>().book.units.first.unit)), 'rent_cost', on: texts.cashBookAlsoOut);
      await open(AccountType.fees);
      await form(FeesHome, (c) => unawaited(openFeeCollect(c)), 'fees_form', on: texts.cashBookAlsoIn);
      await open(AccountType.clinic);
      await form(ClinicHome, (c) => unawaited(clinic_money.openCostForm(c)), 'clinic_cost', on: texts.cashBookAlsoOut);
      await form(ClinicHome, (c) => unawaited(clinic_money.openPayDoctor(c, c.read<ClinicController>().book.doctors.first, owed: 5000)), 'clinic_doctor', on: texts.cashBookAlsoOut);
      await open(AccountType.bookings);
      BookingState booked(BuildContext c, bool Function(BookingState b) test) => c.read<BookingController>().book.live.firstWhere(test);
      await form(BookingsHome, (c) => unawaited(booking_money.openReceiveForm(c, bookingId: booked(c, (b) => !b.booking.returned && b.booking.deposit > 0).id)), 'booking_deposit', typed: bookingsWords.deposit, on: bookingsWords.depositAlsoIn);
      await form(BookingsHome, (c) => unawaited(openReturnForm(c, booked(c, (b) => b.depositHeld > 0).id)), 'booking_return', on: bookingsWords.depositAlsoOut);
      debugDisableShadows = true;
    }, skip: _out.isEmpty);
  }

  testWidgets('limit shop', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = sizes['phone']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (s, l) = (await tester.runAsync(() => _seed(shop: true)))!;
    await tester.runAsync(() => l.setMonthlyLimit(l.current!.id, 50000));
    await tester.pumpWidget(_app(s, l));
    await _shot(tester, 'limit_shop_sell');
    await tester.ensureVisible(find.text(shopWords.cashBook).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(shopWords.cashBook).last);
    await _shot(tester, 'limit_shop_cash_book');
    expect(_saying(texts.limitLeft(_v, _v)), findsOneWidget);
  }, skip: _out.isEmpty);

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
