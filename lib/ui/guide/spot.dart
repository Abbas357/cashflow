import 'package:flutter/material.dart';

import '../../l10n/shared_texts.dart';

/// Names something the walkthrough can point at. Several may share an [id], such as the rows of a list, told apart by [of].
class Spot extends StatefulWidget {
  final String id;

  /// The item it shows, so the one just saved is found among those there before.
  final Object? of;

  /// For more than one field: whether what is asked for is there.
  final bool? ready;

  final Widget child;

  const Spot(this.id, {super.key, this.of, this.ready, required this.child});

  /// While a walkthrough leads to the first save, when a field's Enter goes on to the next step instead of saving.
  static bool guiding = false;

  static final _all = <String, List<SpotState>>{};

  static List<SpotState> named(String id) => _all[id] ?? const [];

  @override
  State<Spot> createState() => SpotState();
}

class SpotState extends State<Spot> {
  ModalRoute<Object?>? _route;

  Object? get of => widget.of;
  bool? get ready => widget.ready;

  /// The page it is on is the one on top and has stopped moving.
  bool get settled {
    final r = _route;
    return r == null ||
        r.isCurrent && (r.animation?.isCompleted ?? true) && (r.secondaryAnimation?.isDismissed ?? true);
  }

  RenderBox? get box {
    final b = context.findRenderObject();
    return b is RenderBox && b.attached && b.hasSize && !b.size.isEmpty ? b : null;
  }

  @override
  void initState() {
    super.initState();
    (Spot._all[widget.id] ??= []).add(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void didUpdateWidget(Spot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id == widget.id) return;
    Spot._all[oldWidget.id]?.remove(this);
    (Spot._all[widget.id] ??= []).add(this);
  }

  @override
  void dispose() {
    Spot._all[widget.id]?.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      MetaData(metaData: this, behavior: HitTestBehavior.translucent, child: widget.child);
}

enum GuideKind { press, fill, look }

/// One box of a walkthrough. A type's steps are the button that opens its form, the form up to the step that [saves], then the main screen.
/// A second form starts at the first [GuideStep.press] after that, and again goes up to the step that [saves].
class GuideStep {
  final String spot;
  final String text;
  final GuideKind kind;

  /// Its key on a computer, such as Ctrl+I.
  final String? keys;

  final bool saves;

  /// A field that may stay empty.
  final bool optional;

  /// Goes on when the bright button is pressed.
  const GuideStep.press(this.spot, this.text, {this.keys, this.saves = false})
    : kind = GuideKind.press,
      optional = false;

  /// Goes on with Next, or when a filled field is left.
  const GuideStep.fill(this.spot, this.text, {this.optional = false})
    : kind = GuideKind.fill,
      keys = null,
      saves = false;

  /// Goes on with Next, or when it is pressed.
  const GuideStep.look(this.spot, this.text, {this.keys})
    : kind = GuideKind.look,
      saves = false,
      optional = false;

  /// The last step of every type.
  static GuideStep get help => GuideStep.look('help', texts.guideHelp);

  @override
  bool operator ==(Object other) => other is GuideStep && (other.spot, other.text, other.kind) == (spot, text, kind);

  @override
  int get hashCode => Object.hash(spot, text, kind);
}
