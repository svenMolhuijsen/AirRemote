import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A touch joystick that reports its position in -1..1 on both axes and
/// snaps back to the centre on release.
class Joystick extends StatefulWidget {
  const new({required this.onChanged, this.onEdge, this.size = 120, super.key});

  static const defaultSize = 120.0;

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
  bool _touched = false;

  void _update(Offset local) {
    final radius = widget.size / 2;
    var v = (local - Offset(radius, radius)) / radius;
    final atEdge = v.distance >= 1;
    if (atEdge) v = v / v.distance;
    if (atEdge && !_atEdge) widget.onEdge?.call();
    _atEdge = atEdge;
    setState(() {
      _value = v;
      _touched = true;
    });
    widget.onChanged(v.dx, v.dy);
  }

  void _reset() {
    _atEdge = false;
    setState(() {
      _value = Offset.zero;
      _touched = false;
    });
    widget.onChanged(0, 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final radius = widget.size / 2;
    final knob = widget.size * 0.44;
    final travel = radius - knob / 2;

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
            color: scheme.muted,
            border: Border.all(color: scheme.border),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // The ring the knob travels inside.
              SizedBox.square(
                dimension: widget.size * 0.72,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: scheme.border.withValues(alpha: .6),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: radius - knob / 2 + _value.dx * travel,
                top: radius - knob / 2 + _value.dy * travel,
                child: PressScale(
                  pressed: _touched,
                  scale: .94,
                  child: SizedBox.square(
                    dimension: knob,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: const Alignment(-0.3, -0.4),
                          colors: [
                            scheme.primary.withValues(alpha: .75),
                            scheme.primary,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: scheme.foreground.withValues(alpha: .18),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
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
