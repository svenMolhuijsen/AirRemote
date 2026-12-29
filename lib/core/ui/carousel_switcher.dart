import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Swaps [child] like a carousel whenever [index] changes.
///
/// The old and the new page move as one strip: one animation value places
/// both, so the new page always sits flush against the old one while it
/// slides out. A higher index comes in from the right, a lower one from the
/// left. Uses the theme's slow duration and standard curve, and switches at
/// once when the theme asks for reduced motion.
class CarouselSwitcher extends StatefulWidget {
  const new({required this.index, required this.child, super.key});

  final int index;
  final Widget child;

  @override
  State<CarouselSwitcher> createState() => _CarouselSwitcherState();
}

class _CarouselSwitcherState extends State<CarouselSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  )..addStatusListener(_onStatus);

  /// The page sliding out, kept until the slide ends.
  Widget? _previous;

  /// 1 when moving to a higher index, -1 when moving back.
  double _direction = 1;

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _previous != null) {
      setState(() => _previous = null);
    }
  }

  @override
  void didUpdateWidget(CarouselSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index == oldWidget.index) return;
    final motion = UnaTheme.of(context).motion;
    _direction = widget.index > oldWidget.index ? 1 : -1;
    if (motion.reduced) {
      _previous = null;
      _controller.value = 1;
      return;
    }
    _previous = _page(oldWidget.index, oldWidget.child);
    _controller
      ..duration = motion.slow
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _page(int index, Widget child) =>
      KeyedSubtree(key: ValueKey(index), child: child);

  @override
  Widget build(BuildContext context) {
    final curve = UnaTheme.of(context).motion.standard;
    final current = _page(widget.index, widget.child);

    return ClipRect(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = curve.transform(_controller.value);
          final previous = _previous;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (previous != null)
                FractionalTranslation(
                  translation: Offset(-_direction * t, 0),
                  child: IgnorePointer(child: previous),
                ),
              FractionalTranslation(
                translation: Offset(_direction * (1 - t), 0),
                child: current,
              ),
            ],
          );
        },
      ),
    );
  }
}
