import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A quiet grid of dots behind [child], like the surface of a trackpad.
class DotPattern extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  /// The distance between two dots, in logical pixels.
  static const spacing = 18.0;

  /// The radius of a dot.
  static const dot = 1.2;

  @override
  Widget build(BuildContext context) {
    final scheme = UnaTheme.of(context).colorScheme;
    return CustomPaint(
      painter: _DotsPainter(
        color: scheme.mutedForeground.withValues(alpha: .28),
      ),
      child: child,
    );
  }
}

class _DotsPainter extends CustomPainter {
  new({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    // Centred, so the margins left and right (and top and bottom) match.
    final columns = (size.width / DotPattern.spacing).floor();
    final rows = (size.height / DotPattern.spacing).floor();
    final left = (size.width - (columns - 1) * DotPattern.spacing) / 2;
    final top = (size.height - (rows - 1) * DotPattern.spacing) / 2;
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        canvas.drawCircle(
          Offset(
            left + column * DotPattern.spacing,
            top + row * DotPattern.spacing,
          ),
          DotPattern.dot,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}
