import 'dart:convert';
import 'dart:io';

import 'package:cash_flow/core/utils/formatters.dart';
import 'package:cash_flow/data/db/app_database.dart';
import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/data/repositories/ledger_repository.dart';
import 'package:cash_flow/data/repositories/tailor_repository.dart';
import 'package:cash_flow/services/cloud_sync.dart';
import 'package:cash_flow/services/sheet_pdf.dart';
import 'package:cash_flow/state/ledger_controller.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:cash_flow/state/tailor_controller.dart';
import 'package:cash_flow/state/tailor_paper.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The cloud's REST API: without migration 0025 until [migrated].
class _FakeCloud {
  final Database db;
  bool migrated = false;
  final uploads = <String, List<Map<String, dynamic>>>{};
  final theirs = <String, List<Map<String, dynamic>>>{};

  _FakeCloud(HttpServer server, this.db) {
    server.listen(_answer);
  }

  Future<void> _answer(HttpRequest req) async {
    final body = await utf8.decoder.bind(req).join();
    final table = req.uri.pathSegments.last;
    final res = req.response..headers.contentType = ContentType.json;
    if (req.uri.pathSegments.contains('rpc') || req.uri.pathSegments.contains('functions')) {
      res.write('[]');
    } else if (table.startsWith('tailor') && !migrated) {
      res.statusCode = 404;
      res.write(jsonEncode({'code': 'PGRST205', 'message': "Could not find the table 'public.$table'"}));
    } else if (req.method == 'POST') {
      final sent = jsonDecode(body);
      (uploads[table] ??= []).addAll(sent is List ? sent.cast() : [sent as Map<String, dynamic>]);
      res.statusCode = 201;
    } else if (table == 'account_members') {
      res.write(jsonEncode([for (final m in await db.query('account_members')) {...m, 'updated_at': m['joined_at']}]));
    } else {
      res.write(jsonEncode(theirs.remove(table) ?? const []));
    }
    await res.close();
  }
}

class _Cloud extends CloudSync {
  _Cloud(super.ledger, super.settings);

  @override
  bool get available => true;
}

void main() {
  test('40.5 inches reads as 40½ and as 102.9 cm; a fraction can be typed as a tape is read', () {
    const inch = TailorUnit.inch, cm = TailorUnit.cm;
    expect((inch.text(40.5), inch.textWithUnit(0.75), inch.text(34), inch.text(12.125)), ('40½', '¾ in', '34', '12 1/8'));
    expect(cm.textWithUnit(cm.from(40.5, inch)), '102.9 cm');
    expect((inch.from(102.9, cm), inch.from(100, cm), cm.from(102.87, cm)), (40.5, 39.25, 102.87));
    expect([for (final s in ['40.5', '40,5', '40½', '40 1/2', '½', '1/4', ' 7 ', '15 /8', '11/ 16']) readMeasure(s)], [40.5, 40.5, 40.5, 40.5, 0.5, 0.25, 7, 1.875, 0.688]);
    expect([for (final s in ['', '0', 'abc', '4-2', '40 1/0', '1200', '-3']) readMeasure(s)], everyElement(isNull));
    expect((farFrom(40, 33), farFrom(39, 33), farFrom(26, 33)), (true, false, true), reason: 'more than a fifth away is asked about');
  });

  group('on the device', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = null;
    sqfliteFfiInit();

    final today = dayOf(DateTime.now());
    late Directory dir;
    late LedgerRepository repo;
    late LedgerController ledger;
    late TailorController c;
    late TailorGarment kameez, waistcoat;

    TailorMoney money({DateTime? at, Account? book, String note = ''}) => (at: at ?? DateTime.now(), method: PayMethod.cash, note: note, cashBook: book?.id);

    TailorItemDraft of(TailorGarment g, int quantity, double price, {String? id, String? setId, List<String> style = const []}) => (
      id: id,
      garmentId: g.id,
      quantity: quantity,
      price: price,
      setId: setId,
      style: style,
      note: '',
      clothFrom: ClothFrom.customer,
      clothAmount: '',
      colour: 'White',
      photo: null,
    );

    String field(TailorGarment g, String name) => g.fields.firstWhere((f) => f.name == name).id;

    Future<OrderState> order(String person, List<TailorItemDraft> items, {DateTime? taken, DateTime? delivery, double discount = 0, double advance = 0, DateTime? trial}) async {
      final o = await c.saveOrder(
        personId: person,
        takenOn: taken ?? today,
        trialOn: trial,
        deliveryOn: delivery ?? dayAfter(today, 7),
        discount: discount,
        items: items,
        advance: advance,
        money: money(),
      );
      return c.book.order(o.id)!;
    }

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('cash_flow_tailor');
      SharedPreferences.setMockInitialValues({});
      final settings = SettingsController(await SharedPreferences.getInstance());
      final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
      repo = LedgerRepository(db, Actor(settings.userId, 'Ali'));
      ledger = LedgerController(repo, settings);
      await ledger.load();
      await ledger.selectAccount(await ledger.createAccount('Royal Tailors', type: AccountType.tailor));
      c = TailorController(ledger);
      await c.load();
      await c.start(TailorSettings(accountId: ledger.current!.id, address: 'Main Bazaar'), {'kameez': 1800, 'waistcoat': 2500});
      Fmt.currency = 'Rs';
      kameez = c.book.made.first;
      waistcoat = c.book.made.last;
    });

    tearDown(() async {
      c.dispose();
      await repo.db.close();
      await dir.delete(recursive: true);
    });

    test('the starting list is the same on every device: every measurement has a picture, and what is not made here is hidden', () async {
      expect(c.book.made.map((g) => (g.code, g.price)), [('kameez', 1800.0), ('waistcoat', 2500.0)]);
      expect(c.book.garments, hasLength(8));
      expect(kameez.id, tailorPartId(c.accountId, 'garment:kameez'));
      expect([for (final g in tailorStart) for (final (_, _, picture) in g.fields) tailorPictures[picture]], everyElement(isNotNull));
      final rows = (await repo.db.query('tailor_fields')).length;
      await c.start(c.book.settings, {'kameez': 1900});
      expect(((await repo.db.query('tailor_fields')).length, c.book.made.single.price), (rows, 1900.0), reason: 'set up twice writes the same rows');
      expect((localWord('Chest', 'PK'), localWord('Chest', 'GB'), localWord('Hip', 'PK')), ('chhati', '', ''));
    });

    test('2 kameez at 1,800 and a waistcoat at 2,500 less 100 are 6,000; 2,000 in advance leaves 4,000, and the clothes go with it still owed', () async {
      final ali = await c.saveCustomer(name: 'Ali Raza', phone: '0300 1234567', card: '35202-1234567-1');
      final home = c.cashBooks.firstWhere((a) => a.name == 'Personal');
      var o = await order(ali, [of(kameez, 2, 1800), of(waistcoat, 1, 2500)], discount: 100, advance: 2000);
      expect((o.subtotal, o.total, o.paid, o.balance, o.pieces, o.stage), (6100.0, 6000.0, 2000.0, 4000.0, 3, TailorStage.taken));

      await c.setStage([o.items.first.id], TailorStage.ready);
      expect((c.book.order(o.id)!.stage, c.book.order(o.id)!.ready), (TailorStage.taken, false), reason: 'ready only when all of it is');
      await c.setStage([o.items.last.id], TailorStage.ready);
      expect((c.book.order(o.id)!.ready, tailorAskText(c.book.order(o.id)!, 'Royal Tailors')), (
        true,
        'Hello Ali, your clothes are ready at Royal Tailors (order 1). Rs 4,000 is still to pay. Thank you.',
      ));
      await c.deliver(o.id, [for (final i in o.items) i.id], money: money());
      o = c.book.order(o.id)!;
      expect((o.delivered, o.balance, c.book.owedOnDelivered, o.deliveredAt != null), (true, 4000.0, 4000.0, true));

      await expectLater(c.receive(orderId: o.id, personId: ali, amount: 4001, money: money()), throwsA(isA<TailorRefused>()));
      await expectLater(c.saveOrder(id: o.id, personId: ali, takenOn: today, deliveryOn: today, items: [of(kameez, 1, 1800, id: o.items.first.id)]), throwsA(isA<TailorRefused>()));
      final receipt = await c.receive(orderId: o.id, personId: ali, amount: 1500, money: money(book: home, note: 'Eid'));
      expect((c.book.order(o.id)!.balance, c.book.receivedThisMonth, c.book.toCollect), (2500.0, 3500.0, 2500.0));
      final line = (await repo.entries(accountId: home.id)).single;
      expect((line.amount, line.type, line.note), (1500.0, EntryType.cashIn, 'Order 1: Ali Raza, Eid'));
      await c.deleteReceipt(receipt);
      expect(((await repo.entries(accountId: home.id)).length, c.book.order(o.id)!.balance), (0, 4000.0));
    });

    test('owing 4,000 on an older order and 3,000 on a newer one, 5,000 pays the older and leaves 2,000 on the newer', () async {
      final ali = await c.saveCustomer(name: 'Ali Raza');
      final newer = await order(ali, [of(kameez, 1, 3000)]);
      final older = await order(ali, [of(kameez, 1, 4000)], taken: dayAfter(today, -20), delivery: dayAfter(today, -10));
      expect(c.book.customer(ali)!.owingSince, dayAfter(today, -20));
      await expectLater(c.receive(personId: ali, amount: 7000.01, money: money()), throwsA(isA<TailorRefused>()));
      final receipt = await c.receive(personId: ali, amount: 5000, money: money());
      expect((c.book.order(older.id)!.balance, c.book.order(newer.id)!.balance, c.book.customer(ali)!.owed), (0.0, 2000.0, 2000.0));
      final paper = tailorPayment(c.book.receipt(receipt)!, c.book, shop: c.shop);
      expect(paper.lines, [('Order 2', 4000.0), ('Order 1', 1000.0)]);
      expect((paper.outstanding, paper.about), (2000.0, 'Orders 2, 1'));
    });

    test('a new set leaves the old one as it was and shows what changed; an order keeps the measurements it was made with', () async {
      final ali = await c.saveCustomer(name: 'Ali Raza');
      final waist = field(kameez, 'Waist'), chest = field(kameez, 'Chest'), length = field(kameez, 'Length');
      Future<TailorSet> measure(Map<String, double> values, {TailorUnit unit = TailorUnit.inch, DateTime? on}) =>
          c.saveSet(personId: ali, garmentId: kameez.id, day: on ?? today, unit: unit, from: MeasuredFrom.body, values: values);

      final first = await measure({waist: 33, chest: 40.5}, on: dayAfter(today, -30));
      final o = await order(ali, [of(kameez, 1, 1800, setId: first.id)]);
      final second = await measure({waist: 34, chest: 40.5, length: 42});
      expect([for (final x in changesFrom(c.book.before(second), second, kameez)) changeText(x, second.unit)], ['Length 42, new', 'Waist 34, was 33']);
      expect(c.book.sets[first.id]!.values, {waist: 33.0, chest: 40.5});
      expect(c.book.customer(ali)!.latest(kameez.id)!.id, second.id);

      final slip = workSlips(c.book.order(o.id)!, c.book, country: 'PK').single;
      expect(slip.parts.whereType<SheetFigures>().single.cells, [(label: 'Chest', under: 'chhati', value: '40½'), (label: 'Waist', under: 'kamar', value: '33')]);

      final third = await measure({waist: 86.4, chest: 102.9, length: 106.7}, unit: TailorUnit.cm);
      expect(changesFrom(second, third, kameez), isEmpty, reason: 'the same body in the other unit has not changed');
      await expectLater(c.deleteSet(first.id), throwsA(isA<TailorRefused>()));
      await c.deleteSet(third.id);
      expect(c.book.customer(ali)!.latest(kameez.id)!.id, second.id);
      await expectLater(c.deleteCustomer(ali), throwsA(isA<TailorRefused>()));
    });

    test('the work slip has no price, phone or identity card number; the receipt has no measurements or card number', () async {
      final ali = await c.saveCustomer(name: 'Ali Raza', phone: '0300 1234567', email: 'ali@example.com', card: '35202-1234567-1');
      final set = await c.saveSet(
        personId: ali,
        garmentId: kameez.id,
        day: today,
        unit: TailorUnit.inch,
        from: MeasuredFrom.body,
        values: {field(kameez, 'Chest'): 40.75},
        note: 'Left shoulder lower',
      );
      final o = await order(ali, [of(kameez, 1, 1850, setId: set.id, style: ['Ban'])], discount: 50, trial: dayAfter(today, 4));
      final slip = [for (final s in workSlips(o, c.book, country: 'PK')) s.words].join('\n');
      expect(slip, allOf(contains('Order 1'), contains('40¾'), contains('Ban'), contains('Left shoulder lower'), contains(Fmt.day(o.order.deliveryOn))));
      for (final kept in ['1,8', 'Rs', '0300', '35202', 'example.com']) {
        expect(slip, isNot(contains(kept)));
      }
      final many = Sheet(kind: 'Work slip', number: '', parts: [SheetNote([for (var i = 0; i < 60; i++) 'Line $i'].join('\n'), strong: true)]);
      expect(await SheetPdf.build('Slip', [many], by: '', logo: File('assets/brand/app_icon.png').readAsBytesSync()), isNotEmpty, reason: 'a long note goes on to the next page');
      final receipt = orderReceipt(o, c.book, shop: c.shop).words + orderText(o, c.shop);
      expect(receipt, allOf(contains('Rs 1,800'), contains('0300 1234567'), contains('Customer number 1'), contains(Fmt.day(dayAfter(today, 4)))));
      for (final kept in ['40¾', 'Chest', 'Left shoulder', '35202']) {
        expect(receipt, isNot(contains(kept)));
      }
      expect(measurementCards(c.book.customer(ali)!, c.book, shop: c.shop, country: 'GB').single.words, allOf(contains('40¾'), contains('103.5 cm'), isNot(contains('35202'))));
    });

    test('past its delivery day it is late by its days and I am reminded; a trial is said the day before and on the day only', () async {
      final ali = await c.saveCustomer(name: 'Ali Raza');
      final late = await order(ali, [of(kameez, 2, 1800)], taken: dayAfter(today, -9), delivery: dayAfter(today, -3));
      final next = await order(ali, [of(kameez, 1, 1800)], delivery: dayAfter(today, 2), trial: today);
      expect((late.lateDays, lateText(late.lateDays), next.lateDays), (3, 'Late by 3 days', 0));
      expect([for (final f in OrderFilter.values) c.book.shown(f).length], [2, 1, 1, 1, 0, 0]);
      expect((c.book.promisedOn(dayAfter(today, 2)), c.book.promisedOn(dayAfter(today, 2), except: next.id)), (1, 0));

      final due = await tailorDue(repo);
      expect([for (final d in due) (d.key, d.due, d.nudge)], [
        ('tailor:delivery:${late.id}', dayAfter(today, -3), false),
        ('tailor:delivery:${next.id}', dayAfter(today, 2), false),
        ('tailor:trial1:${next.id}', dayAfter(today, -1), true),
        ('tailor:trial0:${next.id}', today, true),
      ]);
      expect((due[0].say(-3), due[1].say(1), due[3].say(0)), ('Late by 3 days: order 1, Ali Raza, 2 pieces', 'Deliver tomorrow: order 2, Ali Raza, 1 piece', 'Trial today: order 2, Ali Raza'));

      await c.deliver(late.id, [late.items.single.id], money: money());
      expect((c.book.order(late.id)!.lateDays, (await tailorDue(repo)).length), (0, 3));
      await c.cancelOrder(next.id);
      expect(((await tailorDue(repo)).length, c.book.orders.last.id), (0, next.id));
      final m = c.book.monthOrders(today);
      expect((m.orders, m.delivered, c.book.work.length), (dayAfter(today, -9).month == today.month ? 1 : 0, 2, 0));
      expect(c.book.garmentSales(dayAfter(today, -30), dayAfter(today, 1)).map((g) => (g.pieces, g.value)), [(2, 3600.0)]);
    });

    test('a customer needs only a name; a number given twice offline is marked on the later one, and one tap mends it', () async {
      final ali = await c.saveCustomer(name: 'Ali Raza');
      final sara = await c.saveCustomer(name: 'Sara', figure: TailorFigure.woman, number: 40);
      expect((c.book.customer(ali)!.number, c.book.nextCustomerNumber), ('1', 41));
      await expectLater(c.saveCustomer(name: 'Bilal', number: 40), throwsA(isA<TailorRefused>()));
      final bilal = await c.saveCustomer(name: 'Bilal');
      // As it arrives from another phone.
      await repo.db.update('tailor_customers', {'number': 40, 'created_at': toIso(dayAfter(today, 1))}, where: 'id = ?', whereArgs: [bilal]);
      await c.load();
      expect((c.book.customer(sara)!.clash, c.book.customer(bilal)!.clash), (false, true));
      expect(c.book.find('40').map((x) => x.name), ['Bilal', 'Sara']);
      await c.saveCustomer(personId: bilal, name: 'Bilal Khan', number: 40);
      await c.renumberCustomer(bilal);
      expect((c.book.customer(bilal)!.number, c.book.customer(bilal)!.clash, c.book.customer(bilal)!.name), ('41', false, 'Bilal Khan'));
    });

    test('what another device deleted or cancelled meanwhile loses no measurement and no money', () async {
      final ali = await c.saveCustomer(name: 'Ali Raza', phone: '0300 1234567');
      final chest = field(kameez, 'Chest'), armhole = field(kameez, 'Armhole');
      Future<TailorSet> measure(Map<String, double> values) =>
          c.saveSet(personId: ali, garmentId: kameez.id, day: today, unit: TailorUnit.inch, from: MeasuredFrom.body, values: values);
      final set = await measure({chest: 40, armhole: 18});
      final o = await order(ali, [of(kameez, 1, 1800, setId: set.id)], taken: dayAfter(today, -9), delivery: dayAfter(today, -3), advance: 500);
      expect(tailorAskText(o, 'Royal Tailors'), allOf(contains('Sorry for the delay'), isNot(contains('will be ready on'))));

      final gone = {'deleted_at': toIso(DateTime.now())};
      await repo.db.update('tailor_sets', gone, where: 'id = ?', whereArgs: [set.id]);
      await repo.db.update('tailor_values', gone, where: 'set_id = ?', whereArgs: [set.id]);
      await repo.db.update('tailor_orders', {'cancelled_at': toIso(DateTime.now())}, where: 'id = ?', whereArgs: [o.id]);
      await c.load();
      expect(c.book.customer(ali)!.sets, isEmpty);
      expect(c.book.sets[set.id]!.values, {chest: 40.0, armhole: 18.0});
      expect((c.book.order(o.id)!.balance, c.book.receivedThisMonth, c.book.receipts.single.amount), (0.0, 500.0, 500.0));

      final last = await measure({chest: 40, armhole: 18});
      await c.saveField(garmentId: kameez.id, id: armhole, name: 'Armhole', picture: 'armhole', hidden: true);
      expect(changesFrom(last, await measure({chest: 40}), c.book.garment(kameez.id)!), isEmpty, reason: 'switched off is not left empty');
      expect([for (final q in ['+92 300 1234567', '03001234567', '1234567', '0301 1234567']) c.book.find(q).length], [1, 1, 1, 0]);
    });

    test('a database from before Tailor upgrades with nothing changed, and old backups restore', () async {
      final home = (await repo.accounts()).firstWhere((a) => a.name == 'Personal');
      await repo.addEntry(accountId: home.id, type: EntryType.cashOut, amount: 120, note: 'Milk', occurredAt: today);
      final before = await repo.dump();
      // Back to version 18: without this phase's tables.
      for (final t in [...AppDatabase.tailorTables, ...AppDatabase.todoTables, ...AppDatabase.instalmentTables, 'account_currencies', ...AppDatabase.cashTables, 'pay_details', 'cash_book_links']) {
        before.remove(t);
        await repo.db.execute('DROP TABLE $t');
      }
      await repo.db.delete('sync_outbox');
      await repo.db.setVersion(18);
      await repo.db.close();

      final db = await AppDatabase.openWith(databaseFactoryFfi, '${dir.path}/cash_flow.db');
      repo = LedgerRepository(db, repo.actor);
      expect(await db.getVersion(), AppDatabase.version);
      expect((await repo.entries(accountId: home.id)).single.note, 'Milk');
      for (final t in [...AppDatabase.tailorTables, ...AppDatabase.todoTables, ...AppDatabase.instalmentTables, 'account_currencies', ...AppDatabase.cashTables, 'pay_details', 'cash_book_links']) {
        expect(await db.query(t), isEmpty);
      }
      expect(await db.query('sync_outbox'), isEmpty, reason: 'nothing new to upload for old data');

      await TailorRepository(repo).saveGarment(accountId: home.id, name: 'Blouse', price: 900, styles: const []);
      expect([for (final r in await db.query('sync_outbox')) r['tbl']], ['tailor_garments']);
      await repo.restore(before);
      expect(await db.query('tailor_garments'), isEmpty);
      expect((await repo.entries(accountId: home.id)).single.amount, 120);
    });

    test('sync: the tailor waits for migration 0025, then uploads; an order number given on another phone too is marked and mended', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final cloud = _FakeCloud(server, repo.db);
      await Supabase.initialize(
        url: 'http://127.0.0.1:${server.port}',
        publishableKey: 'test',
        authOptions: const FlutterAuthClientOptions(localStorage: EmptyLocalStorage(), detectSessionInUri: false),
      );
      const me = '00000000-0000-4000-8000-000000000010';
      await Supabase.instance.client.auth.recoverSession(
        jsonEncode({
          'access_token': 'test',
          'token_type': 'bearer',
          'user': {
            'id': me,
            'aud': 'authenticated',
            'app_metadata': <String, Object>{},
            'user_metadata': <String, Object>{},
            'created_at': '2026-12-01T00:00:00Z',
          },
        }),
      );

      final ali = await c.saveCustomer(name: 'Ali Raza');
      final set = await c.saveSet(
        personId: ali,
        garmentId: kameez.id,
        day: today,
        unit: TailorUnit.inch,
        from: MeasuredFrom.garment,
        values: {field(kameez, 'Chest'): 40.5},
      );
      final mine = await order(ali, [of(kameez, 1, 1800, setId: set.id)], advance: 500);
      final sync = _Cloud(ledger, ledger.settings);
      await sync.start();
      expect((sync.status, sync.error), (SyncState.synced, null));
      expect(cloud.uploads['tailor_orders'], isNull);
      expect(cloud.uploads['people']!.single['name'], 'Ali Raza');

      cloud.migrated = true;
      final stamp = DateTime.now().toUtc().toIso8601String();
      const theirs = '00000000-0000-4000-8000-0000000000aa';
      cloud.theirs['tailor_orders'] = [
        {
          'id': theirs,
          'account_id': c.accountId,
          'person_id': ali,
          'number': mine.order.number,
          'taken_on': dayCode(today),
          'trial_on': null,
          'delivery_on': dayCode(dayAfter(today, 1)),
          'urgent': 1,
          'discount': 0,
          'note': '',
          'cancelled_at': null,
          'created_by': '00000000-0000-4000-8000-000000000020',
          'created_at': toIso(mine.order.createdAt.subtract(const Duration(minutes: 5))),
          'updated_at': stamp,
          'deleted_at': null,
        },
      ];
      sync.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await sync.sync();
      expect((sync.status, sync.error), (SyncState.synced, null));
      expect({for (final t in AppDatabase.tailorTables) t: cloud.uploads[t]?.length}, {
        'tailor_settings': 1,
        'tailor_customers': 1,
        'tailor_garments': 8,
        'tailor_fields': 62,
        'tailor_sets': 1,
        'tailor_values': 1,
        'tailor_orders': 1,
        'tailor_items': 1,
        'tailor_payments': 1,
      });
      final up = cloud.uploads['tailor_payments']!.single;
      expect((up['amount'], up['created_by'], cloud.uploads['tailor_sets']!.single['created_by']), (500, me, me));
      expect(await repo.db.query('sync_outbox'), isEmpty);

      await c.load();
      expect((c.book.order(theirs)!.clash, c.book.order(mine.id)!.clash), (false, true), reason: 'theirs was made first');
      await c.renumberOrder(mine.id);
      expect((c.book.order(mine.id)!.number, c.book.order(mine.id)!.clash), ('2', false));
      sync.dispose();
    });
  });
}
