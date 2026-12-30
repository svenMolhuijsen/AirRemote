import 'package:air_remote/core/ui/press_key.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// One key of the gamepad: reports pointer down and up like a real
/// controller, ticks, and springs in while held.
///
/// Without a [color] it is a neutral key that fills with the primary colour
/// while held. With one it is tinted in that colour, with a coloured label,
/// and fills with it while held.
class GamepadKey extends StatelessWidget {
  const new({
    required this.held,
    required this.onDown,
    required this.onUp,
    required this.child,
    this.color,
    this.width = 48,
    this.height = 48,
    this.borderRadius,
    this.circle = false,
    super.key,
  });

  final bool held;
  final VoidCallback onDown;
  final VoidCallback onUp;
  final Widget child;
  final Color? color;
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final color = this.color;

    final Color fill;
    final Color foreground;
    final Color border;
    if (color == null) {
      fill = held ? scheme.primary : scheme.muted;
      foreground = held ? scheme.primaryForeground : scheme.foreground;
      border = scheme.border;
    } else {
      fill = held ? color : color.withValues(alpha: .14);
      foreground = held ? scheme.background : color;
      border = color.withValues(alpha: .45);
    }

    return PressKey(
      pressed: held,
      fill: fill,
      foreground: foreground,
      border: border,
      onDown: onDown,
      onUp: onUp,
      onCancel: onUp,
      width: width,
      height: height,
      circle: circle,
      borderRadius: borderRadius,
      iconSize: 20,
      child: child,
    );
  }
}

/// Four keys in a plus around a plain hub, like a D-pad, or (with round
/// keys and no hub) like the face buttons.
class KeyCross extends StatelessWidget {
  const new({
    required this.top,
    required this.left,
    required this.right,
    required this.bottom,
    required this.cell,
    this.hub = true,
    super.key,
  });

  final Widget top;
  final Widget left;
  final Widget right;
  final Widget bottom;

  /// The size of one key; the cross is three cells wide.
  final double cell;
  final bool hub;

  @override
  Widget build(BuildContext context) {
    final scheme = UnaTheme.of(context).colorScheme;
    return SizedBox.square(
      dimension: cell * 3,
      child: Stack(
        children: [
          if (hub)
            Positioned(
              left: cell,
              top: cell,
              width: cell,
              height: cell,
              child: ColoredBox(color: scheme.muted),
            ),
          Positioned(left: cell, top: 0, child: top),
          Positioned(left: 0, top: cell, child: left),
          Positioned(left: cell * 2, top: cell, child: right),
          Positioned(left: cell, top: cell * 2, child: bottom),
        ],
      ),
    );
  }
}
