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

    return Listener(
      onPointerDown: (_) {
        Haptics.selection(context);
        onDown();
      },
      onPointerUp: (_) => onUp(),
      onPointerCancel: (_) => onUp(),
      child: Semantics(
        button: true,
        child: PressScale(
          pressed: held,
          scale: .9,
          child: SizedBox(
            width: width,
            height: height,
            // The fill fades with the press instead of jumping.
            child: AnimatedContainer(
              duration: Motion.of(context).fast,
              curve: Motion.of(context).standard,
              decoration: BoxDecoration(
                color: fill,
                shape: circle ? BoxShape.circle : BoxShape.rectangle,
                borderRadius: circle ? null : borderRadius ?? theme.radii.lg,
                border: Border.all(color: border),
              ),
              child: Center(
                child: IconTheme(
                  data: IconThemeData(color: foreground, size: 20),
                  child: DefaultTextStyle(
                    style: theme.textTheme.large.copyWith(color: foreground),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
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
