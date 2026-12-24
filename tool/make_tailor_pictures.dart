// Draws assets/tailor/: six figures (man, woman, child, front and back) and one tape file for each measurement on each.
// The body is one set of numbers for each figure, so a tape always lies where that body is. Run: dart run tool/make_tailor_pictures.dart
import 'dart:io';
import 'dart:math';

typedef P = Point<double>;

const mid = 120.0;

const outline = '#6E7A74';
const skin = '#D5DAD7';
const top = '#B9C2BD';
const trousers = '#98A39D';
const hair = '#7C8882';
const seam = '#8B9791';

/// The type's colour (AccountType.tailor), and a light edge that keeps it clear of the figure in light and dark.
const tape = '#7A6C00';
const edge = '#FFFFFF';

/// Heights from the top of the page and half widths from the middle of the body.
class Body {
  final double headTop, chin, headW, neckW, neckY, shoulderY, shoulderW, pitY, pitW, chestY, chestW, waistY, waistW, hipY, hipW, crotchY;
  final double thighY, thighOut, thighIn, kneeY, kneeOut, kneeIn, calfY, calfOut, calfIn, ankleY, ankleOut, ankleIn, floor;
  final P elbow, wrist, tip;
  final double armTop, armElbow, armWrist;

  const Body({
    required this.headTop,
    required this.chin,
    required this.headW,
    required this.neckW,
    required this.neckY,
    required this.shoulderY,
    required this.shoulderW,
    required this.pitY,
    required this.pitW,
    required this.chestY,
    required this.chestW,
    required this.waistY,
    required this.waistW,
    required this.hipY,
    required this.hipW,
    required this.crotchY,
    required this.thighY,
    required this.thighOut,
    required this.thighIn,
    required this.kneeY,
    required this.kneeOut,
    required this.kneeIn,
    required this.calfY,
    required this.calfOut,
    required this.calfIn,
    required this.ankleY,
    required this.ankleOut,
    required this.ankleIn,
    required this.floor,
    required this.elbow,
    required this.wrist,
    required this.tip,
    required this.armTop,
    required this.armElbow,
    required this.armWrist,
  });
}

const bodies = {
  'man': Body(
    headTop: 14, chin: 71, headW: 22, neckW: 12, neckY: 87, shoulderY: 98, shoulderW: 48, pitY: 140, pitW: 38, //
    chestY: 138, chestW: 39, waistY: 194, waistW: 32, hipY: 232, hipW: 36, crotchY: 252, //
    thighY: 268, thighOut: 38, thighIn: 3, kneeY: 346, kneeOut: 33, kneeIn: 9, calfY: 378, calfOut: 34, calfIn: 9, ankleY: 440, ankleOut: 30, ankleIn: 14, floor: 462,
    elbow: P(66, 180), wrist: P(80, 246), tip: P(87, 274), armTop: 11.5, armElbow: 9, armWrist: 6.5, //
  ),
  'woman': Body(
    headTop: 24, chin: 77, headW: 20, neckW: 9.5, neckY: 93, shoulderY: 104, shoulderW: 40, pitY: 142, pitW: 32, //
    chestY: 146, chestW: 36, waistY: 190, waistW: 25.5, hipY: 234, hipW: 39, crotchY: 256, //
    thighY: 272, thighOut: 39.5, thighIn: 2, kneeY: 350, kneeOut: 30, kneeIn: 7.5, calfY: 380, calfOut: 30, calfIn: 8, ankleY: 440, ankleOut: 25, ankleIn: 12, floor: 461,
    elbow: P(59, 184), wrist: P(74, 246), tip: P(80, 272), armTop: 9.5, armElbow: 7.5, armWrist: 5.5, //
  ),
  'child': Body(
    headTop: 34, chin: 112, headW: 30, neckW: 11, neckY: 124, shoulderY: 134, shoulderW: 42, pitY: 172, pitW: 35, //
    chestY: 172, chestW: 36, waistY: 220, waistW: 34, hipY: 254, hipW: 36.5, crotchY: 274, //
    thighY: 290, thighOut: 37.5, thighIn: 2.5, kneeY: 356, kneeOut: 32, kneeIn: 8, calfY: 384, calfOut: 32, calfIn: 8.5, ankleY: 436, ankleOut: 28.5, ankleIn: 13, floor: 458,
    elbow: P(60, 206), wrist: P(73, 262), tip: P(79, 288), armTop: 11, armElbow: 9, armWrist: 7, //
  ),
};

String n(double v) {
  final s = v.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

String at(P p) => '${n(p.x)} ${n(p.y)}';

P right(double dx, double y) => P(mid + dx, y);

P flip(P p) => P(2 * mid - p.x, p.y);

P _unit(P d) => d.magnitude == 0 ? const P(0, 0) : d * (1 / d.magnitude);

/// A smooth line through [points] as the curves that follow a move to the first one. Each end of a curve reaches a third of
/// the way to the next point, so a short piece beside a long one does not swing out.
String curve(List<P> points, {bool round = false}) {
  final b = StringBuffer(), last = points.length - 1;
  P way(int i) {
    final before = i == 0 ? (round ? points[last - 1] : points[0]) : points[i - 1];
    final after = i == last ? (round ? points[1] : points[last]) : points[i + 1];
    return _unit(after - before);
  }

  for (var i = 0; i < last; i++) {
    final reach = (points[i + 1] - points[i]).magnitude / 3;
    b.write('C${at(points[i] + way(i) * reach)} ${at(points[i + 1] - way(i + 1) * reach)} ${at(points[i + 1])}');
  }
  return b.toString();
}

String through(List<P> points) => 'M${at(points.first)}${curve(points)}';

/// A closed shape with no corner in it.
String blob(List<P> points) => 'M${at(points.first)}${curve([...points, points.first], round: true)}Z';

/// The right half of something, top to bottom, with its mirror.
String even(List<P> half) => blob([...half, for (final p in half.reversed) if ((p.x - mid).abs() > 0.01) flip(p)]);

/// A limb around its middle line: each node is a place and the half width there.
String limb(List<(P, double)> nodes) {
  final left = <P>[], rightSide = <P>[];
  for (var i = 0; i < nodes.length; i++) {
    final d = nodes[min(nodes.length - 1, i + 1)].$1 - nodes[max(0, i - 1)].$1;
    final l = d.magnitude;
    final normal = P(-d.y / l, d.x / l);
    left.add(nodes[i].$1 + normal * nodes[i].$2);
    rightSide.add(nodes[i].$1 - normal * nodes[i].$2);
  }
  final back = rightSide.reversed.toList();
  return 'M${at(left.first)}${curve(left)}L${at(back.first)}${curve(back)}Z';
}

String shape(String d, String fill, {double width = 1.6}) =>
    '<path d="$d" fill="$fill" stroke="$outline" stroke-width="${n(width)}" stroke-linejoin="round" stroke-linecap="round"/>';

String line(String d, {double width = 1.2}) => '<path d="$d" fill="none" stroke="$seam" stroke-width="${n(width)}" stroke-linecap="round" stroke-linejoin="round"/>';

String svg(Iterable<String> parts) => '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 240 476">\n  ${parts.join('\n  ')}\n</svg>\n';

/// Beside the neck, on top of the shoulder.
P neckPoint(Body b) => right(b.neckW + 3.5, b.neckY - 1);

P shoulderPoint(Body b) => right(b.shoulderW, b.shoulderY + 3);

/// The middle of the sleeve where it leaves the shoulder, so that its outside starts at the shoulder's end.
P armRoot(Body b) {
  final s = shoulderPoint(b), d = _unit(right(b.elbow.x, b.elbow.y) - s);
  return s - P(d.y, -d.x) * b.armTop;
}

/// Where trousers are worn.
double bandOf(Body b) => b.waistY + 12;

String figure(String who, bool back) {
  final b = bodies[who]!;
  final parts = <String>[];

  for (final side in [false, true]) {
    P s(P p) => side ? flip(p) : p;
    // Feet, then hands, sleeves above them.
    final foot = back
        ? [right(b.ankleIn, b.ankleY - 4), right(b.ankleIn - 1, b.floor - 3), right((b.ankleIn + b.ankleOut) / 2, b.floor), right(b.ankleOut + 1, b.floor - 3), right(b.ankleOut, b.ankleY - 4)]
        : [right(b.ankleIn, b.ankleY - 4), right(b.ankleIn - 3, b.floor - 3), right((b.ankleIn + b.ankleOut) / 2 + 2, b.floor + 3), right(b.ankleOut + 6, b.floor - 3), right(b.ankleOut, b.ankleY - 4)];
    parts.add(shape('${through([for (final p in foot) s(p)])}Z', hair));
    final w = right(b.wrist.x, b.wrist.y), t = right(b.tip.x, b.tip.y), d = _unit(t - w), across = P(d.y, -d.x), long = (t - w).magnitude, r = b.armWrist;
    P hand(double along, double out) => s(w + d * (long * along) + across * out);
    if (!back) parts.add(shape(blob([hand(0.05, -r + 1), hand(0.3, -r - 2.6), hand(0.58, -r - 2.4), hand(0.62, -r + 0.6), hand(0.4, -r + 2.5)]), skin));
    parts.add(shape(blob([hand(-0.1, r - 2), hand(0.35, r + 0.4), hand(0.8, r - 1.6), hand(1, 0), hand(0.8, -r + 1.8), hand(0.35, -r - 0.2), hand(-0.1, -r + 2)]), skin));
    final root = armRoot(b), elbow = right(b.elbow.x, b.elbow.y);
    parts.add(shape(limb([(s(root), b.armTop), (s(root + (elbow - root) * 0.35 + const P(1.5, 0)), b.armTop), (s(elbow), b.armElbow), (s(w), b.armWrist)]), top));
  }

  // The top: neckline, shoulder, armhole and side, tucked into the trousers.
  final band = bandOf(b);
  final edgeRight = [neckPoint(b), right(b.shoulderW * 0.6, b.shoulderY - 4), shoulderPoint(b)];
  final armhole = [shoulderPoint(b), right(b.pitW + 2, (b.shoulderY + b.pitY) / 2 + 5), right(b.pitW, b.pitY)];
  final sideLine = [right(b.pitW, b.pitY), right(b.chestW, b.chestY + 8), right(b.waistW, b.waistY), right(b.waistW + 2, band + 4)];
  final neckLine = [flip(neckPoint(b)), P(mid, back ? b.neckY + 3 : b.neckY + 12), neckPoint(b)];

  // The neck goes behind the neckline.
  final neck = [right(b.neckW - 0.5, b.chin - 8), right(b.neckW, b.neckY - 9), neckPoint(b), P(mid, neckLine[1].y + 3)];
  parts.add(shape('${through(neck)}${curve([for (final p in neck.reversed) flip(p)])}Z', skin));
  parts.add(
    shape(
      '${through(neckLine)}${curve(edgeRight)}${curve(armhole)}${curve(sideLine)}L${at(flip(sideLine.last))}${curve([for (final p in sideLine.reversed) flip(p)])}'
      '${curve([for (final p in armhole.reversed) flip(p)])}${curve([for (final p in edgeRight.reversed) flip(p)])}Z',
      top,
    ),
  );
  if (back) {
    // A yoke and the line of the spine say this is the back.
    parts.add(line(through([right(-b.pitW - 3, b.shoulderY + 17), P(mid, b.shoulderY + 21), right(b.pitW + 3, b.shoulderY + 17)])));
    parts.add(line('M$mid ${n(b.shoulderY + 32)}L$mid ${n(b.waistY - 6)}'));
  } else {
    parts.add(line('M$mid ${n(neckLine[1].y + 1)}L$mid ${n(b.chestY + 12)}'));
  }

  // Trousers in one piece: the outside of a leg, its bottom, the inside, and over to the other.
  final outer = [right(b.waistW + 2.6, band), right(b.hipW, b.hipY), right(b.thighOut, b.thighY), right(b.kneeOut, b.kneeY), right(b.calfOut, b.calfY), right(b.ankleOut, b.ankleY)];
  final inner = [right(b.ankleIn, b.ankleY), right(b.calfIn, b.calfY), right(b.kneeIn, b.kneeY), right(b.thighIn, b.thighY), right(0, b.crotchY)];
  parts.add(
    shape(
      '${through(outer)}L${at(inner.first)}${curve(inner)}${curve([for (final p in inner.reversed) flip(p)])}'
      'L${at(flip(outer.last))}${curve([for (final p in outer.reversed) flip(p)])}${curve([flip(outer.first), P(mid, band + 2.5), outer.first])}Z',
      trousers,
    ),
  );
  parts.add(line(through([right(-b.waistW - 3.6, band + 7), P(mid, band + 9.5), right(b.waistW + 3.6, band + 7)])));
  parts.add(line('M$mid ${n(band + 9.5)}L$mid ${n(b.crotchY)}'));

  // The head, without a face; the hair says which way it looks.
  final h = b.chin - b.headTop, w = b.headW;
  final face = [P(mid, b.headTop), right(w * 0.76, b.headTop + h * 0.13), right(w, b.headTop + h * 0.42), right(w * 0.83, b.headTop + h * 0.73), right(w * 0.42, b.chin - h * 0.05), P(mid, b.chin)];
  if (who == 'woman') {
    parts.add('<circle cx="$mid" cy="${n(b.headTop - 3)}" r="9" fill="$hair" stroke="$outline" stroke-width="1.6"/>');
  }
  for (final side in [1, -1]) {
    parts.add(shape('M${at(right(side * (w - 1), b.headTop + h * 0.43))}C${at(right(side * (w + 5), b.headTop + h * 0.40))} ${at(right(side * (w + 4), b.headTop + h * 0.58))} ${at(right(side * (w - 2), b.headTop + h * 0.62))}Z', skin));
  }
  parts.add(shape(even(face), skin));
  if (back) {
    final low = who == 'woman' ? b.headTop + h * 0.86 : b.headTop + h * 0.78;
    parts.add(shape(even([P(mid, b.headTop - 1.5), right(w * 0.78, b.headTop + h * 0.11), right(w + 1, b.headTop + h * 0.42), right(w * 0.8, b.headTop + h * 0.72), P(mid, low)]), hair));
  } else {
    final over = [right(-w - 1, b.headTop + h * 0.43), right(-w * 0.78, b.headTop + h * 0.11), P(mid, b.headTop - 1.5), right(w * 0.78, b.headTop + h * 0.11), right(w + 1, b.headTop + h * 0.43)];
    final under = who == 'woman'
        ? [over.last, right(w * 0.7, b.headTop + h * 0.28), P(mid, b.headTop + h * 0.12), right(-w * 0.7, b.headTop + h * 0.28), over.first]
        : [over.last, right(w * 0.82, b.headTop + h * 0.27), P(mid, b.headTop + h * 0.22), right(-w * 0.82, b.headTop + h * 0.27), over.first];
    parts.add(shape('${through(over)}${curve(under)}Z', hair));
  }
  return svg(parts);
}

// The tape

String _stroke(String d, String colour, double width, {double opacity = 1, String dash = ''}) =>
    '<path d="$d" fill="none" stroke="$colour" stroke-width="${n(width)}" stroke-linecap="round" stroke-linejoin="round"'
    '${opacity == 1 ? '' : ' stroke-opacity="$opacity"'}${dash.isEmpty ? '' : ' stroke-dasharray="$dash"'}/>';

String _head(P tip, P from, String colour, double size) {
  final u = _unit(tip - from);
  final side = P(-u.y, u.x);
  final base = tip - u * size;
  return '<path d="M${at(tip)}L${at(base + side * (size * 0.62))}L${at(base - side * (size * 0.62))}Z" fill="$colour" stroke="$colour" stroke-width="1" stroke-linejoin="round"/>';
}

/// A length: along [points], an arrow at each end.
List<String> length(List<P> points) {
  const size = 11.0;
  final first = points.first, last = points.last;
  P inwards(P end, P next) => end + _unit(next - end) * (size * 0.7);

  final shaft = [inwards(first, points[1]), ...points.sublist(1, points.length - 1), inwards(last, points[points.length - 2])];
  final d = through(shaft);
  return [
    _stroke(d, edge, 7.6),
    for (final (end, next) in [(first, points[1]), (last, points[points.length - 2])]) _head(end + _unit(end - next) * 2.4, next, edge, size + 5.4),
    _stroke(d, tape, 3.6),
    for (final (end, next) in [(first, points[1]), (last, points[points.length - 2])]) _head(end, next, tape, size),
  ];
}

/// Around the body: the near side full, the far side in dashes. [turn] tilts it, in degrees.
List<String> loop(P c, double w, double h, {double turn = 0}) {
  const k = 0.5523;
  P r(double x, double y) {
    final a = turn * pi / 180;
    return P(c.x + x * cos(a) - y * sin(a), c.y + x * sin(a) + y * cos(a));
  }

  final near = 'M${at(r(-w, 0))}C${at(r(-w, h * k))} ${at(r(-w * k, h))} ${at(r(0, h))}C${at(r(w * k, h))} ${at(r(w, h * k))} ${at(r(w, 0))}';
  final far = 'M${at(r(-w, 0))}C${at(r(-w, -h * k))} ${at(r(-w * k, -h))} ${at(r(0, -h))}C${at(r(w * k, -h))} ${at(r(w, -h * k))} ${at(r(w, 0))}';
  return [_stroke(far, edge, 4.6, opacity: 0.75), _stroke(far, tape, 2, dash: '4 4.5'), _stroke(near, edge, 8), _stroke(near, tape, 4)];
}

/// The outline of what is being made, quiet, so a length has something to end at.
String ghost(String d) =>
    '<path d="$d" fill="$tape" fill-opacity=".18" stroke="$edge" stroke-opacity=".5" stroke-width="2.8" stroke-linejoin="round"/>'
    '<path d="$d" fill="none" stroke="$tape" stroke-width="1.6" stroke-linejoin="round" stroke-dasharray="5 3.5"/>';

/// A garment that hangs from the shoulders to [y], [w] wide there.
String hanging(Body b, double y, double w, {double loose = 4, bool back = false}) {
  final side = [
    right(b.pitW + 1, b.pitY),
    if (y - b.waistY < 60) right(b.waistW + loose + 3, b.waistY) else right(max(b.hipW + loose, b.pitW + (w - b.pitW) * 0.55), b.hipY),
    right(w, y),
  ];
  final armhole = [shoulderPoint(b), right(b.pitW + 2, (b.shoulderY + b.pitY) / 2 + 5), side.first];
  final edgeRight = [neckPoint(b), right(b.shoulderW * 0.6, b.shoulderY - 4), shoulderPoint(b)];
  return '${through([...edgeRight])}${curve(armhole)}${curve(side)}${curve([side.last, P(mid, y + 4), flip(side.last)])}'
      '${curve([for (final p in side.reversed) flip(p)])}${curve([for (final p in armhole.reversed) flip(p)])}${curve([for (final p in edgeRight.reversed) flip(p)])}'
      '${curve([flip(neckPoint(b)), P(mid, back ? b.neckY + 3 : b.neckY + 12), neckPoint(b)])}Z';
}

/// A shalwar: full to below the knee, gathered at the ankle.
String shalwar(Body b, double wide) {
  final band = bandOf(b);
  final outer = [right(b.waistW + 4, band), right(wide - 3, b.crotchY - 4), right(wide, b.crotchY + 26), right(wide - 6, b.kneeY), right(b.ankleOut + 8, b.ankleY - 22), right(b.ankleOut + 3, b.ankleY)];
  final inner = [right(b.ankleIn - 3, b.ankleY), right(b.ankleIn - 5, b.ankleY - 22), right(4, b.kneeY), right(0, b.crotchY + 26)];
  return '${through(outer)}L${at(inner.first)}${curve(inner)}${curve([for (final p in inner.reversed) flip(p)])}'
      'L${at(flip(outer.last))}${curve([for (final p in outer.reversed) flip(p)])}${curve([flip(outer.first), P(mid, band + 2.5), outer.first])}Z';
}

/// By picture: whether it lies on the back, and what is drawn.
Map<String, (bool, List<String>)> tapes(Body b) {
  final x = neckPoint(b).x;
  final start = P(x + 1, neckPoint(b).y);
  List<String> down(double y) => length([start, P(x + 1, y)]);
  final kameez = b.kneeY - 6, kameezW = b.hipW + 11;
  final shirt = b.crotchY + 8, shirtW = b.hipW + 5;
  final waistcoat = b.waistY + 26, waistcoatW = b.hipW + 2;
  final coat = b.thighY + 32, coatW = b.hipW + 9;
  final abaya = b.ankleY + 8, abayaW = b.hipW + 26;
  final trouser = bandOf(b) + 2;
  final legX = (b.thighOut + b.thighIn) / 2;
  final nape = P(mid, b.neckY + 1);
  final out = right(b.wrist.x, b.wrist.y);
  final arm = out - right(b.elbow.x, b.elbow.y);
  final lean = atan2(arm.y, arm.x) * 180 / pi - 90;
  // Along the outside of the arm, just clear of it.
  final outside = [right(b.shoulderW + 1, b.shoulderY + 2), right(b.elbow.x + b.armElbow - 1, b.elbow.y - 4), right(b.wrist.x + b.armWrist - 1, b.wrist.y)];
  final wide = b.hipW + 21;
  return {
    'kameez_length': (false, [ghost(hanging(b, kameez, kameezW)), ...down(kameez)]),
    'shirt_length': (false, [ghost(hanging(b, shirt, shirtW)), ...down(shirt)]),
    'waistcoat_length': (false, [ghost(hanging(b, waistcoat, waistcoatW, loose: 2)), ...down(waistcoat)]),
    'coat_length': (true, [ghost(hanging(b, coat, coatW, back: true)), ...length([nape, P(mid, coat + 3)])]),
    'abaya_length': (false, [ghost(hanging(b, abaya, abayaW, loose: 8)), ...down(abaya + 1)]),
    'shoulder': (true, length([right(-b.shoulderW - 1, b.shoulderY + 5), P(mid, b.shoulderY + 1), right(b.shoulderW + 1, b.shoulderY + 5)])),
    'chest': (false, loop(P(mid, b.chestY + 1), b.chestW + 2.5, 8)),
    'waist': (false, loop(P(mid, b.waistY - 2), b.waistW + 2.5, 7)),
    'hip': (false, loop(P(mid, b.hipY - 1), b.hipW + 4, 8)),
    'hem': (false, [ghost(hanging(b, kameez, kameezW)), ...length([right(-kameezW, kameez), P(mid, kameez + 4), right(kameezW, kameez)])]),
    'abaya_hem': (false, [ghost(hanging(b, abaya, abayaW, loose: 8)), ...length([right(-abayaW, abaya), P(mid, abaya + 4), right(abayaW, abaya)])]),
    'sleeve': (false, length(outside)),
    'armhole': (false, loop(P(mid + (b.shoulderW + b.pitW) / 2 + 2, (b.shoulderY + b.pitY) / 2 + 2), (b.pitY - b.shoulderY) / 2 + 3, 8, turn: 100)),
    'cuff': (false, loop(out - arm * (3 / arm.magnitude), b.armWrist + 2.5, 3.6, turn: lean)),
    'neck': (false, loop(P(mid, b.neckY - 8), b.neckW + 2.5, 4.6)),
    'neck_front': (false, length([start, P(x + 1, b.chestY - 14)])),
    'neck_back': (true, length([nape, P(mid, b.shoulderY + 34)])),
    'across_back': (true, length([right(-b.pitW - 1, b.shoulderY + 26), P(mid, b.shoulderY + 28), right(b.pitW + 1, b.shoulderY + 26)])),
    'trouser_waist': (false, loop(P(mid, trouser + 2), b.waistW + 5, 7.5)),
    'leg_length': (false, length([right(b.waistW + 4, trouser), right(b.hipW + 4, b.hipY + 6), right(b.kneeOut + 5, b.kneeY), right(b.ankleOut + 3, b.ankleY + 2)])),
    'inside_leg': (false, length([right(1, b.crotchY + 2), right(b.kneeIn - 3, b.kneeY), right(b.ankleIn - 3, b.ankleY + 2)])),
    'thigh': (false, loop(right(legX, b.thighY + 10), (b.thighOut - b.thighIn) / 2 + 2, 6)),
    'knee': (false, loop(right((b.kneeOut + b.kneeIn) / 2, b.kneeY), (b.kneeOut - b.kneeIn) / 2 + 2.5, 5)),
    'rise': (false, length([P(mid, trouser - 3), P(mid, b.crotchY + 5)])),
    'shalwar_width': (false, [ghost(shalwar(b, wide)), ...length([right(-wide, b.crotchY + 26), P(mid, b.crotchY + 26), right(wide, b.crotchY + 26)])]),
    'bottom': (false, loop(right((b.ankleOut + b.ankleIn) / 2, b.ankleY - 3), (b.ankleOut - b.ankleIn) / 2 + 3, 4.4)),
  };
}

void main() {
  final dir = Directory('assets/tailor')..createSync(recursive: true);
  for (final f in dir.listSync().whereType<File>()) {
    if (f.path.endsWith('.svg')) f.deleteSync();
  }
  var files = 0;
  void write(String name, String content) {
    File('${dir.path}/$name.svg').writeAsStringSync(content);
    files++;
  }

  for (final MapEntry(key: who, value: b) in bodies.entries) {
    write('${who}_front', figure(who, false));
    write('${who}_back', figure(who, true));
    for (final MapEntry(key: name, value: (_, parts)) in tapes(b).entries) {
      write('${who}_$name', svg(parts));
    }
  }
  stdout.writeln('$files pictures written to ${dir.path}');
}
