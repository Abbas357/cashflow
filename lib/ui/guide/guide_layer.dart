import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../l10n/shared_texts.dart';
import '../../state/app_lock.dart';
import '../widgets/common.dart' show toast;
import 'guide_controller.dart';
import 'spot.dart';

export '../home/home_guide.dart' show expenseGuide;

/// The walkthrough: the app under it goes dark but for the spot of the step, and a box says what to do there.
class GuideLayer extends StatefulWidget {
  final GuideController guide;

  /// The app under it, asked what a touch would reach.
  final GlobalKey app;

  const GuideLayer(this.guide, this.app, {super.key});

  @override
  State<GuideLayer> createState() => _GuideLayerState();
}

class _GuideLayerState extends State<GuideLayer> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _patience = Duration(milliseconds: 700);
  static const _around = 6.0;

  static final _arrows = {
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
  };

  /// The keys the pages listen to. Any other belongs to the browser.
  static final _pageKeys = {
    LogicalKeyboardKey.keyB,
    LogicalKeyboardKey.keyF,
    LogicalKeyboardKey.keyG,
    LogicalKeyboardKey.keyI,
    LogicalKeyboardKey.keyK,
    LogicalKeyboardKey.keyM,
    LogicalKeyboardKey.keyN,
    LogicalKeyboardKey.keyO,
    LogicalKeyboardKey.keyS,
    LogicalKeyboardKey.keyT,
    LogicalKeyboardKey.slash,
    LogicalKeyboardKey.equal,
    LogicalKeyboardKey.add,
    LogicalKeyboardKey.numpadAdd,
    LogicalKeyboardKey.minus,
    LogicalKeyboardKey.numpadSubtract,
    LogicalKeyboardKey.delete,
    LogicalKeyboardKey.f2,
    LogicalKeyboardKey.f4,
    LogicalKeyboardKey.f9,
  };

  late final List<GuideStep> _steps = widget.guide.steps!;

  /// Each form: the step that opens it, and the one that saves it.
  late final List<(int, int)> _forms = () {
    final out = <(int, int)>[];
    var from = 0;
    for (final (i, s) in _steps.indexed) {
      if (!s.saves) continue;
      out.add((_steps.indexWhere((x) => x.kind == GuideKind.press, from), i));
      from = i + 1;
    }
    return out;
  }();

  /// The form that is being led through, or was last.
  (int, int) get _form => _forms.lastWhere((f) => f.$1 <= _at, orElse: () => _forms.first);
  int get _open => _form.$1;
  int get _gate => _form.$2;
  late final _move = AnimationController(vsync: this, duration: const Duration(milliseconds: 220), value: 1)
    ..addListener(() => setState(() {}));
  final _box = FocusScopeNode(debugLabel: 'Guide');

  int _at = 0;

  /// The bright place; null while its page is on the way or something else is on top.
  Rect? _hole;
  Rect? _from;
  Timer? _wait, _check;
  bool _focused = false, _hadFocus = false, _poked = false, _done = false, _back = false;
  int _scrolls = 0;
  ScrollableState? _list;

  /// Going down a long form, screen by screen, to a spot it has not built yet.
  bool _seeking = false;
  int _writes = 0;
  final _known = <Object>{};
  bool _saved = false;
  Offset? _down;

  GuideStep get _step => _steps[_at];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FocusManager.instance.addEarlyKeyEventHandler(_onKey);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    _enter(0);
    WidgetsBinding.instance.addPostFrameCallback(_tick);
  }

  @override
  void dispose() {
    Spot.guiding = false;
    WidgetsBinding.instance.removeObserver(this);
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    _wait?.cancel();
    _check?.cancel();
    _move.dispose();
    _box.dispose();
    super.dispose();
  }

  // Asked only once the router has nothing to go back to: on the main screen.
  @override
  Future<bool> didPopRoute() async {
    if (_hole == null) return false;
    _skip();
    return true;
  }

  @override
  void didChangeMetrics() => _scrolls = 0;

  // Moving on

  void _enter(int step) {
    if (step >= _steps.length) return _finish();
    _from = _hole == null ? null : _shown;
    _at = step;
    Spot.guiding = step <= _gate;
    _focused = _hadFocus = _done = _seeking = false;
    _scrolls = 0;
    _writes = widget.guide.ledger.writes;
    if (step <= _gate) {
      _saved = false;
      _known.addAll([for (final s in Spot.named(_steps[_gate + 1].spot)) ?s.of]);
    }
    _wait?.cancel();
    _wait = null;
    _check?.cancel();
    if (_from != null) _slide();
    if (mounted) setState(() {});
  }

  void _slide() => MediaQuery.disableAnimationsOf(context) ? _move.value = 1 : _move.forward(from: 0);

  void _finish({bool skipped = false}) {
    // The page takes its keys again.
    if (_find(_step) case (final spot, true)) FocusScope.of(spot.context).requestFocus();
    widget.guide.finish(skipped: skipped);
  }

  void _skip() {
    toast(context, texts.guideAgain);
    _finish(skipped: true);
  }

  void _next() {
    if (_step.kind == GuideKind.fill && !_done) return;
    if (_step.kind != GuideKind.press) _enter(_at + 1);
  }

  void _goBack() {
    for (var i = _at - 1; i >= (_at > _gate ? _gate + 1 : _open); i--) {
      if (_find(_steps[i]) != null) return _enter(i);
    }
    // The first field: back to the button that opened the form.
    final spot = _find(_step)?.$1;
    if (spot == null || _at > _gate) return;
    Navigator.of(spot.context).maybePop();
    _enter(_open);
  }

  void _tick(Duration _) {
    if (!mounted) return;
    _look();
    WidgetsBinding.instance.addPostFrameCallback(_tick);
  }

  /// After every frame: follows the spot, and sees when the form was opened, saved or closed.
  void _look() {
    final here = _find(_step);
    if (here == null) {
      if (_hole != null) setState(() => _hole = null);
      final next = _led();
      if (next != null) return _enter(next);
      _wait ??= Timer(_seeking ? const Duration(milliseconds: 50) : _patience, () {
        _wait = null;
        if (mounted) _passOver();
      });
      return;
    }
    _wait?.cancel();
    _wait = null;
    _seeking = false;
    final (spot, inSight) = here;
    _list = Scrollable.maybeOf(spot.context);
    if (!inSight) return _scrollTo(spot);
    final whole = _rect(spot);
    _poor(whole, spot) ? _scrollTo(spot) : _scrolls = 0;
    final rect = _fit(whole, spot);
    if (rect != _hole) {
      final fresh = _hole == null;
      setState(() => _hole = rect);
      if (fresh) {
        ScaffoldMessenger.of(context).clearSnackBars();
        _from = rect.inflate(28);
        _slide();
      }
    }
    if (!_focused) _takeFocus(spot);
    if (_step.kind == GuideKind.fill) _watchField(spot);
    final back = _at > _open && _at <= _gate || [for (var i = _gate + 1; i < _at; i++) _steps[i]].any((s) => _find(s) != null);
    if (back != _back) setState(() => _back = back);
  }

  /// Where the bright button has just led; null when it has not been pressed.
  int? _led() {
    if (_step.kind != GuideKind.press) return null;
    if (_at < _gate) return _first(_at + 1, _gate);
    if (_at > _gate) return _first(_at + 1, _at + 1);
    if (widget.guide.ledger.writes <= _writes) return null;
    _saved = true;
    return _first(_gate + 1, _gate + 1);
  }

  /// The spot has been gone for a moment: a field of another layout, a form closed without saving, or a page over this one.
  void _passOver() {
    if (_moreBelow) {
      final p = _list!.position;
      p.jumpTo(math.min(p.pixels + p.viewportDimension * 0.6, p.maxScrollExtent));
      _seeking = true;
      return;
    }
    _seeking = false;
    final last = _steps.length - 1;
    int? to;
    if (_at > _gate) {
      to = _first(_at + 1, last) ?? _first(_gate + 1, _at - 1);
    } else {
      to = _first(_at + 1, _gate);
      if (to == null) {
        _saved = _at == _gate && widget.guide.ledger.writes > _writes;
        // Not to the last step: the Help button is there while the page under it still loads.
        to = (_saved ? null : _first(_open, _open)) ?? _first(_gate + 1, last - 1) ?? _first(_open, _at - 1);
      }
    }
    if (to != null) _enter(to);
  }

  /// A long form builds its far end only once it is scrolled near.
  bool get _moreBelow {
    final list = _list;
    return _at <= _gate && list != null && list.mounted && list.position.extentAfter > 1 && _covers(list.context);
  }

  int? _first(int from, int to) {
    for (var i = from; i <= to; i++) {
      if (_find(_steps[i]) != null) return i;
    }
    return null;
  }

  // Finding the spot

  /// The step's spot and whether it is in sight; null when it is not on the page or something is over it.
  (SpotState, bool)? _find(GuideStep step) {
    (SpotState, bool)? best;
    var top = double.infinity;
    for (final s in Spot.named(step.spot)) {
      if (_saved && s.of != null && _known.contains(s.of)) continue;
      final box = s.settled ? s.box : null;
      if (box == null) continue;
      final list = Scrollable.maybeOf(s.context);
      var place = box.localToGlobal(Offset.zero) & box.size;
      // The middle of a card longer than its list may never be in sight.
      if (list != null && place.height > _view(list).height * 0.8) place = place.intersect(_view(list));
      final center = place.center;
      bool sees(Offset at) => _reached(at, (t) => t is RenderMetaData && t.metaData == s);
      // The suggestions under a field that is being typed in may lie over the middle of its spot.
      final inSight = sees(center) || _holds(s, FocusManager.instance.primaryFocus) && _down5(place).any(sees);
      if (!inSight) {
        if (list == null || _scrolls > 5 || _view(list).contains(center) || !_covers(list.context)) continue;
      }
      // The one in sight, then the highest: the button on an empty screen before the same one on the bar.
      final at = center.dy + (inSight ? 0 : 1e6);
      if (at < top) {
        top = at;
        best = (s, inSight);
      }
    }
    return best;
  }

  bool _reached(Offset at, bool Function(Object target) test) {
    final app = widget.app.currentContext?.findRenderObject();
    if (app is! RenderBox) return false;
    final result = BoxHitTestResult();
    app.hitTest(result, position: app.globalToLocal(at));
    return result.path.any((e) => test(e.target));
  }

  static Iterable<Offset> _down5(Rect r) => [for (final f in const [0.1, 0.3, 0.5, 0.7, 0.9]) Offset(r.center.dx, r.top + r.height * f)];

  /// Whether a list's own page is on top. A field's suggestions cover a part of it, another page or a dialog all of it.
  bool _covers(BuildContext list) {
    final box = list.findRenderObject();
    return box is RenderBox &&
        box.attached &&
        box.hasSize &&
        _down5(box.localToGlobal(Offset.zero) & box.size).any((at) => _reached(at, (t) => t == box));
  }

  Rect _view(ScrollableState list) {
    final box = list.context.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Rect _rect(SpotState spot) {
    final box = spot.box!;
    final rect = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);
    final list = _list;
    return (list == null ? rect : rect.intersect(_view(list))).inflate(_around);
  }

  /// Cut by the edge of its list, or in the middle of a short one with no room for the box above or below.
  bool _poor(Rect rect, SpotState spot) {
    final list = _list;
    if (list == null) return false;
    final cut = rect.height + 1 < math.min(spot.box!.size.height, _view(list).height) + _around * 2;
    final p = list.position;
    return cut || !_leavesRoom(rect) && (p.extentAfter > 1 || p.extentBefore > 1);
  }

  Rect get _area => _clear(context).deflateRect(Offset.zero & MediaQuery.sizeOf(context));

  /// What the box needs above or below: its buttons, the arrow, and two lines of its words.
  double get _room => 108 + MediaQuery.textScalerOf(context).scale(48);

  bool _leavesRoom(Rect rect, [double? room]) {
    final area = _area;
    return math.max(rect.top - area.top, area.bottom - rect.bottom) >= (room ?? _room) ||
        math.max(rect.left - area.left, area.right - rect.right) >= 380;
  }

  /// With no room left for the box, only the field that is being filled in is bright, or the top of a long card.
  Rect _fit(Rect rect, SpotState spot) {
    if (_leavesRoom(rect)) return rect;
    if (_step.kind == GuideKind.fill) {
      // Its words can be scrolled; a choice or an Add beside the field is worth more than a second line of them.
      if (_leavesRoom(rect, _RenderFrame.room)) return rect;
      final at = _editables(spot).where((f) => f.focusNode.hasFocus).firstOrNull ?? _field(spot, empty: true);
      final field = at?.focusNode.context?.findAncestorStateOfType<State<TextField>>()?.context.findRenderObject();
      if (field is! RenderBox || !field.hasSize) return rect;
      return (field.localToGlobal(Offset.zero) & field.size).inflate(_around);
    }
    return Rect.fromLTRB(rect.left, rect.top, rect.right, math.min(rect.bottom, math.max(rect.top + 56, _area.bottom - _room)));
  }

  void _scrollTo(SpotState spot) {
    final p = _list!.position;
    if (_scrolls > 5 || p.isScrollingNotifier.value) return;
    _scrolls++;
    Scrollable.ensureVisible(
      spot.context,
      alignment: p.axis == Axis.vertical ? 0.05 : 0.5,
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
    );
  }

  /// Clear of the system bars and the keyboard.
  static EdgeInsets _clear(BuildContext context) {
    final media = MediaQuery.of(context);
    return media.padding.copyWith(bottom: math.max(media.padding.bottom, media.viewInsets.bottom)) + const EdgeInsets.all(8);
  }

  // Fields, focus and keys

  static T? _under<T>(BuildContext top, T? Function(Element) test) {
    T? found;
    void visit(Element e) {
      if (found != null) return;
      found = test(e);
      if (found == null) e.visitChildren(visit);
    }

    visit(top as Element);
    return found;
  }

  static EditableText? _field(SpotState s, {bool empty = false}) =>
      _editables(s).where((f) => !empty || f.controller.text.trim().isEmpty).firstOrNull;

  static bool _filled(GuideStep step, SpotState s) =>
      s.ready ?? (step.optional || (_field(s)?.controller.text.trim().isNotEmpty ?? true));

  static bool _refused(SpotState s) =>
      _under(s.context, (e) => e.widget is InputDecorator && (e.widget as InputDecorator).decoration.errorText != null ? true : null) ??
      false;

  static List<EditableText> _editables(SpotState s) {
    final found = <EditableText>[];
    void visit(Element e) => e.widget is EditableText ? found.add(e.widget as EditableText) : e.visitChildren(visit);
    visit(s.context as Element);
    return found;
  }

  /// Whether Enter in this field ends the step: not while a word is being composed, nor with fields after it to fill in,
  /// nor where the form uses it, as to add one more person.
  static bool _ends(SpotState s) {
    final fields = _editables(s);
    final at = fields.where((f) => f.focusNode.hasFocus).firstOrNull;
    if (at?.controller.value.isComposingRangeValid ?? false) return false;
    return s.ready == null || at != null && at == fields.last && at.onSubmitted == null;
  }

  /// A key the field uses itself: Enter picks from its open list and Esc closes it.
  bool _fieldTakes(SpotState s, KeyEvent e) {
    final at = FocusManager.instance.primaryFocus;
    return at != null &&
        [at, ...at.ancestors]
            .takeWhile((n) => _holds(s, n))
            .any((n) => n.onKeyEvent?.call(n, e) == KeyEventResult.handled);
  }

  bool _holds(SpotState s, FocusNode? node) {
    final at = node?.context;
    if (at == null || !at.mounted) return false;
    var inside = false;
    at.visitAncestorElements((e) => !(inside = e == s.context));
    return inside;
  }

  List<FocusNode> _nodes(SpotState s) => [
    for (final n in FocusManager.instance.rootScope.traversalDescendants)
      if (_holds(s, n)) n,
  ];

  /// The button that is the bright place itself, not one inside a bright card.
  FocusNode? _button(SpotState s) {
    double area(Size size) => size.width * size.height;
    final all = _nodes(s);
    if (_step.kind == GuideKind.press) return all.firstOrNull;
    return all.where((n) => area(n.size) > area(s.box!.size) * 0.6).firstOrNull;
  }

  void _takeFocus(SpotState spot) {
    _focused = true;
    final to = _step.kind == GuideKind.fill
        ? (_field(spot, empty: true) ?? _field(spot))?.focusNode
        : _button(spot);
    (to ?? FocusScope.of(spot.context)).requestFocus();
  }

  void _watchField(SpotState spot) {
    final done = _filled(_step, spot);
    if (done != _done) setState(() => _done = done);
    final focus = FocusManager.instance.primaryFocus;
    if (_holds(spot, focus)) {
      _hadFocus = true;
      _poked = false;
    } else if (_hadFocus && !_box.hasFocus && focus != FocusManager.instance.rootScope) {
      // The keyboard's own Done or Next takes the focus away. So does a click on a choice beside the field, which goes
      // nowhere, and the window losing the focus, which gives it to the root.
      if (done && !_poked) return _next();
      _hadFocus = false;
      _takeFocus(spot);
    }
  }

  void _press(SpotState spot) {
    final node = _button(spot)?.context;
    if (node == null) return;
    Actions.maybeInvoke(node, const ActivateIntent());
    _pressed();
  }

  void _pressed() {
    if (_step.kind == GuideKind.look) return _enter(_at + 1);
    if (_at != _gate) return;
    // Still here a moment later: a field was refused, so back to it.
    _check?.cancel();
    _check = Timer(const Duration(milliseconds: 500), () {
      if (!mounted || _at != _gate || _find(_step) == null || widget.guide.ledger.writes > _writes) return;
      for (var i = _open + 1; i < _gate; i++) {
        final s = Spot.named(_steps[i].spot).firstOrNull;
        if (s != null && _steps[i].kind == GuideKind.fill && (_refused(s) || !_filled(_steps[i], s))) return _enter(i);
      }
    });
  }

  bool get _locked => context.read<AppLock?>()?.locked ?? false;

  void _onPointer(PointerEvent e) {
    if (_locked) return;
    final hole = _hole;
    if (e is PointerDownEvent) {
      final onBox = hole != null && (_box.context?.mounted ?? false) && _box.rect.contains(e.position);
      _down = hole != null && hole.contains(e.position) && !onBox ? e.position : null;
      _poked = _down != null;
    } else if (e is PointerUpEvent) {
      final down = _down;
      _down = null;
      if (down != null && (e.position - down).distance < kTouchSlop && _step.kind != GuideKind.fill) _pressed();
    }
  }

  static bool get _computer => switch (defaultTargetPlatform) {
    TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux => true,
    _ => false,
  };

  KeyEventResult _onKey(KeyEvent e) {
    final spot = _hole == null ? null : _find(_step)?.$1;
    if (spot == null || e is KeyUpEvent || _locked) return KeyEventResult.ignored;
    final k = e.logicalKey;
    final keys = HardwareKeyboard.instance;
    final ctrl = keys.isControlPressed || keys.isMetaPressed;
    final fill = _step.kind == GuideKind.fill;
    final enter = k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter;
    if (fill && (enter || k == LogicalKeyboardKey.escape) && _fieldTakes(spot, e)) return KeyEventResult.handled;
    if (k == LogicalKeyboardKey.escape) {
      if (e is KeyDownEvent) _skip();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.tab) {
      final nodes = [..._nodes(spot), ..._box.traversalDescendants];
      if (nodes.isEmpty) return KeyEventResult.handled;
      final i = nodes.indexWhere((n) => n.hasPrimaryFocus);
      nodes[(i + (keys.isShiftPressed ? (i < 0 ? 0 : -1) : 1)) % nodes.length].requestFocus();
      return KeyEventResult.handled;
    }
    if (enter) {
      // A button of the box is pressed by its own Enter.
      if (_box.hasFocus || fill && !_ends(spot)) return KeyEventResult.ignored;
      if (e is KeyDownEvent) _step.kind == GuideKind.press ? _press(spot) : _next();
      return KeyEventResult.handled;
    }
    final at = FocusManager.instance.primaryFocus;
    final typing = fill && _editables(spot).any((f) => f.focusNode.hasFocus);
    // Or they would go on to a button in the dark, and Space would press it.
    if (_arrows.contains(k) && !typing) return KeyEventResult.handled;
    if (k == LogicalKeyboardKey.space && !typing && !_box.hasFocus) {
      if (!_holds(spot, at)) return KeyEventResult.handled;
      if (e is KeyDownEvent && !fill && at == _button(spot)) _pressed();
      return KeyEventResult.ignored;
    }
    final own = _step.keys == (ctrl ? 'Ctrl+${k.keyLabel}' : k.keyLabel);
    if (own && e is KeyDownEvent) _pressed();
    return _pageKeys.contains(k) && !own && (ctrl || !fill) ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  // Drawing

  Rect get _shown => Rect.lerp(_from ?? _hole, _hole, Curves.easeOutCubic.transform(_move.value))!;

  @override
  Widget build(BuildContext context) {
    if (_hole == null) return const SizedBox.shrink();
    final spot = _step.kind == GuideKind.fill ? null : _find(_step)?.$1;
    final button = spot != null && _button(spot) != null;
    // A tap here is no tap outside the field, which would take its focus away.
    return TextFieldTapRegion(
      child: BlockSemantics(
        blocking: spot != null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Stands in for the bright place, as a screen reader is kept from the page under it.
            if (spot != null)
              Positioned.fromRect(
                rect: _hole!,
                child: Semantics(
                  button: button,
                  label: _name(spot),
                  onTap: button ? () => _press(spot) : null,
                  child: const SizedBox.expand(),
                ),
              ),
            _Frame(
              hole: _shown,
              clear: _clear(context),
              shade: Colors.black.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.8 : 0.72),
              child: FocusScope(
                node: _box,
                child: _GuideBox(
                  text: _step.text,
                  keys: _computer && context.width >= Breakpoints.tablet ? _step.keys : null,
                  press: _step.kind == GuideKind.press,
                  place: texts.stepOf(_at + 1, _steps.length),
                  last: _at == _steps.length - 1,
                  onNext: _step.kind == GuideKind.fill && !_done ? null : _next,
                  onBack: _back ? _goBack : null,
                  onSkip: _skip,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// All its words, or its tooltip where it is only an icon.
  static String _name(SpotState s) {
    final words = <String>[];
    void visit(Element e) {
      if (e.widget case Text(:final data?)) words.add(data);
      e.visitChildren(visit);
    }

    visit(s.context as Element);
    return words.isEmpty ? _under(s.context, (e) => e.widget is Tooltip ? (e.widget as Tooltip).message : null) ?? '' : words.join(texts.comma);
  }
}

class _GuideBox extends StatelessWidget {
  final String text;
  final String? keys;
  final bool press;
  final String place;
  final bool last;
  final VoidCallback? onNext;
  final VoidCallback? onBack;
  final VoidCallback onSkip;

  const _GuideBox({
    required this.text,
    required this.keys,
    required this.press,
    required this.place,
    required this.last,
    required this.onNext,
    required this.onBack,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    const small = Size(48, 40);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(right: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    keys == null ? text : (press ? texts.guideOrPress : texts.guideItsKey)(text, keys!),
                    style: t.bodyLarge,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            // The words above may grow with large text; the row of buttons has to stay on one line.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.25,
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(place, maxLines: 1, style: t.labelMedium?.copyWith(color: c.muted)),
                  ),
                  Expanded(
                    flex: 7,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Row(
                        children: [
                          TextButton(
                            style: TextButton.styleFrom(minimumSize: small, foregroundColor: c.muted),
                            onPressed: onSkip,
                            child: Text(texts.skip),
                          ),
                          if (onBack != null)
                            TextButton(
                              style: TextButton.styleFrom(minimumSize: small),
                              onPressed: onBack,
                              child: Text(texts.back),
                            ),
                          if (!press) ...[
                            const SizedBox(width: 4),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(72, 40),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                              ),
                              onPressed: onNext,
                              child: Text(last ? texts.done : texts.next),
                            ),
                          ],
                          const SizedBox(width: 6),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The dark, its bright hole, the box on the side with more room, and the arrow between the two.
class _Frame extends SingleChildRenderObjectWidget {
  final Rect hole;
  final EdgeInsets clear;
  final Color shade;

  const _Frame({required this.hole, required this.clear, required this.shade, required super.child});

  @override
  _RenderFrame createRenderObject(BuildContext context) => _RenderFrame(hole, clear, shade);

  @override
  void updateRenderObject(BuildContext context, _RenderFrame box) => box.set(hole, clear, shade);
}

class _RenderFrame extends RenderShiftedBox {
  Rect _hole;
  EdgeInsets _clear;
  Color _shade;
  Offset _from = Offset.zero, _to = Offset.zero;

  _RenderFrame(this._hole, this._clear, this._shade) : super(null);

  static const _width = 340.0;
  static const _gap = 34.0;
  static const _least = 92.0;
  static const room = _gap + _least;

  void set(Rect hole, EdgeInsets clear, Color shade) {
    if (hole == _hole && clear == _clear && shade == _shade) return;
    _hole = hole;
    _clear = clear;
    _shade = shade;
    markNeedsLayout();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    size = constraints.biggest;
    final box = child!;
    final area = _clear.deflateRect(Offset.zero & size);
    final width = math.min(_width, area.width);
    BoxConstraints within(double height) => BoxConstraints(minWidth: width, maxWidth: width, maxHeight: height);

    final above = _hole.top - _gap - area.top, below = area.bottom - _hole.bottom - _gap;
    final left = _hole.left - _gap - area.left, right = area.right - _hole.right - _gap;
    final room = math.max(above, below);
    box.layout(within(area.height), parentUsesSize: true);
    final beside = box.size.height > room && math.max(left, right) >= width;
    if (!beside && box.size.height > room) box.layout(within(math.max(room, _least)), parentUsesSize: true);
    final s = box.size;

    final Offset at;
    if (beside) {
      final toRight = right >= left;
      at = Offset(
        toRight ? _hole.right + _gap : _hole.left - _gap - s.width,
        (_hole.center.dy - s.height / 2).clamp(area.top, math.max(area.top, area.bottom - s.height)).toDouble(),
      );
      final y = _hole.center.dy.clamp(at.dy + 24, math.max(at.dy + 24, at.dy + s.height - 24)).toDouble();
      _from = Offset(toRight ? at.dx - 6 : at.dx + s.width + 6, y);
      _to = Offset(toRight ? _hole.right + 5 : _hole.left - 5, y);
    } else {
      final down = below >= above;
      at = Offset(
        (_hole.center.dx - s.width / 2).clamp(area.left, math.max(area.left, area.right - s.width)).toDouble(),
        down
            ? math.min(_hole.bottom + _gap, math.max(area.top, area.bottom - s.height))
            : math.max(_hole.top - _gap - s.height, area.top),
      );
      final x = _hole.center.dx.clamp(at.dx + 20, at.dx + s.width - 20).toDouble();
      _from = Offset(x, down ? at.dy - 6 : at.dy + s.height + 6);
      _to = Offset(x, down ? _hole.bottom + 5 : _hole.top - 5);
    }
    (box.parentData! as BoxParentData).offset = at;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!hitTestChildren(result, position: position) && _hole.contains(position)) return false;
    result.add(BoxHitTestEntry(this, position));
    return true;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final hole = RRect.fromRectAndRadius(_hole.shift(offset), const Radius.circular(12));
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(offset & size)
        ..addRRect(hole),
      Paint()..color = _shade,
    );
    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRRect(hole, line);
    final from = _from + offset, to = _to + offset;
    final way = to - from;
    if (way.distance > 8) {
      final back = -way / way.distance * 9;
      final side = Offset(-back.dy, back.dx) * 0.75;
      canvas
        ..drawLine(from, to, line)
        ..drawPath(
          Path()
            ..moveTo(to.dx + back.dx + side.dx, to.dy + back.dy + side.dy)
            ..lineTo(to.dx, to.dy)
            ..lineTo(to.dx + back.dx - side.dx, to.dy + back.dy - side.dy),
          line,
        );
    }
    super.paint(context, offset);
  }
}
