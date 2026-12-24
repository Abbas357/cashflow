import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../parts.dart';
import 'guide_controller.dart';

/// Stands around the whole app, so the walkthrough can be drawn over any page, form or dialog.
class GuideHost extends StatefulWidget {
  final GuideController guide;
  final Widget child;

  const GuideHost(this.guide, {super.key, required this.child});

  @override
  State<GuideHost> createState() => _GuideHostState();
}

class _GuideHostState extends State<GuideHost> {
  final _app = GlobalKey();
  bool _open = false;
  bool _canPop = false;

  @override
  void initState() {
    super.initState();
    widget.guide.addListener(_changed);
  }

  @override
  void dispose() {
    widget.guide.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final open = widget.guide.steps != null;
    if (open == _open) return;
    setState(() => _open = open);
    NavigationNotification(canHandlePop: open || _canPop).dispatch(context);
  }

  /// Android asks beforehand whether Back is ours; without this it closes the app instead of the walkthrough.
  bool _onPop(NavigationNotification n) {
    _canPop = n.canHandlePop;
    if (!_open || n.canHandlePop) return false;
    const NavigationNotification(canHandlePop: true).dispatch(context);
    return true;
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: widget.guide,
    child: NotificationListener<NavigationNotification>(
      onNotification: _onPop,
      child: Stack(
        fit: StackFit.expand,
        children: [
          KeyedSubtree(key: _app, child: widget.child),
          if (_open) KeyedSubtree(key: ValueKey(widget.guide.run), child: guideLayer(widget.guide, _app)),
        ],
      ),
    ),
  );
}
