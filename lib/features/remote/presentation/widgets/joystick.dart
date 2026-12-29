import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A touch joystick that reports its position in -1..1 on both axes and
/// snaps back to the centre on release.
class Joystick extends StatefulWidget {
  const new({required this.onChanged, this.onEdge, this.size = 112, super.key});

  final void Function(double x, double y) onChanged;
  final double size;

  /// Called once each time the knob reaches the rim.
  final VoidCallback? onEdge;

  @override
  State<Joystick> createState() => _JoystickState();
}

class _JoystickState extends State<Joystick> {
  Offset _value = Offset.zero;
  bool _atEdge = false;

  void _update(Offset local) {
    final radius = widget.size / 2;
    var v = (local - Offset(radius, radius)) / radius;
    final atEdge = v.distance >= 1;
    if (atEdge) v = v / v.distance;
    if (atEdge && !_atEdge) widget.onEdge?.call();
    _atEdge = atEdge;
    setState(() => _value = v);
    widget.onChanged(v.dx, v.dy);
  }

  void _reset() {
    _atEdge = false;
    setState(() => _value = Offset.zero);
    widget.onChanged(0, 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final radius = widget.size / 2;
    final knob = widget.size * 0.4;

    return GestureDetector(
      onPanStart: (d) => _update(d.localPosition),
      onPanUpdate: (d) => _update(d.localPosition),
      onPanEnd: (_) => _reset(),
      onPanCancel: _reset,
      child: SizedBox.square(
        dimension: widget.size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.muted,
            border: Border.all(color: theme.colorScheme.border),
          ),
          child: Stack(
            children: [
              Positioned(
                left: radius - knob / 2 + _value.dx * (radius - knob / 2),
                top: radius - knob / 2 + _value.dy * (radius - knob / 2),
                child: SizedBox.square(
                  dimension: knob,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
