import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The outline of an Xbox-style controller: a wide top with a small dip in
/// the middle and two grips that run down and inwards.
Path controllerOutline(Size size) {
  final w = size.width;
  final h = size.height;
  Offset p(double x, double y) => Offset(x * w, y * h);

  // The left half, from the top centre round to the bottom centre.
  final left = [
    [p(.40, .02), p(.30, .02), p(.22, .04)],
    [p(.08, .08), p(.02, .30), p(.03, .50)],
    [p(.04, .75), p(.08, .98), p(.15, .98)],
    [p(.22, .98), p(.26, .86), p(.32, .78)],
    [p(.38, .72), p(.44, .70), p(.50, .70)],
  ];
  final start = p(.5, .1);
  final path = Path()..moveTo(start.dx, start.dy);
  for (final [c1, c2, end] in left) {
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
  }
  // The right half mirrors it, walking back up to the top centre.
  Offset mirror(Offset o) => Offset(w - o.dx, o.dy);
  final ends = [start, for (final segment in left) segment[2]];
  for (var i = left.length - 1; i >= 0; i--) {
    final [c1, c2, _] = left[i];
    final c2m = mirror(c2);
    final c1m = mirror(c1);
    final end = mirror(ends[i]);
    path.cubicTo(c2m.dx, c2m.dy, c1m.dx, c1m.dy, end.dx, end.dy);
  }
  return path..close();
}

/// Paints [controllerOutline] in the theme's card colour with a border and
/// a soft shadow.
class ControllerBodyPainter extends CustomPainter {
  const new({required this.fill, required this.border, required this.shadow});

  final Color fill;
  final Color border;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = controllerOutline(size);
    canvas
      ..drawShadow(outline.shift(const Offset(0, 6)), shadow, 14, false)
      ..drawPath(outline, Paint()..color = fill)
      ..drawPath(
        outline,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
  }

  @override
  bool shouldRepaint(ControllerBodyPainter oldDelegate) =>
      fill != oldDelegate.fill ||
      border != oldDelegate.border ||
      shadow != oldDelegate.shadow;
}

/// The controller body in the current theme.
class ControllerBody extends StatelessWidget {
  const new({required this.size, super.key});

  final Size size;

  @override
  Widget build(BuildContext context) {
    final scheme = UnaTheme.of(context).colorScheme;
    return CustomPaint(
      size: size,
      painter: ControllerBodyPainter(
        fill: scheme.card,
        border: scheme.border,
        shadow: scheme.foreground.withValues(alpha: .25),
      ),
    );
  }
}
