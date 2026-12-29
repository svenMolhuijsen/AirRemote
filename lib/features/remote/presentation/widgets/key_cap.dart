import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// One key of the on-screen keyboard. It ticks and springs in under the
/// finger and fires [onPressed] when the finger lifts on it. An [active]
/// key, such as a held modifier, fills with the primary colour.
class KeyCap extends StatefulWidget {
  const new({
    required this.label,
    required this.onPressed,
    required this.width,
    required this.height,
    this.active = false,
    super.key,
  });

  final Widget label;
  final VoidCallback onPressed;
  final double width;
  final double height;
  final bool active;

  @override
  State<KeyCap> createState() => _KeyCapState();
}

class _KeyCapState extends State<KeyCap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final lit = widget.active || _down;
    final foreground = lit ? scheme.primaryForeground : scheme.foreground;

    return Listener(
      onPointerDown: (_) {
        Haptics.selection(context);
        setState(() => _down = true);
      },
      onPointerUp: (_) {
        setState(() => _down = false);
        widget.onPressed();
      },
      onPointerCancel: (_) => setState(() => _down = false),
      child: Semantics(
        button: true,
        child: PressScale(
          pressed: _down,
          scale: .92,
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: lit ? scheme.primary : scheme.card,
                borderRadius: theme.radii.md,
                border: Border.all(color: scheme.border),
              ),
              child: Center(
                child: IconTheme(
                  data: IconThemeData(color: foreground, size: 20),
                  child: DefaultTextStyle(
                    style: theme.textTheme.large.copyWith(color: foreground),
                    child: widget.label,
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
