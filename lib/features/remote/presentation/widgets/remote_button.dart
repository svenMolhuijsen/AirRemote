import 'package:air_remote/core/ui/press_key.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A round remote button: ticks and springs in under the finger and fires
/// [onPressed] when the finger lifts on it. A cancelled touch does nothing.
class RemoteButton extends StatefulWidget {
  const new({
    required this.child,
    required this.size,
    this.onPressed,
    this.onHoldStart,
    this.onHoldEnd,
    this.primary = false,
    this.semanticLabel,
    super.key,
  });

  final VoidCallback? onPressed;
  final VoidCallback? onHoldStart;
  final VoidCallback? onHoldEnd;
  final Widget child;
  final double size;
  final bool primary;
  final String? semanticLabel;

  @override
  State<RemoteButton> createState() => _RemoteButtonState();
}

class _RemoteButtonState extends State<RemoteButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final Color fill;
    final Color foreground;
    if (widget.primary) {
      fill = _down ? scheme.primary.withValues(alpha: .8) : scheme.primary;
      foreground = scheme.primaryForeground;
    } else {
      fill = _down ? scheme.primary : scheme.card;
      foreground = _down ? scheme.primaryForeground : scheme.foreground;
    }

    return PressKey(
      pressed: _down,
      fill: fill,
      foreground: foreground,
      border: scheme.border,
      circle: true,
      width: widget.size,
      height: widget.size,
      semanticLabel: widget.semanticLabel,
      onDown: () {
        setState(() => _down = true);
        widget.onHoldStart?.call();
      },
      onUp: () {
        setState(() => _down = false);
        widget.onHoldEnd?.call();
        widget.onPressed?.call();
      },
      onCancel: () {
        setState(() => _down = false);
        widget.onHoldEnd?.call();
      },
      child: widget.child,
    );
  }
}
