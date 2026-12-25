part of '../../test/screenshots_test.dart';

/// The last picture of each scene only, for a quick look.
const _tourDraft = bool.fromEnvironment('DRAFT');

typedef _Typed = (Finder field, String words);
typedef _Seed = Future<(SettingsController, LedgerController)> Function();
typedef _Tours = Map<AccountType, (_Seed, Future<void> Function(WidgetTester))>;

/// Writes down one how-to video: normal screens of an account in use, and the words for each.
/// `tool/videos/draw.py` makes the video from it.
class _Tour {
  final WidgetTester tester;
  final AccountType type;
  final String code, label;

  /// Under the name on the opening card, and what the voice says there.
  final String card, opening;

  final _scenes = <Map<String, Object?>>[];

  _Tour(this.tester, this.type, {required this.card, required this.opening}) : code = type.name, label = type.label;

  /// The one of the whole app, which starts in a cash book.
  _Tour.app(this.tester, {required this.card, required this.opening})
    : type = AccountType.expense,
      code = 'cashflow',
      label = 'Cash Flow';

  Future<void> settle([int times = 6]) async {
    for (var i = 0; i < times; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
  }

  void _problem(String what, Object e) =>
      // ignore: avoid_print
      print('PROBLEM $code ${_scenes.length + 1} $what: ${'$e'.split('\n').first}');

  Future<void> _picture(List<String> frames, {bool still = true}) async {
    final f = '${code}_${'${_scenes.length + 1}'.padLeft(2, '0')}_${'${frames.length}'.padLeft(2, '0')}';
    await _shot(tester, f, settle: still);
    frames.add(f);
  }

  /// Whether it is there. A `.first` of nothing is an error, not an empty answer.
  bool _has(Finder f) {
    try {
      return f.evaluate().isNotEmpty;
    } on StateError {
      return false;
    }
  }

  /// The one that can be pressed; scrolled to when it is out of sight.
  Future<Finder> on(Finder f) async {
    if (f is _Block && _has(f)) return _whole(f);
    if (_has(f.hitTestable())) return _clear(f.hitTestable().first);
    // A list builds only what is near: down to the end, then once more from the top.
    for (var i = 0, turned = false; i < 30 && !_has(f); i++) {
      final page = _page;
      if (page == null || turned && page.extentAfter < 1) break;
      if (page.extentAfter < 1) {
        page.jumpTo(0);
        turned = true;
      } else {
        page.jumpTo(math.min(page.pixels + page.viewportDimension * 0.6, page.maxScrollExtent));
      }
      await settle(1);
    }
    if (!_has(f)) throw StateError('not on the screen: $f');
    if (f is _Block) return _whole(f);
    await Scrollable.ensureVisible(f.evaluate().first, alignment: 0.4);
    await settle(2);
    return _has(f.hitTestable()) ? f.hitTestable().first : f.first;
  }

  /// Moves the page when a part of [f] is cut off by its edge.
  Future<Finder> _clear(Finder f) async {
    final e = _shown(f.evaluate().first), whole = _box(e), list = Scrollable.maybeOf(e);
    if (list == null) return f;
    final view = _box(list.context as Element);
    if (whole.height > view.height || view.inflate(1).expandToInclude(whole) == view.inflate(1)) return f;
    await Scrollable.ensureVisible(e, alignment: 0.5);
    await settle(2);
    return f;
  }

  /// The whole button, chip or row that words are in.
  Element _shown(Element e) {
    if (e.widget is! Text && e.widget is! RichText) return e;
    Element? well;
    e.visitAncestorElements((a) {
      if (a.widget is InkWell) well = a;
      return well == null && a.widget is! Scrollable;
    });
    return well ?? e;
  }

  Rect _box(Element e) {
    final b = e.renderObject! as RenderBox;
    return b.localToGlobal(Offset.zero) & b.size;
  }

  /// Brings all of a card in sight, or its top when it is longer than the page.
  Future<Finder> _whole(Finder f) async {
    final e = f.evaluate().first;
    final list = Scrollable.maybeOf(e)?.context.findRenderObject();
    if (list is RenderBox) {
      final view = (list.localToGlobal(Offset.zero) & list.size).inflate(1), box = e.renderObject! as RenderBox;
      final place = box.localToGlobal(Offset.zero) & box.size;
      if (place.top < view.top || place.bottom > view.bottom) {
        await Scrollable.ensureVisible(e, alignment: place.height > view.height ? 0 : 0.6);
        await settle(2);
      }
    }
    return f;
  }

  /// Past a notice at the bottom of the screen.
  Future<void> wait() async {
    await tester.pump(const Duration(seconds: 9));
    await settle();
  }

  /// The page's own scroller: the tallest that goes down. A text field scrolls too.
  ScrollPosition? get _page {
    final all = [
      for (final e in find.byType(Scrollable).hitTestable().evaluate())
        if ((e as StatefulElement).state case ScrollableState s when s.axisDirection == AxisDirection.down) s.position,
    ]..sort((a, b) => b.viewportDimension.compareTo(a.viewportDimension));
    return all.firstOrNull;
  }

  /// Down by [by], or up when it is less than nothing.
  Future<void> scroll(double by) async {
    final p = _page;
    p?.jumpTo((p.pixels + by).clamp(0, p.maxScrollExtent));
    await settle(2);
  }

  Future<void> top() => scroll(-1e5);
  Future<void> bottom() => scroll(1e5);

  Future<void> tap(Finder f) async {
    try {
      await tester.tap(await on(f), warnIfMissed: false);
    } catch (e) {
      _problem('tap', e);
    }
    await settle();
  }

  Future<void> type_(Finder f, String words) async {
    try {
      await tester.enterText(await on(f), words);
    } catch (e) {
      _problem('type', e);
    }
    await settle(2);
  }

  Future<void> back() async {
    final b = find.byTooltip('Back').hitTestable();
    await tap(b.evaluate().isEmpty ? find.byType(BackButton) : b);
  }

  /// Closes the page, sheet, menu or dialog on top.
  Future<void> close() async {
    final all = tester.stateList<NavigatorState>(find.byType(Navigator)).where((n) => n.canPop());
    // The outer one lies over the page inside.
    all.isEmpty ? _problem('close', 'nothing is open') : all.first.pop();
    await settle();
  }

  /// Closes [page], with whatever is open over it.
  Future<void> leave(Type page) async {
    try {
      final here = ModalRoute.of(tester.element(find.byType(page).last))!;
      final nav = here.navigator!..popUntil((r) => r == here);
      nav.pop();
    } catch (e) {
      _problem('leave', e);
    }
    await settle();
  }

  late String _name;

  /// The app as it is on the first day: the empty cash book it comes with.
  Future<void> firstDay() async {
    await settle();
    final book = _ledger.accounts.firstWhere((a) => a.name == 'Construction');
    await tester.runAsync(() => _ledger.selectAccount(book));
    await settle();
    await tester.runAsync(() => _ledger.renameAccount(book, 'Personal'));
    go('/');
    await settle();
  }

  /// A new account, as the viewer's own is, with nothing in it.
  Future<void> fresh(String name) async {
    _name = name;
    await firstDay();
    await say('First, make a new account. Press the plus.', press: find.byTooltip('Add account'));
    await say('Choose $label.', press: find.ancestor(of: find.text(type.label), matching: find.byType(InkWell)).first);
    await say('Name it, and press Create.', typed: [(find.byType(TextField).first, name)], press: find.text('Create'));
  }

  /// The same account with weeks of use in it: the one with the examples takes its name and its place.
  Future<void> later() async {
    await wait();
    final empty = _ledger.current!, full = _ledger.accounts.firstWhere((a) => a.type == type);
    // One at a time: an account that is still loading must not be left.
    for (final step in [
      () => _ledger.renameAccount(full, _name),
      () => _ledger.selectAccount(full),
      () => _ledger.deleteAccount(empty),
    ]) {
      await tester.runAsync(step);
      await settle();
    }
    go('/');
    await settle();
    await say('Use it for some weeks, and it looks like this.');
  }

  LedgerController get _ledger => tester.element(find.byType(Scaffold).first).read<LedgerController>();

  void go(String path) => GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);

  /// The card or panel [f] is in: the smallest wide one that is drawn.
  Finder block(Finder f) => _Block(f);

  Rect _rectOf(Finder f) {
    final e = f is _Block ? f.evaluate().first : _shown(f.evaluate().first);
    var r = _box(e);
    // Only what is in sight of a long card.
    e.visitAncestorElements((a) {
      if (a is StatefulElement && a.state is ScrollableState) r = r.intersect(_box(a));
      return true;
    });
    return r;
  }

  /// The row of totals under the two buttons, by the first word in it.
  Rect totals(String first) {
    final r = tester.getRect(find.text(first).last);
    return Rect.fromLTRB(5, r.top + 2, 395, r.bottom + 30);
  }

  /// One scene. [mark] is framed; [press] is framed and then pressed; [typed] is framed and written letter by letter.
  Future<void> say(
    String text, {
    Finder? mark,
    List<Finder> marks = const [],
    Finder? press,
    List<_Typed> typed = const [],
    Rect? area,
    bool still = true,
  }) async {
    if (still) await settle();
    // The handle under a cursor would lie over the words.
    if (typed.isEmpty && find.byWidgetPredicate((w) => w is EditableText && w.focusNode.hasFocus).evaluate().isNotEmpty) {
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(2);
    }
    final frames = <String>[];
    var r = area;
    Finder? button;
    void add(Finder f) {
      final x = _rectOf(f);
      r = r?.expandToInclude(x) ?? x;
    }

    try {
      for (final (f, _) in typed) {
        await on(f);
      }
      if (press != null) button = await on(press);
      if (mark != null) await on(mark);
      if (marks.isNotEmpty) await on(marks.last);
      if (!_tourDraft || typed.isEmpty) await _picture(frames, still: still);
      for (final (field, words) in typed) {
        final f = field.first;
        // Emptied first: a field with words in it shows a handle under its cursor.
        await tester.enterText(f, '');
        await tester.pump();
        for (var i = _tourDraft ? words.length : 1; i <= words.length; i++) {
          await tester.enterText(f, words.substring(0, i));
          await tester.pump(const Duration(milliseconds: 60));
          await _picture(frames);
        }
      }
      if (button != null) add(button);
      if (mark != null) add(mark);
      for (final m in marks) {
        add(m);
      }
      for (final (f, _) in typed) {
        if (area == null) add(f.first);
      }
    } catch (e) {
      _problem(text, e);
      if (frames.isEmpty) await _picture(frames, still: still);
    }
    if (text.split(' ').length > 18) _problem(text, 'too many words');
    _scenes.add({
      'kind': press != null ? 'press' : 'look',
      'text': text,
      'rect': r == null ? null : [r!.left, r!.top, r!.right, r!.bottom],
      'frames': frames,
    });
    _write();
    if (button != null) {
      try {
        await tester.tap(button, warnIfMissed: false);
      } catch (e) {
        _problem('press', e);
      }
      await settle();
    }
  }

  /// The last part of every video: the menu, then each report by its name and address.
  Future<void> reports(String names, List<(String address, String text)> all) async {
    await say('Now the reports. Open the menu.', press: find.byTooltip('Menu'));
    final items = typeReports[type]!.where((m) => type == AccountType.expense || m.path.startsWith('/report/'));
    await say(names, marks: [for (final m in items) find.ancestor(of: find.text(m.label).last, matching: find.byType(InkWell)).first]);
    await tap(find.byTooltip('Close menu'));
    for (final (address, text) in all) {
      go(address);
      await settle();
      await say(text);
    }
  }

  Future<void> printed() async {
    final icons = [find.byTooltip('Save as PDF'), find.byTooltip('Print')];
    await say('Any report can be saved as a PDF, or printed.', marks: [for (final i in icons) if (i.evaluate().isNotEmpty) i]);
  }

  void _write() {
    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    File('$_out/$code.json').writeAsStringSync(jsonEncode({
      'code': code,
      'label': label,
      'card': card,
      'opening': opening,
      'size': [size.width, size.height],
      'scenes': _scenes,
    }));
  }
}

class _Block extends Finder {
  final Finder what;
  _Block(this.what);

  @override
  String get description => 'the card of $what';

  @override
  String describeMatch(Plurality plurality) => description;

  @override
  Iterable<Element> findInCandidates(Iterable<Element> candidates) {
    Element? from;
    try {
      from = what.hitTestable().evaluate().firstOrNull ?? what.evaluate().firstOrNull;
    } on StateError {
      return const [];
    }
    if (from == null) return const [];
    Element? found;
    from.visitAncestorElements((a) {
      final w = a.widget;
      final drawn = w is Card || w is DecoratedBox && w.decoration != const BoxDecoration() || w is Material && w.type != MaterialType.transparency;
      final box = a.renderObject;
      if (drawn && box is RenderBox && box.hasSize && box.size.width > 300 && box.size.height > 30) {
        found = a;
        return false;
      }
      return true;
    });
    return [found ?? from];
  }
}

Finder _button(String label) => find.widgetWithText(DebtButton, label);
Finder _field(String label) => find.widgetWithText(TextField, label);
Finder _inside(Type page, Finder what) => find.descendant(of: find.byType(page), matching: what);

/// Draws one type, or `cashflow`, the whole app. Each has a small test file of its own, written by `capture.sh`, so that they run side by side.
void drawTour(String code) {
  sqfliteFfiInit();
  setUpAll(warmParts);
  final type = AccountType.values.asNameMap()[code];
  final (seed, tour) = (type == null ? _appTour : _personalTours[type] ?? _businessTours[type])!;
  testWidgets('tour $code', (tester) async {
    await _loadFonts();
    debugDisableShadows = false;
    tester.view.physicalSize = const Size(400, 670);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (s, l) = (await tester.runAsync(seed))!;
    await tester.runAsync(() => s.setCurrencyCode('PKR'));
    await tester.pumpWidget(_app(s, l));
    await tour(tester);
    debugDisableShadows = true;
  });
}
