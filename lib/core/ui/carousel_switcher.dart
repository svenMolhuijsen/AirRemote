import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Swaps [child] like a carousel whenever [index] changes: the old page
/// slides out to one side while the new one slides in from the other. A
/// higher index comes in from the right, a lower one from the left.
///
/// Uses the theme's slow duration and emphasized curve, and switches at
/// once when the theme asks for reduced motion.
class CarouselSwitcher extends StatefulWidget {
  const new({required this.index, required this.child, super.key});

  final int index;
  final Widget child;

  @override
  State<CarouselSwitcher> createState() => _CarouselSwitcherState();
}

class _CarouselSwitcherState extends State<CarouselSwitcher> {
  /// 1 when moving to a higher index, -1 when moving back.
  double _direction = 1;

  @override
  void didUpdateWidget(CarouselSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != oldWidget.index) {
      _direction = widget.index > oldWidget.index ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final motion = UnaTheme.of(context).motion;
    final key = ValueKey(widget.index);

    return ClipRect(
      child: AnimatedSwitcher(
        duration: motion.reduced ? Duration.zero : motion.slow,
        switchInCurve: motion.emphasized,
        switchOutCurve: motion.emphasized.flipped,
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        transitionBuilder: (child, animation) {
          // The incoming page starts one width to the side it comes from;
          // the outgoing one (its animation runs back to 0) leaves the
          // other way.
          final incoming = child.key == key;
          final from = Offset(incoming ? _direction : -_direction, 0);
          return SlideTransition(
            position: Tween(begin: from, end: Offset.zero).animate(animation),
            child: child,
          );
        },
        child: KeyedSubtree(key: key, child: widget.child),
      ),
    );
  }
}
