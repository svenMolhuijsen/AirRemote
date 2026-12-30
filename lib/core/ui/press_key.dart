import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The one physical key of the app: it ticks under the finger, springs in
/// while [pressed] and fades between its colours instead of jumping.
///
/// It reports the raw touch ([onDown], [onUp], [onCancel]) and leaves the
/// meaning to its owner, so a gamepad key can hold while a remote button
/// fires on release. The owner decides [pressed] and the colours.
class PressKey extends StatelessWidget {
  const new({
    required this.pressed,
    required this.fill,
    required this.foreground,
    required this.border,
    required this.child,
    this.onDown,
    this.onUp,
    this.onCancel,
    this.width = 48,
    this.height = 48,
    this.circle = false,
    this.borderRadius,
    this.iconSize,
    this.semanticLabel,
    super.key,
  });

  /// How far a pressed key shrinks.
  static const pressedScale = .9;

  final bool pressed;
  final Color fill;
  final Color foreground;
  final Color border;
  final Widget child;

  /// The finger came down on the key.
  final VoidCallback? onDown;

  /// The finger was lifted.
  final VoidCallback? onUp;

  /// The system took the touch away, for example for a gesture.
  final VoidCallback? onCancel;

  final double width;
  final double height;

  /// Round instead of a rounded rectangle.
  final bool circle;

  /// The corners when not [circle]; the theme's large radius by default.
  final BorderRadius? borderRadius;

  /// The icon size; the default icon size when null.
  final double? iconSize;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final motion = Motion.of(context);

    return Listener(
      onPointerDown: (_) {
        Haptics.selection(context);
        onDown?.call();
      },
      onPointerUp: (_) => onUp?.call(),
      onPointerCancel: (_) => onCancel?.call(),
      child: Semantics(
        button: true,
        label: semanticLabel,
        child: PressScale(
          pressed: pressed,
          scale: pressedScale,
          child: SizedBox(
            width: width,
            height: height,
            child: AnimatedContainer(
              duration: motion.fast,
              curve: motion.standard,
              decoration: BoxDecoration(
                color: fill,
                shape: circle ? BoxShape.circle : BoxShape.rectangle,
                borderRadius: circle ? null : borderRadius ?? theme.radii.lg,
                border: Border.all(color: border),
              ),
              child: Center(
                child: IconTheme(
                  data: IconThemeData(color: foreground, size: iconSize),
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
