import 'package:air_remote/core/ui/dot_pattern.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A muted, bordered panel that other widgets draw their touch area on.
class TouchSurface extends StatelessWidget {
  const new({required this.child, this.dots = false, super.key});

  final Widget child;

  /// A trackpad-like grid of dots under [child].
  final bool dots;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.muted,
        borderRadius: theme.radius,
        border: Border.all(color: theme.colorScheme.border),
      ),
      child: dots ? DotPattern(child: child) : child,
    );
  }
}
