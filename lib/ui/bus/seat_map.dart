import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/bus_seats.dart';
import '../../l10n/bus_texts.dart';
import '../../state/bus.dart';

/// The flat shades that raise a seat off the floor: a light top, its back and arms, and the darker edge below.
typedef SeatShades = ({Color top, Color back, Color edge, Color ink});

SeatShades seatShades(BuildContext context, SeatLook look) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (look) {
    SeatLook.free =>
      dark
          ? (top: const Color(0xFF4DB47F), back: const Color(0xFF2E8D60), edge: const Color(0xFF1A5638), ink: const Color(0xFF03190D))
          : (top: const Color(0xFF6FD39B), back: const Color(0xFF2F9E66), edge: const Color(0xFF1E7149), ink: const Color(0xFF06301B)),
    SeatLook.reserved =>
      dark
          ? (top: const Color(0xFFF0A04B), back: const Color(0xFFC46F10), edge: const Color(0xFF7E4506), ink: const Color(0xFF2B1400))
          : (top: const Color(0xFFFFB45C), back: const Color(0xFFE07F12), edge: const Color(0xFFA65A06), ink: const Color(0xFF3D1D00)),
    SeatLook.booked =>
      dark
          ? (top: const Color(0xFFC93A3F), back: const Color(0xFFA32C31), edge: const Color(0xFF66191C), ink: Colors.white)
          : (top: const Color(0xFFD63A3F), back: const Color(0xFFAB2227), edge: const Color(0xFF751519), ink: Colors.white),
  };
}

/// How one seat is shown: its colour, its mark and what is said about it.
@immutable
class SeatFace {
  final SeatLook look;

  /// Lifted higher than the others.
  final bool chosen;

  final String initials;
  final IconData? mark;

  /// Two tickets hold it.
  final bool twice;

  /// Shown by the pointer or a touch and hold.
  final String tip;

  /// After "Seat 12, window, ".
  final String? said;

  const SeatFace({
    this.look = SeatLook.free,
    this.chosen = false,
    this.initials = '',
    this.mark,
    this.twice = false,
    this.tip = '',
    this.said,
  });
}

/// A bus seen from above, its front at the top. Only the seats have strong colour.
class SeatMap extends StatefulWidget {
  final SeatPlan plan;
  final int level;
  final SeatFace Function(BusSeat seat) face;
  final ValueChanged<BusSeat>? onSeat;

  /// For the editor: every empty place is shown and can be tapped, with one more row at the back.
  final void Function(int row, int col)? onPlace;

  final double maxWidth;

  const SeatMap({super.key, required this.plan, this.level = 0, required this.face, this.onSeat, this.onPlace, this.maxWidth = 460});

  @override
  State<SeatMap> createState() => _SeatMapState();
}

class _SeatMapState extends State<SeatMap> {
  final _focus = FocusNode(debugLabel: 'seats');
  String? _cursor;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  List<BusSeat> get _seats => [for (final s in widget.plan.seats) if (s.level == widget.level) s];

  BusSeat? _next(BusSeat from, int dx, int dy) {
    BusSeat? best;
    var least = double.infinity;
    for (final s in _seats) {
      final along = dx != 0 ? (s.col - from.col) * dx : (s.row - from.row) * dy;
      final across = dx != 0 ? (s.row - from.row).abs() : (s.col - from.col).abs();
      if (along <= 0 || (dx != 0 && across > 0)) continue;
      final far = along * 10.0 + across;
      if (far < least) {
        least = far;
        best = s;
      }
    }
    return best;
  }

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final seats = _seats;
    if (seats.isEmpty) return KeyEventResult.ignored;
    final at = seats.where((s) => s.name == _cursor).firstOrNull;
    final (dx, dy) = switch (e.logicalKey) {
      LogicalKeyboardKey.arrowLeft => (-1, 0),
      LogicalKeyboardKey.arrowRight => (1, 0),
      LogicalKeyboardKey.arrowUp => (0, -1),
      LogicalKeyboardKey.arrowDown => (0, 1),
      _ => (0, 0),
    };
    if (dx != 0 || dy != 0) {
      final next = at == null ? seats.first : _next(at, dx, dy);
      if (next != null) setState(() => _cursor = next.name);
      return KeyEventResult.handled;
    }
    if (at != null && (e.logicalKey == LogicalKeyboardKey.enter || e.logicalKey == LogicalKeyboardKey.space)) {
      if (e is KeyDownEvent) widget.onSeat?.call(at);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final cols = plan.stand.width;
    final edit = widget.onPlace != null;
    final van = plan.stand == SeatStand.van;
    final rows = plan.rows(widget.level) + (edit ? 1 : 0);
    final colors = _BusColors.of(context);

    return LayoutBuilder(
      builder: (context, box) {
        const wall = 13.0;
        final widest = switch (plan.style) {
          SeatStyle.standard => 66.0,
          SeatStyle.executive => 78.0,
          SeatStyle.sleeper => 74.0,
        };
        final width = math.min(box.maxWidth, widget.maxWidth);
        final cell = math.max(44.0, math.min(widest, (width - 2 * wall) / cols));
        final deep = switch (plan.style) {
          SeatStyle.standard => cell * 0.98,
          SeatStyle.executive => cell * 1.12,
          SeatStyle.sleeper => cell * 1.6,
        };
        // A driver's cab only on the lower level; in a van the first seats stand beside the driver.
        final cab = widget.level == 1 ? 26.0 : (van ? 40.0 : 84.0);
        final size = Size(cols * cell + 2 * wall, cab + rows * deep + 16);

        Rect place(int row, int col) => Rect.fromLTWH(wall + col * cell, cab + row * deep, cell, deep);

        return Center(
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: Focus(
              focusNode: _focus,
              onKeyEvent: _key,
              onFocusChange: (on) => setState(() {
                if (on && _cursor == null) _cursor = _seats.firstOrNull?.name;
              }),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _BusPainter(
                          colors: colors,
                          cab: cab,
                          driver: widget.level == 1 ? null : plan.driver,
                          door: widget.level == 1 ? null : plan.door,
                          wheel: van ? Rect.fromLTWH(wall + (plan.driver == BusSide.right ? cols - 1 : 0) * cell, cab, cell, deep) : null,
                          doorAt: van ? cab + deep * 1.15 : cab * 0.36,
                        ),
                      ),
                    ),
                  ),
                  if (edit)
                    for (var r = 0; r < rows; r++)
                      for (var col = 0; col < cols; col++)
                        if (plan.at(widget.level, r, col) == null)
                          Positioned.fromRect(
                            rect: place(r, col).deflate(4),
                            child: _EmptyPlace(onTap: () => widget.onPlace!(r, col), color: colors.line),
                          ),
                  for (final s in _seats)
                    Positioned.fromRect(
                      key: ValueKey(s.name),
                      rect: place(s.row, s.col),
                      child: _Seat(
                        seat: s,
                        place: plan.placeOf(s),
                        style: plan.style,
                        face: widget.face(s),
                        cursor: _focus.hasPrimaryFocus && _cursor == s.name,
                        onTap: widget.onSeat == null
                            ? null
                            : () {
                                _cursor = s.name;
                                widget.onSeat!(s);
                              },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyPlace extends StatelessWidget {
  final VoidCallback onTap;
  final Color color;

  const _EmptyPlace({required this.onTap, required this.color});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: busWords.seatPutIn,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border.all(color: color), borderRadius: BorderRadius.circular(10)),
          child: Icon(Icons.add_rounded, size: 18, color: context.cash.muted),
        ),
      ),
    ),
  );
}

class _Seat extends StatefulWidget {
  final BusSeat seat;
  final String place;
  final SeatStyle style;
  final SeatFace face;
  final bool cursor;
  final VoidCallback? onTap;

  const _Seat({required this.seat, required this.place, required this.style, required this.face, required this.cursor, this.onTap});

  @override
  State<_Seat> createState() => _SeatState();
}

class _SeatState extends State<_Seat> {
  bool _down = false;

  void _press(bool down) {
    if (_down != down && mounted) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.face;
    final s = seatShades(context, f.look);
    final still = MediaQuery.disableAnimationsOf(context);
    final ring = widget.cursor ? Theme.of(context).colorScheme.onSurface : null;
    final small = widget.seat.name.length > 3;

    Widget drawn = TweenAnimationBuilder<double>(
      tween: Tween(end: _down ? -1.0 : (f.chosen ? 1.0 : 0.0)),
      duration: still ? Duration.zero : const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      builder: (_, lift, words) => CustomPaint(
        painter: _SeatPainter(s, widget.style, lift, ring: ring, twice: f.twice),
        child: Transform.translate(offset: Offset(0, _SeatPainter.rise(lift)), child: words),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(9, widget.style == SeatStyle.executive ? 17 : 7, 9, 18),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.seat.name,
                style: TextStyle(color: s.ink, fontSize: small ? 14 : 18, height: 1.1, fontWeight: FontWeight.w800),
              ),
              if (f.initials.isNotEmpty || f.mark != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (f.initials.isNotEmpty)
                      Text(f.initials, style: TextStyle(color: s.ink, fontSize: 11, height: 1.15, fontWeight: FontWeight.w700)),
                    if (f.mark != null) ...[if (f.initials.isNotEmpty) const SizedBox(width: 2), Icon(f.mark, size: 13, color: s.ink)],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    drawn = RepaintBoundary(child: drawn);

    return Semantics(
      button: widget.onTap != null,
      selected: f.chosen,
      label: busWords.seatSaid(widget.seat.name, widget.place, f.said ?? busWords.look(SeatLook.free.name)),
      onTap: widget.onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: f.tip.isEmpty ? busWords.seatAndPlace(widget.seat.name, widget.place) : f.tip,
        waitDuration: const Duration(milliseconds: 350),
        excludeFromSemantics: true,
        child: MouseRegion(
          cursor: widget.onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: widget.onTap == null ? null : (_) => _press(true),
            onTapCancel: () => _press(false),
            onTap: widget.onTap == null
                ? null
                : () {
                    _press(false);
                    widget.onTap!();
                  },
            child: drawn,
          ),
        ),
      ),
    );
  }
}

class _SeatPainter extends CustomPainter {
  final SeatShades s;
  final SeatStyle style;

  /// Down at -1, at rest at 0, lifted at 1.
  final double lift;

  final Color? ring;
  final bool twice;

  const _SeatPainter(this.s, this.style, this.lift, {this.ring, this.twice = false});

  static double rise(double lift) => lift > 0 ? -5 * lift : -3 * lift;

  @override
  void paint(Canvas canvas, Size size) {
    final wide = style == SeatStyle.standard ? 4.5 : 2.5;
    final up = rise(lift);
    // At rest the top stands five above the floor.
    final top = Rect.fromLTRB(wide, 5 + up, size.width - wide, size.height - 9 + up);
    final floor = size.height - 4;
    Paint fill(Color c) => Paint()..color = c;

    if (style == SeatStyle.sleeper) {
      final berth = RRect.fromRectAndRadius(top, const Radius.circular(11));
      _under(canvas, Path()..addRRect(berth), floor - top.bottom);
      canvas.drawRRect(berth, fill(s.back));
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(top.left + 4, top.top + 4, top.right - 4, top.bottom - 5), const Radius.circular(8)), fill(s.top));
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(top.left + 11, top.bottom - 21, top.right - 11, top.bottom - 9), const Radius.circular(5)),
        fill(s.back),
      );
      _rings(canvas, Path()..addRRect(berth));
      return;
    }

    final executive = style == SeatStyle.executive;
    final arm = executive ? 9.0 : 7.0;
    // The front of the cushion comes out past the arms; an executive seat has its leg rest there.
    final front = executive ? 15.0 : 8.0;
    final cushion = RRect.fromRectAndCorners(
      Rect.fromLTRB(top.left + arm - 1.5, top.top, top.right - arm + 1.5, top.bottom - 8),
      topLeft: const Radius.circular(9),
      topRight: const Radius.circular(9),
      bottomLeft: const Radius.circular(5),
      bottomRight: const Radius.circular(5),
    );
    final frame = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(top.left, top.top + front, top.left + arm, top.bottom), const Radius.circular(4.5)))
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(top.right - arm, top.top + front, top.right, top.bottom), const Radius.circular(4.5)))
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(top.left, top.bottom - 13, top.right, top.bottom), const Radius.circular(7)));
    final whole = Path.combine(PathOperation.union, frame, Path()..addRRect(cushion));

    _under(canvas, whole, floor - top.bottom);
    canvas.drawPath(frame, fill(s.back));
    canvas.drawRRect(cushion, fill(s.top));
    if (executive) {
      canvas.drawLine(
        Offset(cushion.left, top.top + 12),
        Offset(cushion.right, top.top + 12),
        Paint()
          ..color = s.back
          ..strokeWidth = 2,
      );
    }
    _rings(canvas, whole);
  }

  /// The shadow on the floor, then the darker edge that holds the seat up.
  void _under(Canvas canvas, Path seat, double tall) {
    final edge = Paint()..color = s.edge;
    canvas.drawPath(seat.shift(Offset(0, tall + 2.5 + 2 * math.max(lift, 0))), Paint()..color = const Color(0x2E000000));
    for (var y = tall; y > 0; y -= 2) {
      canvas.drawPath(seat.shift(Offset(0, y)), edge);
    }
  }

  void _rings(Canvas canvas, Path seat) {
    if (!twice && ring == null) return;
    canvas.drawPath(
      seat,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2.6
        ..color = ring ?? const Color(0xFFFFC107),
    );
  }

  @override
  bool shouldRepaint(_SeatPainter old) => old.s != s || old.style != style || old.lift != lift || old.ring != ring || old.twice != twice;
}

typedef _BusShades = ({Color floor, Color wall, Color line, Color glass, Color quiet});

class _BusColors {
  static _BusShades of(BuildContext context) => Theme.of(context).brightness == Brightness.dark
      ? (floor: const Color(0xFF1F2723), wall: const Color(0xFF3B4741), line: const Color(0xFF45524B), glass: const Color(0xFF33423E), quiet: const Color(0xFF66756D))
      : (floor: const Color(0xFFF7F9F8), wall: const Color(0xFFC6CFCA), line: const Color(0xFFCBD4CF), glass: const Color(0xFFDCE7E6), quiet: const Color(0xFF9AA7A0));
}

class _BusPainter extends CustomPainter {
  final _BusShades colors;
  final double cab;

  /// Null on the upper level.
  final BusSide? driver;
  final BusSide? door;

  /// Where the driver of a van sits.
  final Rect? wheel;
  final double doorAt;

  const _BusPainter({required this.colors, required this.cab, this.driver, this.door, this.wheel, required this.doorAt});

  @override
  void paint(Canvas canvas, Size size) {
    Paint fill(Color c) => Paint()..color = c;
    Paint line(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w;

    // The tyres look out from under the sides.
    for (final y in [math.min(cab + 40, size.height * 0.3), size.height - 78]) {
      for (final x in [0.0, size.width - 7]) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 7, 42), const Radius.circular(3)), fill(colors.quiet));
      }
    }

    final body = RRect.fromRectAndCorners(
      Rect.fromLTRB(4, 1.5, size.width - 4, size.height - 2),
      topLeft: const Radius.circular(30),
      topRight: const Radius.circular(30),
      bottomLeft: const Radius.circular(16),
      bottomRight: const Radius.circular(16),
    );
    canvas.drawRRect(body, fill(colors.floor));

    if (driver != null) {
      // The windscreen, wider at the front.
      final glass = Path()
        ..moveTo(30, 9)
        ..quadraticBezierTo(size.width / 2, 3, size.width - 30, 9)
        ..lineTo(size.width - 22, 23)
        ..quadraticBezierTo(size.width / 2, 17, 22, 23)
        ..close();
      canvas.drawPath(glass, fill(colors.glass));
      canvas.drawPath(glass, line(colors.wall, 1.2));
    }
    canvas.drawRRect(body, line(colors.wall, 2));

    if (driver != null) {
      final at = wheel?.center.translate(0, -2) ?? Offset(driver == BusSide.right ? size.width - 48 : 48, 52);
      final r = wheel == null ? 15.0 : 14.0;
      canvas.drawCircle(at, r, line(colors.quiet, 3.4));
      canvas.drawCircle(at, 3.6, fill(colors.quiet));
      for (final a in [math.pi / 2, math.pi / 2 + 2 * math.pi / 3, math.pi / 2 + 4 * math.pi / 3]) {
        canvas.drawLine(at, at + Offset(math.cos(a), math.sin(a)) * r, line(colors.quiet, 2.6));
      }
      if (wheel == null) {
        // What parts the driver from the seats.
        final from = driver == BusSide.right ? size.width - 86 : 18.0;
        canvas.drawLine(Offset(from, cab - 7), Offset(from + 68, cab - 7), line(colors.line, 2));
      }
    }

    if (door case final side?) {
      final x = side == BusSide.right ? size.width - 4 : 4.0;
      final inward = side == BusSide.right ? -1.0 : 1.0;
      const tall = 38.0;
      canvas.drawLine(Offset(x, doorAt), Offset(x, doorAt + tall), line(colors.floor, 4));
      canvas.drawLine(Offset(x, doorAt), Offset(x + 13 * inward, doorAt + 7), line(colors.quiet, 2.6));
      canvas.drawLine(Offset(x, doorAt + tall), Offset(x + 13 * inward, doorAt + tall - 7), line(colors.quiet, 2.6));
      // Steps inside the door.
      for (final d in [16.0, 21.0]) {
        canvas.drawLine(Offset(x + d * inward, doorAt + 11), Offset(x + d * inward, doorAt + tall - 11), line(colors.line, 2));
      }
    }
  }

  @override
  bool shouldRepaint(_BusPainter old) =>
      old.colors != colors || old.cab != cab || old.driver != driver || old.door != door || old.wheel != wheel || old.doorAt != doorAt;
}
