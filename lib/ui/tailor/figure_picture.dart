import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vector_graphics/vector_graphics_compat.dart';

import '../../data/models/tailor.dart';
import '../../data/models/tailor_start.dart';
import '../../l10n/tailor_texts.dart';

/// Keeps what it has read, so the tape moves from one measurement to the next without a blink.
class _Kept extends BytesLoader {
  static final _bytes = <String, Future<ByteData>>{};

  final String name;

  const _Kept(this.name);

  @override
  Future<ByteData> loadBytes(BuildContext? context) => _bytes[name] ??= rootBundle.load('assets/tailor/$name.svg').onError((Object e, s) {
    // Offline on the web: tried again the next time it is drawn.
    _bytes.remove(name);
    return Error.throwWithStackTrace(e, s);
  });

  @override
  int get hashCode => name.hashCode;

  @override
  bool operator ==(Object other) => other is _Kept && other.name == name;
}

/// All of them, for the web: the service worker keeps what is fetched, so they are there offline too.
Future<void> loadFigures() async {
  for (final figure in TailorFigure.values) {
    await Future.wait([
      for (final name in ['front', 'back', ...tailorPictures.keys])
        _Kept('${figure.name}_$name').loadBytes(null).then<void>((_) {}, onError: (_) {}),
    ]);
  }
}

/// Where each tape lies on the drawing (240 by 476): its middle, and how much of the drawing a small picture shows.
const _spots = <String, (double x, double y, double size)>{
  'abaya_hem': (120, 380, 210),
  'abaya_length': (120, 268, 390),
  'across_back': (120, 143, 130),
  'armhole': (150, 137, 120),
  'bottom': (132, 428, 96),
  'chest': (120, 156, 130),
  'coat_length': (120, 206, 260),
  'cuff': (180, 246, 100),
  'hem': (120, 300, 180),
  'hip': (120, 242, 130),
  'inside_leg': (126, 348, 220),
  'kameez_length': (120, 219, 290),
  'knee': (134, 351, 110),
  'leg_length': (140, 323, 270),
  'neck': (120, 96, 110),
  'neck_back': (120, 126, 130),
  'neck_front': (122, 122, 120),
  'rise': (120, 240, 120),
  'shalwar_width': (120, 330, 260),
  'shirt_length': (120, 185, 230),
  'shoulder': (120, 118, 140),
  'sleeve': (165, 181, 200),
  'thigh': (134, 289, 110),
  'trouser_waist': (120, 221, 130),
  'waist': (120, 203, 130),
  'waistcoat_length': (120, 167, 200),
};

/// The quiet figure with one tape line over it. The figure stays while the tape changes.
class FigurePicture extends StatelessWidget {
  static const size = Size(240, 476);

  final TailorFigure figure;

  /// A code of [tailorPictures]; without one the figure stands alone.
  final String picture;

  const FigurePicture(this.figure, this.picture, {super.key});

  static Widget _svg(String name) => createCompatVectorGraphic(
    key: ValueKey(name),
    loader: _Kept(name),
    width: size.width,
    height: size.height,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => const SizedBox.shrink(),
  );

  @override
  Widget build(BuildContext context) {
    final p = tailorPictures[picture];
    final back = p?.back ?? false;
    return Semantics(
      image: true,
      label: p == null ? tailorWords.figure : back ? tailorWords.figureBack(p.label) : tailorWords.figureFront(p.label),
      child: FittedBox(
        child: SizedBox.fromSize(
          size: size,
          child: Stack(
            children: [
              for (final side in ['front', 'back'])
                AnimatedOpacity(
                  opacity: (side == 'back') == back ? 1 : 0,
                  duration: const Duration(milliseconds: 160),
                  child: _svg('${figure.name}_$side'),
                ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: p == null ? const SizedBox.shrink() : _svg('${figure.name}_$picture'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small square of the same, close on where the tape goes.
class FigureThumb extends StatelessWidget {
  final TailorFigure figure;
  final String picture;
  final double side;

  const FigureThumb(this.figure, this.picture, {super.key, this.side = 46});

  @override
  Widget build(BuildContext context) {
    final p = tailorPictures[picture];
    final (x, y, shown) = _spots[picture] ?? (120.0, 238.0, 476.0);
    final scale = side / shown;
    final low = figure == TailorFigure.child && shown < 200 ? 14.0 : 0.0;
    Widget layer(String name) => FittedBox(child: FigurePicture._svg(name));
    return Container(
      width: side,
      height: side,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(math.max(8, side * 0.2)),
      ),
      child: Stack(
        children: [
          for (final name in ['${figure.name}_${p?.back ?? false ? 'back' : 'front'}', if (p != null) '${figure.name}_$picture'])
            Positioned(
              left: side / 2 - x * scale,
              top: side / 2 - (y + low) * scale,
              width: FigurePicture.size.width * scale,
              height: FigurePicture.size.height * scale,
              child: layer(name),
            ),
        ],
      ),
    );
  }
}
