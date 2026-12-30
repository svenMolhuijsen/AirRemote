import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Lets [child] arrive: it fades in, rises a little and grows to full size
/// the first time it is built.
///
/// Give items of a list their [index] so they arrive one after another.
/// With reduced motion the child is simply there.
class Appear extends StatefulWidget {
  const new({required this.child, this.index = 0, super.key});

  final Widget child;

  /// The place in a list; each step waits [stagger] longer.
  final int index;

  /// The wait between two neighbouring items.
  static const stagger = Duration(milliseconds: 45);

  /// After this many items the rest arrive together, so a long list does
  /// not keep the last ones waiting.
  static const maxStaggered = 8;

  /// How far, in logical pixels, the child rises while it arrives.
  static const travel = 14.0;

  /// The size the child starts at.
  static const startScale = .96;

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this);
  Animation<double>? _progress;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_progress != null) return;
    final motion = Motion.of(context);
    if (motion.reduced) {
      _controller.value = 1;
      _progress = _controller;
      return;
    }
    final wait = Appear.stagger * widget.index.clamp(0, Appear.maxStaggered);
    final total = wait + motion.slow;
    _controller.duration = total;
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        wait.inMicroseconds / total.inMicroseconds,
        1,
        curve: motion.emphasized,
      ),
    );
    // Runs once and ends by itself; nothing waits for it.
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress!;
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final t = progress.value;
        return Opacity(
          opacity: t.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, Appear.travel * (1 - t)),
            child: Transform.scale(
              scale: Appear.startScale + (1 - Appear.startScale) * t,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
